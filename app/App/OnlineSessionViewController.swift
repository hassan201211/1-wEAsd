import UIKit

/// Dedicated 3-Card GTA Online Session Picker (matches the signature 3-panel Online UI):
/// 1) تجول حر: بمفردك في الخريطة (Solo Online Free Roam — empty map with just you & your cars/heists)
/// 2) استضافة: ينضم إليك أصدقاؤك (Host Session — generates invite code to copy/share with friends)
/// 3) الانضمام إلى جلسة لعب / سيرفرنا (Join Session — join our custom server, paste invite, or enter session code)
final class OnlineSessionViewController: UIViewController {
    var onLaunchOnline: ((GameSettings.OnlineSessionMode, String) -> Void)?

    private var selectedMode: GameSettings.OnlineSessionMode = GameSettings.shared.onlineSessionMode
    private var cards: [(mode: GameSettings.OnlineSessionMode, view: OnlineCardView)] = []

    private let hintBox = UIView()
    private let hintLabel = UILabel()
    private let bottomPanel = UIView()
    private let panelHeaderLabel = UILabel()
    private let panelBodyLabel = UILabel()
    private let actionRow = UIStackView()
    private let primaryCTA = UIButton(type: .system)
    private let secondaryBtnA = UIButton(type: .system)
    private let secondaryBtnB = UIButton(type: .system)
    private let ourServerBtn = UIButton(type: .system)

    override var supportedInterfaceOrientations: UIInterfaceOrientationMask { .landscape }

    init() {
        super.init(nibName: nil, bundle: nil)
        modalPresentationStyle = .fullScreen
        modalTransitionStyle = .crossDissolve
    }

    required init?(coder: NSCoder) { fatalError("init(coder:) is not used") }

    override func viewDidLoad() {
        super.viewDidLoad()
        overrideUserInterfaceStyle = .dark
        view.backgroundColor = Theme.night
        view.semanticContentAttribute = .forceLeftToRight

        setupBackdrop()
        setupHeader()
        setupCardsRow()
        setupBottomPanels()
        selectMode(selectedMode, animated: false)
    }

    // MARK: - Backdrop

    private func setupBackdrop() {
        let bg = UIImageView(image: UIImage(named: "HeroOnline") ?? UIImage(named: "HeroUltimate") ?? UIImage(named: "StartBackground"))
        bg.contentMode = .scaleAspectFill
        bg.clipsToBounds = true
        bg.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(bg)

        let blur = UIVisualEffectView(effect: UIBlurEffect(style: .systemChromeMaterialDark))
        blur.alpha = 0.78
        blur.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(blur)

        let shade = UIView()
        shade.backgroundColor = UIColor.black.withAlphaComponent(0.45)
        shade.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(shade)

        for v in [bg, blur, shade] as [UIView] {
            NSLayoutConstraint.activate([
                v.leadingAnchor.constraint(equalTo: view.leadingAnchor),
                v.trailingAnchor.constraint(equalTo: view.trailingAnchor),
                v.topAnchor.constraint(equalTo: view.topAnchor),
                v.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            ])
        }
    }

    // MARK: - Top Header

    private func setupHeader() {
        let closeBtn = UIButton(type: .system)
        var closeCfg = UIButton.Configuration.filled()
        closeCfg.title = AppLanguage.tr(ar: "✕ إغلاق", en: "✕ Close")
        closeCfg.cornerStyle = .capsule
        closeCfg.baseBackgroundColor = UIColor(white: 1, alpha: 0.14)
        closeCfg.baseForegroundColor = .white
        closeCfg.contentInsets = NSDirectionalEdgeInsets(top: 6, leading: 14, bottom: 6, trailing: 14)
        closeCfg.titleTextAttributesTransformer = UIConfigurationTextAttributesTransformer { a in
            var a = a; a.font = Theme.body(12.5, .bold); return a
        }
        closeBtn.configuration = closeCfg
        closeBtn.layer.borderWidth = 1
        closeBtn.layer.borderColor = UIColor(white: 1, alpha: 0.22).cgColor
        closeBtn.layer.cornerRadius = 15
        closeBtn.clipsToBounds = true
        closeBtn.translatesAutoresizingMaskIntoConstraints = false
        closeBtn.addAction(UIAction { [weak self] _ in self?.dismiss(animated: true) }, for: .touchUpInside)
        view.addSubview(closeBtn)

        let titleLbl = UILabel()
        titleLbl.text = AppLanguage.tr(ar: "GTA ONLINE · اختر نوع الجلسة", en: "GTA ONLINE · Choose Session Mode")
        titleLbl.font = Theme.display(Theme.isPad ? 22 : (Theme.isCompactPhone ? 15 : 18), .black)
        titleLbl.textColor = .white
        titleLbl.textAlignment = .center
        titleLbl.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(titleLbl)

        let guide = view.safeAreaLayoutGuide
        let hPad: CGFloat = Theme.isPad ? 28 : 16
        NSLayoutConstraint.activate([
            closeBtn.topAnchor.constraint(equalTo: guide.topAnchor, constant: Theme.isCompactPhone ? 6 : 10),
            closeBtn.trailingAnchor.constraint(equalTo: guide.trailingAnchor, constant: -hPad),
            closeBtn.heightAnchor.constraint(equalToConstant: Theme.isCompactPhone ? 28 : 32),

            titleLbl.centerYAnchor.constraint(equalTo: closeBtn.centerYAnchor),
            titleLbl.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            titleLbl.leadingAnchor.constraint(greaterThanOrEqualTo: guide.leadingAnchor, constant: 16),
            titleLbl.trailingAnchor.constraint(lessThanOrEqualTo: closeBtn.leadingAnchor, constant: -10),
        ])
    }

    // MARK: - 3 Tall Portrait Cards (Solo · Host · Join / Our Server)

    private func setupCardsRow() {
        let items: [(GameSettings.OnlineSessionMode, String, String, String)] = [
            (
                .solo,
                "OnlineCard_FreeRoam",
                AppLanguage.tr(ar: "تجول حر: بمفردك في الخريطة", en: "Free Roam: Solo Map"),
                AppLanguage.tr(ar: "أونلاين وحدك بدون لاعبين + سياراتك ومهامك", en: "Solo Online Los Santos with your cars & heists")
            ),
            (
                .host,
                "OnlineCard_Host",
                AppLanguage.tr(ar: "استضافة: ينضم إليك أصدقاؤك", en: "Host: Friends Join You"),
                AppLanguage.tr(ar: "اصنع سيرفر خاص وشارك رمز الدعوة مع أصدقائك", en: "Create a room & invite friends with a code")
            ),
            (
                .join,
                "OnlineCard_Join",
                AppLanguage.tr(ar: "الانضمام إلى جلسة / سيرفرنا", en: "Join Session / Our Server"),
                AppLanguage.tr(ar: "ادخل سيرفرنا المخصص أو الصق رمز دعوة صديقك", en: "Join our custom server or paste an invite code")
            ),
        ]

        let row = UIStackView()
        row.semanticContentAttribute = .forceLeftToRight
        row.axis = .horizontal
        row.spacing = Theme.isPad ? 16 : (Theme.isCompactPhone ? 8 : 12)
        row.distribution = .fillEqually
        row.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(row)

        for (mode, imageName, title, sub) in items {
            let card = OnlineCardView(imageName: imageName, title: title, subtitle: sub)
            card.addAction(UIAction { [weak self] _ in
                self?.selectMode(mode, animated: true)
            }, for: .touchUpInside)
            cards.append((mode, card))
            row.addArrangedSubview(card)
        }

        let guide = view.safeAreaLayoutGuide
        let hPad: CGFloat = Theme.isPad ? 28 : 16
        let topGap: CGFloat = Theme.isCompactPhone ? 42 : 52
        let cardHeightMult: CGFloat = Theme.isPad ? 0.56 : (Theme.isCompactPhone ? 0.48 : 0.52)

        NSLayoutConstraint.activate([
            row.topAnchor.constraint(equalTo: guide.topAnchor, constant: topGap),
            row.leadingAnchor.constraint(equalTo: guide.leadingAnchor, constant: hPad),
            row.trailingAnchor.constraint(equalTo: guide.trailingAnchor, constant: -hPad),
            row.heightAnchor.constraint(equalTo: guide.heightAnchor, multiplier: cardHeightMult),
        ])
    }

    // MARK: - Bottom Info & Clean Action Panel (matching Image 1 with crisp Arabic)

    private func setupBottomPanels() {
        // Middle dark info strip
        hintBox.backgroundColor = UIColor.black.withAlphaComponent(0.62)
        hintBox.layer.cornerRadius = 10
        hintBox.layer.borderWidth = 1
        hintBox.layer.borderColor = UIColor(white: 1, alpha: 0.12).cgColor
        hintBox.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(hintBox)

        hintLabel.font = Theme.body(Theme.isCompactPhone ? 10.5 : 12.5, .semibold)
        hintLabel.textColor = UIColor(white: 1, alpha: 0.90)
        hintLabel.textAlignment = .right
        hintLabel.numberOfLines = 1
        hintLabel.adjustsFontSizeToFitWidth = true
        hintLabel.minimumScaleFactor = 0.78
        hintLabel.translatesAutoresizingMaskIntoConstraints = false
        hintBox.addSubview(hintLabel)

        // Bottom dark session/action box
        bottomPanel.backgroundColor = UIColor.black.withAlphaComponent(0.72)
        bottomPanel.layer.cornerRadius = 14
        bottomPanel.layer.borderWidth = 1
        bottomPanel.layer.borderColor = UIColor(white: 1, alpha: 0.14).cgColor
        bottomPanel.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(bottomPanel)

        panelHeaderLabel.font = Theme.display(Theme.isCompactPhone ? 12 : 14.5, .bold)
        panelHeaderLabel.textColor = .white
        panelHeaderLabel.textAlignment = .right
        panelHeaderLabel.translatesAutoresizingMaskIntoConstraints = false
        bottomPanel.addSubview(panelHeaderLabel)

        panelBodyLabel.font = Theme.body(Theme.isCompactPhone ? 10 : 12, .medium)
        panelBodyLabel.textColor = Theme.secondaryText
        panelBodyLabel.textAlignment = .right
        panelBodyLabel.numberOfLines = 2
        panelBodyLabel.adjustsFontSizeToFitWidth = true
        panelBodyLabel.minimumScaleFactor = 0.8
        panelBodyLabel.translatesAutoresizingMaskIntoConstraints = false
        bottomPanel.addSubview(panelBodyLabel)

        // Action Buttons Row
        actionRow.semanticContentAttribute = .forceLeftToRight
        actionRow.axis = .horizontal
        actionRow.spacing = Theme.isCompactPhone ? 6 : 8
        actionRow.alignment = .center
        actionRow.translatesAutoresizingMaskIntoConstraints = false
        bottomPanel.addSubview(actionRow)

        configureButton(primaryCTA, title: AppLanguage.tr(ar: "دخول الأونلاين ▶", en: "Enter Online ▶"), bg: Theme.goldAccent, fg: UIColor(red: 0.06, green: 0.06, blue: 0.08, alpha: 1), border: nil)
        primaryCTA.addAction(UIAction { [weak self] _ in self?.launchSelectedMode() }, for: .touchUpInside)

        configureButton(secondaryBtnA, title: AppLanguage.tr(ar: "لصق رمز الدعوة", en: "Paste Invite"), bg: .white, fg: UIColor(red: 0.06, green: 0.06, blue: 0.08, alpha: 1), border: nil)
        secondaryBtnA.addAction(UIAction { [weak self] _ in self?.handleSecondaryA() }, for: .touchUpInside)

        configureButton(secondaryBtnB, title: AppLanguage.tr(ar: "إدخال رمز الجلسة", en: "Enter Code"), bg: UIColor(white: 1, alpha: 0.10), fg: .white, border: UIColor(white: 1, alpha: 0.45))
        secondaryBtnB.addAction(UIAction { [weak self] _ in self?.handleSecondaryB() }, for: .touchUpInside)

        configureButton(ourServerBtn, title: AppLanguage.tr(ar: "سيرفرنا المخصص", en: "Our Server"), bg: Theme.rpPurple.withAlphaComponent(0.32), fg: .white, border: Theme.rpPurple)
        ourServerBtn.addAction(UIAction { [weak self] _ in self?.promptOurCustomServer() }, for: .touchUpInside)

        for b in [primaryCTA, ourServerBtn, secondaryBtnB, secondaryBtnA] {
            actionRow.addArrangedSubview(b)
        }

        let guide = view.safeAreaLayoutGuide
        let hPad: CGFloat = Theme.isPad ? 28 : 16
        let topCardBottom = Theme.isCompactPhone ? 42 : 52
        let cardHeightMult: CGFloat = Theme.isPad ? 0.56 : (Theme.isCompactPhone ? 0.48 : 0.52)

        // Anchor relative to bottom cleanly so it never clips on iPhone 8 (375pt height) or iPad!
        _ = (topCardBottom, cardHeightMult)
        NSLayoutConstraint.activate([
            bottomPanel.leadingAnchor.constraint(equalTo: guide.leadingAnchor, constant: hPad),
            bottomPanel.trailingAnchor.constraint(equalTo: guide.trailingAnchor, constant: -hPad),
            bottomPanel.bottomAnchor.constraint(equalTo: guide.bottomAnchor, constant: Theme.isCompactPhone ? -6 : -12),
            bottomPanel.heightAnchor.constraint(equalToConstant: Theme.isPad ? 112 : (Theme.isCompactPhone ? 76 : 92)),

            hintBox.leadingAnchor.constraint(equalTo: guide.leadingAnchor, constant: hPad),
            hintBox.trailingAnchor.constraint(equalTo: guide.trailingAnchor, constant: -hPad),
            hintBox.bottomAnchor.constraint(equalTo: bottomPanel.topAnchor, constant: Theme.isCompactPhone ? -5 : -8),
            hintBox.heightAnchor.constraint(equalToConstant: Theme.isCompactPhone ? 26 : 32),

            hintLabel.leadingAnchor.constraint(equalTo: hintBox.leadingAnchor, constant: 12),
            hintLabel.trailingAnchor.constraint(equalTo: hintBox.trailingAnchor, constant: -12),
            hintLabel.centerYAnchor.constraint(equalTo: hintBox.centerYAnchor),

            actionRow.leadingAnchor.constraint(equalTo: bottomPanel.leadingAnchor, constant: 12),
            actionRow.topAnchor.constraint(equalTo: bottomPanel.topAnchor, constant: Theme.isCompactPhone ? 8 : 12),

            panelHeaderLabel.trailingAnchor.constraint(equalTo: bottomPanel.trailingAnchor, constant: -14),
            panelHeaderLabel.centerYAnchor.constraint(equalTo: actionRow.centerYAnchor),
            panelHeaderLabel.leadingAnchor.constraint(greaterThanOrEqualTo: actionRow.trailingAnchor, constant: 10),

            panelBodyLabel.leadingAnchor.constraint(equalTo: bottomPanel.leadingAnchor, constant: 14),
            panelBodyLabel.trailingAnchor.constraint(equalTo: bottomPanel.trailingAnchor, constant: -14),
            panelBodyLabel.bottomAnchor.constraint(equalTo: bottomPanel.bottomAnchor, constant: Theme.isCompactPhone ? -7 : -11),
        ])
    }

    private func configureButton(_ button: UIButton, title: String, bg: UIColor, fg: UIColor, border: UIColor?) {
        var cfg = UIButton.Configuration.filled()
        cfg.title = title
        cfg.cornerStyle = .medium
        cfg.baseBackgroundColor = bg
        cfg.baseForegroundColor = fg
        cfg.contentInsets = NSDirectionalEdgeInsets(
            top: Theme.isCompactPhone ? 5 : 7,
            leading: Theme.isCompactPhone ? 9 : 13,
            bottom: Theme.isCompactPhone ? 5 : 7,
            trailing: Theme.isCompactPhone ? 9 : 13
        )
        cfg.titleTextAttributesTransformer = UIConfigurationTextAttributesTransformer { a in
            var a = a; a.font = Theme.body(Theme.isCompactPhone ? 10.5 : 12, .heavy); return a
        }
        button.configuration = cfg
        button.layer.cornerRadius = 9
        button.clipsToBounds = true
        if let border {
            button.layer.borderWidth = 1.2
            button.layer.borderColor = border.cgColor
        } else {
            button.layer.borderWidth = 0
        }
    }

    // MARK: - Selection State

    private func selectMode(_ mode: GameSettings.OnlineSessionMode, animated: Bool) {
        selectedMode = mode
        GameSettings.shared.onlineSessionMode = mode
        for item in cards {
            item.view.setSelected(item.mode == mode, animated: animated)
        }
        if animated { UIImpactFeedbackGenerator(style: .light).impactOccurred() }

        let customIP = GameSettings.shared.customOnlineServerIP
        switch mode {
        case .solo:
            hintLabel.text = AppLanguage.tr(
                ar: "تجول حر في GTA Online بمفردك بالكامل — سياراتك، مهامك، وخريطة لوس سانتوس بدون لاعبين آخرين.",
                en: "Play GTA Online completely solo on Los Santos with your vehicles, heists, and zero interruptions."
            )
            panelHeaderLabel.text = AppLanguage.tr(ar: "جلسة فردية · Solo Online", en: "Solo Online Session")
            panelBodyLabel.text = AppLanguage.tr(
                ar: "تشتغل خريطة لوس سانتوس أونلاين بالكامل (مع نقال GTA الأصلي + قائمة الغش VIP + استدعاء السيارات تحت الخريطة).",
                en: "Full Los Santos Online free roam with original GTA phone, Free VIP Cheats, and instant vehicle spawner."
            )
            secondaryBtnA.isHidden = true
            secondaryBtnB.isHidden = true
            ourServerBtn.isHidden = true
            primaryCTA.configuration?.title = AppLanguage.tr(ar: "دخول الأونلاين الفردي ▶", en: "Play Solo Online ▶")

        case .host:
            let code = GameSettings.shared.onlineSessionCode
            hintLabel.text = AppLanguage.tr(
                ar: "استضف جلسة أونلاين خاصة بك — رمز دعوتك الجاهز: \(code) (شاركه مع أصدقائك للانضمام).",
                en: "Host your own Online session — your room code: \(code). Share it with friends to join."
            )
            panelHeaderLabel.text = AppLanguage.tr(ar: "استضافة غرفة أصدقاء · \(code)", en: "Host Room · \(code)")
            panelBodyLabel.text = AppLanguage.tr(
                ar: "اضغط نسخ رمز الدعوة وأرسله لأصدقائك عبر تيليجرام أو واتساب، ثم اضغط بدء الاستضافة للدخول للخريطة.",
                en: "Copy your invite code and send it to friends, then tap Start Hosting to launch the Online session."
            )
            secondaryBtnA.isHidden = false
            secondaryBtnB.isHidden = false
            ourServerBtn.isHidden = true
            secondaryBtnA.configuration?.title = AppLanguage.tr(ar: "نسخ رمز الدعوة", en: "Copy Invite Code")
            secondaryBtnB.configuration?.title = AppLanguage.tr(ar: "تغيير الرمز", en: "New Code")
            primaryCTA.configuration?.title = AppLanguage.tr(ar: "بدء الاستضافة واللعب ▶", en: "Start Hosting ▶")

        case .join:
            let serverStatus = customIP.isEmpty
                ? AppLanguage.tr(ar: "لم يُضف عنوان سيرفرنا بعد — اضغط (سيرفرنا المخصص) لإضافته لاحقاً أو الصق رمز دعوة صديقك.", en: "Custom server not set yet — tap Our Server to add it later, or paste a friend's invite code.")
                : AppLanguage.tr(ar: "سيرفرنا المخصص متصل وجاهز: \(customIP)", en: "Our Custom Server ready: \(customIP)")
            hintLabel.text = AppLanguage.tr(
                ar: "اختر الانضمام عبر سيرفرنا المخصص أو أدخل/الصق رمز الجلسة من صديقك.",
                en: "Join via Our Custom Server, pick a nearby session, or enter a friend's session code."
            )
            panelHeaderLabel.text = AppLanguage.tr(ar: "الجلسات القريبة وسيرفرنا", en: "Nearby Sessions & Our Server")
            panelBodyLabel.text = serverStatus
            secondaryBtnA.isHidden = false
            secondaryBtnB.isHidden = false
            ourServerBtn.isHidden = false
            secondaryBtnA.configuration?.title = AppLanguage.tr(ar: "لصق رمز الدعوة", en: "Paste Invite")
            secondaryBtnB.configuration?.title = AppLanguage.tr(ar: "إدخال رمز الجلسة", en: "Enter Code")
            primaryCTA.configuration?.title = AppLanguage.tr(ar: "الانضمام والدخول ▶", en: "Join & Play ▶")
        }
    }

    // MARK: - Actions

    private func handleSecondaryA() {
        switch selectedMode {
        case .host:
            let code = GameSettings.shared.onlineSessionCode
            UIPasteboard.general.string = code
            showToast(AppLanguage.tr(ar: "تم نسخ رمز الدعوة: \(code) ✓", en: "Invite code copied: \(code) ✓"))
        case .join:
            if let clip = UIPasteboard.general.string?.trimmingCharacters(in: .whitespacesAndNewlines), !clip.isEmpty {
                GameSettings.shared.onlineSessionCode = clip
                GameSettings.shared.selectedServerName = AppLanguage.tr(ar: "جلسة \(clip)", en: "Session \(clip)")
                GameSettings.shared.selectedServerIP = clip
                showToast(AppLanguage.tr(ar: "تم لصق رمز الدعوة: \(clip) ✓", en: "Pasted invite: \(clip) ✓"))
                selectMode(.join, animated: false)
            } else {
                showToast(AppLanguage.tr(ar: "الحافظة فارغة — انسخ رمز الدعوة أولاً", en: "Clipboard is empty — copy a code first"))
            }
        case .solo:
            break
        }
    }

    private func handleSecondaryB() {
        switch selectedMode {
        case .host:
            let newCode = "FIVE-\(Int.random(in: 1000...9999))"
            GameSettings.shared.onlineSessionCode = newCode
            selectMode(.host, animated: false)
        case .join:
            let alert = UIAlertController(
                title: AppLanguage.tr(ar: "إدخال رمز الجلسة", en: "Enter Session Code"),
                message: AppLanguage.tr(ar: "اكتب رمز الجلسة أو عنوان IP الخاص بصديقك:", en: "Enter your friend's session code or server IP:"),
                preferredStyle: .alert
            )
            alert.addTextField { tf in
                tf.placeholder = "FIVE-4821"
                tf.text = GameSettings.shared.onlineSessionCode
            }
            alert.addAction(UIAlertAction(title: AppLanguage.tr(ar: "إلغاء", en: "Cancel"), style: .cancel))
            alert.addAction(UIAlertAction(title: AppLanguage.tr(ar: "دخول", en: "Join"), style: .default) { [weak self] _ in
                let code = alert.textFields?.first?.text?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
                guard !code.isEmpty else { return }
                GameSettings.shared.onlineSessionCode = code
                GameSettings.shared.selectedServerName = AppLanguage.tr(ar: "جلسة \(code)", en: "Session \(code)")
                GameSettings.shared.selectedServerIP = code
                self?.launchSelectedMode()
            })
            present(alert, animated: true)
        case .solo:
            break
        }
    }

    private func promptOurCustomServer() {
        let alert = UIAlertController(
            title: AppLanguage.tr(ar: "سيرفرنا المخصص للأونلاين", en: "Our Custom Online Server"),
            message: AppLanguage.tr(
                ar: "أدخل عنوان سيرفرنا الخاص (IP:Port أو رابط السيرفر) ليحفظه التطبيق تلقائياً:",
                en: "Enter our custom server IP:Port or address to save it for instant joining:"
            ),
            preferredStyle: .alert
        )
        alert.addTextField { tf in
            tf.placeholder = "play.fiverp-server.com:6672"
            tf.text = GameSettings.shared.customOnlineServerIP
            tf.keyboardType = .URL
        }
        alert.addAction(UIAlertAction(title: AppLanguage.tr(ar: "إلغاء", en: "Cancel"), style: .cancel))
        alert.addAction(UIAlertAction(title: AppLanguage.tr(ar: "حفظ والاتصال", en: "Save & Connect"), style: .default) { [weak self] _ in
            let ip = alert.textFields?.first?.text?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
            GameSettings.shared.customOnlineServerIP = ip
            if !ip.isEmpty {
                GameSettings.shared.selectedServerName = AppLanguage.tr(ar: "سيرفرنا المخصص · FIVE RP", en: "Our Custom Server · FIVE RP")
                GameSettings.shared.selectedServerIP = ip
            }
            self?.selectMode(.join, animated: false)
        })
        present(alert, animated: true)
    }

    private func launchSelectedMode() {
        let target: String
        switch selectedMode {
        case .solo:
            target = AppLanguage.tr(ar: "أونلاين فردي · تجول حر", en: "Solo Online Free Roam")
            GameSettings.shared.selectedServerName = target
            GameSettings.shared.selectedServerIP = "solo.local"
            GameSettings.shared.selectedOnlineMissionID = "freeroam"
        case .host:
            let code = GameSettings.shared.onlineSessionCode
            target = AppLanguage.tr(ar: "استضافة أصدقاء · \(code)", en: "Hosted Room · \(code)")
            GameSettings.shared.selectedServerName = target
            GameSettings.shared.selectedServerIP = code
        case .join:
            let custom = GameSettings.shared.customOnlineServerIP
            let code = GameSettings.shared.onlineSessionCode
            target = custom.isEmpty ? code : custom
            GameSettings.shared.selectedServerName = custom.isEmpty
                ? AppLanguage.tr(ar: "جلسة أونلاين · \(code)", en: "Online Session · \(code)")
                : AppLanguage.tr(ar: "سيرفرنا المخصص", en: "Our Custom Server")
            GameSettings.shared.selectedServerIP = target
        }

        UIImpactFeedbackGenerator(style: .medium).impactOccurred()
        let mode = selectedMode
        let handler = onLaunchOnline
        dismiss(animated: true) {
            handler?(mode, target)
        }
    }

    private func showToast(_ text: String) {
        let lbl = UILabel()
        lbl.text = "  \(text)  "
        lbl.font = Theme.body(12.5, .bold)
        lbl.textColor = .black
        lbl.backgroundColor = Theme.goldAccent
        lbl.layer.cornerRadius = 14
        lbl.clipsToBounds = true
        lbl.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(lbl)
        NSLayoutConstraint.activate([
            lbl.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            lbl.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 46),
            lbl.heightAnchor.constraint(equalToConstant: 30),
        ])
        DispatchQueue.main.asyncAfter(deadline: .now() + 2.0) {
            UIView.animate(withDuration: 0.25, animations: { lbl.alpha = 0 }) { _ in lbl.removeFromSuperview() }
        }
    }
}

// MARK: - Tall Portrait GTA Online Card (matches Image 1)

private final class OnlineCardView: UIControl {
    private let imageView = UIImageView()
    private let footer = UIView()
    private let titleLabel = UILabel()
    private let subLabel = UILabel()
    private let selectedBadge = UILabel()

    init(imageName: String, title: String, subtitle: String) {
        super.init(frame: .zero)
        clipsToBounds = true
        layer.cornerRadius = 10
        layer.cornerCurve = .continuous
        layer.borderWidth = 1.5
        layer.borderColor = UIColor(white: 1, alpha: 0.22).cgColor
        backgroundColor = UIColor(red: 0.06, green: 0.06, blue: 0.08, alpha: 1)

        imageView.image = UIImage(named: imageName) ?? UIImage(named: "HeroOnline") ?? UIImage(named: "StartBackground")
        imageView.contentMode = .scaleAspectFill
        imageView.clipsToBounds = true
        imageView.isUserInteractionEnabled = false
        imageView.translatesAutoresizingMaskIntoConstraints = false
        addSubview(imageView)

        footer.backgroundColor = UIColor.black.withAlphaComponent(0.92)
        footer.isUserInteractionEnabled = false
        footer.translatesAutoresizingMaskIntoConstraints = false
        addSubview(footer)

        titleLabel.text = title
        titleLabel.font = Theme.display(Theme.isPad ? 15 : (Theme.isCompactPhone ? 10.5 : 12.5), .heavy)
        titleLabel.textColor = .white
        titleLabel.textAlignment = .center
        titleLabel.adjustsFontSizeToFitWidth = true
        titleLabel.minimumScaleFactor = 0.72
        titleLabel.translatesAutoresizingMaskIntoConstraints = false
        footer.addSubview(titleLabel)

        subLabel.text = subtitle
        subLabel.font = Theme.body(Theme.isPad ? 10.5 : 9, .medium)
        subLabel.textColor = Theme.secondaryText
        subLabel.textAlignment = .center
        subLabel.adjustsFontSizeToFitWidth = true
        subLabel.minimumScaleFactor = 0.72
        subLabel.isHidden = Theme.isCompactPhone
        subLabel.translatesAutoresizingMaskIntoConstraints = false
        footer.addSubview(subLabel)

        selectedBadge.text = AppLanguage.tr(ar: "  محدد  ", en: "  SELECTED  ")
        selectedBadge.font = Theme.display(Theme.isCompactPhone ? 10 : 11.5, .black)
        selectedBadge.textColor = UIColor(red: 0.06, green: 0.06, blue: 0.08, alpha: 1)
        selectedBadge.backgroundColor = Theme.goldAccent
        selectedBadge.layer.cornerRadius = 5
        selectedBadge.clipsToBounds = true
        selectedBadge.isHidden = true
        selectedBadge.translatesAutoresizingMaskIntoConstraints = false
        addSubview(selectedBadge)

        let footerH: CGFloat = Theme.isPad ? 54 : (Theme.isCompactPhone ? 32 : 42)
        NSLayoutConstraint.activate([
            footer.leadingAnchor.constraint(equalTo: leadingAnchor),
            footer.trailingAnchor.constraint(equalTo: trailingAnchor),
            footer.bottomAnchor.constraint(equalTo: bottomAnchor),
            footer.heightAnchor.constraint(equalToConstant: footerH),

            imageView.leadingAnchor.constraint(equalTo: leadingAnchor),
            imageView.trailingAnchor.constraint(equalTo: trailingAnchor),
            imageView.topAnchor.constraint(equalTo: topAnchor),
            imageView.bottomAnchor.constraint(equalTo: footer.topAnchor),

            titleLabel.leadingAnchor.constraint(equalTo: footer.leadingAnchor, constant: 6),
            titleLabel.trailingAnchor.constraint(equalTo: footer.trailingAnchor, constant: -6),
            titleLabel.topAnchor.constraint(equalTo: footer.topAnchor, constant: Theme.isCompactPhone ? 7 : 6),

            subLabel.leadingAnchor.constraint(equalTo: footer.leadingAnchor, constant: 6),
            subLabel.trailingAnchor.constraint(equalTo: footer.trailingAnchor, constant: -6),
            subLabel.bottomAnchor.constraint(equalTo: footer.bottomAnchor, constant: -5),

            selectedBadge.topAnchor.constraint(equalTo: topAnchor, constant: 8),
            selectedBadge.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 8),
            selectedBadge.heightAnchor.constraint(equalToConstant: Theme.isCompactPhone ? 20 : 24),
        ])
    }

    required init?(coder: NSCoder) { fatalError("init(coder:) is not used") }

    func setSelected(_ selected: Bool, animated: Bool) {
        selectedBadge.isHidden = !selected
        let updates = {
            self.layer.borderColor = (selected ? Theme.goldAccent : UIColor(white: 1, alpha: 0.22)).cgColor
            self.layer.borderWidth = selected ? 3.2 : 1.2
            self.transform = selected ? CGAffineTransform(scaleX: 1.02, y: 1.02) : .identity
        }
        if animated {
            UIView.animate(withDuration: 0.18, animations: updates)
        } else {
            updates()
        }
    }
}
