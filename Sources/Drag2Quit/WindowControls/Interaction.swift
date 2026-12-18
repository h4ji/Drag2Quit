import AppKit

enum Action {
    case close, quit

    var other: Self { self == .close ? .quit : .close }
}

struct Press {
    let start: CGPoint
    let action: Action
    private(set) var dragged = false

    mutating func move(to point: CGPoint) {
        if hypot(point.x - start.x, point.y - start.y) >= 4 { dragged = true }
    }
}

enum DragDistance: String, Codable {
    case near, medium, far

    var multiplier: CGFloat {
        switch self {
        case .near: 1.5
        case .medium: 2
        case .far: 2.5
        }
    }
}

struct Controls: Hashable, Codable {
    var enabled = true
    var drag = true
    var swapped = false
    var skipFinder = true

    var dragDistance: DragDistance = .medium
    var returnCursor = false
    var skippedApps: [String: String] = [:] // Bundle identifier → display name

    var needsMouseTap: Bool { enabled && (drag || swapped) }
    var needsHoverTracking: Bool { enabled && (!drag || swapped) }

    var primary: Action { enabled && swapped ? .quit : .close }

    func accepts(bundleID: String?) -> Bool {
        guard enabled else { return false }
        guard let bundleID else { return true }
        return !(skipFinder && bundleID == "com.apple.finder") && skippedApps[bundleID] == nil
    }
}

// Keep settings saved before distance and per-app exclusions were introduced.
extension Controls {
    init(from decoder: Decoder) throws {
        self.init()
        let values = try decoder.container(keyedBy: CodingKeys.self)
        enabled = try values.decodeIfPresent(Bool.self, forKey: .enabled) ?? enabled
        drag = try values.decodeIfPresent(Bool.self, forKey: .drag) ?? drag
        swapped = try values.decodeIfPresent(Bool.self, forKey: .swapped) ?? swapped
        skipFinder = try values.decodeIfPresent(Bool.self, forKey: .skipFinder) ?? skipFinder
        // Older builds stored the multiplier instead of the selected preset.
        if let legacy = try? values.decode(Double.self, forKey: .dragDistance) {
            dragDistance = legacy == 2 ? .near : legacy == 3 ? .far : .medium
        } else {
            dragDistance = try values.decodeIfPresent(DragDistance.self, forKey: .dragDistance) ?? dragDistance
        }
        returnCursor = try values.decodeIfPresent(Bool.self, forKey: .returnCursor) ?? false
        skippedApps = try values.decodeIfPresent([String: String].self, forKey: .skippedApps) ?? [:]
    }
}

// All coordinates use AppKit's upward y-axis, including the interactive sample.
struct Layout: Equatable {
    let close: CGRect
    let neighbors: [CGRect]
    let controls: Controls
    let down: Bool
    private let nativeBounds: CGRect

    init(close: CGRect, neighbors: [CGRect], controls: Controls, screen: CGRect) {
        self.close = close
        self.controls = controls
        // Neighbor buttons provide spacing only. A close-only window is valid.
        let adjacent = neighbors.filter {
            (close.width * 0.85 ... close.width * 2.5).contains($0.midX - close.midX)
                && abs($0.midY - close.midY) <= 3 && abs($0.width - close.width) <= 4
        }.min { $0.midX < $1.midX }
        self.neighbors = neighbors.filter {
            $0.midX > close.midX && $0.midX - close.midX <= close.width * 5
                && abs($0.midY - close.midY) <= 3
        }
        nativeBounds = self.neighbors.reduce(close) { $0.union($1) }
        let spacing = adjacent.map { $0.midX - close.midX } ?? (close.width + 7)
        distance = controls.drag ? spacing * controls.dragDistance.multiplier : close.width + 7
        down = close.minX - distance - (controls.drag ? 4 + Self.padding(close) + ceil(distance * 0.05) : 2) < screen.minX
    }

    let distance: CGFloat
    private static func padding(_ close: CGRect) -> CGFloat { ceil(RailSpring.growth(for: close, scale: 1.7)) }
    var destination: CGRect {
        close.offsetBy(dx: down ? 0 : -distance, dy: down ? -distance : 0)
    }

    func contains(_ point: CGPoint, expanded: Bool, margin: CGFloat) -> Bool {
        if nativeBounds.insetBy(dx: -margin, dy: -margin).contains(point) { return true }
        return expanded && !controls.drag && controls.enabled &&
            close.union(destination).insetBy(dx: -margin, dy: -margin).contains(point)
    }

    func hit(_ point: CGPoint, expanded: Bool) -> Action? {
        if close.insetBy(dx: -2, dy: -2).contains(point) { return controls.primary }
        if expanded && controls.enabled && !controls.drag &&
            destination.insetBy(dx: -2, dy: -2).contains(point) { return controls.primary.other }
        return nil
    }

    func panelFrame(expanded: Bool, tracking: Bool) -> CGRect? {
        guard controls.enabled else { return nil }
        let primary = close.insetBy(dx: -2, dy: -2)
        let secondary = destination.insetBy(dx: -2, dy: -2)
        if controls.drag {
            if tracking {
                // Reserve the peak button size and rail overshoot without widening the hit area.
                let overshoot = ceil(distance * 0.05)
                let far = secondary.offsetBy(dx: down ? 0 : -overshoot, dy: down ? -overshoot : 0)
                let pad = Self.padding(close)
                return primary.union(far.insetBy(dx: -pad, dy: -pad)).insetBy(dx: -2, dy: -2)
            }
            return controls.swapped ? primary : nil
        }
        if controls.swapped { return expanded ? primary.union(secondary) : primary }
        return expanded ? secondary : nil
    }

    func progress(from start: CGPoint, to end: CGPoint) -> CGFloat {
        let along = down ? start.y - end.y : start.x - end.x
        return min(1, max(0, along / distance))
    }

    func cursorReturnPoint(_ press: Press, at end: CGPoint) -> CGPoint? {
        guard controls.enabled, controls.drag, controls.returnCursor,
              press.dragged || hypot(end.x - press.start.x, end.y - press.start.y) >= 4 else { return nil }
        return press.start
    }

    func release(_ press: Press, at end: CGPoint) -> Action? {
        let start = press.start
        guard controls.enabled && controls.drag else {
            return hit(end, expanded: true) == press.action ? press.action : nil
        }
        let dx = abs(end.x - start.x), dy = abs(end.y - start.y)
        if hypot(dx, dy) < 4 { return press.dragged ? nil : press.action }
        guard progress(from: start, to: end) == 1 else { return nil }
        return controls.primary.other
    }
}

enum RailSpring {
    static let duration = 0.32

    static func length(at time: TimeInterval, progress: CGFloat) -> CGFloat {
        guard time < duration else { return 1 }
        // Damped step response, with a peak of about 4.3%.
        let t = max(0, time) * 21
        return max(progress, 1 - exp(-t) * (cos(t) + sin(t)))
    }

    static let endDuration = 0.32
    static let heldScale: CGFloat = 1.6

    static func growth(for rect: CGRect, scale: CGFloat) -> CGFloat {
        (min(rect.width, rect.height) - 1) * (scale - 1) / 2
    }

    static func endScale(at time: TimeInterval, from start: CGFloat = 1, to target: CGFloat = heldScale) -> CGFloat {
        guard time < endDuration else { return target }
        let t = max(0, time)
        let response = 1 - exp(-19 * t) * (cos(30 * t) + 19.0 / 30 * sin(30 * t))
        return start + (target - start) * response
    }
}

struct Reveal {
    let opacity: CGFloat
    let scale: CGFloat
    let finished: Bool

    static let hidden = Self(opacity: 0, scale: 0.74, finished: true)

    static func frame(elapsed: TimeInterval, opening: Bool, from initial: Self = .hidden) -> Self {
        func ease(_ start: TimeInterval, _ end: TimeInterval) -> CGFloat {
            let t = min(1, max(0, (elapsed - start) / (end - start)))
            return t * t * (3 - 2 * t)
        }

        guard opening else {
            let fade = ease(0, 0.13)
            if fade == 1 { return .hidden }
            return Self(opacity: initial.opacity * (1 - fade),
                        scale: initial.scale + (1 - initial.scale) * fade, finished: false)
        }

        // Soften the bounce when the pointer returns during a fade-out.
        let amplitude = 1 - initial.opacity
        let opacity = initial.opacity + amplitude * ease(0, 0.15)
        let peak = 1 + 0.16 * amplitude
        let dip = 1 - 0.04 * amplitude
        let scale: CGFloat
        if elapsed < 0.135 {
            scale = initial.scale + (peak - initial.scale) * ease(0, 0.135)
        } else if elapsed < 0.23 {
            scale = peak + (dip - peak) * ease(0.135, 0.23)
        } else {
            scale = dip + (1 - dip) * ease(0.23, 0.32)
        }
        return Self(opacity: opacity, scale: scale, finished: elapsed >= 0.32)
    }
}

// MARK: - Mouse event tap

/// Only the three left-button events can be claimed. Mouse movement always goes to AppKit.
@MainActor
final class MouseTap {
    private var port: CFMachPort?
    private var source: CFRunLoopSource?
    var handle: (CGEventType, CGPoint) -> Bool = { _, _ in false }
    var cancel: () -> Void = {}

    func start() -> Bool {
        if let port { return CGEvent.tapIsEnabled(tap: port) }
        let mask = [CGEventType.leftMouseDown, .leftMouseDragged, .leftMouseUp]
            .reduce(CGEventMask(0)) { $0 | (1 << $1.rawValue) }
        let callback: CGEventTapCallBack = { _, type, event, pointer in
            let pass = Unmanaged.passUnretained(event)
            guard let pointer else { return pass }
            let tap = Unmanaged<MouseTap>.fromOpaque(pointer).takeUnretainedValue()
            let consumed = MainActor.assumeIsolated {
                if type == .tapDisabledByTimeout || type == .tapDisabledByUserInput {
                    tap.cancel()
                    if let port = tap.port { CGEvent.tapEnable(tap: port, enable: true) }
                    return false
                }
                if type == .leftMouseDown && event.flags.contains(.maskControl) { return false }
                let location = event.location
                guard let top = NSScreen.screens.first?.frame.maxY else { return false }
                return tap.handle(type, CGPoint(x: location.x, y: top - location.y))
            }
            guard consumed else { return pass }
            // Preserve pointer movement without sending a drag to the underlying window.
            if type == .leftMouseDragged {
                event.type = .mouseMoved
                return pass
            }
            return nil
        }
        guard let port = CGEvent.tapCreate(tap: .cgSessionEventTap, place: .headInsertEventTap,
            options: .defaultTap, eventsOfInterest: mask, callback: callback,
            userInfo: Unmanaged.passUnretained(self).toOpaque()),
              let source = CFMachPortCreateRunLoopSource(nil, port, 0) else { return false }
        self.port = port
        self.source = source
        CFRunLoopAddSource(CFRunLoopGetMain(), source, .commonModes)
        CGEvent.tapEnable(tap: port, enable: true)
        return true
    }

    func stop() {
        if let source { CFRunLoopRemoveSource(CFRunLoopGetMain(), source, .commonModes) }
        if let port { CFMachPortInvalidate(port) }
        source = nil
        port = nil
    }
}
