import AppKit
import AVFoundation
import Darwin
import Foundation

enum Art {
    static let columns = 25
    static let lineCount = 16

    static let idle = [
        "                         ",
        "                         ",
        "                         ",
        "         ###             ",
        "      .'#####'.          ",
        "    /         \\          ",
        "   (  o   o  )~~         ",
        "    |    v    |          ",
        "     \\  \\_/  /           ",
        "        _|:::|_          ",
        "       / |:::| \\         ",
        "        |:::|            ",
        "       /|   |\\           ",
        "      / |   | \\          ",
        "     '  |   |  '         ",
        "         =   =           ",
    ]
    static let bop = [
        "                         ",
        "                         ",
        "                         ",
        "         ###             ",
        "      .'#####'.          ",
        "    /         \\          ",
        "   (  o   o  )~~~        ",
        "    |    v    |          ",
        "     \\  \\_/  /           ",
        "         _|:::|_         ",
        "        / |:::| \\        ",
        "         |:::|           ",
        "        /|   |\\          ",
        "       / |   | \\         ",
        "      '  |   |  '        ",
        "          =   =          ",
    ]
    static let jump = [
        "                         ",
        "   \\\\    ###       //    ",
        "      .'#####'.          ",
        "    /         \\          ",
        "   (  ^   ^  )~~~        ",
        "    |    w    |          ",
        "     \\  \\_/  /           ",
        "       \\|:::|/           ",
        "      / |:::| \\          ",
        "     (  |:::|  )         ",
        "        |:::|            ",
        "      / \\   / \\          ",
        "     (    v    )         ",
        "                         ",
        "                         ",
        "                         ",
    ]
    static let waveLow = [
        "                         ",
        "                         ",
        "                         ",
        "         ###             ",
        "      .'#####'.          ",
        "    /         \\          ",
        "   (  o   o  )~~         ",
        "    |    v    |          ",
        "     \\  \\_/  /           ",
        "        _|:::|_          ",
        "       / |:::| \\         ",
        "        |:::|  \\         ",
        "       /|   |   \\        ",
        "      / |   |            ",
        "     '  |   |  '         ",
        "         =   =           ",
    ]
    static let waveMid = [
        "                         ",
        "                         ",
        "                         ",
        "         ###             ",
        "      .'#####'.   *      ",
        "    /         \\  /       ",
        "   (  ^   ^  )~~  /      ",
        "    |    w    |    /     ",
        "     \\  \\_/  /           ",
        "        _|:::|_          ",
        "       / |:::| \\         ",
        "        |:::|            ",
        "       /|   |\\           ",
        "      / |   | \\          ",
        "     '  |   |  '         ",
        "         =   =           ",
    ]
    static let waveHigh = [
        "                         ",
        "                   *     ",
        "                  /      ",
        "         ###     /       ",
        "      .'#####'. /        ",
        "    /         \\  /       ",
        "   (  ^   ^  )~~~        ",
        "    |    w    |          ",
        "     \\  \\_/  /           ",
        "        _|:::|_          ",
        "       / |:::| \\         ",
        "        |:::|            ",
        "       /|   |\\           ",
        "      / |   | \\          ",
        "     '  |   |  '         ",
        "         =   =           ",
    ]

    static func color(for character: Character) -> NSColor {
        switch character {
        case "#": return NSColor(srgbRed: 1.00, green: 0.28, blue: 0.55, alpha: 1)
        case "~": return NSColor(srgbRed: 1.00, green: 0.62, blue: 0.80, alpha: 1)
        case ":": return NSColor(srgbRed: 0.62, green: 0.42, blue: 1.00, alpha: 1)
        case "o", "O", "^", "-": return NSColor(srgbRed: 0.86, green: 0.98, blue: 1.00, alpha: 1)
        case "v", "w", "u", "n", ".": return NSColor(srgbRed: 1.00, green: 0.35, blue: 0.55, alpha: 1)
        case "=": return NSColor(srgbRed: 1.00, green: 0.74, blue: 0.86, alpha: 1)
        case "+", "*": return NSColor(srgbRed: 1.00, green: 0.88, blue: 0.35, alpha: 1)
        default: return NSColor(srgbRed: 1.00, green: 0.96, blue: 0.91, alpha: 1)
        }
    }
}

struct PoseStep {
    var frame: String
    var hold: Double
    var mirrored: Bool
}

final class PoseBook {
    private var frames: [String: [String]] = [:]

    func load(from root: URL) {
        let url = root.appendingPathComponent("Support/poses.json")
        guard let data = try? Data(contentsOf: url),
              let decoded = try? JSONDecoder().decode([String: [String]].self, from: data) else { return }
        frames = decoded
    }

    func rows(named name: String, mirrored flip: Bool) -> [String]? {
        guard let rows = frames[name] else { return nil }
        return flip ? Self.mirrored(rows) : rows
    }

    func steps(for name: String) -> (fps: Double, steps: [PoseStep])? {
        switch name {
        case "spin":
            return (11, [
                PoseStep(frame: "groove", hold: 1.2, mirrored: false),
                PoseStep(frame: "turn", hold: 1, mirrored: false),
                PoseStep(frame: "side", hold: 1, mirrored: false),
                PoseStep(frame: "back", hold: 1.5, mirrored: false),
                PoseStep(frame: "side", hold: 1, mirrored: true),
                PoseStep(frame: "turn", hold: 1, mirrored: true),
            ])
        case "dance":
            return (7, [
                PoseStep(frame: "sway", hold: 2, mirrored: false),
                PoseStep(frame: "groove", hold: 1, mirrored: false),
                PoseStep(frame: "sway", hold: 2, mirrored: true),
                PoseStep(frame: "groove", hold: 1, mirrored: false),
                PoseStep(frame: "rise", hold: 1, mirrored: false),
                PoseStep(frame: "up", hold: 2, mirrored: false),
                PoseStep(frame: "crouch", hold: 1, mirrored: false),
                PoseStep(frame: "jump", hold: 2, mirrored: false),
                PoseStep(frame: "land", hold: 1, mirrored: false),
                PoseStep(frame: "kickPrep", hold: 1, mirrored: false),
                PoseStep(frame: "kick", hold: 2, mirrored: false),
                PoseStep(frame: "kickPrep", hold: 1, mirrored: true),
                PoseStep(frame: "kick", hold: 2, mirrored: true),
            ])
        case "walk":
            return (6.5, [
                PoseStep(frame: "stepL", hold: 1.35, mirrored: false),
                PoseStep(frame: "stepP", hold: 0.85, mirrored: false),
                PoseStep(frame: "stepL", hold: 1.35, mirrored: true),
                PoseStep(frame: "stepP", hold: 0.85, mirrored: false),
            ])
        case "sit":
            return (1.2, [
                PoseStep(frame: "sit", hold: 2.4, mirrored: false),
                PoseStep(frame: "sit2", hold: 0.45, mirrored: false),
                PoseStep(frame: "sit", hold: 1.6, mirrored: false),
            ])
        case "wave":
            return (6, [
                PoseStep(frame: "waveLow", hold: 0.8, mirrored: false),
                PoseStep(frame: "waveMid", hold: 0.55, mirrored: false),
                PoseStep(frame: "waveHigh", hold: 1.7, mirrored: false),
                PoseStep(frame: "waveMid", hold: 0.55, mirrored: false),
            ])
        case "jump":
            return (8, [
                PoseStep(frame: "crouch", hold: 1, mirrored: false),
                PoseStep(frame: "jump", hold: 2, mirrored: false),
                PoseStep(frame: "land", hold: 1, mirrored: false),
            ])
        case "backflip":
            return (8, [
                PoseStep(frame: "flipLean", hold: 1, mirrored: false),
                PoseStep(frame: "flipTuck", hold: 1.2, mirrored: false),
                PoseStep(frame: "flipOver", hold: 1.4, mirrored: false),
                PoseStep(frame: "land", hold: 1, mirrored: false),
            ])
        default:
            return nil
        }
    }

    private static func mirrored(_ rows: [String]) -> [String] {
        let swap: [Character: Character] = ["\\": "/", "/": "\\", "(": ")", ")": "(", "<": ">", ">": "<"]
        return rows.map { row in
            String(row.reversed().map { swap[$0] ?? $0 })
        }
    }
}

enum WindowMap {
    static func emptyOrigin(for size: NSSize, around current: NSRect, on screen: NSScreen, frontPID: pid_t?) -> (NSPoint, Bool) {
        let visible = screen.visibleFrame
        let behind = windowBehind(current)
        let focused = frontPID.flatMap { focusedWindow(pid: $0) }
        guard let obstacle = behind ?? focused else {
            return (NSPoint(x: visible.minX + 12, y: visible.minY), false)
        }
        var best = current.origin
        var bestScore = -Double.greatestFiniteMagnitude
        let step: CGFloat = 28
        var y = visible.minY
        while y <= visible.maxY - size.height {
            var x = visible.minX
            while x <= visible.maxX - size.width {
                let spot = NSRect(x: x, y: y, width: size.width, height: size.height)
                let overlap = spot.intersection(obstacle).area
                let moved = hypot(spot.midX - current.midX, spot.midY - current.midY)
                if moved < 48 { x += step; continue }
                let score = (overlap > 1 ? -overlap : 1_000_000) - moved
                if score > bestScore {
                    bestScore = score
                    best = spot.origin
                }
                x += step
            }
            y += step
        }
        return (best, true)
    }

    private static func windowBehind(_ current: NSRect) -> NSRect? {
        otherWindows(excluding: ProcessInfo.processInfo.processIdentifier)
            .first { $0.intersects(current.insetBy(dx: 24, dy: 24)) }
    }

    static func askToSeeWindows() {
        let key = kAXTrustedCheckOptionPrompt.takeUnretainedValue() as String
        let options = [key: true] as CFDictionary
        _ = AXIsProcessTrustedWithOptions(options)
    }

    private static func focusedWindow(pid: pid_t) -> NSRect? {
        let app = AXUIElementCreateApplication(pid)
        var ref: CFTypeRef?
        if AXUIElementCopyAttributeValue(app, kAXFocusedWindowAttribute as CFString, &ref) == .success,
           let ref,
           CFGetTypeID(ref) == AXUIElementGetTypeID(),
           let frame = frame(of: ref as! AXUIElement) {
            return frame
        }
        return cgFrontWindow(pid: pid)
    }

    private static func frame(of element: AXUIElement) -> NSRect? {
        guard let point = value(element, kAXPositionAttribute, .cgPoint) as CGPoint?,
              let size = value(element, kAXSizeAttribute, .cgSize) as CGSize? else { return nil }
        let top = NSScreen.screens.map(\.frame.maxY).max() ?? 0
        return NSRect(x: point.x, y: top - point.y - size.height, width: size.width, height: size.height)
    }

    private static func value<T>(_ element: AXUIElement, _ attribute: String, _ type: AXValueType) -> T? {
        var ref: CFTypeRef?
        guard AXUIElementCopyAttributeValue(element, attribute as CFString, &ref) == .success,
              let ref,
              CFGetTypeID(ref) == AXValueGetTypeID() else { return nil }
        var result = UnsafeMutablePointer<T>.allocate(capacity: 1)
        defer { result.deallocate() }
        guard AXValueGetValue(ref as! AXValue, type, result) else { return nil }
        return result.pointee
    }

    private static func cgFrontWindow(pid: pid_t) -> NSRect? {
        guard let info = CGWindowListCopyWindowInfo([.optionOnScreenOnly, .excludeDesktopElements], kCGNullWindowID) as? [[String: Any]] else {
            return nil
        }
        let top = NSScreen.screens.map(\.frame.maxY).max() ?? 0
        for window in info {
            let owner = (window[kCGWindowOwnerPID as String] as? NSNumber)?.int32Value ?? -1
            if owner != pid { continue }
            let layer = (window[kCGWindowLayer as String] as? NSNumber)?.intValue ?? 0
            if layer != 0 { continue }
            guard let raw = window[kCGWindowBounds as String] as? [String: Any] else { continue }
            var bounds = CGRect.zero
            guard CGRectMakeWithDictionaryRepresentation(raw as CFDictionary, &bounds),
                  bounds.width >= 80, bounds.height >= 48 else { continue }
            return NSRect(
                x: bounds.origin.x,
                y: top - bounds.origin.y - bounds.height,
                width: bounds.width,
                height: bounds.height
            )
        }
        return nil
    }

    private static func otherWindows(excluding pid: pid_t) -> [NSRect] {
        guard let info = CGWindowListCopyWindowInfo([.optionOnScreenOnly, .excludeDesktopElements], kCGNullWindowID) as? [[String: Any]] else {
            return []
        }
        let top = NSScreen.screens.map(\.frame.maxY).max() ?? 0
        var rects: [NSRect] = []
        for window in info {
            let owner = (window[kCGWindowOwnerPID as String] as? NSNumber)?.int32Value ?? -1
            if owner == pid { continue }
            let layer = (window[kCGWindowLayer as String] as? NSNumber)?.intValue ?? 0
            if layer != 0 { continue }
            let alpha = window[kCGWindowAlpha as String] as? Double ?? 1
            if alpha < 0.05 { continue }
            guard let raw = window[kCGWindowBounds as String] as? [String: Any] else { continue }
            var bounds = CGRect.zero
            guard CGRectMakeWithDictionaryRepresentation(raw as CFDictionary, &bounds),
                  bounds.width >= 80, bounds.height >= 48 else { continue }
            rects.append(NSRect(
                x: bounds.origin.x,
                y: top - bounds.origin.y - bounds.height,
                width: bounds.width,
                height: bounds.height
            ))
        }
        return rects
    }
}

private extension NSRect {
    var area: Double { Double(width * height) }

    func clearance(to other: NSRect) -> Double {
        if intersects(other) { return 0 }
        let dx = max(0, max(other.minX - maxX, minX - other.maxX))
        let dy = max(0, max(other.minY - maxY, minY - other.maxY))
        return Double(hypot(dx, dy))
    }
}

struct Face {
    var left: Character
    var right: Character
    var nose: Character
    var mouth: String
}

func setEyes(_ line: String, _ left: Character, _ right: Character) -> String {
    guard let open = line.firstIndex(of: "("), let close = line.firstIndex(of: ")"), open < close else {
        return line
    }
    var chars = Array(line[line.index(after: open)..<close])
    let eyes: Set<Character> = ["o", "O", "^", "-", "x", "~", "."]
    var placed = 0
    for index in chars.indices where eyes.contains(chars[index]) && placed < 2 {
        chars[index] = placed == 0 ? left : right
        placed += 1
    }
    return String(line[..<line.index(after: open)]) + String(chars) + String(line[close...])
}

func setNose(_ line: String, _ nose: Character) -> String {
    guard let index = line.firstIndex(where: { $0 == "v" || $0 == "w" }) else { return line }
    var chars = Array(line)
    chars[line.distance(from: line.startIndex, to: index)] = nose
    return String(chars)
}

func setMouth(_ line: String, _ mouth: String) -> String {
    guard let range = line.range(of: "\\_/") else { return line }
    return line.replacingCharacters(in: range, with: mouth)
}

func mouthShape(level: Double, flap: Double) -> String {
    if level < 0.018 { return "\\_/" }
    let shapes = [" . ", " - ", " u ", " o ", " O ", "===", "\\O/"]
    let energy = min(1, (level - 0.018) / 0.16)
    var index = Int((energy * Double(shapes.count - 2)).rounded())
    if flap > 0.55 && index > 0 { index -= 1 }
    if flap < 0.2 && index < shapes.count - 1 { index += 1 }
    return shapes[max(0, min(shapes.count - 1, index))]
}

func expression(state: String, mood: String, speaking: Bool, blink: Bool) -> Face {
    if blink && !speaking {
        return Face(left: "-", right: "-", nose: "v", mouth: "\\_/")
    }
    if speaking {
        let base: (Character, Character, Character)
        switch mood {
        case "question": base = ("O", "o", "v")
        case "pleased": base = ("^", "^", "v")
        case "concerned": base = ("o", "o", "w")
        default: base = ("o", "o", "v")
        }
        return Face(left: base.0, right: base.1, nose: base.2, mouth: " o ")
    }
    if state == "thinking" {
        return Face(left: "-", right: "o", nose: "w", mouth: " - ")
    }
    if state == "listening" {
        return Face(left: "^", right: "^", nose: "v", mouth: " . ")
    }
    switch mood {
    case "pleased":
        return Face(left: "^", right: "^", nose: "v", mouth: " u ")
    case "concerned":
        return Face(left: "o", right: "o", nose: "w", mouth: " n ")
    case "question":
        return Face(left: "O", right: "o", nose: "v", mouth: " o ")
    default:
        return Face(left: "o", right: "o", nose: "v", mouth: "\\_/")
    }
}

func compose(body: [String], face: Face) -> [String] {
    var rows = body
    guard rows.count > 8 else { return rows }
    rows[6] = setEyes(rows[6], face.left, face.right)
    rows[7] = setNose(rows[7], face.nose)
    rows[8] = setMouth(rows[8], face.mouth)
    return rows
}

struct Metrics {
    var fontSize: CGFloat
    var font: NSFont
    var charWidth: CGFloat
    var lineHeight: CGFloat
    var padX: CGFloat
    var padTop: CGFloat
    var padBottom: CGFloat

    init(fontSize: CGFloat) {
        self.fontSize = fontSize
        let font = NSFont(name: "Menlo-Bold", size: fontSize)
            ?? NSFont.monospacedSystemFont(ofSize: fontSize, weight: .bold)
        self.font = font
        charWidth = ceil(("M" as NSString).size(withAttributes: [.font: font]).width)
        lineHeight = ceil((font.ascender - font.descender) * 0.94)
        padX = max(14, fontSize * 0.8)
        padTop = ceil(lineHeight * 1.15)
        padBottom = max(48, fontSize * 1.8)
    }

    var windowSize: NSSize {
        NSSize(
            width: padX * 2 + charWidth * CGFloat(Art.columns),
            height: padTop + lineHeight * CGFloat(Art.lineCount) + padBottom
        )
    }
}

enum Painter {
    static func bannerFont(metrics: Metrics) -> NSFont {
        NSFont(name: "Menlo-Bold", size: max(11, metrics.fontSize * 0.42)) ?? metrics.font
    }

    static func wrap(_ text: String, width: CGFloat, font: NSFont) -> [String] {
        let words = text.split(separator: " ", omittingEmptySubsequences: true).map(String.init)
        guard !words.isEmpty, width > 8 else { return text.isEmpty ? [] : [text] }
        var lines: [String] = []
        var current = ""
        for word in words {
            let trial = current.isEmpty ? word : current + " " + word
            let trialWidth = (trial as NSString).size(withAttributes: [.font: font]).width
            if trialWidth <= width || current.isEmpty {
                current = trial
            } else {
                lines.append(current)
                current = word
            }
        }
        if !current.isEmpty { lines.append(current) }
        return lines
    }

    static func draw(rows: [String], metrics: Metrics, origin: NSPoint, canvas: NSSize, shadowAlpha: CGFloat, banner: [String]) {
        if shadowAlpha > 0.02 {
            let width = canvas.width * 0.38
            let rect = NSRect(
                x: origin.x + (canvas.width - width) / 2,
                y: origin.y + 3,
                width: width,
                height: max(7, metrics.fontSize * 0.32)
            )
            NSColor.black.withAlphaComponent(0.22 * shadowAlpha).setFill()
            NSBezierPath(ovalIn: rect).fill()
        }
        let outline = max(1, metrics.fontSize / 16)
        for (row, line) in rows.enumerated() {
            let rowTop = origin.y + canvas.height - metrics.padTop - CGFloat(row) * metrics.lineHeight
            let baselineY = rowTop - metrics.font.ascender
            for (column, character) in line.enumerated() where character != " " {
                glyph(
                    character,
                    at: NSPoint(x: origin.x + metrics.padX + CGFloat(column) * metrics.charWidth, y: baselineY),
                    font: metrics.font,
                    outline: outline
                )
            }
        }
        let font = bannerFont(metrics: metrics)
        let lineHeight = font.ascender - font.descender + 2
        for (index, line) in banner.enumerated() {
            let text = line as NSString
            let size = text.size(withAttributes: [.font: font])
            let baseline = NSPoint(
                x: origin.x + (canvas.width - size.width) / 2,
                y: origin.y + canvas.height - 2 - font.ascender - CGFloat(index) * lineHeight
            )
            text.draw(at: baseline, withAttributes: [
                .font: font,
                .foregroundColor: Art.color(for: "*"),
            ])
        }
    }

    static func glyph(_ character: Character, at baseline: NSPoint, font: NSFont, outline: CGFloat) {
        let text = String(character) as NSString
        let fill = Art.color(for: character)
        for (dx, dy) in outlineOffsets(outline) {
            text.draw(
                at: NSPoint(x: baseline.x + dx, y: baseline.y + dy),
                withAttributes: [.font: font, .foregroundColor: NSColor.black.withAlphaComponent(0.92)]
            )
        }
        text.draw(at: baseline, withAttributes: [.font: font, .foregroundColor: fill])
    }

    private static func outlineOffsets(_ distance: CGFloat) -> [(CGFloat, CGFloat)] {
        [
            (-distance, 0), (distance, 0), (0, -distance), (0, distance),
            (-distance, -distance), (distance, -distance),
            (-distance, distance), (distance, distance),
        ]
    }
}

final class SpriteView: NSView {
    var metrics = Metrics(fontSize: 20)
    var rows: [String] = Art.idle
    var shadowAlpha: CGFloat = 1
    var banner: [String] = []
    var mouseIsDown = false
    var micMuted = false
    var micLevel = 0.0
    var micGranted = false
    var onClick: (() -> Void)?
    var onMic: (() -> Void)?
    var onRightClick: ((NSEvent) -> Void)?
    var onDrag: ((NSPoint) -> Void)?
    var onDragEnd: (() -> Void)?
    private var dragAnchor: NSPoint?
    private var windowAnchor: NSPoint?
    private var dragged = false
    private var micPress = false

    var micRect: NSRect {
        NSRect(x: (bounds.width - 96) / 2, y: 8, width: 96, height: 28)
    }

    override var isOpaque: Bool { false }
    override func acceptsFirstMouse(for event: NSEvent?) -> Bool { true }

    override func draw(_ dirtyRect: NSRect) {
        Painter.draw(rows: rows, metrics: metrics, origin: .zero, canvas: bounds.size, shadowAlpha: shadowAlpha, banner: banner)
        let rect = micRect
        let path = NSBezierPath(roundedRect: rect, xRadius: 14, yRadius: 14)
        let fill: NSColor
        if !micGranted {
            fill = NSColor(srgbRed: 0.35, green: 0.28, blue: 0.32, alpha: 0.95)
        } else if micMuted {
            fill = NSColor(srgbRed: 0.55, green: 0.16, blue: 0.28, alpha: 0.95)
        } else {
            let hot = min(1, micLevel * 8)
            fill = NSColor(srgbRed: 1, green: 0.35 + 0.4 * hot, blue: 0.55, alpha: 0.95)
        }
        fill.setFill()
        path.fill()
        NSColor.white.withAlphaComponent(0.9).setStroke()
        path.lineWidth = 1
        path.stroke()
        let label = (micGranted ? (micMuted ? "Muted" : "Mic") : "Allow mic") as NSString
        let font = NSFont(name: "Menlo-Bold", size: 12) ?? NSFont.systemFont(ofSize: 12, weight: .bold)
        let size = label.size(withAttributes: [.font: font])
        label.draw(
            at: NSPoint(x: rect.midX - size.width / 2, y: rect.midY - size.height / 2),
            withAttributes: [.font: font, .foregroundColor: NSColor.white]
        )
    }

    func containsInk(at point: NSPoint) -> Bool {
        if micRect.contains(point) { return true }
        let fromTop = bounds.height - point.y
        let row = Int(floor((fromTop - metrics.padTop) / metrics.lineHeight))
        let column = Int(floor((point.x - metrics.padX) / metrics.charWidth))
        for rowOffset in -1...1 {
            for columnOffset in -1...1 where ink(row: row + rowOffset, column: column + columnOffset) {
                return true
            }
        }
        return false
    }

    private func ink(row: Int, column: Int) -> Bool {
        guard rows.indices.contains(row), column >= 0 else { return false }
        let line = rows[row]
        guard column < line.count else { return false }
        let index = line.index(line.startIndex, offsetBy: column)
        return line[index] != " "
    }

    override func mouseDown(with event: NSEvent) {
        let point = convert(event.locationInWindow, from: nil)
        mouseIsDown = true
        dragged = false
        micPress = micRect.contains(point)
        if micPress { return }
        dragAnchor = NSEvent.mouseLocation
        windowAnchor = window?.frame.origin
    }

    override func mouseDragged(with event: NSEvent) {
        if micPress { return }
        guard let dragAnchor, let windowAnchor else { return }
        let now = NSEvent.mouseLocation
        let dx = now.x - dragAnchor.x
        let dy = now.y - dragAnchor.y
        if abs(dx) + abs(dy) > 4 { dragged = true }
        if dragged { onDrag?(NSPoint(x: windowAnchor.x + dx, y: windowAnchor.y + dy)) }
    }

    override func mouseUp(with event: NSEvent) {
        mouseIsDown = false
        if micPress {
            micPress = false
            onMic?()
        } else if dragged {
            onDragEnd?()
        } else {
            onClick?()
        }
        dragAnchor = nil
        windowAnchor = nil
    }

    override func rightMouseDown(with event: NSEvent) {
        onRightClick?(event)
    }
}

final class PetPanel: NSPanel {
    override var canBecomeKey: Bool { false }
    override var canBecomeMain: Bool { false }
}

struct VoiceFrame {
    var mouth = 0.0
    var state = "connecting"
    var mood = "neutral"
    var caption = ""
    var status = "starting"
    var animation = ""
}

final class MicCapture {
    private let queue = DispatchQueue(label: "mira.mic")
    private let speakerQueue = DispatchQueue(label: "mira.speaker")
    private let lock = NSLock()
    private var socketFd: Int32 = -1
    private var speakerFd: Int32 = -1
    private var pending = Data()
    private var engine: AVAudioEngine?
    private var player: AVAudioPlayerNode?
    private var _level = 0.0
    var muted = false
    private(set) var granted = false
    var onStatus: ((String) -> Void)?

    var level: Double {
        lock.lock()
        defer { lock.unlock() }
        return _level
    }

    func requestAccess() {
        NSApp.activate(ignoringOtherApps: true)
        AVCaptureDevice.requestAccess(for: .audio) { [weak self] ok in
            DispatchQueue.main.async {
                guard let self else { return }
                self.granted = ok
                if ok {
                    self.startEngine()
                    self.onStatus?("microphone on")
                } else {
                    self.onStatus?("turn on Mira in Microphone")
                }
            }
        }
    }

    func connect(port: Int) {
        queue.async { [weak self] in
            guard let self else { return }
            if self.socketFd >= 0 {
                close(self.socketFd)
                self.socketFd = -1
            }
            let fd = socket(AF_INET, SOCK_STREAM, 0)
            guard fd >= 0 else { return }
            var addr = sockaddr_in()
            addr.sin_len = UInt8(MemoryLayout<sockaddr_in>.size)
            addr.sin_family = sa_family_t(AF_INET)
            addr.sin_port = in_port_t(port).bigEndian
            addr.sin_addr.s_addr = inet_addr("127.0.0.1")
            let connected = withUnsafePointer(to: &addr) {
                $0.withMemoryRebound(to: sockaddr.self, capacity: 1) {
                    Darwin.connect(fd, $0, socklen_t(MemoryLayout<sockaddr_in>.size))
                }
            }
            if connected == 0 {
                self.socketFd = fd
            } else {
                close(fd)
            }
        }
    }

    func connectSpeaker(port: Int) {
        speakerQueue.async { [weak self] in
            guard let self else { return }
            if self.speakerFd >= 0 {
                close(self.speakerFd)
                self.speakerFd = -1
            }
            let fd = socket(AF_INET, SOCK_STREAM, 0)
            guard fd >= 0 else { return }
            var addr = sockaddr_in()
            addr.sin_len = UInt8(MemoryLayout<sockaddr_in>.size)
            addr.sin_family = sa_family_t(AF_INET)
            addr.sin_port = in_port_t(port).bigEndian
            addr.sin_addr.s_addr = inet_addr("127.0.0.1")
            let connected = withUnsafePointer(to: &addr) {
                $0.withMemoryRebound(to: sockaddr.self, capacity: 1) {
                    Darwin.connect(fd, $0, socklen_t(MemoryLayout<sockaddr_in>.size))
                }
            }
            guard connected == 0 else {
                close(fd)
                return
            }
            self.speakerFd = fd
            self.readSpeaker()
        }
    }

    func stop() {
        engine?.stop()
        engine = nil
        queue.async { [weak self] in
            guard let self, self.socketFd >= 0 else { return }
            close(self.socketFd)
            self.socketFd = -1
        }
        if speakerFd >= 0 {
            close(speakerFd)
            speakerFd = -1
        }
    }

    private func startEngine() {
        let engine = AVAudioEngine()
        let input = engine.inputNode
        let format = input.outputFormat(forBus: 0)
        guard format.sampleRate > 0, format.channelCount > 0 else {
            onStatus?("no microphone")
            return
        }
        let note = "input \(format.sampleRate) Hz \(format.channelCount) ch\n"
        try? note.write(toFile: "/tmp/mira-mic.log", atomically: true, encoding: .utf8)
        input.installTap(onBus: 0, bufferSize: 1024, format: format) { [weak self] buffer, _ in
            self?.convert(buffer)
        }
        do {
            try engine.start()
            self.engine = engine
        } catch {
            onStatus?(error.localizedDescription)
        }
    }

    private func convert(_ buffer: AVAudioPCMBuffer) {
        let inRate = buffer.format.sampleRate
        let frames = Int(buffer.frameLength)
        guard frames > 0, inRate > 0 else { return }
        var mono = [Float](repeating: 0, count: frames)
        let channels = max(1, Int(buffer.format.channelCount))
        if let data = buffer.floatChannelData {
            if buffer.format.isInterleaved {
                let stride = max(1, channels)
                for index in 0..<frames { mono[index] = data[0][index * stride] }
            } else {
                for index in 0..<frames { mono[index] = data[0][index] }
            }
        } else if let data = buffer.int16ChannelData {
            for index in 0..<frames { mono[index] = Float(data[0][index]) / 32768 }
        } else {
            return
        }

        let outCount = max(1, Int((Double(frames) * 48000.0 / inRate).rounded()))
        var pcm = [Int16](repeating: 0, count: outCount)
        var sum = 0.0
        if muted {
            // silence while muted
        } else {
            for index in 0..<outCount {
                let position = Double(index) * inRate / 48000.0
                let left = min(frames - 1, Int(position))
                let right = min(frames - 1, left + 1)
                let fraction = Float(position - Double(left))
                let sample = max(-1, min(1, mono[left] * (1 - fraction) + mono[right] * fraction))
                pcm[index] = Int16(sample * 32767)
                sum += Double(sample) * Double(sample)
            }
            let rms = (sum / Double(outCount)).squareRoot()
            lock.lock()
            _level = _level * 0.6 + rms * 0.4
            lock.unlock()
        }
        pcm.withUnsafeBufferPointer { pointer in
            let data = Data(buffer: pointer)
            queue.async { [weak self] in
                self?.send(data)
            }
        }
    }

    private func readSpeaker() {
        guard let playFormat = AVAudioFormat(commonFormat: .pcmFormatFloat32, sampleRate: 48000, channels: 1, interleaved: false) else { return }
        var raw = [UInt8](repeating: 0, count: 960)
        while speakerFd >= 0 {
            var got = 0
            while got < raw.count {
                let readCount = read(speakerFd, &raw[got], raw.count - got)
                if readCount <= 0 { return }
                got += readCount
            }
            guard let buffer = AVAudioPCMBuffer(pcmFormat: playFormat, frameCapacity: 480) else { continue }
            buffer.frameLength = 480
            raw.withUnsafeBytes { bytes in
                let samples = bytes.bindMemory(to: Int16.self)
                let destination = buffer.floatChannelData![0]
                for index in 0..<480 {
                    destination[index] = Float(samples[index]) / 32768
                }
            }
            player?.scheduleBuffer(buffer)
        }
    }

    private func send(_ bytes: Data) {
        if pending.count > 48000 {
            pending.removeFirst(pending.count - 48000)
        }
        pending.append(bytes)
        let chunk = 960
        while pending.count >= chunk {
            let piece = pending.prefix(chunk)
            pending.removeFirst(chunk)
            guard socketFd >= 0 else { continue }
            piece.withUnsafeBytes { raw in
                guard let base = raw.baseAddress else { return }
                var sent = 0
                while sent < chunk {
                    let wrote = write(socketFd, base.advanced(by: sent), chunk - sent)
                    if wrote <= 0 { break }
                    sent += wrote
                }
            }
        }
    }
}

final class VoiceBridge {
    private var process: Process?
    private var input: FileHandle?
    private let mic = MicCapture()
    private var connectedPort = 0
    private var connectedSpeaker = 0
    private(set) var muted = false
    var onFrame: ((VoiceFrame) -> Void)?

    var micLevel: Double { muted ? 0 : mic.level }
    var micGranted: Bool { mic.granted }

    func start(in directory: URL) {
        mic.onStatus = { [weak self] text in
            self?.onFrame?(VoiceFrame(status: text))
        }
        mic.requestAccess()
        let python = directory.appendingPathComponent(".venv/bin/python")
        let script = directory.appendingPathComponent("desktop_voice.py")
        guard FileManager.default.isExecutableFile(atPath: python.path),
              FileManager.default.fileExists(atPath: script.path) else {
            onFrame?(VoiceFrame(status: "voice script missing"))
            return
        }
        let process = Process()
        process.executableURL = python
        process.arguments = [script.path]
        process.currentDirectoryURL = directory
        var environment = ProcessInfo.processInfo.environment
        environment["PYTHONUNBUFFERED"] = "1"
        process.environment = environment
        let output = Pipe()
        let input = Pipe()
        process.standardOutput = output
        process.standardInput = input
        let logPath = "/tmp/mira-voice.log"
        FileManager.default.createFile(atPath: logPath, contents: nil)
        process.standardError = (try? FileHandle(forWritingTo: URL(fileURLWithPath: logPath))) ?? FileHandle.nullDevice
        self.process = process
        self.input = input.fileHandleForWriting
        output.fileHandleForReading.readabilityHandler = { [weak self] handle in
            let data = handle.availableData
            guard !data.isEmpty, let text = String(data: data, encoding: .utf8) else { return }
            self?.consume(text)
        }
        do {
            try process.run()
        } catch {
            onFrame?(VoiceFrame(status: error.localizedDescription))
        }
    }

    func toggleMute() {
        if !mic.granted {
            mic.requestAccess()
            return
        }
        muted.toggle()
        mic.muted = muted
        let line = (muted ? "mute\n" : "unmute\n").data(using: .utf8)
        if let line { input?.write(line) }
    }

    func stop() {
        mic.stop()
        process?.terminate()
        process = nil
    }

    private var buffer = ""

    private func consume(_ text: String) {
        buffer += text
        while let newline = buffer.firstIndex(of: "\n") {
            let line = String(buffer[..<newline])
            buffer = String(buffer[buffer.index(after: newline)...])
            guard let data = line.data(using: .utf8),
                  let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any] else { continue }
            var frame = VoiceFrame()
            frame.mouth = json["mouth"] as? Double ?? 0
            frame.state = json["state"] as? String ?? "idle"
            frame.mood = json["mood"] as? String ?? "neutral"
            frame.caption = json["caption"] as? String ?? ""
            frame.status = json["status"] as? String ?? ""
            frame.animation = json["animation"] as? String ?? ""
            let port = (json["audioPort"] as? NSNumber)?.intValue ?? 0
            let speaker = (json["speakerPort"] as? NSNumber)?.intValue ?? 0
            DispatchQueue.main.async { [weak self] in
                guard let self else { return }
                if port > 0, port != self.connectedPort {
                    self.connectedPort = port
                    self.mic.connect(port: port)
                }
                if speaker > 0, speaker != self.connectedSpeaker {
                    self.connectedSpeaker = speaker
                    self.mic.connectSpeaker(port: speaker)
                }
                self.onFrame?(frame)
            }
        }
    }
}

final class AppDelegate: NSObject, NSApplicationDelegate, NSMenuDelegate {
    private var panel: PetPanel?
    private var sprite: SpriteView?
    private var timer: Timer?
    private var statusItem: NSStatusItem?
    private let voice = VoiceBridge()
    private var voiceFrame = VoiceFrame()
    private var sizeIndex = 1
    private let sizes: [(String, CGFloat)] = [("Small", 14), ("Medium", 20), ("Large", 28)]
    private var lastTick = 0.0
    private var time = 0.0
    private var velocityY: CGFloat = 0
    private var airborne = true
    private var dragging = false
    private var blink = false
    private var nextBlink = 2.4
    private var flap = 0.0
    private var waveTime = 0.0
    private let poses = PoseBook()
    private var currentAct = ""
    private var poseIndex = 0
    private var poseTime = 0.0
    private var facingLeft = false
    private var lastOtherPID: pid_t?
    private var asideArmed = false
    private var clearTarget: NSPoint?
    private var sawOtherWindows = true
    private var strideDistance: CGFloat = 0

    func applicationDidFinishLaunching(_ notification: Notification) {
        installStatusItem()
        installWindow()
        voice.onFrame = { [weak self] frame in
            self?.voiceFrame = frame
        }
        let root = projectRoot()
        poses.load(from: root)
        NSApp.activate(ignoringOtherApps: true)
        voice.start(in: root)
        let timer = Timer(timeInterval: 1.0 / 30.0, repeats: true) { [weak self] _ in
            self?.tick()
        }
        RunLoop.main.add(timer, forMode: .common)
        self.timer = timer
        fputs("Mira is on your desktop. Right-click her, or use the M menu, to quit.\n", stderr)
    }

    func applicationWillTerminate(_ notification: Notification) {
        voice.stop()
    }

    private func installStatusItem() {
        let item = NSStatusBar.system.statusItem(withLength: NSStatusItem.squareLength)
        item.button?.title = "M"
        item.button?.toolTip = "Mira"
        let menu = NSMenu()
        menu.delegate = self
        item.menu = menu
        statusItem = item
        rebuild(menu)
    }

    func menuWillOpen(_ menu: NSMenu) { rebuild(menu) }

    private func rebuild(_ menu: NSMenu) {
        menu.removeAllItems()
        menu.autoenablesItems = false
        let title = NSMenuItem(title: "Mira", action: nil, keyEquivalent: "")
        title.isEnabled = false
        menu.addItem(title)
        menu.addItem(.separator())
        let mute = NSMenuItem(
            title: voice.muted ? "Turn microphone on" : "Turn microphone off",
            action: #selector(toggleMute),
            keyEquivalent: ""
        )
        mute.target = self
        menu.addItem(mute)
        menu.addItem(.separator())
        for (index, size) in sizes.enumerated() {
            let item = NSMenuItem(title: size.0, action: #selector(pickSize(_:)), keyEquivalent: "")
            item.target = self
            item.tag = 100 + index
            item.state = index == sizeIndex ? .on : .off
            menu.addItem(item)
        }
        menu.addItem(.separator())
        let quit = NSMenuItem(title: "Quit Mira", action: #selector(quit), keyEquivalent: "q")
        quit.target = self
        menu.addItem(quit)
    }

    private func installWindow() {
        let metrics = Metrics(fontSize: sizes[sizeIndex].1)
        let size = metrics.windowSize
        let visible = NSScreen.main?.visibleFrame ?? NSRect(x: 0, y: 0, width: 1280, height: 800)
        let origin = NSPoint(x: visible.midX - size.width / 2, y: visible.maxY - size.height)
        let panel = PetPanel(
            contentRect: NSRect(origin: origin, size: size),
            styleMask: [.borderless, .nonactivatingPanel],
            backing: .buffered,
            defer: false
        )
        panel.isOpaque = false
        panel.backgroundColor = .clear
        panel.hasShadow = false
        panel.level = .floating
        panel.hidesOnDeactivate = false
        panel.collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary, .stationary, .ignoresCycle]
        panel.isMovable = false
        panel.becomesKeyOnlyIfNeeded = true
        panel.isReleasedWhenClosed = false
        panel.title = "Mira"
        let sprite = SpriteView(frame: NSRect(origin: .zero, size: size))
        sprite.metrics = metrics
        sprite.rows = Art.jump
        sprite.onClick = { [weak self] in self?.toggleMute() }
        sprite.onMic = { [weak self] in self?.toggleMute() }
        sprite.onRightClick = { [weak self] event in self?.showContextMenu(event) }
        sprite.onDrag = { [weak self] origin in self?.drag(to: origin) }
        sprite.onDragEnd = { [weak self] in self?.endDrag() }
        panel.contentView = sprite
        panel.orderFrontRegardless()
        self.panel = panel
        self.sprite = sprite
    }

    private func tick() {
        guard let panel, let sprite else { return }
        let now = Date().timeIntervalSinceReferenceDate
        let dt = lastTick == 0 ? 1.0 / 30.0 : min(0.05, now - lastTick)
        lastTick = now
        time += dt
        if time > nextBlink {
            blink = true
            nextBlink = time + 2.8 + Double.random(in: 0...2.4)
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.14) { [weak self] in
                self?.blink = false
            }
        }
        flap = flap * 0.45 + Double.random(in: 0...1) * min(1, voiceFrame.mouth * 8) * 0.55

        let screen = panel.screen ?? NSScreen.main
        let visible = screen?.visibleFrame ?? panel.frame
        if dragging {
            // held
        } else if airborne {
            velocityY -= 2400 * dt
            var origin = panel.frame.origin
            origin.y += velocityY * dt
            if origin.y <= visible.minY {
                origin.y = visible.minY
                if abs(velocityY) < 180 {
                    velocityY = 0
                    airborne = false
                } else {
                    velocityY = -velocityY * 0.32
                    origin.y = visible.minY + 1
                }
            }
            panel.setFrameOrigin(origin)
        } else if clearTarget == nil && panel.frame.minY != visible.minY {
            var origin = panel.frame.origin
            origin.y = visible.minY
            panel.setFrameOrigin(origin)
        }

        sprite.micMuted = voice.muted
        sprite.micLevel = voice.micLevel
        sprite.micGranted = voice.micGranted
        let userTalking = voice.micLevel > 0.02 && !voice.muted
        let speaking = voiceFrame.mouth > 0.02 || voiceFrame.state == "speaking"
        if let front = NSWorkspace.shared.frontmostApplication,
           front.processIdentifier != ProcessInfo.processInfo.processIdentifier {
            lastOtherPID = front.processIdentifier
        }
        if voiceFrame.animation == "aside" {
            if !asideArmed, let screen = panel.screen ?? NSScreen.main {
                asideArmed = true
                WindowMap.askToSeeWindows()
                let found = WindowMap.emptyOrigin(
                    for: panel.frame.size,
                    around: panel.frame,
                    on: screen,
                    frontPID: lastOtherPID
                )
                clearTarget = found.0
                sawOtherWindows = found.1
                strideDistance = 0
            }
        } else if !voiceFrame.animation.isEmpty {
            asideArmed = false
            clearTarget = nil
        } else if clearTarget == nil {
            asideArmed = false
        }
        let requested = voiceFrame.animation == "aside" ? "" : voiceFrame.animation
        if requested != currentAct {
            currentAct = requested
            poseIndex = 0
            poseTime = 0
            facingLeft = false
        }
        let near = cursorIsNear()
        let rows: [String]
        if let target = clearTarget, !airborne, !dragging {
            let origin = panel.frame.origin
            let dx = target.x - origin.x
            let dy = target.y - origin.y
            let distance = hypot(dx, dy)
            let ease = min(1, distance / 140)
            if distance < 10 || ease < 0.05 {
                clearTarget = nil
                strideDistance = 0
                panel.setFrameOrigin(target)
                rows = Art.idle
            } else {
                let pace = max(48, 260 * ease)
                let step = min(distance, pace * dt)
                facingLeft = dx < 0
                panel.setFrameOrigin(NSPoint(x: origin.x + dx / distance * step, y: origin.y + dy / distance * step))
                let moved = hypot(panel.frame.origin.x - origin.x, panel.frame.origin.y - origin.y)
                if moved < 0.4 || abs(dy) > abs(dx) {
                    rows = Art.idle
                } else {
                    strideDistance += moved
                    rows = strideFrame(distance: strideDistance, facingLeft: facingLeft)
                }
            }
        } else if let routine = poses.steps(for: currentAct), !airborne, !dragging {
            poseTime += dt
            var step = routine.steps[poseIndex % routine.steps.count]
            if poseTime >= step.hold / routine.fps {
                poseTime = 0
                poseIndex += 1
                step = routine.steps[poseIndex % routine.steps.count]
            }
            if currentAct == "walk", let panel = self.panel {
                let before = panel.frame.origin.x
                var origin = panel.frame.origin
                let speed: CGFloat = facingLeft ? -150 : 150
                origin.x += speed * dt
                let visible = (panel.screen ?? NSScreen.main)?.visibleFrame ?? panel.frame
                if origin.x <= visible.minX {
                    origin.x = visible.minX
                    facingLeft = false
                } else if origin.x >= visible.maxX - panel.frame.width {
                    origin.x = visible.maxX - panel.frame.width
                    facingLeft = true
                }
                panel.setFrameOrigin(origin)
                let moved = abs(panel.frame.origin.x - before)
                if moved < 0.4 {
                    rows = Art.idle
                } else {
                    strideDistance += moved
                    rows = strideFrame(distance: strideDistance, facingLeft: facingLeft)
                }
            } else {
                rows = poses.rows(named: step.frame, mirrored: step.mirrored) ?? Art.idle
            }
        } else if airborne && !dragging {
            rows = Art.jump
        } else if near && !speaking {
            waveTime += dt
            let frames = [Art.waveLow, Art.waveMid, Art.waveHigh, Art.waveMid]
            rows = frames[Int(waveTime * 6) % frames.count]
        } else {
            waveTime = 0
            let heard = userTalking && voiceFrame.state != "speaking" ? "listening" : voiceFrame.state
            let face = expression(state: heard, mood: voiceFrame.mood, speaking: speaking, blink: blink)
            var shaped = face
            if speaking { shaped.mouth = mouthShape(level: voiceFrame.mouth, flap: flap) }
            let body = (speaking && flap > 0.5) || (!speaking && Int(time / 0.7) % 2 == 1) ? Art.bop : Art.idle
            rows = compose(body: body, face: shaped)
        }
        sprite.rows = rows
        sprite.shadowAlpha = max(0, 1 - (panel.frame.minY - visible.minY) / 220)
        let caption: String
        if voiceFrame.animation == "aside" && !sawOtherWindows {
            caption = "allow Accessibility so I can see the front window"
        } else if !voice.micGranted {
            caption = "allow the microphone"
        } else if voice.muted {
            caption = "muted"
        } else if voiceFrame.status != "live" && voiceFrame.status != "connecting" && !voiceFrame.status.isEmpty && voiceFrame.caption.isEmpty {
            caption = voiceFrame.status
        } else {
            caption = voiceFrame.caption
        }
        fitBanner(caption, sprite: sprite, panel: panel)
        sprite.needsDisplay = true
        updateClickThrough()
    }

    private func fitBanner(_ text: String, sprite: SpriteView, panel: PetPanel) {
        let font = Painter.bannerFont(metrics: sprite.metrics)
        let lineHeight = font.ascender - font.descender + 2
        let lines = Painter.wrap(text, width: max(40, panel.frame.width - 12), font: font)
        sprite.banner = lines
        let baseTop = ceil(sprite.metrics.lineHeight * 1.15)
        let needed = max(baseTop, ceil(lineHeight * CGFloat(lines.count)) + 8)
        guard abs(sprite.metrics.padTop - needed) > 0.5 else { return }
        let feet = panel.frame.minY
        let midX = panel.frame.midX
        sprite.metrics.padTop = needed
        let size = sprite.metrics.windowSize
        panel.setFrame(NSRect(x: midX - size.width / 2, y: feet, width: size.width, height: size.height), display: true)
    }

    private func strideFrame(distance: CGFloat, facingLeft: Bool) -> [String] {
        let names = ["stepL", "stepP", "stepL", "stepP"]
        let mirroredStep = [false, false, true, false]
        let index = Int(distance / 22) % names.count
        let flip = facingLeft ? !mirroredStep[index] : mirroredStep[index]
        return poses.rows(named: names[index], mirrored: flip) ?? Art.idle
    }

    private func cursorIsNear() -> Bool {
        guard let panel, !dragging, !airborne else { return false }
        let mouse = NSEvent.mouseLocation
        return abs(mouse.x - panel.frame.midX) < 180 && abs(mouse.y - panel.frame.midY) < 230
    }

    private func drag(to origin: NSPoint) {
        guard let panel else { return }
        dragging = true
        let bounds = (panel.screen ?? NSScreen.main)?.frame ?? panel.frame
        var point = origin
        point.x = min(max(point.x, bounds.minX), bounds.maxX - panel.frame.width)
        point.y = min(max(point.y, bounds.minY), bounds.maxY - panel.frame.height * 0.35)
        panel.setFrameOrigin(point)
    }

    private func endDrag() {
        guard let panel else { return }
        dragging = false
        let floor = (panel.screen ?? NSScreen.main)?.visibleFrame.minY ?? panel.frame.minY
        if panel.frame.minY > floor + 28 {
            velocityY = 0
            airborne = true
        }
    }

    private func updateClickThrough() {
        guard let panel, let sprite, !sprite.mouseIsDown else { return }
        let mouse = NSEvent.mouseLocation
        guard panel.frame.contains(mouse) else { return }
        let local = sprite.convert(panel.convertPoint(fromScreen: mouse), from: nil)
        let ignore = !sprite.containsInk(at: local)
        if panel.ignoresMouseEvents != ignore {
            panel.ignoresMouseEvents = ignore
        }
    }

    private func showContextMenu(_ event: NSEvent) {
        guard let sprite else { return }
        let menu = NSMenu()
        rebuild(menu)
        NSMenu.popUpContextMenu(menu, with: event, for: sprite)
    }

    @objc private func toggleMute() { voice.toggleMute() }

    @objc private func pickSize(_ sender: NSMenuItem) {
        let index = sender.tag - 100
        guard sizes.indices.contains(index), let panel, let sprite else { return }
        sizeIndex = index
        let feet = NSPoint(x: panel.frame.midX, y: panel.frame.minY)
        sprite.metrics = Metrics(fontSize: sizes[index].1)
        let size = sprite.metrics.windowSize
        var origin = NSPoint(x: feet.x - size.width / 2, y: feet.y)
        let visible = (panel.screen ?? NSScreen.main)?.visibleFrame ?? panel.frame
        origin.x = min(max(origin.x, visible.minX), visible.maxX - size.width)
        origin.y = min(max(origin.y, visible.minY), visible.maxY - size.height)
        panel.setFrame(NSRect(origin: origin, size: size), display: true)
    }

    @objc private func quit() { NSApp.terminate(nil) }
}

func projectRoot() -> URL {
    let exe = URL(fileURLWithPath: CommandLine.arguments[0]).resolvingSymlinksInPath()
    var folder = exe.deletingLastPathComponent()
    if folder.lastPathComponent == "MacOS" {
        folder = folder.deletingLastPathComponent().deletingLastPathComponent().deletingLastPathComponent()
    }
    if FileManager.default.fileExists(atPath: folder.appendingPathComponent("desktop_voice.py").path) {
        return folder
    }
    return URL(fileURLWithPath: FileManager.default.currentDirectoryPath)
}

enum AppBox { static var delegate: AppDelegate? }

@main
enum MiraApp {
    static func main() {
        let app = NSApplication.shared
        let delegate = AppDelegate()
        AppBox.delegate = delegate
        app.delegate = delegate
        app.setActivationPolicy(.regular)
        app.activate(ignoringOtherApps: true)
        app.run()
    }
}
