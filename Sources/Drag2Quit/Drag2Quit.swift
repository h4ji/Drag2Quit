import AppKit
import Sparkle

@main @MainActor
final class Drag2Quit: NSObject, NSApplicationDelegate, NSMenuDelegate {
    static func main() {
        // Both roles run the same signed executable, with separate address spaces.
        signal(SIGPIPE, SIG_IGN)
        let app = NSApplication.shared
        let settings = CommandLine.arguments.dropFirst().first == "--settings"
        let delegate: NSApplicationDelegate = settings ? SettingsDelegate() : Drag2Quit()
        app.delegate = delegate
        app.setActivationPolicy(settings ? .regular : .accessory)
        withExtendedLifetime(delegate) { app.run() }
    }

    private let monitor = WindowMonitor()
    private var controls = Controls.load()
    private var language = UserDefaults.standard.string(forKey: "language") ?? ""
    private var menuIcon = UserDefaults.standard.object(forKey: "menuIcon") as? Bool ?? true
    private var statusItem: NSStatusItem?
    private var settings: Process?
    private var channel: SettingsChannel?
    private var terminating = false
    // Only the menu bar process schedules checks or installs updates.
    private let updates = SPUStandardUpdaterController(startingUpdater: false, updaterDelegate: nil, userDriverDelegate: nil)
    private var checkObservation: NSKeyValueObservation?

    func applicationDidFinishLaunching(_ notification: Notification) {
        updates.startUpdater()
        checkObservation = updates.updater.observe(\.canCheckForUpdates) { [weak self] _, _ in
            Task { @MainActor in self?.sendUpdateStatus() }
        }
        monitor.trustChanged = { [weak self] trusted in self?.channel?.send(.trust(trusted)) }
        monitor.configure(controls)
        updateMenus()
        showSettings()
    }

    func applicationShouldHandleReopen(_ sender: NSApplication, hasVisibleWindows flag: Bool) -> Bool {
        showSettings()
        return false
    }

    @objc private func showSettings() {
        if NSApp.activationPolicy() != .accessory { NSApp.setActivationPolicy(.accessory) }
        if let settings, settings.isRunning {
            channel?.send(.activate)
            return
        }
        guard let executable = Bundle.main.executableURL else { return }
        let process = Process()
        process.executableURL = executable
        process.arguments = ["--settings"]
        let input = Pipe(), output = Pipe()
        process.standardInput = input
        process.standardOutput = output
        do {
            try process.run()
        } catch {
            NSApp.presentError(error)
            return
        }
        settings = process
        let link = SettingsChannel(reader: output.fileHandleForReading, writer: input.fileHandleForWriting)
        channel = link
        link.listen { [weak self, weak process] message in
            guard let self, let process, self.settings === process else { return }
            guard let message else {
                self.settings = nil
                self.channel = nil
                if !self.terminating {
                    if NSApp.activationPolicy() != .accessory { NSApp.setActivationPolicy(.accessory) }
                    if self.statusItem == nil { self.updateMenus() }
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                        malloc_zone_pressure_relief(nil, 0)
                    }
                }
                return
            }
            self.receive(message)
        }
        link.send(.controls(controls))
        link.send(.trust(monitor.trusted))
        sendUpdateStatus()
        updateMenus()
    }

    private func sendUpdateStatus() {
        let updater = updates.updater
        let interval = UpdateInterval.current(enabled: updater.automaticallyChecksForUpdates,
                                              seconds: updater.updateCheckInterval)
        channel?.send(.updates(UpdateStatus(installs: interval != .never && updater.automaticallyDownloadsUpdates,
                                           canCheck: updater.canCheckForUpdates, interval: interval)))
    }

    @objc private func checkNow() {
        guard updates.updater.canCheckForUpdates else { return }
        updates.checkForUpdates(nil)
    }

    private func receive(_ message: SettingsMessage) {
        switch message {
        case .checkNow: checkNow()
        case .setInterval(let interval):
            let updater = updates.updater
            if let seconds = interval.seconds {
                updater.updateCheckInterval = seconds
                updater.automaticallyChecksForUpdates = true
            } else {
                updater.automaticallyDownloadsUpdates = false
                updater.automaticallyChecksForUpdates = false
            }
            sendUpdateStatus()
        case .setInstalls(let enabled):
            updates.updater.automaticallyDownloadsUpdates = enabled && updates.updater.automaticallyChecksForUpdates
            sendUpdateStatus()
        case .controls(let value): apply(value)
        case .menuIcon(let value):
            menuIcon = value
            UserDefaults.standard.set(value, forKey: "menuIcon")
            updateMenus()
        case .language(let value):
            language = value
            UserDefaults.standard.set(value, forKey: "language")
            updateMenus()
        case .refresh:
            monitor.refresh()
            channel?.send(.trust(monitor.trusted))
        case .face(let appearance, let images): LightFace.install(appearance, images: images)
        case .quit: quit()
        default: break
        }
    }

    func applicationWillTerminate(_ notification: Notification) {
        terminating = true
        channel?.send(.quit)
        channel?.close()
    }

    private func apply(_ value: Controls) {
        guard value != controls else { return }
        controls = value
        controls.save()
        monitor.configure(value)
        updateMenus()
    }

    @objc private func toggleEnabled() {
        var value = controls
        value.enabled.toggle()
        apply(value)
        channel?.send(.controls(value))
    }

    @objc private func chooseGesture(_ sender: NSMenuItem) {
        var value = controls
        value.drag = sender.tag == 1
        apply(value)
        channel?.send(.controls(value))
    }

    @objc private func quit() { NSApp.terminate(nil) }

    private func updateMenus() {
        guard menuIcon || settings == nil else {
            if let statusItem { NSStatusBar.system.removeStatusItem(statusItem) }
            statusItem = nil
            return
        }
        if statusItem == nil {
            statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.squareLength)
            statusItem?.button?.image = NSImage(systemSymbolName: "circle.grid.2x2.fill", accessibilityDescription: "Drag2Quit")
            let menu = NSMenu()
            menu.delegate = self
            statusItem?.menu = menu
        }
    }

    func menuNeedsUpdate(_ menu: NSMenu) {
        menu.removeAllItems()
        let strings = Localization(language)
        func item(_ title: String, _ action: Selector, _ key: String = "") -> NSMenuItem {
            let entry = NSMenuItem(title: strings[title], action: action, keyEquivalent: key)
            entry.target = self
            return entry
        }
        menu.addItem(item("Settings…", #selector(showSettings), ","))
        let check = item("Check for Updates…", #selector(checkNow))
        check.isEnabled = updates.updater.canCheckForUpdates
        menu.autoenablesItems = false
        menu.addItem(check)
        menu.addItem(.separator())
        let enabled = item("Enable Drag2Quit", #selector(toggleEnabled))
        enabled.state = controls.enabled ? .on : .off
        menu.addItem(enabled)
        for (label, drag) in [("Drag", true), ("Hover", false)] {
            let gesture = item(label, #selector(chooseGesture(_:)))
            gesture.tag = drag ? 1 : 0
            gesture.state = controls.drag == drag ? .on : .off
            menu.addItem(gesture)
        }
        menu.addItem(.separator())
        menu.addItem(item("Quit Drag2Quit", #selector(quit), "q"))
    }
}

extension Controls {
    static func load() -> Self {
        guard let data = UserDefaults.standard.data(forKey: "controls"),
              let saved = try? PropertyListDecoder().decode(Self.self, from: data) else { return Self() }
        return saved
    }

    func save() {
        UserDefaults.standard.set(try? PropertyListEncoder().encode(self), forKey: "controls")
    }
}
