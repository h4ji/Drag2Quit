import ServiceManagement
import SwiftUI
import UniformTypeIdentifiers

struct SettingsView: View {
    let monitor: SettingsPreferences
    let localization: Localization
    @Binding var controls: Controls
    @Binding var menuIcon: Bool
    @Binding var language: String
    @AppStorage("runInBackground") private var runInBackground = true
    @State private var login = SMAppService.mainApp.status
    @State private var error: String?

    private var needsAccess: Bool { controls.enabled && !monitor.trusted }

    var body: some View {
        VStack(spacing: 16) {
            HStack(spacing: 12) {
                Image(nsImage: NSApp.applicationIconImage).resizable().frame(width: 54, height: 54)
                VStack(alignment: .leading, spacing: 3) {
                    Text("Drag2Quit").font(.system(size: 23, weight: .semibold, design: .rounded))
                    HStack(spacing: 5) {
                        Circle().fill(controls.enabled ? needsAccess ? Color.orange : .green : .secondary)
                            .frame(width: 7, height: 7)
                        Text(localization[!controls.enabled ? "Off" : needsAccess ? "Accessibility required" : "Active"])
                            .foregroundStyle(.secondary)
                    }.font(.callout)
                }
                Spacer()
                Toggle(localization["Enable Drag2Quit"], isOn: $controls.enabled).labelsHidden().controlSize(.large)
            }
            ScrollView {
                VStack(spacing: 12) {
                    if needsAccess {
                        accessPrompt
                    }
                    Sample(controls: controls, localization: localization).id(controls)
                    gestureSettings
                    generalSettings
                    updateSettings
                    row("arrow.left.arrow.right", "Swap close and quit button") {
                        badge("Experimental", color: .orange)
                        Toggle(localization["Swap close and quit button"], isOn: $controls.swapped).labelsHidden()
                    }.groupBox()
                }
                .padding(.horizontal, 2)
            }
            .scrollBounceBehavior(.basedOnSize)
            .frame(height: min(620, (NSScreen.main?.visibleFrame.height ?? 800) - 160))
        }
        .toggleStyle(.switch).tint(.purple)
        .padding(.horizontal, 24).padding(.top, 8).padding(.bottom, 24)
        .frame(width: 510).fixedSize(horizontal: false, vertical: true)
        .onReceive(NotificationCenter.default.publisher(for: NSApplication.didBecomeActiveNotification)) { _ in
            login = SMAppService.mainApp.status; monitor.refresh()
        }
        .alert("Drag2Quit", isPresented: Binding(get: { error != nil }, set: { if !$0 { error = nil } })) {
            Button("OK") { error = nil }
        } message: { Text(error ?? "") }
    }

    private func badge(_ title: String, color: Color) -> some View {
        Text(localization[title])
            .font(.caption.weight(.medium)).foregroundStyle(color)
            .padding(.horizontal, 7).padding(.vertical, 3)
            .background(color.opacity(0.12), in: Capsule())
            .fixedSize()
    }

    private var gestureSettings: some View {
        VStack(spacing: 0) {
            row("hand.point.up.left", "Gesture") {
                Picker(localization["Gesture"], selection: $controls.drag) {
                    Text(localization["Drag"]).tag(true)
                    Text(localization["Hover"]).tag(false)
                }.labelsHidden().pickerStyle(.segmented).fixedSize()
            }
            Divider()
            row("ruler", "Drag distance") {
                Picker(localization["Drag distance"], selection: $controls.dragDistance) {
                    Text(localization["Near"]).tag(DragDistance.near)
                    Text(localization["Medium"]).tag(DragDistance.medium)
                    Text(localization["Far"]).tag(DragDistance.far)
                }.labelsHidden().pickerStyle(.segmented).fixedSize().disabled(!controls.drag)
            }
            Divider()
            row("cursorarrow", "Return pointer after drag", toggle: $controls.returnCursor)
                .disabled(!controls.drag)
            Divider()
            row("macwindow", "Skip Finder") {
                badge("Recommended", color: .green)
                Toggle(localization["Skip Finder"], isOn: $controls.skipFinder).labelsHidden()
            }
            skippedApps
        }.groupBox()
    }

    private var skippedApps: some View {
        VStack(spacing: 0) {
            Divider()
            row("app.badge.minus", "Skip more apps") {
                Button { addSkippedApps() } label: {
                    Label(localization["Add apps…"], systemImage: "plus")
                }
            }
            ForEach(controls.skippedApps.keys.sorted(), id: \.self) { id in
                Divider()
                HStack {
                    Text(controls.skippedApps[id] ?? id).lineLimit(1).help(id)
                    Spacer()
                    Button { controls.skippedApps.removeValue(forKey: id) } label: {
                        Label(localization["Remove"], systemImage: "minus.circle").labelStyle(.iconOnly)
                    }.buttonStyle(.borderless).help(localization["Remove"])
                }.padding(.leading, 28).frame(minHeight: 34)
            }
        }.padding(.leading, 28)
    }

    private var generalSettings: some View {
        VStack(spacing: 0) {
            row("arrow.triangle.2.circlepath", "Run in background", toggle: $runInBackground)
            Divider()
            row("menubar.rectangle", "Show in menu bar", toggle: $menuIcon)
            Divider()
            row("power", "Launch at login", toggle: Binding(
                get: { login == .enabled || login == .requiresApproval }, set: setLogin
            ))
            if login == .requiresApproval {
                Button(localization["Open Login Items"]) { SMAppService.openSystemSettingsLoginItems() }
                    .padding(.bottom, 10)
            }
            Divider()
            row("globe", "Language") {
                Picker(localization["Language"], selection: $language) {
                    Text(localization["System default"]).tag("")
                    Divider()
                    ForEach(Localization.languages, id: \.self) { id in Text(Localization.name(id)).tag(id) }
                }.labelsHidden().fixedSize()
            }
        }.groupBox()
    }

    private var updateSettings: some View {
        VStack(spacing: 0) {
            row("arrow.triangle.2.circlepath.circle", "Software Update") {
                Text(Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? "")
                    .foregroundStyle(.secondary)
                Button(localization["Check for Updates…"]) { monitor.send(.checkNow) }
                    .disabled(!monitor.updates.canCheck)
            }
            Divider()
            row("calendar", "Automatically check for updates") {
                Picker(localization["Automatically check for updates"], selection: Binding(
                    get: { monitor.updates.interval }, set: { monitor.send(.setInterval($0)) }
                )) {
                    ForEach(UpdateInterval.allCases, id: \.self) { interval in
                        Text(localization[interval.label]).tag(interval)
                    }
                }.labelsHidden().pickerStyle(.menu).fixedSize()
            }
            Divider()
            row("arrow.down.circle", "Automatically download and install updates", toggle: Binding(
                get: { monitor.updates.installs }, set: { monitor.send(.setInstalls($0)) }
            )).disabled(monitor.updates.interval == .never)
        }.groupBox()
    }

    private var accessPrompt: some View {
        HStack {
            Image(systemName: "lock.shield").foregroundStyle(.orange)
            Text(localization["Allow access to window buttons."]).font(.callout).fixedSize(horizontal: false, vertical: true)
            Spacer()
            Button(localization["Open Settings"]) {
                let prompt = "AXTrustedCheckOptionPrompt"
                _ = AXIsProcessTrustedWithOptions([prompt: true] as CFDictionary)
                if let url = URL(string: "x-apple.systempreferences:com.apple.preference.security?Privacy_Accessibility") {
                    NSWorkspace.shared.open(url)
                }
            }
            Button { monitor.refresh() } label: { Image(systemName: "arrow.clockwise") }
                .help(localization["Check again"])
        }
    }

    private func addSkippedApps() {
        let panel = NSOpenPanel()
        panel.allowedContentTypes = [.applicationBundle]
        panel.directoryURL = URL(fileURLWithPath: "/Applications")
        panel.allowsMultipleSelection = true
        guard panel.runModal() == .OK else { return }
        for url in panel.urls {
            guard let id = Bundle(url: url)?.bundleIdentifier else { continue }
            if id == "com.apple.finder" {
                controls.skipFinder = true
            } else if id != Bundle.main.bundleIdentifier {
                controls.skippedApps[id] = FileManager.default.displayName(atPath: url.path)
            }
        }
    }

    private func setLogin(_ enabled: Bool) {
        do {
            if enabled { try SMAppService.mainApp.register() }
            else { try SMAppService.mainApp.unregister() }
        } catch { self.error = error.localizedDescription }
        login = SMAppService.mainApp.status
    }

    private func row(_ symbol: String, _ title: String, toggle: Binding<Bool>) -> some View {
        row(symbol, title) { Toggle(localization[title], isOn: toggle).labelsHidden() }
    }

    private func row<Content: View>(_ symbol: String, _ title: String, @ViewBuilder value: () -> Content) -> some View {
        HStack(spacing: 10) {
            Image(systemName: symbol).foregroundStyle(.secondary).frame(width: 18)
            Text(localization[title])
            Spacer()
            value()
        }.frame(minHeight: 43)
    }
}

private extension View {
    func groupBox() -> some View {
        padding(.horizontal, 14)
            .background(.background.secondary, in: RoundedRectangle(cornerRadius: 14))
            .overlay { RoundedRectangle(cornerRadius: 14).strokeBorder(.separator.opacity(0.55)) }
    }
}

private struct Sample: View {
    let controls: Controls
    let localization: Localization
    @State private var result: Action?

    var body: some View {
        VStack(spacing: 0) {
            if let result {
                VStack(spacing: 9) {
                    Image(systemName: result == .quit ? "power.circle.fill" : "macwindow")
                        .font(.title).foregroundStyle(.purple)
                    Text(localization[result == .quit ? "Sample app quit" : "Window closed. The app is still running."])
                    Button(localization["Try again"]) { self.result = nil }
                }.frame(maxWidth: .infinity, maxHeight: .infinity)
            } else {
                HStack {
                    SampleButtons(controls: controls) { result = $0 }.frame(width: 148, height: 38)
                    Spacer()
                }
                .overlay { Text(localization["Sample window"]).font(.callout.weight(.medium)).allowsHitTesting(false) }
                .background(.primary.opacity(0.045))
                Divider()
                VStack(spacing: 8) {
                    HStack(spacing: 18) {
                        Label(localization["Close window"], systemImage: "xmark.circle.fill").foregroundStyle(.red)
                        if controls.enabled {
                            Label(localization["Quit app"], systemImage: "power.circle.fill")
                                .foregroundStyle(LinearGradient(colors: [.purple, .pink, .red],
                                                                startPoint: .leading, endPoint: .trailing))
                        }
                    }.font(.callout.weight(.medium))
                    Text(localization[!controls.enabled ? "Click the red button." :
                            controls.drag ? "Drag the first button all the way left and release." :
                                "Hover over the lights to reveal another button."])
                        .foregroundStyle(.secondary).font(.callout).multilineTextAlignment(.center)
                }.padding(.horizontal, 12).frame(maxWidth: .infinity, maxHeight: .infinity)
            }
        }
        .frame(height: 121)
        .background(.background, in: RoundedRectangle(cornerRadius: 12))
        .clipShape(RoundedRectangle(cornerRadius: 12))
        .shadow(color: .black.opacity(0.12), radius: 8, y: 4)
        .padding(18)
        .background(LinearGradient(colors: [.purple.opacity(0.25), .indigo.opacity(0.14), .pink.opacity(0.18)],
                                   startPoint: .topLeading, endPoint: .bottomTrailing),
                    in: RoundedRectangle(cornerRadius: 18))
    }
}

private struct SampleButtons: NSViewRepresentable {
    let controls: Controls
    let perform: (Action) -> Void

    func makeNSView(context: Context) -> TrafficLights { TrafficLights(sample: true) }

    static func dismantleNSView(_ view: TrafficLights, coordinator: ()) {
        view.reset()
        view.perform = { _ in }
    }

    func updateNSView(_ view: TrafficLights, context: Context) {
        let close = CGRect(x: 78, y: 11, width: 16, height: 16)
        let layout = Layout(close: close, neighbors: [22, 44].map { close.offsetBy(dx: $0, dy: 0) },
                            controls: controls, screen: CGRect(x: 0, y: 0, width: 148, height: 38))
        view.perform = perform
        view.display(layout, expanded: false, lit: false)
    }
}
