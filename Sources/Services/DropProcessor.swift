import Cocoa
import SwiftUI
import ImageIO
import OSLog

public class DropProcessor {
    static func acceptableDragOperation(_ sender: NSDraggingInfo) -> NSDragOperation {
        let source = sender.draggingSourceOperationMask
        if source.contains(.copy) { return .copy }
        if source.contains(.link) { return .link }
        // Never negotiate move-only or delete operations for the shelf.
        return []
    }
    private static let traceEnabled = ProcessInfo.processInfo.environment["DROPSHELF_DRAG_TRACE"] == "1" ||
        ProcessInfo.processInfo.arguments.contains("--drag-trace")
    private static let traceLogger = Logger(subsystem: "com.hamidarslan.dropshelf", category: "DragTrace")
    static func dragTrace(_ text: @autoclosure () -> String) {
        if traceEnabled {
            let metadata = text()
            traceLogger.notice("[DropShelfDragTrace] \(metadata, privacy: .public)")
            NSLog("[DropShelfDragTrace] %@", metadata)
        }
    }
    // Browser drags can advertise a real file, raster bytes, and a deferred
    // promise for the same object. Prefer a usable local representation.
    static let rasterTypes: [NSPasteboard.PasteboardType] = [.png, .tiff,
        .init("public.jpeg"), .init("com.compuserve.gif"), .init("org.webmproject.webp")]
    private static let rasterExtensions = ["public.png": "png", "public.tiff": "tiff",
        "public.jpeg": "jpg", "com.compuserve.gif": "gif", "org.webmproject.webp": "webp"]

    private static func matchesRasterHeader(_ data: Data, type: String) -> Bool {
        let prefix = Array(data.prefix(12))
        switch type {
        case "public.png": return prefix.starts(with: [137, 80, 78, 71, 13, 10, 26, 10])
        case "public.jpeg": return prefix.starts(with: [255, 216, 255])
        case "public.tiff": return prefix.starts(with: [73, 73, 42, 0]) || prefix.starts(with: [77, 77, 0, 42])
        case "com.compuserve.gif": return prefix.starts(with: Array("GIF87a".utf8)) || prefix.starts(with: Array("GIF89a".utf8))
        case "org.webmproject.webp": return prefix.count >= 12 && prefix.starts(with: Array("RIFF".utf8)) && Array(prefix[8..<12]) == Array("WEBP".utf8)
        default: return false
        }
    }

    private static func stageRaster(_ pasteboard: NSPasteboard) throws -> URL? {
        let advertised = Set(pasteboard.types ?? [])
        for type in rasterTypes where advertised.contains(type) {
            guard let data = pasteboard.data(forType: type), !data.isEmpty else { dragTrace("image bytes unavailable type=\(type.rawValue)"); continue }
            dragTrace("image bytes type=\(type.rawValue) count=\(data.count)")
            // No HTML/SVG, remote URL fetching or arbitrary filename from the source.
            // Accept only bounded, verified raster bytes and preserve them exactly.
            guard data.count <= 64 * 1024 * 1024,
                  let ext = rasterExtensions[type.rawValue], matchesRasterHeader(data, type: type.rawValue),
                  let source = CGImageSourceCreateWithData(data as CFData, [kCGImageSourceShouldCache: false] as CFDictionary),
                  let actualType = CGImageSourceGetType(source) as String?, actualType == type.rawValue,
                  let properties = CGImageSourceCopyPropertiesAtIndex(source, 0, nil) as? [CFString: Any],
                  let width = properties[kCGImagePropertyPixelWidth] as? NSNumber,
                  let height = properties[kCGImagePropertyPixelHeight] as? NSNumber,
                  width.doubleValue > 0, height.doubleValue > 0,
                  width.doubleValue * height.doubleValue <= 100_000_000 else {
                throw NSError(domain: "DropShelf", code: 74, userInfo: [NSLocalizedDescriptionKey: "Unsupported, invalid, or oversized image data"])
            }
            let directory = ActionExecutor.stagingDirectory.appendingPathComponent(UUID().uuidString, isDirectory: true)
            try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: false, attributes: [.posixPermissions: 0o700])
            do {
                let output = directory.appendingPathComponent("Dragged image." + ext)
                try data.write(to: output, options: [.atomic])
                try FileManager.default.setAttributes([.posixPermissions: 0o600], ofItemAtPath: output.path)
                return output
            } catch {
                try? FileManager.default.removeItem(at: directory)
                throw error
            }
        }
        return nil
    }

    public static func handleDrop(sender: NSDraggingInfo, view: NSView? = nil) -> Bool {
        let pboard = sender.draggingPasteboard
        dragTrace("processor started mask=\(sender.draggingSourceOperationMask.rawValue), types=\((pboard.types ?? []).map(\.rawValue).joined(separator: ","))")
        // Private clipboard exports must never enter file staging or file actions.
        guard pboard.types?.contains(ClipboardPasteboard.privateType) != true else { return false }
        if ShelfStore.shared.section == .clipboard {
            ShelfStore.shared.section = .files
            ShelfStore.shared.targetedAction = nil
            ShelfStore.shared.actionTileFrames.removeAll()
        }
        var urls: [URL] = []

        // 1. NSFilenamesPboardType (Classic Finder Drag format - most direct and reliable)
        if let paths = pboard.propertyList(forType: NSPasteboard.PasteboardType("NSFilenamesPboardType")) as? [String], !paths.isEmpty {
            for path in paths {
                let u = URL(fileURLWithPath: path)
                if FileManager.default.fileExists(atPath: u.path) {
                    urls.append(u)
                }
            }
        }

        // 2. Read NSURLs directly
        if urls.isEmpty, let fileURLs = pboard.readObjects(forClasses: [NSURL.self], options: [.urlReadingFileURLsOnly: true]) {
            for item in fileURLs {
                if let u = item as? URL, u.isFileURL, FileManager.default.fileExists(atPath: u.path) {
                    urls.append(u)
                } else if let ns = item as? NSURL, let u = ns as URL?, u.isFileURL, FileManager.default.fileExists(atPath: u.path) {
                    urls.append(u)
                }
            }
        }

        // 3. Extract from NSPasteboardItems for .fileURL or "public.file-url"
        if urls.isEmpty {
            for item in pboard.pasteboardItems ?? [] {
                if let str = item.string(forType: .fileURL), let u = URL(string: str), u.isFileURL, FileManager.default.fileExists(atPath: u.path) {
                    urls.append(u)
                } else if let str = item.string(forType: NSPasteboard.PasteboardType("public.file-url")), let u = URL(string: str), u.isFileURL, FileManager.default.fileExists(atPath: u.path) {
                    urls.append(u)
                }
            }
        }

        // 4. Check if string in pasteboard is an existing file path
        if urls.isEmpty, let str = pboard.string(forType: .string) {
            let trimmed = str.trimmingCharacters(in: .whitespacesAndNewlines)
            if FileManager.default.fileExists(atPath: trimmed) {
                urls.append(URL(fileURLWithPath: trimmed))
            } else if trimmed.hasPrefix("file://"), let u = URL(string: trimmed), FileManager.default.fileExists(atPath: u.path) {
                urls.append(u)
            }
        }

        // A browser image with a URL must stage its raster bytes, not a link.
        // Only fall back to deferred promises when no usable immediate representation exists.
        if urls.isEmpty {
            do {
                if let raster = try stageRaster(pboard) {
                    let action = ShelfStore.shared.targetedAction ?? detectActionTarget(sender: sender, view: view)
                    dragTrace("image staged successfully")
                    ShelfStore.shared.addItems(from: [raster], isGenerated: true)
                    if let action {
                        ActionExecutor.shared.execute(action: action, urls: [raster], sourceView: view) { _, message in
                            ShelfStore.shared.showStatus(message: message)
                        }
                    }
                    scheduleCollapseAfterDropIfNeeded()
                    return true
                }
            } catch {
                dragTrace("image validation or staging rejected")
                ShelfStore.shared.showStatus(message: "Cannot receive image: \(error.localizedDescription)")
                return false
            }
            // Archive apps and attachment providers may materialize files after a drop.
            if let receivers = pboard.readObjects(forClasses: [NSFilePromiseReceiver.self], options: nil) as? [NSFilePromiseReceiver], !receivers.isEmpty {
                dragTrace("using promise receivers count=\(receivers.count)")
                return receivePromises(receivers, action: ShelfStore.shared.targetedAction ?? detectActionTarget(sender: sender, view: view), view: view)
            }
        }

        // 5. Web URLs (non-file URLs)
        if urls.isEmpty, let urlStr = pboard.string(forType: .URL), let u = URL(string: urlStr) {
            if u.isFileURL {
                guard FileManager.default.fileExists(atPath: u.path) else { return false }
                urls.append(u)
            } else {
                ShelfStore.shared.addItems(from: [u])
                scheduleCollapseAfterDropIfNeeded()
                return true
            }
        }

        // IF WE FOUND FILE URLS (100% authentic files from Finder, Desktop, etc.):
        if !urls.isEmpty {
            dragTrace("usable local file count=\(urls.count)")
            let action = ShelfStore.shared.targetedAction ?? detectActionTarget(sender: sender, view: view)

            if let action = action {
                ActionExecutor.shared.execute(action: action, urls: urls, sourceView: view) { success, msg in
                    ShelfStore.shared.showStatus(message: msg)
                }
            } else {
                ShelfStore.shared.addItems(from: urls)
            }
            ShelfStore.shared.targetedAction = nil

            scheduleCollapseAfterDropIfNeeded()
            return true
        }

        // 6. ONLY if no files exist anywhere, handle as text snippet
        if let text = pboard.string(forType: .string), !text.isEmpty {
            ShelfStore.shared.addTextSnippet(text: text)
            scheduleCollapseAfterDropIfNeeded()
            return true
        }

        dragTrace("processor rejected: no usable representation")
        return false
    }

    private static func scheduleCollapseAfterDropIfNeeded(force: Bool = false) {
        let shouldCollapse = force || ShelfStore.shared.autoCollapseAfterDrop || ShelfStore.shared.autoCollapseToEdgeTabOnDrop
        ShelfStore.shared.autoCollapseAfterDrop = false
        guard shouldCollapse else { return }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.35) {
            let store = ShelfStore.shared
            guard store.section == .files,
                  !store.isDraggingOverShelf,
                  !store.isContentDragActive,
                  store.pendingFilePromises == 0 else { return }
            if !store.items.isEmpty {
                withAnimation(.spring(response: 0.35, dampingFraction: 0.75)) {
                    store.isCollapsed = true
                    store.isPeekingFromEdgeTab = false
                }
            } else {
                store.hidePanel(animated: true)
            }
        }
    }

    private static let promiseQueue: OperationQueue = {
        let queue = OperationQueue()
        queue.name = "DropShelf.FilePromises"
        queue.maxConcurrentOperationCount = 2
        return queue
    }()

    static func receivePromises(_ receivers: [NSFilePromiseReceiver], action: ActionType?, view: NSView?) -> Bool {
        let destination = ActionExecutor.stagingDirectory.appendingPathComponent(UUID().uuidString, isDirectory: true)
        do {
            try FileManager.default.createDirectory(at: destination, withIntermediateDirectories: false, attributes: [.posixPermissions: 0o700])
        } catch {
            ShelfStore.shared.showStatus(message: "Cannot receive files: \(error.localizedDescription)")
            return false
        }
        let store = ShelfStore.shared
        let shouldCollapse = store.autoCollapseAfterDrop || store.autoCollapseToEdgeTabOnDrop
        store.pendingFilePromises += 1
        store.autoCollapseAfterDrop = false
        store.panelController?.cancelMenuBarAutoDismissTimer()
        store.showPanel(animated: true)
        store.showStatus(message: "Preparing files from source app…")
        let batch = PromiseBatch(receivers: receivers, destination: destination, action: action, view: view, shouldCollapse: shouldCollapse)
        for receiver in receivers {
            receiver.receivePromisedFiles(atDestination: destination, options: [:], operationQueue: promiseQueue) { url, error in
                DispatchQueue.main.async { batch.received(url, error: error) }
            }
        }
        return true
    }

    private final class PromiseBatch {
        let receivers: [NSFilePromiseReceiver]
        let destination: URL
        let action: ActionType?
        weak var view: NSView?
        let shouldCollapse: Bool
        var urls: [URL] = []
        var errors: [String] = []
        var completed = 0
        init(receivers: [NSFilePromiseReceiver], destination: URL, action: ActionType?, view: NSView?, shouldCollapse: Bool) {
            self.receivers = receivers
            self.destination = destination
            self.action = action
            self.view = view
            self.shouldCollapse = shouldCollapse
        }
        func received(_ url: URL, error: Error?) {
            completed += 1
            if let error = error {
                errors.append(error.localizedDescription)
            } else if ActionExecutor.isStagedFile(url), FileManager.default.fileExists(atPath: url.path) {
                urls.append(url)
            } else {
                errors.append("The source app did not deliver a readable file")
            }
            // Legacy promises may contain several files per advertised type.
            let expected = receivers.reduce(0) { $0 + max(1, $1.fileNames.count) }
            guard completed >= expected else { return }
            let store = ShelfStore.shared
            // Queue additions before releasing the keep-open guard.
            if !urls.isEmpty { store.addItems(from: urls, isGenerated: true) }
            DispatchQueue.main.async {
                store.pendingFilePromises = max(0, store.pendingFilePromises - 1)
                if !self.errors.isEmpty {
                    store.showStatus(message: "Received \(self.urls.count); failed \(self.errors.count): \(self.errors.joined(separator: "; "))")
                } else if let action = self.action, !self.urls.isEmpty {
                    ActionExecutor.shared.execute(action: action, urls: self.urls, sourceView: self.view) { _, message in
                        store.showStatus(message: message)
                    }
                }
                if self.urls.isEmpty { try? FileManager.default.removeItem(at: self.destination) }
                else if self.shouldCollapse { DropProcessor.scheduleCollapseAfterDropIfNeeded(force: true) }
            }
        }
    }

    public static func updateDraggingHover(sender: NSDraggingInfo, view: NSView? = nil) {
        let store = ShelfStore.shared
        if !store.isDraggingOverShelf { store.isDraggingOverShelf = true }
        let action = detectActionTarget(sender: sender, view: view)
        if store.targetedAction != action { store.targetedAction = action }
    }

    public static func detectActionTarget(sender: NSDraggingInfo, view: NSView? = nil) -> ActionType? {
        guard ShelfStore.shared.section == .files, ShelfStore.shared.showActionGrid else { return nil }

        let targetView = view ?? sender.draggingDestinationWindow?.contentView
        guard let hostingView = targetView else { return nil }

        let localPoint = hostingView.convert(sender.draggingLocation, from: nil)

        return actionTarget(at: localPoint, frames: ShelfStore.shared.actionTileFrames)
    }

    static func actionTarget(at point: CGPoint, frames: [ActionType: CGRect]) -> ActionType? {
        for (action, frame) in frames {
            if frame.contains(point) {
                return action
            }
        }

        return nil
    }
}
