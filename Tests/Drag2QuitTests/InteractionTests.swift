import AppKit
import CoreGraphics
import Foundation
import Testing
@testable import Drag2Quit

private func layout(_ controls: Controls = Controls(), x: CGFloat = 120, screenX: CGFloat = 0) -> Layout {
    let button = CGRect(x: x, y: 300, width: 14, height: 14)
    return Layout(close: button, neighbors: [button.offsetBy(dx: 21, dy: 0), button.offsetBy(dx: 42, dy: 0)],
                  controls: controls, screen: CGRect(x: screenX, y: 0, width: 1440, height: 900))
}

@Test func defaultScope() {
    #expect(!Controls().accepts(bundleID: "com.apple.finder"))
    #expect(Controls(skipFinder: false).accepts(bundleID: "com.apple.finder"))
    #expect(Controls().accepts(bundleID: nil))
    #expect(!Controls(enabled: false).accepts(bundleID: "com.example.editor"))
}

@Test func defaultHoverLeavesNativeButtonAlone() throws {
    let lights = layout(Controls(drag: false))
    #expect(lights.panelFrame(expanded: false, tracking: false) == nil)
    let panel = try #require(lights.panelFrame(expanded: true, tracking: false))
    #expect(panel.contains(lights.destination))
    #expect(!panel.intersects(lights.close))
    #expect(lights.contains(CGPoint(x: 152, y: 307), expanded: false, margin: 4))
    let gap = CGPoint(x: 116, y: 307)
    #expect(lights.contains(gap, expanded: true, margin: 0))
    #expect(lights.hit(gap, expanded: true) == nil)
    let extra = CGPoint(x: 106, y: 307)
    #expect(!lights.contains(extra, expanded: false, margin: 4))
    #expect(lights.hit(extra, expanded: true) == .quit)
}

@Test func swappedClickAndReleaseOutside() {
    let lights = layout(Controls(drag: false, swapped: true))
    let red = CGPoint(x: 106, y: 307)
    let purple = CGPoint(x: 127, y: 307)
    #expect(lights.hit(purple, expanded: false) == .quit)
    #expect(lights.hit(red, expanded: true) == .close)
    #expect(lights.release(Press(start: purple, action: .quit), at: red) == nil)
}

@Test func dragThresholdAndCancellation() {
    let lights = layout(Controls(drag: true))
    let start = CGPoint(x: 127, y: 307)
    func release(_ dx: CGFloat, _ dy: CGFloat = 0) -> Action? {
        lights.release(Press(start: start, action: .close), at: CGPoint(x: start.x + dx, y: start.y + dy))
    }
    #expect(release(-2) == .close)
    #expect(release(-4) == nil)
    #expect(release(-41) == nil)
    #expect(release(-42) == .quit)
    #expect(release(-60, 24) == .quit)
    #expect(release(-180, -80) == .quit)
    #expect(release(-41, 90) == nil)
    #expect(release(55) == nil)
}

@Test func screenEdgeTurnsDownward() {
    let lights = layout(Controls(drag: true, swapped: true), x: -1430, screenX: -1440)
    #expect(lights.down)
    let start = CGPoint(x: -1423, y: 307)
    #expect(lights.release(Press(start: start, action: .quit), at: start) == .quit)
    #expect(lights.release(Press(start: start, action: .quit), at: CGPoint(x: -1423, y: 265)) == .close)
    #expect(lights.release(Press(start: start, action: .quit), at: CGPoint(x: -1350, y: 140)) == .close)
    #expect(!layout(x: -1300, screenX: -1440).down)
}

@Test func disabledAlwaysUsesNativeClose() {
    let lights = layout(Controls(enabled: false, drag: true, swapped: true))
    #expect(lights.panelFrame(expanded: true, tracking: true) == nil)
    #expect(lights.hit(CGPoint(x: 127, y: 307), expanded: true) == .close)
}

@Test func languageResources() throws {
    func translations(_ language: String) throws -> [String: String] {
        let folder = try #require(Bundle.module.url(forResource: language, withExtension: "lproj"))
        let data = try Data(contentsOf: folder.appendingPathComponent("Localizable.strings"))
        let table = try PropertyListSerialization.propertyList(from: data, format: nil)
        return try #require(table as? [String: String])
    }

    let english = try translations("en")
    #expect(!english.isEmpty)
    for id in Localization.languages {
        let table = try translations(id)
        let localized = Localization(id)
        #expect(table.keys == english.keys)
        for (key, value) in table {
            #expect(!value.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
            #expect(localized[key] == value)
        }
        if id != "en" {
            #expect(localized["Close window"] != "Close window")
            #expect(localized["Skip more apps"] != "Skip more apps")
        }
    }
    #expect(Localization("zh-Hans")["Active"] != Localization("zh-Hant")["Active"])
    #expect(Localization("zh-Hans")["Experimental"] != "Experimental")
}

@Test func dockOverlayDoesNotHideButtonButOverlappingWindowDoes() {
    let bounds = CGRect(x: 120, y: 100, width: 600, height: 480)
    let button = CGRect(x: 110, y: 110, width: 20, height: 20)
    func entry(_ pid: pid_t, layer: Int, rect: CGRect) -> [String: Any] {
        [kCGWindowOwnerPID as String: pid, kCGWindowLayer as String: layer,
         kCGWindowNumber as String: 35, kCGWindowBounds as String: rect.dictionaryRepresentation]
    }
    let owner = entry(50, layer: 0, rect: bounds)
    let dock = entry(51, layer: 20, rect: CGRect(x: 0, y: 0, width: 3440, height: 1440))
    let front = entry(52, layer: 0, rect: button)
    #expect(WindowTarget.match([dock, owner], owner: 50, bounds: bounds, area: button) == 35)
    #expect(WindowTarget.match([front, owner], owner: 50, bounds: bounds, area: button) == nil)
    #expect(WindowTarget.match([owner, front], owner: 50, bounds: bounds, area: button) == 35)
}

@Test func swappedDragClosesAndReturningToStartCancels() {
    let lights = layout(Controls(drag: true, swapped: true))
    let start = CGPoint(x: lights.close.midX, y: lights.close.midY)
    let finish = CGPoint(x: lights.destination.midX, y: lights.destination.midY)
    var press = Press(start: start, action: .quit)
    #expect(lights.release(press, at: start) == .quit)
    press.move(to: finish)
    #expect(lights.release(press, at: finish) == .close)
    #expect(lights.release(press, at: start) == nil)
    #expect(lights.release(press, at: CGPoint(x: start.x - 36, y: start.y)) == nil)
}

@Test func dragLeavesNativeButtonUncoveredUntilPressed() throws {
    let lights = layout(Controls(drag: true))
    #expect(lights.panelFrame(expanded: true, tracking: false) == nil)
    let rail = try #require(lights.panelFrame(expanded: true, tracking: true))
    #expect(rail.contains(lights.close))
    #expect(rail.contains(lights.destination))
    #expect(!rail.intersects(lights.neighbors[0]))
}

@Test func dragSpacingAndCloseOnlyWindows() {
    #expect(Controls().drag)
    #expect(Controls().dragDistance == .medium)
    let close = layout().close
    let screen = CGRect(x: 0, y: 0, width: 1440, height: 900)
    for (choice, points) in [(DragDistance.near, 33.0), (.medium, 44.0), (.far, 55.0)] {
        let controls = Controls(dragDistance: choice)
        let model = Layout(close: close, neighbors: [close.offsetBy(dx: 22, dy: 0)], controls: controls, screen: screen)
        #expect(model.distance == CGFloat(points))
        let single = Layout(close: close, neighbors: [], controls: controls, screen: screen)
        #expect(single.distance == 21 * choice.multiplier)
        #expect(single.hit(CGPoint(x: close.midX, y: close.midY), expanded: false) == .close)
    }
}

@Test func savedPreferencesAndSkippedApps() throws {
    let old = try PropertyListEncoder().encode(["drag": false, "swapped": true, "skipFinder": false])
    var settings = try PropertyListDecoder().decode(Controls.self, from: old)
    #expect(!settings.drag && settings.swapped && !settings.skipFinder)
    #expect(settings.dragDistance == .medium)
    settings.dragDistance = .far
    settings.skippedApps["org.test.app"] = "Test"
    let data = try PropertyListEncoder().encode(settings)
    let saved = try PropertyListDecoder().decode(Controls.self, from: data)
    #expect(saved == settings)
    #expect(!saved.accepts(bundleID: "org.test.app"))
    settings.skippedApps.removeValue(forKey: "org.test.app")
    #expect(settings.accepts(bundleID: "org.test.app"))
}

@Test func revealBouncesOnceAndSettlesAtNativeSize() {
    let start = Reveal.frame(elapsed: 0, opening: true)
    #expect(start.opacity == 0 && start.scale == 0.74)
    let peak = Reveal.frame(elapsed: 0.135, opening: true)
    #expect(abs(peak.scale - 1.16) < 0.001)
    #expect(peak.opacity > 0.95 && peak.opacity < 1)
    let dip = Reveal.frame(elapsed: 0.23, opening: true)
    #expect(abs(dip.scale - 0.96) < 0.001)
    #expect(dip.opacity == 1 && !dip.finished)
    let complete = Reveal.frame(elapsed: 0.32, opening: true)
    #expect(complete.scale == 1 && complete.opacity == 1 && complete.finished)
}

@Test func reversingHoverPreservesScaleAndOpacity() {
    let opening = Reveal.frame(elapsed: 0.12, opening: true)
    let reverse = Reveal.frame(elapsed: 0, opening: false, from: opening)
    #expect(reverse.opacity == opening.opacity && reverse.scale == opening.scale)
    let fading = Reveal.frame(elapsed: 0.065, opening: false, from: opening)
    let resumed = Reveal.frame(elapsed: 0, opening: true, from: fading)
    #expect(resumed.opacity == fading.opacity && resumed.scale == fading.scale)
    let gone = Reveal.frame(elapsed: 0.13, opening: false, from: opening)
    #expect(gone.opacity == 0 && gone.finished)
}

@Test func lightAppearanceCombinations() {
    var appearances = Set<LightAppearance>()
    for dark in [false, true] {
        for contrast in [false, true] {
            for borders in [false, true] {
                let appearance = LightAppearance(isDark: dark, showBorders: borders, increaseContrast: contrast,
                                                 reduceTransparency: false)
                appearances.insert(LightAppearance(isDark: dark, showBorders: borders, increaseContrast: contrast,
                                                   reduceTransparency: true))
                appearances.insert(appearance)
                if contrast {
                    #expect(appearance.iconColor == .white)
                    #expect(appearance.iconBlendMode == .normal)
                }
                #expect(appearance.borderPixels == (borders ? (contrast ? 1.5 : 1) : 0))
            }
        }
    }
    #expect(appearances.count == 16)
}

@MainActor @Test func lightAppearanceFollowsEffectiveContrast() {
    let view = NSView()
    view.appearance = NSAppearance(named: .accessibilityHighContrastAqua)
    // AppKit can resolve the requested high-contrast appearance to ordinary Aqua.
    let highContrast = view.effectiveAppearance.name == .accessibilityHighContrastAqua
        || NSWorkspace.shared.accessibilityDisplayShouldIncreaseContrast
    let appearance = LightAppearance.current(in: view)
    #expect(!appearance.isDark)
    #expect(appearance.increaseContrast == highContrast)
}

@MainActor @Test func lightHighContrastIconsRenderWhite() throws {
    let appearance = LightAppearance(isDark: false, showBorders: false, increaseContrast: true,
                                     reduceTransparency: false)
    for face in [LightFace.quit, .close, .minimize, .zoom] {
        let bitmap = try #require(NSBitmapImageRep(bitmapDataPlanes: nil, pixelsWide: 32, pixelsHigh: 32,
            bitsPerSample: 8, samplesPerPixel: 4, hasAlpha: true, isPlanar: false,
            colorSpaceName: .deviceRGB, bytesPerRow: 0, bitsPerPixel: 0))
        let graphics = try #require(NSGraphicsContext(bitmapImageRep: bitmap))
        NSGraphicsContext.saveGraphicsState()
        defer { NSGraphicsContext.restoreGraphicsState() }
        NSGraphicsContext.current = graphics
        face.draw(in: CGRect(x: 0, y: 0, width: 32, height: 32), lit: true, pressed: true, appearance: appearance)
        let white = (7..<25).flatMap { x in (7..<25).compactMap { y in bitmap.colorAt(x: x, y: y) } }
            .filter { min($0.redComponent, $0.greenComponent, $0.blueComponent, $0.alphaComponent) > 0.98 }
        #expect(white.count > 8)
    }
}

@Test func railSpringsWithoutDelayingDrag() {
    #expect(RailSpring.length(at: 0, progress: 0) == 0)
    #expect(RailSpring.length(at: 0.01, progress: 0.9) >= 0.9)
    #expect(RailSpring.length(at: 0.15, progress: 0) > 1)
    #expect(RailSpring.length(at: 0.32, progress: 0) == 1)
    #expect(RailSpring.endScale(at: 0) == 1)
    #expect(RailSpring.endScale(at: 0.105) > 1.6)
    #expect(RailSpring.endScale(at: 0.32) == 1.6)
    #expect(RailSpring.endScale(at: 10) == 1.6)
    for ms in 0...320 {
        #expect(RailSpring.length(at: Double(ms) / 1000, progress: 0) * 48 <= 51)
    }
}

@MainActor @Test func dragRailFollowsTransparencySetting() throws {
    guard #available(macOS 26, *) else { return }
    let view = TrafficLights(sample: true)
    let model = layout(Controls(drag: true))
    view.display(model, expanded: false, lit: true)
    let start = CGPoint(x: model.close.midX, y: model.close.midY)
    #expect(view.begin(at: start))
    view.move(to: CGPoint(x: start.x - model.distance, y: start.y))
    let glass = view.subviews.compactMap { $0 as? NSGlassEffectView }.first
    if NSWorkspace.shared.accessibilityDisplayShouldReduceTransparency {
        #expect(glass == nil)
    } else {
        let effect = try #require(glass)
        #expect(effect.frame.contains(model.destination))
        #expect(view.subviews.last !== effect)
    }
    view.updateGlass(reduceTransparency: true)
    #expect(view.subviews.isEmpty)
    #expect(view.tracking)
    view.updateGlass(reduceTransparency: false)
    #expect(view.subviews.contains { $0 is NSGlassEffectView })
    view.reset()
    #expect(view.subviews.isEmpty)
}

@Test func legacyDistanceKeepsSelectedPreset() throws {
    for (value, preset) in [(2.0, DragDistance.near), (2.5, .medium), (3.0, .far)] {
        let data = try PropertyListEncoder().encode(["dragDistance": value])
        let controls = try PropertyListDecoder().decode(Controls.self, from: data)
        #expect(controls.dragDistance == preset)
    }
}

@MainActor @Test func endScaleHoldsUntilDragLeavesOrEnds() {
    let view = TrafficLights(sample: true)
    let model = layout()
    let start = CGPoint(x: model.close.midX, y: model.close.midY)
    let end = CGPoint(x: start.x - model.distance, y: start.y)
    view.display(model, expanded: false, lit: true)
    #expect(view.begin(at: start))
    view.updateAnimation(at: CACurrentMediaTime() + 1)
    let rail = view.railGeometry(model).frame
    view.move(to: end)
    view.updateAnimation(at: CACurrentMediaTime() + 2)
    #expect(view.railGeometry(model).frame == rail)
    #expect(view.railGeometry(model).tip.width > model.close.width)
    view.move(to: CGPoint(x: end.x - 5, y: end.y))
    #expect(view.endScale == 1.6)
    view.move(to: CGPoint(x: end.x + 1, y: end.y))
    if !NSWorkspace.shared.accessibilityDisplayShouldReduceMotion {
        #expect(view.endScale == 1.6)
        view.updateAnimation(at: CACurrentMediaTime() + 0.04)
        #expect(view.endScale > 1 && view.endScale < 1.6)
    }
    #expect(view.railGeometry(model).frame == rail)
    view.updateAnimation(at: CACurrentMediaTime() + 1)
    #expect(view.endScale == 1)
    view.move(to: end)
    view.updateAnimation(at: CACurrentMediaTime() + 1)
    #expect(view.endScale == 1.6)
    let beyond = CGPoint(x: end.x - 100, y: end.y + 60)
    view.move(to: beyond)
    #expect(view.end(at: beyond) == .quit)
    #expect(view.endScale == 1)
}

@Test func pointerReturnRequiresOptInAndDrag() throws {
    let start = CGPoint(x: 127, y: 307)
    let finish = CGPoint(x: 42, y: 293)
    var press = Press(start: start, action: .close)
    let old = try PropertyListEncoder().encode(["drag": true])
    let saved = try PropertyListDecoder().decode(Controls.self, from: old)
    #expect(!saved.returnCursor)
    let enabled = layout(Controls(returnCursor: true))
    #expect(enabled.cursorReturnPoint(press, at: start) == nil)
    press.move(to: finish)
    #expect(layout().cursorReturnPoint(press, at: finish) == nil)
    #expect(enabled.cursorReturnPoint(press, at: finish) == start)
    #expect(enabled.cursorReturnPoint(press, at: CGPoint(x: 115, y: 307)) == start)
    #expect(layout(Controls(drag: false, returnCursor: true)).cursorReturnPoint(press, at: finish) == nil)
    #expect(enabled.release(press, at: finish) == .quit)
}

@Test func eventSourcesFollowGesture() {
    for drag in [false, true] {
        for swapped in [false, true] {
            let controls = Controls(drag: drag, swapped: swapped)
            #expect(controls.needsHoverTracking == (!drag || swapped))
            #expect(controls.needsMouseTap == (drag || swapped))
            let disabled = Controls(enabled: false, drag: drag, swapped: swapped)
            #expect(!disabled.needsHoverTracking)
            #expect(!disabled.needsMouseTap)
        }
    }
}

@Test func reversingEndSpringStartsFromCurrentScale() {
    let scale = RailSpring.endScale(at: 0.06)
    #expect(RailSpring.endScale(at: 0, from: scale, to: 1) == scale)
    #expect(RailSpring.endScale(at: RailSpring.endDuration, from: scale, to: 1) == 1)
}

@Test func backgroundPollingStopsWhenNotificationsAreAvailable() {
    #expect(WindowMonitor.pollingInterval(visible: false, notifications: true) == nil)
    #expect(WindowMonitor.pollingInterval(visible: true, notifications: true) == 0.3)
    #expect(WindowMonitor.pollingInterval(visible: false, notifications: false) == 0.3)
    #expect(WindowMonitor.pollingInterval(visible: true, notifications: false) == 0.3)
}

@MainActor @Test func settingsChangesDoNotEchoBackToCore() {
    let preferences = SettingsPreferences()
    var updates: [Controls] = []
    preferences.send = { if case .controls(let value) = $0 { updates.append(value) } }
    preferences.load(Controls(drag: false))
    #expect(updates.isEmpty)
    preferences.controls.drag = true
    #expect(updates == [Controls(drag: true)])
}

@Test func settingsWireFormat() throws {
    let name = "Test\nApp \(Localization.name("ja"))"
    let controls = Controls(returnCursor: true, skippedApps: ["com.example": name])
    let packet = try JSONEncoder().encode(SettingsMessage.controls(controls))
    #expect(!packet.contains(10))
    guard case .controls(let value) = try JSONDecoder().decode(SettingsMessage.self, from: packet) else {
        Issue.record("Expected preferences")
        return
    }
    #expect(value == controls)
}

@MainActor @Test func updateStatusRoundTrip() throws {
    let settings = SettingsPreferences()
    settings.send = { _ in Issue.record("A status snapshot must not trigger another request") }
    let status = UpdateStatus(installs: false, canCheck: true, interval: .never)
    let bytes = try JSONEncoder().encode(SettingsMessage.updates(status))
    guard case .updates(let decoded) = try JSONDecoder().decode(SettingsMessage.self, from: bytes) else {
        Issue.record("Expected update status")
        return
    }
    settings.updates = decoded
    #expect(settings.updates == status)
}

@Test func updateIntervals() throws {
    #expect(UpdateStatus().interval.seconds == 1_209_600)
    #expect(UpdateInterval.allCases.compactMap(\.seconds) == [86_400, 604_800, 1_209_600, 2_592_000])
    #expect(UpdateInterval.never.seconds == nil)
    for interval in UpdateInterval.allCases {
        let seconds = interval.seconds ?? 604_800
        #expect(UpdateInterval.current(enabled: interval != .never, seconds: seconds) == interval)
        #expect(UpdateInterval.current(enabled: false, seconds: seconds) == .never)
        for language in Localization.languages where language != "en" {
            #expect(Localization(language)[interval.label] != interval.label)
        }
        let bytes = try JSONEncoder().encode(SettingsMessage.setInterval(interval))
        guard case .setInterval(let value) = try JSONDecoder().decode(SettingsMessage.self, from: bytes) else {
            Issue.record("Expected interval")
            return
        }
        #expect(value == interval)
    }
}

@MainActor @Test func shortSettingsMessagesArriveBeforeClose() async throws {
    let pipe = Pipe()
    let link = SettingsChannel(reader: pipe.fileHandleForReading, writer: pipe.fileHandleForWriting)
    defer { link.close() }
    var received: [String] = []
    link.listen { if case .language(let value) = $0 { received.append(value) } }
    link.send(.language("ja"))
    link.send(.language("zh-Hans"))
    for _ in 0..<100 where received.count < 2 {
        try await Task.sleep(for: .milliseconds(10))
    }
    #expect(received == ["ja", "zh-Hans"])
}

@MainActor @Test func transferredButtonImagesSurviveOverlayRetirement() throws {
    func bitmap() throws -> NSBitmapImageRep {
        try #require(NSBitmapImageRep(bitmapDataPlanes: nil, pixelsWide: 24, pixelsHigh: 24,
            bitsPerSample: 8, samplesPerPixel: 4, hasAlpha: true, isPlanar: false,
            colorSpaceName: .deviceRGB, bytesPerRow: 0, bitsPerPixel: 0))
    }
    func pixels(_ color: NSColor) throws -> Data {
        let image = try bitmap()
        let graphics = try #require(NSGraphicsContext(bitmapImageRep: image))
        graphics.cgContext.setFillColor(color.cgColor)
        graphics.cgContext.fill(CGRect(x: 0, y: 0, width: 24, height: 24))
        return try #require(image.tiffRepresentation)
    }
    let style = LightAppearance(isDark: true, showBorders: false, increaseContrast: false, reduceTransparency: true)
    let pair = try LightFace.Images(close: pixels(.red), quit: pixels(.blue))
    let data = try JSONEncoder().encode(SettingsMessage.face(style, pair))
    guard case let .face(key, images) = try JSONDecoder().decode(SettingsMessage.self, from: data) else {
        Issue.record("Missing button images")
        return
    }
    LightFace.install(key, images: images)
    for _ in 0..<2 {
        for face in [LightFace.close, .quit] {
            let output = try bitmap()
            let graphics = try #require(NSGraphicsContext(bitmapImageRep: output))
            NSGraphicsContext.saveGraphicsState()
            defer { NSGraphicsContext.restoreGraphicsState() }
            NSGraphicsContext.current = graphics
            face.draw(in: CGRect(x: 0, y: 0, width: 24, height: 24), lit: false, appearance: style)
            let center = try #require(output.colorAt(x: 12, y: 12))
            #expect((face == .close ? center.redComponent : center.blueComponent) > 0.9)
            #expect((face == .close ? center.blueComponent : center.redComponent) < 0.1)
        }
        LightFace.releaseDecodedImages()
    }
}
