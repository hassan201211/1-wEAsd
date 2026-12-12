import UIKit

/// Official PlayStation 5 / Rockstar Games / Apple Design dark obsidian start screen:
/// - Clean full-bleed cinematic artwork with smooth transitions between the 3 modes:
///   1) Story Mode (GTA V Campaign Missions)
///   2) GTA Online (GTA Online Heists & Missions)
///   3) FiveM Real Life RP (Gangs, Smartphone, Cars/Garage & Jobs)
/// - Adaptive responsive layout for both iPhone and iPad in landscape (plus Mac Catalyst).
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
    let settingsButton = Theme.glassButton(AppLanguage.tr(ar: "الإعدادات", en: "Settings"), symbol: "gearshape.fill")
    let layoutButton = Theme.glassButton(AppLanguage.tr(ar: "الأزرار", en: "Controls"), symbol: "hand.tap.fill")
    let telegramButton = Theme.glassButton("Community", symbol: "paperplane.fill")
    let preloadLabel = UILabel()
    let controllerLabel = UILabel()

    var onFiles: (() -> Void)?
    var onMode: ((Int) -> Void)?
    var onMap: ((Int) -> Void)?
    var onOpenMods: (() -> Void)?
    var onImportZip: (() -> Void)?
    var onEditRPName: (() -> Void)?

    // Full-bleed crossfading backdrop
    private let bgImageView = UIImageView()
    private let leftScrim = GradientView(
        colors: [Theme.night.withAlphaComponent(0.96), Theme.night.withAlphaComponent(0.76), Theme.night.withAlphaComponent(0.18)],
        locations: [0, 0.44, 1],
        horizontal: true
    )
    private let bottomScrim = GradientView(
        colors: [.clear, Theme.night.withAlphaComponent(0.65), Theme.night.withAlphaComponent(0.96)],
        locations: [0.35, 0.72, 1],
        horizontal: false
    )

    // Top minimalist utility bar
    private let topBar = UIView()
    private let logoBadge = UILabel()
    private let filesPill = UIControl()
    private let filesIcon = UIImageView()
    private let filesSpinner = UIActivityIndicatorView(style: .medium)
    private let filesLabel = UILabel()
    private let languageButton = UIButton(type: .system)
    private let modsButton = UIButton(type: .system)
    private let logToggleButton = UIButton(type: .system)

    // Hero content stack (left/leading area)
    private let heroStack = UIStackView()
    private let modeKickerLabel = UILabel()
    private let heroTitleLabel = UILabel()
    private let heroSubtitleLabel = UILabel()
    private let contextScroll = UIScrollView()
    private let contextChipsStack = UIStackView()
    private let contextDetailLabel = UILabel()
    private let ctaStack = UIStackView()

    // Bottom 3-mode selector carousel (Story, Online, FiveM RP)
    private let cardsRow = UIStackView()
    private var modeCards: [ModeCardView] = []
    private var selectedExperience: GameSettings.LaunchExperience = GameSettings.shared.launchExperience

    // Optional collapsible console log drawer (hidden by default so the UI stays spotless)
    private let logDrawer = UIVisualEffectView(effect: UIBlurEffect(style: .systemChromeMaterialDark))
    private let logTitleLabel = UILabel()

    init(modes: [(title: String, symbol: String)], log: UIView) {
        super.init(frame: .zero)
        backgroundColor = Theme.night
        semanticContentAttribute = .forceLeftToRight

        setupBackdrop()
        setupTopBar()
        setupHeroSection()
        setupModeCards()
        setupLogDrawer(log: log)

        applyExperience(selectedExperience, animated: false, notify: false)
        refreshLanguage()
    }

    required init?(coder: NSCoder) { fatalError("init(coder:) is not used") }

    // MARK: - Setup UI

    private func setupBackdrop() {
        bgImageView.contentMode = .scaleAspectFill
        bgImageView.clipsToBounds = true
        bgImageView.image = UIImage(named: selectedExperience.heroImageName) ?? UIImage(named: "StartBackground")
        pin(bgImageView, to: self)
        pin(leftScrim, to: self)
        pin(bottomScrim, to: self)
    }

    private func setupTopBar() {
        topBar.translatesAutoresizingMaskIntoConstraints = false
        addSubview(topBar)

        // Official crisp R★ monogram
        logoBadge.text = "R★"
        logoBadge.font = Theme.display(Theme.isPad ? 22 : 19, .black)
        logoBadge.textColor = .white
        logoBadge.translatesAutoresizingMaskIntoConstraints = false
        topBar.addSubview(logoBadge)

        // Files status pill
        filesPill.backgroundColor = UIColor(white: 1, alpha: 0.10)
        filesPill.layer.cornerRadius = 15
        filesPill.layer.cornerCurve = .continuous
        filesPill.layer.borderWidth = 1
        filesPill.layer.borderColor = UIColor(white: 1, alpha: 0.16).cgColor
        filesPill.translatesAutoresizingMaskIntoConstraints = false
        filesPill.addAction(UIAction { [weak self] _ in self?.onFiles?() }, for: .touchUpInside)

        filesSpinner.color = .white
        filesSpinner.transform = CGAffineTransform(scaleX: 0.65, y: 0.65)
        filesLabel.font = Theme.body(11.5, .semibold)
        filesLabel.textColor = .white
        filesLabel.lineBreakMode = .byTruncatingTail

        let pillStack = UIStackView(arrangedSubviews: [filesIcon, filesSpinner, filesLabel])
        pillStack.spacing = 6
        pillStack.alignment = .center
        pillStack.isUserInteractionEnabled = false
        pillStack.translatesAutoresizingMaskIntoConstraints = false
        filesPill.addSubview(pillStack)
        NSLayoutConstraint.activate([
            pillStack.leadingAnchor.constraint(equalTo: filesPill.leadingAnchor, constant: 10),
            pillStack.trailingAnchor.constraint(equalTo: filesPill.trailingAnchor, constant: -10),
            pillStack.topAnchor.constraint(equalTo: filesPill.topAnchor, constant: 5),
            pillStack.bottomAnchor.constraint(equalTo: filesPill.bottomAnchor, constant: -5),
            filesPill.heightAnchor.constraint(equalToConstant: 30),
            filesPill.widthAnchor.constraint(lessThanOrEqualToConstant: Theme.isPad ? 250 : 150),
        ])
        topBar.addSubview(filesPill)

        // Right utility pills: Language toggle, Mods, Controls Layout, Log drawer
        configureUtilityPill(languageButton, symbol: "globe")
        languageButton.addAction(UIAction { _ in
            AppLanguage.toggleArabicEnglish()
        }, for: .touchUpInside)

        configureUtilityPill(modsButton, symbol: "shippingbox.fill")
        modsButton.addAction(UIAction { [weak self] _ in
            if let open = self?.onOpenMods { open() }
            else { self?.settingsButton.sendActions(for: .touchUpInside) }
        }, for: .touchUpInside)

        configureUtilityPill(logToggleButton, symbol: "terminal.fill")
        logToggleButton.addAction(UIAction { [weak self] _ in
            guard let self else { return }
            let show = self.logDrawer.isHidden
            self.logDrawer.isHidden = !show
            if show { self.bringSubviewToFront(self.logDrawer) }
        }, for: .touchUpInside)

        // Compact layout button in top bar
        var layoutCfg = layoutButton.configuration ?? .gray()
        layoutCfg.cornerStyle = .capsule
        layoutCfg.contentInsets = NSDirectionalEdgeInsets(top: 6, leading: 11, bottom: 6, trailing: 11)
        layoutCfg.background.backgroundColor = UIColor(white: 1, alpha: 0.11)
        layoutCfg.background.strokeColor = UIColor(white: 1, alpha: 0.16)
        layoutCfg.background.strokeWidth = 1
        layoutButton.configuration = layoutCfg

        let rightPills = UIStackView(arrangedSubviews: [languageButton, modsButton, layoutButton, logToggleButton])
        rightPills.axis = .horizontal
        rightPills.spacing = Theme.isPad ? 10 : 7
        rightPills.alignment = .center
        rightPills.translatesAutoresizingMaskIntoConstraints = false
        topBar.addSubview(rightPills)

        let guide = safeAreaLayoutGuide
        let hPad: CGFloat = Theme.isPad ? 28 : 16
        NSLayoutConstraint.activate([
            topBar.topAnchor.constraint(equalTo: guide.topAnchor, constant: Theme.isPad ? 14 : 8),
            topBar.leadingAnchor.constraint(equalTo: guide.leadingAnchor, constant: hPad),
            topBar.trailingAnchor.constraint(equalTo: guide.trailingAnchor, constant: -hPad),
            topBar.heightAnchor.constraint(equalToConstant: 36),

            logoBadge.leadingAnchor.constraint(equalTo: topBar.leadingAnchor),
            logoBadge.centerYAnchor.constraint(equalTo: topBar.centerYAnchor),

            filesPill.leadingAnchor.constraint(equalTo: logoBadge.trailingAnchor, constant: 14),
            filesPill.centerYAnchor.constraint(equalTo: topBar.centerYAnchor),

            rightPills.trailingAnchor.constraint(equalTo: topBar.trailingAnchor),
            rightPills.centerYAnchor.constraint(equalTo: topBar.centerYAnchor),
            rightPills.leadingAnchor.constraint(greaterThanOrEqualTo: filesPill.trailingAnchor, constant: 8),
        ])
    }

    private func configureUtilityPill(_ button: UIButton, symbol: String) {
        var cfg = UIButton.Configuration.filled()
        cfg.image = UIImage(systemName: symbol, withConfiguration: UIImage.SymbolConfiguration(pointSize: 12, weight: .semibold))
        cfg.imagePadding = 6
        cfg.cornerStyle = .capsule
        cfg.baseBackgroundColor = UIColor(white: 1, alpha: 0.11)
        cfg.baseForegroundColor = .white
        cfg.background.strokeColor = UIColor(white: 1, alpha: 0.16)
        cfg.background.strokeWidth = 1
        cfg.contentInsets = NSDirectionalEdgeInsets(top: 6, leading: 11, bottom: 6, trailing: 11)
        cfg.titleTextAttributesTransformer = UIConfigurationTextAttributesTransformer { a in
            var a = a; a.font = Theme.body(11.5, .bold); return a
        }
        button.configuration = cfg
    }

    private func setupHeroSection() {
        heroStack.axis = .vertical
        heroStack.alignment = .leading
        heroStack.spacing = Theme.isPad ? 10 : 6
        heroStack.translatesAutoresizingMaskIntoConstraints = false
        addSubview(heroStack)

        modeKickerLabel.font = Theme.body(11, .bold)
        modeKickerLabel.textColor = Theme.vipEmerald
        heroStack.addArrangedSubview(modeKickerLabel)

        heroTitleLabel.font = Theme.display(Theme.isPad ? 42 : 30, .black)
        heroTitleLabel.textColor = .white
        heroTitleLabel.adjustsFontSizeToFitWidth = true
        heroTitleLabel.minimumScaleFactor = 0.72
        heroStack.addArrangedSubview(heroTitleLabel)

        heroSubtitleLabel.font = Theme.body(Theme.isPad ? 16 : 13.5, .medium)
        heroSubtitleLabel.textColor = UIColor(white: 1, alpha: 0.84)
        heroSubtitleLabel.numberOfLines = 2
        heroStack.addArrangedSubview(heroSubtitleLabel)

        // Contextual interactive chips strip (Realism presets / Online Heists / FiveM Gangs)
        contextScroll.showsHorizontalScrollIndicator = false
        contextScroll.translatesAutoresizingMaskIntoConstraints = false
        contextScroll.heightAnchor.constraint(equalToConstant: Theme.isPad ? 36 : 31).isActive = true

        contextChipsStack.axis = .horizontal
        contextChipsStack.spacing = 7
        contextChipsStack.alignment = .center
        contextChipsStack.translatesAutoresizingMaskIntoConstraints = false
        contextScroll.addSubview(contextChipsStack)
        NSLayoutConstraint.activate([
            contextChipsStack.leadingAnchor.constraint(equalTo: contextScroll.contentLayoutGuide.leadingAnchor),
            contextChipsStack.trailingAnchor.constraint(equalTo: contextScroll.contentLayoutGuide.trailingAnchor),
            contextChipsStack.topAnchor.constraint(equalTo: contextScroll.contentLayoutGuide.topAnchor),
            contextChipsStack.bottomAnchor.constraint(equalTo: contextScroll.contentLayoutGuide.bottomAnchor),
            contextChipsStack.heightAnchor.constraint(equalTo: contextScroll.frameLayoutGuide.heightAnchor),
        ])
        heroStack.addArrangedSubview(contextScroll)

        contextDetailLabel.font = Theme.body(11.5, .medium)
        contextDetailLabel.textColor = Theme.secondaryText
        contextDetailLabel.numberOfLines = 1
        contextDetailLabel.lineBreakMode = .byTruncatingTail
        heroStack.addArrangedSubview(contextDetailLabel)

        // Primary CTA Row: Play Now (crisp white pill) + Settings (frosted glass pill)
        ctaStack.axis = .horizontal
        ctaStack.spacing = 10
        ctaStack.alignment = .center
        ctaStack.addArrangedSubview(playButton)
        ctaStack.addArrangedSubview(settingsButton)
        heroStack.addArrangedSubview(ctaStack)
        heroStack.setCustomSpacing(Theme.isPad ? 16 : 10, after: contextDetailLabel)

        playButton.heightAnchor.constraint(equalToConstant: Theme.isPad ? 48 : 42).isActive = true
        playButton.widthAnchor.constraint(greaterThanOrEqualToConstant: Theme.isPad ? 175 : 148).isActive = true
        settingsButton.heightAnchor.constraint(equalToConstant: Theme.isPad ? 48 : 42).isActive = true

        // Subtle controller / preload status line
        controllerLabel.font = .monospacedDigitSystemFont(ofSize: 10.5, weight: .medium)
        controllerLabel.textColor = UIColor(white: 1, alpha: 0.50)
        heroStack.addArrangedSubview(controllerLabel)

        preloadLabel.font = Theme.body(11, .medium)
        preloadLabel.textColor = Theme.secondaryText
        preloadLabel.isHidden = true
        heroStack.addArrangedSubview(preloadLabel)

        let guide = safeAreaLayoutGuide
        let hPad: CGFloat = Theme.isPad ? 28 : 16
        NSLayoutConstraint.activate([
            heroStack.leadingAnchor.constraint(equalTo: guide.leadingAnchor, constant: hPad),
            heroStack.widthAnchor.constraint(equalTo: guide.widthAnchor, multiplier: Theme.isPad ? 0.58 : 0.64),
            heroStack.topAnchor.constraint(greaterThanOrEqualTo: topBar.bottomAnchor, constant: Theme.isPad ? 22 : 10),
            contextScroll.widthAnchor.constraint(equalTo: heroStack.widthAnchor),
        ])
    }

    private func setupModeCards() {
        cardsRow.axis = .horizontal
        cardsRow.spacing = Theme.isPad ? 16 : 10
        cardsRow.distribution = .fillEqually
        cardsRow.translatesAutoresizingMaskIntoConstraints = false
        addSubview(cardsRow)

        for exp in GameSettings.LaunchExperience.allCases {
            let card = ModeCardView(experience: exp)
            card.addAction(UIAction { [weak self] _ in
                self?.applyExperience(exp, animated: true, notify: true)
            }, for: .touchUpInside)
            modeCards.append(card)
            cardsRow.addArrangedSubview(card)
        }

        let guide = safeAreaLayoutGuide
        let hPad: CGFloat = Theme.isPad ? 28 : 16
        let cardHeight: CGFloat = Theme.isPad ? 156 : 102
        NSLayoutConstraint.activate([
            cardsRow.leadingAnchor.constraint(equalTo: guide.leadingAnchor, constant: hPad),
            cardsRow.trailingAnchor.constraint(equalTo: guide.trailingAnchor, constant: -hPad),
            cardsRow.bottomAnchor.constraint(equalTo: guide.bottomAnchor, constant: Theme.isPad ? -20 : -10),
            cardsRow.heightAnchor.constraint(equalToConstant: cardHeight),
            heroStack.bottomAnchor.constraint(lessThanOrEqualTo: cardsRow.topAnchor, constant: Theme.isPad ? -22 : -12),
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
            logDrawer.topAnchor.constraint(equalTo: topBar.bottomAnchor, constant: 12),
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

    // MARK: - Experience Switching (Story / Online / FiveM RP)

    private func applyExperience(_ exp: GameSettings.LaunchExperience, animated: Bool, notify: Bool) {
        selectedExperience = exp
        GameSettings.shared.launchExperience = exp

        // Crossfade full-bleed hero artwork smoothly
        let nextImage = UIImage(named: exp.heroImageName) ?? UIImage(named: "StartBackground")
        if animated {
            UIView.transition(with: bgImageView, duration: 0.35, options: [.transitionCrossDissolve, .allowUserInteraction]) {
                self.bgImageView.image = nextImage
            }
            UIImpactFeedbackGenerator(style: .light).impactOccurred()
        } else {
            bgImageView.image = nextImage
        }

        // Update hero copy
        switch exp {
        case .story:
            modeKickerLabel.text = AppLanguage.tr(ar: "● وضع القصة الكامل · مهام GTA V", en: "● CAMPAIGN · GTA V MISSIONS")
            modeKickerLabel.textColor = .white
            heroTitleLabel.text = "GTA V"
            heroSubtitleLabel.text = AppLanguage.tr(ar: "طور القصة — النسخة الواقعية الكاملة مع جميع مهمات GTA V", en: "Story Mode — Realistic Edition with full GTA V campaign missions")
        case .online:
            modeKickerLabel.text = AppLanguage.tr(ar: "● متصل الآن · مهام GTA Online", en: "● ONLINE · HEISTS & MISSIONS")
            modeKickerLabel.textColor = Theme.vipEmerald
            heroTitleLabel.text = "GTA ONLINE"
            heroSubtitleLabel.text = AppLanguage.tr(ar: "الأونلاين — عمليات السطو ومهام GTA Online الكبرى في لوس سانتوس", en: "GTA Online — Heists, Contracts & Free Roam across Los Santos")
        case .realLifeRP:
            modeKickerLabel.text = AppLanguage.tr(ar: "● سرفر الحياة الواقعية · نظام FiveM الكامل", en: "● FIVEM ROLEPLAY · REAL LIFE RP")
            modeKickerLabel.textColor = Theme.rpPurple
            heroTitleLabel.text = "FIVEM RP"
            heroSubtitleLabel.text = AppLanguage.tr(ar: "الحياة الواقعية — عصابات، نقال ذكي، معرض وكراج سيارات، وبنك ووظائف", en: "Real Life RP — Gangs, Smartphone, Dealership Garage, Bank & Jobs")
        }

        for card in modeCards {
            card.setSelected(card.experience == exp, animated: animated)
        }
        rebuildContextStrip()

        if notify {
            onMap?(0)
            onMode?(exp == .story ? 0 : 1)
        }
    }

    private func rebuildContextStrip() {
        contextChipsStack.arrangedSubviews.forEach { $0.removeFromSuperview() }
        let s = GameSettings.shared

        switch selectedExperience {
        case .story:
            // Quick Realism & FPS selector pills
            for style in GameSettings.RealismStyle.allCases {
                let active = (s.realismStyle == style)
                contextChipsStack.addArrangedSubview(makeContextChip(style.title, active: active) { [weak self] in
                    GameSettings.shared.realismStyle = style
                    self?.rebuildContextStrip()
                })
            }
            let fpsTitle = s.frameRateCap == 0 ? "120 FPS" : "\(s.frameRateCap) FPS"
            contextChipsStack.addArrangedSubview(makeContextChip("⚡ \(fpsTitle)", active: false) { [weak self] in
                let choices = GameSettings.frameRateChoices
                let cur = choices.firstIndex(of: GameSettings.shared.frameRateCap) ?? 0
                GameSettings.shared.frameRateCap = choices[(cur + 1) % choices.count]
                self?.rebuildContextStrip()
            })
            contextDetailLabel.text = AppLanguage.tr(
                ar: "الجرافيك: \(s.graphicsPreset.title) · اضغط على الخريطة داخل اللعبة لفتح قائمة الغش VIP المجانية",
                en: "Graphics: \(s.graphicsPreset.title) · Tap Minimap in-game for Full Free VIP Cheat Menu"
            )

        case .online:
            let selectedID = s.selectedOnlineMissionID
            for mission in OnlineMission.all {
                let active = (mission.id == selectedID)
                contextChipsStack.addArrangedSubview(makeContextChip(mission.title, active: active) { [weak self] in
                    GameSettings.shared.selectedOnlineMissionID = mission.id
                    self?.rebuildContextStrip()
                })
            }
            let m = OnlineMission.byID(selectedID)
            contextDetailLabel.text = AppLanguage.tr(
                ar: "المهمة المختارة: \(m.title) · المركبة: \(m.vehicleName) · المكافأة $\(InGameModeOverlayView.fmt(m.reward))",
                en: "Selected: \(m.title) · Ride: \(m.vehicleName) · Reward $\(InGameModeOverlayView.fmt(m.reward))"
            )

        case .realLifeRP:
            let gangID = s.rpGangID
            for gang in FiveMGang.all {
                let active = (gang.id == gangID)
                contextChipsStack.addArrangedSubview(makeContextChip(gang.name, active: active, accentColor: gang.color) { [weak self] in
                    GameSettings.shared.rpGangID = gang.id
                    self?.rebuildContextStrip()
                })
            }
            let g = FiveMGang.byID(gangID)
            contextDetailLabel.text = AppLanguage.tr(
                ar: "الشخصية: \(s.rpCharacterName) · [\(g.tag)] \(g.turf) · الرصيد $\(InGameModeOverlayView.fmt(s.rpBankBalance + s.rpCashBalance))",
                en: "RP ID: \(s.rpCharacterName) · [\(g.tag)] \(g.turf) · Balance $\(InGameModeOverlayView.fmt(s.rpBankBalance + s.rpCashBalance))"
            )
        }
    }

    private func makeContextChip(_ title: String, active: Bool, accentColor: UIColor = .white, action: @escaping () -> Void) -> UIButton {
        var cfg = UIButton.Configuration.filled()
        cfg.title = title
        cfg.cornerStyle = .capsule
        cfg.baseBackgroundColor = active ? accentColor : UIColor(white: 1, alpha: 0.11)
        cfg.baseForegroundColor = active ? (accentColor == .white ? .black : .white) : UIColor(white: 1, alpha: 0.88)
        cfg.background.strokeColor = active ? accentColor : UIColor(white: 1, alpha: 0.16)
        cfg.background.strokeWidth = 1
        cfg.contentInsets = NSDirectionalEdgeInsets(top: 5, leading: 11, bottom: 5, trailing: 11)
        cfg.titleTextAttributesTransformer = UIConfigurationTextAttributesTransformer { a in
            var a = a; a.font = Theme.body(11, .bold); return a
        }
        return UIButton(configuration: cfg, primaryAction: UIAction { _ in action() })
    }

    // MARK: - Public Sync Methods (Called by NativePortViewController)

    func refreshLanguage() {
        languageButton.configuration?.title = AppLanguage.tr(ar: "العربية", en: "EN")
        modsButton.configuration?.title = AppLanguage.tr(ar: "المودات", en: "Mods")
        layoutButton.configuration?.title = AppLanguage.tr(ar: "الأزرار", en: "Controls")
        settingsButton.configuration?.title = AppLanguage.tr(ar: "الإعدادات", en: "Settings")
        playButton.configuration?.title = AppLanguage.tr(ar: "العب الآن", en: "Play Now")
        logTitleLabel.text = AppLanguage.tr(
            ar: "سجل النظام · iOS \(UIDevice.current.systemVersion) · \(GameSettings.shared.tier.memoryLimitMB) MB",
            en: "Engine Log · iOS \(UIDevice.current.systemVersion) · \(GameSettings.shared.tier.memoryLimitMB) MB"
        )
        modeCards.forEach { $0.refreshLanguage() }
        applyExperience(selectedExperience, animated: false, notify: false)
    }

    func setFiles(_ state: FilesState, title: String, detail: String) {
        filesLabel.text = title
        filesSpinner.isHidden = state != .busy
        filesIcon.isHidden = state == .busy
        if state == .busy { filesSpinner.startAnimating() } else { filesSpinner.stopAnimating() }

        let (symbol, color): (String, UIColor) = switch state {
        case .ready: ("checkmark.circle.fill", Theme.ok)
        case .attention: ("folder.badge.plus", Theme.warning)
        case .problem: ("exclamationmark.triangle.fill", Theme.problem)
        case .busy: ("", .white)
        }
        filesIcon.image = symbol.isEmpty ? nil : UIImage(systemName: symbol)
        filesIcon.tintColor = color
    }

    func setMap(_ index: Int, visible: Bool, enabled: Bool, testMapAvailable: Bool = true) {
        // Maps are managed seamlessly by the 3 official experiences (Story, Online, FiveM RP).
    }

    func setMode(_ index: Int?, detail: String, enabled: Bool) {
        // Keep current 3-mode launcher selection synced when Settings changes engine mode.
        if let index {
            if index == 0 && selectedExperience != .story {
                applyExperience(.story, animated: false, notify: false)
            } else if index == 1 && selectedExperience == .story {
                applyExperience(.online, animated: false, notify: false)
            }
        }
    }

    private static func makePlayButton() -> UIButton {
        Theme.primaryButton(AppLanguage.tr(ar: "العب الآن", en: "Play Now"), symbol: "play.fill")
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

// MARK: - Bottom Official Mode Card

private final class ModeCardView: UIControl {
    let experience: GameSettings.LaunchExperience
    private let artView = UIImageView()
    private let shade = GradientView(
        colors: [.clear, UIColor.black.withAlphaComponent(0.45), UIColor.black.withAlphaComponent(0.90)],
        locations: [0, 0.52, 1],
        horizontal: false
    )
    private let titleLabel = UILabel()
    private let badgeLabel = UILabel()
    private let dotView = UIView()

    init(experience: GameSettings.LaunchExperience) {
        self.experience = experience
        super.init(frame: .zero)
        clipsToBounds = true
        layer.cornerRadius = Theme.isPad ? 16 : 12
        layer.cornerCurve = .continuous
        layer.borderWidth = 1.2
        layer.borderColor = UIColor(white: 1, alpha: 0.16).cgColor

        artView.image = UIImage(named: experience.heroImageName) ?? UIImage(named: "StartBackground")
        artView.contentMode = .scaleAspectFill
        artView.clipsToBounds = true
        artView.isUserInteractionEnabled = false
        artView.translatesAutoresizingMaskIntoConstraints = false
        addSubview(artView)

        shade.translatesAutoresizingMaskIntoConstraints = false
        addSubview(shade)

        dotView.layer.cornerRadius = 4
        dotView.isUserInteractionEnabled = false
        dotView.translatesAutoresizingMaskIntoConstraints = false
        dotView.backgroundColor = switch experience {
        case .story: UIColor.white
        case .online: Theme.vipEmerald
        case .realLifeRP: Theme.rpPurple
        }
        addSubview(dotView)

        badgeLabel.font = Theme.body(Theme.isPad ? 10.5 : 9.5, .bold)
        badgeLabel.textColor = .white
        badgeLabel.backgroundColor = UIColor.black.withAlphaComponent(0.58)
        badgeLabel.layer.cornerRadius = 7
        badgeLabel.clipsToBounds = true
        badgeLabel.isUserInteractionEnabled = false
        badgeLabel.translatesAutoresizingMaskIntoConstraints = false
        addSubview(badgeLabel)

        titleLabel.font = Theme.display(Theme.isPad ? 16 : 13, .bold)
        titleLabel.textColor = .white
        titleLabel.adjustsFontSizeToFitWidth = true
        titleLabel.minimumScaleFactor = 0.78
        titleLabel.isUserInteractionEnabled = false
        titleLabel.translatesAutoresizingMaskIntoConstraints = false
        addSubview(titleLabel)

        NSLayoutConstraint.activate([
            artView.leadingAnchor.constraint(equalTo: leadingAnchor),
            artView.trailingAnchor.constraint(equalTo: trailingAnchor),
            artView.topAnchor.constraint(equalTo: topAnchor),
            artView.bottomAnchor.constraint(equalTo: bottomAnchor),

            shade.leadingAnchor.constraint(equalTo: leadingAnchor),
            shade.trailingAnchor.constraint(equalTo: trailingAnchor),
            shade.topAnchor.constraint(equalTo: topAnchor),
            shade.bottomAnchor.constraint(equalTo: bottomAnchor),

            badgeLabel.topAnchor.constraint(equalTo: topAnchor, constant: 8),
            badgeLabel.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -8),
            badgeLabel.heightAnchor.constraint(equalToConstant: 18),

            dotView.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 10),
            dotView.centerYAnchor.constraint(equalTo: titleLabel.centerYAnchor),
            dotView.widthAnchor.constraint(equalToConstant: 8),
            dotView.heightAnchor.constraint(equalToConstant: 8),

            titleLabel.leadingAnchor.constraint(equalTo: dotView.trailingAnchor, constant: 6),
            titleLabel.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -10),
            titleLabel.bottomAnchor.constraint(equalTo: bottomAnchor, constant: -9),
        ])
        refreshLanguage()
    }

    required init?(coder: NSCoder) { fatalError("init(coder:) is not used") }

    func refreshLanguage() {
        switch experience {
        case .story:
            titleLabel.text = AppLanguage.tr(ar: "طور القصة", en: "Story Mode")
            badgeLabel.text = AppLanguage.tr(ar: "  مهام GTA V  ", en: "  STORY  ")
        case .online:
            titleLabel.text = AppLanguage.tr(ar: "الأونلاين", en: "GTA Online")
            badgeLabel.text = AppLanguage.tr(ar: "  مهام أونلاين  ", en: "  ONLINE  ")
        case .realLifeRP:
            titleLabel.text = AppLanguage.tr(ar: "الحياة الواقعية", en: "FiveM RP")
            badgeLabel.text = AppLanguage.tr(ar: "  عصابات · نقال · سيارات  ", en: "  FIVEM RP  ")
        }
    }

    func setSelected(_ selected: Bool, animated: Bool) {
        let updates = {
            self.layer.borderColor = (selected ? UIColor.white : UIColor(white: 1, alpha: 0.16)).cgColor
            self.layer.borderWidth = selected ? 2.2 : 1.0
            self.alpha = selected ? 1.0 : 0.72
            self.transform = selected ? CGAffineTransform(scaleX: 1.015, y: 1.015) : .identity
        }
        if animated {
            UIView.animate(withDuration: 0.22, delay: 0, options: [.curveEaseOut, .allowUserInteraction], animations: updates)
        } else {
            updates()
        }
    }
}
