import SwiftUI

@MainActor
final class SettingsDelegate: NSObject, NSApplicationDelegate, NSWindowDelegate {
    private var window: NSWindow?
    private var leaveCoreRunning = false
    private let preferences = SettingsPreferences()
    private let channel = SettingsChannel(reader: .standardInput, writer: .standardOutput)

    func applicationDidFinishLaunching(_ notification: Notification) {
        preferences.send = { [weak self] message in
            self?.channel.send(message)
            if case .language = message { self?.updateMenu() }
        }
        LightFace.share = { [weak self] in self?.channel.send(.face($0, $1)) }
        channel.listen { [weak self] message in
            guard let self else { return }
            switch message {
            case .activate: self.showSettings()
            case .controls(let value): self.preferences.load(value)
            case .trust(let value): self.preferences.trusted = value
            case .updates(let status): self.preferences.updates = status
            case .quit, nil:
                self.leaveCoreRunning = true
                NSApp.terminate(nil)
            default: break
            }
        }
        showSettings()
    }

    func applicationShouldHandleReopen(_ sender: NSApplication, hasVisibleWindows flag: Bool) -> Bool {
        showSettings()
        return false
    }

    @objc private func showSettings() {
        if window == nil {
            NSApp.setActivationPolicy(.regular)
            let controller = NSHostingController(rootView: SettingsRoot(preferences: preferences))
            let panel = NSWindow(contentViewController: controller)
            panel.isReleasedWhenClosed = false
            panel.title = "Drag2Quit"
            panel.titleVisibility = .hidden
            panel.titlebarAppearsTransparent = true
            panel.styleMask.insert(.fullSizeContentView)
            panel.styleMask.remove(.resizable)
            panel.delegate = self
            panel.center()
            panel.setFrameAutosaveName("Drag2QuitSettings")
            window = panel
            updateMenu()
        }
        window?.makeKeyAndOrderFront(nil)
        NSApp.activate()
    }

    func applicationWillTerminate(_ notification: Notification) {
        // Dock Quit and ⌘Q terminate the app. Closing only the window respects
        // the user's background preference.
        if !leaveCoreRunning { channel.send(.quit) }
        channel.close()
    }

    func windowWillClose(_ notification: Notification) {
        leaveCoreRunning = UserDefaults.standard.object(forKey: "runInBackground") as? Bool ?? true
        DispatchQueue.main.async { NSApp.terminate(nil) }
    }

    @objc private func quit() { NSApp.terminate(nil) }

    private func updateMenu() {
        let strings = Localization(preferences.language)
        func item(_ title: String, _ action: Selector, _ key: String) -> NSMenuItem {
            let entry = NSMenuItem(title: strings[title], action: action, keyEquivalent: key)
            entry.target = self
            return entry
        }
        let bar = NSMenu()
        let appMenu = NSMenu()
        bar.addItem(withTitle: "Drag2Quit", action: nil, keyEquivalent: "").submenu = appMenu
        appMenu.addItem(item("Settings…", #selector(showSettings), ","))
        appMenu.addItem(.separator())
        appMenu.addItem(item("Quit Drag2Quit", #selector(quit), "q"))
        let windowMenu = NSMenu(title: strings["Window"])
        windowMenu.addItem(withTitle: strings["Close window"], action: #selector(NSWindow.performClose(_:)), keyEquivalent: "w")
        windowMenu.addItem(withTitle: strings["Minimize"], action: #selector(NSWindow.performMiniaturize(_:)), keyEquivalent: "m")
        bar.addItem(withTitle: windowMenu.title, action: nil, keyEquivalent: "").submenu = windowMenu
        NSApp.mainMenu = bar
    }
}

@MainActor @Observable
final class SettingsPreferences {
    var send: (SettingsMessage) -> Void = { _ in }
    var trusted = true
    var updates = UpdateStatus()
    private var loading = false
    var controls = Controls.load() {
        didSet { if !loading && controls != oldValue { send(.controls(controls)) } }
    }
    var menuIcon = UserDefaults.standard.object(forKey: "menuIcon") as? Bool ?? true {
        didSet { send(.menuIcon(menuIcon)) }
    }
    var language = UserDefaults.standard.string(forKey: "language") ?? "" {
        didSet { send(.language(language)) }
    }

    func load(_ value: Controls) {
        loading = true
        controls = value
        loading = false
    }

    func refresh() { send(.refresh) }
}

private struct SettingsRoot: View {
    @Bindable var preferences: SettingsPreferences

    var body: some View {
        SettingsView(monitor: preferences, localization: Localization(preferences.language),
                     controls: $preferences.controls, menuIcon: $preferences.menuIcon, language: $preferences.language)
    }
}
