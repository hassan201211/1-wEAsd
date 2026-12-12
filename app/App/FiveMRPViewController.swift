import UIKit

/// Live In-Game Overlay Bar + Full FiveM Real Life Smartphone UI (Gangs, Garage/Dealership,
/// Maze Bank, RP Jobs & Contracts, 911/EMS, Realism Weather) + GTA Online Missions Hub.
/// Designed cleanly for both iPhone and iPad in landscape.

// MARK: - Compact In-Game Top Mode Overlay (FiveM RP & GTA Online)

final class InGameModeOverlayView: UIView {
    var onOpenPhone: (() -> Void)?
    var onQuickCar: (() -> Void)?
    var onOpenOnlineMissions: (() -> Void)?
    var onOpenCheats: (() -> Void)?

    private let bar = UIVisualEffectView(effect: UIBlurEffect(style: .systemUltraThinMaterialDark))
    private let badgeDot = UIView()
    private let primaryLabel = UILabel()
    private let secondaryLabel = UILabel()
    private let actionsStack = UIStackView()
    private var mode: GameSettings.LaunchExperience = .story

    override init(frame: CGRect) {
        super.init(frame: frame)
        translatesAutoresizingMaskIntoConstraints = false
        isHidden = true
        setup()
    }
    required init?(coder: NSCoder) { fatalError("init(coder:) is not used") }

    /// Pass touches outside the compact pill bar straight through to the game / touch controls.
    override func hitTest(_ point: CGPoint, with event: UIEvent?) -> UIView? {
        let hit = super.hitTest(point, with: event)
        return hit === self ? nil : hit
    }

    private func setup() {
        bar.layer.cornerRadius = 18
        bar.layer.cornerCurve = .continuous
        bar.clipsToBounds = true
        bar.layer.borderWidth = 1
        bar.layer.borderColor = UIColor(white: 1, alpha: 0.16).cgColor
        bar.translatesAutoresizingMaskIntoConstraints = false
        addSubview(bar)

        badgeDot.layer.cornerRadius = 4
        badgeDot.translatesAutoresizingMaskIntoConstraints = false
        badgeDot.widthAnchor.constraint(equalToConstant: 8).isActive = true
        badgeDot.heightAnchor.constraint(equalToConstant: 8).isActive = true

        primaryLabel.font = Theme.body(11.5, .bold)
        primaryLabel.textColor = .white
        primaryLabel.lineBreakMode = .byTruncatingTail

        secondaryLabel.font = .monospacedDigitSystemFont(ofSize: 10.5, weight: .semibold)
        secondaryLabel.textColor = Theme.secondaryText
        secondaryLabel.lineBreakMode = .byTruncatingTail

        let textStack = UIStackView(arrangedSubviews: [primaryLabel, secondaryLabel])
        textStack.axis = .vertical
        textStack.spacing = 1

        actionsStack.axis = .horizontal
        actionsStack.spacing = 6
        actionsStack.alignment = .center

        let mainRow = UIStackView(arrangedSubviews: [badgeDot, textStack, actionsStack])
        mainRow.axis = .horizontal
        mainRow.spacing = 9
        mainRow.alignment = .center
        mainRow.translatesAutoresizingMaskIntoConstraints = false
        bar.contentView.addSubview(mainRow)

        NSLayoutConstraint.activate([
            bar.centerXAnchor.constraint(equalTo: centerXAnchor),
            bar.topAnchor.constraint(equalTo: safeAreaLayoutGuide.topAnchor, constant: 6),
            bar.widthAnchor.constraint(lessThanOrEqualTo: safeAreaLayoutGuide.widthAnchor, multiplier: Theme.isPad ? 0.62 : 0.72),

            mainRow.topAnchor.constraint(equalTo: bar.contentView.topAnchor, constant: 5),
            mainRow.bottomAnchor.constraint(equalTo: bar.contentView.bottomAnchor, constant: -5),
            mainRow.leadingAnchor.constraint(equalTo: bar.contentView.leadingAnchor, constant: 12),
            mainRow.trailingAnchor.constraint(equalTo: bar.contentView.trailingAnchor, constant: -8),
        ])
    }

    func configure(for experience: GameSettings.LaunchExperience) {
        mode = experience
        actionsStack.arrangedSubviews.forEach { $0.removeFromSuperview() }
        switch experience {
        case .story:
            isHidden = true
        case .online:
            isHidden = false
            badgeDot.backgroundColor = Theme.vipEmerald
            actionsStack.addArrangedSubview(makeMiniButton(AppLanguage.tr(ar: "المهام", en: "Missions"), symbol: "target") { [weak self] in
                self?.onOpenOnlineMissions?()
            })
            actionsStack.addArrangedSubview(makeMiniButton(AppLanguage.tr(ar: "سيارة", en: "Car"), symbol: "car.fill") { [weak self] in
                self?.onQuickCar?()
            })
            actionsStack.addArrangedSubview(makeMiniButton(AppLanguage.tr(ar: "غش VIP", en: "VIP"), symbol: "crown.fill") { [weak self] in
                self?.onOpenCheats?()
            })
            refreshTelemetry(playerPos: nil, activeJob: nil)
        case .realLifeRP:
            isHidden = false
            let gang = FiveMGang.byID(GameSettings.shared.rpGangID)
            badgeDot.backgroundColor = gang.color
            actionsStack.addArrangedSubview(makeMiniButton(AppLanguage.tr(ar: "النقال", en: "Phone"), symbol: "iphone") { [weak self] in
                self?.onOpenPhone?()
            })
            actionsStack.addArrangedSubview(makeMiniButton(AppLanguage.tr(ar: "كراجي", en: "Garage"), symbol: "car.fill") { [weak self] in
                self?.onQuickCar?()
            })
            actionsStack.addArrangedSubview(makeMiniButton(AppLanguage.tr(ar: "غش VIP", en: "VIP"), symbol: "crown.fill") { [weak self] in
                self?.onOpenCheats?()
            })
            refreshTelemetry(playerPos: nil, activeJob: nil)
        }
    }

    func refreshTelemetry(playerPos: (Float, Float, Float)?, activeJob: FiveMJob?) {
        let s = GameSettings.shared
        switch mode {
        case .story:
            return
        case .online:
            let mission = OnlineMission.byID(s.selectedOnlineMissionID)
            primaryLabel.text = "ONLINE · \(mission.title)"
            if let pos = playerPos {
                let dist = Int(hypot(Double(pos.0 - mission.targetX), Double(pos.1 - mission.targetY)))
                secondaryLabel.text = AppLanguage.tr(ar: "المسافة للهدف: \(dist)m · المكافأة $\(Self.fmt(mission.reward))",
                                                     en: "Objective: \(dist)m · Reward $\(Self.fmt(mission.reward))")
            } else {
                secondaryLabel.text = "\(mission.objective) · $\(Self.fmt(mission.reward))"
            }
        case .realLifeRP:
            let gang = FiveMGang.byID(s.rpGangID)
            badgeDot.backgroundColor = gang.color
            let total = s.rpBankBalance + s.rpCashBalance
            primaryLabel.text = "[\(gang.tag)] \(s.rpCharacterName) · $\(Self.fmt(total))"
            if let job = activeJob {
                if let pos = playerPos {
                    let dist = Int(hypot(Double(pos.0 - job.targetX), Double(pos.1 - job.targetY)))
                    secondaryLabel.text = AppLanguage.tr(ar: "مهمة: \(job.title) · \(dist)m · +$\(Self.fmt(job.reward))",
                                                         en: "Contract: \(job.title) · \(dist)m · +$\(Self.fmt(job.reward))")
                } else {
                    secondaryLabel.text = "\(job.title) · +$\(Self.fmt(job.reward))"
                }
            } else {
                secondaryLabel.text = AppLanguage.tr(ar: "\(gang.name) · افتح النقال للسيارات والعصابات",
                                                     en: "\(gang.name) · Open Phone for Gangs & Cars")
            }
        }
    }

    private func makeMiniButton(_ title: String, symbol: String, action: @escaping () -> Void) -> UIButton {
        var cfg = UIButton.Configuration.filled()
        cfg.title = title
        cfg.image = UIImage(systemName: symbol, withConfiguration: UIImage.SymbolConfiguration(pointSize: 10.5, weight: .bold))
        cfg.imagePadding = 4
        cfg.cornerStyle = .capsule
        cfg.baseBackgroundColor = UIColor(white: 1, alpha: 0.16)
        cfg.baseForegroundColor = .white
        cfg.contentInsets = NSDirectionalEdgeInsets(top: 5, leading: 9, bottom: 5, trailing: 9)
        cfg.titleTextAttributesTransformer = UIConfigurationTextAttributesTransformer { a in
            var a = a; a.font = Theme.body(10.5, .bold); return a
        }
        return UIButton(configuration: cfg, primaryAction: UIAction { _ in action() })
    }

    static func fmt(_ n: Int) -> String {
        let f = NumberFormatter(); f.numberStyle = .decimal
        return f.string(from: NSNumber(value: n)) ?? "\(n)"
    }
}

// MARK: - FiveM Real Life Smartphone UI (النقال)

final class FiveMPhoneViewController: UIViewController {
    enum AppScreen {
        case home, gangs, garage, bank, jobs, emergency, realism
    }

    var activeJob: FiveMJob?
    var onSpawnVehicle: ((FiveMVehicle) -> Void)?
    var onNativeCheat: ((NativeCheatAction) -> Void)?
    var onStoryCheat: ((StoryCheat) -> Void)?
    var onSyncCash: ((Int32) -> Void)?
    var onStartJob: ((FiveMJob) -> Void)?
    var onCompleteJob: ((FiveMJob) -> Void)?
    var onGangChanged: ((FiveMGang) -> Void)?
    var onDismiss: (() -> Void)?

    private let dimView = UIView()
    private let phoneShell = UIView()
    private let screenView = UIView()
    private let statusBarLabel = UILabel()
    private let navTitleLabel = UILabel()
    private let backButton = UIButton(type: .system)
    private let contentScroll = UIScrollView()
    private let contentStack = UIStackView()
    private let toastLabel = UILabel()
    private var currentScreen: AppScreen = .home
    private var selectedGarageCategory: FiveMVehicle.Category = .supercar

    override var prefersStatusBarHidden: Bool { true }
    override var supportedInterfaceOrientations: UIInterfaceOrientationMask { .landscape }

    init(activeJob: FiveMJob?) {
        self.activeJob = activeJob
        super.init(nibName: nil, bundle: nil)
        modalPresentationStyle = .overFullScreen
        modalTransitionStyle = .crossDissolve
        overrideUserInterfaceStyle = .dark
    }
    required init?(coder: NSCoder) { fatalError("init(coder:) is not used") }

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .clear
        setupPhone()
        navigate(to: .home)
    }

    private func setupPhone() {
        dimView.backgroundColor = UIColor.black.withAlphaComponent(0.52)
        dimView.translatesAutoresizingMaskIntoConstraints = false
        dimView.addGestureRecognizer(UITapGestureRecognizer(target: self, action: #selector(closePhone)))
        view.addSubview(dimView)

        // Realistic iPhone bezel styled like FiveM smartphone
        phoneShell.backgroundColor = UIColor(red: 0.08, green: 0.085, blue: 0.10, alpha: 1)
        phoneShell.layer.cornerRadius = 34
        phoneShell.layer.cornerCurve = .continuous
        phoneShell.layer.borderWidth = 3
        phoneShell.layer.borderColor = UIColor(white: 1, alpha: 0.24).cgColor
        phoneShell.layer.shadowColor = UIColor.black.cgColor
        phoneShell.layer.shadowOpacity = 0.7
        phoneShell.layer.shadowRadius = 24
        phoneShell.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(phoneShell)

        screenView.backgroundColor = UIColor(red: 0.05, green: 0.06, blue: 0.085, alpha: 1)
        screenView.layer.cornerRadius = 28
        screenView.layer.cornerCurve = .continuous
        screenView.clipsToBounds = true
        screenView.translatesAutoresizingMaskIntoConstraints = false
        phoneShell.addSubview(screenView)

        // Dynamic Island pill
        let island = UIView()
        island.backgroundColor = .black
        island.layer.cornerRadius = 8
        island.translatesAutoresizingMaskIntoConstraints = false
        screenView.addSubview(island)

        statusBarLabel.text = "5G · FiveM RP"
        statusBarLabel.font = .monospacedDigitSystemFont(ofSize: 10, weight: .bold)
        statusBarLabel.textColor = UIColor(white: 1, alpha: 0.8)
        statusBarLabel.translatesAutoresizingMaskIntoConstraints = false
        screenView.addSubview(statusBarLabel)

        let closeBtn = UIButton(type: .system)
        closeBtn.setImage(UIImage(systemName: "xmark.circle.fill", withConfiguration: UIImage.SymbolConfiguration(pointSize: 18, weight: .semibold)), for: .normal)
        closeBtn.tintColor = UIColor(white: 1, alpha: 0.7)
        closeBtn.translatesAutoresizingMaskIntoConstraints = false
        closeBtn.addAction(UIAction { [weak self] _ in self?.closePhone() }, for: .touchUpInside)
        screenView.addSubview(closeBtn)

        backButton.setImage(UIImage(systemName: "chevron.backward", withConfiguration: UIImage.SymbolConfiguration(pointSize: 14, weight: .bold)), for: .normal)
        backButton.setTitle(AppLanguage.tr(ar: " رجوع", en: " Home"), for: .normal)
        backButton.tintColor = .white
        backButton.titleLabel?.font = Theme.body(12.5, .bold)
        backButton.translatesAutoresizingMaskIntoConstraints = false
        backButton.addAction(UIAction { [weak self] _ in self?.navigate(to: .home) }, for: .touchUpInside)
        screenView.addSubview(backButton)

        navTitleLabel.font = Theme.display(16, .heavy)
        navTitleLabel.textColor = .white
        navTitleLabel.textAlignment = .center
        navTitleLabel.translatesAutoresizingMaskIntoConstraints = false
        screenView.addSubview(navTitleLabel)

        contentScroll.showsVerticalScrollIndicator = false
        contentScroll.alwaysBounceVertical = true
        contentScroll.translatesAutoresizingMaskIntoConstraints = false
        screenView.addSubview(contentScroll)

        contentStack.axis = .vertical
        contentStack.spacing = 9
        contentStack.translatesAutoresizingMaskIntoConstraints = false
        contentScroll.addSubview(contentStack)

        toastLabel.font = Theme.body(11.5, .bold)
        toastLabel.textColor = .black
        toastLabel.backgroundColor = Theme.vipEmerald
        toastLabel.textAlignment = .center
        toastLabel.layer.cornerRadius = 10
        toastLabel.clipsToBounds = true
        toastLabel.isHidden = true
        toastLabel.translatesAutoresizingMaskIntoConstraints = false
        screenView.addSubview(toastLabel)

        // Home indicator bar
        let homeIndicator = UIView()
        homeIndicator.backgroundColor = UIColor(white: 1, alpha: 0.45)
        homeIndicator.layer.cornerRadius = 2
        homeIndicator.translatesAutoresizingMaskIntoConstraints = false
        screenView.addSubview(homeIndicator)

        let phoneW: CGFloat = Theme.isPad ? 390 : 320
        let safe = view.safeAreaLayoutGuide
        NSLayoutConstraint.activate([
            dimView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            dimView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            dimView.topAnchor.constraint(equalTo: view.topAnchor),
            dimView.bottomAnchor.constraint(equalTo: view.bottomAnchor),

            phoneShell.trailingAnchor.constraint(equalTo: safe.trailingAnchor, constant: Theme.isPad ? -28 : -16),
            phoneShell.topAnchor.constraint(equalTo: safe.topAnchor, constant: 10),
            phoneShell.bottomAnchor.constraint(equalTo: safe.bottomAnchor, constant: -10),
            phoneShell.widthAnchor.constraint(equalToConstant: phoneW),

            screenView.topAnchor.constraint(equalTo: phoneShell.topAnchor, constant: 7),
            screenView.bottomAnchor.constraint(equalTo: phoneShell.bottomAnchor, constant: -7),
            screenView.leadingAnchor.constraint(equalTo: phoneShell.leadingAnchor, constant: 7),
            screenView.trailingAnchor.constraint(equalTo: phoneShell.trailingAnchor, constant: -7),

            island.topAnchor.constraint(equalTo: screenView.topAnchor, constant: 8),
            island.centerXAnchor.constraint(equalTo: screenView.centerXAnchor),
            island.widthAnchor.constraint(equalToConstant: 74),
            island.heightAnchor.constraint(equalToConstant: 16),

            statusBarLabel.leadingAnchor.constraint(equalTo: screenView.leadingAnchor, constant: 14),
            statusBarLabel.centerYAnchor.constraint(equalTo: island.centerYAnchor),

            closeBtn.trailingAnchor.constraint(equalTo: screenView.trailingAnchor, constant: -12),
            closeBtn.centerYAnchor.constraint(equalTo: island.centerYAnchor),

            backButton.topAnchor.constraint(equalTo: island.bottomAnchor, constant: 10),
            backButton.leadingAnchor.constraint(equalTo: screenView.leadingAnchor, constant: 12),

            navTitleLabel.centerYAnchor.constraint(equalTo: backButton.centerYAnchor),
            navTitleLabel.centerXAnchor.constraint(equalTo: screenView.centerXAnchor),

            toastLabel.topAnchor.constraint(equalTo: backButton.bottomAnchor, constant: 4),
            toastLabel.leadingAnchor.constraint(equalTo: screenView.leadingAnchor, constant: 16),
            toastLabel.trailingAnchor.constraint(equalTo: screenView.trailingAnchor, constant: -16),
            toastLabel.heightAnchor.constraint(equalToConstant: 24),

            contentScroll.topAnchor.constraint(equalTo: backButton.bottomAnchor, constant: 10),
            contentScroll.leadingAnchor.constraint(equalTo: screenView.leadingAnchor, constant: 12),
            contentScroll.trailingAnchor.constraint(equalTo: screenView.trailingAnchor, constant: -12),
            contentScroll.bottomAnchor.constraint(equalTo: homeIndicator.topAnchor, constant: -8),

            contentStack.topAnchor.constraint(equalTo: contentScroll.contentLayoutGuide.topAnchor),
            contentStack.bottomAnchor.constraint(equalTo: contentScroll.contentLayoutGuide.bottomAnchor),
            contentStack.leadingAnchor.constraint(equalTo: contentScroll.contentLayoutGuide.leadingAnchor),
            contentStack.trailingAnchor.constraint(equalTo: contentScroll.contentLayoutGuide.trailingAnchor),
            contentStack.widthAnchor.constraint(equalTo: contentScroll.frameLayoutGuide.widthAnchor),

            homeIndicator.bottomAnchor.constraint(equalTo: screenView.bottomAnchor, constant: -6),
            homeIndicator.centerXAnchor.constraint(equalTo: screenView.centerXAnchor),
            homeIndicator.widthAnchor.constraint(equalToConstant: 96),
            homeIndicator.heightAnchor.constraint(equalToConstant: 4),
        ])
    }

    private func navigate(to screen: AppScreen) {
        currentScreen = screen
        backButton.isHidden = (screen == .home)
        contentStack.arrangedSubviews.forEach { $0.removeFromSuperview() }
        contentScroll.setContentOffset(.zero, animated: false)

        switch screen {
        case .home:
            navTitleLabel.text = AppLanguage.tr(ar: "نقال الحياة الواقعية", en: "FiveM Phone")
            buildHomeScreen()
        case .gangs:
            navTitleLabel.text = AppLanguage.tr(ar: "العصابات والفصائل", en: "Gangs & Factions")
            buildGangsScreen()
        case .garage:
            navTitleLabel.text = AppLanguage.tr(ar: "الكراج والمعرض", en: "Garage & Dealer")
            buildGarageScreen()
        case .bank:
            navTitleLabel.text = AppLanguage.tr(ar: "بنك ميز (Maze Bank)", en: "Maze Bank")
            buildBankScreen()
        case .jobs:
            navTitleLabel.text = AppLanguage.tr(ar: "الوظائف والمهام", en: "RP Contracts")
            buildJobsScreen()
        case .emergency:
            navTitleLabel.text = AppLanguage.tr(ar: "الشرطة والطوارئ 911", en: "911 / Emergency")
            buildEmergencyScreen()
        case .realism:
            navTitleLabel.text = AppLanguage.tr(ar: "الطقس والواقعية", en: "Realism & Weather")
            buildRealismScreen()
        }
    }

    private func buildHomeScreen() {
        let s = GameSettings.shared
        let gang = FiveMGang.byID(s.rpGangID)

        // RP Identity Card
        let idCard = UIView()
        idCard.backgroundColor = UIColor(white: 1, alpha: 0.08)
        idCard.layer.cornerRadius = 16
        idCard.layer.borderWidth = 1
        idCard.layer.borderColor = gang.color.withAlphaComponent(0.55).cgColor

        let nameLbl = UILabel()
        nameLbl.text = "\(s.rpCharacterName) · [\(gang.tag)]"
        nameLbl.font = Theme.display(14, .bold)
        nameLbl.textColor = .white

        let subLbl = UILabel()
        subLbl.text = "\(gang.name) · $\(InGameModeOverlayView.fmt(s.rpBankBalance + s.rpCashBalance))"
        subLbl.font = Theme.body(11.5, .semibold)
        subLbl.textColor = gang.color

        let stack = UIStackView(arrangedSubviews: [nameLbl, subLbl])
        stack.axis = .vertical
        stack.spacing = 3
        stack.translatesAutoresizingMaskIntoConstraints = false
        idCard.addSubview(stack)
        NSLayoutConstraint.activate([
            stack.topAnchor.constraint(equalTo: idCard.topAnchor, constant: 10),
            stack.bottomAnchor.constraint(equalTo: idCard.bottomAnchor, constant: -10),
            stack.leadingAnchor.constraint(equalTo: idCard.leadingAnchor, constant: 12),
            stack.trailingAnchor.constraint(equalTo: idCard.trailingAnchor, constant: -12),
        ])
        contentStack.addArrangedSubview(idCard)

        // 2x3 iOS-style FiveM Apps Grid
        let apps: [(String, String, UIColor, AppScreen)] = [
            (AppLanguage.tr(ar: "العصابات", en: "Gangs"), "person.3.fill", Theme.rpPurple, .gangs),
            (AppLanguage.tr(ar: "الكراج والسيارات", en: "Garage"), "car.2.fill", Theme.hudBlue, .garage),
            (AppLanguage.tr(ar: "البنك", en: "Maze Bank"), "banknote.fill", Theme.vipEmerald, .bank),
            (AppLanguage.tr(ar: "المهام", en: "Contracts"), "flag.checkered", UIColor.systemOrange, .jobs),
            (AppLanguage.tr(ar: "طوارئ 911", en: "911 / EMS"), "star.circle.fill", UIColor.systemRed, .emergency),
            (AppLanguage.tr(ar: "الواقعية", en: "Realism"), "cloud.sun.rain.fill", UIColor.systemTeal, .realism),
        ]

        for rowIdx in stride(from: 0, to: apps.count, by: 2) {
            let row = UIStackView()
            row.axis = .horizontal
            row.spacing = 10
            row.distribution = .fillEqually
            for col in 0..<2 where rowIdx + col < apps.count {
                let app = apps[rowIdx + col]
                row.addArrangedSubview(makeAppTile(title: app.0, symbol: app.1, color: app.2) { [weak self] in
                    self?.navigate(to: app.3)
                })
            }
            contentStack.addArrangedSubview(row)
        }
    }

    private func buildGangsScreen() {
        let current = FiveMGang.byID(GameSettings.shared.rpGangID)
        addPhoneButton(
            title: AppLanguage.tr(ar: "استدعاء سيارة \(current.name)", en: "Call \(current.name) Ride"),
            subtitle: current.turf,
            color: current.color,
            filled: true
        ) { [weak self] in
            if let v = FiveMVehicle.byModel(current.defaultVehicle) {
                self?.dismiss(animated: true) { self?.onSpawnVehicle?(v) }
            }
        }

        for gang in FiveMGang.all {
            let active = gang.id == current.id
            addPhoneButton(
                title: "\(gang.name) [\(gang.tag)]" + (active ? " ✓" : ""),
                subtitle: "\(gang.turf) · \(gang.perk)",
                color: gang.color,
                filled: false
            ) { [weak self] in
                GameSettings.shared.rpGangID = gang.id
                if gang.id == "lspd" { _ = PGSetPersistentCheatEnabled(PGCheatNeverWanted, true) }
                self?.onGangChanged?(gang)
                self?.showToast(AppLanguage.tr(ar: "انضممت إلى \(gang.name) ✓", en: "Joined \(gang.name) ✓"))
                self?.navigate(to: .gangs)
            }
        }
    }

    private func buildGarageScreen() {
        // Category chips
        let cats = FiveMVehicle.Category.allCases
        for chunk in [Array(cats.prefix(3)), Array(cats.dropFirst(3))] {
            let row = UIStackView()
            row.axis = .horizontal
            row.spacing = 6
            row.distribution = .fillEqually
            for c in chunk {
                var cfg = UIButton.Configuration.filled()
                cfg.title = c.title
                cfg.cornerStyle = .medium
                let active = (c == selectedGarageCategory)
                cfg.baseBackgroundColor = active ? .white : UIColor(white: 1, alpha: 0.10)
                cfg.baseForegroundColor = active ? .black : .white
                cfg.contentInsets = NSDirectionalEdgeInsets(top: 6, leading: 4, bottom: 6, trailing: 4)
                cfg.titleTextAttributesTransformer = UIConfigurationTextAttributesTransformer { a in
                    var a = a; a.font = Theme.body(10.5, .bold); return a
                }
                let b = UIButton(configuration: cfg, primaryAction: UIAction { [weak self] _ in
                    self?.selectedGarageCategory = c
                    self?.navigate(to: .garage)
                })
                b.titleLabel?.adjustsFontSizeToFitWidth = true
                b.titleLabel?.minimumScaleFactor = 0.7
                row.addArrangedSubview(b)
            }
            contentStack.addArrangedSubview(row)
        }

        let owned = Set(GameSettings.shared.rpOwnedCars)
        for car in FiveMVehicle.catalog where car.category == selectedGarageCategory {
            let isOwned = owned.contains(car.model) || car.price == 0
            let subtitle = isOwned
                ? AppLanguage.tr(ar: "مملوكة في الكراج · اضغط للاستدعاء فوراً", en: "In Garage · Tap to Deliver Now")
                : AppLanguage.tr(ar: "السعر $\(InGameModeOverlayView.fmt(car.price)) · أو مجاناً VIP", en: "$\(InGameModeOverlayView.fmt(car.price)) · Tap to Claim & Spawn")
            addPhoneButton(title: car.name, subtitle: subtitle, color: isOwned ? Theme.vipEmerald : Theme.hudBlue, filled: false) { [weak self] in
                var list = GameSettings.shared.rpOwnedCars
                if !list.contains(car.model) {
                    list.append(car.model)
                    GameSettings.shared.rpOwnedCars = list
                }
                self?.dismiss(animated: true) { self?.onSpawnVehicle?(car) }
            }
        }
    }

    private func buildBankScreen() {
        let s = GameSettings.shared
        addPhoneButton(
            title: AppLanguage.tr(ar: "رصيد البنك: $\(InGameModeOverlayView.fmt(s.rpBankBalance))", en: "Bank: $\(InGameModeOverlayView.fmt(s.rpBankBalance))"),
            subtitle: AppLanguage.tr(ar: "الكاش معك: $\(InGameModeOverlayView.fmt(s.rpCashBalance)) · اضغط لمزامنة الكاش داخل اللعبة", en: "Cash: $\(InGameModeOverlayView.fmt(s.rpCashBalance)) · Tap to Sync In-Game"),
            color: Theme.vipEmerald,
            filled: true
        ) { [weak self] in
            let total = Int32(min(s.rpBankBalance + s.rpCashBalance, Int(Int32.max)))
            self?.onSyncCash?(total)
            self?.showToast(AppLanguage.tr(ar: "تمت مزامنة الفلوس داخل اللعبة ✓", en: "Cash synced in-game ✓"))
        }

        addPhoneButton(title: AppLanguage.tr(ar: "استلام راتب الوظيفة (+$50,000)", en: "Collect RP Salary (+$50,000)"),
                       subtitle: AppLanguage.tr(ar: "إيداع فوري في بنك ميز", en: "Instant Maze Bank deposit"),
                       color: Theme.hudBlue, filled: false) { [weak self] in
            GameSettings.shared.rpBankBalance += 50_000
            self?.onSyncCash?(Int32(min(GameSettings.shared.rpBankBalance + GameSettings.shared.rpCashBalance, Int(Int32.max))))
            self?.showToast("+$50,000 ✓")
            self?.navigate(to: .bank)
        }

        addPhoneButton(title: AppLanguage.tr(ar: "منحة VIP مجانية (+$5,000,000)", en: "Free VIP Grant (+$5,000,000)"),
                       subtitle: AppLanguage.tr(ar: "لشراء كل سيارات المعرض مجاناً", en: "Buy any dealership vehicle"),
                       color: Theme.rpPurple, filled: false) { [weak self] in
            GameSettings.shared.rpBankBalance += 5_000_000
            self?.onSyncCash?(Int32(min(GameSettings.shared.rpBankBalance + GameSettings.shared.rpCashBalance, Int(Int32.max))))
            self?.showToast("+$5,000,000 VIP ✓")
            self?.navigate(to: .bank)
        }
    }

    private func buildJobsScreen() {
        if let job = activeJob {
            addPhoneButton(
                title: AppLanguage.tr(ar: "إنهاء المهمة واستلام +$\(InGameModeOverlayView.fmt(job.reward))", en: "Complete & Claim +$\(InGameModeOverlayView.fmt(job.reward))"),
                subtitle: job.title,
                color: Theme.vipEmerald,
                filled: true
            ) { [weak self] in
                self?.activeJob = nil
                self?.onCompleteJob?(job)
                self?.showToast("+$\(InGameModeOverlayView.fmt(job.reward)) ✓")
                self?.navigate(to: .jobs)
            }
        }
        for job in FiveMJob.all {
            let isCurrent = activeJob?.id == job.id
            addPhoneButton(
                title: job.title + (isCurrent ? AppLanguage.tr(ar: " (نشطة)", en: " (Active)") : ""),
                subtitle: "\(job.desc) · +$\(InGameModeOverlayView.fmt(job.reward))",
                color: isCurrent ? Theme.vipEmerald : .systemOrange,
                filled: false
            ) { [weak self] in
                self?.activeJob = job
                self?.onStartJob?(job)
                self?.dismiss(animated: true)
            }
        }
    }

    private func buildEmergencyScreen() {
        addPhoneButton(title: AppLanguage.tr(ar: "ميكانيكي الطوارئ (تصليح وتنظيف)", en: "Emergency Mechanic (Repair)"),
                       subtitle: AppLanguage.tr(ar: "يصلح سيارتك الحالية فوراً", en: "Fixes and washes your vehicle"),
                       color: Theme.hudBlue, filled: true) { [weak self] in
            self?.dismiss(animated: true) {
                self?.onNativeCheat?(NativeCheatAction(title: "Repair vehicle", command: PGCheatRepairVehicle))
            }
        }
        addPhoneButton(title: AppLanguage.tr(ar: "إزالة نجوم الشرطة (911 Clear)", en: "Clear Wanted Stars"),
                       subtitle: AppLanguage.tr(ar: "تصفير المطاردة فوراً", en: "Clears active police pursuit"),
                       color: .systemRed, filled: false) { [weak self] in
            _ = PGSetPersistentCheatEnabled(PGCheatNeverWanted, true)
            self?.showToast(AppLanguage.tr(ar: "تم إلغاء المطاردة ✓", en: "Wanted cleared ✓"))
        }
        addPhoneButton(title: AppLanguage.tr(ar: "إسعاف فوري EMS (دم ودرع 100%)", en: "EMS Full Health & Armor"),
                       subtitle: AppLanguage.tr(ar: "علاج كامل للشخصية", en: "Restores health and armor"),
                       color: Theme.vipEmerald, filled: false) { [weak self] in
            if let heal = StoryCheats.all.first(where: { $0.title == "Health and armor" }) {
                self?.dismiss(animated: true) { self?.onStoryCheat?(heal) }
            }
        }
    }

    private func buildRealismScreen() {
        let scenes: [(String, Int32, Int32)] = [
            (AppLanguage.tr(ar: "غروب ذهبي سينمائي (18:00)", en: "Golden Sunset (18:00)"), 18, 1),
            (AppLanguage.tr(ar: "ليل ممطر واقعي (22:00)", en: "Realistic Rain Night (22:00)"), 22, 4),
            (AppLanguage.tr(ar: "نهار صافي فائق (12:00)", en: "Crisp Daylight (12:00)"), 12, 0),
            (AppLanguage.tr(ar: "عاصفة رعدية (23:00)", en: "Thunderstorm (23:00)"), 23, 5),
        ]
        for s in scenes {
            addPhoneButton(title: s.0, subtitle: AppLanguage.tr(ar: "تطبيق فوري داخل المدينة", en: "Apply live in Los Santos"), color: .systemTeal, filled: false) { [weak self] in
                self?.dismiss(animated: true) {
                    self?.onNativeCheat?(NativeCheatAction(title: s.0, command: PGCheatSetWeather, value: s.2))
                    DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) { _ = PGQueueCheat(PGCheatSetTime, s.1) }
                }
            }
        }
    }

    private func makeAppTile(title: String, symbol: String, color: UIColor, action: @escaping () -> Void) -> UIControl {
        let tile = UIControl()
        tile.backgroundColor = UIColor(white: 1, alpha: 0.08)
        tile.layer.cornerRadius = 16
        tile.layer.borderWidth = 1
        tile.layer.borderColor = UIColor(white: 1, alpha: 0.10).cgColor

        let badge = UIView()
        badge.backgroundColor = color
        badge.layer.cornerRadius = 13
        badge.isUserInteractionEnabled = false
        badge.translatesAutoresizingMaskIntoConstraints = false

        let icon = UIImageView(image: UIImage(systemName: symbol, withConfiguration: UIImage.SymbolConfiguration(pointSize: 18, weight: .bold)))
        icon.tintColor = .white
        icon.contentMode = .scaleAspectFit
        icon.translatesAutoresizingMaskIntoConstraints = false
        badge.addSubview(icon)

        let lbl = UILabel()
        lbl.text = title
        lbl.font = Theme.body(11.5, .bold)
        lbl.textColor = .white
        lbl.textAlignment = .center
        lbl.adjustsFontSizeToFitWidth = true
        lbl.minimumScaleFactor = 0.75
        lbl.isUserInteractionEnabled = false
        lbl.translatesAutoresizingMaskIntoConstraints = false

        tile.addSubview(badge)
        tile.addSubview(lbl)
        NSLayoutConstraint.activate([
            tile.heightAnchor.constraint(equalToConstant: 78),
            badge.topAnchor.constraint(equalTo: tile.topAnchor, constant: 10),
            badge.centerXAnchor.constraint(equalTo: tile.centerXAnchor),
            badge.widthAnchor.constraint(equalToConstant: 38),
            badge.heightAnchor.constraint(equalToConstant: 38),
            icon.centerXAnchor.constraint(equalTo: badge.centerXAnchor),
            icon.centerYAnchor.constraint(equalTo: badge.centerYAnchor),
            lbl.topAnchor.constraint(equalTo: badge.bottomAnchor, constant: 6),
            lbl.leadingAnchor.constraint(equalTo: tile.leadingAnchor, constant: 4),
            lbl.trailingAnchor.constraint(equalTo: tile.trailingAnchor, constant: -4),
        ])
        tile.addAction(UIAction { _ in action() }, for: .touchUpInside)
        return tile
    }

    private func addPhoneButton(title: String, subtitle: String, color: UIColor, filled: Bool, action: @escaping () -> Void) {
        let card = UIControl()
        card.backgroundColor = filled ? color : UIColor(white: 1, alpha: 0.08)
        card.layer.cornerRadius = 13
        card.layer.borderWidth = 1
        card.layer.borderColor = (filled ? color : color.withAlphaComponent(0.35)).cgColor

        let tLbl = UILabel()
        tLbl.text = title
        tLbl.font = Theme.body(13, .bold)
        tLbl.textColor = filled ? .black : .white
        tLbl.textAlignment = AppLanguage.isArabic ? .right : .left
        tLbl.numberOfLines = 2

        let sLbl = UILabel()
        sLbl.text = subtitle
        sLbl.font = Theme.body(10.5, .regular)
        sLbl.textColor = filled ? UIColor.black.withAlphaComponent(0.72) : Theme.secondaryText
        sLbl.textAlignment = AppLanguage.isArabic ? .right : .left
        sLbl.numberOfLines = 2

        let st = UIStackView(arrangedSubviews: [tLbl, sLbl])
        st.axis = .vertical
        st.spacing = 2
        st.isUserInteractionEnabled = false
        st.translatesAutoresizingMaskIntoConstraints = false
        card.addSubview(st)
        NSLayoutConstraint.activate([
            st.topAnchor.constraint(equalTo: card.topAnchor, constant: 9),
            st.bottomAnchor.constraint(equalTo: card.bottomAnchor, constant: -9),
            st.leadingAnchor.constraint(equalTo: card.leadingAnchor, constant: 11),
            st.trailingAnchor.constraint(equalTo: card.trailingAnchor, constant: -11),
        ])
        card.addAction(UIAction { _ in action() }, for: .touchUpInside)
        contentStack.addArrangedSubview(card)
    }

    private func showToast(_ text: String) {
        toastLabel.text = text
        toastLabel.isHidden = false
        toastLabel.alpha = 1
        DispatchQueue.main.asyncAfter(deadline: .now() + 2.0) { [weak self] in
            UIView.animate(withDuration: 0.25, animations: { self?.toastLabel.alpha = 0 }) { _ in
                self?.toastLabel.isHidden = true
            }
        }
    }

    @objc private func closePhone() {
        dismiss(animated: true) { [weak self] in self?.onDismiss?() }
    }
}

// MARK: - In-Game GTA Online Missions & Heists Hub

final class OnlineMissionsViewController: UIViewController {
    var onSelectMission: ((OnlineMission) -> Void)?
    var onClaimReward: ((OnlineMission) -> Void)?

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
        let dim = UIView()
        dim.backgroundColor = UIColor.black.withAlphaComponent(0.60)
        dim.translatesAutoresizingMaskIntoConstraints = false
        dim.addGestureRecognizer(UITapGestureRecognizer(target: self, action: #selector(close)))
        view.addSubview(dim)

        let panel = UIVisualEffectView(effect: UIBlurEffect(style: .systemChromeMaterialDark))
        panel.layer.cornerRadius = 22
        panel.layer.cornerCurve = .continuous
        panel.clipsToBounds = true
        panel.layer.borderWidth = 1
        panel.layer.borderColor = UIColor(white: 1, alpha: 0.16).cgColor
        panel.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(panel)

        let header = UILabel()
        header.text = AppLanguage.tr(ar: "مهام وهيستات GTA Online", en: "GTA Online Missions & Heists")
        header.font = Theme.display(18, .heavy)
        header.textColor = .white
        header.translatesAutoresizingMaskIntoConstraints = false
        panel.contentView.addSubview(header)

        let closeBtn = UIButton(type: .system)
        closeBtn.setImage(UIImage(systemName: "xmark", withConfiguration: UIImage.SymbolConfiguration(pointSize: 13, weight: .bold)), for: .normal)
        closeBtn.tintColor = .white
        closeBtn.backgroundColor = UIColor(white: 1, alpha: 0.14)
        closeBtn.layer.cornerRadius = 15
        closeBtn.translatesAutoresizingMaskIntoConstraints = false
        closeBtn.addAction(UIAction { [weak self] _ in self?.close() }, for: .touchUpInside)
        panel.contentView.addSubview(closeBtn)

        let scroll = UIScrollView()
        scroll.translatesAutoresizingMaskIntoConstraints = false
        panel.contentView.addSubview(scroll)

        let stack = UIStackView()
        stack.axis = .vertical
        stack.spacing = 10
        stack.translatesAutoresizingMaskIntoConstraints = false
        scroll.addSubview(stack)

        let currentID = GameSettings.shared.selectedOnlineMissionID
        for mission in OnlineMission.all {
            let active = mission.id == currentID
            let card = UIControl()
            card.backgroundColor = active ? UIColor(white: 1, alpha: 0.14) : UIColor(white: 1, alpha: 0.06)
            card.layer.cornerRadius = 14
            card.layer.borderWidth = active ? 1.5 : 1
            card.layer.borderColor = (active ? Theme.vipEmerald : UIColor(white: 1, alpha: 0.10)).cgColor

            let title = UILabel()
            title.text = "\(mission.title)  ·  +$\(InGameModeOverlayView.fmt(mission.reward))"
            title.font = Theme.body(14, .bold)
            title.textColor = active ? Theme.vipEmerald : .white
            title.textAlignment = AppLanguage.isArabic ? .right : .left

            let desc = UILabel()
            desc.text = "\(mission.briefing)\n\(AppLanguage.tr(ar: "المركبة:", en: "Vehicle:")) \(mission.vehicleName)"
            desc.font = Theme.body(11.5, .regular)
            desc.textColor = Theme.secondaryText
            desc.textAlignment = AppLanguage.isArabic ? .right : .left
            desc.numberOfLines = 3

            let col = UIStackView(arrangedSubviews: [title, desc])
            col.axis = .vertical
            col.spacing = 4
            col.isUserInteractionEnabled = false
            col.translatesAutoresizingMaskIntoConstraints = false
            card.addSubview(col)
            NSLayoutConstraint.activate([
                col.topAnchor.constraint(equalTo: card.topAnchor, constant: 10),
                col.bottomAnchor.constraint(equalTo: card.bottomAnchor, constant: -10),
                col.leadingAnchor.constraint(equalTo: card.leadingAnchor, constant: 14),
                col.trailingAnchor.constraint(equalTo: card.trailingAnchor, constant: -14),
            ])
            card.addAction(UIAction { [weak self] _ in
                GameSettings.shared.selectedOnlineMissionID = mission.id
                self?.dismiss(animated: true) { self?.onSelectMission?(mission) }
            }, for: .touchUpInside)
            stack.addArrangedSubview(card)
        }

        let currentMission = OnlineMission.byID(currentID)
        let claimBtn = Theme.primaryButton(
            AppLanguage.tr(ar: "إتمام المهمة الحالية واستلام $\(InGameModeOverlayView.fmt(currentMission.reward))", en: "Complete Active Mission (+$\(InGameModeOverlayView.fmt(currentMission.reward)))"),
            symbol: "checkmark.seal.fill"
        )
        claimBtn.addAction(UIAction { [weak self] _ in
            self?.dismiss(animated: true) { self?.onClaimReward?(currentMission) }
        }, for: .touchUpInside)
        stack.addArrangedSubview(claimBtn)

        let safe = view.safeAreaLayoutGuide
        NSLayoutConstraint.activate([
            dim.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            dim.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            dim.topAnchor.constraint(equalTo: view.topAnchor),
            dim.bottomAnchor.constraint(equalTo: view.bottomAnchor),

            panel.centerXAnchor.constraint(equalTo: safe.centerXAnchor),
            panel.centerYAnchor.constraint(equalTo: safe.centerYAnchor),
            panel.widthAnchor.constraint(equalTo: safe.widthAnchor, multiplier: Theme.isPad ? 0.65 : 0.84),
            panel.heightAnchor.constraint(equalTo: safe.heightAnchor, multiplier: 0.82),

            header.topAnchor.constraint(equalTo: panel.contentView.topAnchor, constant: 14),
            header.leadingAnchor.constraint(equalTo: panel.contentView.leadingAnchor, constant: 16),

            closeBtn.centerYAnchor.constraint(equalTo: header.centerYAnchor),
            closeBtn.trailingAnchor.constraint(equalTo: panel.contentView.trailingAnchor, constant: -14),
            closeBtn.widthAnchor.constraint(equalToConstant: 30),
            closeBtn.heightAnchor.constraint(equalToConstant: 30),

            scroll.topAnchor.constraint(equalTo: header.bottomAnchor, constant: 12),
            scroll.leadingAnchor.constraint(equalTo: panel.contentView.leadingAnchor, constant: 14),
            scroll.trailingAnchor.constraint(equalTo: panel.contentView.trailingAnchor, constant: -14),
            scroll.bottomAnchor.constraint(equalTo: panel.contentView.bottomAnchor, constant: -14),

            stack.topAnchor.constraint(equalTo: scroll.contentLayoutGuide.topAnchor),
            stack.bottomAnchor.constraint(equalTo: scroll.contentLayoutGuide.bottomAnchor),
            stack.leadingAnchor.constraint(equalTo: scroll.contentLayoutGuide.leadingAnchor),
            stack.trailingAnchor.constraint(equalTo: scroll.contentLayoutGuide.trailingAnchor),
            stack.widthAnchor.constraint(equalTo: scroll.frameLayoutGuide.widthAnchor),
        ])
    }

    @objc private func close() { dismiss(animated: true) }
}
