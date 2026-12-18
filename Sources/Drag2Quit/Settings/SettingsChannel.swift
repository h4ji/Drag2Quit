import Foundation
import Darwin

enum UpdateInterval: Int, CaseIterable, Codable, Sendable {
    case daily = 1, weekly = 7, fortnightly = 14, monthly = 30, never = 0

    var seconds: TimeInterval? { self == .never ? nil : TimeInterval(rawValue) * 86_400 }

    static func current(enabled: Bool, seconds: TimeInterval) -> Self {
        guard enabled else { return .never }
        return allCases.first { $0.seconds == seconds } ?? .fortnightly
    }

    var label: String {
        switch self {
        case .daily: "Daily"
        case .weekly: "Weekly"
        case .fortnightly: "Every two weeks"
        case .monthly: "Every 30 days"
        case .never: "Never"
        }
    }
}

struct UpdateStatus: Codable, Sendable, Equatable {
    var installs = false
    var canCheck = false
    var interval: UpdateInterval = .fortnightly
}

enum SettingsMessage: Codable, Sendable {
    case checkNow, setInstalls(Bool), updates(UpdateStatus)
    case setInterval(UpdateInterval)
    case activate, refresh, quit
    case controls(Controls), trust(Bool), menuIcon(Bool), language(String)
    case face(LightAppearance, LightFace.Images)
}

// Dedicated inherited pipes: no listener, polling, temporary files or network port.
@MainActor
final class SettingsChannel {
    private let reader: FileHandle
    private let writer: FileHandle
    private let output = DispatchQueue(label: "Drag2Quit.settings.write")

    init(reader: FileHandle, writer: FileHandle) {
        self.reader = reader
        self.writer = writer
    }

    func listen(_ receive: @escaping @MainActor @Sendable (SettingsMessage?) -> Void) {
        DispatchQueue.global(qos: .utility).async { [reader] in
            let decoder = JSONDecoder()
            var buffer = Data()
            // read(upToCount:) can wait for a full buffer on pipes. One POSIX
            // read returns as soon as a slider change or menu command arrives.
            var bytes = [UInt8](repeating: 0, count: 8192)
            while true {
                let count = bytes.withUnsafeMutableBytes { Darwin.read(reader.fileDescriptor, $0.baseAddress, $0.count) }
                if count < 0 && errno == EINTR { continue }
                guard count > 0 else { break }
                buffer.append(contentsOf: bytes.prefix(count))
                while let end = buffer.firstIndex(of: 10) {
                    if let message = try? decoder.decode(SettingsMessage.self, from: buffer[..<end]) {
                        DispatchQueue.main.async { receive(message) }
                    }
                    buffer.removeSubrange(...end)
                }
            }
            DispatchQueue.main.async { receive(nil) }
        }
    }

    func send(_ message: SettingsMessage) {
        output.async { [writer] in
            guard var data = try? JSONEncoder().encode(message) else { return }
            data.append(10)
            try? writer.write(contentsOf: data)
        }
    }

    func close() {
        output.sync { try? writer.close() }
    }
}
