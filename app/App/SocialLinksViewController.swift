import UIKit

/// Full-Screen Social Links Modal ("FIVE RP - تابعنا على مواقع التواصل"):
/// - Blurred Los Santos night highway background
/// - Top-right "✕ إغلاق" glass capsule
/// - 3 large square gradient social cards side-by-side: Telegram · Instagram · TikTok
/// - Golden highlight border on selected card + centered glowing golden "متابعة" CTA button
final class SocialLinksViewController: UIViewController {
    private struct Platform {
        let id: String
        let titleAr: String
        let titleEn: String
        let symbol: String
        let topColor: UIColor
        let bottomColor: UIColor
        let accentGlow: UIColor
        let url: URL
    }

    private lazy var platforms: [Platform] = [
        Platform(
            id: "telegram",
            titleAr: "تيليجرام \(Theme.appName)",
            titleEn: "\(Theme.appName) Telegram",
            symbol: "paperplane.fill",
            topColor: UIColor(red: 0.08, green: 0.44, blue: 0.78, alpha: 0.92),
            bottomColor: UIColor(red: 0.03, green: 0.16, blue: 0.34, alpha: 0.95),
            accentGlow: UIColor(red: 0.18, green: 0.68, blue: 0.98, alpha: 1),
            url: Theme.telegramURL
        ),
        Platform(
            id: "instagram",
            titleAr: "انستغرام \(Theme.appName)",
            titleEn: "\(Theme.appName) Instagram",
            symbol: "camera.aperture",
            topColor: UIColor(red: 0.58, green: 0.14, blue: 0.52, alpha: 0.92),
            bottomColor: UIColor(red: 0.24, green: 0.06, blue: 0.24, alpha: 0.95),
            accentGlow: UIColor(red: 0.94, green: 0.34, blue: 0.56, alpha: 1),
            url: Theme.instagramURL
        ),
        Platform(
            id: "tiktok",
            titleAr: "تيك توك \(Theme.appName)",
            titleEn: "\(Theme.appName) TikTok",
            symbol: "music.note",
            topColor: UIColor(red: 0.09, green: 0.11, blue: 0.15, alpha: 0.94),
            bottomColor: UIColor(red: 0.03, green: 0.04, blue: 0.06, alpha: 0.96),
            accentGlow: UIColor(red: 0.14, green: 0.92, blue: 0.88, alpha: 1),
            url: Theme.tiktokURL
        ),
    ]

    private var selectedIndex = 0
    private var cardViews: [SocialPlatformCardView] = []
    private let followButton = UIButton(type: .system)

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
        setupContent()
        selectPlatform(0, animated: false)
    }

    private func setupBackdrop() {
        let bg = UIImageView(image: UIImage(named: "HeroUltimate") ?? UIImage(named: "StartBackground"))
        bg.contentMode = .scaleAspectFill
        bg.clipsToBounds = true
        bg.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(bg)

        let blur = UIVisualEffectView(effect: UIBlurEffect(style: .systemChromeMaterialDark))
        blur.alpha = 0.72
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

    private func setupContent() {
        let guide = view.safeAreaLayoutGuide
        let hPad: CGFloat = Theme.isPad ? 32 : 18

        // Top-right close capsule ("✕ إغلاق")
        let closeBtn = UIButton(type: .system)
        var closeCfg = UIButton.Configuration.filled()
        closeCfg.title = AppLanguage.tr(ar: "✕ إغلاق", en: "✕ Close")
        closeCfg.cornerStyle = .capsule
        closeCfg.baseBackgroundColor = UIColor(white: 1, alpha: 0.14)
        closeCfg.baseForegroundColor = .white
        closeCfg.contentInsets = NSDirectionalEdgeInsets(top: 7, leading: 16, bottom: 7, trailing: 16)
        closeCfg.titleTextAttributesTransformer = UIConfigurationTextAttributesTransformer { a in
            var a = a; a.font = Theme.body(Theme.isCompactPhone ? 12 : 14, .bold); return a
        }
        closeBtn.configuration = closeCfg
        closeBtn.layer.borderWidth = 1
        closeBtn.layer.borderColor = UIColor(white: 1, alpha: 0.25).cgColor
        closeBtn.layer.cornerRadius = 17
        closeBtn.clipsToBounds = true
        closeBtn.translatesAutoresizingMaskIntoConstraints = false
        closeBtn.addAction(UIAction { [weak self] _ in self?.dismiss(animated: true) }, for: .touchUpInside)
        view.addSubview(closeBtn)

        // Centered Title ("FIVE RP - تابعنا على مواقع التواصل")
        let header = UILabel()
        header.text = AppLanguage.tr(ar: "\(Theme.appName) - تابعنا على مواقع التواصل", en: "\(Theme.appName) - Follow Us on Social Media")
        header.font = Theme.display(Theme.isPad ? 26 : (Theme.isCompactPhone ? 17 : 21), .black)
        header.textColor = .white
        header.textAlignment = .center
        header.adjustsFontSizeToFitWidth = true
        header.minimumScaleFactor = 0.75
        header.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(header)

        // 3 Square Cards Row
        let cardsRow = UIStackView()
        cardsRow.semanticContentAttribute = .forceLeftToRight
        cardsRow.axis = .horizontal
        cardsRow.spacing = Theme.isPad ? 22 : (Theme.isCompactPhone ? 12 : 16)
        cardsRow.alignment = .top
        cardsRow.distribution = .fillEqually
        cardsRow.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(cardsRow)

        let cardSide: CGFloat = Theme.isPad ? 200 : (Theme.isCompactPhone ? 124 : 152)
        for (idx, p) in platforms.enumerated() {
            let card = SocialPlatformCardView(
                title: AppLanguage.tr(ar: p.titleAr, en: p.titleEn),
                symbol: p.symbol,
                topColor: p.topColor,
                bottomColor: p.bottomColor,
                accentGlow: p.accentGlow,
                boxSize: cardSide
            )
            card.addAction(UIAction { [weak self] _ in
                guard let self else { return }
                if self.selectedIndex == idx {
                    self.openSelectedPlatform()
                } else {
                    self.selectPlatform(idx, animated: true)
                }
            }, for: .touchUpInside)
            cardViews.append(card)
            cardsRow.addArrangedSubview(card)
        }

        // Golden Yellow "متابعة" CTA Button
        var followCfg = UIButton.Configuration.filled()
        followCfg.title = AppLanguage.tr(ar: "متابعة", en: "Follow Now")
        followCfg.cornerStyle = .large
        followCfg.baseBackgroundColor = Theme.goldAccent
        followCfg.baseForegroundColor = UIColor(red: 0.06, green: 0.06, blue: 0.08, alpha: 1)
        followCfg.titleTextAttributesTransformer = UIConfigurationTextAttributesTransformer { a in
            var a = a; a.font = Theme.display(Theme.isPad ? 20 : (Theme.isCompactPhone ? 15 : 17.5), .black); return a
        }
        followButton.configuration = followCfg
        followButton.layer.shadowColor = Theme.goldAccent.cgColor
        followButton.layer.shadowOpacity = 0.40
        followButton.layer.shadowRadius = 18
        followButton.layer.shadowOffset = .zero
        followButton.translatesAutoresizingMaskIntoConstraints = false
        followButton.addAction(UIAction { [weak self] _ in self?.openSelectedPlatform() }, for: .touchUpInside)
        view.addSubview(followButton)

        let totalRowWidth = cardSide * 3 + (Theme.isPad ? 44 : (Theme.isCompactPhone ? 24 : 32))
        NSLayoutConstraint.activate([
            closeBtn.topAnchor.constraint(equalTo: guide.topAnchor, constant: Theme.isCompactPhone ? 10 : 16),
            closeBtn.trailingAnchor.constraint(equalTo: guide.trailingAnchor, constant: -hPad),
            closeBtn.heightAnchor.constraint(equalToConstant: Theme.isCompactPhone ? 32 : 36),

            header.centerYAnchor.constraint(equalTo: closeBtn.centerYAnchor),
            header.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            header.leadingAnchor.constraint(greaterThanOrEqualTo: guide.leadingAnchor, constant: 16),
            header.trailingAnchor.constraint(lessThanOrEqualTo: closeBtn.leadingAnchor, constant: -10),

            cardsRow.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            cardsRow.centerYAnchor.constraint(equalTo: view.centerYAnchor, constant: Theme.isCompactPhone ? -8 : -10),
            cardsRow.widthAnchor.constraint(equalToConstant: totalRowWidth),

            followButton.topAnchor.constraint(equalTo: cardsRow.bottomAnchor, constant: Theme.isPad ? 24 : (Theme.isCompactPhone ? 10 : 16)),
            followButton.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            followButton.widthAnchor.constraint(equalToConstant: Theme.isPad ? 270 : (Theme.isCompactPhone ? 190 : 230)),
            followButton.heightAnchor.constraint(equalToConstant: Theme.isPad ? 52 : (Theme.isCompactPhone ? 38 : 46)),
        ])
    }

    private func selectPlatform(_ index: Int, animated: Bool) {
        selectedIndex = index
        for (i, card) in cardViews.enumerated() {
            card.setSelected(i == index, animated: animated)
        }
        if animated { UIImpactFeedbackGenerator(style: .light).impactOccurred() }
    }

    private func openSelectedPlatform() {
        let p = platforms[selectedIndex]
        UIImpactFeedbackGenerator(style: .medium).impactOccurred()
        UIApplication.shared.open(p.url, options: [:], completionHandler: nil)
    }
}

// MARK: - Square Glossy Social Platform Card

private final class SocialPlatformCardView: UIControl {
    private let box = UIView()
    private let titleLabel = UILabel()

    init(title: String, symbol: String, topColor: UIColor, bottomColor: UIColor, accentGlow: UIColor, boxSize: CGFloat) {
        super.init(frame: .zero)

        box.clipsToBounds = true
        box.layer.cornerRadius = Theme.isCompactPhone ? 16 : 22
        box.layer.cornerCurve = .continuous
        box.layer.borderWidth = 1.5
        box.layer.borderColor = UIColor(white: 1, alpha: 0.16).cgColor
        box.isUserInteractionEnabled = false
        box.translatesAutoresizingMaskIntoConstraints = false
        addSubview(box)

        let gradient = GradientView(colors: [topColor, bottomColor], locations: [0, 1], horizontal: false)
        gradient.translatesAutoresizingMaskIntoConstraints = false
        box.addSubview(gradient)

        let circle = UIView()
        circle.backgroundColor = accentGlow.withAlphaComponent(0.24)
        circle.layer.borderWidth = 1.5
        circle.layer.borderColor = accentGlow.withAlphaComponent(0.65).cgColor
        let circleSize: CGFloat = boxSize * 0.52
        circle.layer.cornerRadius = circleSize / 2
        circle.translatesAutoresizingMaskIntoConstraints = false
        box.addSubview(circle)

        let icon = UIImageView(image: UIImage(systemName: symbol, withConfiguration: UIImage.SymbolConfiguration(pointSize: boxSize * 0.25, weight: .bold)))
        icon.tintColor = .white
        icon.contentMode = .scaleAspectFit
        icon.translatesAutoresizingMaskIntoConstraints = false
        circle.addSubview(icon)

        titleLabel.text = title
        titleLabel.font = Theme.display(Theme.isPad ? 16 : (Theme.isCompactPhone ? 12 : 14), .bold)
        titleLabel.textColor = .white
        titleLabel.textAlignment = .center
        titleLabel.adjustsFontSizeToFitWidth = true
        titleLabel.minimumScaleFactor = 0.78
        titleLabel.isUserInteractionEnabled = false
        titleLabel.translatesAutoresizingMaskIntoConstraints = false
        addSubview(titleLabel)

        NSLayoutConstraint.activate([
            box.topAnchor.constraint(equalTo: topAnchor),
            box.centerXAnchor.constraint(equalTo: centerXAnchor),
            box.widthAnchor.constraint(equalToConstant: boxSize),
            box.heightAnchor.constraint(equalToConstant: boxSize),

            gradient.leadingAnchor.constraint(equalTo: box.leadingAnchor),
            gradient.trailingAnchor.constraint(equalTo: box.trailingAnchor),
            gradient.topAnchor.constraint(equalTo: box.topAnchor),
            gradient.bottomAnchor.constraint(equalTo: box.bottomAnchor),

            circle.centerXAnchor.constraint(equalTo: box.centerXAnchor),
            circle.centerYAnchor.constraint(equalTo: box.centerYAnchor),
            circle.widthAnchor.constraint(equalToConstant: circleSize),
            circle.heightAnchor.constraint(equalToConstant: circleSize),

            icon.centerXAnchor.constraint(equalTo: circle.centerXAnchor),
            icon.centerYAnchor.constraint(equalTo: circle.centerYAnchor),

            titleLabel.topAnchor.constraint(equalTo: box.bottomAnchor, constant: Theme.isCompactPhone ? 6 : 10),
            titleLabel.leadingAnchor.constraint(equalTo: leadingAnchor),
            titleLabel.trailingAnchor.constraint(equalTo: trailingAnchor),
            titleLabel.bottomAnchor.constraint(equalTo: bottomAnchor),
        ])
    }

    required init?(coder: NSCoder) { fatalError("init(coder:) is not used") }

    func setSelected(_ selected: Bool, animated: Bool) {
        let updates = {
            self.box.layer.borderColor = (selected ? Theme.goldAccent : UIColor(white: 1, alpha: 0.18)).cgColor
            self.box.layer.borderWidth = selected ? 3.5 : 1.4
            self.titleLabel.textColor = selected ? Theme.goldAccent : .white
            self.transform = selected ? CGAffineTransform(scaleX: 1.04, y: 1.04) : .identity
        }
        if animated {
            UIView.animate(withDuration: 0.20, animations: updates)
        } else {
            updates()
        }
    }
}
