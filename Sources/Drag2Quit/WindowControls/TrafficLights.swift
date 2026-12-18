import AppKit
import Accessibility

/// The preview uses local points. The live view uses screen points even as the panel expands.
final class TrafficLights: NSView {
    private let sample: Bool
    private var layout: Layout?
    private var expanded = false
    private var lit = false
    private lazy var lightAppearance = LightAppearance.current(in: self)
    private var refreshPending = false
    private var glass: NSView?
    private var press: Press?
    private var fraction: CGFloat = 0
    private var railLength: CGFloat = 1
    private var scaleStart: CFTimeInterval?
    private var initialScale: CGFloat = 1
    private lazy var railContent = RailContent()
    private(set) var endScale: CGFloat = 1
    private var animation: CADisplayLink?
    private var startTime: CFTimeInterval = 0
    private var startReveal = Reveal.hidden
    private var reveal = Reveal.hidden
    var showingExtra: Bool { expanded || reveal.opacity > 0 }
    var didFadeOut: () -> Void = {}
    var tracking: Bool { press != nil }
    var perform: (Action) -> Void = { _ in }

    init(sample: Bool = false) {
        self.sample = sample
        super.init(frame: .zero)
        NSWorkspace.shared.notificationCenter.addObserver(self, selector: #selector(refreshFaces),
            name: NSWorkspace.accessibilityDisplayOptionsDidChangeNotification, object: nil)
        if #available(macOS 26.1, *) {
            NotificationCenter.default.addObserver(self, selector: #selector(refreshFaces),
                name: AccessibilitySettings.showBordersEnabledStatusDidChangeNotification, object: nil)
        }
        if sample {
            addTrackingArea(NSTrackingArea(
                rect: .zero, options: [.activeAlways, .inVisibleRect, .mouseEnteredAndExited, .mouseMoved],
                owner: self
            ))
        }
    }

    required init?(coder: NSCoder) { nil }
    override func acceptsFirstMouse(for event: NSEvent?) -> Bool { true }

    override func viewDidMoveToWindow() {
        super.viewDidMoveToWindow()
        if window == nil { reset() }
        guard sample else { return }
        NotificationCenter.default.removeObserver(self, name: NSWindow.didBecomeMainNotification, object: nil)
        if let window {
            NotificationCenter.default.addObserver(self, selector: #selector(refreshFaces),
                name: NSWindow.didBecomeMainNotification, object: window)
            refreshFaces()
        }
    }

    override func viewDidChangeBackingProperties() {
        super.viewDidChangeBackingProperties()
        refreshFaces()
    }

    override func viewDidChangeEffectiveAppearance() {
        super.viewDidChangeEffectiveAppearance()
        refreshFaces()
    }

    @objc private func refreshFaces() {
        guard !refreshPending else { return }
        refreshPending = true
        DispatchQueue.main.async { [weak self] in
            guard let self else { return }
            refreshPending = false
            lightAppearance = LightAppearance.current(in: self)
            if sample { LightFace.update(in: self, appearance: lightAppearance) }
            updateGlass()
            needsDisplay = true
        }
    }

    func display(_ layout: Layout, expanded: Bool, lit: Bool) {
        guard self.layout != layout || self.expanded != expanded || self.lit != lit else { return }
        let changed = self.expanded != expanded
        self.layout = layout
        self.expanded = expanded
        self.lit = lit
        if changed && layout.controls.enabled && !layout.controls.drag {
            startTime = CACurrentMediaTime()
            startReveal = reveal
            startAnimation()
        }
        needsDisplay = true
    }

    private func startAnimation() {
        guard animation == nil else { return }
        let link = displayLink(target: self, selector: #selector(animate))
        animation = link
        link.add(to: .main, forMode: .common)
    }

    @objc private func animate() {
        updateAnimation(at: CACurrentMediaTime())
    }

    func updateAnimation(at time: CFTimeInterval) {
        let elapsed = time - startTime
        if layout?.controls.drag == true {
            let reduced = NSWorkspace.shared.accessibilityDisplayShouldReduceMotion
            railLength = reduced || scaleStart != nil ? 1 : RailSpring.length(at: elapsed, progress: fraction)
            let scaleTime = scaleStart.map { time - $0 } ?? RailSpring.endDuration
            let target: CGFloat = fraction == 1 ? RailSpring.heldScale : 1
            endScale = reduced ? target : RailSpring.endScale(at: scaleTime, from: initialScale, to: target)
            updateGlass()
            needsDisplay = true
            if reduced || (elapsed >= RailSpring.duration && scaleTime >= RailSpring.endDuration) {
                animation?.invalidate()
                animation = nil
            }
            return
        }
        reveal = Reveal.frame(elapsed: elapsed, opening: expanded, from: startReveal)
        needsDisplay = true
        if reveal.finished {
            animation?.invalidate()
            animation = nil
            if !expanded { didFadeOut() }
        }
    }

    func reset() {
        animation?.invalidate()
        animation = nil
        expanded = false
        reveal = .hidden
        layout = nil
        cancel()
    }

    private func cancel() {
        if layout?.controls.drag == true {
            animation?.invalidate()
            animation = nil
        }
        scaleStart = nil
        endScale = 1
        railLength = 1
        press = nil
        fraction = 0
        updateGlass()
        needsDisplay = true
    }

    private func point(_ event: NSEvent) -> CGPoint {
        if sample { return convert(event.locationInWindow, from: nil) }
        return window?.convertPoint(toScreen: event.locationInWindow) ?? event.locationInWindow
    }

    private func hover(_ event: NSEvent) {
        guard sample, !tracking, let layout else { return }
        let open = layout.contains(point(event), expanded: expanded, margin: 4)
        display(layout, expanded: open, lit: layout.contains(point(event), expanded: open, margin: 0))
    }

    override func mouseEntered(with event: NSEvent) { hover(event) }
    override func mouseMoved(with event: NSEvent) { hover(event) }
    override func mouseExited(with event: NSEvent) { hover(event) }

    override func mouseDown(with event: NSEvent) { _ = begin(at: point(event)) }
    override func mouseDragged(with event: NSEvent) { move(to: point(event)) }
    override func mouseUp(with event: NSEvent) {
        let action = end(at: point(event))
        hover(event)
        if let action { perform(action) }
    }

    func begin(at point: CGPoint) -> Bool {
        guard let layout, let action = layout.hit(point, expanded: expanded) else { return false }
        press = Press(start: point, action: action)
        if layout.controls.drag && layout.controls.enabled && !NSWorkspace.shared.accessibilityDisplayShouldReduceMotion {
            startTime = CACurrentMediaTime()
            railLength = 0
            startAnimation()
        }
        updateGlass()
        needsDisplay = true
        return true
    }

    func move(to point: CGPoint) {
        guard let layout, layout.controls.enabled, layout.controls.drag, press != nil else { return }
        press?.move(to: point)
        guard let press else { return }
        let next = layout.progress(from: press.start, to: point)
        guard next != fraction else { return }
        if (next == 1) != (fraction == 1) {
            railLength = 1
            initialScale = endScale
            scaleStart = CACurrentMediaTime()
            if NSWorkspace.shared.accessibilityDisplayShouldReduceMotion {
                endScale = next == 1 ? RailSpring.heldScale : 1
            } else {
                startAnimation()
            }
            if next == 1 {
                NSHapticFeedbackManager.defaultPerformer.perform(.alignment, performanceTime: .now)
            }
        }
        fraction = next
        updateGlass()
        needsDisplay = true
    }

    func end(at point: CGPoint) -> Action? {
        guard let press, let layout else { return nil }
        defer { cancel() }
        let action = layout.release(press, at: point)
        if let start = layout.cursorReturnPoint(press, at: point),
           let window, let top = NSScreen.screens.first?.frame.maxY {
            let screen = sample ? window.convertPoint(toScreen: convert(start, to: nil)) : start
            CGWarpMouseCursorPosition(CGPoint(x: screen.x, y: top - screen.y))
        }
        return action
    }

    func railGeometry(_ layout: Layout) -> (frame: CGRect, tip: CGRect) {
        let primary = layout.close, extra = layout.destination
        let length = max(railLength, fraction)
        let tip = primary.offsetBy(dx: length * (extra.minX - primary.minX),
                           dy: length * (extra.minY - primary.minY))
        let growth = RailSpring.growth(for: tip, scale: endScale)
        let target = tip.insetBy(dx: -growth, dy: -growth)
        let rail = primary.union(tip).insetBy(dx: -3, dy: -3)
        return (rail, target)
    }

    private func updateGlass() {
        updateGlass(reduceTransparency: lightAppearance.reduceTransparency)
    }

    func updateGlass(reduceTransparency: Bool) {
        guard #available(macOS 26, *), tracking, let layout, layout.controls.enabled,
              layout.controls.drag, !reduceTransparency else {
            guard glass != nil else { return }
            railContent.removeFromSuperview()
            glass?.removeFromSuperview()
            glass = nil
            return
        }
        let rail = railGeometry(layout).frame
        // The event tap begins tracking before WindowMonitor resizes the live panel.
        let origin = sample ? .zero : (layout.panelFrame(expanded: true, tracking: true)?.integral.origin ?? .zero)
        let frame = rail.offsetBy(dx: -origin.x, dy: -origin.y)
        let effect: NSGlassEffectView
        if let existing = glass as? NSGlassEffectView {
            if existing.frame == frame {
                railContent.needsDisplay = true
                return
            }
            effect = existing
        } else {
            effect = NSGlassEffectView(frame: frame)
            effect.style = .regular
            addSubview(effect)
            // The endpoint can extend beyond the glass capsule without being clipped.
            railContent.owner = self
            addSubview(railContent, positioned: .above, relativeTo: effect)
            glass = effect
        }
        effect.frame = frame
        effect.cornerRadius = min(frame.width, frame.height) / 2
        let padding = ceil(RailSpring.growth(for: layout.close, scale: 1.7))
        railContent.frame = frame.insetBy(dx: -padding, dy: -padding)
        railContent.needsDisplay = true
    }

    private final class RailContent: NSView {
        weak var owner: TrafficLights?

        override func draw(_ dirtyRect: NSRect) {
            guard let owner, let layout = owner.layout, owner.tracking,
                  let context = NSGraphicsContext.current?.cgContext else { return }
            let rail = owner.railGeometry(layout).frame
            let appearance = owner.lightAppearance
            context.saveGState()
            context.clear(bounds)
            context.translateBy(x: bounds.midX - rail.midX, y: bounds.midY - rail.midY)
            if appearance.showBorders || appearance.increaseContrast {
                let width = max(1, appearance.borderPixels) / (window?.backingScaleFactor ?? 1)
                let rim = NSBezierPath(roundedRect: rail.insetBy(dx: width / 2, dy: width / 2),
                                       xRadius: 12, yRadius: 12)
                rim.lineWidth = width
                NSColor.labelColor.withAlphaComponent(appearance.increaseContrast ? 0.65 : 0.35).setStroke()
                rim.stroke()
            }
            owner.drawRailButtons(layout, appearance: appearance)
            context.restoreGState()
        }
    }

    private func drawRailButtons(_ layout: Layout, appearance: LightAppearance) {
        let controls = layout.controls, primary = layout.close, extra = layout.destination
        let target = railGeometry(layout).tip
        LightFace(controls.primary.other).draw(in: target, lit: true, pressed: fraction == 1, appearance: appearance)
        let moving = primary.offsetBy(
            dx: fraction * (extra.minX - primary.minX), dy: fraction * (extra.minY - primary.minY)
        )
        if fraction < 1 {
            LightFace(controls.primary).draw(in: moving, lit: true, pressed: true, appearance: appearance)
        }
    }

    override func draw(_ dirtyRect: NSRect) {
        guard let layout, let context = NSGraphicsContext.current?.cgContext else { return }
        context.clear(bounds)
        if !sample, let origin = window?.frame.origin {
            context.translateBy(x: -origin.x, y: -origin.y)
        }
        let appearance = lightAppearance
        let controls = layout.controls
        let primary = layout.close
        let extra = layout.destination
        if sample {
            for (rect, kind) in zip(layout.neighbors, [LightFace.minimize, .zoom]) {
                kind.draw(in: rect, lit: lit, appearance: appearance)
            }
        }
        if controls.enabled && controls.drag && tracking {
            guard glass == nil else { return }
            let rail = railGeometry(layout).frame
            let path = NSBezierPath(roundedRect: rail, xRadius: 12, yRadius: 12)
            NSColor.windowBackgroundColor.setFill()
            path.fill()
            NSColor.separatorColor.setStroke()
            path.stroke()
            drawRailButtons(layout, appearance: appearance)
        } else {
            if sample || controls.swapped {
                LightFace(controls.primary).draw(in: primary, lit: lit, pressed: press?.action == controls.primary, appearance: appearance)
            }
            if controls.enabled && !controls.drag && reveal.opacity > 0 {
                let scale = NSWorkspace.shared.accessibilityDisplayShouldReduceMotion ? 1 : reveal.scale
                context.saveGState()
                context.translateBy(x: extra.midX, y: extra.midY)
                context.scaleBy(x: scale, y: scale)
                context.translateBy(x: -extra.midX, y: -extra.midY)
                context.setAlpha(reveal.opacity)
                context.beginTransparencyLayer(auxiliaryInfo: nil)
                LightFace(controls.primary.other).draw(in: extra, lit: lit, pressed: press?.action == controls.primary.other, appearance: appearance)
                context.endTransparencyLayer()
                context.restoreGState()
            }
        }
    }
}

// MARK: - Native button appearance

struct LightAppearance: Hashable, Codable {
    let isDark: Bool
    let showBorders: Bool
    let increaseContrast: Bool
    let reduceTransparency: Bool

    @MainActor static func current(in view: NSView) -> Self {
        let borders: Bool
        if #available(macOS 26.1, *) {
            borders = AccessibilitySettings.showBordersEnabled
        } else {
            borders = false
        }
        let match = view.effectiveAppearance.bestMatch(from: [
            .accessibilityHighContrastAqua, .accessibilityHighContrastDarkAqua, .aqua, .darkAqua
        ])
        let isDark = match == .darkAqua || match == .accessibilityHighContrastDarkAqua
        let highContrast = match == .accessibilityHighContrastAqua || match == .accessibilityHighContrastDarkAqua
        return Self(isDark: isDark, showBorders: borders,
                    increaseContrast: highContrast || NSWorkspace.shared.accessibilityDisplayShouldIncreaseContrast,
                    reduceTransparency: NSWorkspace.shared.accessibilityDisplayShouldReduceTransparency)
    }

    var iconColor: NSColor { increaseContrast ? .white : NSColor(white: 0.68, alpha: 1) }
    var iconBlendMode: CGBlendMode { increaseContrast ? .normal : .plusDarker }

    var borderPixels: CGFloat {
        guard showBorders else { return 0 }
        return increaseContrast ? 1.5 : 1
    }
}

/// AppKit provides the bezel, alpha mask and backing-scale alignment for each light.
@MainActor
enum LightFace {
    case quit, close, minimize, zoom

    init(_ action: Action) { self = action == .quit ? .quit : .close }

    // A nonactivating panel would turn the buttons gray. Ask AppKit to render
    // its standard controls while our own window is active, then reuse those pixels.
    private static var faces: [LightAppearance: [LightFace: NSImage]] = [:]
    private static let style: NSWindow.StyleMask = [.titled, .closable, .miniaturizable, .resizable]

    private var type: NSWindow.ButtonType {
        switch self {
        case .quit, .close: .closeButton
        case .minimize: .miniaturizeButton
        case .zoom: .zoomButton
        }
    }

    struct Images: Codable, Sendable {
        let close: Data
        let quit: Data
    }

    static var share: ((LightAppearance, Images) -> Void)?
    private static var sources: [LightAppearance: Images] = [:]

    static func install(_ appearance: LightAppearance, images: Images) {
        sources[appearance] = images
        faces[appearance] = nil
    }

    static func releaseDecodedImages() {
        faces.removeAll()
    }

    private func image(for appearance: LightAppearance) -> NSImage? {
        if let cached = Self.faces[appearance]?[self] { return cached }
        guard let source = Self.sources[appearance], self == .quit || self == .close,
              let image = NSImage(data: self == .quit ? source.quit : source.close) else { return nil }
        Self.faces[appearance, default: [:]][self] = image
        return image
    }

    static func update(in host: NSView, appearance: LightAppearance) {
        guard host.window?.isMainWindow == true, NSApp.isActive else { return }
        for face in [LightFace.close, .minimize, .zoom] {
            guard let button = NSWindow.standardWindowButton(face.type, for: style) else { continue }
            button.setFrameOrigin(CGPoint(x: -button.frame.width - 10, y: 0))
            host.addSubview(button)
            defer { button.removeFromSuperview() }
            let bounds = button.bounds.insetBy(dx: -1, dy: -1)
            guard let rep = button.bitmapImageRepForCachingDisplay(in: bounds) else { continue }
            button.cacheDisplay(in: bounds, to: rep)
            guard let center = rep.colorAt(x: rep.pixelsWide / 2, y: rep.pixelsHigh / 2)?.usingColorSpace(.sRGB),
                  center.saturationComponent > 0.3 else { continue }
            guard let source = rep.cgImage else { continue }
            faces[appearance, default: [:]][face] = NSImage(cgImage: source, size: bounds.size)
            if face == .close {
                let quit = NSImage(cgImage: tint(source), size: bounds.size)
                faces[appearance, default: [:]][.quit] = quit
                if let share, let red = rep.tiffRepresentation, let tinted = quit.tiffRepresentation {
                    share(appearance, Images(close: red, quit: tinted))
                }
            }
        }
    }

    // Shift only the hue on the purple end. Keep AppKit's original alpha, saturation,
    // brightness, highlight and border, including the exact native red on the right.
    private static func tint(_ image: CGImage) -> CGImage {
        let w = image.width, h = image.height
        guard let space = CGColorSpace(name: CGColorSpace.sRGB),
              let context = CGContext(data: nil, width: w, height: h, bitsPerComponent: 8,
                  bytesPerRow: 4 * w, space: space, bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue),
              let data = context.data else { return image }
        context.draw(image, in: CGRect(x: 0, y: 0, width: w, height: h))
        let rgba = data.assumingMemoryBound(to: UInt8.self)
        for y in 0..<h {
            for x in 0..<w {
                let u = Double(x) / Double(w - 1), v = Double(y) / Double(h - 1)
                let shift = min(1, max(0, 1.25 - u - v * 0.5)) * 1.65
                let p = rgba.advanced(by: (y * w + x) * 4)
                guard shift > 0, p[0] > p[2] else { continue }
                let range = Double(p[0] - p[2])
                p[2] += UInt8((range * min(1, shift)).rounded())
                p[0] -= UInt8((range * max(0, shift - 1)).rounded())
            }
        }
        return context.makeImage() ?? image
    }

    func draw(in rect: CGRect, lit: Bool, pressed: Bool = false, appearance: LightAppearance) {
        guard let context = NSGraphicsContext.current?.cgContext else { return }
        let side = min(rect.width, rect.height) - 2
        let face = CGRect(x: rect.midX - side / 2, y: rect.midY - side / 2, width: side, height: side)
        let outline = face.insetBy(dx: -0.5, dy: -0.5)
        NSGraphicsContext.saveGraphicsState()
        NSBezierPath(ovalIn: outline).addClip()
        if let image = image(for: appearance) {
            // Exclude the capture padding and AppKit's baked-in rim. The outline is drawn once below.
            let fill = CGRect(origin: .zero, size: image.size).insetBy(dx: 2, dy: 2)
            image.draw(in: outline, from: fill, operation: .sourceOver, fraction: 1)
        } else if let button = NSWindow.standardWindowButton(type, for: Self.style) {
            button.cell?.draw(withFrame: outline.insetBy(dx: -1, dy: -1), in: button)
        }
        if pressed {
            NSColor.black.withAlphaComponent(0.18).setFill()
            outline.fill()
        }
        NSGraphicsContext.restoreGraphicsState()
        if appearance.showBorders {
            let width = abs(context.convertToUserSpace(CGSize(width: appearance.borderPixels, height: 0)).width)
            let rim = NSBezierPath(ovalIn: outline.insetBy(dx: width / 2, dy: width / 2))
            rim.lineWidth = width
            NSColor.labelColor.withAlphaComponent(0.45).setStroke()
            rim.stroke()
        }
        if lit || pressed { symbol(in: face, appearance: appearance) }
    }

    private func symbol(in face: CGRect, appearance: LightAppearance) {
        let size = self == .quit ? face.width * 0.95 : face.width
        func point(_ x: CGFloat, _ y: CGFloat) -> CGPoint {
            CGPoint(x: face.midX + size * x, y: face.midY + size * y)
        }
        let mark = NSBezierPath()
        mark.lineCapStyle = .round
        mark.lineWidth = face.width / 7
        switch self {
        case .quit:
            // Keep the power stroke in physical pixels across display scales.
            guard let context = NSGraphicsContext.current?.cgContext else { return }
            mark.lineWidth = abs(context.convertToUserSpace(CGSize(width: 5, height: 0)).width)
            mark.appendArc(withCenter: point(0, -0.015), radius: size * 0.25, startAngle: 135, endAngle: 405)
            mark.move(to: point(0, 0.29))
            mark.line(to: point(0, 0.03))
        case .close:
            for sign: CGFloat in [-1, 1] {
                mark.move(to: point(-0.18, sign * 0.18))
                mark.line(to: point(0.18, -sign * 0.18))
            }
        case .minimize:
            mark.move(to: point(-0.215, 0))
            mark.line(to: point(0.215, 0))
        case .zoom:
            for sign: CGFloat in [-1, 1] {
                mark.move(to: point(-0.21 * sign, -0.07 * sign))
                mark.line(to: point(-0.21 * sign, 0.21 * sign))
                mark.line(to: point(0.07 * sign, 0.21 * sign))
            }
        }
        guard let context = NSGraphicsContext.current?.cgContext else { return }
        context.saveGState()
        context.setBlendMode(appearance.iconBlendMode)
        context.setStrokeColor(appearance.iconColor.cgColor)
        context.setLineCap(.round)
        context.setLineWidth(mark.lineWidth)
        context.beginPath()
        context.addPath(mark.cgPath)
        context.strokePath()
        context.restoreGState()
    }
}
