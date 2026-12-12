import UIKit

/// Brand-new Midnight Obsidian Frosted-Glass Split-Pane Console Settings Hub for FIVE RP.
/// - Replaces the old plain iOS table list with a sleek left-sidebar + right interactive glass cards UI
/// - Direct 1-tap controls for Graphics Presets, Realism Atmosphere, MetalFX, 30/40/60/120 FPS,
///   Controls & HUD Editors, Live Bilingual Language Picker, Mods & Self Radio, Game Files / Cheats, and Device Info
/// - Keeps full access to every advanced sub-page (SettingsViewController, ModsViewController, SelfRadioViewController)
/// - Fully responsive from iPhone 8 (667x375) & iPad 9th Gen (1080x810) up to iPhone 16 Pro Max & iPad Pro.
final class SettingsHomeViewController: UIViewController {
    private let engineRunning: Bool
    private let runningMode: GameMode?

    var resolutionChanged: (() -> Void)?
    var controlsChanged: (() -> Void)?
    var editLayout: (() -> Void)?
    var targetingChanged: (() -> Void)?
    var gameModeChanged: (() -> Void)?
    var cheatSelected: ((StoryCheat) -> Void)?
    var moneyEntered: ((Int32) -> Void)?
    var vehicleSelected: ((SpawnVehicle, Bool) -> Void)?
    var nativeCheatSelected: ((NativeCheatAction) -> Void)?

    private enum SettingsTab: String, CaseIterable {
        case graphics, controls, performance, language, modsRadio, filesOrCheats, device

        func title(engineRunning: Bool) -> String {
            switch self {
            case .graphics: return AppLanguage.tr(ar: "الجرافيك والواقعية", en: "Graphics & Realism")
            case .controls: return AppLanguage.tr(ar: "التحكم والأزرار", en: "Controls & HUD")
            case .performance: return AppLanguage.tr(ar: "الأداء والإطارات", en: "Performance & FPS")
            case .language: return AppLanguage.tr(ar: "اللغة", en: "Language")
            case .modsRadio: return AppLanguage.tr(ar: "المودات والراديو", en: "Mods & Radio")
            case .filesOrCheats:
                return engineRunning
                    ? AppLanguage.tr(ar: "الغش VIP", en: "Free VIP Cheats")
                    : AppLanguage.tr(ar: "ملفات اللعبة", en: "Game Files")
            case .device: return AppLanguage.tr(ar: "الجهاز والسجل", en: "This Device")
            }
        }

        func symbol(engineRunning: Bool) -> String {
            switch self {
            case .graphics: return "sparkles.tv.fill"
            case .controls: return "gamecontroller.fill"
            case .performance: return "gauge.with.dots.needle.67percent"
            case .language: return "globe"
            case .modsRadio: return "shippingbox.fill"
            case .filesOrCheats: return engineRunning ? "crown.fill" : "folder.fill"
            case .device: return "iphone"
            }
        }
    }

    private var visibleTabs: [SettingsTab] {
        SettingsTab.allCases.filter { tab in
            // In FiveM Real Life RP during play, cheats are strictly hidden.
            if tab == .filesOrCheats && engineRunning && GameSettings.shared.launchExperience == .realLifeRP {
                return false
            }
            return true
        }
    }

    private var selectedTab: SettingsTab = .graphics
    private let bgImage = UIImageView()
    private let headerTitleLabel = UILabel()
    private let versionBadge = UILabel()
    private let doneButton = UIButton(type: .system)
    private let sidebarScroll = UIScrollView()
    private let sidebarStack = UIStackView()
    private var tabButtons: [(SettingsTab, UIButton)] = []
    private let contentScroll = UIScrollView()
    private let contentStack = UIStackView()

    override var prefersStatusBarHidden: Bool { true }
    override var supportedInterfaceOrientations: UIInterfaceOrientationMask { .landscape }

    init(engineRunning: Bool, runningMode: GameMode?) {
        self.engineRunning = engineRunning
        self.runningMode = runningMode
        super.init(nibName: nil, bundle: nil)
        modalPresentationStyle = .fullScreen
        overrideUserInterfaceStyle = .dark
    }
    required init?(coder: NSCoder) { fatalError("init(coder:) is not used") }

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = Theme.night
        setupBackground()
        setupShell()
        rebuildSidebar()
        selectTab(.graphics)
        handleLaunchArguments()
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        navigationController?.setNavigationBarHidden(true, animated: animated)
        refreshAllUI()
    }

    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        // Restore nav bar when pushing deep subpages (SettingsViewController, Mods, Self Radio)
        if isMovingFromParent == false, (navigationController?.viewControllers.count ?? 0) > 1 {
            navigationController?.setNavigationBarHidden(false, animated: animated)
        }
    }

    private func handleLaunchArguments() {
        let arguments = ProcessInfo.processInfo.arguments
        if let i = arguments.firstIndex(of: "--settings-section"), i + 1 < arguments.count {
            let arg = arguments[i + 1]
            if arg == "selfradio" {
                DispatchQueue.main.async { self.pushSubpage(SelfRadioViewController(), animated: false) }
            } else if let sec: SettingsViewController.Section = ["files": .files, "graphics": .graphics, "resolution": .graphics, "device": .device, "controls": .controls, "cheats": .cheats, "spawn": .cheats][arg] {
                DispatchQueue.main.async { self.openAdvancedPage(title: AppLanguage.choose("Settings"), sections: [sec], animated: false) }
            }
        }
    }

    // MARK: - Layout Setup

    private func setupBackground() {
        bgImage.image = UIImage(named: "HeroUltimate") ?? UIImage(named: "SettingsBackground")
        bgImage.contentMode = .scaleAspectFill
        bgImage.clipsToBounds = true
        bgImage.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(bgImage)

        let blur = UIVisualEffectView(effect: UIBlurEffect(style: .systemChromeMaterialDark))
        blur.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(blur)

        let dim = UIView()
        dim.backgroundColor = Theme.night.withAlphaComponent(0.68)
        dim.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(dim)

        for v in [bgImage, blur, dim] as [UIView] {
            NSLayoutConstraint.activate([
                v.leadingAnchor.constraint(equalTo: view.leadingAnchor),
                v.trailingAnchor.constraint(equalTo: view.trailingAnchor),
                v.topAnchor.constraint(equalTo: view.topAnchor),
                v.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            ])
        }
    }

    private func setupShell() {
        let safe = view.safeAreaLayoutGuide
        let hPad: CGFloat = Theme.isPad ? 26 : (Theme.isCompactPhone ? 12 : 16)

        // Header bar
        headerTitleLabel.font = Theme.display(Theme.isPad ? 22 : (Theme.isCompactPhone ? 16 : 19), .black)
        headerTitleLabel.textColor = .white
        headerTitleLabel.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(headerTitleLabel)

        versionBadge.text = "  \(Theme.appName) \(Theme.appVersion)  "
        versionBadge.font = Theme.body(10.5, .bold)
        versionBadge.textColor = .white
        versionBadge.backgroundColor = Theme.rpPurple.withAlphaComponent(0.85)
        versionBadge.layer.cornerRadius = 9
        versionBadge.clipsToBounds = true
        versionBadge.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(versionBadge)

        var doneCfg = UIButton.Configuration.filled()
        doneCfg.cornerStyle = .capsule
        doneCfg.baseBackgroundColor = .white
        doneCfg.baseForegroundColor = .black
        doneCfg.contentInsets = NSDirectionalEdgeInsets(top: 6, leading: 18, bottom: 6, trailing: 18)
        doneCfg.titleTextAttributesTransformer = UIConfigurationTextAttributesTransformer { a in
            var a = a; a.font = Theme.body(13, .heavy); return a
        }
        doneButton.configuration = doneCfg
        doneButton.translatesAutoresizingMaskIntoConstraints = false
        doneButton.addAction(UIAction { [weak self] _ in self?.dismiss(animated: true) }, for: .touchUpInside)
        view.addSubview(doneButton)

        // Main frosted glass container
        let container = UIVisualEffectView(effect: UIBlurEffect(style: .systemUltraThinMaterialDark))
        container.layer.cornerRadius = Theme.isCompactPhone ? 16 : 22
        container.layer.cornerCurve = .continuous
        container.clipsToBounds = true
        container.layer.borderWidth = 1
        container.layer.borderColor = UIColor(white: 1, alpha: 0.14).cgColor
        container.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(container)

        let root = container.contentView
        root.backgroundColor = Theme.night.withAlphaComponent(0.45)

        sidebarScroll.showsVerticalScrollIndicator = false
        sidebarScroll.translatesAutoresizingMaskIntoConstraints = false
        root.addSubview(sidebarScroll)

        sidebarStack.axis = .vertical
        sidebarStack.spacing = Theme.isCompactPhone ? 5 : 7
        sidebarStack.translatesAutoresizingMaskIntoConstraints = false
        sidebarScroll.addSubview(sidebarStack)

        let divider = UIView()
        divider.backgroundColor = UIColor(white: 1, alpha: 0.10)
        divider.translatesAutoresizingMaskIntoConstraints = false
        root.addSubview(divider)

        contentScroll.showsVerticalScrollIndicator = true
        contentScroll.alwaysBounceVertical = true
        contentScroll.translatesAutoresizingMaskIntoConstraints = false
        root.addSubview(contentScroll)

        contentStack.axis = .vertical
        contentStack.spacing = Theme.isCompactPhone ? 8 : 11
        contentStack.translatesAutoresizingMaskIntoConstraints = false
        contentScroll.addSubview(contentStack)

        let sidebarW: CGFloat = Theme.isPad ? 225 : (Theme.isCompactPhone ? 148 : 178)
        NSLayoutConstraint.activate([
            headerTitleLabel.topAnchor.constraint(equalTo: safe.topAnchor, constant: Theme.isCompactPhone ? 8 : 14),
            headerTitleLabel.leadingAnchor.constraint(equalTo: safe.leadingAnchor, constant: hPad),

            versionBadge.centerYAnchor.constraint(equalTo: headerTitleLabel.centerYAnchor),
            versionBadge.leadingAnchor.constraint(equalTo: headerTitleLabel.trailingAnchor, constant: 10),
            versionBadge.heightAnchor.constraint(equalToConstant: 20),

            doneButton.centerYAnchor.constraint(equalTo: headerTitleLabel.centerYAnchor),
            doneButton.trailingAnchor.constraint(equalTo: safe.trailingAnchor, constant: -hPad),
            doneButton.heightAnchor.constraint(equalToConstant: Theme.isCompactPhone ? 30 : 34),

            container.topAnchor.constraint(equalTo: headerTitleLabel.bottomAnchor, constant: Theme.isCompactPhone ? 8 : 12),
            container.bottomAnchor.constraint(equalTo: safe.bottomAnchor, constant: Theme.isCompactPhone ? -8 : -14),
            container.leadingAnchor.constraint(equalTo: safe.leadingAnchor, constant: hPad),
            container.trailingAnchor.constraint(equalTo: safe.trailingAnchor, constant: -hPad),

            sidebarScroll.topAnchor.constraint(equalTo: root.topAnchor, constant: 10),
            sidebarScroll.bottomAnchor.constraint(equalTo: root.bottomAnchor, constant: -10),
            sidebarScroll.leadingAnchor.constraint(equalTo: root.leadingAnchor, constant: 10),
            sidebarScroll.widthAnchor.constraint(equalToConstant: sidebarW),

            sidebarStack.topAnchor.constraint(equalTo: sidebarScroll.contentLayoutGuide.topAnchor),
            sidebarStack.bottomAnchor.constraint(equalTo: sidebarScroll.contentLayoutGuide.bottomAnchor),
            sidebarStack.leadingAnchor.constraint(equalTo: sidebarScroll.contentLayoutGuide.leadingAnchor),
            sidebarStack.trailingAnchor.constraint(equalTo: sidebarScroll.contentLayoutGuide.trailingAnchor),
            sidebarStack.widthAnchor.constraint(equalTo: sidebarScroll.frameLayoutGuide.widthAnchor),

            divider.topAnchor.constraint(equalTo: root.topAnchor),
            divider.bottomAnchor.constraint(equalTo: root.bottomAnchor),
            divider.leadingAnchor.constraint(equalTo: sidebarScroll.trailingAnchor, constant: 10),
            divider.widthAnchor.constraint(equalToConstant: 1),

            contentScroll.topAnchor.constraint(equalTo: root.topAnchor, constant: 12),
            contentScroll.bottomAnchor.constraint(equalTo: root.bottomAnchor, constant: -12),
            contentScroll.leadingAnchor.constraint(equalTo: divider.trailingAnchor, constant: 14),
            contentScroll.trailingAnchor.constraint(equalTo: root.trailingAnchor, constant: -14),

            contentStack.topAnchor.constraint(equalTo: contentScroll.contentLayoutGuide.topAnchor),
            contentStack.bottomAnchor.constraint(equalTo: contentScroll.contentLayoutGuide.bottomAnchor),
            contentStack.leadingAnchor.constraint(equalTo: contentScroll.contentLayoutGuide.leadingAnchor),
            contentStack.trailingAnchor.constraint(equalTo: contentScroll.contentLayoutGuide.trailingAnchor),
            contentStack.widthAnchor.constraint(equalTo: contentScroll.frameLayoutGuide.widthAnchor),
        ])
    }

    private func rebuildSidebar() {
        sidebarStack.arrangedSubviews.forEach { $0.removeFromSuperview() }
        tabButtons.removeAll()
        for tab in visibleTabs {
            var cfg = UIButton.Configuration.filled()
            cfg.title = tab.title(engineRunning: engineRunning)
            cfg.image = UIImage(systemName: tab.symbol(engineRunning: engineRunning), withConfiguration: UIImage.SymbolConfiguration(pointSize: 13, weight: .bold))
            cfg.imagePadding = 8
            cfg.cornerStyle = .medium
            cfg.contentInsets = NSDirectionalEdgeInsets(top: Theme.isCompactPhone ? 8 : 10, leading: 11, bottom: Theme.isCompactPhone ? 8 : 10, trailing: 11)
            cfg.titleTextAttributesTransformer = UIConfigurationTextAttributesTransformer { a in
                var a = a; a.font = Theme.body(Theme.isCompactPhone ? 11.5 : 13, .bold); return a
            }
            let btn = UIButton(configuration: cfg, primaryAction: UIAction { [weak self] _ in self?.selectTab(tab) })
            btn.contentHorizontalAlignment = AppLanguage.isArabic ? .right : .left
            btn.titleLabel?.adjustsFontSizeToFitWidth = true
            btn.titleLabel?.minimumScaleFactor = 0.78
            tabButtons.append((tab, btn))
            sidebarStack.addArrangedSubview(btn)
        }
    }

    private func refreshAllUI() {
        headerTitleLabel.text = AppLanguage.tr(ar: "الإعدادات · SETTINGS", en: "SETTINGS")
        doneButton.configuration?.title = AppLanguage.tr(ar: "تم", en: "Done")
        rebuildSidebar()
        selectTab(selectedTab)
    }

    private func selectTab(_ tab: SettingsTab) {
        selectedTab = visibleTabs.contains(tab) ? tab : .graphics
        for (t, btn) in tabButtons {
            let active = (t == selectedTab)
            btn.configuration?.baseBackgroundColor = active ? .white : UIColor(white: 1, alpha: 0.055)
            btn.configuration?.baseForegroundColor = active ? .black : UIColor(white: 1, alpha: 0.86)
        }
        rebuildContent()
        contentScroll.setContentOffset(.zero, animated: false)
    }

    // MARK: - Tab Contents

    private func rebuildContent() {
        contentStack.arrangedSubviews.forEach { $0.removeFromSuperview() }
        switch selectedTab {
        case .graphics: buildGraphicsTab()
        case .controls: buildControlsTab()
        case .performance: buildPerformanceTab()
        case .language: buildLanguageTab()
        case .modsRadio: buildModsRadioTab()
        case .filesOrCheats: buildFilesOrCheatsTab()
        case .device: buildDeviceTab()
        }
    }

    private func buildGraphicsTab() {
        let s = GameSettings.shared
        addSectionHeader(AppLanguage.tr(ar: "جودة الجرافيك (Graphics Preset)", en: "Graphics Preset"))

        let presets = s.tier.allowed
        let chunk1 = Array(presets.prefix(4))
        let chunk2 = Array(presets.dropFirst(4))
        contentStack.addArrangedSubview(makePillGrid(chunk1.map { p in
            (p.title + (p == s.tier.recommended ? " ★" : ""), p == s.graphicsPreset, { [weak self] in
                GameSettings.shared.graphicsPreset = p
                self?.rebuildContent()
            })
        }))
        if !chunk2.isEmpty {
            contentStack.addArrangedSubview(makePillGrid(chunk2.map { p in
                (p.title + (p == s.tier.recommended ? " ★" : ""), p == s.graphicsPreset, { [weak self] in
                    GameSettings.shared.graphicsPreset = p
                    self?.rebuildContent()
                })
            }))
        }

        addInfoNote(s.graphicsPreset.detail)

        addSectionHeader(AppLanguage.tr(ar: "أجواء الواقعية التلقائية (Realism Atmosphere)", en: "Auto Realism Atmosphere"))
        contentStack.addArrangedSubview(makePillGrid(GameSettings.RealismStyle.allCases.map { st in
            (st.title, st == s.realismStyle, { [weak self] in
                GameSettings.shared.realismStyle = st
                self?.rebuildContent()
            })
        }))

        addSectionHeader(AppLanguage.tr(ar: "الدقة والوضوح", en: "Resolution & Upscaling"))
        let resChoices = [0] + GraphicsConfiguration.resolutionChoices
        contentStack.addArrangedSubview(makePillGrid(resChoices.map { h in
            let lbl = h == 0 ? AppLanguage.tr(ar: "تلقائي", en: "Auto") : (h == GraphicsConfiguration.nativeHeight ? AppLanguage.tr(ar: "أصلي \(h)p", en: "Native \(h)p") : "\(h)p")
            return (lbl, s.renderHeight == h, { [weak self] in
                GameSettings.shared.renderHeight = h
                self?.resolutionChanged?()
                self?.rebuildContent()
            })
        }))

        addToggleCard(
            title: AppLanguage.tr(ar: "تحسين وضوح الصورة (MetalFX)", en: "Sharper Upscaling (MetalFX)"),
            subtitle: AppLanguage.tr(ar: "ترقية ذكية لدقة الشوارع والسيارات بالواقعية", en: "Hardware MetalFX upscaling for sharper details"),
            isOn: s.sharperUpscaling
        ) { GameSettings.shared.sharperUpscaling = $0 }

        addToggleCard(
            title: AppLanguage.tr(ar: "ملء الشاشة بالكامل", en: "Match Screen Shape"),
            subtitle: AppLanguage.tr(ar: "تشغيل اللعبة بملء شاشة الآيفون والآيباد بدون حواف سوداء", en: "Full-bleed aspect ratio without black bars"),
            isOn: s.matchScreenShape
        ) { [weak self] on in GameSettings.shared.matchScreenShape = on; self?.resolutionChanged?() }

        addActionCard(
            title: AppLanguage.tr(ar: "تخصيص الظلال والانعكاسات والكثافة (إعدادات متقدمة)", en: "Advanced Shadows, Reflections & City Density"),
            subtitle: AppLanguage.tr(ar: "تحكم دقيق بكل إعدادات محرك الجرافيك", en: "Fine-tune individual engine graphics options"),
            symbol: "slider.horizontal.3"
        ) { [weak self] in
            self?.openAdvancedPage(title: AppLanguage.choose("Graphics"), sections: [.graphics], animated: true)
        }
    }

    private func buildControlsTab() {
        let s = GameSettings.shared
        addSectionHeader(AppLanguage.tr(ar: "تعديل الأزرار وشاشة الـ HUD", en: "Buttons & HUD Editors"))
        let editorsRow = UIStackView(arrangedSubviews: [
            makePrimaryTile(AppLanguage.tr(ar: "تعديل أماكن الأزرار", en: "Edit Controls Layout"), symbol: "hand.tap.fill", primary: true) { [weak self] in
                self?.editLayout?()
            },
            makePrimaryTile(AppLanguage.tr(ar: "تخصيص الـ HUD والخريطة", en: "HUD & Minimap Layout"), symbol: "square.grid.2x2.fill", primary: false) { [weak self] in
                let editor = HUDLayoutEditorController(select: nil)
                editor.onDone = { [weak self] in self?.controlsChanged?() }
                self?.present(editor, animated: true)
            }
        ])
        editorsRow.axis = .horizontal
        editorsRow.spacing = 9
        editorsRow.distribution = .fillEqually
        contentStack.addArrangedSubview(editorsRow)

        addSectionHeader(AppLanguage.tr(ar: "أسلوب الكاميرا والأزرار", en: "Camera & Touch Scheme"))
        contentStack.addArrangedSubview(makePillGrid([
            (AppLanguage.tr(ar: "عصا يمنى (Stick)", en: "Virtual Stick"), s.cameraTouchMode == .stick, { [weak self] in
                GameSettings.shared.cameraTouchMode = .stick; self?.controlsChanged?(); self?.rebuildContent()
            }),
            (AppLanguage.tr(ar: "سحب الشاشة (Swipe)", en: "Touch Swipe"), s.cameraTouchMode != .stick, { [weak self] in
                GameSettings.shared.cameraTouchMode = .swipeMouse; self?.controlsChanged?(); self?.rebuildContent()
            })
        ]))

        contentStack.addArrangedSubview(makePillGrid([
            (AppLanguage.tr(ar: "أزرار ذكية تلقائية", en: "Situational"), s.touchScheme == .situational, { [weak self] in
                GameSettings.shared.touchScheme = .situational; self?.controlsChanged?(); self?.rebuildContent()
            }),
            (AppLanguage.tr(ar: "أزرار يد تحكم كاملة", en: "Controller Buttons"), s.touchScheme == .controller, { [weak self] in
                GameSettings.shared.touchScheme = .controller; self?.controlsChanged?(); self?.rebuildContent()
            })
        ]))

        addToggleCard(
            title: AppLanguage.tr(ar: "التصويب التلقائي مع الإطلاق", en: "Fire Also Aims"),
            subtitle: AppLanguage.tr(ar: "تثبيت الهدف تلقائياً عند الضغط على زر إطلاق النار", en: "Auto lock-on while firing like mobile GTA"),
            isOn: s.fireAlsoAims
        ) { [weak self] in GameSettings.shared.fireAlsoAims = $0; self?.controlsChanged?() }

        addToggleCard(
            title: AppLanguage.tr(ar: "خيارات أسفل الخريطة (الغش وتعديل الأزرار)", en: "Quick Bar Under GTA Map"),
            subtitle: AppLanguage.tr(ar: "يظهر زر تعديل الأزرار وواجهات الغش أسفل خريطة GTA", en: "Shows quick dock below the full-screen GTA map"),
            isOn: s.minimapOpensCheats
        ) { GameSettings.shared.minimapOpensCheats = $0 }

        addToggleCard(
            title: AppLanguage.tr(ar: "إظهار زر الجري السريع", en: "Sprint Button"),
            subtitle: AppLanguage.tr(ar: "إضافة زر مستقل للركض السريع على الشاشة", en: "Adds a dedicated on-foot Sprint button"),
            isOn: s.sprintButton
        ) { [weak self] in GameSettings.shared.sprintButton = $0; self?.controlsChanged?() }

        addSliderCard(
            title: AppLanguage.tr(ar: "شفافية الأزرار", en: "Button Opacity"),
            value: Float(s.controlOpacity), min: 0.2, max: 1.0
        ) { [weak self] v in GameSettings.shared.controlOpacity = Double(v); self?.controlsChanged?() }

        addSliderCard(
            title: AppLanguage.tr(ar: "حجم الأزرار", en: "Button Size"),
            value: Float(s.controlScale), min: 0.7, max: 1.5
        ) { [weak self] v in GameSettings.shared.controlScale = Double(v); self?.controlsChanged?() }

        addActionCard(
            title: AppLanguage.tr(ar: "الجيروسكوب وحساسية التصويب (إعدادات متقدمة)", en: "Gyro, Tilt Steering & Sensitivity"),
            subtitle: AppLanguage.tr(ar: "ضبط التوجيه بإمالة الجهاز وحساسية السحب والماوس", en: "Configure gyro aim, tilt steering & sensitivity"),
            symbol: "gyroscope"
        ) { [weak self] in
            self?.openAdvancedPage(title: AppLanguage.choose("Controls"), sections: [.controls, .gyro], animated: true)
        }
    }

    private func buildPerformanceTab() {
        let s = GameSettings.shared
        addSectionHeader(AppLanguage.tr(ar: "معدل الإطارات (Frame Rate)", en: "Frame Rate Cap"))
        contentStack.addArrangedSubview(makePillGrid(GameSettings.frameRateChoices.map { cap in
            let title = cap == 0 ? AppLanguage.tr(ar: "مفتوح (120 FPS)", en: "Unlocked (120)") : "\(cap) FPS"
            return (title, s.frameRateCap == cap, { [weak self] in
                GameSettings.shared.frameRateCap = cap
                self?.rebuildContent()
            })
        }))

        addToggleCard(
            title: AppLanguage.tr(ar: "إظهار عداد الفريمات (FPS)", en: "Show FPS Counter"),
            subtitle: AppLanguage.tr(ar: "يعرض سرعة الإطارات الحقيقية أثناء اللعب", en: "Displays live frames per second during play"),
            isOn: s.showFPS
        ) { [weak self] in GameSettings.shared.showFPS = $0; self?.controlsChanged?() }

        addToggleCard(
            title: AppLanguage.tr(ar: "تثبيت الإطارات عند السخونة", en: "Steady Frame Rate When Hot"),
            subtitle: AppLanguage.tr(ar: "يمنع التقطيع ويحمي بطارية الآيفون والآيباد", en: "Prevents thermal frame drops during long sessions"),
            isOn: s.steadyWhenHot
        ) { GameSettings.shared.steadyWhenHot = $0 }

        addToggleCard(
            title: AppLanguage.tr(ar: "وضع حماية الذاكرة (موصى به لآيفون 8 وآيباد 9)", en: "Low-RAM Protection (iPhone 8 / iPad 9)"),
            subtitle: AppLanguage.tr(ar: "تقليص استهلاك الذاكرة لمنع الخروج المفاجئ على أجهزة 2–4 GB", en: "Releases unused GPU/engine heaps to prevent crashes"),
            isOn: s.meshMemoryRelease
        ) { on in
            GameSettings.shared.meshMemoryRelease = on
            GameSettings.shared.smallerEngineHeaps = on
        }

        addInfoNote(AppLanguage.tr(
            ar: "جهازك: \(s.tier.model) · RAM: \(s.tier.physicalMemoryMB / 1024) GB · حد التطبيق: \(s.tier.memoryLimitMB) MB · الموصى به: \(s.tier.recommended.title)",
            en: "Device: \(s.tier.model) · RAM: \(s.tier.physicalMemoryMB / 1024) GB · App Limit: \(s.tier.memoryLimitMB) MB · Recommended: \(s.tier.recommended.title)"
        ))
    }

    private func buildLanguageTab() {
        addSectionHeader(AppLanguage.tr(ar: "اختر لغة التطبيق واللعبة (تتغير فوراً)", en: "Select App & Game Language"))
        let all = AppLanguage.allCases
        let cur = AppLanguage.current
        for start in stride(from: 0, to: all.count, by: 3) {
            let slice = Array(all[start..<min(start + 3, all.count)])
            contentStack.addArrangedSubview(makePillGrid(slice.map { lang in
                let label = lang == cur ? "✓ \(lang.name)" : lang.name
                return (label, lang == cur, { [weak self] in
                    AppLanguage.select(lang)
                    self?.refreshAllUI()
                })
            }))
        }
    }

    private func buildModsRadioTab() {
        let modsCount = ModInstaller.installed().filter(\.enabled).count
        let songsCount = SelfRadio.files().count

        addSectionHeader(AppLanguage.tr(ar: "المودات والإضافات المنفصلة", en: "Standalone Mods & Add-ons"))
        addActionCard(
            title: AppLanguage.tr(ar: "إدارة المودات (مثبّت: \(modsCount))", en: "Mods Manager (\(modsCount) active)"),
            subtitle: AppLanguage.tr(ar: "تثبيت وتفعيل سيارات RP، حزم .oiv، وسكربتات .asi بدون لمس اللعبة الأصلية", en: "Install car packs, .oiv packages, and .asi scripts safely"),
            symbol: "shippingbox.fill",
            highlighted: true
        ) { [weak self] in self?.pushSubpage(ModsViewController(), animated: true) }

        addSectionHeader(AppLanguage.tr(ar: "محطة الراديو الخاصة (Self Radio)", en: "Self Radio Music Station"))
        addActionCard(
            title: AppLanguage.tr(ar: "أغانيك الخاصة داخل سيارات اللعبة (\(songsCount) أغنية)", en: "Self Radio (\(songsCount) songs)"),
            subtitle: AppLanguage.tr(ar: "أضف أغانيك MP3/M4A واستمع لها داخل السيارات في لوس سانتوس", en: "Play your own music inside vehicles in Los Santos"),
            symbol: "radio.fill"
        ) { [weak self] in self?.pushSubpage(SelfRadioViewController(), animated: true) }
    }

    private func buildFilesOrCheatsTab() {
        if engineRunning {
            addSectionHeader(AppLanguage.tr(ar: "قائمة الغش VIP المجانية", en: "Free VIP Cheats"))
            addActionCard(
                title: AppLanguage.tr(ar: "فتح قائمة الغش وتنزيل السيارات والفلوس", en: "Open Cheats, Vehicles & Money"),
                subtitle: AppLanguage.tr(ar: "دم لا نهائي، إزالة الشرطة، كل سيارات اللعبة + DLC، الطقس والوقت", en: "God mode, Never wanted, all DLC vehicles, weather & cash"),
                symbol: "crown.fill",
                highlighted: true
            ) { [weak self] in
                self?.openAdvancedPage(title: AppLanguage.choose("Cheats"), sections: [.cheats], animated: true)
            }
        } else {
            addSectionHeader(AppLanguage.tr(ar: "ملفات اللعبة (GTAV_IOS)", en: "Game Files"))
            let status = GameFolder.isChosen
                ? AppLanguage.tr(ar: "متصل بالمجلد: \(GameFolder.name) ✓", en: "Loaded folder: \(GameFolder.name) ✓")
                : AppLanguage.tr(ar: "لم يتم اختيار مجلد GTAV_IOS بعد", en: "No game folder chosen yet")
            addInfoNote(status)
            addActionCard(
                title: AppLanguage.tr(ar: "إدارة وفحص ملفات اللعبة وتحميلها", en: "Manage & Verify Game Files"),
                subtitle: AppLanguage.tr(ar: "اختيار مجلد GTAV_IOS أو فحص سلامة الملفات أو استيراد حفظ القصة", en: "Pick GTAV_IOS folder, verify files, or import a Story save"),
                symbol: "folder.badge.gearshape",
                highlighted: true
            ) { [weak self] in
                self?.openAdvancedPage(title: AppLanguage.choose("Game files"), sections: [.files, .mode], animated: true)
            }
        }
    }

    private func buildDeviceTab() {
        let tier = GameSettings.shared.tier
        addSectionHeader(AppLanguage.tr(ar: "معلومات الجهاز والتطبيق", en: "Device & App Info"))
        addInfoNote("\(Theme.appName) \(Theme.appVersion)\n\(tier.displaySummary)\n\(tier.increasedMemoryStatus)\n" + AppLanguage.tr(ar: "التوافق: من iPhone 8 فما فوق ومن iPad 9 فما فوق (iOS 16+)", en: "Supported: iPhone 8+ & iPad 9th Gen+ (iOS 16+)"))

        addActionCard(
            title: AppLanguage.tr(ar: "السجلات والذاكرة المتقدمة (This Device)", en: "Logs, Memory Cap & Diagnostics"),
            subtitle: AppLanguage.tr(ar: "مشاركة سجل التشغيل أو ضبط حد الذاكرة والخيارات التجريبية", en: "Share logs, set memory cap & experimental switches"),
            symbol: "doc.text.magnifyingglass"
        ) { [weak self] in
            self?.openAdvancedPage(title: AppLanguage.choose("This device"), sections: [.device], animated: true)
        }
    }

    // MARK: - Subpage Navigation

    private func pushSubpage(_ vc: UIViewController, animated: Bool) {
        navigationController?.setNavigationBarHidden(false, animated: animated)
        navigationController?.pushViewController(vc, animated: animated)
    }

    private func openAdvancedPage(title: String, sections: Set<SettingsViewController.Section>, animated: Bool) {
        let page = SettingsViewController(engineRunning: engineRunning, runningMode: runningMode, title: title, sections: sections)
        page.resolutionChanged = resolutionChanged
        page.controlsChanged = controlsChanged
        page.editLayout = editLayout
        page.targetingChanged = targetingChanged
        page.gameModeChanged = gameModeChanged
        page.cheatSelected = cheatSelected
        page.moneyEntered = moneyEntered
        page.nativeCheatSelected = nativeCheatSelected
        page.vehicleSelected = vehicleSelected
        pushSubpage(page, animated: animated)
    }

    // MARK: - Modern Glass UI Builders

    private func addSectionHeader(_ text: String) {
        let lbl = UILabel()
        lbl.text = text
        lbl.font = Theme.body(11.5, .bold)
        lbl.textColor = Theme.secondaryText
        lbl.textAlignment = AppLanguage.isArabic ? .right : .left
        contentStack.addArrangedSubview(lbl)
    }

    private func addInfoNote(_ text: String) {
        let box = UIView()
        box.backgroundColor = UIColor(white: 1, alpha: 0.06)
        box.layer.cornerRadius = 12
        box.layer.borderWidth = 1
        box.layer.borderColor = UIColor(white: 1, alpha: 0.08).cgColor

        let lbl = UILabel()
        lbl.text = text
        lbl.font = Theme.body(11.5, .medium)
        lbl.textColor = UIColor(white: 1, alpha: 0.82)
        lbl.textAlignment = AppLanguage.isArabic ? .right : .left
        lbl.numberOfLines = 0
        lbl.translatesAutoresizingMaskIntoConstraints = false
        box.addSubview(lbl)
        NSLayoutConstraint.activate([
            lbl.topAnchor.constraint(equalTo: box.topAnchor, constant: 9),
            lbl.bottomAnchor.constraint(equalTo: box.bottomAnchor, constant: -9),
            lbl.leadingAnchor.constraint(equalTo: box.leadingAnchor, constant: 12),
            lbl.trailingAnchor.constraint(equalTo: box.trailingAnchor, constant: -12),
        ])
        contentStack.addArrangedSubview(box)
    }

    private func makePillGrid(_ items: [(String, Bool, () -> Void)]) -> UIStackView {
        let stack = UIStackView()
        stack.axis = .horizontal
        stack.spacing = 7
        stack.distribution = .fillEqually
        for item in items {
            var cfg = UIButton.Configuration.filled()
            cfg.title = item.0
            cfg.cornerStyle = .medium
            cfg.baseBackgroundColor = item.1 ? .white : UIColor(white: 1, alpha: 0.09)
            cfg.baseForegroundColor = item.1 ? .black : .white
            cfg.background.strokeColor = item.1 ? .white : UIColor(white: 1, alpha: 0.14)
            cfg.background.strokeWidth = 1
            cfg.contentInsets = NSDirectionalEdgeInsets(top: Theme.isCompactPhone ? 8 : 10, leading: 6, bottom: Theme.isCompactPhone ? 8 : 10, trailing: 6)
            cfg.titleTextAttributesTransformer = UIConfigurationTextAttributesTransformer { a in
                var a = a; a.font = Theme.body(11.5, .bold); return a
            }
            let b = UIButton(configuration: cfg, primaryAction: UIAction { _ in item.2() })
            b.titleLabel?.adjustsFontSizeToFitWidth = true
            b.titleLabel?.minimumScaleFactor = 0.72
            stack.addArrangedSubview(b)
        }
        return stack
    }

    private func makePrimaryTile(_ title: String, symbol: String, primary: Bool, action: @escaping () -> Void) -> UIButton {
        var cfg = UIButton.Configuration.filled()
        cfg.title = title
        cfg.image = UIImage(systemName: symbol, withConfiguration: UIImage.SymbolConfiguration(pointSize: 13, weight: .bold))
        cfg.imagePadding = 7
        cfg.cornerStyle = .large
        cfg.baseBackgroundColor = primary ? .white : Theme.rpPurple.withAlphaComponent(0.32)
        cfg.baseForegroundColor = primary ? .black : .white
        cfg.background.strokeColor = primary ? .white : Theme.rpPurple.withAlphaComponent(0.65)
        cfg.background.strokeWidth = 1
        cfg.contentInsets = NSDirectionalEdgeInsets(top: 11, leading: 10, bottom: 11, trailing: 10)
        cfg.titleTextAttributesTransformer = UIConfigurationTextAttributesTransformer { a in
            var a = a; a.font = Theme.body(12.5, .bold); return a
        }
        let b = UIButton(configuration: cfg, primaryAction: UIAction { _ in action() })
        b.titleLabel?.adjustsFontSizeToFitWidth = true
        b.titleLabel?.minimumScaleFactor = 0.75
        return b
    }

    private func addToggleCard(title: String, subtitle: String, isOn: Bool, changed: @escaping (Bool) -> Void) {
        let card = UIView()
        card.backgroundColor = UIColor(white: 1, alpha: 0.075)
        card.layer.cornerRadius = 13
        card.layer.borderWidth = 1
        card.layer.borderColor = UIColor(white: 1, alpha: 0.09).cgColor

        let tLbl = UILabel()
        tLbl.text = title
        tLbl.font = Theme.body(13.5, .bold)
        tLbl.textColor = .white
        tLbl.textAlignment = AppLanguage.isArabic ? .right : .left

        let sLbl = UILabel()
        sLbl.text = subtitle
        sLbl.font = Theme.body(10.5, .regular)
        sLbl.textColor = Theme.secondaryText
        sLbl.textAlignment = AppLanguage.isArabic ? .right : .left
        sLbl.numberOfLines = 2

        let textStack = UIStackView(arrangedSubviews: [tLbl, sLbl])
        textStack.axis = .vertical
        textStack.spacing = 2

        let sw = UISwitch()
        sw.isOn = isOn
        sw.onTintColor = Theme.vipEmerald
        sw.addAction(UIAction { [weak sw] _ in changed(sw?.isOn ?? false) }, for: .valueChanged)

        let row = UIStackView(arrangedSubviews: AppLanguage.isArabic ? [sw, textStack] : [textStack, sw])
        row.axis = .horizontal
        row.spacing = 12
        row.alignment = .center
        row.translatesAutoresizingMaskIntoConstraints = false
        card.addSubview(row)
        NSLayoutConstraint.activate([
            row.topAnchor.constraint(equalTo: card.topAnchor, constant: 9),
            row.bottomAnchor.constraint(equalTo: card.bottomAnchor, constant: -9),
            row.leadingAnchor.constraint(equalTo: card.leadingAnchor, constant: 12),
            row.trailingAnchor.constraint(equalTo: card.trailingAnchor, constant: -12),
        ])
        contentStack.addArrangedSubview(card)
    }

    private func addSliderCard(title: String, value: Float, min: Float, max: Float, changed: @escaping (Float) -> Void) {
        let card = UIView()
        card.backgroundColor = UIColor(white: 1, alpha: 0.075)
        card.layer.cornerRadius = 13
        card.layer.borderWidth = 1
        card.layer.borderColor = UIColor(white: 1, alpha: 0.09).cgColor

        let tLbl = UILabel()
        tLbl.text = title
        tLbl.font = Theme.body(13, .bold)
        tLbl.textColor = .white

        let pctLbl = UILabel()
        pctLbl.text = "\(Int((value * 100).rounded()))%"
        pctLbl.font = .monospacedDigitSystemFont(ofSize: 12, weight: .bold)
        pctLbl.textColor = Theme.vipEmerald

        let topRow = UIStackView(arrangedSubviews: AppLanguage.isArabic ? [pctLbl, tLbl] : [tLbl, pctLbl])
        topRow.axis = .horizontal
        topRow.distribution = .equalSpacing

        let slider = UISlider()
        slider.minimumValue = min
        slider.maximumValue = max
        slider.value = value
        slider.minimumTrackTintColor = .white
        slider.addAction(UIAction { [weak slider, weak pctLbl] _ in
            guard let slider else { return }
            pctLbl?.text = "\(Int((slider.value * 100).rounded()))%"
            changed(slider.value)
        }, for: .valueChanged)

        let col = UIStackView(arrangedSubviews: [topRow, slider])
        col.axis = .vertical
        col.spacing = 4
        col.translatesAutoresizingMaskIntoConstraints = false
        card.addSubview(col)
        NSLayoutConstraint.activate([
            col.topAnchor.constraint(equalTo: card.topAnchor, constant: 9),
            col.bottomAnchor.constraint(equalTo: card.bottomAnchor, constant: -9),
            col.leadingAnchor.constraint(equalTo: card.leadingAnchor, constant: 12),
            col.trailingAnchor.constraint(equalTo: card.trailingAnchor, constant: -12),
        ])
        contentStack.addArrangedSubview(card)
    }

    private func addActionCard(title: String, subtitle: String, symbol: String, highlighted: Bool = false, action: @escaping () -> Void) {
        let card = UIControl()
        card.backgroundColor = highlighted ? .white : UIColor(white: 1, alpha: 0.075)
        card.layer.cornerRadius = 13
        card.layer.borderWidth = 1
        card.layer.borderColor = (highlighted ? UIColor.white : UIColor(white: 1, alpha: 0.10)).cgColor

        let icon = UIImageView(image: UIImage(systemName: symbol, withConfiguration: UIImage.SymbolConfiguration(pointSize: 16, weight: .bold)))
        icon.tintColor = highlighted ? .black : .white
        icon.contentMode = .scaleAspectFit
        icon.widthAnchor.constraint(equalToConstant: 24).isActive = true

        let tLbl = UILabel()
        tLbl.text = title
        tLbl.font = Theme.body(13, .bold)
        tLbl.textColor = highlighted ? .black : .white
        tLbl.textAlignment = AppLanguage.isArabic ? .right : .left

        let sLbl = UILabel()
        sLbl.text = subtitle
        sLbl.font = Theme.body(10.5, .regular)
        sLbl.textColor = highlighted ? UIColor.black.withAlphaComponent(0.7) : Theme.secondaryText
        sLbl.textAlignment = AppLanguage.isArabic ? .right : .left
        sLbl.numberOfLines = 2

        let textStack = UIStackView(arrangedSubviews: [tLbl, sLbl])
        textStack.axis = .vertical
        textStack.spacing = 2
        textStack.isUserInteractionEnabled = false

        let row = UIStackView(arrangedSubviews: AppLanguage.isArabic ? [textStack, icon] : [icon, textStack])
        row.axis = .horizontal
        row.spacing = 10
        row.alignment = .center
        row.isUserInteractionEnabled = false
        row.translatesAutoresizingMaskIntoConstraints = false
        card.addSubview(row)
        NSLayoutConstraint.activate([
            row.topAnchor.constraint(equalTo: card.topAnchor, constant: 10),
            row.bottomAnchor.constraint(equalTo: card.bottomAnchor, constant: -10),
            row.leadingAnchor.constraint(equalTo: card.leadingAnchor, constant: 12),
            row.trailingAnchor.constraint(equalTo: card.trailingAnchor, constant: -12),
        ])
        card.addAction(UIAction { _ in action() }, for: .touchUpInside)
        contentStack.addArrangedSubview(card)
    }
}
