import Cocoa
import Foundation
let app = NSApplication.shared
let store = ShelfStore.shared
store.enableSoundEffects = false
store.autoStackMultiple = false
store.autoCollapseToEdgeTabOnDrop = false
store.showActionGrid = false
store.section = .files
let fm = FileManager.default
let root = fm.temporaryDirectory.appendingPathComponent("ChromeDrop-" + UUID().uuidString)
try fm.createDirectory(at: root, withIntermediateDirectories: true)
defer { try? fm.removeItem(at: root) }
var failures = 0
func check(_ condition: @autoclosure () -> Bool, _ label: String) {
    if condition() { print("PASS: " + label) } else { failures += 1; print("FAIL: " + label) }
}
func drain() { RunLoop.main.run(until: Date().addingTimeInterval(0.1)) }
final class DragInfoStub: NSObject, NSDraggingInfo {
    var draggingDestinationWindow: NSWindow? { nil }
    var draggingSourceOperationMask: NSDragOperation { .copy }
    var draggingLocation: NSPoint { .zero }
    var draggedImageLocation: NSPoint { .zero }
    var draggedImage: NSImage? { nil }
    let draggingPasteboard = NSPasteboard.withUniqueName()
    var draggingSource: Any? { nil }
    var draggingSequenceNumber: Int { 0 }
    var draggingFormation: NSDraggingFormation = .none
    var animatesToDestination = false
    var numberOfValidItemsForDrop = 0
    var springLoadingHighlight: NSSpringLoadingHighlight { .none }

    func slideDraggedImage(to screenPoint: NSPoint) {}
    override func namesOfPromisedFilesDropped(atDestination dropDestination: URL) -> [String]? { nil }
    func enumerateDraggingItems(options enumOpts: NSDraggingItemEnumerationOptions,
                                for view: NSView?, classes classArray: [AnyClass],
                                searchOptions: [NSPasteboard.ReadingOptionKey: Any],
                                using block: @escaping (NSDraggingItem, Int, UnsafeMutablePointer<ObjCBool>) -> Void) {}
    func resetSpringLoading() {}
}

let original = root.appendingPathComponent("download.txt")
try Data("synthetic download".utf8).write(to: original)
let download = DragInfoStub()
defer { download.draggingPasteboard.releaseGlobally() }
download.draggingPasteboard.clearContents()
download.draggingPasteboard.writeObjects([original as NSURL])
check(DropProcessor.handleDrop(sender: download), "NSURL-only download drop accepted")
drain()
check(store.items.first?.fileURLs == [original], "NSURL-only download retains actual local file")
store.items = []
let bitmap = NSBitmapImageRep(bitmapDataPlanes: nil, pixelsWide: 2, pixelsHigh: 2, bitsPerSample: 8, samplesPerPixel: 4, hasAlpha: true, isPlanar: false, colorSpaceName: .deviceRGB, bytesPerRow: 0, bitsPerPixel: 0)!
for x in 0..<2 { for y in 0..<2 { bitmap.setColor(.red, atX: x, y: y) } }
let png = bitmap.representation(using: .png, properties: [:])!
let raw = DragInfoStub()
defer { raw.draggingPasteboard.releaseGlobally() }
let imageItem = NSPasteboardItem()
imageItem.setData(png, forType: .png)
imageItem.setString("https://example.invalid/image.png", forType: .URL)
raw.draggingPasteboard.clearContents()
raw.draggingPasteboard.writeObjects([imageItem])
check(DropProcessor.handleDrop(sender: raw), "Raw image with URL metadata accepted")
drain()
let staged = store.items.first?.fileURLs.first
check(staged?.isFileURL == true && staged.map(ActionExecutor.isStagedFile) == true, "Raw image becomes local staged file, not link")
check(staged.flatMap { $0.isFileURL ? try? Data(contentsOf: $0) : nil } == png, "Raw image bytes preserved")
if let staged, ActionExecutor.isStagedFile(staged) { try? fm.removeItem(at: staged.deletingLastPathComponent()) }
store.items = []
let rawOnly = DragInfoStub()
defer { rawOnly.draggingPasteboard.releaseGlobally() }
rawOnly.draggingPasteboard.clearContents()
rawOnly.draggingPasteboard.setData(png, forType: .png)
check(DropProcessor.handleDrop(sender: rawOnly), "Raw image-only drop accepted")
drain()
let staged2 = store.items.first?.fileURLs.first
check(staged2.flatMap { $0.isFileURL ? try? Data(contentsOf: $0) : nil } == png, "Raw image-only bytes preserved")
if let staged2, ActionExecutor.isStagedFile(staged2) { try? fm.removeItem(at: staged2.deletingLastPathComponent()) }
store.items = []
let mixed = DragInfoStub()
defer { mixed.draggingPasteboard.releaseGlobally() }
let mixedItem = NSPasteboardItem()
mixedItem.setString(original.absoluteString, forType: .fileURL)
mixedItem.setString("public.png", forType: .init("com.apple.pasteboard.promised-file-content-type"))
mixedItem.setData(png, forType: .png)
mixed.draggingPasteboard.clearContents()
mixed.draggingPasteboard.writeObjects([mixedItem])
check(DropProcessor.handleDrop(sender: mixed), "Mixed Chrome-style file/promise/image drop accepted")
drain()
check(store.items.first?.fileURLs == [original] && store.pendingFilePromises == 0, "Existing downloaded file wins over promise and raster preview")
store.items = []
let disguised = DragInfoStub()
defer { disguised.draggingPasteboard.releaseGlobally() }
disguised.draggingPasteboard.clearContents()
disguised.draggingPasteboard.setData(Data("<svg xmlns=\"http://www.w3.org/2000/svg\"><script>never execute</script></svg>".utf8), forType: .png)
check(!DropProcessor.handleDrop(sender: disguised), "Disguised active format rejected without staging")
drain()
check(store.items.isEmpty && store.pendingFilePromises == 0, "Invalid image leaves shelf unchanged")
exit(failures == 0 ? 0 : 1)
