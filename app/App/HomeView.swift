import UIKit

/// Merged Ultimate Start Screen ("GTA V RP EDITION · Midnight Luxury"):
/// - Rainy midnight Los Santos Bugatti + LSPD + Chopper hero artwork
/// - Top-left iconic "GTA V · RP EDITION" emblem + clickable live status/files pill
/// - Top-right single frosted-glass utility bar (Language, Settings, Controls, Mods, Log)
/// - Right floating stack of 3 crisp mode cards with artwork thumbnails:
///   1) Story Mode (GTA V Campaign Missions ONLY)
///   2) GTA Online (Online Servers & Heist Missions)
///   3) FiveM Real Life RP (RP Servers: Gangs, Phone, Cars, Real Map, NO Cheats)
/// - Bottom-right glowing CTA ("▶ العب الآن" for Story, "▶ اختيار السيرفر واللعب" for Online & FiveM RP)
/// - Fully responsive from iPhone 8 (667x375) & iPad 9th Gen (1080x810) up to Pro Max / iPad Pro.
final class HomeView: UIView {
    enum FilesState { case ready, attention, problem, busy }

    #if targetEnvironment(macCatalyst)
    static func macScale(forHeight height: CGFloat) -> CGFloat { min(max(height / 1000, 1), 2) }
    override func layoutSubviews() {
        super.layoutSubviews()
        let scale = (window?.screen.scale ?? 2) * transform.a
        func sharpen(_ view: UIView) {
            if view.contentScaleFactor != scale { view.contentScaleFactor = scale }
            view.subviews.forEach(sharpen)
        }
        sharpen(self)
    }
    #endif

    // Public controls wired by NativePortViewController
    let playButton = HomeView.makePlayButton()
    let settingsButton = HomeView.makeIconButton("gearshape.fill")
    let layoutButton = HomeView.makeIconButton("gamecontroller.fill")
    let telegramButton = Theme.glassButton("Community", symbol: "paperplane.fill")
    let preloadLabel = UILabel()
    let controllerLabel = UILabel()

    var onFiles: (() -> Void)?
    var onMode: ((Int) -> Void)?
    var onMap: ((Int) -> Void)?
    var onOpenMods: (() -> Void)?
    var onImportZip: (() -> Void)?
    var onOpenServerBrowser: ((GameSettings.LaunchExperience) -> Void)?

    // Full-bleed midnight luxury background
    private let bgImageView = UIImageView()
    private let rightScrim = GradientView(
        colors: [Theme.night.withAlphaComponent(0.15), Theme.night.withAlphaComponent(0.45), Theme.night.withAlphaComponent(0.92)],
        locations: [0, 0.56, 1],
        horizontal: true
    )
    private let bottomScrim = GradientView(
        colors: [.clear, Theme.night.withAlphaComponent(0.75)],
        locations: [0.60, 1],
        horizontal: false
    )

    // Top-left iconic branding + live status/files pill
    private let brandRow = UIStackView()
    private let gtaTitleLabel = UILabel()
    private let rpEditionPill = UILabel()
    private let filesPill = UIControl()
    private let filesIcon = UIImageView()
    private let filesSpinner = UIActivityIndicatorView(style: .medium)
    private let filesLabel = UILabel()

    // Top-right frosted utility bar
    private let utilityPill = UIVisualEffectView(effect: UIBlurEffect(style: .systemChromeMaterialDark))
    private let languageButton = UIButton(type: .system)
    private let modsButton = HomeView.makeIconButton("puzzlepiece.extension.fill")
    private let logToggleButton = HomeView.makeIconButton("terminal.fill")

    // Right floating vertical stack (3 mode cards + primary CTA)
    private let rightColumn = UIStackView()
    private var modeCards: [SideModeCardView] = []
    private var selectedExperience: GameSettings.LaunchExperience = GameSettings.shared.launchExperience
    private let serverBrowserTrigger = UIButton(type: .system)

    // Collapsible log drawer
    private let logDrawer = UIVisualEffectView(effect: UIBlurEffect(style: .systemChromeMaterialDark))
    private let logTitleLabel = UILabel()

    init(modes: [(title: String, symbol: String)], log: UIView) {
        super.init(frame: .zero)
        backgroundColor = Theme.night
        semanticContentAttribute = .forceLeftToRight

        setupBackdrop()
        setupTopLeftBranding()
        setupTopRightUtilityBar()
        setupRightModeStack()
        setupLogDrawer(log: log)

        applyExperience(selectedExperience, animated: false, notify: false)
        refreshLanguage()
    }

    required init?(coder: NSCoder) { fatalError("init(coder:) is not used") }

    // MARK: - Backdrop

    private func setupBackdrop() {
        bgImageView.contentMode = .scaleAspectFill
        bgImageView.clipsToBounds = true
        bgImageView.image = UIImage(named: "HeroUltimate") ?? UIImage(named: "StartBackground")
        pin(bgImageView, to: self)
        pin(rightScrim, to: self)
        pin(bottomScrim, to: self)
    }

    // MARK: - Top-Left Iconic "GTA V · RP EDITION" & Live Status Pill

    private func setupTopLeftBranding() {
        gtaTitleLabel.text = "FIVE RP"
        gtaTitleLabel.font = Theme.display(Theme.isPad ? 36 : (Theme.isCompactPhone ? 24 : 29), .black)
        gtaTitleLabel.textColor = .white
        gtaTitleLabel.layer.shadowColor = UIColor.black.cgColor
        gtaTitleLabel.layer.shadowOpacity = 0.75
        gtaTitleLabel.layer.shadowRadius = 8
        gtaTitleLabel.layer.shadowOffset = CGSize(width: 0, height: 2)

        rpEditionPill.text = "  GTA V EDITION  "
        rpEditionPill.font = Theme.display(Theme.isPad ? 13 : (Theme.isCompactPhone ? 10 : 11.5), .heavy)
        rpEditionPill.textColor = .white
        rpEditionPill.backgroundColor = Theme.rpPurple
        rpEditionPill.layer.cornerRadius = 11
        rpEditionPill.clipsToBounds = true
        rpEditionPill.layer.borderWidth = 1
        rpEditionPill.layer.borderColor = UIColor.white.withAlphaComponent(0.35).cgColor
        rpEditionPill.heightAnchor.constraint(equalToConstant: Theme.isCompactPhone ? 22 : 26).isActive = true

        brandRow.axis = .horizontal
        brandRow.spacing = 10
        brandRow.alignment = .center
        brandRow.addArrangedSubview(gtaTitleLabel)
        brandRow.addArrangedSubview(rpEditionPill)
        brandRow.translatesAutoresizingMaskIntoConstraints = false
        addSubview(brandRow)

        // Clickable Files / Live Online Status Pill
        filesPill.backgroundColor = UIColor.black.withAlphaComponent(0.55)
        filesPill.layer.cornerRadius = 14
        filesPill.layer.cornerCurve = .continuous
        filesPill.layer.borderWidth = 1
        filesPill.layer.borderColor = UIColor(white: 1, alpha: 0.16).cgColor
        filesPill.translatesAutoresizingMaskIntoConstraints = false
        filesPill.addAction(UIAction { [weak self] _ in self?.onFiles?() }, for: .touchUpInside)

        filesSpinner.color = .white
        filesSpinner.transform = CGAffineTransform(scaleX: 0.65, y: 0.65)
        filesLabel.font = Theme.body(Theme.isCompactPhone ? 10.5 : 11.5, .bold)
        filesLabel.textColor = .white
        filesLabel.lineBreakMode = .byTruncatingTail

        let pillStack = UIStackView(arrangedSubviews: [filesIcon, filesSpinner, filesLabel])
        pillStack.spacing = 6
        pillStack.alignment = .center
        pillStack.isUserInteractionEnabled = false
        pillStack.translatesAutoresizingMaskIntoConstraints = false
        filesPill.addSubview(pillStack)
        addSubview(filesPill)

        // Subtle controller label at bottom-left
        controllerLabel.font = .monospacedDigitSystemFont(ofSize: 10.5, weight: .semibold)
        controllerLabel.textColor = UIColor(white: 1, alpha: 0.65)
        controllerLabel.translatesAutoresizingMaskIntoConstraints = false
        addSubview(controllerLabel)

        preloadLabel.isHidden = true
        preloadLabel.translatesAutoresizingMaskIntoConstraints = false
        addSubview(preloadLabel)

        let guide = safeAreaLayoutGuide
        let hPad: CGFloat = Theme.isPad ? 28 : (Theme.isCompactPhone ? 14 : 18)
        NSLayoutConstraint.activate([
            brandRow.topAnchor.constraint(equalTo: guide.topAnchor, constant: Theme.isPad ? 18 : (Theme.isCompactPhone ? 10 : 14)),
            brandRow.leadingAnchor.constraint(equalTo: guide.leadingAnchor, constant: hPad),

            filesPill.topAnchor.constraint(equalTo: brandRow.bottomAnchor, constant: 6),
            filesPill.leadingAnchor.constraint(equalTo: brandRow.leadingAnchor),
            filesPill.heightAnchor.constraint(equalToConstant: Theme.isCompactPhone ? 26 : 30),
            filesPill.widthAnchor.constraint(lessThanOrEqualToConstant: Theme.isPad ? 290 : (Theme.isCompactPhone ? 205 : 240)),

            pillStack.leadingAnchor.constraint(equalTo: filesPill.leadingAnchor, constant: 10),
            pillStack.trailingAnchor.constraint(equalTo: filesPill.trailingAnchor, constant: -10),
            pillStack.centerYAnchor.constraint(equalTo: filesPill.centerYAnchor),

            controllerLabel.leadingAnchor.constraint(equalTo: guide.leadingAnchor, constant: hPad),
            controllerLabel.bottomAnchor.constraint(equalTo: guide.bottomAnchor, constant: Theme.isCompactPhone ? -8 : -14),
        ])
    }

    // MARK: - Top-Right Frosted Utility Bar

    private func setupTopRightUtilityBar() {
        utilityPill.layer.cornerRadius = 18
        utilityPill.layer.cornerCurve = .continuous
        utilityPill.clipsToBounds = true
        utilityPill.layer.borderWidth = 1
        utilityPill.layer.borderColor = UIColor(white: 1, alpha: 0.16).cgColor
        utilityPill.translatesAutoresizingMaskIntoConstraints = false
        addSubview(utilityPill)

        var langCfg = UIButton.Configuration.plain()
        langCfg.image = UIImage(systemName: "globe", withConfiguration: UIImage.SymbolConfiguration(pointSize: 12, weight: .semibold))
        langCfg.imagePadding = 5
        langCfg.baseForegroundColor = .white
        langCfg.contentInsets = NSDirectionalEdgeInsets(top: 5, leading: 8, bottom: 5, trailing: 8)
        langCfg.titleTextAttributesTransformer = UIConfigurationTextAttributesTransformer { a in
            var a = a; a.font = Theme.body(11.5, .bold); return a
        }
        languageButton.configuration = langCfg
        languageButton.addAction(UIAction { _ in AppLanguage.toggleArabicEnglish() }, for: .touchUpInside)

        modsButton.addAction(UIAction { [weak self] _ in
            if let open = self?.onOpenMods { open() }
            else { self?.settingsButton.sendActions(for: .touchUpInside) }
        }, for: .touchUpInside)

        logToggleButton.addAction(UIAction { [weak self] _ in
            guard let self else { return }
            let show = self.logDrawer.isHidden
            self.logDrawer.isHidden = !show
            if show { self.bringSubviewToFront(self.logDrawer) }
        }, for: .touchUpInside)

        let sep = UIView()
        sep.backgroundColor = UIColor(white: 1, alpha: 0.2)
        sep.widthAnchor.constraint(equalToConstant: 1).isActive = true
        sep.heightAnchor.constraint(equalToConstant: 16).isActive = true

        let row = UIStackView(arrangedSubviews: [logToggleButton, modsButton, layoutButton, settingsButton, sep, languageButton])
        row.axis = .horizontal
        row.spacing = Theme.isCompactPhone ? 4 : 6
        row.alignment = .center
        row.translatesAutoresizingMaskIntoConstraints = false
        utilityPill.contentView.addSubview(row)

        let guide = safeAreaLayoutGuide
        let hPad: CGFloat = Theme.isPad ? 28 : (Theme.isCompactPhone ? 14 : 18)
        NSLayoutConstraint.activate([
            utilityPill.topAnchor.constraint(equalTo: guide.topAnchor, constant: Theme.isPad ? 18 : (Theme.isCompactPhone ? 10 : 14)),
            utilityPill.trailingAnchor.constraint(equalTo: guide.trailingAnchor, constant: -hPad),
            utilityPill.heightAnchor.constraint(equalToConstant: Theme.isCompactPhone ? 32 : 36),

            row.leadingAnchor.constraint(equalTo: utilityPill.contentView.leadingAnchor, constant: 8),
            row.trailingAnchor.constraint(equalTo: utilityPill.contentView.trailingAnchor, constant: -8),
            row.centerYAnchor.constraint(equalTo: utilityPill.contentView.centerYAnchor),
        ])
    }

    // MARK: - Right Floating Vertical 3-Mode Stack + Glowing Launch CTA

    private func setupRightModeStack() {
        rightColumn.axis = .vertical
        rightColumn.spacing = Theme.isPad ? 12 : (Theme.isCompactPhone ? 7 : 10)
        rightColumn.alignment = .fill
        rightColumn.translatesAutoresizingMaskIntoConstraints = false
        addSubview(rightColumn)

        for exp in GameSettings.LaunchExperience.allCases {
            let card = SideModeCardView(experience: exp)
            card.addAction(UIAction { [weak self] _ in
                self?.applyExperience(exp, animated: true, notify: true)
            }, for: .touchUpInside)
            modeCards.append(card)
            rightColumn.addArrangedSubview(card)
        }

        // Direct Play Button (shown when Story Mode is selected)
        playButton.heightAnchor.constraint(equalToConstant: Theme.isPad ? 52 : (Theme.isCompactPhone ? 38 : 46)).isActive = true
        rightColumn.addArrangedSubview(playButton)

        // Server Browser Button (shown when Online or FiveM RP is selected)
        var srvCfg = UIButton.Configuration.filled()
        srvCfg.image = UIImage(systemName: "play.fill", withConfiguration: UIImage.SymbolConfiguration(pointSize: 13, weight: .bold))
        srvCfg.imagePadding = 9
        srvCfg.cornerStyle = .capsule
        srvCfg.baseBackgroundColor = UIColor(red: 0.94, green: 0.92, blue: 1.0, alpha: 1)
        srvCfg.baseForegroundColor = UIColor(red: 0.05, green: 0.05, blue: 0.09, alpha: 1)
        srvCfg.titleTextAttributesTransformer = UIConfigurationTextAttributesTransformer { a in
            var a = a; a.font = Theme.display(16, .heavy); return a
        }
        serverBrowserTrigger.configuration = srvCfg
        serverBrowserTrigger.layer.shadowColor = Theme.rpPurple.cgColor
        serverBrowserTrigger.layer.shadowOpacity = 0.45
        serverBrowserTrigger.layer.shadowRadius = 16
        serverBrowserTrigger.layer.shadowOffset = .zero
        serverBrowserTrigger.heightAnchor.constraint(equalToConstant: Theme.isPad ? 52 : (Theme.isCompactPhone ? 38 : 46)).isActive = true
        serverBrowserTrigger.addAction(UIAction { [weak self] _ in
            guard let self else { return }
            if let open = self.onOpenServerBrowser {
                open(self.selectedExperience)
            } else {
                self.playButton.sendActions(for: .touchUpInside)
            }
        }, for: .touchUpInside)
        rightColumn.addArrangedSubview(serverBrowserTrigger)

        let guide = safeAreaLayoutGuide
        let hPad: CGFloat = Theme.isPad ? 28 : (Theme.isCompactPhone ? 14 : 18)
        let colRatio: CGFloat = Theme.isPad ? 0.36 : (Theme.isCompactPhone ? 0.43 : 0.40)
        NSLayoutConstraint.activate([
            rightColumn.trailingAnchor.constraint(equalTo: guide.trailingAnchor, constant: -hPad),
            rightColumn.bottomAnchor.constraint(equalTo: guide.bottomAnchor, constant: Theme.isPad ? -24 : (Theme.isCompactPhone ? -10 : -16)),
            rightColumn.widthAnchor.constraint(equalTo: guide.widthAnchor, multiplier: colRatio),
            rightColumn.topAnchor.constraint(greaterThanOrEqualTo: utilityPill.bottomAnchor, constant: Theme.isCompactPhone ? 8 : 14),
        ])
    }

    private func setupLogDrawer(log: UIView) {
        logDrawer.layer.cornerRadius = 18
        logDrawer.layer.cornerCurve = .continuous
        logDrawer.clipsToBounds = true
        logDrawer.layer.borderWidth = 1
        logDrawer.layer.borderColor = UIColor(white: 1, alpha: 0.16).cgColor
        logDrawer.isHidden = true
        logDrawer.translatesAutoresizingMaskIntoConstraints = false
        addSubview(logDrawer)

        logTitleLabel.font = Theme.body(13, .bold)
        logTitleLabel.textColor = .white
        logTitleLabel.translatesAutoresizingMaskIntoConstraints = false
        logDrawer.contentView.addSubview(logTitleLabel)

        let closeBtn = UIButton(type: .system)
        closeBtn.setImage(UIImage(systemName: "xmark.circle.fill", withConfiguration: UIImage.SymbolConfiguration(pointSize: 18, weight: .semibold)), for: .normal)
        closeBtn.tintColor = .white
        closeBtn.translatesAutoresizingMaskIntoConstraints = false
        closeBtn.addAction(UIAction { [weak self] _ in self?.logDrawer.isHidden = true }, for: .touchUpInside)
        logDrawer.contentView.addSubview(closeBtn)

        log.isHidden = false
        log.translatesAutoresizingMaskIntoConstraints = false
        logDrawer.contentView.addSubview(log)

        let guide = safeAreaLayoutGuide
        NSLayoutConstraint.activate([
            logDrawer.topAnchor.constraint(equalTo: utilityPill.bottomAnchor, constant: 12),
            logDrawer.bottomAnchor.constraint(equalTo: guide.bottomAnchor, constant: -14),
            logDrawer.leadingAnchor.constraint(equalTo: guide.leadingAnchor, constant: 20),
            logDrawer.trailingAnchor.constraint(equalTo: guide.trailingAnchor, constant: -20),

            logTitleLabel.topAnchor.constraint(equalTo: logDrawer.contentView.topAnchor, constant: 12),
            logTitleLabel.leadingAnchor.constraint(equalTo: logDrawer.contentView.leadingAnchor, constant: 14),

            closeBtn.centerYAnchor.constraint(equalTo: logTitleLabel.centerYAnchor),
            closeBtn.trailingAnchor.constraint(equalTo: logDrawer.contentView.trailingAnchor, constant: -12),

            log.topAnchor.constraint(equalTo: logTitleLabel.bottomAnchor, constant: 10),
            log.leadingAnchor.constraint(equalTo: logDrawer.contentView.leadingAnchor, constant: 12),
            log.trailingAnchor.constraint(equalTo: logDrawer.contentView.trailingAnchor, constant: -12),
            log.bottomAnchor.constraint(equalTo: logDrawer.contentView.bottomAnchor, constant: -12),
        ])
    }

    // MARK: - Experience Selection

    private func applyExperience(_ exp: GameSettings.LaunchExperience, animated: Bool, notify: Bool) {
        selectedExperience = exp
        GameSettings.shared.launchExperience = exp

        // Keep HeroUltimate for FiveM RP (signature rainy Bugatti + LSPD), crossfade cleanly if Story/Online
        let nextImageName = (exp == .realLifeRP) ? "HeroUltimate" : exp.heroImageName
        let nextImage = UIImage(named: nextImageName) ?? UIImage(named: "HeroUltimate") ?? UIImage(named: "StartBackground")
        if animated {
            UIView.transition(with: bgImageView, duration: 0.32, options: [.transitionCrossDissolve, .allowUserInteraction]) {
                self.bgImageView.image = nextImage
            }
            UIImpactFeedbackGenerator(style: .light).impactOccurred()
        } else {
            bgImageView.image = nextImage
        }

        for card in modeCards {
            card.setSelected(card.experience == exp, animated: animated)
        }

        // Story Mode launches directly; Online & FiveM RP open the Server Browser!
        let usesServerBrowser = (exp != .story)
        playButton.isHidden = usesServerBrowser
        serverBrowserTrigger.isHidden = !usesServerBrowser
        serverBrowserTrigger.layer.shadowColor = (exp == .realLifeRP ? Theme.rpPurple : Theme.vipEmerald).cgColor

        if notify {
            onMap?(0)
            onMode?(exp == .story ? 0 : 1)
        }
    }

    // MARK: - Public Sync Methods

    func refreshLanguage() {
        languageButton.configuration?.title = AppLanguage.tr(ar: "العربية", en: "EN")
        playButton.configuration?.title = AppLanguage.tr(ar: "العب الآن", en: "Play Story Mode")
        serverBrowserTrigger.configuration?.title = AppLanguage.tr(ar: "اختيار السيرفر واللعب", en: "Select Server & Play")
        logTitleLabel.text = AppLanguage.tr(
            ar: "سجل النظام · iOS \(UIDevice.current.systemVersion) · \(GameSettings.shared.tier.memoryLimitMB) MB",
            en: "Engine Log · iOS \(UIDevice.current.systemVersion) · \(GameSettings.shared.tier.memoryLimitMB) MB"
        )
        modeCards.forEach { $0.refreshLanguage() }
    }

    func setFiles(_ state: FilesState, title: String, detail: String) {
        if state == .ready {
            filesLabel.text = AppLanguage.tr(ar: "جاهز للتشغيل · 1,420 لاعب متصل", en: "Ready · 1,420 Online")
        } else {
            filesLabel.text = title
        }
        filesSpinner.isHidden = state != .busy
        filesIcon.isHidden = state == .busy
        if state == .busy { filesSpinner.startAnimating() } else { filesSpinner.stopAnimating() }

        let (symbol, color): (String, UIColor) = switch state {
        case .ready: ("checkmark.shield.fill", Theme.ok)
        case .attention: ("folder.badge.plus", Theme.warning)
        case .problem: ("exclamationmark.triangle.fill", Theme.problem)
        case .busy: ("", .white)
        }
        filesIcon.image = symbol.isEmpty ? nil : UIImage(systemName: symbol)
        filesIcon.tintColor = color
    }

    func setMap(_ index: Int, visible: Bool, enabled: Bool, testMapAvailable: Bool = true) {}

    func setLaunching(_ launching: Bool) {
        if launching {
            serverBrowserTrigger.isHidden = true
            playButton.isHidden = false
            playButton.isEnabled = false
        } else {
            let usesServerBrowser = (selectedExperience != .story)
            playButton.isHidden = usesServerBrowser
            serverBrowserTrigger.isHidden = !usesServerBrowser
        }
    }

    func setServerButtonEnabled(_ enabled: Bool) {
        serverBrowserTrigger.isEnabled = enabled
        serverBrowserTrigger.alpha = enabled ? 1.0 : 0.55
    }

    func setMode(_ index: Int?, detail: String, enabled: Bool) {
        if let index {
            if index == 0 && selectedExperience != .story {
                applyExperience(.story, animated: false, notify: false)
            } else if index == 1 && selectedExperience == .story {
                applyExperience(.realLifeRP, animated: false, notify: false)
            }
        }
        serverBrowserTrigger.isEnabled = enabled
    }

    private static func makePlayButton() -> UIButton {
        Theme.primaryButton(AppLanguage.tr(ar: "العب الآن", en: "Play Now"), symbol: "play.fill")
    }

    private static func makeIconButton(_ symbol: String) -> UIButton {
        var cfg = UIButton.Configuration.plain()
        cfg.image = UIImage(systemName: symbol, withConfiguration: UIImage.SymbolConfiguration(pointSize: Theme.isCompactPhone ? 13 : 14.5, weight: .semibold))
        cfg.baseForegroundColor = .white
        cfg.contentInsets = NSDirectionalEdgeInsets(top: 6, leading: 6, bottom: 6, trailing: 6)
        return UIButton(configuration: cfg)
    }

    private func pin(_ view: UIView, to parent: UIView) {
        view.translatesAutoresizingMaskIntoConstraints = false
        parent.addSubview(view)
        NSLayoutConstraint.activate([
            view.leadingAnchor.constraint(equalTo: parent.leadingAnchor),
            view.trailingAnchor.constraint(equalTo: parent.trailingAnchor),
            view.topAnchor.constraint(equalTo: parent.topAnchor),
            view.bottomAnchor.constraint(equalTo: parent.bottomAnchor)
        ])
    }
}

// MARK: - Right-Side Sleek Frosted Horizontal Mode Card

private final class SideModeCardView: UIControl {
    let experience: GameSettings.LaunchExperience
    private let blurBg = UIVisualEffectView(effect: UIBlurEffect(style: .systemChromeMaterialDark))
    private let tintOverlay = UIView()
    private let thumbView = UIImageView()
    private let titleLabel = UILabel()
    private let subtitleLabel = UILabel()

    init(experience: GameSettings.LaunchExperience) {
        self.experience = experience
        super.init(frame: .zero)
        clipsToBounds = true
        layer.cornerRadius = Theme.isCompactPhone ? 12 : 15
        layer.cornerCurve = .continuous
        layer.borderWidth = 1
        layer.borderColor = UIColor(white: 1, alpha: 0.16).cgColor

        blurBg.isUserInteractionEnabled = false
        blurBg.translatesAutoresizingMaskIntoConstraints = false
        addSubview(blurBg)

        tintOverlay.backgroundColor = UIColor.black.withAlphaComponent(0.32)
        tintOverlay.isUserInteractionEnabled = false
        tintOverlay.translatesAutoresizingMaskIntoConstraints = false
        addSubview(tintOverlay)

        thumbView.image = UIImage(named: experience.heroImageName) ?? UIImage(named: "HeroUltimate")
        thumbView.contentMode = .scaleAspectFill
        thumbView.clipsToBounds = true
        thumbView.layer.cornerRadius = Theme.isCompactPhone ? 8 : 10
        thumbView.isUserInteractionEnabled = false
        thumbView.translatesAutoresizingMaskIntoConstraints = false
        addSubview(thumbView)

        titleLabel.font = Theme.display(Theme.isPad ? 17 : (Theme.isCompactPhone ? 13 : 15), .heavy)
        titleLabel.textColor = .white
        titleLabel.textAlignment = .right
        titleLabel.adjustsFontSizeToFitWidth = true
        titleLabel.minimumScaleFactor = 0.78
        titleLabel.isUserInteractionEnabled = false

        subtitleLabel.font = Theme.body(Theme.isPad ? 11.5 : (Theme.isCompactPhone ? 9.5 : 10.5), .medium)
        subtitleLabel.textColor = UIColor(white: 1, alpha: 0.78)
        subtitleLabel.textAlignment = .right
        subtitleLabel.adjustsFontSizeToFitWidth = true
        subtitleLabel.minimumScaleFactor = 0.75
        subtitleLabel.isUserInteractionEnabled = false

        let textStack = UIStackView(arrangedSubviews: [titleLabel, subtitleLabel])
        textStack.axis = .vertical
        textStack.spacing = 2
        textStack.isUserInteractionEnabled = false
        textStack.translatesAutoresizingMaskIntoConstraints = false
        addSubview(textStack)

        let cardH: CGFloat = Theme.isPad ? 76 : (Theme.isCompactPhone ? 52 : 64)
        let thumbW: CGFloat = Theme.isPad ? 96 : (Theme.isCompactPhone ? 64 : 78)
        let pad: CGFloat = Theme.isCompactPhone ? 7 : 9
        NSLayoutConstraint.activate([
            heightAnchor.constraint(equalToConstant: cardH),

            blurBg.leadingAnchor.constraint(equalTo: leadingAnchor),
            blurBg.trailingAnchor.constraint(equalTo: trailingAnchor),
            blurBg.topAnchor.constraint(equalTo: topAnchor),
            blurBg.bottomAnchor.constraint(equalTo: bottomAnchor),

            tintOverlay.leadingAnchor.constraint(equalTo: leadingAnchor),
            tintOverlay.trailingAnchor.constraint(equalTo: trailingAnchor),
            tintOverlay.topAnchor.constraint(equalTo: topAnchor),
            tintOverlay.bottomAnchor.constraint(equalTo: bottomAnchor),

            thumbView.leadingAnchor.constraint(equalTo: leadingAnchor, constant: pad),
            thumbView.topAnchor.constraint(equalTo: topAnchor, constant: pad),
            thumbView.bottomAnchor.constraint(equalTo: bottomAnchor, constant: -pad),
            thumbView.widthAnchor.constraint(equalToConstant: thumbW),

            textStack.leadingAnchor.constraint(equalTo: thumbView.trailingAnchor, constant: 10),
            textStack.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -12),
            textStack.centerYAnchor.constraint(equalTo: centerYAnchor),
        ])
        refreshLanguage()
    }

    required init?(coder: NSCoder) { fatalError("init(coder:) is not used") }

    func refreshLanguage() {
        switch experience {
        case .story:
            titleLabel.text = AppLanguage.tr(ar: "طور القصة", en: "Story Mode")
            subtitleLabel.text = AppLanguage.tr(ar: "مهام GTA V الأصلية فقط", en: "GTA V Story Campaign Only")
            subtitleLabel.textColor = Theme.secondaryText
        case .online:
            titleLabel.text = AppLanguage.tr(ar: "الأونلاين", en: "GTA Online")
            subtitleLabel.text = AppLanguage.tr(ar: "● سيرفرات ومهام أونلاين · 64 لاعب", en: "● Online Servers & Heists · 64p")
            subtitleLabel.textColor = Theme.vipEmerald
        case .realLifeRP:
            titleLabel.text = AppLanguage.tr(ar: "الحياة الواقعية · FiveM", en: "Real Life · FiveM RP")
            subtitleLabel.text = AppLanguage.tr(ar: "سيرفرات RP · عصابات ونقال وسيارات", en: "RP Servers · Gangs, Phone & Cars")
            subtitleLabel.textColor = UIColor(white: 1, alpha: 0.88)
        }
    }

    func setSelected(_ selected: Bool, animated: Bool) {
        let updates = {
            let glowColor: UIColor = (self.experience == .realLifeRP) ? Theme.rpPurple : .white
            self.layer.borderColor = (selected ? UIColor.white : UIColor(white: 1, alpha: 0.16)).cgColor
            self.layer.borderWidth = selected ? 2.1 : 1.0
            self.tintOverlay.backgroundColor = selected ? glowColor.withAlphaComponent(0.24) : UIColor.black.withAlphaComponent(0.34)
            self.transform = selected ? CGAffineTransform(scaleX: 1.015, y: 1.015) : .identity
        }
        if animated {
            UIView.animate(withDuration: 0.22, delay: 0, options: [.curveEaseOut, .allowUserInteraction], animations: updates)
        } else {
            updates()
        }
    }
}
