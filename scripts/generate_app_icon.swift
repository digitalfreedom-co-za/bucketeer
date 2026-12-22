#!/usr/bin/env swift

// Run from the repository root with Xcode's Icon Composer installed.
// swift scripts/generate_app_icon.swift [output-directory]

import AppKit

struct Catalog: Decodable {
    struct Slot: Decodable {
        let filename: String
        let size: String
        let scale: String
    }
    let images: [Slot]
}

func fail(_ message: String) -> Never {
    FileHandle.standardError.write(Data("error: \(message)\n".utf8))
    exit(1)
}

let files = FileManager.default
let root = URL(fileURLWithPath: files.currentDirectoryPath)
let catalog = root.appendingPathComponent("Bucketeer/Assets.xcassets/AppIcon.appiconset")
let output = CommandLine.arguments.dropFirst().first.map { URL(fileURLWithPath: $0, relativeTo: root) } ?? catalog
let slots = try JSONDecoder().decode(Catalog.self, from: Data(contentsOf: catalog.appendingPathComponent("Contents.json"))).images
let temporary = files.temporaryDirectory.appendingPathComponent(UUID().uuidString)
try files.createDirectory(at: temporary, withIntermediateDirectories: false)
defer { try? files.removeItem(at: temporary) }
let master = temporary.appendingPathComponent("AppIcon.png")

let xcode = Process()
let pipe = Pipe()
xcode.executableURL = URL(fileURLWithPath: "/usr/bin/xcode-select")
xcode.arguments = ["-p"]
xcode.standardOutput = pipe
try xcode.run()
xcode.waitUntilExit()
guard xcode.terminationStatus == 0 else { fail("Select Xcode with xcode-select first") }
let developer = String(decoding: pipe.fileHandleForReading.readDataToEndOfFile(), as: UTF8.self)
    .trimmingCharacters(in: .newlines)
let renderer = Process()
renderer.executableURL = URL(fileURLWithPath: developer)
    .appendingPathComponent("../Applications/Icon Composer.app/Contents/Executables/ictool")
renderer.arguments = [
    "Bucketeer/AppIcon.icon", "--export-image", "--output-file", master.path,
    "--platform", "macOS", "--rendition", "Default", "--width", "1024", "--height", "1024", "--scale", "1"
]
try renderer.run()
renderer.waitUntilExit()
guard renderer.terminationStatus == 0, let source = NSBitmapImageRep(data: try Data(contentsOf: master))?.cgImage else {
    fail("Icon Composer could not render Bucketeer/AppIcon.icon")
}

guard let space = CGColorSpace(name: CGColorSpace.sRGB) else { fail("Cannot load sRGB") }
try files.createDirectory(at: output, withIntermediateDirectories: true)
for slot in slots {
    guard let points = Int(slot.size.prefix(while: { $0.isNumber })),
          let scale = Int(slot.scale.dropLast()) else { fail("Invalid icon slot: \(slot.filename)") }
    let pixels = points * scale
    guard let canvas = CGContext(
        data: nil, width: pixels, height: pixels, bitsPerComponent: 8, bytesPerRow: 0,
        space: space, bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue
    ) else { fail("Cannot allocate \(slot.filename)") }

    // Composer exports edge to edge. Classic macOS icons include the Dock
    // inset. Give the tiny Finder sizes a slightly larger silhouette.
    let inset = pixels <= 32 ? pixels / 16 : Int((Double(pixels) * 100 / 1024).rounded())
    let side = pixels - 2 * inset
    canvas.interpolationQuality = .high
    canvas.draw(source, in: CGRect(x: inset, y: inset, width: side, height: side))
    guard let image = canvas.makeImage(),
          let png = NSBitmapImageRep(cgImage: image).representation(using: .png, properties: [:]) else {
        fail("Cannot encode \(slot.filename)")
    }
    try png.write(to: output.appendingPathComponent(slot.filename), options: .atomic)
    print("Wrote \(slot.filename) at \(pixels)×\(pixels)")
}
