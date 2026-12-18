import Foundation

struct Localization {
    static let languages = ["en", "zh-Hans", "zh-Hant", "ja", "ko", "fr", "de", "es",
                            "it", "pt", "ru", "ar", "hi", "nl", "tr", "pl", "id"]
    private let bundle: Bundle

    init(_ selection: String) {
        let language = selection.isEmpty
            ? Bundle.preferredLocalizations(from: Self.languages, forPreferences: Locale.preferredLanguages).first ?? "en"
            : selection
        bundle = Bundle.module.path(forResource: language, ofType: "lproj")
            .flatMap(Bundle.init(path:)) ?? .module
    }

    subscript(_ key: String) -> String {
        bundle.localizedString(forKey: key, value: key, table: nil)
    }

    static func name(_ id: String) -> String {
        Locale(identifier: id).localizedString(forIdentifier: id) ?? id
    }
}
