import UIKit

/// Data models powering the 3 modes:
/// 1) GTA V Story Mode (classic story campaign missions)
/// 2) GTA Online (GTA Online heists & missions)
/// 3) FiveM Real Life RP (gangs, smartphone, vehicles/garage, jobs & economy)

// MARK: - Story Mode Missions Preview

struct StoryMissionInfo {
    let titleAr: String
    let titleEn: String
    let subtitleAr: String
    let subtitleEn: String
    let symbol: String

    var title: String { AppLanguage.tr(ar: titleAr, en: titleEn) }
    var subtitle: String { AppLanguage.tr(ar: subtitleAr, en: subtitleEn) }

    static let highlights: [StoryMissionInfo] = [
        StoryMissionInfo(titleAr: "المقدمة · نورث يانكتون", titleEn: "Prologue · North Yankton",
                         subtitleAr: "بداية قصة مايكل وتريفور", subtitleEn: "The opening heist with Michael & Trevor", symbol: "snowflake"),
        StoryMissionInfo(titleAr: "فرانكلين ولامار", titleEn: "Franklin & Lamar",
                         subtitleAr: "استرداد السيارات والمطاردة في لوس سانتوس", subtitleEn: "Repo cars & street chase in Los Santos", symbol: "car.fill"),
        StoryMissionInfo(titleAr: "سرقة محل المجوهرات", titleEn: "The Jewel Store Job",
                         subtitleAr: "أول عملية سطو كبرى مع ليستر", subtitleEn: "First major heist with Lester", symbol: "sparkles"),
        StoryMissionInfo(titleAr: "السطو الكبير · The Big Score", titleEn: "The Big Score",
                         subtitleAr: "سرقة مستودع الذهب في وسط المدينة", subtitleEn: "Union Depository gold heist", symbol: "banknote.fill"),
    ]
}

// MARK: - GTA Online Missions & Heists

struct OnlineMission: Equatable {
    let id: String
    let titleAr: String
    let titleEn: String
    let briefingAr: String
    let briefingEn: String
    let objectiveAr: String
    let objectiveEn: String
    let reward: Int
    let vehicleModel: String
    let vehicleNameAr: String
    let vehicleNameEn: String
    let targetX: Float
    let targetY: Float
    let weather: Int32
    let hour: Int32
    let symbol: String

    var title: String { AppLanguage.tr(ar: titleAr, en: titleEn) }
    var briefing: String { AppLanguage.tr(ar: briefingAr, en: briefingEn) }
    var objective: String { AppLanguage.tr(ar: objectiveAr, en: objectiveEn) }
    var vehicleName: String { AppLanguage.tr(ar: vehicleNameAr, en: vehicleNameEn) }

    static let all: [OnlineMission] = [
        OnlineMission(
            id: "fleeca",
            titleAr: "عملية بنك فليكا", titleEn: "The Fleeca Job",
            briefingAr: "اقتحم فرع فليكا الساحلي واهرب بالسيارة المدرعة نحو الجسر الشمالي.",
            briefingEn: "Hit the coastal Fleeca branch and escape north in the Armored Kuruma.",
            objectiveAr: "توجه إلى طريق الساحل الغربي لاستلام خزنة فليكا",
            objectiveEn: "Reach the Great Ocean Highway Fleeca drop-off",
            reward: 250_000, vehicleModel: "kuruma2",
            vehicleNameAr: "كورومـا مدرعة", vehicleNameEn: "Armored Kuruma",
            targetX: -2962, targetY: 482, weather: 0, hour: 18, symbol: "building.columns.fill"
        ),
        OnlineMission(
            id: "casino",
            titleAr: "سطو كازينو دايموند", titleEn: "Diamond Casino Heist",
            briefingAr: "مهمة أونلاين كبرى في كازينو دايموند مع هروب سريع بسيارة زينتورنو.",
            briefingEn: "High-stakes Diamond Casino operation with a Zentorno getaway.",
            objectiveAr: "انطلق إلى كازينو دايموند شرق فاينوود",
            objectiveEn: "Drive to The Diamond Casino in East Vinewood",
            reward: 1_500_000, vehicleModel: "zentorno",
            vehicleNameAr: "زينتورنو خارقة", vehicleNameEn: "Zentorno Supercar",
            targetX: 925, targetY: 46, weather: 4, hour: 22, symbol: "suit.diamond.fill"
        ),
        OnlineMission(
            id: "cayo",
            titleAr: "عملية كايو بيريكو", titleEn: "Cayo Perico Prep",
            briefingAr: "استولِ على إمدادات الطيران في مطار لوس سانتوس باستخدام مروحية هجومية.",
            briefingEn: "Secure aerial intel at LSIA with an attack helicopter.",
            objectiveAr: "وصل إلى مدرج مطار لوس سانتوس الدولي (LSIA)",
            objectiveEn: "Fly or drive to LSIA Runway Hangar",
            reward: 2_200_000, vehicleModel: "buzzard",
            vehicleNameAr: "مروحية Buzzard", vehicleNameEn: "Buzzard Attack Chopper",
            targetX: -1038, targetY: -2738, weather: 1, hour: 17, symbol: "airplane"
        ),
        OnlineMission(
            id: "pacific",
            titleAr: "سرقة بنك باسيفيك ستاندرد", titleEn: "Pacific Standard Heist",
            briefingAr: "أشهر مهمة في GTA Online — هروب ناري عبر وسط المدينة على دراجة سريعة.",
            briefingEn: "Classic GTA Online heist escape through downtown on a superbike.",
            objectiveAr: "انطلق إلى البنك المركزي في شارع فاينوود",
            objectiveEn: "Reach Pacific Standard Bank on Vinewood Blvd",
            reward: 1_250_000, vehicleModel: "bati",
            vehicleNameAr: "دراجة Bati 801", vehicleNameEn: "Bati 801RR",
            targetX: 235, targetY: 217, weather: 2, hour: 15, symbol: "banknote.fill"
        ),
        OnlineMission(
            id: "import_export",
            titleAr: "توصيل سيارات VIP", titleEn: "Import / Export VIP",
            briefingAr: "استلم سيارة T20 فائقة السرعة وسلمها في ميناء لوس سانتوس بدون أضرار.",
            briefingEn: "Deliver a pristine T20 hypercar to the Los Santos Docks.",
            objectiveAr: "سلم السيارة إلى ميناء لوس سانتوس الجنوبي",
            objectiveEn: "Deliver the vehicle to Los Santos Terminal Docks",
            reward: 350_000, vehicleModel: "t20",
            vehicleNameAr: "ماكلارين T20", vehicleNameEn: "Progen T20",
            targetX: 1205, targetY: -3115, weather: 0, hour: 18, symbol: "car.2.fill"
        ),
        OnlineMission(
            id: "freeroam",
            titleAr: "تجول حر أونلاين", titleEn: "Online Free Roam",
            briefingAr: "حرية كاملة في لوس سانتوس مع تفعيل قائمة الغش VIP المجانية.",
            briefingEn: "Full Los Santos free roam with instant vehicle spawns and Free VIP cheats.",
            objectiveAr: "استكشف المدينة أو اختر أي مهمة من قائمة المهام",
            objectiveEn: "Explore Los Santos or start any Online mission anytime",
            reward: 100_000, vehicleModel: "adder",
            vehicleNameAr: "بوغاتي Adder", vehicleNameEn: "Truffade Adder",
            targetX: -265, targetY: -963, weather: 0, hour: 14, symbol: "globe.americas.fill"
        ),
    ]

    static func byID(_ id: String) -> OnlineMission {
        all.first { $0.id == id } ?? all[0]
    }
}

// MARK: - FiveM Real Life RP: Gangs / Factions

struct FiveMGang: Equatable {
    let id: String
    let nameAr: String
    let nameEn: String
    let tag: String
    let turfAr: String
    let turfEn: String
    let perkAr: String
    let perkEn: String
    let color: UIColor
    let symbol: String
    let defaultVehicle: String
    let backupVehicle: String
    let turfX: Float
    let turfY: Float

    var name: String { AppLanguage.tr(ar: nameAr, en: nameEn) }
    var turf: String { AppLanguage.tr(ar: turfAr, en: turfEn) }
    var perk: String { AppLanguage.tr(ar: perkAr, en: perkEn) }

    static let all: [FiveMGang] = [
        FiveMGang(
            id: "families", nameAr: "عصابة فاميليز", nameEn: "Grove Street Families",
            tag: "GSF", turfAr: "شارع غروف · تشامبرلين هيلز", turfEn: "Grove Street · Chamberlain Hills",
            perkAr: "سيارات عصابات سريعة + مهام حماية المنطقة", perkEn: "Street gang muscle cars + turf defense contracts",
            color: UIColor(red: 0.18, green: 0.80, blue: 0.44, alpha: 1), symbol: "shield.lefthalf.filled",
            defaultVehicle: "sultanrs", backupVehicle: "buccaneer", turfX: -128, turfY: -1604
        ),
        FiveMGang(
            id: "ballas", nameAr: "عصابة بالاس", nameEn: "East Side Ballas",
            tag: "BLS", turfAr: "منطقة ديفيس · غروف ستريت", turfEn: "Davis · Grove Street",
            perkAr: "سيارات رياضية فخمة + عقود سيطرة ومواجهات", perkEn: "Luxury gang rides + turf takeover jobs",
            color: UIColor(red: 0.64, green: 0.34, blue: 0.96, alpha: 1), symbol: "flame.fill",
            defaultVehicle: "zentorno", backupVehicle: "schafter2", turfX: 102, turfY: -1938
        ),
        FiveMGang(
            id: "vagos", nameAr: "عصابة فاغوس", nameEn: "Los Santos Vagos",
            tag: "VGS", turfAr: "رانشو · شرق لوس سانتوس", turfEn: "Rancho · East Los Santos",
            perkAr: "سيارات عضلية ودراجات + مهام تهريب سريعة", perkEn: "Muscle cars & bikes + smuggling runs",
            color: UIColor(red: 0.96, green: 0.76, blue: 0.18, alpha: 1), symbol: "bolt.shield.fill",
            defaultVehicle: "dominator", backupVehicle: "bati", turfX: 332, turfY: -2039
        ),
        FiveMGang(
            id: "mafia", nameAr: "مافيا لوس سانتوس", nameEn: "Los Santos Cartel Mafia",
            tag: "MAFIA", turfAr: "تلال فاينوود · القصر الملكي", turfEn: "Vinewood Hills · Estate",
            perkAr: "سيارات مدرعة VIP + عمليات كبرى بمكافآت ضخمة", perkEn: "Armored VIP fleet + high-payout cartel jobs",
            color: UIColor(red: 0.92, green: 0.24, blue: 0.28, alpha: 1), symbol: "crown.fill",
            defaultVehicle: "kuruma2", backupVehicle: "dubsta2", turfX: -1520, turfY: 138
        ),
        FiveMGang(
            id: "lspd", nameAr: "شرطة لوس سانتوس (LSPD)", nameEn: "LSPD Police Dept",
            tag: "LSPD", turfAr: "مركز شرطة ميشن رو", turfEn: "Mission Row Police HQ",
            perkAr: "دوريات شرطة ومروحية + إزالة نجوم تلقائية", perkEn: "Police interceptors & chopper + Never Wanted",
            color: UIColor(red: 0.24, green: 0.62, blue: 0.98, alpha: 1), symbol: "star.circle.fill",
            defaultVehicle: "police3", backupVehicle: "fbi2", turfX: 428, turfY: -981
        ),
        FiveMGang(
            id: "civilian", nameAr: "مواطن / رجل أعمال VIP", nameEn: "VIP Civilian / CEO",
            tag: "VIP", turfAr: "برج ميز بنك · وسط المدينة", turfEn: "Maze Bank Tower · Downtown",
            perkAr: "تجارة حرة + معرض سيارات كامل + رواتب مستمرة", perkEn: "Business income + full dealership + VIP salary",
            color: UIColor(red: 0.86, green: 0.89, blue: 0.94, alpha: 1), symbol: "briefcase.fill",
            defaultVehicle: "elegy2", backupVehicle: "adder", turfX: -75, turfY: -818
        ),
    ]

    static func byID(_ id: String) -> FiveMGang {
        all.first { $0.id == id } ?? all[0]
    }
}

// MARK: - FiveM Real Life RP: Dealership & Garage Vehicles

struct FiveMVehicle: Equatable {
    enum Category: String, CaseIterable {
        case supercar, sports, gang, emergency, bike, aircraft

        var title: String {
            switch self {
            case .supercar: return AppLanguage.tr(ar: "سوبر كارز", en: "Supercars")
            case .sports: return AppLanguage.tr(ar: "رياضية وتعديل", en: "Sports & Tuner")
            case .gang: return AppLanguage.tr(ar: "عصابات ومدرعة", en: "Gang & Armored")
            case .emergency: return AppLanguage.tr(ar: "شرطة وطوارئ", en: "Police & Gov")
            case .bike: return AppLanguage.tr(ar: "دراجات نارية", en: "Motorcycles")
            case .aircraft: return AppLanguage.tr(ar: "طائرات VIP", en: "VIP Aircraft")
            }
        }
    }

    let model: String
    let nameAr: String
    let nameEn: String
    let category: Category
    let price: Int

    var name: String { AppLanguage.tr(ar: nameAr, en: nameEn) }
    var hash: UInt32 { Theme.joaat(model) }

    static let catalog: [FiveMVehicle] = [
        // Supercars (VIP & Luxury)
        FiveMVehicle(model: "zentorno", nameAr: "زينتورنو · لامبورغيني", nameEn: "Pegassi Zentorno", category: .supercar, price: 725_000),
        FiveMVehicle(model: "t20", nameAr: "T20 · ماكلارين", nameEn: "Progen T20", category: .supercar, price: 950_000),
        FiveMVehicle(model: "adder", nameAr: "أدير · بوغاتي فايرون", nameEn: "Truffade Adder", category: .supercar, price: 1_000_000),
        FiveMVehicle(model: "osiris", nameAr: "أوسيريس · باغاني", nameEn: "Pegassi Osiris", category: .supercar, price: 890_000),
        FiveMVehicle(model: "turismor", nameAr: "توريسمو · فيراري", nameEn: "Grotti Turismo R", category: .supercar, price: 500_000),
        FiveMVehicle(model: "entityxf", nameAr: "إنتيتي · كوينيجسيج", nameEn: "Overflod Entity XF", category: .supercar, price: 795_000),
        FiveMVehicle(model: "cheetah", nameAr: "تشيتا · فيراري إنزو", nameEn: "Grotti Cheetah", category: .supercar, price: 650_000),
        FiveMVehicle(model: "vacca", nameAr: "فاكا · لامبورغيني غالاردو", nameEn: "Pegassi Vacca", category: .supercar, price: 340_000),
        FiveMVehicle(model: "infernus", nameAr: "إنفيرنوس · لامبورغيني", nameEn: "Pegassi Infernus", category: .supercar, price: 440_000),
        FiveMVehicle(model: "bullet", nameAr: "بوليت · فورد GT", nameEn: "Vapid Bullet", category: .supercar, price: 255_000),
        FiveMVehicle(model: "voltic", nameAr: "فولتيك · تسلا رياضية", nameEn: "Coil Voltic", category: .supercar, price: 210_000),

        // Sports & Tuner
        FiveMVehicle(model: "elegy2", nameAr: "إليجي · نيسان GT-R", nameEn: "Annis Elegy RH8", category: .sports, price: 95_000),
        FiveMVehicle(model: "sultanrs", nameAr: "سلطان RS · سوبارو", nameEn: "Karin Sultan RS", category: .sports, price: 120_000),
        FiveMVehicle(model: "comet2", nameAr: "كوميت · بورش 911", nameEn: "Pfister Comet", category: .sports, price: 140_000),
        FiveMVehicle(model: "jester", nameAr: "جيستر · هوندا NSX", nameEn: "Dinka Jester", category: .sports, price: 240_000),
        FiveMVehicle(model: "massacro", nameAr: "ماساكرو · أستون مارتن", nameEn: "Dewbauchee Massacro", category: .sports, price: 275_000),
        FiveMVehicle(model: "banshee", nameAr: "بانشي · دودج فايبر", nameEn: "Bravado Banshee", category: .sports, price: 165_000),
        FiveMVehicle(model: "feltzer2", nameAr: "فيلتزر · مرسيدس AMG", nameEn: "Benefactor Feltzer", category: .sports, price: 190_000),
        FiveMVehicle(model: "carbonizzare", nameAr: "كاربونزاري · فيراري كاليفورنيا", nameEn: "Grotti Carbonizzare", category: .sports, price: 220_000),
        FiveMVehicle(model: "coquette", nameAr: "كوكيت · كورفيت ستينغراي", nameEn: "Invetero Coquette", category: .sports, price: 175_000),
        FiveMVehicle(model: "buffalo2", nameAr: "بافالو S · دودج تشارجر", nameEn: "Bravado Buffalo S", category: .sports, price: 115_000),

        // Gang, Muscle & Armored
        FiveMVehicle(model: "kuruma2", nameAr: "كوروما مدرعة بالكامل", nameEn: "Armored Kuruma", category: .gang, price: 525_000),
        FiveMVehicle(model: "insurgent", nameAr: "إنسيرجنت مدرعة ثقيلة", nameEn: "HVY Insurgent", category: .gang, price: 675_000),
        FiveMVehicle(model: "dominator", nameAr: "دومينيتور · موستنج", nameEn: "Vapid Dominator", category: .gang, price: 55_000),
        FiveMVehicle(model: "gauntlet", nameAr: "غونتلت · دودج تشالنجر", nameEn: "Bravado Gauntlet", category: .gang, price: 62_000),
        FiveMVehicle(model: "sabregt", nameAr: "سيبر توربو · كلاسيك عصابات", nameEn: "Declasse Sabre Turbo", category: .gang, price: 48_000),
        FiveMVehicle(model: "dubsta2", nameAr: "دوبستا · مرسيدس جي كلاس", nameEn: "Benefactor Dubsta", category: .gang, price: 185_000),
        FiveMVehicle(model: "dubsta3", nameAr: "دوبستا 6x6 · مرسيدس سداسية", nameEn: "Benefactor Dubsta 6x6", category: .gang, price: 320_000),
        FiveMVehicle(model: "schafter2", nameAr: "شافتر · مرسيدس عصابات", nameEn: "Benefactor Schafter", category: .gang, price: 110_000),
        FiveMVehicle(model: "sandking", nameAr: "ساند كينغ · فورد رابتر", nameEn: "Vapid Sandking XL", category: .gang, price: 78_000),

        // Police & Emergency
        FiveMVehicle(model: "police3", nameAr: "دورية شرطة LSPD حديثة", nameEn: "LSPD Interceptor", category: .emergency, price: 0),
        FiveMVehicle(model: "police", nameAr: "دورية شرطة كراون فيكتوريا", nameEn: "LSPD Cruiser", category: .emergency, price: 0),
        FiveMVehicle(model: "police2", nameAr: "دورية شرطة تشارجر LSPD", nameEn: "LSPD Buffalo", category: .emergency, price: 0),
        FiveMVehicle(model: "riot", nameAr: "مدرعة مكافحة الشغب SWAT", nameEn: "Police Riot SWAT", category: .emergency, price: 0),
        FiveMVehicle(model: "fbi2", nameAr: "دفع رباعي استخبارات FIB", nameEn: "FIB Granger SUV", category: .emergency, price: 0),
        FiveMVehicle(model: "ambulance", nameAr: "سيارة إسعاف EMS", nameEn: "EMS Ambulance", category: .emergency, price: 0),

        // Bikes
        FiveMVehicle(model: "bati", nameAr: "دراجة Bati 801 سباق", nameEn: "Pegassi Bati 801", category: .bike, price: 35_000),
        FiveMVehicle(model: "hakuchou", nameAr: "هاكوتشو · هايابوسا", nameEn: "Shitzu Hakuchou", category: .bike, price: 82_000),
        FiveMVehicle(model: "akuma", nameAr: "أكوما · سباق شوارع", nameEn: "Dinka Akuma", category: .bike, price: 29_000),
        FiveMVehicle(model: "sanchez", nameAr: "سانشيز · صحراوية", nameEn: "Maibatsu Sanchez", category: .bike, price: 18_000),

        // VIP Aircraft
        FiveMVehicle(model: "buzzard", nameAr: "مروحية Buzzard الحربية", nameEn: "Buzzard Attack Chopper", category: .aircraft, price: 0),
        FiveMVehicle(model: "maverick", nameAr: "مروحية Maverick المدنية", nameEn: "Buckingham Maverick", category: .aircraft, price: 0),
        FiveMVehicle(model: "hydra", nameAr: "طائرة نفاثة Hydra VIP", nameEn: "Mammoth Hydra Jet", category: .aircraft, price: 0),
        FiveMVehicle(model: "lazer", nameAr: "مقاتلة P-996 Lazer VIP", nameEn: "P-996 Lazer Fighter", category: .aircraft, price: 0),
        FiveMVehicle(model: "luxor", nameAr: "طائرة رجال الأعمال Luxor", nameEn: "Buckingham Luxor Jet", category: .aircraft, price: 0),
    ]

    static func byModel(_ model: String) -> FiveMVehicle? {
        catalog.first { $0.model == model }
    }
}

// MARK: - FiveM Real Life RP: Live Contracts & Jobs

struct FiveMJob: Equatable {
    let id: String
    let titleAr: String
    let titleEn: String
    let descAr: String
    let descEn: String
    let reward: Int
    let targetX: Float
    let targetY: Float
    let symbol: String

    var title: String { AppLanguage.tr(ar: titleAr, en: titleEn) }
    var desc: String { AppLanguage.tr(ar: descAr, en: descEn) }

    static let all: [FiveMJob] = [
        FiveMJob(id: "turf", titleAr: "السيطرة على منطقة العصابة", titleEn: "Gang Turf Control",
                 descAr: "توجه إلى حي شارع غروف وأثبت سيطرة عصابتك لاستلام الحصة.",
                 descEn: "Reach Grove Street turf and secure territory payout.",
                 reward: 65_000, targetX: -128, targetY: -1604, symbol: "flag.fill"),
        FiveMJob(id: "smuggle", titleAr: "توصيل شحنة الميناء", titleEn: "Port Smuggling Run",
                 descAr: "انقل الشحنة بسيارتك إلى أرصفة ميناء لوس سانتوس بسرعة.",
                 descEn: "Deliver cargo to Los Santos Docks without getting busted.",
                 reward: 85_000, targetX: 1185, targetY: -3102, symbol: "shippingbox.fill"),
        FiveMJob(id: "patrol", titleAr: "بلاغ طوارئ ودورية شرطة", titleEn: "LSPD 911 Dispatch",
                 descAr: "استجب لبلاغ وسط المدينة عند ساحة الليجن (Legion Square).",
                 descEn: "Respond to emergency dispatch at Legion Square.",
                 reward: 45_000, targetX: 195, targetY: -934, symbol: "light.beacon.max.fill"),
        FiveMJob(id: "vip_drive", titleAr: "توصيل شخصية VIP للمطار", titleEn: "VIP Airport Chauffeur",
                 descAr: "وصل الضيف بسيارة فخمة إلى بوابة مطار لوس سانتوس الدولي.",
                 descEn: "Escort VIP client to Los Santos International Airport.",
                 reward: 70_000, targetX: -1034, targetY: -2733, symbol: "airplane.arrival"),
        FiveMJob(id: "vinewood", titleAr: "صفقة تلال فاينوود", titleEn: "Vinewood Hills Deal",
                 descAr: "التقِ بالوسيط قرب مرصد غاليليو واستلم أرباح الصفقة.",
                 descEn: "Meet the broker near Galileo Observatory for payout.",
                 reward: 95_000, targetX: -425, targetY: 1123, symbol: "dollarsign.circle.fill"),
    ]
}

// MARK: - FiveM RP & GTA Online Server Directory

struct GameServerEntry: Equatable {
    let id: String
    let nameAr: String
    let nameEn: String
    let ip: String
    let players: Int
    let maxPlayers: Int
    let pingMs: Int
    let tagsAr: [String]
    let tagsEn: [String]
    let imageName: String
    let isRP: Bool

    var name: String { AppLanguage.tr(ar: nameAr, en: nameEn) }
    var tags: [String] { AppLanguage.isArabic ? tagsAr : tagsEn }

    static let fivemRPServers: [GameServerEntry] = [
        GameServerEntry(
            id: "baghdad_rp",
            nameAr: "سرفر بغداد RP · العراق", nameEn: "Baghdad RP · Iraq",
            ip: "rp.baghdad-fivem.iq:30120", players: 118, maxPlayers: 128, pingMs: 19,
            tagsAr: ["عصابات", "نقال", "سيارات", "شرطة"], tagsEn: ["Gangs", "Phone", "Cars", "LSPD"],
            imageName: "HeroFiveMRP", isRP: true
        ),
        GameServerEntry(
            id: "ls_real_rp",
            nameAr: "سرفر لوس سانتوس الواقعي", nameEn: "Los Santos Real Life RP",
            ip: "ls-reallife.fivem.me:30120", players: 96, maxPlayers: 128, pingMs: 26,
            tagsAr: ["اقتصاد واقعي", "كراجات", "وظائف"], tagsEn: ["Economy", "Garages", "Jobs"],
            imageName: "HeroUltimate", isRP: true
        ),
        GameServerEntry(
            id: "mafia_pro_rp",
            nameAr: "سرفر المافيا والعصابات Pro", nameEn: "Cartel & Gangs Pro RP",
            ip: "mafia-pro.fivem.me:30120", players: 124, maxPlayers: 128, pingMs: 24,
            tagsAr: ["حروب مناطق", "عقود كبرى", "بدون غش"], tagsEn: ["Turf Wars", "Contracts", "Fair RP"],
            imageName: "HeroOnline", isRP: true
        ),
        GameServerEntry(
            id: "gulf_vip_rp",
            nameAr: "سرفر الخليج VIP RP", nameEn: "Gulf VIP Roleplay",
            ip: "gulf-vip.fivem.me:30120", players: 84, maxPlayers: 128, pingMs: 32,
            tagsAr: ["سيارات معدلة", "شرطة LSPD", "خريطة حقيقية"], tagsEn: ["Tuners", "LSPD", "Real Map"],
            imageName: "HeroStory", isRP: true
        ),
    ]

    static let onlineServers: [GameServerEntry] = [
        GameServerEntry(
            id: "me_heist_1",
            nameAr: "سرفر الشرق الأوسط 1 · الهيستات", nameEn: "Middle East #1 · Heists",
            ip: "me1.gtaonline.session:6672", players: 54, maxPlayers: 64, pingMs: 21,
            tagsAr: ["سطو كازينو", "بنك فليكا", "مهام أونلاين"], tagsEn: ["Casino Heist", "Fleeca", "Missions"],
            imageName: "HeroOnline", isRP: false
        ),
        GameServerEntry(
            id: "iq_freeroam",
            nameAr: "سرفر العراق · تجول حر ومهام", nameEn: "Iraq · Online Free Roam",
            ip: "iq.gtaonline.session:6672", players: 61, maxPlayers: 64, pingMs: 18,
            tagsAr: ["تجول حر", "سباقات", "مهام ليستر"], tagsEn: ["Free Roam", "Races", "Lester"],
            imageName: "HeroUltimate", isRP: false
        ),
        GameServerEntry(
            id: "cayo_ops",
            nameAr: "سرفر كايو بيريكو والعمليات الكبرى", nameEn: "Cayo Perico & Big Ops",
            ip: "cayo.gtaonline.session:6672", players: 42, maxPlayers: 64, pingMs: 29,
            tagsAr: ["كايو بيريكو", "باسيفيك", "مكافآت ×2"], tagsEn: ["Cayo Perico", "Pacific", "2x Cash"],
            imageName: "HeroStory", isRP: false
        ),
        GameServerEntry(
            id: "private_invite",
            nameAr: "جلسة خاصة · دعوة أصدقاء", nameEn: "Invite-Only Session",
            ip: "private.local:6672", players: 1, maxPlayers: 32, pingMs: 5,
            tagsAr: ["جلسة خاصة", "استضافة", "مهام أونلاين"], tagsEn: ["Private", "Host", "Online Ops"],
            imageName: "HeroFiveMRP", isRP: false
        ),
    ]
}

// MARK: - Real Los Santos RP Map Zones (for FiveM RP Interactive Map)

struct RPMapZone {
    let titleAr: String
    let titleEn: String
    let detailAr: String
    let detailEn: String
    let x: Float
    let y: Float
    let symbol: String
    let color: UIColor

    var title: String { AppLanguage.tr(ar: titleAr, en: titleEn) }
    var detail: String { AppLanguage.tr(ar: detailAr, en: detailEn) }

    static let all: [RPMapZone] = [
        RPMapZone(titleAr: "مركز شرطة LSPD", titleEn: "Mission Row LSPD", detailAr: "المقر الرئيسي للشرطة والدوريات", detailEn: "Main Police HQ & Patrol Dispatch", x: 428, y: -981, symbol: "star.circle.fill", color: .systemBlue),
        RPMapZone(titleAr: "معرض السيارات والكراج المركزي", titleEn: "Central Car Dealership & Garage", detailAr: "شراء واستدعاء 45+ سيارة للحياة الواقعية", detailEn: "Buy & deliver 45+ custom RP vehicles", x: -56, y: -1096, symbol: "car.2.fill", color: .systemCyan),
        RPMapZone(titleAr: "برج بنك ميز (Maze Bank)", titleEn: "Maze Bank Tower", detailAr: "الحساب البنكي والرواتب والتحويلات", detailEn: "Central RP Bank & Business Hub", x: -75, y: -818, symbol: "banknote.fill", color: Theme.vipEmerald),
        RPMapZone(titleAr: "حي عصابة فاميليز (GSF)", titleEn: "Grove Street Families", detailAr: "شارع غروف · منطقة سيطرة فاميليز", detailEn: "Grove Street Turf HQ", x: -128, y: -1604, symbol: "shield.lefthalf.filled", color: .systemGreen),
        RPMapZone(titleAr: "حي عصابة بالاس (Ballas)", titleEn: "East Side Ballas Turf", detailAr: "منطقة ديفيس · مقر عصابة بالاس", detailEn: "Davis · Ballas Territory", x: 102, y: -1938, symbol: "flame.fill", color: Theme.rpPurple),
        RPMapZone(titleAr: "حي عصابة فاغوس (Vagos)", titleEn: "Rancho Vagos Turf", detailAr: "رانشو · شرق لوس سانتوس", detailEn: "Rancho · Vagos Gang HQ", x: 332, y: -2039, symbol: "bolt.shield.fill", color: Theme.goldAccent),
        RPMapZone(titleAr: "قصر مافيا فاينوود", titleEn: "Vinewood Cartel Estate", detailAr: "تلال فاينوود · مقر عمليات المافيا", detailEn: "Vinewood Hills · Cartel HQ", x: -1520, y: 138, symbol: "crown.fill", color: .systemPink),
        RPMapZone(titleAr: "مستشفى بيلبوكس EMS", titleEn: "Pillbox Hill EMS Hospital", detailAr: "مركز الإسعاف والعلاج الطبي", detailEn: "Emergency Medical Center", x: 298, y: -584, symbol: "cross.case.fill", color: .systemRed),
        RPMapZone(titleAr: "مطار لوس سانتوس الدولي LSIA", titleEn: "Los Santos Intl Airport", detailAr: "توصيل VIP والطيران المدني", detailEn: "VIP Chauffeur & Aviation Hub", x: -1038, y: -2738, symbol: "airplane", color: .systemOrange),
        RPMapZone(titleAr: "ميناء لوس سانتوس", titleEn: "Los Santos Docks", detailAr: "شحنات الميناء وعقود التهريب", detailEn: "Port Cargo & Smuggling Contracts", x: 1185, y: -3102, symbol: "shippingbox.fill", color: .systemYellow),
        RPMapZone(titleAr: "صحراء ساندي شورز (Sandy Shores)", titleEn: "Sandy Shores Airstrip", detailAr: "المطار الصحراوي ومناطق التهريب الشمالية", detailEn: "Desert Airstrip & Outlaw Zone", x: 1740, y: 3270, symbol: "sun.dust.fill", color: .systemBrown),
        RPMapZone(titleAr: "باليتو باي · الشمال (Paleto Bay)", titleEn: "Paleto Bay Sheriff & Bank", detailAr: "بلدة الشمال الساحلية وبنك باليتو", detailEn: "Northern Coastal Town & Bank", x: -115, y: 6465, symbol: "building.2.fill", color: .systemTeal),
    ]
}
