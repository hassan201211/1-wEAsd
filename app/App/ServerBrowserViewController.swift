import UIKit

/// Official FiveM RP & GTA Online Server Browser matching the approved midnight frosted-glass UI.
/// Opens when tapping "اختيار السيرفر واللعب" for Real Life RP or GTA Online.
/// Adapts seamlessly from iPhone 8 (667x375) & iPad 9th Gen (1080x810) up to Pro Max / iPad Pro.
final class ServerBrowserViewController: UIViewController {
    let experience: GameSettings.LaunchExperience
    var onJoinServer: ((GameServerEntry) -> Void)?

    private var servers: [GameServerEntry]
    private var selectedIndex = 0

    private let bgImage = UIImageView()
    private let bgDim = UIView()
    private let headerTitle = UILabel()
    private let liveCountPill = UILabel()
    private let listScroll = UIScrollView()
    private let listStack = UIStackView()
    private var rowCards: [UIControl] = []

    // Right preview panel
    private let previewCard = UIVisualEffectView(effect: UIBlurEffect(style: .systemChromeMaterialDark))
    private let previewArt = UIImageView()
    private let previewTitle = UILabel()
    private let previewSub = UILabel()
    private let selectorScroll = UIScrollView()
    private let selectorStack = UIStackView()
    private let identityCard = UIControl()
    private let identityNameLabel = UILabel()
    private let identityRoleLabel = UILabel()
    private let joinButton = UIButton(type: .system)

    override var prefersStatusBarHidden: Bool { true }
    override var supportedInterfaceOrientations: UIInterfaceOrientationMask { .landscape }

    init(experience: GameSettings.LaunchExperience) {
        self.experience = experience
        self.servers = (experience == .realLifeRP) ? GameServerEntry.fivemRPServers : GameServerEntry.onlineServers
        super.init(nibName: nil, bundle: nil)
        modalPresentationStyle = .fullScreen
        modalTransitionStyle = .crossDissolve
        overrideUserInterfaceStyle = .dark
    }
    required init?(coder: NSCoder) { fatalError("init(coder:) is not used") }

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = Theme.night
        setupBackground()
        setupHeader()
        setupBody()
        rebuildServerRows()
        selectServer(0)
    }

    private func setupBackground() {
        bgImage.image = UIImage(named: "HeroUltimate") ?? UIImage(named: "StartBackground")
        bgImage.contentMode = .scaleAspectFill
        bgImage.clipsToBounds = true
        bgImage.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(bgImage)

        let blur = UIVisualEffectView(effect: UIBlurEffect(style: .systemUltraThinMaterialDark))
        blur.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(blur)

        bgDim.backgroundColor = Theme.night.withAlphaComponent(0.68)
        bgDim.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(bgDim)

        for v in [bgImage, blur, bgDim] as [UIView] {
            NSLayoutConstraint.activate([
                v.leadingAnchor.constraint(equalTo: view.leadingAnchor),
                v.trailingAnchor.constraint(equalTo: view.trailingAnchor),
                v.topAnchor.constraint(equalTo: view.topAnchor),
                v.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            ])
        }
    }

    private func setupHeader() {
        let safe = view.safeAreaLayoutGuide
        let hPad: CGFloat = Theme.isPad ? 26 : (Theme.isCompactPhone ? 12 : 16)

        let backBtn = UIButton(type: .system)
        backBtn.setImage(UIImage(systemName: "arrow.backward", withConfiguration: UIImage.SymbolConfiguration(pointSize: 14, weight: .bold)), for: .normal)
        backBtn.tintColor = .white
        backBtn.backgroundColor = UIColor(white: 1, alpha: 0.12)
        backBtn.layer.cornerRadius = 17
        backBtn.layer.borderWidth = 1
        backBtn.layer.borderColor = UIColor(white: 1, alpha: 0.16).cgColor
        backBtn.translatesAutoresizingMaskIntoConstraints = false
        backBtn.addAction(UIAction { [weak self] _ in self?.dismiss(animated: true) }, for: .touchUpInside)
        view.addSubview(backBtn)

        var customCfg = UIButton.Configuration.filled()
        customCfg.title = AppLanguage.tr(ar: "سيرفر مخصص IP", en: "Custom IP")
        customCfg.image = UIImage(systemName: "magnifyingglass", withConfiguration: UIImage.SymbolConfiguration(pointSize: 12, weight: .bold))
        customCfg.imagePadding = 6
        customCfg.cornerStyle = .capsule
        customCfg.baseBackgroundColor = UIColor(white: 1, alpha: 0.10)
        customCfg.baseForegroundColor = .white
        customCfg.background.strokeColor = UIColor(white: 1, alpha: 0.18)
        customCfg.background.strokeWidth = 1
        customCfg.contentInsets = NSDirectionalEdgeInsets(top: 6, leading: 12, bottom: 6, trailing: 12)
        customCfg.titleTextAttributesTransformer = UIConfigurationTextAttributesTransformer { a in
            var a = a; a.font = Theme.body(11.5, .bold); return a
        }
        let customIPBtn = UIButton(configuration: customCfg, primaryAction: UIAction { [weak self] _ in self?.promptCustomIP() })
        customIPBtn.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(customIPBtn)

        liveCountPill.text = AppLanguage.tr(ar: "  ● \(servers.count) سيرفرات متصلة  ", en: "  ● \(servers.count) Servers Online  ")
        liveCountPill.font = Theme.body(11, .bold)
        liveCountPill.textColor = Theme.vipEmerald
        liveCountPill.backgroundColor = Theme.vipEmerald.withAlphaComponent(0.16)
        liveCountPill.layer.cornerRadius = 12
        liveCountPill.layer.borderWidth = 1
        liveCountPill.layer.borderColor = Theme.vipEmerald.withAlphaComponent(0.4).cgColor
        liveCountPill.clipsToBounds = true
        liveCountPill.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(liveCountPill)

        headerTitle.text = experience == .realLifeRP
            ? AppLanguage.tr(ar: "سيرفرات الحياة الواقعية · FiveM RP", en: "FiveM Real Life RP Servers")
            : AppLanguage.tr(ar: "سيرفرات وجلسات GTA Online", en: "GTA Online Servers & Sessions")
        headerTitle.font = Theme.display(Theme.isPad ? 20 : (Theme.isCompactPhone ? 14 : 16.5), .heavy)
        headerTitle.textColor = .white
        headerTitle.adjustsFontSizeToFitWidth = true
        headerTitle.minimumScaleFactor = 0.72
        headerTitle.setContentCompressionResistancePriority(.defaultLow, for: .horizontal)
        headerTitle.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(headerTitle)

        NSLayoutConstraint.activate([
            backBtn.leadingAnchor.constraint(equalTo: safe.leadingAnchor, constant: hPad),
            backBtn.topAnchor.constraint(equalTo: safe.topAnchor, constant: Theme.isCompactPhone ? 8 : 14),
            backBtn.widthAnchor.constraint(equalToConstant: 34),
            backBtn.heightAnchor.constraint(equalToConstant: 34),

            customIPBtn.leadingAnchor.constraint(equalTo: backBtn.trailingAnchor, constant: 10),
            customIPBtn.centerYAnchor.constraint(equalTo: backBtn.centerYAnchor),
            customIPBtn.heightAnchor.constraint(equalToConstant: 32),

            headerTitle.trailingAnchor.constraint(equalTo: safe.trailingAnchor, constant: -hPad),
            headerTitle.centerYAnchor.constraint(equalTo: backBtn.centerYAnchor),

            liveCountPill.trailingAnchor.constraint(equalTo: headerTitle.leadingAnchor, constant: -10),
            liveCountPill.centerYAnchor.constraint(equalTo: backBtn.centerYAnchor),
            liveCountPill.heightAnchor.constraint(equalToConstant: 24),
            liveCountPill.leadingAnchor.constraint(greaterThanOrEqualTo: customIPBtn.trailingAnchor, constant: 8),
        ])
    }

    private func setupBody() {
        let safe = view.safeAreaLayoutGuide
        let hPad: CGFloat = Theme.isPad ? 26 : (Theme.isCompactPhone ? 12 : 16)

        listScroll.showsVerticalScrollIndicator = false
        listScroll.alwaysBounceVertical = true
        listScroll.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(listScroll)

        listStack.axis = .vertical
        listStack.spacing = Theme.isCompactPhone ? 8 : 11
        listStack.translatesAutoresizingMaskIntoConstraints = false
        listScroll.addSubview(listStack)

        // Right Preview Panel
        previewCard.layer.cornerRadius = Theme.isCompactPhone ? 16 : 20
        previewCard.layer.cornerCurve = .continuous
        previewCard.clipsToBounds = true
        previewCard.layer.borderWidth = 1
        previewCard.layer.borderColor = UIColor(white: 1, alpha: 0.16).cgColor
        previewCard.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(previewCard)

        let pContent = previewCard.contentView
        pContent.backgroundColor = Theme.night.withAlphaComponent(0.55)

        previewArt.contentMode = .scaleAspectFill
        previewArt.clipsToBounds = true
        previewArt.layer.cornerRadius = 12
        previewArt.translatesAutoresizingMaskIntoConstraints = false
        pContent.addSubview(previewArt)

        let artShade = GradientView(colors: [.clear, UIColor.black.withAlphaComponent(0.86)], locations: [0.35, 1], horizontal: false)
        artShade.translatesAutoresizingMaskIntoConstraints = false
        previewArt.addSubview(artShade)

        previewTitle.font = Theme.display(Theme.isCompactPhone ? 14 : 16.5, .heavy)
        previewTitle.textColor = .white
        previewTitle.textAlignment = AppLanguage.isArabic ? .right : .left
        previewTitle.adjustsFontSizeToFitWidth = true
        previewTitle.minimumScaleFactor = 0.78
        previewTitle.translatesAutoresizingMaskIntoConstraints = false
        previewArt.addSubview(previewTitle)

        previewSub.font = .monospacedDigitSystemFont(ofSize: 10, weight: .semibold)
        previewSub.textColor = Theme.vipEmerald
        previewSub.textAlignment = AppLanguage.isArabic ? .right : .left
        previewSub.translatesAutoresizingMaskIntoConstraints = false
        previewArt.addSubview(previewSub)

        selectorScroll.showsHorizontalScrollIndicator = false
        selectorScroll.translatesAutoresizingMaskIntoConstraints = false
        pContent.addSubview(selectorScroll)

        selectorStack.axis = .horizontal
        selectorStack.spacing = 6
        selectorStack.alignment = .center
        selectorStack.translatesAutoresizingMaskIntoConstraints = false
        selectorScroll.addSubview(selectorStack)

        // Identity / Character Card (tap to edit RP name)
        identityCard.backgroundColor = UIColor(white: 1, alpha: 0.08)
        identityCard.layer.cornerRadius = 12
        identityCard.layer.borderWidth = 1
        identityCard.layer.borderColor = UIColor(white: 1, alpha: 0.12).cgColor
        identityCard.translatesAutoresizingMaskIntoConstraints = false
        identityCard.addAction(UIAction { [weak self] _ in self?.promptEditName() }, for: .touchUpInside)
        pContent.addSubview(identityCard)

        let avatar = UIImageView(image: UIImage(systemName: "person.crop.circle.fill"))
        avatar.tintColor = experience == .realLifeRP ? Theme.rpPurple : Theme.vipEmerald
        avatar.contentMode = .scaleAspectFit
        avatar.isUserInteractionEnabled = false
        avatar.translatesAutoresizingMaskIntoConstraints = false

        identityNameLabel.font = Theme.body(12.5, .bold)
        identityNameLabel.textColor = .white
        identityNameLabel.textAlignment = AppLanguage.isArabic ? .right : .left

        identityRoleLabel.font = Theme.body(10.5, .medium)
        identityRoleLabel.textColor = Theme.secondaryText
        identityRoleLabel.textAlignment = AppLanguage.isArabic ? .right : .left

        let idTextStack = UIStackView(arrangedSubviews: [identityNameLabel, identityRoleLabel])
        idTextStack.axis = .vertical
        idTextStack.spacing = 1
        idTextStack.isUserInteractionEnabled = false

        let idRow = UIStackView(arrangedSubviews: AppLanguage.isArabic ? [idTextStack, avatar] : [avatar, idTextStack])
        idRow.axis = .horizontal
        idRow.spacing = 9
        idRow.alignment = .center
        idRow.isUserInteractionEnabled = false
        idRow.translatesAutoresizingMaskIntoConstraints = false
        identityCard.addSubview(idRow)

        // Glowing Join Server CTA
        var joinCfg = UIButton.Configuration.filled()
        joinCfg.title = experience == .realLifeRP
            ? AppLanguage.tr(ar: "دخول السيرفر الآن", en: "Join Server Now")
            : AppLanguage.tr(ar: "دخول الجلسة الآن", en: "Join Session Now")
        joinCfg.image = UIImage(systemName: "play.fill", withConfiguration: UIImage.SymbolConfiguration(pointSize: 13, weight: .bold))
        joinCfg.imagePadding = 8
        joinCfg.cornerStyle = .large
        joinCfg.baseBackgroundColor = UIColor(red: 0.94, green: 0.92, blue: 1.0, alpha: 1)
        joinCfg.baseForegroundColor = UIColor(red: 0.06, green: 0.05, blue: 0.10, alpha: 1)
        joinCfg.titleTextAttributesTransformer = UIConfigurationTextAttributesTransformer { a in
            var a = a; a.font = Theme.display(15, .heavy); return a
        }
        joinButton.configuration = joinCfg
        joinButton.layer.shadowColor = (experience == .realLifeRP ? Theme.rpPurple : Theme.vipEmerald).cgColor
        joinButton.layer.shadowOpacity = 0.45
        joinButton.layer.shadowRadius = 14
        joinButton.layer.shadowOffset = .zero
        joinButton.translatesAutoresizingMaskIntoConstraints = false
        joinButton.addAction(UIAction { [weak self] _ in self?.joinSelectedServer() }, for: .touchUpInside)
        pContent.addSubview(joinButton)

        let topOffset: CGFloat = Theme.isCompactPhone ? 52 : 62
        let previewRatio: CGFloat = Theme.isPad ? 0.36 : 0.39
        NSLayoutConstraint.activate([
            listScroll.topAnchor.constraint(equalTo: safe.topAnchor, constant: topOffset),
            listScroll.bottomAnchor.constraint(equalTo: safe.bottomAnchor, constant: -12),
            listScroll.leadingAnchor.constraint(equalTo: safe.leadingAnchor, constant: hPad),

            previewCard.topAnchor.constraint(equalTo: listScroll.topAnchor),
            previewCard.bottomAnchor.constraint(equalTo: listScroll.bottomAnchor),
            previewCard.trailingAnchor.constraint(equalTo: safe.trailingAnchor, constant: -hPad),
            previewCard.widthAnchor.constraint(equalTo: safe.widthAnchor, multiplier: previewRatio),
            listScroll.trailingAnchor.constraint(equalTo: previewCard.leadingAnchor, constant: Theme.isCompactPhone ? -10 : -14),

            listStack.topAnchor.constraint(equalTo: listScroll.contentLayoutGuide.topAnchor),
            listStack.bottomAnchor.constraint(equalTo: listScroll.contentLayoutGuide.bottomAnchor),
            listStack.leadingAnchor.constraint(equalTo: listScroll.contentLayoutGuide.leadingAnchor),
            listStack.trailingAnchor.constraint(equalTo: listScroll.contentLayoutGuide.trailingAnchor),
            listStack.widthAnchor.constraint(equalTo: listScroll.frameLayoutGuide.widthAnchor),

            previewArt.topAnchor.constraint(equalTo: pContent.topAnchor, constant: 10),
            previewArt.leadingAnchor.constraint(equalTo: pContent.leadingAnchor, constant: 10),
            previewArt.trailingAnchor.constraint(equalTo: pContent.trailingAnchor, constant: -10),
            previewArt.heightAnchor.constraint(equalTo: pContent.heightAnchor, multiplier: Theme.isCompactPhone ? 0.34 : 0.40),

            artShade.leadingAnchor.constraint(equalTo: previewArt.leadingAnchor),
            artShade.trailingAnchor.constraint(equalTo: previewArt.trailingAnchor),
            artShade.topAnchor.constraint(equalTo: previewArt.topAnchor),
            artShade.bottomAnchor.constraint(equalTo: previewArt.bottomAnchor),

            previewSub.leadingAnchor.constraint(equalTo: previewArt.leadingAnchor, constant: 10),
            previewSub.trailingAnchor.constraint(equalTo: previewArt.trailingAnchor, constant: -10),
            previewSub.bottomAnchor.constraint(equalTo: previewArt.bottomAnchor, constant: -8),

            previewTitle.leadingAnchor.constraint(equalTo: previewArt.leadingAnchor, constant: 10),
            previewTitle.trailingAnchor.constraint(equalTo: previewArt.trailingAnchor, constant: -10),
            previewTitle.bottomAnchor.constraint(equalTo: previewSub.topAnchor, constant: -2),

            selectorScroll.topAnchor.constraint(equalTo: previewArt.bottomAnchor, constant: 9),
            selectorScroll.leadingAnchor.constraint(equalTo: pContent.leadingAnchor, constant: 10),
            selectorScroll.trailingAnchor.constraint(equalTo: pContent.trailingAnchor, constant: -10),
            selectorScroll.heightAnchor.constraint(equalToConstant: Theme.isCompactPhone ? 28 : 32),

            selectorStack.leadingAnchor.constraint(equalTo: selectorScroll.contentLayoutGuide.leadingAnchor),
            selectorStack.trailingAnchor.constraint(equalTo: selectorScroll.contentLayoutGuide.trailingAnchor),
            selectorStack.topAnchor.constraint(equalTo: selectorScroll.contentLayoutGuide.topAnchor),
            selectorStack.bottomAnchor.constraint(equalTo: selectorScroll.contentLayoutGuide.bottomAnchor),
            selectorStack.heightAnchor.constraint(equalTo: selectorScroll.frameLayoutGuide.heightAnchor),

            identityCard.topAnchor.constraint(equalTo: selectorScroll.bottomAnchor, constant: 8),
            identityCard.leadingAnchor.constraint(equalTo: pContent.leadingAnchor, constant: 10),
            identityCard.trailingAnchor.constraint(equalTo: pContent.trailingAnchor, constant: -10),

            avatar.widthAnchor.constraint(equalToConstant: 28),
            avatar.heightAnchor.constraint(equalToConstant: 28),
            idRow.topAnchor.constraint(equalTo: identityCard.topAnchor, constant: 8),
            idRow.bottomAnchor.constraint(equalTo: identityCard.bottomAnchor, constant: -8),
            idRow.leadingAnchor.constraint(equalTo: identityCard.leadingAnchor, constant: 10),
            idRow.trailingAnchor.constraint(equalTo: identityCard.trailingAnchor, constant: -10),

            joinButton.leadingAnchor.constraint(equalTo: pContent.leadingAnchor, constant: 10),
            joinButton.trailingAnchor.constraint(equalTo: pContent.trailingAnchor, constant: -10),
            joinButton.bottomAnchor.constraint(equalTo: pContent.bottomAnchor, constant: -10),
            joinButton.heightAnchor.constraint(equalToConstant: Theme.isCompactPhone ? 38 : 44),
        ])
    }

    private func rebuildServerRows() {
        listStack.arrangedSubviews.forEach { $0.removeFromSuperview() }
        rowCards.removeAll()

        for (index, srv) in servers.enumerated() {
            let card = UIControl()
            card.backgroundColor = UIColor(white: 1, alpha: 0.08)
            card.layer.cornerRadius = 14
            card.layer.cornerCurve = .continuous
            card.layer.borderWidth = 1.2
            card.layer.borderColor = UIColor(white: 1, alpha: 0.12).cgColor

            // Left metrics (Players + Ping)
            let playersLbl = UILabel()
            playersLbl.text = "👥 \(srv.players) / \(srv.maxPlayers)"
            playersLbl.font = .monospacedDigitSystemFont(ofSize: Theme.isCompactPhone ? 11 : 12.5, weight: .bold)
            playersLbl.textColor = .white

            let pingLbl = UILabel()
            pingLbl.text = "▂▄▆ \(srv.pingMs) ms"
            pingLbl.font = .monospacedDigitSystemFont(ofSize: Theme.isCompactPhone ? 10 : 11, weight: .bold)
            pingLbl.textColor = Theme.vipEmerald

            let metricsCol = UIStackView(arrangedSubviews: [playersLbl, pingLbl])
            metricsCol.axis = .vertical
            metricsCol.spacing = 3
            metricsCol.alignment = .leading
            metricsCol.isUserInteractionEnabled = false

            // Center-right title + tags
            let nameLbl = UILabel()
            nameLbl.text = srv.name
            nameLbl.font = Theme.body(Theme.isCompactPhone ? 13 : 14.5, .bold)
            nameLbl.textColor = .white
            nameLbl.textAlignment = .right
            nameLbl.adjustsFontSizeToFitWidth = true
            nameLbl.minimumScaleFactor = 0.78

            let tagsLbl = UILabel()
            tagsLbl.text = srv.tags.joined(separator: "  ·  ")
            tagsLbl.font = Theme.body(Theme.isCompactPhone ? 9.5 : 10.5, .medium)
            tagsLbl.textColor = Theme.secondaryText
            tagsLbl.textAlignment = .right
            tagsLbl.lineBreakMode = .byTruncatingTail

            let infoCol = UIStackView(arrangedSubviews: [nameLbl, tagsLbl])
            infoCol.axis = .vertical
            infoCol.spacing = 4
            infoCol.isUserInteractionEnabled = false

            // Right thumbnail
            let thumb = UIImageView(image: UIImage(named: srv.imageName) ?? UIImage(named: "StartBackground"))
            thumb.contentMode = .scaleAspectFill
            thumb.clipsToBounds = true
            thumb.layer.cornerRadius = 9
            thumb.isUserInteractionEnabled = false
            thumb.translatesAutoresizingMaskIntoConstraints = false
            thumb.widthAnchor.constraint(equalToConstant: Theme.isCompactPhone ? 46 : 56).isActive = true
            thumb.heightAnchor.constraint(equalToConstant: Theme.isCompactPhone ? 46 : 56).isActive = true

            let row = UIStackView(arrangedSubviews: [metricsCol, infoCol, thumb])
            row.axis = .horizontal
            row.spacing = 10
            row.alignment = .center
            row.isUserInteractionEnabled = false
            row.translatesAutoresizingMaskIntoConstraints = false
            card.addSubview(row)

            NSLayoutConstraint.activate([
                row.topAnchor.constraint(equalTo: card.topAnchor, constant: Theme.isCompactPhone ? 8 : 10),
                row.bottomAnchor.constraint(equalTo: card.bottomAnchor, constant: Theme.isCompactPhone ? -8 : -10),
                row.leadingAnchor.constraint(equalTo: card.leadingAnchor, constant: 12),
                row.trailingAnchor.constraint(equalTo: card.trailingAnchor, constant: -10),
            ])
            card.addAction(UIAction { [weak self] _ in self?.selectServer(index) }, for: .touchUpInside)
            rowCards.append(card)
            listStack.addArrangedSubview(card)
        }
    }

    private func selectServer(_ index: Int) {
        guard index < servers.count else { return }
        selectedIndex = index
        let accent = experience == .realLifeRP ? Theme.rpPurple : Theme.vipEmerald
        for (i, card) in rowCards.enumerated() {
            let active = (i == index)
            card.layer.borderColor = (active ? UIColor.white : UIColor(white: 1, alpha: 0.12)).cgColor
            card.layer.borderWidth = active ? 2.0 : 1.0
            card.backgroundColor = active ? accent.withAlphaComponent(0.24) : UIColor(white: 1, alpha: 0.075)
        }

        let srv = servers[index]
        previewArt.image = UIImage(named: srv.imageName) ?? UIImage(named: "StartBackground")
        previewTitle.text = srv.name
        previewSub.text = "● \(srv.players)/\(srv.maxPlayers) · \(srv.pingMs) ms · \(srv.ip)"
        refreshPreviewControls()
    }

    private func refreshPreviewControls() {
        selectorStack.arrangedSubviews.forEach { $0.removeFromSuperview() }
        let s = GameSettings.shared

        if experience == .realLifeRP {
            let curGang = FiveMGang.byID(s.rpGangID)
            for gang in FiveMGang.all {
                let active = (gang.id == curGang.id)
                selectorStack.addArrangedSubview(makeMiniChip(gang.name, active: active, color: gang.color) { [weak self] in
                    GameSettings.shared.rpGangID = gang.id
                    self?.refreshPreviewControls()
                })
            }
            identityNameLabel.text = "\(s.rpCharacterName) · [\(curGang.tag)]"
            identityRoleLabel.text = AppLanguage.tr(ar: "\(curGang.name) · اضغط لتعديل الاسم", en: "\(curGang.name) · Tap to edit name")
        } else {
            let curMission = OnlineMission.byID(s.selectedOnlineMissionID)
            for mission in OnlineMission.all {
                let active = (mission.id == curMission.id)
                selectorStack.addArrangedSubview(makeMiniChip(mission.title, active: active, color: Theme.vipEmerald) { [weak self] in
                    GameSettings.shared.selectedOnlineMissionID = mission.id
                    self?.refreshPreviewControls()
                })
            }
            identityNameLabel.text = curMission.title
            identityRoleLabel.text = AppLanguage.tr(ar: "المكافأة $\(InGameModeOverlayView.fmt(curMission.reward)) · المركبة: \(curMission.vehicleName)",
                                                    en: "Reward $\(InGameModeOverlayView.fmt(curMission.reward)) · Ride: \(curMission.vehicleName)")
        }
    }

    private func makeMiniChip(_ title: String, active: Bool, color: UIColor, action: @escaping () -> Void) -> UIButton {
        var cfg = UIButton.Configuration.filled()
        cfg.title = title
        cfg.cornerStyle = .capsule
        cfg.baseBackgroundColor = active ? color : UIColor(white: 1, alpha: 0.11)
        cfg.baseForegroundColor = active ? .white : UIColor(white: 1, alpha: 0.85)
        cfg.contentInsets = NSDirectionalEdgeInsets(top: 5, leading: 10, bottom: 5, trailing: 10)
        cfg.titleTextAttributesTransformer = UIConfigurationTextAttributesTransformer { a in
            var a = a; a.font = Theme.body(10.5, .bold); return a
        }
        return UIButton(configuration: cfg, primaryAction: UIAction { _ in action() })
    }

    private func promptCustomIP() {
        let alert = UIAlertController(
            title: AppLanguage.tr(ar: "إضافة سيرفر مخصص (IP / Code)", en: "Connect Custom Server IP"),
            message: AppLanguage.tr(ar: "اكتب عنوان السيرفر أو رمز الدعوة للاتصال المباشر", en: "Enter a FiveM RP / Online server address or invite code"),
            preferredStyle: .alert
        )
        alert.addTextField { tf in
            tf.placeholder = "play.myserver.iq:30120"
            tf.text = GameSettings.shared.selectedServerIP
        }
        alert.addAction(UIAlertAction(title: AppLanguage.tr(ar: "إلغاء", en: "Cancel"), style: .cancel))
        alert.addAction(UIAlertAction(title: AppLanguage.tr(ar: "إضافة ودخول", en: "Add & Select"), style: .default) { [weak self] _ in
            guard let self else { return }
            let ip = (alert.textFields?.first?.text ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
            guard !ip.isEmpty else { return }
            let custom = GameServerEntry(
                id: "custom_\(UUID().uuidString.prefix(5))",
                nameAr: "سيرفر مخصص · \(ip)", nameEn: "Custom · \(ip)",
                ip: ip, players: 64, maxPlayers: 128, pingMs: 22,
                tagsAr: ["اتصال مباشر", "مخصص"], tagsEn: ["Direct Connect", "Custom"],
                imageName: "HeroUltimate", isRP: self.experience == .realLifeRP
            )
            self.servers.insert(custom, at: 0)
            self.liveCountPill.text = AppLanguage.tr(ar: "  ● \(self.servers.count) سيرفرات متصلة  ", en: "  ● \(self.servers.count) Servers Online  ")
            self.rebuildServerRows()
            self.selectServer(0)
        })
        present(alert, animated: true)
    }

    private func promptEditName() {
        guard experience == .realLifeRP else { return }
        let alert = UIAlertController(
            title: AppLanguage.tr(ar: "اسم شخصيتك في الحياة الواقعية", en: "RP Character Name"),
            message: nil,
            preferredStyle: .alert
        )
        alert.addTextField { $0.text = GameSettings.shared.rpCharacterName }
        alert.addAction(UIAlertAction(title: AppLanguage.tr(ar: "إلغاء", en: "Cancel"), style: .cancel))
        alert.addAction(UIAlertAction(title: AppLanguage.tr(ar: "حفظ", en: "Save"), style: .default) { [weak self] _ in
            let name = (alert.textFields?.first?.text ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
            if !name.isEmpty {
                GameSettings.shared.rpCharacterName = name
                self?.refreshPreviewControls()
            }
        })
        present(alert, animated: true)
    }

    private func joinSelectedServer() {
        let srv = servers[selectedIndex]
        GameSettings.shared.selectedServerName = srv.name
        GameSettings.shared.selectedServerIP = srv.ip
        GameSettings.shared.launchExperience = experience
        let callback = onJoinServer
        dismiss(animated: true) {
            callback?(srv)
        }
    }
}
