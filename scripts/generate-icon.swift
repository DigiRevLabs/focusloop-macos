#!/usr/bin/env swift
import AppKit
import CoreGraphics
import Foundation

guard CommandLine.arguments.count >= 2 else {
    fputs("Usage: generate-icon.swift <output-iconset-dir>\n", stderr)
    exit(1)
}

let iconsetURL = URL(fileURLWithPath: CommandLine.arguments[1], isDirectory: true)
try FileManager.default.createDirectory(at: iconsetURL, withIntermediateDirectories: true)

let specs: [(name: String, pixels: Int)] = [
    ("icon_16x16.png", 16),
    ("icon_16x16@2x.png", 32),
    ("icon_32x32.png", 32),
    ("icon_32x32@2x.png", 64),
    ("icon_128x128.png", 128),
    ("icon_128x128@2x.png", 256),
    ("icon_256x256.png", 256),
    ("icon_256x256@2x.png", 512),
    ("icon_512x512.png", 512),
    ("icon_512x512@2x.png", 1024)
]

func renderIcon(size: Int) -> Data {
    let s = CGFloat(size)
    let colorSpace = CGColorSpaceCreateDeviceRGB()
    let bitmapInfo = CGImageAlphaInfo.premultipliedLast.rawValue

    guard let ctx = CGContext(
        data: nil,
        width: size,
        height: size,
        bitsPerComponent: 8,
        bytesPerRow: 0,
        space: colorSpace,
        bitmapInfo: bitmapInfo
    ) else {
        fatalError("Failed to create CGContext")
    }

    ctx.setAllowsAntialiasing(true)
    ctx.setShouldAntialias(true)

    // macOS icon inset (~10% padding for standard Big Sur / Sequoia squircle proportion)
    let pad = s * 0.095
    let rect = CGRect(x: pad, y: pad, width: s - pad * 2, height: s - pad * 2)
    let radius = rect.width * 0.225

    // Background rounded squircle path
    let bgPath = CGPath(roundedRect: rect, cornerWidth: radius, cornerHeight: radius, transform: nil)

    // Subtle drop shadow under icon body
    ctx.saveGState()
    ctx.setShadow(
        offset: CGSize(width: 0, height: -s * 0.015),
        blur: s * 0.035,
        color: CGColor(red: 0, green: 0, blue: 0, alpha: 0.45)
    )
    ctx.addPath(bgPath)
    ctx.setFillColor(CGColor(red: 0.043, green: 0.055, blue: 0.082, alpha: 1))
    ctx.fillPath()
    ctx.restoreGState()

    // Clip to squircle for internal gradients & ring
    ctx.saveGState()
    ctx.addPath(bgPath)
    ctx.clip()

    // Deep obsidian linear gradient
    let bgColors = [
        CGColor(red: 0.090, green: 0.114, blue: 0.165, alpha: 1.0),
        CGColor(red: 0.035, green: 0.045, blue: 0.070, alpha: 1.0)
    ] as CFArray
    if let bgGradient = CGGradient(colorsSpace: colorSpace, colors: bgColors, locations: [0.0, 1.0]) {
        ctx.drawLinearGradient(
            bgGradient,
            start: CGPoint(x: s * 0.5, y: rect.maxY),
            end: CGPoint(x: s * 0.5, y: rect.minY),
            options: []
        )
    }

    // Soft cyan radial glow in center
    let center = CGPoint(x: s * 0.5, y: s * 0.5)
    let glowColors = [
        CGColor(red: 0.0, green: 0.898, blue: 1.0, alpha: 0.24),
        CGColor(red: 0.0, green: 0.898, blue: 1.0, alpha: 0.0)
    ] as CFArray
    if let glow = CGGradient(colorsSpace: colorSpace, colors: glowColors, locations: [0.0, 1.0]) {
        ctx.drawRadialGradient(
            glow,
            startCenter: center,
            startRadius: 0,
            endCenter: center,
            endRadius: rect.width * 0.48,
            options: []
        )
    }

    // Subtle track ring
    let ringRadius = rect.width * 0.295
    let ringWidth = max(1.5, rect.width * 0.088)
    ctx.setLineWidth(ringWidth)
    ctx.setStrokeColor(CGColor(red: 1, green: 1, blue: 1, alpha: 0.10))
    ctx.addArc(center: center, radius: ringRadius, startAngle: 0, endAngle: .pi * 2, clockwise: false)
    ctx.strokePath()

    // Glowing cyan active arc (~75% loop, starting at 12 o'clock going clockwise)
    let startAngle: CGFloat = .pi / 2
    let endAngle: CGFloat = .pi / 2 - (.pi * 1.52)

    ctx.saveGState()
    ctx.setShadow(
        offset: .zero,
        blur: s * 0.06,
        color: CGColor(red: 0.0, green: 0.898, blue: 1.0, alpha: 0.75)
    )
    ctx.setLineCap(.round)
    ctx.setLineWidth(ringWidth)
    ctx.setStrokeColor(CGColor(red: 0.0, green: 0.898, blue: 1.0, alpha: 1.0))
    ctx.addArc(center: center, radius: ringRadius, startAngle: startAngle, endAngle: endAngle, clockwise: true)
    ctx.strokePath()
    ctx.restoreGState()

    // Crisp inner highlight dot (represents focus anchor)
    let dotRadius = max(1.2, rect.width * 0.055)
    ctx.setFillColor(CGColor(red: 0.94, green: 0.98, blue: 1.0, alpha: 0.95))
    ctx.addArc(center: center, radius: dotRadius, startAngle: 0, endAngle: .pi * 2, clockwise: false)
    ctx.fillPath()

    // Subtle glass inner rim highlight
    ctx.addPath(bgPath)
    ctx.setLineWidth(max(1.0, s * 0.008))
    ctx.setStrokeColor(CGColor(red: 1, green: 1, blue: 1, alpha: 0.14))
    ctx.strokePath()

    ctx.restoreGState()

    guard let cgImage = ctx.makeImage() else {
        fatalError("Failed to create CGImage")
    }
    let rep = NSBitmapImageRep(cgImage: cgImage)
    guard let png = rep.representation(using: .png, properties: [:]) else {
        fatalError("Failed to encode PNG")
    }
    return png
}

for spec in specs {
    let data = renderIcon(size: spec.pixels)
    let outURL = iconsetURL.appendingPathComponent(spec.name)
    try data.write(to: outURL)
}

