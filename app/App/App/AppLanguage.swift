import Foundation

/// Player-selectable languages for the app's own text: Arabic + Rockstar's 13 official GTA V languages,
/// plus community translations (docs/TRANSLATING.md). Untranslated lines fall back to English.
struct AppLanguage: Equatable {
    /// What Settings saves and the engine reads (PGSelectedGameLanguage): a game locale like "fr-FR",
    /// or a community language's catalog code like "ar", which the engine treats as English.
    let rawValue: String
    let name: String
    /// Use Apple's compiled String Catalog for every selected language ("ar" → ar.lproj).
    /// App language selection is independent of the phone's system locale.
    private let catalogIdentifier: String

    static let arabic = AppLanguage(rawValue: "ar", name: "العربية", catalogIdentifier: "ar")
    static let english = AppLanguage(rawValue: "en-US", name: "English", catalogIdentifier: "en")
    static let gameLanguages = [
        arabic,
        english,
        AppLanguage(rawValue: "fr-FR", name: "Français", catalogIdentifier: "fr"),
        AppLanguage(rawValue: "it-IT", name: "Italiano", catalogIdentifier: "it"),
        AppLanguage(rawValue: "de-DE", name: "Deutsch", catalogIdentifier: "de"),
        AppLanguage(rawValue: "es-ES", name: "Español (España)", catalogIdentifier: "es"),
        AppLanguage(rawValue: "ja-JP", name: "日本語", catalogIdentifier: "ja"),
        AppLanguage(rawValue: "ko-KR", name: "한국어", catalogIdentifier: "ko"),
        AppLanguage(rawValue: "pl-PL", name: "Polski", catalogIdentifier: "pl"),
        AppLanguage(rawValue: "pt-BR", name: "Português (Brasil)", catalogIdentifier: "pt-BR"),
        AppLanguage(rawValue: "ru-RU", name: "Русский", catalogIdentifier: "ru"),
        AppLanguage(rawValue: "zh-CN", name: "简体中文", catalogIdentifier: "zh-Hans"),
        AppLanguage(rawValue: "es-MX", name: "Español (Latinoamérica)", catalogIdentifier: "es-419"),
        AppLanguage(rawValue: "zh-TW", name: "繁體中文", catalogIdentifier: "zh-Hant"),
    ]

    /// The catalog's other languages, each named in its own language.
    static let community: [AppLanguage] = {
        let taken = Set(gameLanguages.map(\.catalogIdentifier) + ["Base"])
        return Bundle.main.localizations.filter { !taken.contains($0) }.map { code in
            let locale = Locale(identifier: code)
            let name = locale.localizedString(forIdentifier: code) ?? code
            return AppLanguage(rawValue: code, name: name.prefix(1).uppercased(with: locale) + name.dropFirst(), catalogIdentifier: code)
        }.sorted { $0.name < $1.name }
    }()

    static var allCases: [AppLanguage] { gameLanguages + community }

    static let changed = Notification.Name("GTA5PortLanguageChanged")
    private static let storageKey = "gtaPortAppLanguage"

    /// Default to Arabic on first launch; respects any language the player selects afterwards.
    static var current: AppLanguage {
        let saved = UserDefaults.standard.string(forKey: storageKey) ?? arabic.rawValue
        return allCases.first { $0.rawValue == saved } ?? .arabic
    }

    static var isArabic: Bool { current.catalogIdentifier == "ar" }

    static func toggleArabicEnglish() {
        select(isArabic ? .english : .arabic)
    }

    static func select(_ language: AppLanguage) {
        guard current != language else { return }
        UserDefaults.standard.set(language.rawValue, forKey: storageKey)
        NotificationCenter.default.post(name: changed, object: nil)
    }

    /// Instant bilingual string helper for custom launcher, FiveM RP, and Free VIP Cheat Menu text.
    static func tr(ar: String, en: String) -> String {
        isArabic ? ar : en
    }

    private static func bundle(for identifier: String) -> Bundle? {
        guard let url = Bundle.main.url(forResource: identifier, withExtension: "lproj") else { return nil }
        return Bundle(url: url)
    }

    /// Localize by a single stable English key, falling back to English.
    /// Automatically rebrands any legacy "GTA V Port" text to Theme.appName ("FIVE RP").
    static func choose(_ text: String) -> String {
        #if targetEnvironment(macCatalyst)
        let key = MacText.replacements[text] ?? text
        #else
        let key = text
        #endif
        let resolved: String
        if current == .english {
            resolved = key
        } else if let localized = bundle(for: current.catalogIdentifier)?.localizedString(forKey: key, value: nil, table: "Localizable"),
                  localized != key {
            resolved = localized
        } else {
            resolved = key
        }
        return resolved.replacingOccurrences(of: "GTA V Port", with: Theme.appName)
    }

    /// Replace numbered arguments in catalog values without locale-sensitive
    /// percent-formatting; dynamic values are not part of translation keys.
    static func interpolate(_ format: String, _ arguments: [String]) -> String {
        var text = format
        for (index, value) in arguments.enumerated().reversed() {
            text = text.replacingOccurrences(of: "{arg\(index)}", with: value)
        }
        return text
    }
}
