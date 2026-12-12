import Foundation

/// One press of the game's own controller. Triggers are axes, not buttons.
enum CheatInput {
    case button(PadButtons)
    case leftTrigger
    case rightTrigger

    var state: PGPadState {
        var state = PGPadState()
        switch self {
        case .button(let buttons): state.padButtons = buttons
        case .leftTrigger: state.leftTrigger = 1
        case .rightTrigger: state.rightTrigger = 1
        }
        return state
    }
}

enum StoryCheatCategory: String, CaseIterable {
    case player
    case weapons
    case vehicles
    case world
    case vipFree
}

/// Story-mode cheats the game already accepts from a controller. Names match
/// the words people type on PC; the presses are the official Xbox sequences.
struct StoryCheat {
    let title: String
    let arabicTitle: String
    let detail: String
    let arabicDetail: String
    let category: StoryCheatCategory
    let symbol: String
    let inputs: [CheatInput]

    var localizedTitle: String { AppLanguage.tr(ar: arabicTitle, en: AppLanguage.choose(title)) }
    var localizedDetail: String { AppLanguage.tr(ar: arabicDetail, en: AppLanguage.choose(detail)) }
}

enum StoryCheats {
    private static func button(_ button: PadButtons) -> CheatInput { .button(button) }

    static let all: [StoryCheat] = [
        // Player
        StoryCheat(title: "Invincibility", arabicTitle: "حصانة مؤقتة (5 دقائق)",
                   detail: "About 5 minutes. Tap again to refresh.", arabicDetail: "حصانة كاملة لمدة 5 دقائق ضد الرصاص والانفجارات.",
                   category: .player, symbol: "shield.fill", inputs: invincibility),
        StoryCheat(title: "Health and armor", arabicTitle: "دم ودرع كامل",
                   detail: "Fills health and armor.", arabicDetail: "تعبئة الصحة والدرع 100% فوراً.",
                   category: .player, symbol: "heart.fill", inputs: health),
        StoryCheat(title: "Recharge ability", arabicTitle: "شحن القدرة الخاصة",
                   detail: "Refills the character's special ability meter.", arabicDetail: "إعادة شحن القدرة الخاصة للشخصية بالكامل.",
                   category: .player, symbol: "bolt.fill", inputs: rechargeAbility),
        StoryCheat(title: "Fast run", arabicTitle: "جري سريع خارق",
                   detail: "Sprint speed. Tap again to turn it off.", arabicDetail: "تفعيل سرعة الركض الخارقة (اضغط مجدداً للإلغاء).",
                   category: .player, symbol: "figure.run", inputs: fastRun),
        StoryCheat(title: "Fast swim", arabicTitle: "سباحة سريعة",
                   detail: "Swim speed. Tap again to turn it off.", arabicDetail: "تفعيل سرعة السباحة الخارقة.",
                   category: .player, symbol: "figure.pool.swim", inputs: fastSwim),
        StoryCheat(title: "Super jump", arabicTitle: "قفز خارق (VIP مجاني)",
                   detail: "Jump extremely high across buildings.", arabicDetail: "قفزة خارقة عالية جداً فوق المباني.",
                   category: .vipFree, symbol: "arrow.up.circle.fill", inputs: superJump),
        StoryCheat(title: "Raise wanted level", arabicTitle: "رفع نجوم الشرطة",
                   detail: "Adds one star.", arabicDetail: "إضافة نجمة مطاردة واحدة.",
                   category: .player, symbol: "star.fill", inputs: wantedUp),
        StoryCheat(title: "Lower wanted level", arabicTitle: "خفض نجوم الشرطة",
                   detail: "Removes one star.", arabicDetail: "إزالة نجمة مطاردة واحدة.",
                   category: .player, symbol: "star.slash.fill", inputs: wantedDown),
        StoryCheat(title: "Parachute", arabicTitle: "مظلة هبوط",
                   detail: "Puts a parachute on you.", arabicDetail: "تجهيز مظلة قفز فورية على ظهر الشخصية.",
                   category: .player, symbol: "wind", inputs: parachute),

        // Weapons & Combat VIP
        StoryCheat(title: "Weapons and ammo", arabicTitle: "كل الأسلحة والذخيرة",
                   detail: "Gives weapons and fills ammo.", arabicDetail: "إعطاء جميع الأسلحة مع ذخيرة كاملة مجاناً.",
                   category: .weapons, symbol: "scope", inputs: weapons),
        StoryCheat(title: "Explosive ammo", arabicTitle: "رصاص متفجر (VIP مجاني)",
                   detail: "Every shot explodes on impact.", arabicDetail: "كل طلقة تنفجر فور الاصطدام بالهدف.",
                   category: .vipFree, symbol: "flame.fill", inputs: explosiveAmmo),
        StoryCheat(title: "Flaming bullets", arabicTitle: "رصاص مشتعل (VIP مجاني)",
                   detail: "Bullets set targets on fire.", arabicDetail: "إشعال النيران في الأهداف والسيارات عند إطلاق النار.",
                   category: .weapons, symbol: "sparkles", inputs: flamingBullets),
        StoryCheat(title: "Explosive melee", arabicTitle: "لكمات متفجرة (VIP مجاني)",
                   detail: "Punches create shockwave explosions.", arabicDetail: "كل لكمة تسبب انفجاراً قوياً.",
                   category: .vipFree, symbol: "burst.fill", inputs: explosiveMelee),
        StoryCheat(title: "Slow motion aim", arabicTitle: "تصويب بطيء سينمائي",
                   detail: "Slows time while aiming (up to 3 levels).", arabicDetail: "تبطيء الزمن أثناء التصويب بدقة سينمائية.",
                   category: .weapons, symbol: "eye.fill", inputs: slowMoAim),

        // World & Physics VIP
        StoryCheat(title: "Skyfall", arabicTitle: "السقوط من السماء (VIP مجاني)",
                   detail: "Drops you from the sky.", arabicDetail: "قفزة حرة من أعلى السماء فوق لوس سانتوس.",
                   category: .vipFree, symbol: "cloud.fill", inputs: skyfall),
        StoryCheat(title: "Moon gravity", arabicTitle: "جاذبية القمر (VIP مجاني)",
                   detail: "Low gravity for cars and jumps.", arabicDetail: "تقليل الجاذبية للسيارات والقفز مثل القمر.",
                   category: .world, symbol: "moon.stars.fill", inputs: moonGravity),
        StoryCheat(title: "Slow motion", arabicTitle: "حركة بطيئة سينمائية",
                   detail: "Slows the entire game world.", arabicDetail: "تبطيء حركة العالم والسيارات بالكامل.",
                   category: .world, symbol: "tortoise.fill", inputs: slowMotion),
        StoryCheat(title: "Slidey cars", arabicTitle: "سيارات الدرفت والانزلاق",
                   detail: "Makes all cars drift smoothly.", arabicDetail: "تحويل قيادة السيارات إلى درفت وانزلاق ممتع.",
                   category: .world, symbol: "car.side.rear.open", inputs: slideyCars),
        StoryCheat(title: "Drunk mode", arabicTitle: "وضع الترنح",
                   detail: "Wobbly camera and walking.", arabicDetail: "تفعيل تأثير الكاميرا والمشي المتأرجح.",
                   category: .world, symbol: "wand.and.stars", inputs: drunkMode),

        // Classic Instant Spawns
        StoryCheat(title: "Spawn Buzzard", arabicTitle: "هليكوبتر هجومية Buzzard",
                   detail: "Attack helicopter. Needs open space.", arabicDetail: "تنزيل مروحية حربية مسلحة فوراً.",
                   category: .vehicles, symbol: "airplane", inputs: buzzard),
        StoryCheat(title: "Spawn Comet", arabicTitle: "سيارة رياضية Comet",
                   detail: "Sports car. Needs room on the road.", arabicDetail: "تنزيل سيارة رياضية سريعة على الطريق.",
                   category: .vehicles, symbol: "car.fill", inputs: comet),
        StoryCheat(title: "Spawn Rapid GT", arabicTitle: "سيارة Rapid GT الرياضية",
                   detail: "Fast sports coupe.", arabicDetail: "تنزيل سيارة كوبيه رياضية سريعة.",
                   category: .vehicles, symbol: "car.2.fill", inputs: rapidGT),
        StoryCheat(title: "Spawn Limo", arabicTitle: "ليموزين VIP فخمة",
                   detail: "Luxury stretch limousine.", arabicDetail: "تنزيل سيارة ليموزين فخمة مجاناً.",
                   category: .vipFree, symbol: "crown.fill", inputs: limo),
        StoryCheat(title: "Spawn Sanchez", arabicTitle: "دراجة صحراوية Sanchez",
                   detail: "Off-road dirt bike.", arabicDetail: "تنزيل دراجة نارية للطرق الوعرة.",
                   category: .vehicles, symbol: "bicycle", inputs: sanchez),
        StoryCheat(title: "Spawn BMX", arabicTitle: "دراجة هوائية BMX",
                   detail: "Stunt bicycle.", arabicDetail: "تنزيل دراجة استعراضية BMX.",
                   category: .vehicles, symbol: "bicycle.circle.fill", inputs: bmx),
        StoryCheat(title: "Spawn Stunt Plane", arabicTitle: "طائرة استعراضية Stunt Plane",
                   detail: "Aerobatic stunt aircraft.", arabicDetail: "تنزيل طائرة استعراضية للطيران الحر.",
                   category: .vipFree, symbol: "airplane.departure", inputs: stuntPlane),
    ]

    private static let invincibility: [CheatInput] = [
        button(.right), button(.a), button(.right), button(.left), button(.right), button(.r1),
        button(.right), button(.left), button(.a), button(.y),
    ]
    private static let health: [CheatInput] = [
        button(.b), button(.l1), button(.y), .rightTrigger, button(.a), button(.x), button(.b),
        button(.right), button(.x), button(.l1), button(.l1), button(.l1),
    ]
    private static let weapons: [CheatInput] = [
        button(.y), .rightTrigger, button(.left), button(.l1), button(.a), button(.right), button(.y),
        button(.down), button(.x), button(.l1), button(.l1), button(.l1),
    ]
    private static let wantedUp: [CheatInput] = [
        button(.r1), button(.r1), button(.b), .rightTrigger, button(.left), button(.right),
        button(.left), button(.right), button(.left), button(.right),
    ]
    private static let wantedDown: [CheatInput] = [
        button(.r1), button(.r1), button(.b), .rightTrigger, button(.right), button(.left),
        button(.right), button(.left), button(.right), button(.left),
    ]
    private static let skyfall: [CheatInput] = [
        button(.l1), .leftTrigger, button(.r1), .rightTrigger, button(.left), button(.right),
        button(.left), button(.right), button(.l1), .leftTrigger, button(.r1), .rightTrigger,
        button(.left), button(.right), button(.left), button(.right),
    ]
    private static let buzzard: [CheatInput] = [
        button(.b), button(.b), button(.l1), button(.b), button(.b), button(.b), button(.l1),
        .leftTrigger, button(.r1), button(.y), button(.b), button(.y),
    ]
    private static let comet: [CheatInput] = [
        button(.r1), button(.b), .rightTrigger, button(.right), button(.l1), .leftTrigger,
        button(.a), button(.a), button(.x), button(.r1),
    ]
    private static let fastRun: [CheatInput] = [
        button(.y), button(.left), button(.right), button(.right), .leftTrigger, button(.l1), button(.x),
    ]
    private static let fastSwim: [CheatInput] = [
        button(.left), button(.left), button(.l1), button(.right), button(.right), .rightTrigger,
        button(.left), .leftTrigger, button(.right),
    ]
    private static let parachute: [CheatInput] = [
        button(.left), button(.right), button(.l1), .leftTrigger, button(.r1), .rightTrigger,
        .rightTrigger, button(.left), button(.left), button(.right), button(.l1),
    ]
    private static let superJump: [CheatInput] = [
        button(.left), button(.left), button(.y), button(.y), button(.right), button(.right),
        button(.left), button(.right), button(.x), button(.r1), .rightTrigger,
    ]
    private static let explosiveAmmo: [CheatInput] = [
        button(.right), button(.x), button(.a), button(.left), button(.r1), .rightTrigger,
        button(.left), button(.right), button(.right), button(.l1), button(.l1), button(.l1),
    ]
    private static let flamingBullets: [CheatInput] = [
        button(.l1), button(.r1), button(.x), button(.r1), button(.left), .rightTrigger,
        button(.r1), button(.left), button(.x), button(.right), button(.l1), button(.l1),
    ]
    private static let explosiveMelee: [CheatInput] = [
        button(.right), button(.left), button(.a), button(.y), button(.r1), button(.b),
        button(.b), button(.b), .leftTrigger,
    ]
    private static let slowMoAim: [CheatInput] = [
        button(.x), .leftTrigger, button(.r1), button(.y), button(.left), button(.x),
        .leftTrigger, button(.right), button(.a),
    ]
    private static let slowMotion: [CheatInput] = [
        button(.y), button(.left), button(.right), button(.right), button(.x), .rightTrigger, button(.r1),
    ]
    private static let moonGravity: [CheatInput] = [
        button(.left), button(.left), button(.l1), button(.r1), button(.l1), button(.right),
        button(.left), button(.l1), button(.left),
    ]
    private static let slideyCars: [CheatInput] = [
        button(.y), button(.r1), button(.r1), button(.left), button(.r1), button(.l1),
        .rightTrigger, button(.l1),
    ]
    private static let rechargeAbility: [CheatInput] = [
        button(.a), button(.a), button(.x), button(.r1), button(.l1), button(.a),
        button(.right), button(.left), button(.a),
    ]
    private static let rapidGT: [CheatInput] = [
        .rightTrigger, button(.l1), button(.b), button(.right), button(.l1), button(.r1),
        button(.right), button(.left), button(.b), .rightTrigger,
    ]
    private static let limo: [CheatInput] = [
        .rightTrigger, button(.right), .leftTrigger, button(.left), button(.left), button(.r1),
        button(.l1), button(.b), button(.right),
    ]
    private static let sanchez: [CheatInput] = [
        button(.b), button(.a), button(.l1), button(.b), button(.b), button(.l1),
        button(.b), button(.r1), .rightTrigger, .leftTrigger, button(.l1), button(.l1),
    ]
    private static let bmx: [CheatInput] = [
        button(.left), button(.left), button(.right), button(.right), button(.left), button(.right),
        button(.x), button(.b), button(.y), button(.r1), .rightTrigger,
    ]
    private static let stuntPlane: [CheatInput] = [
        button(.b), button(.right), button(.l1), .leftTrigger, button(.left), button(.r1),
        button(.l1), button(.l1), button(.left), button(.left), button(.a), button(.y),
    ]
    private static let drunkMode: [CheatInput] = [
        button(.y), button(.right), button(.right), button(.left), button(.right), button(.x),
        button(.b), button(.left),
    ]
}
