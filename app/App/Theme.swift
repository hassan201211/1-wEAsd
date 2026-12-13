import UIKit

/// Official PlayStation 5 / Rockstar Games / Apple Design dark obsidian & crisp white theme.
/// Adapts spacing, typography, and corner geometry cleanly across iPhone and iPad.
enum Theme {
    static let appName = "FIVE RP"
    static let telegramURL = URL(string: "https://t.me/fivestarport")!
    static let instagramURL = URL(string: "https://instagram.com/")!
    static let tiktokURL = URL(string: "https://tiktok.com/")!
    /// Direct or Gofile/MediaFire cloud download link for the GTA V iOS game archive.
    static let gameCloudDownloadURL = "https://gofile.io/d/M4Plu8ob"
    static let goldAccent = UIColor(red: 0.98, green: 0.77, blue: 0.14, alpha: 1)     // Signature Gold (Social & Online)
    static let appVersion: String = {
        let info = Bundle.main.infoDictionary
        return "v\(info?["CFBundleShortVersionString"] as? String ?? "?")" + (isLite ? " Lite" : "")
    }()
    static let isLite: Bool = (Bundle.main.object(forInfoDictionaryKey: "PGLiteMode") as? Bool ?? false)
        || (ProcessInfo.processInfo.environment["PG_LITE"].map { $0 != "0" } ?? false)

    static var isPad: Bool { UIDevice.current.userInterfaceIdiom == .pad }
    /// Compact iPhones (iPhone 8 / SE 2 & 3 / X / XS / 12 mini / 13 mini: short side <= 390pt).
    static var isCompactPhone: Bool {
        !isPad && min(UIScreen.main.bounds.width, UIScreen.main.bounds.height) <= 390
    }

    // Official Console Obsidian & Crisp White / Platinum Palette
    static let accent = UIColor(red: 0.96, green: 0.97, blue: 0.99, alpha: 1)         // Crisp Console White
    static let accentDeep = UIColor(red: 0.80, green: 0.83, blue: 0.88, alpha: 1)     // Pressed Platinum
    static let hudBlue = UIColor(red: 0.30, green: 0.72, blue: 0.98, alpha: 1)        // GTA V HUD Cyan
    static let rpPurple = UIColor(red: 0.58, green: 0.42, blue: 0.98, alpha: 1)       // FiveM RP Accent
    static let vipEmerald = UIColor(red: 0.22, green: 0.86, blue: 0.52, alpha: 1)     // Online / VIP Free Active
    static let ok = UIColor(red: 0.22, green: 0.86, blue: 0.52, alpha: 1)
    static let warning = UIColor(red: 1.0, green: 0.76, blue: 0.24, alpha: 1)
    static let problem = UIColor(red: 0.96, green: 0.32, blue: 0.34, alpha: 1)
    static let text = UIColor.white
    static let secondaryText = UIColor(white: 1, alpha: 0.70)
    static let tertiaryText = UIColor(white: 1, alpha: 0.46)
    static let night = UIColor(red: 0.04, green: 0.045, blue: 0.06, alpha: 1)
    static let sidebarBg = UIColor(red: 0.05, green: 0.055, blue: 0.075, alpha: 0.94)
    static let cardBg = UIColor(red: 0.09, green: 0.10, blue: 0.13, alpha: 0.86)
    static let panelStroke = UIColor(white: 1, alpha: 0.15)

    static func display(_ size: CGFloat, _ weight: UIFont.Weight = .heavy) -> UIFont {
        let scaled = isPad ? size * 1.12 : (isCompactPhone ? size * 0.88 : size)
        let base = UIFont.systemFont(ofSize: scaled, weight: weight)
        let descriptor = base.fontDescriptor.withDesign(.default) ?? base.fontDescriptor
        return UIFont(descriptor: descriptor, size: scaled)
    }

    static func body(_ size: CGFloat = 15, _ weight: UIFont.Weight = .regular) -> UIFont {
        let scaled = isPad ? size * 1.08 : (isCompactPhone ? size * 0.90 : size)
        return .systemFont(ofSize: scaled, weight: weight)
    }

    static func panel(cornerRadius: CGFloat = 18) -> UIVisualEffectView {
        let panel = UIVisualEffectView(effect: UIBlurEffect(style: .systemUltraThinMaterialDark))
        panel.layer.cornerRadius = cornerRadius
        panel.layer.cornerCurve = .continuous
        panel.clipsToBounds = true
        panel.layer.borderWidth = 1
        panel.layer.borderColor = panelStroke.cgColor
        return panel
    }

    static func backdrop(image name: String, darken: CGFloat = 0.52) -> UIView {
        let view = UIView()
        view.backgroundColor = night
        let art = UIImageView(image: UIImage(named: name))
        art.contentMode = .scaleAspectFill
        art.clipsToBounds = true
        let shade = GradientView(
            colors: [night.withAlphaComponent(0.94), night.withAlphaComponent(darken), night.withAlphaComponent(0.28)],
            locations: [0, 0.48, 1],
            horizontal: true
        )
        let floor = GradientView(
            colors: [.clear, night.withAlphaComponent(0.92)],
            locations: [0.35, 1],
            horizontal: false
        )
        for layer in [art, shade, floor] as [UIView] {
            layer.translatesAutoresizingMaskIntoConstraints = false
            view.addSubview(layer)
            NSLayoutConstraint.activate([
                layer.leadingAnchor.constraint(equalTo: view.leadingAnchor),
                layer.trailingAnchor.constraint(equalTo: view.trailingAnchor),
                layer.topAnchor.constraint(equalTo: view.topAnchor),
                layer.bottomAnchor.constraint(equalTo: view.bottomAnchor)
            ])
        }
        view.isUserInteractionEnabled = false
        return view
    }

    static func dimmedBackdrop(image name: String) -> UIView {
        let view = UIView()
        view.backgroundColor = night
        let art = UIImageView(image: UIImage(named: name))
        art.contentMode = .scaleAspectFill
        art.clipsToBounds = true
        let shade = UIView()
        shade.backgroundColor = night.withAlphaComponent(0.86)
        for layer in [art, shade] {
            layer.translatesAutoresizingMaskIntoConstraints = false
            view.addSubview(layer)
            NSLayoutConstraint.activate([
                layer.leadingAnchor.constraint(equalTo: view.leadingAnchor),
                layer.trailingAnchor.constraint(equalTo: view.trailingAnchor),
                layer.topAnchor.constraint(equalTo: view.topAnchor),
                layer.bottomAnchor.constraint(equalTo: view.bottomAnchor)
            ])
        }
        view.isUserInteractionEnabled = false
        return view
    }

    static func styleSettingsTable(_ table: UITableView) {
        table.backgroundColor = night
        table.backgroundView = dimmedBackdrop(image: "SettingsBackground")
        table.separatorColor = UIColor(white: 1, alpha: 0.09)
    }

    static let rowBackground = UIColor(white: 1, alpha: 0.075)
    static let rowSelected = UIColor(white: 1, alpha: 0.15)

    /// Official PlayStation 5 / Apple Design crisp white capsule primary button.
    static func primaryButton(_ title: String, symbol: String? = nil) -> UIButton {
        var config = UIButton.Configuration.filled()
        config.title = title
        config.image = symbol.map { UIImage(systemName: $0, withConfiguration: UIImage.SymbolConfiguration(weight: .bold)) } ?? nil
        config.imagePadding = 9
        config.cornerStyle = .capsule
        config.baseForegroundColor = UIColor(red: 0.05, green: 0.06, blue: 0.08, alpha: 1)
        config.background.backgroundColor = accent
        config.contentInsets = NSDirectionalEdgeInsets(top: 12, leading: 26, bottom: 12, trailing: 26)
        config.titleTextAttributesTransformer = UIConfigurationTextAttributesTransformer { attributes in
            var attributes = attributes
            attributes.font = display(16.5, .bold)
            return attributes
        }
        let button = UIButton(configuration: config)
        button.configurationUpdateHandler = { button in
            button.configuration?.background.backgroundColor = button.isEnabled
                ? (button.isHighlighted ? accentDeep : accent)
                : UIColor(white: 1, alpha: 0.14)
            button.configuration?.baseForegroundColor = button.isEnabled
                ? UIColor(red: 0.05, green: 0.06, blue: 0.08, alpha: 1)
                : UIColor(white: 1, alpha: 0.55)
        }
        button.layer.shadowColor = UIColor.white.cgColor
        button.layer.shadowOpacity = 0.18
        button.layer.shadowRadius = 14
        button.layer.shadowOffset = .zero
        return button
    }

    static func glassButton(_ title: String, symbol: String) -> UIButton {
        var config = UIButton.Configuration.gray()
        config.title = title
        config.image = UIImage(systemName: symbol, withConfiguration: UIImage.SymbolConfiguration(weight: .semibold))
        config.imagePadding = 8
        config.cornerStyle = .capsule
        config.baseForegroundColor = text
        config.background.backgroundColor = UIColor(white: 1, alpha: 0.11)
        config.background.strokeColor = UIColor(white: 1, alpha: 0.18)
        config.background.strokeWidth = 1
        config.contentInsets = NSDirectionalEdgeInsets(top: 10, leading: 16, bottom: 10, trailing: 16)
        config.titleTextAttributesTransformer = UIConfigurationTextAttributesTransformer { attributes in
            var attributes = attributes
            attributes.font = body(13.5, .semibold)
            return attributes
        }
        return UIButton(configuration: config)
    }

    static func styleNavigation(_ navigation: UINavigationController) {
        let appearance = UINavigationBarAppearance()
        appearance.configureWithTransparentBackground()
        appearance.backgroundEffect = UIBlurEffect(style: .systemUltraThinMaterialDark)
        appearance.titleTextAttributes = [.foregroundColor: text, .font: display(18, .bold)]
        appearance.largeTitleTextAttributes = [.foregroundColor: text, .font: display(28, .heavy)]
        navigation.navigationBar.standardAppearance = appearance
        navigation.navigationBar.scrollEdgeAppearance = appearance
        navigation.navigationBar.compactAppearance = appearance
        navigation.navigationBar.tintColor = accent
        navigation.overrideUserInterfaceStyle = .dark
        navigation.view.tintColor = accent
    }

    /// Standard GTA V lowercase Jenkins one-at-a-time (JOAAT) model hash for instant native vehicle spawning.
    static func joaat(_ string: String) -> UInt32 {
        var hash: UInt32 = 0
        for byte in string.lowercased().utf8 {
            hash = hash &+ UInt32(byte)
            hash = hash &+ (hash << 10)
            hash ^= (hash >> 6)
        }
        hash = hash &+ (hash << 3)
        hash ^= (hash >> 11)
        hash = hash &+ (hash << 15)
        return hash
    }
}

final class GradientView: UIView {
    override class var layerClass: AnyClass { CAGradientLayer.self }
    init(colors: [UIColor], locations: [NSNumber], horizontal: Bool) {
        super.init(frame: .zero)
        let gradient = layer as! CAGradientLayer
        gradient.colors = colors.map(\.cgColor)
        gradient.locations = locations
        gradient.startPoint = horizontal ? CGPoint(x: 0, y: 0.5) : CGPoint(x: 0.5, y: 0)
        gradient.endPoint = horizontal ? CGPoint(x: 1, y: 0.5) : CGPoint(x: 0.5, y: 1)
        isUserInteractionEnabled = false
    }
    required init?(coder: NSCoder) { fatalError("init(coder:) is not used") }
}
