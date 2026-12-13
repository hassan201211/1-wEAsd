import UIKit

/// Live In-Game Overlay Bar + Distinct FiveM Real Life RP HUD & FiveM Pro OS Smartphone
/// (Gangs, Garage/Dealership, Maze Bank, Birdy RP City Feed, Radio MHz, Citizen ID Card,
/// RP Jobs & Contracts, 911/EMS & Realism) + GTA Online Missions Hub.
///
/// NOTE:
/// - Story Mode & GTA Online keep the 100% ORIGINAL untouched GTA V in-game smartphone.
/// - FiveM Real Life RP replaces everything with a distinct FiveM HUD + FiveM Smartphone OS.
/// - Fully responsive from iPhone 8 (667×375pt) & iPad 9th Gen (1080×810pt) up to the newest Pro models.

// MARK: - In-Game Mode Overlay (Top Bar + Distinct Bottom FiveM Status HUD)

final class InGameModeOverlayView: UIView {
    var onOpenPhone: (() -> Void)?
    var onOpenRPMap: (() -> Void)?
    var onQuickCar: (() -> Void)?
    var onOpenOnlineMissions: (() -> Void)?
    var onOpenCheats: (() -> Void)?

    private let bar = UIVisualEffectView(effect: UIBlurEffect(style: .systemUltraThinMaterialDark))
    private let badgeDot = UIView()
    private let primaryLabel = UILabel()
    private let secondaryLabel = UILabel()
    private let actionsStack = UIStackView()

    // Distinct FiveM-only bottom-center status HUD (Hunger, Thirst, Radio MHz, Voice Range)
    private let fivemStatusBar = UIVisualEffectView(effect: UIBlurEffect(style: .systemUltraThinMaterialDark))
    private let fivemStatusLabel = UILabel()

    private var mode: GameSettings.LaunchExperience = .story

    override init(frame: CGRect) {
        super.init(frame: frame)
        translatesAutoresizingMaskIntoConstraints = false
        isHidden = true
        setup()
    }
    required init?(coder: NSCoder) { fatalError("init(coder:) is not used") }

    /// Pass touches outside the compact HUD pills straight through to the game / touch controls.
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

        secondaryLabel.font = .monospacedDigitSystemFont(ofSize: Theme.isCompactPhone ? 9.5 : 10.5, weight: .semibold)
        secondaryLabel.textColor = Theme.secondaryText
        secondaryLabel.lineBreakMode = .byTruncatingTail

        let textStack = UIStackView(arrangedSubviews: [primaryLabel, secondaryLabel])
        textStack.axis = .vertical
        textStack.spacing = 1

        actionsStack.axis = .horizontal
        actionsStack.spacing = Theme.isCompactPhone ? 4 : 6
        actionsStack.alignment = .center

        let mainRow = UIStackView(arrangedSubviews: [badgeDot, textStack, actionsStack])
        mainRow.axis = .horizontal
        mainRow.spacing = Theme.isCompactPhone ? 6 : 9
        mainRow.alignment = .center
        mainRow.translatesAutoresizingMaskIntoConstraints = false
        bar.contentView.addSubview(mainRow)

        // FiveM-only bottom RP status strip (Hunger, Thirst, Radio Frequency, Voice Proximity)
        fivemStatusBar.layer.cornerRadius = 13
        fivemStatusBar.layer.cornerCurve = .continuous
        fivemStatusBar.clipsToBounds = true
        fivemStatusBar.layer.borderWidth = 1
        fivemStatusBar.layer.borderColor = Theme.rpPurple.withAlphaComponent(0.45).cgColor
        fivemStatusBar.isUserInteractionEnabled = false
        fivemStatusBar.isHidden = true
        fivemStatusBar.translatesAutoresizingMaskIntoConstraints = false
        addSubview(fivemStatusBar)

        fivemStatusLabel.font = .monospacedDigitSystemFont(ofSize: Theme.isCompactPhone ? 9.5 : 10.5, weight: .bold)
        fivemStatusLabel.textColor = UIColor(white: 1, alpha: 0.92)
        fivemStatusLabel.textAlignment = .center
        fivemStatusLabel.translatesAutoresizingMaskIntoConstraints = false
        fivemStatusBar.contentView.addSubview(fivemStatusLabel)

        NSLayoutConstraint.activate([
            bar.centerXAnchor.constraint(equalTo: centerXAnchor),
            bar.topAnchor.constraint(equalTo: safeAreaLayoutGuide.topAnchor, constant: Theme.isCompactPhone ? 4 : 6),
            bar.widthAnchor.constraint(lessThanOrEqualTo: safeAreaLayoutGuide.widthAnchor, multiplier: Theme.isPad ? 0.64 : (Theme.isCompactPhone ? 0.80 : 0.74)),

            mainRow.topAnchor.constraint(equalTo: bar.contentView.topAnchor, constant: 5),
            mainRow.bottomAnchor.constraint(equalTo: bar.contentView.bottomAnchor, constant: -5),
            mainRow.leadingAnchor.constraint(equalTo: bar.contentView.leadingAnchor, constant: 10),
            mainRow.trailingAnchor.constraint(equalTo: bar.contentView.trailingAnchor, constant: -7),

            fivemStatusBar.centerXAnchor.constraint(equalTo: centerXAnchor),
            fivemStatusBar.bottomAnchor.constraint(equalTo: safeAreaLayoutGuide.bottomAnchor, constant: Theme.isCompactPhone ? -4 : -8),
            fivemStatusLabel.topAnchor.constraint(equalTo: fivemStatusBar.contentView.topAnchor, constant: 4),
            fivemStatusLabel.bottomAnchor.constraint(equalTo: fivemStatusBar.contentView.bottomAnchor, constant: -4),
            fivemStatusLabel.leadingAnchor.constraint(equalTo: fivemStatusBar.contentView.leadingAnchor, constant: 11),
            fivemStatusLabel.trailingAnchor.constraint(equalTo: fivemStatusBar.contentView.trailingAnchor, constant: -11),
        ])
    }

    func configure(for experience: GameSettings.LaunchExperience) {
        mode = experience
        actionsStack.arrangedSubviews.forEach { $0.removeFromSuperview() }
        switch experience {
        case .story:
            isHidden = true
            fivemStatusBar.isHidden = true
        case .online:
            // Online keeps the original GTA V smartphone untouched; only shows mission controls here.
            isHidden = false
            fivemStatusBar.isHidden = true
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
            // FiveM RP: completely distinct FiveM HUD + custom FiveM Map + FiveM Smartphone OS!
            isHidden = false
            fivemStatusBar.isHidden = false
            let gang = FiveMGang.byID(GameSettings.shared.rpGangID)
            badgeDot.backgroundColor = gang.color
            actionsStack.addArrangedSubview(makeMiniButton(AppLanguage.tr(ar: "نقال 5M", en: "5M Phone"), symbol: "iphone.gen3", tint: Theme.rpPurple) { [weak self] in
                self?.onOpenPhone?()
            })
            actionsStack.addArrangedSubview(makeMiniButton(AppLanguage.tr(ar: "خريطة RP", en: "RP Map"), symbol: "map.fill", tint: Theme.vipEmerald) { [weak self] in
                self?.onOpenRPMap?()
            })
            actionsStack.addArrangedSubview(makeMiniButton(AppLanguage.tr(ar: "كراجي", en: "Garage"), symbol: "car.fill") { [weak self] in
                self?.onQuickCar?()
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
            primaryLabel.text = "\(s.selectedServerName) · [\(gang.tag)] \(s.rpCharacterName) · $\(Self.fmt(total))"
            if let job = activeJob {
                if let pos = playerPos {
                    let dist = Int(hypot(Double(pos.0 - job.targetX), Double(pos.1 - job.targetY)))
                    secondaryLabel.text = AppLanguage.tr(ar: "عقد RP: \(job.title) · \(dist)m · +$\(Self.fmt(job.reward))",
                                                         en: "RP Contract: \(job.title) · \(dist)m · +$\(Self.fmt(job.reward))")
                } else {
                    secondaryLabel.text = "\(job.title) · +$\(Self.fmt(job.reward))"
                }
            } else {
                secondaryLabel.text = AppLanguage.tr(ar: "\(gang.name) · ID: \(s.rpCitizenID)",
                                                     en: "\(gang.name) · ID: \(s.rpCitizenID)")
            }
            let voice = [
                AppLanguage.tr(ar: "همس", en: "Whisper"),
                AppLanguage.tr(ar: "عادي", en: "Normal"),
                AppLanguage.tr(ar: "صراخ", en: "Shout"),
            ][s.rpVoiceMode]
            fivemStatusLabel.text = "🍔 96%  ·  💧 92%  ·  📻 \(s.rpRadioMHz)  ·  🎙 \(voice)"
        }
    }

    private func makeMiniButton(_ title: String, symbol: String, tint: UIColor = UIColor(white: 1, alpha: 0.16), action: @escaping () -> Void) -> UIButton {
        var cfg = UIButton.Configuration.filled()
        cfg.title = title
        cfg.image = UIImage(systemName: symbol, withConfiguration: UIImage.SymbolConfiguration(pointSize: 10, weight: .bold))
        cfg.imagePadding = 4
        cfg.cornerStyle = .capsule
        cfg.baseBackgroundColor = tint
        cfg.baseForegroundColor = .white
        cfg.contentInsets = NSDirectionalEdgeInsets(top: 5, leading: Theme.isCompactPhone ? 7 : 9, bottom: 5, trailing: Theme.isCompactPhone ? 7 : 9)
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

// MARK: - Distinct FiveM Pro OS Smartphone (ONLY in Real Life RP Mode)

final class FiveMPhoneViewController: UIViewController {
    enum AppScreen {
        case home, gangs, garage, bank, birdy, jobs, radio, idCard, emergency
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
    private let wallpaperGradient = GradientView(
        colors: [
            UIColor(red: 0.11, green: 0.06, blue: 0.22, alpha: 1),
            UIColor(red: 0.05, green: 0.06, blue: 0.12, alpha: 1),
            UIColor(red: 0.03, green: 0.09, blue: 0.14, alpha: 1),
        ],
        locations: [0, 0.52, 1],
        horizontal: false
    )
    private let statusBarLabel = UILabel()
    private let navTitleLabel = UILabel()
    private let backButton = UIButton(type: .system)
    private let contentScroll = UIScrollView()
    private let contentStack = UIStackView()
    private let toastLabel = UILabel()
    private var currentScreen: AppScreen = .home
    private var selectedGarageCategory: FiveMVehicle.Category = .supercar

    private static var cityTweets: [(author: String, handle: String, body: String)] = [
        ("شرطة لوس سانتوس LSPD", "@LSPD_RP", "تحذير أمني: مطاردة عالية السرعة في وسط المدينة قرب برج ميز بنك!"),
        ("عصابة فاميليز", "@GroveStreet_GSF", "شارع غروف تحت السيطرة الكاملة — التجمع بالكراج الليلة."),
        ("معرض فاينوود VIP", "@LS_Motors", "وصول شحنة سوبر كارز جديدة (Zentorno / T20 / Adder) متوفرة الآن بالكراج!"),
    ]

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
        dimView.backgroundColor = UIColor.black.withAlphaComponent(0.50)
        dimView.translatesAutoresizingMaskIntoConstraints = false
        dimView.addGestureRecognizer(UITapGestureRecognizer(target: self, action: #selector(closePhone)))
        view.addSubview(dimView)

        // Distinct FiveM Pro OS titanium-violet smartphone chassis (completely different from GTA V's original phone)
        phoneShell.backgroundColor = UIColor(red: 0.10, green: 0.09, blue: 0.16, alpha: 1)
        phoneShell.layer.cornerRadius = Theme.isCompactPhone ? 28 : 34
        phoneShell.layer.cornerCurve = .continuous
        phoneShell.layer.borderWidth = 2.6
        phoneShell.layer.borderColor = Theme.rpPurple.withAlphaComponent(0.75).cgColor
        phoneShell.layer.shadowColor = Theme.rpPurple.cgColor
        phoneShell.layer.shadowOpacity = 0.35
        phoneShell.layer.shadowRadius = 22
        phoneShell.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(phoneShell)

        screenView.backgroundColor = Theme.night
        screenView.layer.cornerRadius = Theme.isCompactPhone ? 22 : 28
        screenView.layer.cornerCurve = .continuous
        screenView.clipsToBounds = true
        screenView.translatesAutoresizingMaskIntoConstraints = false
        phoneShell.addSubview(screenView)

        wallpaperGradient.translatesAutoresizingMaskIntoConstraints = false
        screenView.addSubview(wallpaperGradient)

        // Dynamic Island
        let island = UIView()
        island.backgroundColor = .black
        island.layer.cornerRadius = 7.5
        island.translatesAutoresizingMaskIntoConstraints = false
        screenView.addSubview(island)

        let formatter = DateFormatter()
        formatter.dateFormat = "HH:mm"
        statusBarLabel.text = "\(formatter.string(from: Date())) · 5M OS"
        statusBarLabel.font = .monospacedDigitSystemFont(ofSize: 9.5, weight: .bold)
        statusBarLabel.textColor = UIColor(white: 1, alpha: 0.88)
        statusBarLabel.translatesAutoresizingMaskIntoConstraints = false
        screenView.addSubview(statusBarLabel)

        let closeBtn = UIButton(type: .system)
        closeBtn.setImage(UIImage(systemName: "xmark.circle.fill", withConfiguration: UIImage.SymbolConfiguration(pointSize: 17, weight: .semibold)), for: .normal)
        closeBtn.tintColor = UIColor(white: 1, alpha: 0.78)
        closeBtn.translatesAutoresizingMaskIntoConstraints = false
        closeBtn.addAction(UIAction { [weak self] _ in self?.closePhone() }, for: .touchUpInside)
        screenView.addSubview(closeBtn)

        backButton.setImage(UIImage(systemName: "chevron.backward", withConfiguration: UIImage.SymbolConfiguration(pointSize: 13, weight: .bold)), for: .normal)
        backButton.setTitle(AppLanguage.tr(ar: " الرئيسية", en: " Home"), for: .normal)
        backButton.tintColor = .white
        backButton.titleLabel?.font = Theme.body(12, .bold)
        backButton.translatesAutoresizingMaskIntoConstraints = false
        backButton.addAction(UIAction { [weak self] _ in self?.navigate(to: .home) }, for: .touchUpInside)
        screenView.addSubview(backButton)

        navTitleLabel.font = Theme.display(15.5, .heavy)
        navTitleLabel.textColor = .white
        navTitleLabel.textAlignment = .center
        navTitleLabel.translatesAutoresizingMaskIntoConstraints = false
        screenView.addSubview(navTitleLabel)

        contentScroll.showsVerticalScrollIndicator = false
        contentScroll.alwaysBounceVertical = true
        contentScroll.translatesAutoresizingMaskIntoConstraints = false
        screenView.addSubview(contentScroll)

        contentStack.axis = .vertical
        contentStack.spacing = Theme.isCompactPhone ? 7 : 9
        contentStack.translatesAutoresizingMaskIntoConstraints = false
        contentScroll.addSubview(contentStack)

        toastLabel.font = Theme.body(11, .bold)
        toastLabel.textColor = .black
        toastLabel.backgroundColor = Theme.vipEmerald
        toastLabel.textAlignment = .center
        toastLabel.layer.cornerRadius = 10
        toastLabel.clipsToBounds = true
        toastLabel.isHidden = true
        toastLabel.translatesAutoresizingMaskIntoConstraints = false
        screenView.addSubview(toastLabel)

        let homeIndicator = UIView()
        homeIndicator.backgroundColor = UIColor(white: 1, alpha: 0.45)
        homeIndicator.layer.cornerRadius = 2
        homeIndicator.translatesAutoresizingMaskIntoConstraints = false
        screenView.addSubview(homeIndicator)

        // Adapts cleanly from iPhone 8 (667x375pt) & iPad 9th Gen (1080x810pt) up to Pro Max / iPad Pro
        let phoneW: CGFloat = Theme.isPad ? 395 : (Theme.isCompactPhone ? 286 : 322)
        let safe = view.safeAreaLayoutGuide
        NSLayoutConstraint.activate([
            dimView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            dimView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            dimView.topAnchor.constraint(equalTo: view.topAnchor),
            dimView.bottomAnchor.constraint(equalTo: view.bottomAnchor),

            phoneShell.trailingAnchor.constraint(equalTo: safe.trailingAnchor, constant: Theme.isPad ? -28 : (Theme.isCompactPhone ? -10 : -16)),
            phoneShell.topAnchor.constraint(equalTo: safe.topAnchor, constant: Theme.isCompactPhone ? 6 : 10),
            phoneShell.bottomAnchor.constraint(equalTo: safe.bottomAnchor, constant: Theme.isCompactPhone ? -6 : -10),
            phoneShell.widthAnchor.constraint(equalToConstant: phoneW),

            screenView.topAnchor.constraint(equalTo: phoneShell.topAnchor, constant: 6),
            screenView.bottomAnchor.constraint(equalTo: phoneShell.bottomAnchor, constant: -6),
            screenView.leadingAnchor.constraint(equalTo: phoneShell.leadingAnchor, constant: 6),
            screenView.trailingAnchor.constraint(equalTo: phoneShell.trailingAnchor, constant: -6),

            wallpaperGradient.leadingAnchor.constraint(equalTo: screenView.leadingAnchor),
            wallpaperGradient.trailingAnchor.constraint(equalTo: screenView.trailingAnchor),
            wallpaperGradient.topAnchor.constraint(equalTo: screenView.topAnchor),
            wallpaperGradient.bottomAnchor.constraint(equalTo: screenView.bottomAnchor),

            island.topAnchor.constraint(equalTo: screenView.topAnchor, constant: 7),
            island.centerXAnchor.constraint(equalTo: screenView.centerXAnchor),
            island.widthAnchor.constraint(equalToConstant: 68),
            island.heightAnchor.constraint(equalToConstant: 15),

            statusBarLabel.leadingAnchor.constraint(equalTo: screenView.leadingAnchor, constant: 12),
            statusBarLabel.centerYAnchor.constraint(equalTo: island.centerYAnchor),

            closeBtn.trailingAnchor.constraint(equalTo: screenView.trailingAnchor, constant: -10),
            closeBtn.centerYAnchor.constraint(equalTo: island.centerYAnchor),

            backButton.topAnchor.constraint(equalTo: island.bottomAnchor, constant: 8),
            backButton.leadingAnchor.constraint(equalTo: screenView.leadingAnchor, constant: 10),

            navTitleLabel.centerYAnchor.constraint(equalTo: backButton.centerYAnchor),
            navTitleLabel.centerXAnchor.constraint(equalTo: screenView.centerXAnchor),

            toastLabel.topAnchor.constraint(equalTo: backButton.bottomAnchor, constant: 4),
            toastLabel.leadingAnchor.constraint(equalTo: screenView.leadingAnchor, constant: 14),
            toastLabel.trailingAnchor.constraint(equalTo: screenView.trailingAnchor, constant: -14),
            toastLabel.heightAnchor.constraint(equalToConstant: 23),

            contentScroll.topAnchor.constraint(equalTo: backButton.bottomAnchor, constant: 8),
            contentScroll.leadingAnchor.constraint(equalTo: screenView.leadingAnchor, constant: 10),
            contentScroll.trailingAnchor.constraint(equalTo: screenView.trailingAnchor, constant: -10),
            contentScroll.bottomAnchor.constraint(equalTo: homeIndicator.topAnchor, constant: -6),

            contentStack.topAnchor.constraint(equalTo: contentScroll.contentLayoutGuide.topAnchor),
            contentStack.bottomAnchor.constraint(equalTo: contentScroll.contentLayoutGuide.bottomAnchor),
            contentStack.leadingAnchor.constraint(equalTo: contentScroll.contentLayoutGuide.leadingAnchor),
            contentStack.trailingAnchor.constraint(equalTo: contentScroll.contentLayoutGuide.trailingAnchor),
            contentStack.widthAnchor.constraint(equalTo: contentScroll.frameLayoutGuide.widthAnchor),

            homeIndicator.bottomAnchor.constraint(equalTo: screenView.bottomAnchor, constant: -5),
            homeIndicator.centerXAnchor.constraint(equalTo: screenView.centerXAnchor),
            homeIndicator.widthAnchor.constraint(equalToConstant: 90),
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
            navTitleLabel.text = AppLanguage.tr(ar: "نقال FiveM Pro", en: "FiveM Pro OS")
            buildHomeScreen()
        case .gangs:
            navTitleLabel.text = AppLanguage.tr(ar: "العصابات والفصائل", en: "Gangs & Factions")
            buildGangsScreen()
        case .garage:
            navTitleLabel.text = AppLanguage.tr(ar: "الكراج والمعرض", en: "Garage & Dealer")
            buildGarageScreen()
        case .bank:
            navTitleLabel.text = AppLanguage.tr(ar: "بنك ميز RP", en: "Maze Bank RP")
            buildBankScreen()
        case .birdy:
            navTitleLabel.text = AppLanguage.tr(ar: "أخبار المدينة · Birdy", en: "Birdy City Feed")
            buildBirdyScreen()
        case .jobs:
            navTitleLabel.text = AppLanguage.tr(ar: "الوظائف والمهام", en: "RP Contracts")
            buildJobsScreen()
        case .radio:
            navTitleLabel.text = AppLanguage.tr(ar: "الراديو واللاسلكي", en: "FiveM Radio")
            buildRadioScreen()
        case .idCard:
            navTitleLabel.text = AppLanguage.tr(ar: "الهوية والجواز", en: "Citizen ID Card")
            buildIDCardScreen()
        case .emergency:
            navTitleLabel.text = AppLanguage.tr(ar: "911 والواقعية", en: "911 & Realism")
            buildEmergencyScreen()
        }
    }

    private func buildHomeScreen() {
        let s = GameSettings.shared
        let gang = FiveMGang.byID(s.rpGangID)

        // FiveM RP Status Widget Card
        let idCard = UIView()
        idCard.backgroundColor = UIColor(white: 1, alpha: 0.09)
        idCard.layer.cornerRadius = 15
        idCard.layer.borderWidth = 1
        idCard.layer.borderColor = gang.color.withAlphaComponent(0.6).cgColor

        let nameLbl = UILabel()
        nameLbl.text = "\(s.rpCharacterName) · [\(gang.tag)]"
        nameLbl.font = Theme.display(13.5, .bold)
        nameLbl.textColor = .white

        let subLbl = UILabel()
        subLbl.text = "\(gang.name) · $\(InGameModeOverlayView.fmt(s.rpBankBalance + s.rpCashBalance)) · 📻 \(s.rpRadioMHz)"
        subLbl.font = Theme.body(10.5, .semibold)
        subLbl.textColor = gang.color

        let stack = UIStackView(arrangedSubviews: [nameLbl, subLbl])
        stack.axis = .vertical
        stack.spacing = 2
        stack.translatesAutoresizingMaskIntoConstraints = false
        idCard.addSubview(stack)
        NSLayoutConstraint.activate([
            stack.topAnchor.constraint(equalTo: idCard.topAnchor, constant: 9),
            stack.bottomAnchor.constraint(equalTo: idCard.bottomAnchor, constant: -9),
            stack.leadingAnchor.constraint(equalTo: idCard.leadingAnchor, constant: 11),
            stack.trailingAnchor.constraint(equalTo: idCard.trailingAnchor, constant: -11),
        ])
        contentStack.addArrangedSubview(idCard)

        // 2x4 FiveM Pro OS App Grid (8 authentic FiveM RP apps)
        let apps: [(String, String, UIColor, AppScreen)] = [
            (AppLanguage.tr(ar: "العصابات", en: "Gangs"), "person.3.fill", Theme.rpPurple, .gangs),
            (AppLanguage.tr(ar: "الكراج والسيارات", en: "Garage"), "car.2.fill", Theme.hudBlue, .garage),
            (AppLanguage.tr(ar: "بنك ميز", en: "Maze Bank"), "banknote.fill", Theme.vipEmerald, .bank),
            (AppLanguage.tr(ar: "أخبار المدينة", en: "Birdy RP"), "bubble.left.and.bubble.right.fill", UIColor.systemCyan, .birdy),
            (AppLanguage.tr(ar: "المهام والعقود", en: "Contracts"), "flag.checkered", UIColor.systemOrange, .jobs),
            (AppLanguage.tr(ar: "اللاسلكي MHz", en: "Radio"), "antenna.radiowaves.left.and.right", UIColor.systemIndigo, .radio),
            (AppLanguage.tr(ar: "الهوية والجواز", en: "ID Card"), "person.text.rectangle.fill", UIColor.systemPink, .idCard),
            (AppLanguage.tr(ar: "911 والواقعية", en: "911 / Weather"), "star.circle.fill", UIColor.systemRed, .emergency),
        ]

        for rowIdx in stride(from: 0, to: apps.count, by: 2) {
            let row = UIStackView()
            row.axis = .horizontal
            row.spacing = 8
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
        let cats = FiveMVehicle.Category.allCases
        for chunk in [Array(cats.prefix(3)), Array(cats.dropFirst(3))] {
            let row = UIStackView()
            row.axis = .horizontal
            row.spacing = 5
            row.distribution = .fillEqually
            for c in chunk {
                var cfg = UIButton.Configuration.filled()
                cfg.title = c.title
                cfg.cornerStyle = .medium
                let active = (c == selectedGarageCategory)
                cfg.baseBackgroundColor = active ? .white : UIColor(white: 1, alpha: 0.11)
                cfg.baseForegroundColor = active ? .black : .white
                cfg.contentInsets = NSDirectionalEdgeInsets(top: 5, leading: 3, bottom: 5, trailing: 3)
                cfg.titleTextAttributesTransformer = UIConfigurationTextAttributesTransformer { a in
                    var a = a; a.font = Theme.body(10, .bold); return a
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
                ? AppLanguage.tr(ar: "مملوكة في الكراج · اضغط للاستدعاء أمامك", en: "Owned in Garage · Tap to Deliver")
                : AppLanguage.tr(ar: "السعر $\(InGameModeOverlayView.fmt(car.price)) · شراء من رصيد البنك", en: "Price $\(InGameModeOverlayView.fmt(car.price)) · Buy from Maze Bank")
            addPhoneButton(title: car.name, subtitle: subtitle, color: isOwned ? Theme.vipEmerald : Theme.hudBlue, filled: false) { [weak self] in
                guard let self else { return }
                var list = GameSettings.shared.rpOwnedCars
                if !list.contains(car.model) && car.price > 0 {
                    guard GameSettings.shared.rpBankBalance >= car.price else {
                        self.showToast(AppLanguage.tr(ar: "رصيد البنك غير كافٍ! أنجز مهام RP لجمع المال", en: "Not enough bank funds! Complete RP jobs first"))
                        return
                    }
                    GameSettings.shared.rpBankBalance -= car.price
                    list.append(car.model)
                    GameSettings.shared.rpOwnedCars = list
                    let total = Int32(min(GameSettings.shared.rpBankBalance + GameSettings.shared.rpCashBalance, Int(Int32.max)))
                    self.onSyncCash?(total)
                }
                self.dismiss(animated: true) { self.onSpawnVehicle?(car) }
            }
        }
    }

    private func buildBankScreen() {
        let s = GameSettings.shared
        addPhoneButton(
            title: AppLanguage.tr(ar: "رصيد البنك: $\(InGameModeOverlayView.fmt(s.rpBankBalance))", en: "Bank: $\(InGameModeOverlayView.fmt(s.rpBankBalance))"),
            subtitle: AppLanguage.tr(ar: "الكاش: $\(InGameModeOverlayView.fmt(s.rpCashBalance)) · اضغط لمزامنة الفلوس داخل اللعبة", en: "Cash: $\(InGameModeOverlayView.fmt(s.rpCashBalance)) · Tap to Sync In-Game"),
            color: Theme.vipEmerald,
            filled: true
        ) { [weak self] in
            let total = Int32(min(s.rpBankBalance + s.rpCashBalance, Int(Int32.max)))
            self?.onSyncCash?(total)
            self?.showToast(AppLanguage.tr(ar: "تمت مزامنة الفلوس ✓", en: "Cash synced ✓"))
        }

        addPhoneButton(title: AppLanguage.tr(ar: "استلام راتب الوظيفة (+$15,000)", en: "Collect RP Salary (+$15,000)"),
                       subtitle: AppLanguage.tr(ar: "إيداع راتب الوظيفة الرسمي في بنك ميز", en: "Official RP paycheck deposit"),
                       color: Theme.hudBlue, filled: false) { [weak self] in
            GameSettings.shared.rpBankBalance += 15_000
            self?.onSyncCash?(Int32(min(GameSettings.shared.rpBankBalance + GameSettings.shared.rpCashBalance, Int(Int32.max))))
            self?.showToast("+$15,000 ✓")
            self?.navigate(to: .bank)
        }
    }

    private func buildBirdyScreen() {
        addPhoneButton(
            title: AppLanguage.tr(ar: "+ نشر تغريدة في المدينة (Birdy RP)", en: "+ Post City Tweet"),
            subtitle: AppLanguage.tr(ar: "أرسل إعلاناً أو نداء عصابة لكل لوس سانتوس", en: "Broadcast a message to Los Santos RP"),
            color: .systemCyan,
            filled: true
        ) { [weak self] in
            let alert = UIAlertController(
                title: AppLanguage.tr(ar: "تغريدة جديدة · Birdy RP", en: "New Birdy RP Post"),
                message: nil,
                preferredStyle: .alert
            )
            alert.addTextField { $0.placeholder = AppLanguage.tr(ar: "اكتب رسالتك هنا...", en: "Type your RP message...") }
            alert.addAction(UIAlertAction(title: AppLanguage.tr(ar: "إلغاء", en: "Cancel"), style: .cancel))
            alert.addAction(UIAlertAction(title: AppLanguage.tr(ar: "نشر", en: "Post"), style: .default) { _ in
                let text = (alert.textFields?.first?.text ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
                guard !text.isEmpty else { return }
                let s = GameSettings.shared
                let gang = FiveMGang.byID(s.rpGangID)
                Self.cityTweets.insert((s.rpCharacterName, "@\(gang.tag)_RP", text), at: 0)
                self?.showToast(AppLanguage.tr(ar: "تم النشر في أخبار المدينة ✓", en: "Posted to City Feed ✓"))
                self?.navigate(to: .birdy)
            })
            self?.present(alert, animated: true)
        }

        for tweet in Self.cityTweets {
            addPhoneButton(title: "\(tweet.author)  \(tweet.handle)", subtitle: tweet.body, color: .systemCyan, filled: false) {}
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

        // Real Los Santos RP Map GPS Landmarks (navigate to LSPD, Dealership, Bank, Gangs, Hospital, LSIA, Docks)
        var nameBuf = [CChar](repeating: 0, count: 64), pos: (Float, Float, Float) = (0, 0, 0), replay: Int32 = -1
        let hasPos = withUnsafeMutablePointer(to: &pos) {
            $0.withMemoryRebound(to: Float.self, capacity: 3) { PGStoryContext(&nameBuf, nameBuf.count, $0, &replay) }
        }
        for zone in RPMapZone.all {
            let distText: String
            if hasPos {
                let d = Int(hypot(Double(pos.0 - zone.x), Double(pos.1 - zone.y)))
                distText = AppLanguage.tr(ar: " · المسافة: \(d)m", en: " · \(d)m away")
            } else {
                distText = ""
            }
            addPhoneButton(
                title: "📍 \(zone.title)\(distText)",
                subtitle: zone.detail,
                color: zone.color,
                filled: false
            ) { [weak self] in
                let navJob = FiveMJob(id: "gps_\(zone.titleEn)", titleAr: "وجهة GPS: \(zone.titleAr)", titleEn: "GPS: \(zone.titleEn)",
                                      descAr: zone.detailAr, descEn: zone.detailEn, reward: 5_000,
                                      targetX: zone.x, targetY: zone.y, symbol: zone.symbol)
                self?.activeJob = navJob
                self?.onStartJob?(navJob)
                self?.dismiss(animated: true)
            }
        }
    }

    private func buildRadioScreen() {
        let s = GameSettings.shared
        let voices = [
            AppLanguage.tr(ar: "همس (2m)", en: "Whisper (2m)"),
            AppLanguage.tr(ar: "عادي (8m)", en: "Normal (8m)"),
            AppLanguage.tr(ar: "صراخ (20m)", en: "Shout (20m)"),
        ]
        addPhoneButton(
            title: AppLanguage.tr(ar: "مدى الصوت: \(voices[s.rpVoiceMode])", en: "Voice Range: \(voices[s.rpVoiceMode])"),
            subtitle: AppLanguage.tr(ar: "اضغط للتبديل بين همس / عادي / صراخ", en: "Tap to cycle Whisper / Normal / Shout"),
            color: .systemIndigo,
            filled: true
        ) { [weak self] in
            GameSettings.shared.rpVoiceMode = (GameSettings.shared.rpVoiceMode + 1) % 3
            self?.onGangChanged?(FiveMGang.byID(GameSettings.shared.rpGangID))
            self?.showToast(AppLanguage.tr(ar: "تم تغيير مدى الصوت ✓", en: "Voice range updated ✓"))
            self?.navigate(to: .radio)
        }

        let channels: [(String, String)] = [
            ("91.1 MHz", AppLanguage.tr(ar: "موجة شرطة لوس سانتوس LSPD", en: "LSPD Police Dispatch")),
            ("104.5 MHz", AppLanguage.tr(ar: "موجة عصابة فاميليز GSF", en: "Grove Street Families")),
            ("208.0 MHz", AppLanguage.tr(ar: "موجة عصابة بالاس Ballas", en: "East Side Ballas")),
            ("404.0 MHz", AppLanguage.tr(ar: "موجة المافيا السرية", en: "Cartel Mafia Encrypted")),
            ("77.7 MHz", AppLanguage.tr(ar: "الموجة العامة للمدينة", en: "Los Santos Public Channel")),
        ]
        for ch in channels {
            let active = s.rpRadioMHz == ch.0
            addPhoneButton(title: "📻 \(ch.0)" + (active ? " ✓" : ""), subtitle: ch.1, color: active ? Theme.vipEmerald : .systemIndigo, filled: false) { [weak self] in
                GameSettings.shared.rpRadioMHz = ch.0
                self?.onGangChanged?(FiveMGang.byID(GameSettings.shared.rpGangID))
                self?.showToast(AppLanguage.tr(ar: "تم الاتصال بموجة \(ch.0) ✓", en: "Connected to \(ch.0) ✓"))
                self?.navigate(to: .radio)
            }
        }
    }

    private func buildIDCardScreen() {
        let s = GameSettings.shared
        let gang = FiveMGang.byID(s.rpGangID)
        addPhoneButton(
            title: "🪪 \(s.rpCharacterName)",
            subtitle: AppLanguage.tr(ar: "رقم الهوية: \(s.rpCitizenID)\nالفصيل: \(gang.name) [\(gang.tag)]\nرخصة القيادة: سارية ✓ · رخصة السلاح: VIP ✓",
                                     en: "Citizen ID: \(s.rpCitizenID)\nFaction: \(gang.name) [\(gang.tag)]\nDriver License: Valid ✓ · Weapon Permit: VIP ✓"),
            color: gang.color,
            filled: false
        ) {}

        addPhoneButton(
            title: AppLanguage.tr(ar: "تعديل اسم الشخصية بالهوية", en: "Edit RP Character Name"),
            subtitle: AppLanguage.tr(ar: "غيّر اسمك داخل سرفر الحياة الواقعية فوراً", en: "Change your FiveM RP identity name"),
            color: .systemPink,
            filled: true
        ) { [weak self] in
            let alert = UIAlertController(
                title: AppLanguage.tr(ar: "اسم شخصية الحياة الواقعية", en: "RP Character Name"),
                message: nil,
                preferredStyle: .alert
            )
            alert.addTextField { $0.text = GameSettings.shared.rpCharacterName }
            alert.addAction(UIAlertAction(title: AppLanguage.tr(ar: "إلغاء", en: "Cancel"), style: .cancel))
            alert.addAction(UIAlertAction(title: AppLanguage.tr(ar: "حفظ", en: "Save"), style: .default) { _ in
                let name = (alert.textFields?.first?.text ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
                if !name.isEmpty {
                    GameSettings.shared.rpCharacterName = name
                    self?.onGangChanged?(FiveMGang.byID(GameSettings.shared.rpGangID))
                    self?.showToast(AppLanguage.tr(ar: "تم تحديث الهوية ✓", en: "ID Updated ✓"))
                    self?.navigate(to: .idCard)
                }
            })
            self?.present(alert, animated: true)
        }
    }

    private func buildEmergencyScreen() {
        addPhoneButton(title: AppLanguage.tr(ar: "طلب ميكانيكي 911 (تصليح السيارة)", en: "Call 911 Mechanic (Repair)"),
                       subtitle: AppLanguage.tr(ar: "خدمة تصليح وتنظيف رسمية لسيارتك ($1,500)", en: "Official RP roadside mechanic ($1,500)"),
                       color: Theme.hudBlue, filled: true) { [weak self] in
            if GameSettings.shared.rpBankBalance >= 1_500 {
                GameSettings.shared.rpBankBalance -= 1_500
            }
            self?.dismiss(animated: true) {
                self?.onNativeCheat?(NativeCheatAction(title: "Repair vehicle", command: PGCheatRepairVehicle))
            }
        }
        addPhoneButton(title: AppLanguage.tr(ar: "طلب إسعاف EMS (علاج فوري)", en: "Call EMS Ambulance"),
                       subtitle: AppLanguage.tr(ar: "إسعاف طبي رسمي في موقعك ($2,000)", en: "Official EMS medical treatment ($2,000)"),
                       color: Theme.vipEmerald, filled: false) { [weak self] in
            if GameSettings.shared.rpBankBalance >= 2_000 {
                GameSettings.shared.rpBankBalance -= 2_000
            }
            if let heal = StoryCheats.all.first(where: { $0.title == "Health and armor" }) {
                self?.dismiss(animated: true) { self?.onStoryCheat?(heal) }
            }
        }
        let scenes: [(String, Int32, Int32)] = [
            (AppLanguage.tr(ar: "أجواء غروب ذهبي واقعي (18:00)", en: "Golden Sunset Realism (18:00)"), 18, 1),
            (AppLanguage.tr(ar: "ليل ممطر واقعي انعكاسات (22:00)", en: "Rainy Night Realism (22:00)"), 22, 4),
            (AppLanguage.tr(ar: "نهار صافي فائق (12:00)", en: "Crisp Daylight (12:00)"), 12, 0),
        ]
        for sc in scenes {
            addPhoneButton(title: sc.0, subtitle: AppLanguage.tr(ar: "تغيير فوري لأجواء المدينة", en: "Apply live city atmosphere"), color: .systemTeal, filled: false) { [weak self] in
                self?.dismiss(animated: true) {
                    self?.onNativeCheat?(NativeCheatAction(title: sc.0, command: PGCheatSetWeather, value: sc.2))
                    DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) { _ = PGQueueCheat(PGCheatSetTime, sc.1) }
                }
            }
        }
    }

    private func makeAppTile(title: String, symbol: String, color: UIColor, action: @escaping () -> Void) -> UIControl {
        let tile = UIControl()
        tile.backgroundColor = UIColor(white: 1, alpha: 0.085)
        tile.layer.cornerRadius = 14
        tile.layer.borderWidth = 1
        tile.layer.borderColor = UIColor(white: 1, alpha: 0.12).cgColor

        let badge = UIView()
        badge.backgroundColor = color
        badge.layer.cornerRadius = 11
        badge.isUserInteractionEnabled = false
        badge.translatesAutoresizingMaskIntoConstraints = false

        let iconSize: CGFloat = Theme.isCompactPhone ? 15 : 17
        let icon = UIImageView(image: UIImage(systemName: symbol, withConfiguration: UIImage.SymbolConfiguration(pointSize: iconSize, weight: .bold)))
        icon.tintColor = .white
        icon.contentMode = .scaleAspectFit
        icon.translatesAutoresizingMaskIntoConstraints = false
        badge.addSubview(icon)

        let lbl = UILabel()
        lbl.text = title
        lbl.font = Theme.body(11, .bold)
        lbl.textColor = .white
        lbl.textAlignment = .center
        lbl.adjustsFontSizeToFitWidth = true
        lbl.minimumScaleFactor = 0.72
        lbl.isUserInteractionEnabled = false
        lbl.translatesAutoresizingMaskIntoConstraints = false

        tile.addSubview(badge)
        tile.addSubview(lbl)
        let tileH: CGFloat = Theme.isCompactPhone ? 64 : 74
        let badgeSide: CGFloat = Theme.isCompactPhone ? 32 : 36
        NSLayoutConstraint.activate([
            tile.heightAnchor.constraint(equalToConstant: tileH),
            badge.topAnchor.constraint(equalTo: tile.topAnchor, constant: Theme.isCompactPhone ? 7 : 9),
            badge.centerXAnchor.constraint(equalTo: tile.centerXAnchor),
            badge.widthAnchor.constraint(equalToConstant: badgeSide),
            badge.heightAnchor.constraint(equalToConstant: badgeSide),
            icon.centerXAnchor.constraint(equalTo: badge.centerXAnchor),
            icon.centerYAnchor.constraint(equalTo: badge.centerYAnchor),
            lbl.topAnchor.constraint(equalTo: badge.bottomAnchor, constant: 5),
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
        card.layer.borderColor = (filled ? color : color.withAlphaComponent(0.38)).cgColor

        let tLbl = UILabel()
        tLbl.text = title
        tLbl.font = Theme.body(12.5, .bold)
        tLbl.textColor = filled ? .black : .white
        tLbl.textAlignment = AppLanguage.isArabic ? .right : .left
        tLbl.numberOfLines = 2

        let sLbl = UILabel()
        sLbl.text = subtitle
        sLbl.font = Theme.body(10.5, .regular)
        sLbl.textColor = filled ? UIColor.black.withAlphaComponent(0.75) : Theme.secondaryText
        sLbl.textAlignment = AppLanguage.isArabic ? .right : .left
        sLbl.numberOfLines = 4

        let st = UIStackView(arrangedSubviews: [tLbl, sLbl])
        st.axis = .vertical
        st.spacing = 2
        st.isUserInteractionEnabled = false
        st.translatesAutoresizingMaskIntoConstraints = false
        card.addSubview(st)
        NSLayoutConstraint.activate([
            st.topAnchor.constraint(equalTo: card.topAnchor, constant: 8),
            st.bottomAnchor.constraint(equalTo: card.bottomAnchor, constant: -8),
            st.leadingAnchor.constraint(equalTo: card.leadingAnchor, constant: 10),
            st.trailingAnchor.constraint(equalTo: card.trailingAnchor, constant: -10),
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

// MARK: - In-Game GTA Online Missions & Heists Hub (Keeps Original GTA V Phone Untouched)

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
        header.font = Theme.display(17, .heavy)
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
            title.font = Theme.body(13.5, .bold)
            title.textColor = active ? Theme.vipEmerald : .white
            title.textAlignment = AppLanguage.isArabic ? .right : .left

            let desc = UILabel()
            desc.text = "\(mission.briefing)\n\(AppLanguage.tr(ar: "المركبة:", en: "Vehicle:")) \(mission.vehicleName)"
            desc.font = Theme.body(11, .regular)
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
            panel.widthAnchor.constraint(equalTo: safe.widthAnchor, multiplier: Theme.isPad ? 0.65 : (Theme.isCompactPhone ? 0.90 : 0.84)),
            panel.heightAnchor.constraint(equalTo: safe.heightAnchor, multiplier: Theme.isCompactPhone ? 0.88 : 0.82),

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

// MARK: - Interactive FiveM Real Life RP Tactical City Map

final class FiveMRPMapViewController: UIViewController {
    var onSetGPS: ((RPMapZone) -> Void)?
    var onOpenGarage: (() -> Void)?

    private var playerPos: (Float, Float, Float)?
    private var selectedZone: RPMapZone = RPMapZone.all[0]
    private var blipButtons: [(zone: RPMapZone, button: UIButton)] = []

    private let mapCanvas = UIView()
    private let playerMarker = UIView()
    private let detailTitle = UILabel()
    private let detailSub = UILabel()
    private let detailCoords = UILabel()
    private let gpsBtn = UIButton(type: .system)

    override var supportedInterfaceOrientations: UIInterfaceOrientationMask { .landscape }

    init(playerPos: (Float, Float, Float)?) {
        self.playerPos = playerPos
        super.init(nibName: nil, bundle: nil)
        modalPresentationStyle = .overFullScreen
        modalTransitionStyle = .crossDissolve
    }

    required init?(coder: NSCoder) { fatalError("init(coder:) is not used") }

    override func viewDidLoad() {
        super.viewDidLoad()
        overrideUserInterfaceStyle = .dark
        view.backgroundColor = UIColor.black.withAlphaComponent(0.76)
        view.semanticContentAttribute = .forceLeftToRight

        let card = UIVisualEffectView(effect: UIBlurEffect(style: .systemChromeMaterialDark))
        card.layer.cornerRadius = 22
        card.layer.cornerCurve = .continuous
        card.clipsToBounds = true
        card.layer.borderWidth = 1.2
        card.layer.borderColor = Theme.rpPurple.withAlphaComponent(0.55).cgColor
        card.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(card)

        // Header
        let header = UILabel()
        header.text = AppLanguage.tr(ar: "خريطة الحياة الواقعية · FiveM San Andreas", en: "FiveM RP City Map · San Andreas")
        header.font = Theme.display(Theme.isCompactPhone ? 15 : 18, .black)
        header.textColor = .white
        header.translatesAutoresizingMaskIntoConstraints = false
        card.contentView.addSubview(header)

        let closeBtn = UIButton(type: .system)
        closeBtn.setImage(UIImage(systemName: "xmark.circle.fill", withConfiguration: UIImage.SymbolConfiguration(pointSize: 22, weight: .bold)), for: .normal)
        closeBtn.tintColor = .white
        closeBtn.translatesAutoresizingMaskIntoConstraints = false
        closeBtn.addAction(UIAction { [weak self] _ in self?.dismiss(animated: true) }, for: .touchUpInside)
        card.contentView.addSubview(closeBtn)

        // Left: Styled FiveM Tactical Map Grid with San Andreas RP Blips
        mapCanvas.backgroundColor = UIColor(red: 0.05, green: 0.08, blue: 0.13, alpha: 1)
        mapCanvas.layer.cornerRadius = 16
        mapCanvas.layer.borderWidth = 1
        mapCanvas.layer.borderColor = UIColor(white: 1, alpha: 0.14).cgColor
        mapCanvas.clipsToBounds = true
        mapCanvas.translatesAutoresizingMaskIntoConstraints = false
        card.contentView.addSubview(mapCanvas)

        // Stylized island silhouette + grid lines inside mapCanvas
        let island = UIView()
        island.backgroundColor = UIColor(red: 0.11, green: 0.15, blue: 0.20, alpha: 1)
        island.layer.cornerRadius = 42
        island.layer.borderWidth = 1.2
        island.layer.borderColor = UIColor(red: 0.25, green: 0.45, blue: 0.65, alpha: 0.45).cgColor
        island.translatesAutoresizingMaskIntoConstraints = false
        mapCanvas.addSubview(island)

        // District labels on the FiveM map
        let districts: [(String, CGFloat, CGFloat)] = [
            ("PALETO BAY", 0.46, 0.14),
            ("SANDY SHORES", 0.68, 0.36),
            ("VINEWOOD", 0.36, 0.56),
            ("LOS SANTOS", 0.52, 0.72),
            ("LSIA", 0.32, 0.86),
        ]
        for (name, rx, ry) in districts {
            let lbl = UILabel()
            lbl.text = name
            lbl.font = .monospacedSystemFont(ofSize: 9, weight: .bold)
            lbl.textColor = UIColor(white: 1, alpha: 0.26)
            lbl.translatesAutoresizingMaskIntoConstraints = false
            mapCanvas.addSubview(lbl)
            NSLayoutConstraint.activate([
                NSLayoutConstraint(item: lbl, attribute: .centerX, relatedBy: .equal, toItem: mapCanvas, attribute: .trailing, multiplier: rx, constant: 0),
                NSLayoutConstraint(item: lbl, attribute: .centerY, relatedBy: .equal, toItem: mapCanvas, attribute: .bottom, multiplier: ry, constant: 0),
            ])
        }

        // Plot all 12 RPMapZone blips using normalized GTA V San Andreas coordinates
        for zone in RPMapZone.all {
            let btn = UIButton(type: .system)
            btn.backgroundColor = zone.color.withAlphaComponent(0.92)
            btn.setImage(UIImage(systemName: zone.symbol, withConfiguration: UIImage.SymbolConfiguration(pointSize: Theme.isCompactPhone ? 10 : 12, weight: .bold)), for: .normal)
            btn.tintColor = .white
            let s: CGFloat = Theme.isCompactPhone ? 24 : 28
            btn.layer.cornerRadius = s / 2
            btn.layer.borderWidth = 1.5
            btn.layer.borderColor = UIColor.white.cgColor
            btn.translatesAutoresizingMaskIntoConstraints = false
            btn.addAction(UIAction { [weak self] _ in self?.selectZone(zone) }, for: .touchUpInside)
            mapCanvas.addSubview(btn)

            let norm = Self.normalize(x: zone.x, y: zone.y)
            NSLayoutConstraint.activate([
                btn.widthAnchor.constraint(equalToConstant: s),
                btn.heightAnchor.constraint(equalToConstant: s),
                NSLayoutConstraint(item: btn, attribute: .centerX, relatedBy: .equal, toItem: mapCanvas, attribute: .trailing, multiplier: norm.x, constant: 0),
                NSLayoutConstraint(item: btn, attribute: .centerY, relatedBy: .equal, toItem: mapCanvas, attribute: .bottom, multiplier: norm.y, constant: 0),
            ])
            blipButtons.append((zone, btn))
        }

        // Live Player Blue Dot
        playerMarker.backgroundColor = UIColor.systemCyan
        playerMarker.layer.cornerRadius = 6
        playerMarker.layer.borderWidth = 2
        playerMarker.layer.borderColor = UIColor.white.cgColor
        playerMarker.translatesAutoresizingMaskIntoConstraints = false
        mapCanvas.addSubview(playerMarker)
        let pNorm = Self.normalize(x: playerPos?.0 ?? -75, y: playerPos?.1 ?? -818)
        NSLayoutConstraint.activate([
            playerMarker.widthAnchor.constraint(equalToConstant: 12),
            playerMarker.heightAnchor.constraint(equalToConstant: 12),
            NSLayoutConstraint(item: playerMarker, attribute: .centerX, relatedBy: .equal, toItem: mapCanvas, attribute: .trailing, multiplier: pNorm.x, constant: 0),
            NSLayoutConstraint(item: playerMarker, attribute: .centerY, relatedBy: .equal, toItem: mapCanvas, attribute: .bottom, multiplier: pNorm.y, constant: 0),
        ])

        // Right: Selected RP Zone Details + Scrollable List of All RP Locations
        let rightPane = UIView()
        rightPane.backgroundColor = UIColor(white: 1, alpha: 0.06)
        rightPane.layer.cornerRadius = 16
        rightPane.layer.borderWidth = 1
        rightPane.layer.borderColor = UIColor(white: 1, alpha: 0.12).cgColor
        rightPane.translatesAutoresizingMaskIntoConstraints = false
        card.contentView.addSubview(rightPane)

        detailTitle.font = Theme.display(Theme.isCompactPhone ? 13.5 : 16, .black)
        detailTitle.textColor = .white
        detailTitle.textAlignment = .right
        detailTitle.translatesAutoresizingMaskIntoConstraints = false
        rightPane.addSubview(detailTitle)

        detailSub.font = Theme.body(Theme.isCompactPhone ? 10.5 : 12, .medium)
        detailSub.textColor = Theme.secondaryText
        detailSub.textAlignment = .right
        detailSub.numberOfLines = 2
        detailSub.translatesAutoresizingMaskIntoConstraints = false
        rightPane.addSubview(detailSub)

        detailCoords.font = .monospacedDigitSystemFont(ofSize: 10.5, weight: .bold)
        detailCoords.textColor = Theme.vipEmerald
        detailCoords.textAlignment = .right
        detailCoords.translatesAutoresizingMaskIntoConstraints = false
        rightPane.addSubview(detailCoords)

        var gpsCfg = UIButton.Configuration.filled()
        gpsCfg.title = AppLanguage.tr(ar: "تعيين GPS للوجهة", en: "Set RP GPS Waypoint")
        gpsCfg.image = UIImage(systemName: "location.fill")
        gpsCfg.imagePadding = 6
        gpsCfg.cornerStyle = .capsule
        gpsCfg.baseBackgroundColor = Theme.rpPurple
        gpsCfg.baseForegroundColor = .white
        gpsCfg.titleTextAttributesTransformer = UIConfigurationTextAttributesTransformer { a in
            var a = a; a.font = Theme.body(12.5, .heavy); return a
        }
        gpsBtn.configuration = gpsCfg
        gpsBtn.translatesAutoresizingMaskIntoConstraints = false
        gpsBtn.addAction(UIAction { [weak self] _ in
            guard let self else { return }
            let zone = self.selectedZone
            let cb = self.onSetGPS
            self.dismiss(animated: true) { cb?(zone) }
        }, for: .touchUpInside)
        rightPane.addSubview(gpsBtn)

        let listScroll = UIScrollView()
        listScroll.translatesAutoresizingMaskIntoConstraints = false
        rightPane.addSubview(listScroll)

        let listStack = UIStackView()
        listStack.axis = .vertical
        listStack.spacing = 6
        listStack.translatesAutoresizingMaskIntoConstraints = false
        listScroll.addSubview(listStack)

        for zone in RPMapZone.all {
            let row = UIButton(type: .system)
            var cfg = UIButton.Configuration.filled()
            cfg.title = zone.title
            cfg.image = UIImage(systemName: zone.symbol)
            cfg.imagePadding = 7
            cfg.baseBackgroundColor = UIColor(white: 1, alpha: 0.08)
            cfg.baseForegroundColor = .white
            cfg.cornerStyle = .medium
            cfg.contentInsets = NSDirectionalEdgeInsets(top: 6, leading: 10, bottom: 6, trailing: 10)
            cfg.titleTextAttributesTransformer = UIConfigurationTextAttributesTransformer { a in
                var a = a; a.font = Theme.body(11.5, .bold); return a
            }
            row.configuration = cfg
            row.contentHorizontalAlignment = .trailing
            row.tintColor = zone.color
            row.addAction(UIAction { [weak self] _ in self?.selectZone(zone) }, for: .touchUpInside)
            listStack.addArrangedSubview(row)
        }

        let safe = view.safeAreaLayoutGuide
        NSLayoutConstraint.activate([
            card.centerXAnchor.constraint(equalTo: safe.centerXAnchor),
            card.centerYAnchor.constraint(equalTo: safe.centerYAnchor),
            card.widthAnchor.constraint(equalTo: safe.widthAnchor, multiplier: Theme.isPad ? 0.86 : 0.94),
            card.heightAnchor.constraint(equalTo: safe.heightAnchor, multiplier: Theme.isCompactPhone ? 0.90 : 0.86),

            header.topAnchor.constraint(equalTo: card.contentView.topAnchor, constant: 12),
            header.leadingAnchor.constraint(equalTo: card.contentView.leadingAnchor, constant: 16),

            closeBtn.centerYAnchor.constraint(equalTo: header.centerYAnchor),
            closeBtn.trailingAnchor.constraint(equalTo: card.contentView.trailingAnchor, constant: -14),

            mapCanvas.topAnchor.constraint(equalTo: header.bottomAnchor, constant: 10),
            mapCanvas.leadingAnchor.constraint(equalTo: card.contentView.leadingAnchor, constant: 14),
            mapCanvas.bottomAnchor.constraint(equalTo: card.contentView.bottomAnchor, constant: -14),
            mapCanvas.widthAnchor.constraint(equalTo: card.contentView.widthAnchor, multiplier: 0.56),

            island.centerXAnchor.constraint(equalTo: mapCanvas.centerXAnchor),
            island.centerYAnchor.constraint(equalTo: mapCanvas.centerYAnchor),
            island.widthAnchor.constraint(equalTo: mapCanvas.widthAnchor, multiplier: 0.72),
            island.heightAnchor.constraint(equalTo: mapCanvas.heightAnchor, multiplier: 0.86),

            rightPane.topAnchor.constraint(equalTo: mapCanvas.topAnchor),
            rightPane.leadingAnchor.constraint(equalTo: mapCanvas.trailingAnchor, constant: 12),
            rightPane.trailingAnchor.constraint(equalTo: card.contentView.trailingAnchor, constant: -14),
            rightPane.bottomAnchor.constraint(equalTo: mapCanvas.bottomAnchor),

            detailTitle.topAnchor.constraint(equalTo: rightPane.topAnchor, constant: 12),
            detailTitle.leadingAnchor.constraint(equalTo: rightPane.leadingAnchor, constant: 12),
            detailTitle.trailingAnchor.constraint(equalTo: rightPane.trailingAnchor, constant: -12),

            detailSub.topAnchor.constraint(equalTo: detailTitle.bottomAnchor, constant: 4),
            detailSub.leadingAnchor.constraint(equalTo: detailTitle.leadingAnchor),
            detailSub.trailingAnchor.constraint(equalTo: detailTitle.trailingAnchor),

            detailCoords.topAnchor.constraint(equalTo: detailSub.bottomAnchor, constant: 4),
            detailCoords.leadingAnchor.constraint(equalTo: detailTitle.leadingAnchor),
            detailCoords.trailingAnchor.constraint(equalTo: detailTitle.trailingAnchor),

            gpsBtn.topAnchor.constraint(equalTo: detailCoords.bottomAnchor, constant: 8),
            gpsBtn.leadingAnchor.constraint(equalTo: detailTitle.leadingAnchor),
            gpsBtn.trailingAnchor.constraint(equalTo: detailTitle.trailingAnchor),
            gpsBtn.heightAnchor.constraint(equalToConstant: Theme.isCompactPhone ? 32 : 36),

            listScroll.topAnchor.constraint(equalTo: gpsBtn.bottomAnchor, constant: 8),
            listScroll.leadingAnchor.constraint(equalTo: rightPane.leadingAnchor, constant: 8),
            listScroll.trailingAnchor.constraint(equalTo: rightPane.trailingAnchor, constant: -8),
            listScroll.bottomAnchor.constraint(equalTo: rightPane.bottomAnchor, constant: -8),

            listStack.topAnchor.constraint(equalTo: listScroll.contentLayoutGuide.topAnchor),
            listStack.bottomAnchor.constraint(equalTo: listScroll.contentLayoutGuide.bottomAnchor),
            listStack.leadingAnchor.constraint(equalTo: listScroll.contentLayoutGuide.leadingAnchor),
            listStack.trailingAnchor.constraint(equalTo: listScroll.contentLayoutGuide.trailingAnchor),
            listStack.widthAnchor.constraint(equalTo: listScroll.frameLayoutGuide.widthAnchor),
        ])

        selectZone(RPMapZone.all[0])
    }

    private func selectZone(_ zone: RPMapZone) {
        selectedZone = zone
        detailTitle.text = zone.title
        detailSub.text = zone.detail
        if let pos = playerPos {
            let dist = Int(hypot(Double(pos.0 - zone.x), Double(pos.1 - zone.y)))
            detailCoords.text = AppLanguage.tr(
                ar: "المسافة: \(dist) متر · X:\(Int(zone.x)) Y:\(Int(zone.y))",
                en: "Distance: \(dist)m · X:\(Int(zone.x)) Y:\(Int(zone.y))"
            )
        } else {
            detailCoords.text = "GPS · X:\(Int(zone.x))  Y:\(Int(zone.y))"
        }
        for item in blipButtons {
            let active = (item.zone.titleAr == zone.titleAr)
            item.button.transform = active ? CGAffineTransform(scaleX: 1.28, y: 1.28) : .identity
            item.button.layer.borderColor = (active ? Theme.goldAccent : UIColor.white).cgColor
        }
    }

    /// Maps GTA V San Andreas world coordinates (-3500..3500, -3800..7200) onto normalized (0.12..0.88) canvas points.
    private static func normalize(x: Float, y: Float) -> CGPoint {
        let nx = CGFloat((x + 3000.0) / 6000.0)
        let ny = CGFloat(1.0 - ((y + 3600.0) / 10800.0))
        return CGPoint(x: max(0.12, min(0.88, nx)), y: max(0.10, min(0.90, ny)))
    }
}
