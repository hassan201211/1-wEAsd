import UIKit

/// FIVE RP — Redesigned Left-Aligned Midnight Luxury Start Screen:
/// - Full-bleed rainy midnight Los Santos Bugatti + LSPD + Chopper hero art (clear & dramatic on the RIGHT)
/// - Left-side dark gradient scrim framing:
///   • Top-left: "FIVE RP" + sleek "GTA V EDITION" pill + clickable live Game Files / Status pill
///   • Left vertical stack: 3 crisp frosted mode cards (Story · Online · FiveM Real Life RP) + glowing Play/Server CTA
/// - Top-right single frosted-glass utility bar: Social Links (Telegram/IG/TikTok) · Language · Settings · Controls · Mods · Log
/// - Bottom-right subtle controller indicator (never collides with left cards)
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
    var onOpenSocial: (() -> Void)?

    // Full-bleed midnight luxury background (left-weighted scrim so cards are ultra-readable & right hero shines)
    private let bgImageView = UIImageView()
    private let leftScrim = GradientView(
        colors: [
            Theme.night.withAlphaComponent(0.94),
            Theme.night.withAlphaComponent(0.68),
            Theme.night.withAlphaComponent(0.18),
            Theme.night.withAlphaComponent(0.06)
        ],
        locations: [0, 0.42, 0.72, 1],
        horizontal: true
    )
    private let bottomScrim = GradientView(
        colors: [.clear, Theme.night.withAlphaComponent(0.72)],
        locations: [0.64, 1],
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

    // Top-right frosted utility bar (includes Social button!)
    private let utilityPill = UIVisualEffectView(effect: UIBlurEffect(style: .systemChromeMaterialDark))
    private let socialButton = UIButton(type: .system)
    private let languageButton = UIButton(type: .system)
    private let modsButton = HomeView.makeIconButton("puzzlepiece.extension.fill")
    private let logToggleButton = HomeView.makeIconButton("terminal.fill")

    // Left floating vertical stack (3 mode cards + primary CTA)
    private let leftColumn = UIStackView()
    private var modeCards: [SideModeCardView] = []
    private var selectedExperience: GameSettings.LaunchExperience = GameSettings.shared.launchExperience
    private let serverBrowserTrigger = UIButton(type: .system)
    private var isLaunching = false
    private var hasGameFiles = false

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
        setupLeftModeStack()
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
        pin(leftScrim, to: self)
        pin(bottomScrim, to: self)
    }

    // MARK: - Top-Left Iconic "FIVE RP · GTA V EDITION" & Live Status Pill

    private func setupTopLeftBranding() {
        gtaTitleLabel.text = Theme.appName
        gtaTitleLabel.font = Theme.display(Theme.isPad ? 34 : (Theme.isCompactPhone ? 22 : 27), .black)
        gtaTitleLabel.textColor = .white
        gtaTitleLabel.layer.shadowColor = UIColor.black.cgColor
        gtaTitleLabel.layer.shadowOpacity = 0.78
        gtaTitleLabel.layer.shadowRadius = 10
        gtaTitleLabel.layer.shadowOffset = CGSize(width: 0, height: 2)

        rpEditionPill.text = "  GTA V EDITION  "
        rpEditionPill.font = Theme.display(Theme.isPad ? 12 : (Theme.isCompactPhone ? 9.5 : 10.5), .heavy)
        rpEditionPill.textColor = .white
        rpEditionPill.backgroundColor = Theme.rpPurple
        rpEditionPill.layer.cornerRadius = 10
        rpEditionPill.clipsToBounds = true
        rpEditionPill.layer.borderWidth = 1
        rpEditionPill.layer.borderColor = UIColor.white.withAlphaComponent(0.32).cgColor
        rpEditionPill.heightAnchor.constraint(equalToConstant: Theme.isCompactPhone ? 20 : 24).isActive = true

        // Always keep "FIVE RP" on the left and badge right beside it regardless of Arabic RTL
        brandRow.semanticContentAttribute = .forceLeftToRight
        brandRow.axis = .horizontal
        brandRow.spacing = 9
        brandRow.alignment = .center
        brandRow.addArrangedSubview(gtaTitleLabel)
        brandRow.addArrangedSubview(rpEditionPill)
        brandRow.translatesAutoresizingMaskIntoConstraints = false
        addSubview(brandRow)

        // Clickable Files / Live Status Pill
        filesPill.backgroundColor = UIColor.black.withAlphaComponent(0.58)
        filesPill.layer.cornerRadius = 13
        filesPill.layer.cornerCurve = .continuous
        filesPill.layer.borderWidth = 1
        filesPill.layer.borderColor = UIColor(white: 1, alpha: 0.18).cgColor
        filesPill.translatesAutoresizingMaskIntoConstraints = false
        filesPill.addAction(UIAction { [weak self] _ in self?.onFiles?() }, for: .touchUpInside)

        filesSpinner.color = .white
        filesSpinner.transform = CGAffineTransform(scaleX: 0.65, y: 0.65)
        filesLabel.font = Theme.body(Theme.isCompactPhone ? 10 : 11.5, .bold)
        filesLabel.textColor = .white
        filesLabel.lineBreakMode = .byTruncatingTail

        let pillStack = UIStackView(arrangedSubviews: [filesIcon, filesSpinner, filesLabel])
        pillStack.spacing = 6
        pillStack.alignment = .center
        pillStack.isUserInteractionEnabled = false
        pillStack.translatesAutoresizingMaskIntoConstraints = false
        filesPill.addSubview(pillStack)
        addSubview(filesPill)

        // Subtle controller label cleanly tucked at bottom-right
        controllerLabel.font = .monospacedDigitSystemFont(ofSize: 10.5, weight: .semibold)
        controllerLabel.textColor = UIColor(white: 1, alpha: 0.72)
        controllerLabel.textAlignment = .right
        controllerLabel.translatesAutoresizingMaskIntoConstraints = false
        addSubview(controllerLabel)

        preloadLabel.isHidden = true
        preloadLabel.translatesAutoresizingMaskIntoConstraints = false
        addSubview(preloadLabel)

        let guide = safeAreaLayoutGuide
        let hPad: CGFloat = Theme.isPad ? 28 : (Theme.isCompactPhone ? 14 : 18)
        NSLayoutConstraint.activate([
            brandRow.topAnchor.constraint(equalTo: guide.topAnchor, constant: Theme.isPad ? 16 : (Theme.isCompactPhone ? 8 : 12)),
            brandRow.leadingAnchor.constraint(equalTo: guide.leadingAnchor, constant: hPad),

            filesPill.topAnchor.constraint(equalTo: brandRow.bottomAnchor, constant: 6),
            filesPill.leadingAnchor.constraint(equalTo: brandRow.leadingAnchor),
            filesPill.heightAnchor.constraint(equalToConstant: Theme.isCompactPhone ? 25 : 28),
            filesPill.widthAnchor.constraint(lessThanOrEqualToConstant: Theme.isPad ? 300 : (Theme.isCompactPhone ? 215 : 255)),

            pillStack.leadingAnchor.constraint(equalTo: filesPill.leadingAnchor, constant: 10),
            pillStack.trailingAnchor.constraint(equalTo: filesPill.trailingAnchor, constant: -10),
            pillStack.centerYAnchor.constraint(equalTo: filesPill.centerYAnchor),

            controllerLabel.trailingAnchor.constraint(equalTo: guide.trailingAnchor, constant: -hPad),
            controllerLabel.bottomAnchor.constraint(equalTo: guide.bottomAnchor, constant: Theme.isCompactPhone ? -8 : -14),
        ])
    }

    // MARK: - Top-Right Frosted Utility Bar (Social + Language + Settings + Controls + Mods + Log)

    private func setupTopRightUtilityBar() {
        utilityPill.layer.cornerRadius = 18
        utilityPill.layer.cornerCurve = .continuous
        utilityPill.clipsToBounds = true
        utilityPill.layer.borderWidth = 1
        utilityPill.layer.borderColor = UIColor(white: 1, alpha: 0.18).cgColor
        utilityPill.translatesAutoresizingMaskIntoConstraints = false
        addSubview(utilityPill)

        // Glowing Social / Community Follow Pill inside utility bar
        var socialCfg = UIButton.Configuration.filled()
        socialCfg.image = UIImage(systemName: "paperplane.fill", withConfiguration: UIImage.SymbolConfiguration(pointSize: Theme.isCompactPhone ? 11 : 12.5, weight: .bold))
        socialCfg.imagePadding = 5
        socialCfg.cornerStyle = .capsule
        socialCfg.baseBackgroundColor = Theme.goldAccent
        socialCfg.baseForegroundColor = UIColor(red: 0.06, green: 0.06, blue: 0.08, alpha: 1)
        socialCfg.contentInsets = NSDirectionalEdgeInsets(top: 5, leading: 10, bottom: 5, trailing: 10)
        socialCfg.titleTextAttributesTransformer = UIConfigurationTextAttributesTransformer { a in
            var a = a; a.font = Theme.body(Theme.isCompactPhone ? 10.5 : 11.5, .heavy); return a
        }
        socialButton.configuration = socialCfg
        socialButton.addAction(UIAction { [weak self] _ in self?.onOpenSocial?() }, for: .touchUpInside)

        var langCfg = UIButton.Configuration.plain()
        langCfg.image = UIImage(systemName: "globe", withConfiguration: UIImage.SymbolConfiguration(pointSize: 12, weight: .semibold))
        langCfg.imagePadding = 5
        langCfg.baseForegroundColor = .white
        langCfg.contentInsets = NSDirectionalEdgeInsets(top: 5, leading: 7, bottom: 5, trailing: 7)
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

        let sep1 = UIView()
        sep1.backgroundColor = UIColor(white: 1, alpha: 0.22)
        sep1.widthAnchor.constraint(equalToConstant: 1).isActive = true
        sep1.heightAnchor.constraint(equalToConstant: 16).isActive = true

        let sep2 = UIView()
        sep2.backgroundColor = UIColor(white: 1, alpha: 0.22)
        sep2.widthAnchor.constraint(equalToConstant: 1).isActive = true
        sep2.heightAnchor.constraint(equalToConstant: 16).isActive = true

        let row = UIStackView(arrangedSubviews: [socialButton, sep1, languageButton, sep2, settingsButton, layoutButton, modsButton, logToggleButton])
        row.semanticContentAttribute = .forceLeftToRight
        row.axis = .horizontal
        row.spacing = Theme.isCompactPhone ? 3 : 5
        row.alignment = .center
        row.translatesAutoresizingMaskIntoConstraints = false
        utilityPill.contentView.addSubview(row)

        let guide = safeAreaLayoutGuide
        let hPad: CGFloat = Theme.isPad ? 28 : (Theme.isCompactPhone ? 14 : 18)
        NSLayoutConstraint.activate([
            utilityPill.topAnchor.constraint(equalTo: guide.topAnchor, constant: Theme.isPad ? 16 : (Theme.isCompactPhone ? 8 : 12)),
            utilityPill.trailingAnchor.constraint(equalTo: guide.trailingAnchor, constant: -hPad),
            utilityPill.heightAnchor.constraint(equalToConstant: Theme.isCompactPhone ? 33 : 38),

            row.leadingAnchor.constraint(equalTo: utilityPill.contentView.leadingAnchor, constant: 6),
            row.trailingAnchor.constraint(equalTo: utilityPill.contentView.trailingAnchor, constant: -8),
            row.centerYAnchor.constraint(equalTo: utilityPill.contentView.centerYAnchor),
        ])
    }

    // MARK: - Left Floating Vertical 3-Mode Stack + Luminous Launch CTA

    private func setupLeftModeStack() {
        leftColumn.axis = .vertical
        leftColumn.spacing = Theme.isPad ? 11 : (Theme.isCompactPhone ? 6 : 8)
        leftColumn.alignment = .fill
        leftColumn.translatesAutoresizingMaskIntoConstraints = false
        addSubview(leftColumn)

        for exp in GameSettings.LaunchExperience.allCases {
            let card = SideModeCardView(experience: exp)
            card.addAction(UIAction { [weak self] _ in
                guard let self, !self.isLaunching else { return }
                if !self.hasGameFiles {
                    UIImpactFeedbackGenerator(style: .medium).impactOccurred()
                    self.onFiles?()
                    return
                }
                self.applyExperience(exp, animated: true, notify: true)
            }, for: .touchUpInside)
            modeCards.append(card)
            leftColumn.addArrangedSubview(card)
        }

        // Direct Play Button (shown when Story Mode is selected, or during loading)
        playButton.heightAnchor.constraint(equalToConstant: Theme.isPad ? 50 : (Theme.isCompactPhone ? 37 : 44)).isActive = true
        leftColumn.addArrangedSubview(playButton)

        // Session / Server Browser Button (shown when Online or FiveM RP is selected)
        var srvCfg = UIButton.Configuration.filled()
        srvCfg.image = UIImage(systemName: "play.fill", withConfiguration: UIImage.SymbolConfiguration(pointSize: 13, weight: .bold))
        srvCfg.imagePadding = 9
        srvCfg.cornerStyle = .capsule
        srvCfg.baseBackgroundColor = UIColor.white
        srvCfg.baseForegroundColor = UIColor(red: 0.05, green: 0.05, blue: 0.09, alpha: 1)
        srvCfg.titleTextAttributesTransformer = UIConfigurationTextAttributesTransformer { a in
            var a = a; a.font = Theme.display(15.5, .heavy); return a
        }
        serverBrowserTrigger.configuration = srvCfg
        serverBrowserTrigger.layer.shadowColor = Theme.rpPurple.cgColor
        serverBrowserTrigger.layer.shadowOpacity = 0.50
        serverBrowserTrigger.layer.shadowRadius = 16
        serverBrowserTrigger.layer.shadowOffset = .zero
        serverBrowserTrigger.heightAnchor.constraint(equalToConstant: Theme.isPad ? 50 : (Theme.isCompactPhone ? 37 : 44)).isActive = true
        serverBrowserTrigger.addAction(UIAction { [weak self] _ in
            guard let self, !self.isLaunching else { return }
            if !self.hasGameFiles {
                self.onFiles?()
                return
            }
            if let open = self.onOpenServerBrowser {
                open(self.selectedExperience)
            } else {
                self.playButton.sendActions(for: .touchUpInside)
            }
        }, for: .touchUpInside)
        leftColumn.addArrangedSubview(serverBrowserTrigger)

        let guide = safeAreaLayoutGuide
        let hPad: CGFloat = Theme.isPad ? 28 : (Theme.isCompactPhone ? 14 : 18)
        let colRatio: CGFloat = Theme.isPad ? 0.36 : (Theme.isCompactPhone ? 0.44 : 0.41)
        NSLayoutConstraint.activate([
            leftColumn.leadingAnchor.constraint(equalTo: guide.leadingAnchor, constant: hPad),
            leftColumn.bottomAnchor.constraint(equalTo: guide.bottomAnchor, constant: Theme.isPad ? -22 : (Theme.isCompactPhone ? -8 : -14)),
            leftColumn.widthAnchor.constraint(equalTo: guide.widthAnchor, multiplier: colRatio),
            leftColumn.topAnchor.constraint(greaterThanOrEqualTo: filesPill.bottomAnchor, constant: Theme.isCompactPhone ? 6 : 10),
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

        let nextImageName = (exp == .realLifeRP) ? "HeroUltimate" : exp.heroImageName
        let nextImage = UIImage(named: nextImageName) ?? UIImage(named: "HeroUltimate") ?? UIImage(named: "StartBackground")
        if animated {
            UIView.transition(with: bgImageView, duration: 0.30, options: [.transitionCrossDissolve, .allowUserInteraction]) {
                self.bgImageView.image = nextImage
            }
            UIImpactFeedbackGenerator(style: .light).impactOccurred()
        } else {
            bgImageView.image = nextImage
        }

        for card in modeCards {
            card.setSelected(card.experience == exp, animated: animated)
        }

        if !isLaunching {
            let usesPicker = (exp != .story)
            playButton.isHidden = usesPicker
            serverBrowserTrigger.isHidden = !usesPicker
        }

        // Dynamic button styling & label for Online vs FiveM RP (or Install CTA when game files are missing)
        updatePrimaryCTAStyle()

        if notify {
            onMap?(0)
            onMode?(exp == .story ? 0 : 1)
        }
    }

    private func updatePrimaryCTAStyle() {
        if !hasGameFiles {
            rpEditionPill.backgroundColor = Theme.goldAccent
            rpEditionPill.textColor = UIColor(red: 0.06, green: 0.06, blue: 0.08, alpha: 1)
            serverBrowserTrigger.configuration?.title = AppLanguage.tr(ar: "تنزيل وتثبيت ملفات اللعبة", en: "Download & Install Game Files")
            serverBrowserTrigger.configuration?.image = UIImage(systemName: "arrow.down.circle.fill", withConfiguration: UIImage.SymbolConfiguration(pointSize: 14, weight: .bold))
            serverBrowserTrigger.configuration?.baseBackgroundColor = Theme.goldAccent
            serverBrowserTrigger.configuration?.baseForegroundColor = UIColor(red: 0.06, green: 0.06, blue: 0.08, alpha: 1)
            serverBrowserTrigger.layer.shadowColor = Theme.goldAccent.cgColor
            if !isLaunching {
                playButton.isHidden = true
                serverBrowserTrigger.isHidden = false
            }
            return
        }
        serverBrowserTrigger.configuration?.image = UIImage(systemName: "play.fill", withConfiguration: UIImage.SymbolConfiguration(pointSize: 13, weight: .bold))
        if !isLaunching {
            let usesPicker = (selectedExperience != .story)
            playButton.isHidden = usesPicker
            serverBrowserTrigger.isHidden = !usesPicker
        }
        switch selectedExperience {
        case .story:
            rpEditionPill.backgroundColor = Theme.goldAccent
            rpEditionPill.textColor = UIColor(red: 0.06, green: 0.06, blue: 0.08, alpha: 1)
        case .online:
            rpEditionPill.backgroundColor = Theme.vipEmerald
            rpEditionPill.textColor = UIColor(red: 0.04, green: 0.08, blue: 0.06, alpha: 1)
            serverBrowserTrigger.configuration?.title = AppLanguage.tr(ar: "خيارات الأونلاين واللعب", en: "Online Sessions & Play")
            serverBrowserTrigger.configuration?.baseBackgroundColor = Theme.goldAccent
            serverBrowserTrigger.configuration?.baseForegroundColor = UIColor(red: 0.06, green: 0.06, blue: 0.08, alpha: 1)
            serverBrowserTrigger.layer.shadowColor = Theme.goldAccent.cgColor
        case .realLifeRP:
            rpEditionPill.backgroundColor = Theme.rpPurple
            rpEditionPill.textColor = .white
            serverBrowserTrigger.configuration?.title = AppLanguage.tr(ar: "اختيار سيرفر FiveM واللعب", en: "Select FiveM Server")
            serverBrowserTrigger.configuration?.baseBackgroundColor = UIColor.white
            serverBrowserTrigger.configuration?.baseForegroundColor = UIColor(red: 0.05, green: 0.05, blue: 0.09, alpha: 1)
            serverBrowserTrigger.layer.shadowColor = Theme.rpPurple.cgColor
        }
    }

    // MARK: - Public Sync Methods

    func refreshLanguage() {
        socialButton.configuration?.title = AppLanguage.tr(ar: "تواصل", en: "Social")
        languageButton.configuration?.title = AppLanguage.tr(ar: "العربية", en: "EN")
        playButton.configuration?.title = AppLanguage.tr(ar: "العب طور القصة الآن", en: "Play Story Mode")
        updatePrimaryCTAStyle()
        logTitleLabel.text = AppLanguage.tr(
            ar: "سجل النظام · iOS \(UIDevice.current.systemVersion) · \(GameSettings.shared.tier.memoryLimitMB) MB",
            en: "Engine Log · iOS \(UIDevice.current.systemVersion) · \(GameSettings.shared.tier.memoryLimitMB) MB"
        )
        modeCards.forEach { $0.refreshLanguage() }
    }

    func setFiles(_ state: FilesState, title: String, detail: String) {
        hasGameFiles = (state == .ready)
        for card in modeCards {
            card.setInstalled(hasGameFiles)
            if hasGameFiles {
                card.setSelected(card.experience == selectedExperience, animated: false)
            }
        }
        updatePrimaryCTAStyle()

        switch state {
        case .ready:
            filesLabel.text = AppLanguage.tr(ar: "جاهز للتشغيل · 1,420 لاعب متصل", en: "Ready · 1,420 Online")
            filesPill.layer.borderColor = Theme.ok.withAlphaComponent(0.60).cgColor
            filesPill.backgroundColor = UIColor.black.withAlphaComponent(0.58)
        case .busy:
            filesLabel.text = title
            filesPill.layer.borderColor = Theme.goldAccent.withAlphaComponent(0.75).cgColor
            filesPill.backgroundColor = UIColor.black.withAlphaComponent(0.68)
        case .attention:
            filesLabel.text = AppLanguage.tr(ar: "تنزيل ملفات اللعبة (غير مثبت)", en: "Download Game Files (Not Installed)")
            filesPill.layer.borderColor = Theme.goldAccent.withAlphaComponent(0.85).cgColor
            filesPill.backgroundColor = Theme.goldAccent.withAlphaComponent(0.18)
        case .problem:
            filesLabel.text = AppLanguage.tr(ar: "تنزيل / إصلاح ملفات اللعبة", en: "Download / Fix Game Files")
            filesPill.layer.borderColor = Theme.problem.withAlphaComponent(0.80).cgColor
            filesPill.backgroundColor = Theme.problem.withAlphaComponent(0.20)
        }
        filesSpinner.isHidden = state != .busy
        filesIcon.isHidden = state == .busy
        if state == .busy { filesSpinner.startAnimating() } else { filesSpinner.stopAnimating() }

        let (symbol, color): (String, UIColor) = switch state {
        case .ready: ("checkmark.shield.fill", Theme.ok)
        case .attention: ("arrow.down.circle.fill", Theme.goldAccent)
        case .problem: ("exclamationmark.triangle.fill", Theme.problem)
        case .busy: ("", .white)
        }
        filesIcon.image = symbol.isEmpty ? nil : UIImage(systemName: symbol)
        filesIcon.tintColor = color
    }

    func setMap(_ index: Int, visible: Bool, enabled: Bool, testMapAvailable: Bool = true) {}

    func setLaunching(_ launching: Bool) {
        isLaunching = launching
        for card in modeCards {
            card.isUserInteractionEnabled = !launching
            card.alpha = launching ? 0.55 : 1.0
        }
        if launching {
            serverBrowserTrigger.isHidden = true
            playButton.isHidden = false
            playButton.isEnabled = false
        } else {
            let usesPicker = (selectedExperience != .story)
            playButton.isHidden = usesPicker
            serverBrowserTrigger.isHidden = !usesPicker
            playButton.isEnabled = true
            serverBrowserTrigger.isEnabled = true
            serverBrowserTrigger.alpha = 1.0
        }
    }

    func setServerButtonEnabled(_ enabled: Bool) {
        serverBrowserTrigger.isEnabled = enabled
        serverBrowserTrigger.alpha = enabled ? 1.0 : 0.65
    }

    func setMode(_ index: Int?, detail: String, enabled: Bool) {
        if let index, !isLaunching {
            if index == 0 && selectedExperience != .story {
                applyExperience(.story, animated: false, notify: false)
            } else if index == 1 && selectedExperience == .story {
                applyExperience(.realLifeRP, animated: false, notify: false)
            }
        }
        if !isLaunching {
            serverBrowserTrigger.isEnabled = enabled
        }
    }

    private static func makePlayButton() -> UIButton {
        Theme.primaryButton(AppLanguage.tr(ar: "العب طور القصة الآن", en: "Play Story Mode"), symbol: "play.fill")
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

// MARK: - Left-Side Sleek Frosted Horizontal Mode Card with Accent Bar

private final class SideModeCardView: UIControl {
    let experience: GameSettings.LaunchExperience
    private let blurBg = UIVisualEffectView(effect: UIBlurEffect(style: .systemChromeMaterialDark))
    private let tintOverlay = UIView()
    private let accentBar = UIView()
    private let thumbView = UIImageView()
    private let titleLabel = UILabel()
    private let subtitleLabel = UILabel()
    private let notInstalledBadge = UILabel()
    private var installed = false

    private var accentColor: UIColor {
        switch experience {
        case .story: return Theme.goldAccent
        case .online: return Theme.vipEmerald
        case .realLifeRP: return Theme.rpPurple
        }
    }

    init(experience: GameSettings.LaunchExperience) {
        self.experience = experience
        super.init(frame: .zero)
        semanticContentAttribute = .forceLeftToRight
        clipsToBounds = true
        layer.cornerRadius = Theme.isCompactPhone ? 12 : 14
        layer.cornerCurve = .continuous
        layer.borderWidth = 1
        layer.borderColor = UIColor(white: 1, alpha: 0.16).cgColor

        blurBg.isUserInteractionEnabled = false
        blurBg.translatesAutoresizingMaskIntoConstraints = false
        addSubview(blurBg)

        tintOverlay.backgroundColor = UIColor.black.withAlphaComponent(0.34)
        tintOverlay.isUserInteractionEnabled = false
        tintOverlay.translatesAutoresizingMaskIntoConstraints = false
        addSubview(tintOverlay)

        accentBar.backgroundColor = accentColor
        accentBar.layer.cornerRadius = 2
        accentBar.alpha = 0.0
        accentBar.isUserInteractionEnabled = false
        accentBar.translatesAutoresizingMaskIntoConstraints = false
        addSubview(accentBar)

        thumbView.image = UIImage(named: experience.heroImageName) ?? UIImage(named: "HeroUltimate")
        thumbView.contentMode = .scaleAspectFill
        thumbView.clipsToBounds = true
        thumbView.layer.cornerRadius = Theme.isCompactPhone ? 8 : 10
        thumbView.layer.borderWidth = 0.8
        thumbView.layer.borderColor = UIColor(white: 1, alpha: 0.18).cgColor
        thumbView.isUserInteractionEnabled = false
        thumbView.translatesAutoresizingMaskIntoConstraints = false
        addSubview(thumbView)

        titleLabel.font = Theme.display(Theme.isPad ? 16.5 : (Theme.isCompactPhone ? 12.5 : 14.5), .heavy)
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

        notInstalledBadge.text = AppLanguage.tr(ar: "  🔒 غير مثبت  ", en: "  🔒 Not Installed  ")
        notInstalledBadge.font = Theme.body(Theme.isCompactPhone ? 9 : 10, .black)
        notInstalledBadge.textColor = UIColor(red: 0.08, green: 0.06, blue: 0.04, alpha: 1)
        notInstalledBadge.backgroundColor = Theme.goldAccent
        notInstalledBadge.layer.cornerRadius = 7
        notInstalledBadge.clipsToBounds = true
        notInstalledBadge.isUserInteractionEnabled = false
        notInstalledBadge.translatesAutoresizingMaskIntoConstraints = false
        addSubview(notInstalledBadge)

        let cardH: CGFloat = Theme.isPad ? 72 : (Theme.isCompactPhone ? 48 : 58)
        let thumbW: CGFloat = Theme.isPad ? 92 : (Theme.isCompactPhone ? 62 : 76)
        let pad: CGFloat = Theme.isCompactPhone ? 6 : 8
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

            accentBar.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 4),
            accentBar.topAnchor.constraint(equalTo: topAnchor, constant: 10),
            accentBar.bottomAnchor.constraint(equalTo: bottomAnchor, constant: -10),
            accentBar.widthAnchor.constraint(equalToConstant: 4),

            thumbView.leadingAnchor.constraint(equalTo: accentBar.trailingAnchor, constant: 6),
            thumbView.topAnchor.constraint(equalTo: topAnchor, constant: pad),
            thumbView.bottomAnchor.constraint(equalTo: bottomAnchor, constant: -pad),
            thumbView.widthAnchor.constraint(equalToConstant: thumbW),

            textStack.leadingAnchor.constraint(equalTo: thumbView.trailingAnchor, constant: 10),
            textStack.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -12),
            textStack.centerYAnchor.constraint(equalTo: centerYAnchor),

            notInstalledBadge.topAnchor.constraint(equalTo: topAnchor, constant: 5),
            notInstalledBadge.leadingAnchor.constraint(equalTo: thumbView.leadingAnchor, constant: 3),
            notInstalledBadge.heightAnchor.constraint(equalToConstant: Theme.isCompactPhone ? 15 : 17),
        ])
        refreshLanguage()
    }

    required init?(coder: NSCoder) { fatalError("init(coder:) is not used") }

    func refreshLanguage() {
        notInstalledBadge.text = AppLanguage.tr(ar: "  🔒 غير مثبت  ", en: "  🔒 Not Installed  ")
        switch experience {
        case .story:
            titleLabel.text = AppLanguage.tr(ar: "طور القصة", en: "Story Mode")
            subtitleLabel.text = AppLanguage.tr(ar: "قصة GTA V الكاملة والمهام الأصلية", en: "Full GTA V Story & Campaign")
            subtitleLabel.textColor = Theme.secondaryText
        case .online:
            titleLabel.text = AppLanguage.tr(ar: "الأونلاين", en: "GTA Online")
            subtitleLabel.text = AppLanguage.tr(ar: "● تجول حر · استضافة أصدقاء · سيرفرنا", en: "● Solo · Host Friends · Our Server")
            subtitleLabel.textColor = Theme.vipEmerald
        case .realLifeRP:
            titleLabel.text = AppLanguage.tr(ar: "الحياة الواقعية · FiveM", en: "Real Life · FiveM RP")
            subtitleLabel.text = AppLanguage.tr(ar: "خريطة RP · عصابات · نقال · سيارات", en: "RP Map · Gangs · Phone · Cars")
            subtitleLabel.textColor = UIColor(red: 0.84, green: 0.78, blue: 1.0, alpha: 1)
        }
    }

    func setInstalled(_ installed: Bool) {
        self.installed = installed
        notInstalledBadge.isHidden = installed
        thumbView.alpha = installed ? 1.0 : 0.45
        if !installed {
            layer.borderColor = UIColor(white: 1, alpha: 0.14).cgColor
            layer.borderWidth = 1.0
            accentBar.alpha = 0.0
            tintOverlay.backgroundColor = UIColor.black.withAlphaComponent(0.48)
            transform = .identity
        }
    }

    func setSelected(_ selected: Bool, animated: Bool) {
        guard installed else { return }
        let updates = {
            self.layer.borderColor = (selected ? self.accentColor : UIColor(white: 1, alpha: 0.16)).cgColor
            self.layer.borderWidth = selected ? 2.0 : 1.0
            self.accentBar.alpha = selected ? 1.0 : 0.0
            self.tintOverlay.backgroundColor = selected ? self.accentColor.withAlphaComponent(0.22) : UIColor.black.withAlphaComponent(0.36)
            self.transform = selected ? CGAffineTransform(scaleX: 1.015, y: 1.015) : .identity
        }
        if animated {
            UIView.animate(withDuration: 0.20, delay: 0, options: [.curveEaseOut, .allowUserInteraction], animations: updates)
        } else {
            updates()
        }
    }
}
