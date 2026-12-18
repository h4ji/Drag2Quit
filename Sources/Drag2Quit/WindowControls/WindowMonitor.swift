import AppKit
import ApplicationServices

@MainActor
final class WindowMonitor {
    var trustChanged: ((Bool) -> Void)?
    private(set) var trusted = AXIsProcessTrusted() {
        didSet { if oldValue != trusted { trustChanged?(trusted) } }
    }
    private var controls = Controls()
    private var target: WindowTarget?
    private var expanded = false
    private var timer: Timer?
    private let changes = WindowChanges()
    private var pendingRefresh: DispatchWorkItem?
    private var workspaceTokens: [NSObjectProtocol] = []
    private var screenToken: NSObjectProtocol?
    private var monitors: [Any] = []
    private let tap = MouseTap()
    private var overlay: Overlay?
    private var tracking: Bool { overlay?.lights.tracking == true }
    private var visible: Bool { overlay?.panel.isVisible == true }
    private var retirement: DispatchWorkItem?

    @MainActor private final class Overlay {
        let lights = TrafficLights()
        let panel = NSPanel(contentRect: .zero, styleMask: [.borderless, .nonactivatingPanel],
                            backing: .buffered, defer: true)

        init() {
            panel.backgroundColor = .clear
            panel.isOpaque = false
            panel.hasShadow = false
            panel.hidesOnDeactivate = false
            panel.level = .normal
            panel.collectionBehavior = [.moveToActiveSpace, .fullScreenAuxiliary, .transient, .ignoresCycle]
            panel.contentView = lights
        }
    }

    private func prepareOverlay() -> Overlay {
        retirement?.cancel()
        retirement = nil
        if let overlay { return overlay }
        let view = Overlay()
        view.lights.didFadeOut = { [weak self] in self?.render() }
        view.lights.perform = { [weak self] action in self?.perform(action) }
        overlay = view
        return view
    }

    private func dismissOverlay() {
        guard let overlay else { return }
        if visible { overlay.panel.orderOut(nil) }
        guard retirement == nil else { return }
        // Reuse the overlay for consecutive interactions, then release the backing store.
        let task = DispatchWorkItem { [weak self] in
            guard let self else { return }
            self.retirement = nil
            guard !self.tracking, !self.visible else { return }
            self.overlay?.panel.contentView = nil
            self.overlay = nil
            LightFace.releaseDecodedImages()
        }
        retirement = task
        DispatchQueue.main.asyncAfter(deadline: .now() + 3, execute: task)
    }

    init() {
        tap.handle = { [weak self] type, point in self?.handle(type, at: point) ?? false }
        tap.cancel = { [weak self] in self?.hide() }
        changes.changed = { [weak self] in self?.scheduleRefresh() }
    }

    func configure(_ value: Controls) {
        controls = value
        setPolling(nil)
        pendingRefresh?.cancel()
        pendingRefresh = nil
        changes.stop()
        workspaceTokens.forEach(NSWorkspace.shared.notificationCenter.removeObserver)
        workspaceTokens.removeAll()
        if let screenToken { NotificationCenter.default.removeObserver(screenToken) }
        screenToken = nil
        tap.stop()
        monitors.forEach(NSEvent.removeMonitor)
        monitors.removeAll()
        hide()
        guard controls.enabled else { return }

        trusted = AXIsProcessTrusted()
        if trusted && controls.needsMouseTap { trusted = tap.start() }
        if trusted && controls.needsHoverTracking {
            if let token = NSEvent.addGlobalMonitorForEvents(matching: .mouseMoved, handler: { [weak self] _ in
                self?.render()
            }) { monitors.append(token) }
            if let token = NSEvent.addLocalMonitorForEvents(matching: .mouseMoved, handler: { [weak self] event in
                self?.render()
                return event
            }) { monitors.append(token) }
        }
        guard trusted else { setPolling(1.5); return }
        screenToken = NotificationCenter.default.addObserver(forName: NSApplication.didChangeScreenParametersNotification,
                                                           object: nil, queue: .main) { [weak self] _ in
            MainActor.assumeIsolated { self?.scheduleRefresh() }
        }
        let center = NSWorkspace.shared.notificationCenter
        for event in [NSWorkspace.didActivateApplicationNotification, NSWorkspace.activeSpaceDidChangeNotification,
                      NSWorkspace.didWakeNotification, NSWorkspace.screensDidWakeNotification] {
            workspaceTokens.append(center.addObserver(forName: event, object: nil, queue: .main) { [weak self] _ in
                MainActor.assumeIsolated { self?.scheduleRefresh() }
            })
        }
        refresh()
    }

    private func scheduleRefresh() {
        guard controls.enabled, pendingRefresh == nil else { return }
        let task = DispatchWorkItem { [weak self] in
            self?.pendingRefresh = nil
            self?.refresh()
        }
        pendingRefresh = task
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.025, execute: task)
    }

    private func setPolling(_ interval: TimeInterval?) {
        guard timer?.timeInterval != interval else { return }
        timer?.invalidate()
        timer = nil
        guard let interval else { return }
        let poll = Timer(timeInterval: interval, repeats: true) { [weak self] _ in
            MainActor.assumeIsolated { self?.refresh() }
        }
        poll.tolerance = interval * 0.15
        RunLoop.main.add(poll, forMode: .common)
        timer = poll
    }

    func refresh() {
        guard controls.enabled else { return }
        if AXIsProcessTrusted() != trusted { configure(controls); return }
        guard trusted else { return }
        guard let app = NSWorkspace.shared.frontmostApplication, app != .current, app.bundleIdentifier != Bundle.main.bundleIdentifier,
              app.activationPolicy == .regular, controls.accepts(bundleID: app.bundleIdentifier) else {
            changes.stop()
            setPolling(nil)
            hide()
            return
        }
        changes.observe(app.processIdentifier)
        // Only a visible overlay needs regular occlusion checks. Keep compatibility
        // polling for providers that cannot report focus or geometry changes.
        defer { updatePolling() }
        guard let next = WindowTarget(controls, app: app) else { hide(); return }
        if let target, !CFEqual(target.window, next.window) || target.layout != next.layout { hide() }
        guard !tracking else { return }
        target = next
        render(refresh: true)
    }

    private func updatePolling() {
        setPolling(Self.pollingInterval(visible: visible, notifications: changes.supported))
    }

    nonisolated static func pollingInterval(visible: Bool, notifications: Bool) -> TimeInterval? {
        visible || !notifications ? 0.3 : nil
    }

    private func hide() {
        overlay?.lights.reset()
        dismissOverlay()
        target = nil
        expanded = false
    }

    private func handle(_ type: CGEventType, at point: CGPoint) -> Bool {
        switch type {
        case .leftMouseDown:
            // A click can arrive before a coalesced focus notification is delivered.
            if pendingRefresh != nil && target?.owner.isActive != true {
                pendingRefresh?.cancel()
                pendingRefresh = nil
                refresh()
            }
            guard let target, target.owner.isActive, !tracking,
                  target.layout.hit(point, expanded: expanded) != nil,
                  target.windowNumber(behind: target.layout.close) != nil else { return false }
            let lights = prepareOverlay().lights
            if !controls.needsHoverTracking { lights.display(target.layout, expanded: false, lit: false) }
            guard lights.begin(at: point) else { return false }
            if controls.drag { render(refresh: true) }
        case .leftMouseDragged:
            guard let lights = overlay?.lights, lights.tracking else { return false }
            lights.move(to: point)
        case .leftMouseUp:
            guard let lights = overlay?.lights, lights.tracking else { return false }
            if let action = lights.end(at: point) { perform(action) }
            else { render(refresh: true) }
        default: return false
        }
        return true
    }

    private func perform(_ action: Action) {
        guard let target else { return }
        hide()
        // Revalidate the original window outside the event tap, after mouse-up.
        DispatchQueue.main.async { [weak self] in
            guard let self, self.controls == target.layout.controls else { return }
            target.perform(action, under: target.layout.close)
            self.refresh()
        }
    }

    private func render(refresh: Bool = false) {
        guard let target, refresh || !tracking else { return }
        guard target.owner.isActive else { hide(); return }
        let layout = target.layout
        var lit = false
        if controls.needsHoverTracking {
            let cursor = NSEvent.mouseLocation
            expanded = layout.contains(cursor, expanded: expanded, margin: 4)
            lit = layout.contains(cursor, expanded: expanded, margin: -1)
        }
        // Do not allocate the panel for off-target pointer movement or idle refreshes.
        guard controls.swapped || tracking || expanded || visible else { return }
        let view = prepareOverlay()
        let panel = view.panel, lights = view.lights
        lights.display(layout, expanded: expanded, lit: lit)
        let passThrough = controls.needsMouseTap || !expanded
        if panel.ignoresMouseEvents != passThrough { panel.ignoresMouseEvents = passThrough }
        guard let rect = layout.panelFrame(expanded: lights.showingExtra, tracking: lights.tracking)?.integral else {
            dismissOverlay()
            updatePolling()
            return
        }
        if refresh || !panel.isVisible || panel.frame != rect {
            guard let id = target.windowNumber(behind: rect) else { hide(); return }
            if panel.frame != rect {
                panel.setFrame(rect, display: false)
                lights.needsDisplay = true
            }
            if !panel.isVisible || refresh {
                panel.order(.above, relativeTo: id)
                updatePolling()
            }
        }
    }
}

// Observe one process at a time. Register at application scope so a newly
// focused window is covered without retaining a previous window's elements.
@MainActor
private final class WindowChanges {
    private var pid: pid_t?
    private var observer: AXObserver?
    private(set) var supported = false
    var changed: () -> Void = {}

    func observe(_ process: pid_t) {
        guard pid != process else { return }
        stop()
        pid = process
        var result: AXObserver?
        let callback: AXObserverCallback = { _, _, _, context in
            guard let context else { return }
            MainActor.assumeIsolated {
                Unmanaged<WindowChanges>.fromOpaque(context).takeUnretainedValue().changed()
            }
        }
        guard AXObserverCreate(process, callback, &result) == .success, let result else { return }
        observer = result
        let root = AXUIElementCreateApplication(process)
        AXUIElementSetMessagingTimeout(root, 0.12)
        let required = [kAXFocusedWindowChangedNotification, kAXMovedNotification, kAXResizedNotification]
        let extra = [kAXWindowCreatedNotification, kAXWindowMiniaturizedNotification,
                     kAXWindowDeminiaturizedNotification,
                     kAXMainWindowChangedNotification]
        supported = true
        for name in required + extra {
            let status = AXObserverAddNotification(result, root, name as CFString,
                                                  Unmanaged.passUnretained(self).toOpaque())
            if required.contains(name), status != .success { supported = false }
        }
        CFRunLoopAddSource(CFRunLoopGetMain(), AXObserverGetRunLoopSource(result), .commonModes)
    }

    func stop() {
        if let observer {
            CFRunLoopRemoveSource(CFRunLoopGetMain(), AXObserverGetRunLoopSource(observer), .commonModes)
        }
        observer = nil
        pid = nil
        supported = false
    }
}

// MARK: - Window targeting and actions

// A snapshot is used for one refresh only. Keep cross-process calls off the drawing path.
private struct AXAttributes {
    private let values: [String: AnyObject]

    init(_ element: AXUIElement, _ keys: [String]) {
        var result: CFArray?
        if AXUIElementCopyMultipleAttributeValues(element, keys as CFArray, [], &result) == .success,
           let items = result as? [AnyObject], items.count == keys.count {
            values = Dictionary(uniqueKeysWithValues: zip(keys, items))
        } else {
            // Some custom accessibility providers only implement individual reads.
            var fallback: [String: AnyObject] = [:]
            for key in keys { fallback[key] = element.attribute(key) }
            values = fallback
        }
    }

    func element(_ key: String) -> AXUIElement? {
        guard let value = values[key], CFGetTypeID(value) == AXUIElementGetTypeID() else { return nil }
        return (value as! AXUIElement)
    }

    var minimized: Bool { values[kAXMinimizedAttribute] as? Bool == true }

    var visible: Bool {
        values["AXHidden"] as? Bool != true && values["AXVisible"] as? Bool != false
    }

    var enabled: Bool { values[kAXEnabledAttribute] as? Bool != false }

    var bounds: CGRect? {
        var rect = CGRect.zero
        guard let position = values[kAXPositionAttribute], CFGetTypeID(position) == AXValueGetTypeID(),
              let size = values[kAXSizeAttribute], CFGetTypeID(size) == AXValueGetTypeID(),
              AXValueGetValue(position as! AXValue, .cgPoint, &rect.origin),
              AXValueGetValue(size as! AXValue, .cgSize, &rect.size), !rect.isEmpty else { return nil }
        return rect
    }
}

private extension AXUIElement {
    func attribute(_ name: String) -> CFTypeRef? {
        var result: CFTypeRef?
        guard AXUIElementCopyAttributeValue(self, name as CFString, &result) == .success else { return nil }
        return result
    }

    var buttonAttributes: AXAttributes {
        AXAttributes(self, [kAXPositionAttribute, kAXSizeAttribute, "AXHidden", "AXVisible", kAXEnabledAttribute])
    }

    func hits(_ button: AXUIElement, in frame: CGRect) -> Bool {
        var hit: AXUIElement?
        let result = AXUIElementCopyElementAtPosition(self, Float(frame.midX), Float(frame.midY), &hit)
        guard result == .success, let hit else { return false }
        return CFEqual(hit, button)
    }
}

@MainActor
struct WindowTarget {
    let owner: NSRunningApplication
    let window: AXUIElement
    let button: AXUIElement
    let layout: Layout
    private let bounds: CGRect
    private let desktopTop: CGFloat

    init?(_ controls: Controls, app: NSRunningApplication? = NSWorkspace.shared.frontmostApplication) {
        guard let app, app != .current, app.bundleIdentifier != Bundle.main.bundleIdentifier,
              app.activationPolicy == .regular, controls.accepts(bundleID: app.bundleIdentifier),
              let top = NSScreen.screens.first?.frame.maxY else { return nil }
        let root = AXUIElementCreateApplication(app.processIdentifier)
        AXUIElementSetMessagingTimeout(root, 0.12)
        guard let raw = root.attribute(kAXFocusedWindowAttribute),
              CFGetTypeID(raw) == AXUIElementGetTypeID() else { return nil }
        let focused = raw as! AXUIElement
        let attributes = AXAttributes(focused, [
            kAXMinimizedAttribute, kAXPositionAttribute, kAXSizeAttribute,
            kAXCloseButtonAttribute, kAXMinimizeButtonAttribute, kAXZoomButtonAttribute
        ])
        guard !attributes.minimized, let frame = attributes.bounds,
              let close = attributes.element(kAXCloseButtonAttribute) else { return nil }
        let red = close.buttonAttributes
        guard red.visible, red.enabled, let rect = red.bounds, frame.contains(rect),
              (6...32).contains(rect.width), (6...32).contains(rect.height) else { return nil }

        func flip(_ rect: CGRect) -> CGRect {
            CGRect(x: rect.minX, y: top - rect.maxY, width: rect.width, height: rect.height)
        }
        let anchor = flip(rect)
        guard let screen = NSScreen.screens.first(where: { $0.frame.contains(anchor) }) else { return nil }
        guard root.hits(close, in: rect) else { return nil }
        let others = [kAXMinimizeButtonAttribute, kAXZoomButtonAttribute].compactMap { key -> CGRect? in
            guard let button = attributes.element(key) else { return nil }
            let neighbor = button.buttonAttributes
            guard neighbor.visible, let box = neighbor.bounds, frame.contains(box),
                  abs(rect.midY - box.midY) < rect.height, abs(rect.midX - box.midX) < 100,
                  (6...32).contains(box.width),
                  root.hits(button, in: box) else { return nil }
            return flip(box)
        }
        owner = app
        window = focused
        button = close
        bounds = frame
        desktopTop = top
        layout = Layout(close: anchor, neighbors: others, controls: controls, screen: screen.frame)
    }

    func windowNumber(behind panel: CGRect) -> Int? {
        guard owner.isActive,
              let entries = CGWindowListCopyWindowInfo([.optionOnScreenOnly, .excludeDesktopElements],
                                                       kCGNullWindowID) as? [[String: Any]] else { return nil }
        let area = CGRect(x: panel.minX, y: desktopTop - panel.maxY, width: panel.width, height: panel.height)
        return Self.match(entries, owner: owner.processIdentifier, bounds: bounds, area: area)
    }

    // The panel stays at normal level. Higher layers (including Dock's transparent
    // full-screen window) already sit above it and must not suppress the button.
    nonisolated static func match(_ entries: [[String: Any]], owner: pid_t, bounds: CGRect, area: CGRect) -> Int? {
        for entry in entries {
            guard entry[kCGWindowLayer as String] as? Int == 0,
                  let pid = entry[kCGWindowOwnerPID as String] as? pid_t, pid != getpid(),
                  let raw = entry[kCGWindowBounds as String] as? NSDictionary,
                  let frame = CGRect(dictionaryRepresentation: raw),
                  (entry[kCGWindowAlpha as String] as? Double ?? 1) > 0 else { continue }
            if pid == owner,
               bounds.insetBy(dx: -3, dy: -3).contains(frame),
               frame.insetBy(dx: -3, dy: -3).contains(bounds) {
                return entry[kCGWindowNumber as String] as? Int
            }
            if frame.intersects(area) { return nil }
        }
        return nil
    }

    func perform(_ action: Action, under panel: CGRect) {
        guard let current = WindowTarget(layout.controls),
              current.owner == owner, CFEqual(window, current.window), CFEqual(button, current.button),
              current.layout.close == layout.close, current.windowNumber(behind: panel) != nil else { return }
        switch action {
        case .quit: owner.terminate()
        case .close: AXUIElementPerformAction(button, kAXPressAction as CFString)
        }
    }
}
