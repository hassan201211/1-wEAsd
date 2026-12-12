import UIKit

/// Official Full Free VIP Cheat / Mod Menu triggered directly by tapping the in-game Minimap
/// (or from the RP quick bar). 100% free with every VIP option unlocked, bilingual AR/EN,
/// and responsive across iPhone and iPad.
final class FreeVIPCheatMenuViewController: UIViewController {
    enum Tab: Int, CaseIterable {
        case player = 0
        case vehicles = 1
        case weapons = 2
        case weather = 3
        case vipFree = 4

        var title: String {
            switch self {
            case .player: return AppLanguage.tr(ar: "اللاعب", en: "Player")
            case .vehicles: return AppLanguage.tr(ar: "السيارات", en: "Vehicles")
            case .weapons: return AppLanguage.tr(ar: "الأسلحة", en: "Weapons")
            case .weather: return AppLanguage.tr(ar: "الواقعية والطقس", en: "Realism & Weather")
            case .vipFree: return AppLanguage.tr(ar: "VIP مجاني", en: "Free VIP")
            }
        }

        var symbol: String {
            switch self {
            case .player: return "person.fill"
            case .vehicles: return "car.fill"
            case .weapons: return "scope"
            case .weather: return "cloud.sun.rain.fill"
            case .vipFree: return "crown.fill"
            }
        }
    }

    var onStoryCheat: ((StoryCheat) -> Void)?
    var onNativeCheat: ((NativeCheatAction) -> Void)?
    var onSpawnModelHash: ((UInt32, String, Bool) -> Void)?
    var onOpenFullVehicleCatalog: (() -> Void)?
    var onSetMoney: ((Int32) -> Void)?
    var onOpenFullMap: (() -> Void)?
    var onOpenSettings: (() -> Void)?
    var onDismiss: (() -> Void)?

    private let dimView = UIView()
    private let panel = UIVisualEffectView(effect: UIBlurEffect(style: .systemChromeMaterialDark))
    private let sidebarStack = UIStackView()
    private var tabButtons: [UIButton] = []
    private let contentScroll = UIScrollView()
    private let contentStack = UIStackView()
    private let statusBanner = UILabel()
    private var selectedTab: Tab = .player

    override var prefersStatusBarHidden: Bool { true }
    override var supportedInterfaceOrientations: UIInterfaceOrientationMask { .landscape }

    init() {
        super.init(nibName: nil, bundle: nil)
        modalPresentationStyle = .overFullScreen
        modalTransitionStyle = .crossDissolve
        overrideUserInterfaceStyle = .dark
    }
    required init?(coder: NSCoder) { fatalError("init(coder:) is not used") }

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .clear
        setupLayout()
        selectTab(.player)
    }

    private func setupLayout() {
        dimView.backgroundColor = UIColor.black.withAlphaComponent(0.58)
        dimView.translatesAutoresizingMaskIntoConstraints = false
        let tapOutside = UITapGestureRecognizer(target: self, action: #selector(closeMenu))
        dimView.addGestureRecognizer(tapOutside)
        view.addSubview(dimView)

        panel.layer.cornerRadius = Theme.isPad ? 24 : 20
        panel.layer.cornerCurve = .continuous
        panel.clipsToBounds = true
        panel.layer.borderWidth = 1
        panel.layer.borderColor = UIColor(white: 1, alpha: 0.16).cgColor
        panel.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(panel)

        let root = panel.contentView
        root.backgroundColor = Theme.night.withAlphaComponent(0.72)

        // Header bar
        let header = UIView()
        header.translatesAutoresizingMaskIntoConstraints = false
        root.addSubview(header)

        let titleLbl = UILabel()
        titleLbl.text = AppLanguage.tr(ar: "قائمة الغش الكاملة", en: "MOD MENU")
        titleLbl.font = Theme.display(18, .heavy)
        titleLbl.textColor = .white

        let vipBadge = UILabel()
        vipBadge.text = AppLanguage.tr(ar: "  VIP مجاني 100%  ", en: "  100% FREE VIP  ")
        vipBadge.font = Theme.body(11, .bold)
        vipBadge.textColor = .black
        vipBadge.backgroundColor = Theme.vipEmerald
        vipBadge.layer.cornerRadius = 9
        vipBadge.clipsToBounds = true

        let titleRow = UIStackView(arrangedSubviews: [titleLbl, vipBadge])
        titleRow.axis = .horizontal
        titleRow.spacing = 10
        titleRow.alignment = .center
        titleRow.translatesAutoresizingMaskIntoConstraints = false
        header.addSubview(titleRow)

        let mapBtn = makeHeaderPill(title: AppLanguage.tr(ar: "الخريطة الكاملة", en: "Full Map"), symbol: "map.fill") { [weak self] in
            self?.closeAndRun { self?.onOpenFullMap?() }
        }
        let settingsBtn = makeHeaderPill(title: AppLanguage.tr(ar: "الإعدادات", en: "Settings"), symbol: "gearshape.fill") { [weak self] in
            self?.closeAndRun { self?.onOpenSettings?() }
        }
        let closeBtn = UIButton(type: .system)
        closeBtn.setImage(UIImage(systemName: "xmark", withConfiguration: UIImage.SymbolConfiguration(pointSize: 13, weight: .bold)), for: .normal)
        closeBtn.tintColor = .white
        closeBtn.backgroundColor = UIColor(white: 1, alpha: 0.14)
        closeBtn.layer.cornerRadius = 15
        closeBtn.translatesAutoresizingMaskIntoConstraints = false
        closeBtn.addAction(UIAction { [weak self] _ in self?.closeMenu() }, for: .touchUpInside)

        let headerActions = UIStackView(arrangedSubviews: [mapBtn, settingsBtn, closeBtn])
        headerActions.axis = .horizontal
        headerActions.spacing = 8
        headerActions.alignment = .center
        headerActions.translatesAutoresizingMaskIntoConstraints = false
        header.addSubview(headerActions)

        let dividerH = UIView()
        dividerH.backgroundColor = UIColor(white: 1, alpha: 0.10)
        dividerH.translatesAutoresizingMaskIntoConstraints = false
        root.addSubview(dividerH)

        // Status feedback banner
        statusBanner.font = Theme.body(12, .semibold)
        statusBanner.textColor = Theme.vipEmerald
        statusBanner.textAlignment = .center
        statusBanner.backgroundColor = Theme.vipEmerald.withAlphaComponent(0.12)
        statusBanner.layer.cornerRadius = 8
        statusBanner.clipsToBounds = true
        statusBanner.isHidden = true
        statusBanner.translatesAutoresizingMaskIntoConstraints = false
        root.addSubview(statusBanner)

        // Left sidebar tabs
        sidebarStack.axis = .vertical
        sidebarStack.spacing = 6
        sidebarStack.translatesAutoresizingMaskIntoConstraints = false
        root.addSubview(sidebarStack)

        for tab in Tab.allCases {
            var cfg = UIButton.Configuration.filled()
            cfg.title = tab.title
            cfg.image = UIImage(systemName: tab.symbol, withConfiguration: UIImage.SymbolConfiguration(pointSize: 13, weight: .semibold))
            cfg.imagePadding = 8
            cfg.cornerStyle = .medium
            cfg.contentInsets = NSDirectionalEdgeInsets(top: 10, leading: 12, bottom: 10, trailing: 12)
            cfg.titleTextAttributesTransformer = UIConfigurationTextAttributesTransformer { a in
                var a = a; a.font = Theme.body(13, .bold); return a
            }
            let btn = UIButton(configuration: cfg)
            btn.contentHorizontalAlignment = AppLanguage.isArabic ? .right : .left
            btn.addAction(UIAction { [weak self] _ in self?.selectTab(tab) }, for: .touchUpInside)
            tabButtons.append(btn)
            sidebarStack.addArrangedSubview(btn)
        }

        let dividerV = UIView()
        dividerV.backgroundColor = UIColor(white: 1, alpha: 0.10)
        dividerV.translatesAutoresizingMaskIntoConstraints = false
        root.addSubview(dividerV)

        // Right scrollable content
        contentScroll.showsVerticalScrollIndicator = true
        contentScroll.alwaysBounceVertical = true
        contentScroll.translatesAutoresizingMaskIntoConstraints = false
        root.addSubview(contentScroll)

        contentStack.axis = .vertical
        contentStack.spacing = 9
        contentStack.translatesAutoresizingMaskIntoConstraints = false
        contentScroll.addSubview(contentStack)

        let sidebarW: CGFloat = Theme.isPad ? 210 : (Theme.isCompactPhone ? 134 : 158)
        let safe = view.safeAreaLayoutGuide
        NSLayoutConstraint.activate([
            dimView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            dimView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            dimView.topAnchor.constraint(equalTo: view.topAnchor),
            dimView.bottomAnchor.constraint(equalTo: view.bottomAnchor),

            panel.centerXAnchor.constraint(equalTo: safe.centerXAnchor),
            panel.centerYAnchor.constraint(equalTo: safe.centerYAnchor),
            panel.widthAnchor.constraint(equalTo: safe.widthAnchor, multiplier: Theme.isPad ? 0.78 : (Theme.isCompactPhone ? 0.95 : 0.90)),
            panel.heightAnchor.constraint(equalTo: safe.heightAnchor, multiplier: Theme.isPad ? 0.80 : (Theme.isCompactPhone ? 0.92 : 0.88)),

            header.topAnchor.constraint(equalTo: root.topAnchor),
            header.leadingAnchor.constraint(equalTo: root.leadingAnchor, constant: 16),
            header.trailingAnchor.constraint(equalTo: root.trailingAnchor, constant: -14),
            header.heightAnchor.constraint(equalToConstant: 52),

            titleRow.leadingAnchor.constraint(equalTo: header.leadingAnchor),
            titleRow.centerYAnchor.constraint(equalTo: header.centerYAnchor),
            vipBadge.heightAnchor.constraint(equalToConstant: 20),

            headerActions.trailingAnchor.constraint(equalTo: header.trailingAnchor),
            headerActions.centerYAnchor.constraint(equalTo: header.centerYAnchor),
            closeBtn.widthAnchor.constraint(equalToConstant: 30),
            closeBtn.heightAnchor.constraint(equalToConstant: 30),

            dividerH.topAnchor.constraint(equalTo: header.bottomAnchor),
            dividerH.leadingAnchor.constraint(equalTo: root.leadingAnchor),
            dividerH.trailingAnchor.constraint(equalTo: root.trailingAnchor),
            dividerH.heightAnchor.constraint(equalToConstant: 1),

            sidebarStack.topAnchor.constraint(equalTo: dividerH.bottomAnchor, constant: 12),
            sidebarStack.leadingAnchor.constraint(equalTo: root.leadingAnchor, constant: 12),
            sidebarStack.widthAnchor.constraint(equalToConstant: sidebarW),

            dividerV.topAnchor.constraint(equalTo: dividerH.bottomAnchor),
            dividerV.bottomAnchor.constraint(equalTo: root.bottomAnchor),
            dividerV.leadingAnchor.constraint(equalTo: sidebarStack.trailingAnchor, constant: 12),
            dividerV.widthAnchor.constraint(equalToConstant: 1),

            statusBanner.topAnchor.constraint(equalTo: dividerH.bottomAnchor, constant: 8),
            statusBanner.leadingAnchor.constraint(equalTo: dividerV.trailingAnchor, constant: 14),
            statusBanner.trailingAnchor.constraint(equalTo: root.trailingAnchor, constant: -14),
            statusBanner.heightAnchor.constraint(equalToConstant: 26),

            contentScroll.topAnchor.constraint(equalTo: dividerH.bottomAnchor, constant: 12),
            contentScroll.leadingAnchor.constraint(equalTo: dividerV.trailingAnchor, constant: 14),
            contentScroll.trailingAnchor.constraint(equalTo: root.trailingAnchor, constant: -14),
            contentScroll.bottomAnchor.constraint(equalTo: root.bottomAnchor, constant: -12),

            contentStack.topAnchor.constraint(equalTo: contentScroll.contentLayoutGuide.topAnchor),
            contentStack.bottomAnchor.constraint(equalTo: contentScroll.contentLayoutGuide.bottomAnchor),
            contentStack.leadingAnchor.constraint(equalTo: contentScroll.contentLayoutGuide.leadingAnchor),
            contentStack.trailingAnchor.constraint(equalTo: contentScroll.contentLayoutGuide.trailingAnchor),
            contentStack.widthAnchor.constraint(equalTo: contentScroll.frameLayoutGuide.widthAnchor),
        ])
    }

    private func makeHeaderPill(title: String, symbol: String, action: @escaping () -> Void) -> UIButton {
        var cfg = UIButton.Configuration.filled()
        cfg.title = title
        cfg.image = UIImage(systemName: symbol, withConfiguration: UIImage.SymbolConfiguration(pointSize: 11, weight: .semibold))
        cfg.imagePadding = 5
        cfg.cornerStyle = .capsule
        cfg.baseBackgroundColor = UIColor(white: 1, alpha: 0.12)
        cfg.baseForegroundColor = .white
        cfg.contentInsets = NSDirectionalEdgeInsets(top: 6, leading: 11, bottom: 6, trailing: 11)
        cfg.titleTextAttributesTransformer = UIConfigurationTextAttributesTransformer { a in
            var a = a; a.font = Theme.body(11.5, .semibold); return a
        }
        return UIButton(configuration: cfg, primaryAction: UIAction { _ in action() })
    }

    private func selectTab(_ tab: Tab) {
        selectedTab = tab
        for (i, btn) in tabButtons.enumerated() {
            let active = (i == tab.rawValue)
            btn.configuration?.baseBackgroundColor = active ? .white : UIColor(white: 1, alpha: 0.06)
            btn.configuration?.baseForegroundColor = active ? .black : UIColor(white: 1, alpha: 0.85)
        }
        rebuildContent()
        contentScroll.setContentOffset(.zero, animated: false)
    }

    private func rebuildContent() {
        contentStack.arrangedSubviews.forEach { $0.removeFromSuperview() }
        switch selectedTab {
        case .player: buildPlayerTab()
        case .vehicles: buildVehiclesTab()
        case .weapons: buildWeaponsTab()
        case .weather: buildWeatherTab()
        case .vipFree: buildVIPFreeTab()
        }
    }

    private func buildPlayerTab() {
        addSectionTitle(AppLanguage.tr(ar: "تفعيلات دائمة (تبقى شغالة)", en: "Persistent Toggles"))
        addToggleRow(
            title: AppLanguage.tr(ar: "دم لا نهائي (God Mode)", en: "God Mode (Invincible)"),
            subtitle: AppLanguage.tr(ar: "لا تتضرر من الرصاص أو الانفجارات أو السقوط", en: "Complete immunity until turned off"),
            isOn: PGCheatEnabled(PGCheatGodMode)
        ) { [weak self] on in
            _ = PGSetPersistentCheatEnabled(PGCheatGodMode, on)
            self?.flashStatus(AppLanguage.tr(ar: on ? "تم تفعيل الدم اللانهائي ✓" : "تم إيقاف الدم اللانهائي", en: on ? "God Mode ON ✓" : "God Mode OFF"))
        }
        addToggleRow(
            title: AppLanguage.tr(ar: "إزالة نجوم الشرطة نهائياً", en: "Never Wanted"),
            subtitle: AppLanguage.tr(ar: "الشرطة ما تلاحقك نهائياً مهما سويت", en: "Clears and blocks all wanted stars"),
            isOn: PGCheatEnabled(PGCheatNeverWanted)
        ) { [weak self] on in
            _ = PGSetPersistentCheatEnabled(PGCheatNeverWanted, on)
            self?.flashStatus(AppLanguage.tr(ar: on ? "تم إلغاء ملاحقة الشرطة ✓" : "تم إعادة الشرطة للوضع الطبيعي", en: on ? "Never Wanted ON ✓" : "Never Wanted OFF"))
        }

        addSectionTitle(AppLanguage.tr(ar: "قدرات اللاعب الفورية", en: "Instant Player Cheats"))
        for cheat in StoryCheats.all where cheat.category == .player {
            addActionRow(title: cheat.localizedTitle, subtitle: cheat.localizedDetail, symbol: cheat.symbol) { [weak self] in
                self?.closeAndRun { self?.onStoryCheat?(cheat) }
            }
        }
    }

    private func buildVehiclesTab() {
        addSectionTitle(AppLanguage.tr(ar: "إدارة السيارة الحالية", en: "Current Vehicle"))
        let repairRow = makeHorizontalButtons([
            (AppLanguage.tr(ar: "تصليح وتلميع فوري", en: "Repair Vehicle"), "wrench.and.screwdriver.fill", true, { [weak self] in
                self?.closeAndRun { self?.onNativeCheat?(NativeCheatAction(title: "Repair vehicle", command: PGCheatRepairVehicle)) }
            }),
            (AppLanguage.tr(ar: "غسيل السيارة", en: "Clean Vehicle"), "drop.fill", false, { [weak self] in
                self?.closeAndRun { self?.onNativeCheat?(NativeCheatAction(title: "Clean vehicle", command: PGCheatCleanVehicle)) }
            })
        ])
        contentStack.addArrangedSubview(repairRow)

        addActionRow(
            title: AppLanguage.tr(ar: "كل سيارات اللعبة + DLC (بحث كامل)", en: "All Game & DLC Vehicles (Full Catalog)"),
            subtitle: AppLanguage.tr(ar: "افتح القائمة الكاملة لأكثر من 400 مركبة بالبحث المباشر", en: "Search and spawn any vehicle installed in your GTA V"),
            symbol: "magnifyingglass.circle.fill",
            highlighted: true
        ) { [weak self] in
            self?.closeAndRun { self?.onOpenFullVehicleCatalog?() }
        }

        addSectionTitle(AppLanguage.tr(ar: "تنزيل فوري لسيارات VIP مجاناً", en: "1-Tap VIP Instant Vehicle Spawns"))
        let quickVehicles: [FiveMVehicle] = [
            FiveMVehicle.catalog[0], FiveMVehicle.catalog[1], FiveMVehicle.catalog[2],
            FiveMVehicle.catalog[6], FiveMVehicle.catalog[7], FiveMVehicle.catalog[11],
            FiveMVehicle.catalog[12], FiveMVehicle.catalog[16], FiveMVehicle.catalog[19],
            FiveMVehicle.catalog[22], FiveMVehicle.catalog[23], FiveMVehicle.catalog[24]
        ]
        for v in quickVehicles {
            addActionRow(
                title: v.name,
                subtitle: "\(v.category.title) · \(v.model)",
                symbol: v.category == .aircraft ? "airplane" : v.category == .bike ? "bicycle" : "car.fill"
            ) { [weak self] in
                self?.closeAndRun { self?.onSpawnModelHash?(v.hash, v.name, true) }
            }
        }
    }

    private func buildWeaponsTab() {
        addSectionTitle(AppLanguage.tr(ar: "الأسلحة والقتال (مجاني بالكامل)", en: "Weapons & Combat (Free)"))
        for cheat in StoryCheats.all where cheat.category == .weapons || cheat.title == "Explosive ammo" || cheat.title == "Explosive melee" {
            addActionRow(title: cheat.localizedTitle, subtitle: cheat.localizedDetail, symbol: cheat.symbol, highlighted: cheat.title == "Weapons and ammo") { [weak self] in
                self?.closeAndRun { self?.onStoryCheat?(cheat) }
            }
        }
    }

    private func buildWeatherTab() {
        addSectionTitle(AppLanguage.tr(ar: "أوضاع الواقعية الفورية (1-Tap Realism)", en: "1-Tap Realism Presets"))
        let realismPresets: [(String, String, Int32, Int32, String)] = [
            (AppLanguage.tr(ar: "غروب ذهبي سينمائي (18:00)", en: "Cinematic Golden Sunset (18:00)"),
             AppLanguage.tr(ar: "إضاءة دافئة واقعية وظلال طويلة", en: "Warm realistic sunset lighting"), 18, 1, "sun.horizon.fill"),
            (AppLanguage.tr(ar: "ليل ممطر واقعي · انعكاسات (22:00)", en: "Realistic Rainy Night (22:00)"),
             AppLanguage.tr(ar: "شوارع مبللة تعكس أضواء المدينة والسيارات", en: "Wet asphalt with bright city reflections"), 22, 4, "cloud.rain.fill"),
            (AppLanguage.tr(ar: "نهار فائق الوضوح (12:00)", en: "Ultra Crisp Midday (12:00)"),
             AppLanguage.tr(ar: "سماء صافية وألوان طبيعية حادة", en: "Clear sky with sharp natural colors"), 12, 0, "sun.max.fill"),
            (AppLanguage.tr(ar: "عاصفة رعدية درامية (23:00)", en: "Dramatic Thunderstorm (23:00)"),
             AppLanguage.tr(ar: "برق وأمطار غزيرة وأجواء سينمائية", en: "Lightning and heavy rain atmosphere"), 23, 5, "cloud.bolt.rain.fill"),
        ]
        for p in realismPresets {
            addActionRow(title: p.0, subtitle: p.1, symbol: p.4, highlighted: p.2 == 18) { [weak self] in
                self?.closeAndRun {
                    self?.onNativeCheat?(NativeCheatAction(title: p.0, command: PGCheatSetWeather, value: p.3))
                    DispatchQueue.main.asyncAfter(deadline: .now() + 1.1) {
                        _ = PGQueueCheat(PGCheatSetTime, p.2)
                    }
                }
            }
        }

        addSectionTitle(AppLanguage.tr(ar: "تغيير الوقت فوراً", en: "Set Time of Day"))
        let times: [(String, Int32)] = [
            (AppLanguage.tr(ar: "فجر 06:00", en: "06:00"), 6),
            (AppLanguage.tr(ar: "ظهر 12:00", en: "12:00"), 12),
            (AppLanguage.tr(ar: "غروب 18:00", en: "18:00"), 18),
            (AppLanguage.tr(ar: "ليل 22:00", en: "22:00"), 22),
            (AppLanguage.tr(ar: "منتصف الليل", en: "00:00"), 0),
        ]
        contentStack.addArrangedSubview(makeChipRow(times.map { t in
            (t.0, { [weak self] in self?.closeAndRun { self?.onNativeCheat?(NativeCheatAction(title: t.0, command: PGCheatSetTime, value: t.1)) } })
        }))

        addSectionTitle(AppLanguage.tr(ar: "تغيير الطقس", en: "Set Weather"))
        let weathers: [(String, PGCheatCommand, Int32)] = [
            (AppLanguage.tr(ar: "صافي", en: "Clear"), PGCheatSetWeather, 0),
            (AppLanguage.tr(ar: "مشمس", en: "Sunny"), PGCheatSetWeather, 1),
            (AppLanguage.tr(ar: "غائم", en: "Cloudy"), PGCheatSetWeather, 2),
            (AppLanguage.tr(ar: "مطر", en: "Rain"), PGCheatSetWeather, 4),
            (AppLanguage.tr(ar: "عاصفة", en: "Storm"), PGCheatSetWeather, 5),
            (AppLanguage.tr(ar: "ضباب", en: "Fog"), PGCheatSetWeather, 6),
            (AppLanguage.tr(ar: "طبيعي", en: "Natural"), PGCheatNaturalWeather, 0),
        ]
        contentStack.addArrangedSubview(makeChipRow(Array(weathers.prefix(4)).map { w in
            (w.0, { [weak self] in self?.closeAndRun { self?.onNativeCheat?(NativeCheatAction(title: w.0, command: w.1, value: w.2)) } })
        }))
        contentStack.addArrangedSubview(makeChipRow(Array(weathers.dropFirst(4)).map { w in
            (w.0, { [weak self] in self?.closeAndRun { self?.onNativeCheat?(NativeCheatAction(title: w.0, command: w.1, value: w.2)) } })
        }))

        addSectionTitle(AppLanguage.tr(ar: "فيزياء العالم", en: "World Physics"))
        for cheat in StoryCheats.all where cheat.category == .world {
            addActionRow(title: cheat.localizedTitle, subtitle: cheat.localizedDetail, symbol: cheat.symbol) { [weak self] in
                self?.closeAndRun { self?.onStoryCheat?(cheat) }
            }
        }
    }

    private func buildVIPFreeTab() {
        addSectionTitle(AppLanguage.tr(ar: "الفلوس الفورية (VIP مجاني 100%)", en: "Instant Cash (100% Free VIP)"))
        let cashButtons = makeHorizontalButtons([
            ("+$1,000,000", "dollarsign.circle.fill", true, { [weak self] in self?.applyCash(1_000_000) }),
            ("+$10,000,000", "banknote.fill", false, { [weak self] in self?.applyCash(10_000_000) }),
            (AppLanguage.tr(ar: "ماكس $999M", en: "MAX $999M"), "crown.fill", false, { [weak self] in self?.applyCash(999_999_999) }),
        ])
        contentStack.addArrangedSubview(cashButtons)

        addActionRow(
            title: AppLanguage.tr(ar: "تحديد مبلغ مخصص", en: "Enter Custom Cash Amount"),
            subtitle: AppLanguage.tr(ar: "اكتب أي رقم فلوس تريده لحساب الشخصية فوراً", en: "Type any exact cash amount to set in-game"),
            symbol: "keyboard.fill"
        ) { [weak self] in self?.promptCustomCash() }

        addSectionTitle(AppLanguage.tr(ar: "خيارات VIP الخارقة (مفتوحة مجاناً)", en: "Unlocked Free VIP Powers"))
        addToggleRow(
            title: AppLanguage.tr(ar: "تحسين وضوح الصورة (MetalFX)", en: "Sharper Upscaling (MetalFX)"),
            subtitle: AppLanguage.tr(ar: "رفع دقة التفاصيل والواقعية مباشرة أثناء اللعب", en: "Live sharpness boost on supported iOS devices"),
            isOn: GameSettings.shared.sharperUpscaling
        ) { [weak self] on in
            GameSettings.shared.sharperUpscaling = on
            self?.flashStatus(AppLanguage.tr(ar: on ? "تم تفعيل MetalFX للواقعية ✓" : "تم إيقاف MetalFX", en: on ? "MetalFX ON ✓" : "MetalFX OFF"))
        }

        for cheat in StoryCheats.all where cheat.category == .vipFree {
            addActionRow(title: cheat.localizedTitle, subtitle: cheat.localizedDetail, symbol: cheat.symbol, highlighted: cheat.title == "Super jump") { [weak self] in
                self?.closeAndRun { self?.onStoryCheat?(cheat) }
            }
        }
    }

    private func applyCash(_ amount: Int32) {
        onSetMoney?(amount)
        GameSettings.shared.rpCashBalance = Int(amount)
        let f = NumberFormatter(); f.numberStyle = .decimal
        let formatted = f.string(from: NSNumber(value: amount)) ?? "\(amount)"
        flashStatus(AppLanguage.tr(ar: "تم شحن $\(formatted) بنجاح ✓", en: "Cash set to $\(formatted) ✓"))
    }

    private func promptCustomCash() {
        let alert = UIAlertController(
            title: AppLanguage.tr(ar: "تحديد الفلوس (VIP مجاني)", en: "Set Cash (Free VIP)"),
            message: AppLanguage.tr(ar: "أدخل المبلغ المطلوب (حتى 2,000,000,000)", en: "Enter any amount up to 2,000,000,000"),
            preferredStyle: .alert
        )
        alert.addTextField { tf in
            tf.keyboardType = .numberPad
            tf.placeholder = "5000000"
        }
        alert.addAction(UIAlertAction(title: AppLanguage.tr(ar: "إلغاء", en: "Cancel"), style: .cancel))
        alert.addAction(UIAlertAction(title: AppLanguage.tr(ar: "تأكيد", en: "Apply"), style: .default) { [weak self] _ in
            let digits = (alert.textFields?.first?.text ?? "").filter(\.isNumber)
            if let value = Int64(digits), value >= 0 {
                let clamped = Int32(min(value, Int64(Int32.max)))
                self?.applyCash(clamped)
            }
        })
        present(alert, animated: true)
    }

    // MARK: - UI Row Builders

    private func addSectionTitle(_ text: String) {
        let lbl = UILabel()
        lbl.text = text
        lbl.font = Theme.body(11.5, .bold)
        lbl.textColor = Theme.secondaryText
        lbl.textAlignment = AppLanguage.isArabic ? .right : .left
        contentStack.addArrangedSubview(lbl)
    }

    private func addToggleRow(title: String, subtitle: String, isOn: Bool, changed: @escaping (Bool) -> Void) {
        let card = UIView()
        card.backgroundColor = UIColor(white: 1, alpha: 0.075)
        card.layer.cornerRadius = 12
        card.layer.borderWidth = 1
        card.layer.borderColor = UIColor(white: 1, alpha: 0.09).cgColor

        let tLbl = UILabel()
        tLbl.text = title
        tLbl.font = Theme.body(14, .semibold)
        tLbl.textColor = .white
        tLbl.textAlignment = AppLanguage.isArabic ? .right : .left

        let sLbl = UILabel()
        sLbl.text = subtitle
        sLbl.font = Theme.body(11, .regular)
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
            row.topAnchor.constraint(equalTo: card.topAnchor, constant: 10),
            row.bottomAnchor.constraint(equalTo: card.bottomAnchor, constant: -10),
            row.leadingAnchor.constraint(equalTo: card.leadingAnchor, constant: 12),
            row.trailingAnchor.constraint(equalTo: card.trailingAnchor, constant: -12),
        ])
        contentStack.addArrangedSubview(card)
    }

    private func addActionRow(title: String, subtitle: String, symbol: String, highlighted: Bool = false, action: @escaping () -> Void) {
        let btn = UIControl()
        btn.backgroundColor = highlighted ? .white : UIColor(white: 1, alpha: 0.075)
        btn.layer.cornerRadius = 12
        btn.layer.borderWidth = 1
        btn.layer.borderColor = (highlighted ? UIColor.white : UIColor(white: 1, alpha: 0.09)).cgColor

        let icon = UIImageView(image: UIImage(systemName: symbol, withConfiguration: UIImage.SymbolConfiguration(pointSize: 16, weight: .semibold)))
        icon.tintColor = highlighted ? .black : .white
        icon.contentMode = .scaleAspectFit
        icon.widthAnchor.constraint(equalToConstant: 24).isActive = true

        let tLbl = UILabel()
        tLbl.text = title
        tLbl.font = Theme.body(13.5, .bold)
        tLbl.textColor = highlighted ? .black : .white
        tLbl.textAlignment = AppLanguage.isArabic ? .right : .left

        let sLbl = UILabel()
        sLbl.text = subtitle
        sLbl.font = Theme.body(11, .regular)
        sLbl.textColor = highlighted ? UIColor.black.withAlphaComponent(0.7) : Theme.secondaryText
        sLbl.textAlignment = AppLanguage.isArabic ? .right : .left
        sLbl.numberOfLines = 2

        let textStack = UIStackView(arrangedSubviews: [tLbl, sLbl])
        textStack.axis = .vertical
        textStack.spacing = 1

        let row = UIStackView(arrangedSubviews: AppLanguage.isArabic ? [textStack, icon] : [icon, textStack])
        row.axis = .horizontal
        row.spacing = 10
        row.alignment = .center
        row.isUserInteractionEnabled = false
        row.translatesAutoresizingMaskIntoConstraints = false
        btn.addSubview(row)
        NSLayoutConstraint.activate([
            row.topAnchor.constraint(equalTo: btn.topAnchor, constant: 9),
            row.bottomAnchor.constraint(equalTo: btn.bottomAnchor, constant: -9),
            row.leadingAnchor.constraint(equalTo: btn.leadingAnchor, constant: 12),
            row.trailingAnchor.constraint(equalTo: btn.trailingAnchor, constant: -12),
        ])
        btn.addAction(UIAction { _ in action() }, for: .touchUpInside)
        contentStack.addArrangedSubview(btn)
    }

    private func makeHorizontalButtons(_ items: [(String, String, Bool, () -> Void)]) -> UIStackView {
        let stack = UIStackView()
        stack.axis = .horizontal
        stack.spacing = 8
        stack.distribution = .fillEqually
        for item in items {
            var cfg = UIButton.Configuration.filled()
            cfg.title = item.0
            cfg.image = UIImage(systemName: item.1, withConfiguration: UIImage.SymbolConfiguration(pointSize: 12, weight: .bold))
            cfg.imagePadding = 6
            cfg.cornerStyle = .medium
            cfg.baseBackgroundColor = item.2 ? .white : UIColor(white: 1, alpha: 0.11)
            cfg.baseForegroundColor = item.2 ? .black : .white
            cfg.contentInsets = NSDirectionalEdgeInsets(top: 10, leading: 8, bottom: 10, trailing: 8)
            cfg.titleTextAttributesTransformer = UIConfigurationTextAttributesTransformer { a in
                var a = a; a.font = Theme.body(12, .bold); return a
            }
            let b = UIButton(configuration: cfg, primaryAction: UIAction { _ in item.3() })
            b.titleLabel?.adjustsFontSizeToFitWidth = true
            b.titleLabel?.minimumScaleFactor = 0.72
            stack.addArrangedSubview(b)
        }
        return stack
    }

    private func makeChipRow(_ items: [(String, () -> Void)]) -> UIStackView {
        let stack = UIStackView()
        stack.axis = .horizontal
        stack.spacing = 6
        stack.distribution = .fillEqually
        for item in items {
            var cfg = UIButton.Configuration.filled()
            cfg.title = item.0
            cfg.cornerStyle = .medium
            cfg.baseBackgroundColor = UIColor(white: 1, alpha: 0.10)
            cfg.baseForegroundColor = .white
            cfg.contentInsets = NSDirectionalEdgeInsets(top: 8, leading: 6, bottom: 8, trailing: 6)
            cfg.titleTextAttributesTransformer = UIConfigurationTextAttributesTransformer { a in
                var a = a; a.font = Theme.body(11.5, .semibold); return a
            }
            let b = UIButton(configuration: cfg, primaryAction: UIAction { _ in item.1() })
            b.titleLabel?.adjustsFontSizeToFitWidth = true
            b.titleLabel?.minimumScaleFactor = 0.7
            stack.addArrangedSubview(b)
        }
        return stack
    }

    private func flashStatus(_ text: String) {
        statusBanner.text = text
        statusBanner.isHidden = false
        statusBanner.alpha = 1
        panel.contentView.bringSubviewToFront(statusBanner)
        DispatchQueue.main.asyncAfter(deadline: .now() + 2.2) { [weak self] in
            UIView.animate(withDuration: 0.25, animations: { self?.statusBanner.alpha = 0 }) { _ in
                self?.statusBanner.isHidden = true
            }
        }
    }

    @objc private func closeMenu() {
        dismiss(animated: true) { [weak self] in self?.onDismiss?() }
    }

    private func closeAndRun(_ action: @escaping () -> Void) {
        dismiss(animated: true) {
            action()
        }
    }
}
