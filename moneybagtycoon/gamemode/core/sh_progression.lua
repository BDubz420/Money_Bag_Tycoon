MBT = MBT or {}
MBT.Progression = MBT.Progression or {}

local P = MBT.Progression

P.Resources = {
    weed_bag = {
        name = "Weed Bag",
        model = "models/props_junk/garbage_bag001a.mdl",
        sellPrice = 24,
        color = Color(140, 255, 140),
    },
    premium_weed_bag = {
        name = "Premium Weed Bag",
        model = "models/props_junk/garbage_bag001a.mdl",
        sellPrice = 52,
        color = Color(96, 255, 168),
    },
    cash_stack = {
        name = "Cash Stack",
        model = "models/props/cs_assault/money.mdl",
        sellPrice = 1,
        color = Color(255, 220, 120),
    },
    cash_bundle = {
        name = "Cash Bundle",
        model = "models/props/cs_assault/money.mdl",
        sellPrice = 92,
        color = Color(120, 220, 255),
    },
    sealed_cash_bundle = {
        name = "Sealed Cash Bundle",
        model = "models/props/cs_assault/money.mdl",
        sellPrice = 145,
        color = Color(90, 180, 255),
    },
    crew_token = {
        name = "Street Crew",
        model = "models/props_junk/wood_crate001a.mdl",
        sellPrice = 0,
        color = Color(255, 170, 120),
    },
    meth_bag = {
        name = "Meth Bag",
        model = "models/props_junk/garbage_bag001a.mdl",
        sellPrice = 58,
        color = Color(170, 230, 255),
    },
    crystal_meth = {
        name = "Crystal Meth",
        model = "models/props_junk/cardboard_box004a.mdl",
        sellPrice = 126,
        color = Color(130, 210, 255),
    },
    coke_bag = {
        name = "Coke Bag",
        model = "models/props_junk/garbage_bag001a.mdl",
        sellPrice = 78,
        color = Color(245, 245, 255),
    },
    coke_brick = {
        name = "Coke Brick",
        model = "models/props_junk/cardboard_box004a.mdl",
        sellPrice = 165,
        color = Color(230, 240, 255),
    },
    heroin_pack = {
        name = "Heroin Pack",
        model = "models/props_junk/garbage_bag001a.mdl",
        sellPrice = 112,
        color = Color(230, 204, 156),
    },
    gun_parts = {
        name = "Gun Parts",
        model = "models/items/item_item_crate.mdl",
        sellPrice = 128,
        color = Color(188, 202, 214),
    },
    street_firearm = {
        name = "Street Firearm",
        model = "models/weapons/w_smg1.mdl",
        sellPrice = 295,
        color = Color(190, 205, 220),
    },
    contraband_case = {
        name = "Contraband Case",
        model = "models/props_c17/suitcase_passenger_physics.mdl",
        sellPrice = 450,
        color = Color(255, 210, 120),
    },
}

P.Items = {
    starter_generator = {
        id = "starter_generator",
        name = "Starter Generator",
        model = "models/props_lab/reciever01a.mdl",
        category = "generator",
        footprint = { w = 1, h = 1 },
        shopCost = 220,
        level = 1,
        unlockCash = 0,
        growthSeconds = 10,
        buildSeconds = 3,
        yieldType = "cash",
        yieldAmount = 18,
        capacity = 180,
    },
    bill_counter = {
        id = "bill_counter",
        name = "Bill Counter",
        model = "models/props_c17/consolebox01a.mdl",
        category = "generator",
        footprint = { w = 1, h = 1 },
        shopCost = 900,
        level = 3,
        unlockCash = 450,
        growthSeconds = 9,
        buildSeconds = 5,
        modelScale = 0.75,
        zOffset = 22,
        yieldType = "cash",
        yieldAmount = 38,
        capacity = 310,
    },
    cash_crate = {
        id = "cash_crate",
        name = "Cash Crate",
        model = "models/props_junk/wood_crate001a.mdl",
        category = "generator",
        footprint = { w = 2, h = 2 },
        shopCost = 1900,
        level = 4,
        unlockCash = 2400,
        growthSeconds = 8,
        buildSeconds = 8,
        yieldType = "cash",
        yieldAmount = 76,
        capacity = 620,
    },
    mid_generator = {
        id = "mid_generator",
        name = "Mid Generator",
        model = "models/props_c17/TrapPropeller_Engine.mdl",
        category = "generator",
        footprint = { w = 2, h = 2 },
        shopCost = 3200,
        level = 4,
        unlockCash = 2500,
        growthSeconds = 8,
        buildSeconds = 32,
        modelScale = 1,
        yieldType = "cash",
        yieldAmount = 130,
        capacity = 1100,
    },
    top_generator = {
        id = "top_generator",
        name = "Top Generator",
        model = "models/props_wasteland/laundry_washer003.mdl",
        category = "generator",
        footprint = { w = 4, h = 3 },
        shopCost = 9800,
        level = 8,
        unlockCash = 9000,
        growthSeconds = 6,
        buildSeconds = 58,
        modelScale = 0.78,
        yieldType = "cash",
        yieldAmount = 520,
        capacity = 5200,
    },
    bank_node = {
        id = "bank_node",
        name = "Bank Node",
        model = "models/props_lab/servers.mdl",
        category = "generator",
        footprint = { w = 4, h = 3 },
        shopCost = 32000,
        level = 14,
        unlockCash = 42000,
        growthSeconds = 5,
        buildSeconds = 105,
        modelScale = 0.55,
        zOffset = 10,
        yieldType = "cash",
        yieldAmount = 1800,
        capacity = 22000,
    },
    small_weed_pot = {
        id = "small_weed_pot",
        name = "Small Weed Pot",
        model = "models/props_junk/terracotta01.mdl",
        category = "weed",
        footprint = { w = 1, h = 1 },
        shopCost = 240,
        level = 1,
        unlockCash = 0,
        growthSeconds = 16,
        buildSeconds = 3,
        yieldType = "weed_bag",
        yieldAmount = 1,
        capacity = 8,
    },
    weed_pot_group = {
        id = "weed_pot_group",
        name = "Group Of Weed Pots",
        model = "models/props_junk/terracotta01.mdl",
        category = "weed",
        modelScale = 0.9,
        footprint = { w = 2, h = 1 },
        shopCost = 780,
        level = 2,
        unlockCash = 600,
        growthSeconds = 16,
        buildSeconds = 5,
        yieldType = "weed_bag",
        yieldAmount = 4,
        capacity = 28,
    },
    weed_farm = {
        id = "weed_farm",
        name = "Weed Farm",
        model = "models/props_wasteland/laundry_cart002.mdl",
        category = "weed",
        footprint = { w = 2, h = 2 },
        shopCost = 2800,
        level = 5,
        unlockCash = 2200,
        growthSeconds = 14,
        buildSeconds = 12,
        modelScale = 0.9,
        yieldType = "weed_bag",
        yieldAmount = 10,
        capacity = 72,
    },
    hydro_tray = {
        id = "hydro_tray",
        name = "Hydro Tray",
        model = "models/props_lab/box01a.mdl",
        category = "weed",
        footprint = { w = 2, h = 1 },
        shopCost = 1600,
        level = 4,
        unlockCash = 1100,
        growthSeconds = 14,
        buildSeconds = 8,
        yieldType = "weed_bag",
        yieldAmount = 6,
        capacity = 35,
    },
    drying_rack = {
        id = "drying_rack",
        name = "Drying Rack",
        model = "models/props_wasteland/kitchen_shelf001a.mdl",
        category = "weed",
        modelScale = 0.72,
        zOffset = 4,
        footprint = { w = 2, h = 2 },
        shopCost = 3400,
        level = 5,
        unlockCash = 3200,
        growthSeconds = 20,
        yieldType = "weed_bag",
        yieldAmount = 14,
        capacity = 110,
    },
    trim_station = {
        id = "trim_station",
        name = "Trim Station",
        model = "models/props_c17/FurnitureTable002a.mdl",
        category = "weed",
        footprint = { w = 3, h = 2 },
        shopCost = 7600,
        level = 7,
        unlockCash = 4600,
        growthSeconds = 16,
        buildSeconds = 18,
        yieldType = "weed_bag",
        yieldAmount = 24,
        capacity = 180,
    },
    grow_tent = {
        id = "grow_tent",
        name = "Grow Tent",
        model = "models/props_wasteland/laundry_washer001a.mdl",
        category = "weed",
        footprint = { w = 3, h = 2 },
        shopCost = 9800,
        level = 8,
        unlockCash = 7200,
        growthSeconds = 14,
        yieldType = "weed_bag",
        yieldAmount = 32,
        capacity = 260,
    },
    hydro_greenhouse = {
        id = "hydro_greenhouse",
        name = "Hydro Greenhouse",
        model = "models/xqm/cylinderx2big.mdl",
        category = "weed",
        footprint = { w = 4, h = 3 },
        shopCost = 24500,
        level = 13,
        unlockCash = 30000,
        growthSeconds = 12,
        modelScale = 1,
        yieldType = "premium_weed_bag",
        yieldAmount = 48,
        capacity = 460,
    },
    clone_lab = {
        id = "clone_lab",
        name = "Clone Lab",
        model = "models/props_lab/crematorcase.mdl",
        category = "weed",
        footprint = { w = 3, h = 2 },
        shopCost = 78000,
        level = 21,
        unlockCash = 145000,
        growthSeconds = 10,
        buildSeconds = 145,
        modelScale = 1,
        zOffset = 10,
        yieldType = "premium_weed_bag",
        yieldAmount = 135,
        capacity = 1200,
    },
    crew_office = {
        id = "crew_office",
        name = "Crew Office",
        model = "models/props_buildings/building_002a.mdl",
        category = "crew",
        footprint = { w = 2, h = 2 },
        shopCost = 6400,
        level = 6,
        unlockCash = 5200,
        growthSeconds = 20,
        buildSeconds = 62,
        yieldType = "crew_token",
        yieldAmount = 1,
        capacity = 6,
        modelScale = 0.032,
        zOffset = 20,
        crewCapacity = 4,
    },
    crew_barracks = {
        id = "crew_barracks",
        name = "Crew Barracks",
        model = "models/props_buildings/building_002a.mdl",
        category = "crew",
        footprint = { w = 2, h = 2 },
        shopCost = 18000,
        level = 11,
        unlockCash = 20000,
        growthSeconds = 18,
        buildSeconds = 100,
        yieldType = "crew_token",
        yieldAmount = 3,
        capacity = 18,
        modelScale = 0.032,
        zOffset = 20,
        crewCapacity = 10,
    },
    crew_compound = {
        id = "crew_compound",
        name = "Crew Compound",
        model = "models/props_buildings/building_002a.mdl",
        category = "crew",
        footprint = { w = 2, h = 2 },
        shopCost = 62000,
        level = 20,
        unlockCash = 110000,
        growthSeconds = 15,
        buildSeconds = 170,
        yieldType = "crew_token",
        yieldAmount = 8,
        capacity = 55,
        modelScale = 0.032,
        zOffset = 20,
        crewCapacity = 24,
    },
    cash_washer = {
        id = "cash_washer",
        name = "Cash Washer",
        model = "models/props_c17/FurnitureWashingmachine001a.mdl",
        category = "laundering",
        zOffset = 16,
        footprint = { w = 2, h = 2 },
        shopCost = 4300,
        level = 5,
        unlockCash = 3800,
        growthSeconds = 14,
        buildSeconds = 24,
        yieldType = "cash_bundle",
        yieldAmount = 2,
        capacity = 38,
    },
    bundle_press = {
        id = "bundle_press",
        name = "Bundle Press",
        model = "models/props_c17/TrapPropeller_Engine.mdl",
        category = "laundering",
        footprint = { w = 2, h = 2 },
        shopCost = 12800,
        level = 9,
        unlockCash = 13000,
        growthSeconds = 12,
        buildSeconds = 52,
        yieldType = "cash_bundle",
        yieldAmount = 8,
        capacity = 125,
    },
    counting_line = {
        id = "counting_line",
        name = "Counting Line",
        model = "models/props_lab/reciever_cart.mdl",
        category = "laundering",
        footprint = { w = 3, h = 2 },
        shopCost = 42000,
        level = 16,
        unlockCash = 62000,
        growthSeconds = 10,
        buildSeconds = 85,
        yieldType = "sealed_cash_bundle",
        yieldAmount = 18,
        capacity = 340,
    },
    gpu_box = {
        id = "gpu_box",
        name = "GPU Box",
        model = "models/props_lab/harddrive02.mdl",
        category = "crypto",
        footprint = { w = 2, h = 1 },
        shopCost = 8600,
        level = 8,
        unlockCash = 8200,
        growthSeconds = 7,
        buildSeconds = 44,
        modelScale = 1.4,
        yieldType = "cash",
        yieldAmount = 260,
        capacity = 2600,
    },
    mining_shelf = {
        id = "mining_shelf",
        name = "Mining Shelf",
        model = "models/props_lab/servers.mdl",
        category = "crypto",
        footprint = { w = 3, h = 2 },
        shopCost = 52000,
        level = 18,
        unlockCash = 85000,
        growthSeconds = 6,
        buildSeconds = 105,
        modelScale = 0.5,
        yieldType = "cash",
        yieldAmount = 2100,
        capacity = 28000,
    },
    printer_rack = {
        id = "printer_rack",
        name = "Printer Rack",
        model = "models/props_lab/reciever_cart.mdl",
        category = "crypto",
        footprint = { w = 3, h = 2 },
        shopCost = 92000,
        level = 24,
        unlockCash = 190000,
        growthSeconds = 6,
        buildSeconds = 155,
        modelScale = 0.72,
        yieldType = "cash",
        yieldAmount = 4300,
        capacity = 62000,
    },
    datavault = {
        id = "datavault",
        name = "Datavault",
        model = "models/props_wasteland/controlroom_filecabinet002a.mdl",
        category = "crypto",
        footprint = { w = 5, h = 3 },
        shopCost = 190000,
        level = 30,
        unlockCash = 350000,
        growthSeconds = 5,
        buildSeconds = 170,
        modelScale = 0.42,
        zOffset = 28,
        yieldType = "cash",
        yieldAmount = 9000,
        capacity = 165000,
    },
    money_vault = {
        id = "money_vault",
        name = "Money Vault",
        model = "models/props_wasteland/controlroom_storagecloset001a.mdl",
        category = "generator",
        footprint = { w = 4, h = 3 },
        shopCost = 310000,
        level = 36,
        unlockCash = 620000,
        growthSeconds = 5,
        buildSeconds = 235,
        modelScale = 1,
        zOffset = 20,
        modelYaw = 90,
        yieldType = "cash",
        yieldAmount = 15000,
        capacity = 280000,
    },
    micro_printer = {
        id = "micro_printer",
        name = "Micro Printer",
        model = "models/props_lab/reciever01b.mdl",
        category = "generator",
        footprint = { w = 1, h = 1 },
        shopCost = 520,
        level = 2,
        unlockCash = 250,
        growthSeconds = 9,
        buildSeconds = 4,
        modelScale = 0.82,
        yieldType = "cash",
        yieldAmount = 28,
        capacity = 260,
    },
    grow_lamp = {
        id = "grow_lamp",
        name = "Grow Lamp",
        model = "models/props_wasteland/light_spotlight01_lamp.mdl",
        category = "weed",
        footprint = { w = 1, h = 1 },
        shopCost = 1150,
        level = 3,
        unlockCash = 900,
        growthSeconds = 13,
        buildSeconds = 7,
        modelScale = 0.8,
        yieldType = "weed_bag",
        yieldAmount = 6,
        capacity = 42,
    },
    cash_sorter = {
        id = "cash_sorter",
        name = "Cash Sorter",
        model = "models/props_lab/reciever_cart.mdl",
        category = "laundering",
        footprint = { w = 2, h = 2 },
        shopCost = 6800,
        level = 7,
        unlockCash = 6500,
        growthSeconds = 12,
        buildSeconds = 32,
        modelScale = 0.74,
        yieldType = "cash_bundle",
        yieldAmount = 5,
        capacity = 88,
    },
    server_stack = {
        id = "server_stack",
        name = "Server Stack",
        model = "models/props_lab/servers.mdl",
        category = "crypto",
        footprint = { w = 2, h = 2 },
        shopCost = 24500,
        level = 12,
        unlockCash = 28000,
        growthSeconds = 7,
        buildSeconds = 70,
        modelScale = 0.42,
        yieldType = "cash",
        yieldAmount = 980,
        capacity = 12500,
    },
    elite_barracks = {
        id = "elite_barracks",
        name = "Elite Barracks",
        model = "models/props_buildings/building_002a.mdl",
        category = "crew",
        footprint = { w = 2, h = 2 },
        shopCost = 125000,
        level = 26,
        unlockCash = 240000,
        growthSeconds = 14,
        buildSeconds = 180,
        modelScale = 0.032,
        zOffset = 20,
        yieldType = "crew_token",
        yieldAmount = 12,
        capacity = 90,
        crewCapacity = 38,
    },
    meth_cooker = {
        id = "meth_cooker",
        name = "Meth Cooker",
        model = "models/props_lab/reciever_cart.mdl",
        category = "meth",
        footprint = { w = 2, h = 2 },
        shopCost = 6200,
        level = 6,
        unlockCash = 5200,
        growthSeconds = 14,
        buildSeconds = 22,
        modelScale = 0.9,
        zOffset = 16,
        yieldType = "meth_bag",
        yieldAmount = 4,
        capacity = 48,
    },
    meth_lab = {
        id = "meth_lab",
        name = "Meth Lab",
        model = "models/props_lab/crematorcase.mdl",
        category = "meth",
        footprint = { w = 3, h = 2 },
        shopCost = 18500,
        level = 10,
        unlockCash = 18000,
        growthSeconds = 12,
        buildSeconds = 52,
        modelScale = 1.05,
        zOffset = 8,
        yieldType = "crystal_meth",
        yieldAmount = 6,
        capacity = 100,
    },
    coke_table = {
        id = "coke_table",
        name = "Coke Table",
        model = "models/props/cs_italy/it_mkt_table3.mdl",
        category = "coke",
        shopCategory = "drugs",
        shopSubcategory = "Coke",
        footprint = { w = 3, h = 2 },
        shopCost = 26000,
        level = 12,
        unlockCash = 10000,
        growthSeconds = 15,
        buildSeconds = 34,
        modelScale = 0.9,
        modelYaw = 90,
        zOffset = 10,
        yieldType = "coke_bag",
        yieldAmount = 5,
        capacity = 48,
    },
    cutting_station = {
        id = "cutting_station",
        name = "Cutting Station",
        model = "models/props_c17/FurnitureTable002a.mdl",
        category = "coke",
        shopCategory = "drugs",
        shopSubcategory = "Coke",
        footprint = { w = 3, h = 2 },
        shopCost = 52000,
        level = 16,
        unlockCash = 36000,
        growthSeconds = 13,
        buildSeconds = 62,
        modelScale = 0.9,
        zOffset = 8,
        yieldType = "coke_bag",
        yieldAmount = 14,
        capacity = 150,
    },
    brick_press = {
        id = "brick_press",
        name = "Brick Press",
        model = "models/props_c17/TrapPropeller_Engine.mdl",
        category = "coke",
        shopCategory = "drugs",
        shopSubcategory = "Coke",
        footprint = { w = 2, h = 2 },
        shopCost = 118000,
        level = 22,
        unlockCash = 150000,
        growthSeconds = 11,
        buildSeconds = 120,
        modelScale = 0.8,
        yieldType = "coke_brick",
        yieldAmount = 12,
        capacity = 220,
    },
    poppy_tray = {
        id = "poppy_tray",
        name = "Poppy Tray",
        model = "models/props_junk/wood_crate001a.mdl",
        category = "heroin",
        shopCategory = "drugs",
        shopSubcategory = "Heroin",
        footprint = { w = 2, h = 1 },
        shopCost = 74000,
        level = 18,
        unlockCash = 15000,
        growthSeconds = 17,
        buildSeconds = 46,
        modelScale = 0.8,
        yieldType = "heroin_pack",
        yieldAmount = 8,
        capacity = 62,
    },
    heroin_lab = {
        id = "heroin_lab",
        name = "Heroin Lab",
        model = "models/props_lab/crematorcase.mdl",
        category = "heroin",
        shopCategory = "drugs",
        shopSubcategory = "Heroin",
        footprint = { w = 3, h = 2 },
        shopCost = 210000,
        level = 28,
        unlockCash = 235000,
        growthSeconds = 12,
        buildSeconds = 150,
        modelScale = 1.6,
        zOffset = 12,
        yieldType = "heroin_pack",
        yieldAmount = 30,
        capacity = 420,
    },
    parts_bench = {
        id = "parts_bench",
        name = "Parts Bench",
        model = "models/props_c17/FurnitureTable002a.mdl",
        category = "guns",
        shopCategory = "money",
        shopSubcategory = "Gun Running",
        footprint = { w = 2, h = 2 },
        shopCost = 260000,
        level = 30,
        unlockCash = 24000,
        growthSeconds = 14,
        buildSeconds = 58,
        modelScale = 0.88,
        zOffset = 8,
        yieldType = "gun_parts",
        yieldAmount = 8,
        capacity = 70,
    },
    weapon_table = {
        id = "weapon_table",
        name = "Weapon Table",
        model = "models/props/cs_italy/it_mkt_table3.mdl",
        category = "guns",
        shopCategory = "money",
        shopSubcategory = "Gun Running",
        footprint = { w = 3, h = 2 },
        shopCost = 420000,
        level = 34,
        unlockCash = 130000,
        growthSeconds = 12,
        buildSeconds = 116,
        modelScale = 0.95,
        zOffset = 10,
        yieldType = "street_firearm",
        yieldAmount = 12,
        capacity = 145,
    },
    black_market_crate = {
        id = "black_market_crate",
        name = "Black Market Crate",
        model = "models/items/item_item_crate.mdl",
        category = "guns",
        shopCategory = "money",
        shopSubcategory = "Gun Running",
        footprint = { w = 2, h = 2 },
        shopCost = 760000,
        level = 40,
        unlockCash = 385000,
        growthSeconds = 10,
        buildSeconds = 190,
        modelScale = 1.15,
        yieldType = "contraband_case",
        yieldAmount = 14,
        capacity = 280,
    },
    corner_stand = {
        id = "corner_stand",
        name = "Corner Stand",
        model = "models/props_junk/wood_crate001a.mdl",
        category = "hustle",
        shopCategory = "money",
        shopSubcategory = "Street Hustle",
        footprint = { w = 1, h = 1 },
        shopCost = 1250,
        level = 3,
        unlockCash = 900,
        growthSeconds = 10,
        buildSeconds = 6,
        modelScale = 0.7,
        yieldType = "cash",
        yieldAmount = 45,
        capacity = 420,
    },
    burner_phone_rack = {
        id = "burner_phone_rack",
        name = "Burner Phone Rack",
        model = "models/props_lab/reciever01b.mdl",
        category = "hustle",
        shopCategory = "money",
        shopSubcategory = "Street Hustle",
        footprint = { w = 1, h = 1 },
        shopCost = 18500,
        level = 11,
        unlockCash = 19000,
        growthSeconds = 8,
        buildSeconds = 48,
        modelScale = 0.75,
        yieldType = "cash",
        yieldAmount = 540,
        capacity = 5200,
    },
    decor_lamp = {
        id = "decor_lamp",
        name = "Yard Lamp",
        model = "models/props_wasteland/light_spotlight01_lamp.mdl",
        category = "decor",
        shopCategory = "specials",
        shopSubcategory = "Decor",
        footprint = { w = 1, h = 1 },
        shopCost = 900,
        level = 1,
        unlockCash = 0,
        growthSeconds = 999999,
        buildSeconds = 2,
        modelScale = 0.7,
        yieldType = "cash",
        yieldAmount = 0,
        capacity = 0,
        decorative = true,
    },
    decor_road_plate = {
        id = "decor_road_plate",
        name = "Road Plate",
        model = "models/hunter/plates/plate2x2.mdl",
        category = "decor",
        shopCategory = "specials",
        shopSubcategory = "Roads",
        footprint = { w = 2, h = 2 },
        shopCost = 1200,
        level = 2,
        unlockCash = 500,
        growthSeconds = 999999,
        buildSeconds = 2,
        modelScale = 1,
        zOffset = 1,
        yieldType = "cash",
        yieldAmount = 0,
        capacity = 0,
        decorative = true,
    },
    decor_radio_tower = {
        id = "decor_radio_tower",
        name = "Radio Tower",
        model = "models/props_radiostation/radio_antenna01_skybox.mdl",
        category = "decor",
        shopCategory = "specials",
        shopSubcategory = "Landmarks",
        footprint = { w = 2, h = 2 },
        shopCost = 8200,
        level = 7,
        unlockCash = 6500,
        growthSeconds = 999999,
        buildSeconds = 18,
        modelScale = 0.35,
        zOffset = 6,
        yieldType = "cash",
        yieldAmount = 0,
        capacity = 0,
        decorative = true,
    },
    decor_water_tower = {
        id = "decor_water_tower",
        name = "Water Tower",
        model = "models/props_buildings/watertower_001a.mdl",
        category = "decor",
        shopCategory = "specials",
        shopSubcategory = "Landmarks",
        footprint = { w = 3, h = 3 },
        shopCost = 15000,
        level = 12,
        unlockCash = 17000,
        growthSeconds = 999999,
        buildSeconds = 28,
        modelScale = 0.2,
        zOffset = 8,
        yieldType = "cash",
        yieldAmount = 0,
        capacity = 0,
        decorative = true,
    },
    decor_tree_cluster = {
        id = "decor_tree_cluster",
        name = "Tree Cluster",
        model = "models/props_foliage/tree_pine_card_cluster_01_skybox.mdl",
        category = "decor",
        shopCategory = "specials",
        shopSubcategory = "Foliage",
        footprint = { w = 2, h = 2 },
        shopCost = 750,
        level = 1,
        unlockCash = 0,
        growthSeconds = 999999,
        buildSeconds = 2,
        modelScale = 0.25,
        yieldType = "cash",
        yieldAmount = 0,
        capacity = 0,
        decorative = true,
    },
    decor_rock_small = {
        id = "decor_rock_small",
        name = "Small Rock Set",
        model = "models/cliffs/rocks_small02_veg.mdl",
        category = "decor",
        shopCategory = "specials",
        shopSubcategory = "Foliage",
        footprint = { w = 1, h = 1 },
        shopCost = 450,
        level = 1,
        unlockCash = 0,
        growthSeconds = 999999,
        buildSeconds = 2,
        modelScale = 0.25,
        yieldType = "cash",
        yieldAmount = 0,
        capacity = 0,
        decorative = true,
    },
}

P.ItemOrder = {
    "starter_generator",
    "small_weed_pot",
    "micro_printer",
    "weed_pot_group",
    "bill_counter",
    "grow_lamp",
    "hydro_tray",
    "cash_crate",
    "weed_farm",
    "cash_washer",
    "meth_cooker",
    "trim_station",
    "crew_office",
    "grow_tent",
    "gpu_box",
    "cash_sorter",
    "meth_lab",
    "crew_barracks",
    "coke_table",
    "burner_phone_rack",
    "mid_generator",
    "bundle_press",
    "cutting_station",
    "hydro_greenhouse",
    "server_stack",
    "poppy_tray",
    "crew_compound",
    "top_generator",
    "brick_press",
    "clone_lab",
    "bank_node",
    "heroin_lab",
    "parts_bench",
    "mining_shelf",
    "printer_rack",
    "elite_barracks",
    "weapon_table",
    "datavault",
    "black_market_crate",
    "money_vault",
}
P.QuestLines = {
    sell_weed = {
        id = "sell_weed",
        title = "Grow And Sell Weed",
        description = "Sell %s Weed Bags",
        stat = "soldResource_weed_bag",
        tiers = {
            { goal = 25, rewardCash = 250, rewardCredits = 0 },
            { goal = 100, rewardCash = 875, rewardCredits = 1 },
            { goal = 300, rewardCash = 2600, rewardCredits = 1 },
            { goal = 1000, rewardCash = 9925, rewardCredits = 2 },
            { goal = 4000, rewardCash = 43400, rewardCredits = 4 },
        },
    },
    sell_products = {
        id = "sell_products",
        title = "Move Product",
        description = "Sell %s total products",
        stat = "soldProducts",
        tiers = {
            { goal = 50, rewardCash = 400, rewardCredits = 0 },
            { goal = 250, rewardCash = 1850, rewardCredits = 1 },
            { goal = 1000, rewardCash = 7750, rewardCredits = 2 },
            { goal = 5000, rewardCash = 38450, rewardCredits = 4 },
            { goal = 20000, rewardCash = 176700, rewardCredits = 7 },
        },
    },
    earn_money = {
        id = "earn_money",
        title = "Money Printer",
        description = "Earn $%s total from sales",
        stat = "earnedCash",
        tiers = {
            { goal = 2500, rewardCash = 375, rewardCredits = 0 },
            { goal = 10000, rewardCash = 1375, rewardCredits = 1 },
            { goal = 50000, rewardCash = 5900, rewardCredits = 1 },
            { goal = 250000, rewardCash = 26050, rewardCredits = 3 },
            { goal = 1000000, rewardCash = 117800, rewardCredits = 6 },
        },
    },
    collect_machines = {
        id = "collect_machines",
        title = "Empty The Machines",
        description = "Collect machines %s times",
        stat = "machineCollects",
        tiers = {
            { goal = 5, rewardCash = 150, rewardCredits = 0 },
            { goal = 25, rewardCash = 625, rewardCredits = 1 },
            { goal = 100, rewardCash = 3100, rewardCredits = 1 },
            { goal = 400, rewardCash = 16125, rewardCredits = 3 },
            { goal = 1500, rewardCash = 74400, rewardCredits = 5 },
        },
    },
    buy_items = {
        id = "buy_items",
        title = "Buy Equipment",
        description = "Buy %s plot items",
        stat = "itemsBought",
        tiers = {
            { goal = 1, rewardCash = 50, rewardCredits = 0 },
            { goal = 5, rewardCash = 375, rewardCredits = 1 },
            { goal = 15, rewardCash = 1550, rewardCredits = 1 },
            { goal = 50, rewardCash = 7450, rewardCredits = 3 },
            { goal = 150, rewardCash = 35950, rewardCredits = 5 },
        },
    },
    place_items = {
        id = "place_items",
        title = "Build The Plot",
        description = "Place %s plot items",
        stat = "itemsPlaced",
        tiers = {
            { goal = 3, rewardCash = 125, rewardCredits = 0 },
            { goal = 10, rewardCash = 550, rewardCredits = 1 },
            { goal = 30, rewardCash = 2225, rewardCredits = 1 },
            { goal = 90, rewardCash = 9925, rewardCredits = 3 },
            { goal = 250, rewardCash = 45875, rewardCredits = 5 },
        },
    },
}

P.QuestOrder = {
    "sell_weed",
    "sell_products",
    "earn_money",
    "collect_machines",
    "buy_items",
    "place_items",
}

P.QuestTemplates = P.QuestLines

P.Cosmetics = {
    clean_suit = {
        id = "clean_suit",
        name = "Clean Suit",
        model = "models/player/Group01/male_07.mdl",
        cashCost = 18000,
        creditCost = 0,
        type = "model",
    },
    kingpin = {
        id = "kingpin",
        name = "Kingpin",
        model = "models/player/breen.mdl",
        cashCost = 42000,
        creditCost = 0,
        type = "model",
    },
    gold_mask = {
        id = "gold_mask",
        name = "Gold Mask",
        model = "models/player/phoenix.mdl",
        cashCost = 0,
        creditCost = 12,
        type = "model",
    },
    street_rebel = {
        id = "street_rebel",
        name = "Street Rebel",
        model = "models/player/Group03/male_04.mdl",
        cashCost = 62000,
        creditCost = 0,
        type = "model",
    },
    veteran_runner = {
        id = "veteran_runner",
        name = "Veteran Runner",
        model = "models/player/Group03/male_09.mdl",
        cashCost = 110000,
        creditCost = 0,
        type = "model",
    },
    black_market = {
        id = "black_market",
        name = "Black Market",
        model = "models/player/leet.mdl",
        cashCost = 0,
        creditCost = 24,
        type = "model",
    },
    arctic_boss = {
        id = "arctic_boss",
        name = "Arctic Boss",
        model = "models/player/arctic.mdl",
        cashCost = 0,
        creditCost = 32,
        type = "model",
    },
    red_royal = {
        id = "red_royal",
        name = "Red Royal",
        model = "models/player/guerilla.mdl",
        cashCost = 0,
        creditCost = 18,
        type = "model",
    },
}

P.CosmeticOrder = {
    "clean_suit",
    "kingpin",
    "gold_mask",
    "street_rebel",
    "veteran_runner",
    "black_market",
    "arctic_boss",
    "red_royal",
}

P.CreditBoosts = {
    production_prestige_10 = {
        id = "production_prestige_10",
        name = "+10% Production",
        description = "Machines pay 10% more cash for this prestige.",
        creditCost = 45,
        kind = "production_prestige",
        amount = 0.10,
    },
    production_perma_5 = {
        id = "production_perma_5",
        name = "+5% Production Forever",
        description = "Permanent cash production boost. Persists through prestige.",
        creditCost = 180,
        kind = "production_permanent",
        amount = 0.05,
    },
    build_speed_prestige_15 = {
        id = "build_speed_prestige_15",
        name = "+15% Build Speed",
        description = "Builders finish faster for this prestige.",
        creditCost = 35,
        kind = "build_speed_prestige",
        amount = 0.15,
    },
    crew_hp_perma_5 = {
        id = "crew_hp_perma_5",
        name = "+5 Crew HP Forever",
        description = "Every crew member spawns with +5 max HP forever.",
        creditCost = 55,
        kind = "crew_hp_permanent",
        amount = 5,
    },
    crew_damage_perma_5 = {
        id = "crew_damage_perma_5",
        name = "+5 Crew Damage Forever",
        description = "Crew attacks hit harder forever.",
        creditCost = 70,
        kind = "crew_damage_permanent",
        amount = 5,
    },
    territory_income_perma_10 = {
        id = "territory_income_perma_10",
        name = "+10% Territory Income",
        description = "Territories pay 10% more forever.",
        creditCost = 90,
        kind = "territory_income_permanent",
        amount = 0.10,
    },
    storage_perma_10 = {
        id = "storage_perma_10",
        name = "+10% Storage Forever",
        description = "Production buildings hold 10% more forever.",
        creditCost = 85,
        kind = "storage_permanent",
        amount = 0.10,
    },
}
P.CreditBoostOrder = {
    "production_prestige_10",
    "production_perma_5",
    "build_speed_prestige_15",
    "crew_hp_perma_5",
    "crew_damage_perma_5",
    "territory_income_perma_10",
    "storage_perma_10",
}

function P.GetItem(itemId)
    return P.Items[itemId]
end

function P.GetSortedItemOrder()
    local ordered = table.Copy(P.ItemOrder or {})
    table.sort(ordered, function(a, b)
        local itemA = P.GetItem(a) or {}
        local itemB = P.GetItem(b) or {}
        local levelA = tonumber(itemA.level) or 0
        local levelB = tonumber(itemB.level) or 0
        if levelA == levelB then
            return (tonumber(itemA.shopCost) or 0) < (tonumber(itemB.shopCost) or 0)
        end

        return levelA < levelB
    end)

    return ordered
end

P.ShopTabs = {
    { id = "items", name = "Items", subcategories = { "All" } },
    { id = "crew", name = "Crew", subcategories = { "All" } },
}
P.CreditPackages = {
    { id = "starter", name = "Starter Stack", credits = 100, price = "$4.99", bonus = "Best first buy" },
    { id = "hustler", name = "Hustler Vault", credits = 550, price = "$19.99", bonus = "+10% bonus" },
    { id = "kingpin", name = "Kingpin Safe", credits = 1200, price = "$39.99", bonus = "+20% bonus" },
    { id = "empire", name = "Empire Bank", credits = 2600, price = "$79.99", bonus = "+30% bonus" },
}

local categoryMap = {
    crew = { "crew", "All" },
    decor = { "specials", "All" },
}
local function hydrateShopCategories()
    for _, item in pairs(P.Items or {}) do
        local mapped = categoryMap[item.category or ""] or { "items", "All" }
        item.shopCategory = mapped[1]
        item.shopSubcategory = mapped[2]
    end
end

hydrateShopCategories()

function P.GetResource(resourceId)
    return P.Resources[resourceId]
end

function P.GetCosmetic(cosmeticId)
    return P.Cosmetics[cosmeticId]
end

function P.GetCreditBoost(boostId)
    return P.CreditBoosts and P.CreditBoosts[boostId]
end

P.LevelCashScale = 12000

function P.GetLevelFromLifetimeCash(totalSoldCash)
    local sold = math.max(tonumber(totalSoldCash) or 0, 0)
    return math.max(1, math.floor(math.sqrt(sold / P.LevelCashScale)) + 1)
end

function P.GetLevelCashThreshold(level)
    local lvl = math.max(tonumber(level) or 1, 1)
    return math.floor(((lvl - 1) ^ 2) * P.LevelCashScale)
end

function P.GetLevelProgress(totalSoldCash)
    local sold = math.max(tonumber(totalSoldCash) or 0, 0)
    local level = P.GetLevelFromLifetimeCash(sold)
    local current = P.GetLevelCashThreshold(level)
    local nextValue = P.GetLevelCashThreshold(level + 1)
    local span = math.max(1, nextValue - current)
    return level, sold - current, span
end

P.PrestigeTiers = {
    { title = "New Chapter", cost = 1000000, boost = 0.10 },
    { title = "Corner Boss", cost = 3500000, boost = 0.20 },
    { title = "City Operator", cost = 12000000, boost = 0.30 },
    { title = "Regional Kingpin", cost = 42000000, boost = 0.40 },
    { title = "Empire Reset", cost = 150000000, boost = 0.50 },
}

function P.GetPrestigeTier(nextLevel)
    local lvl = math.max(tonumber(nextLevel) or 1, 1)
    local tier = P.PrestigeTiers[lvl]
    if tier then
        return {
            level = lvl,
            title = tier.title,
            cost = tier.cost,
            boost = tier.boost,
        }
    end

    local cost = math.floor(150000000 * ((lvl - 4) ^ 2.6))
    return {
        level = lvl,
        title = "Prestige " .. lvl,
        cost = cost,
        boost = lvl * 0.10,
    }
end

function P.GetPrestigeMultiplier(prestigeLevel)
    local lvl = math.max(tonumber(prestigeLevel) or 0, 0)
    return 1 + (lvl * 0.1)
end

function P.GetBuildSeconds(item)
    if not item then
        return 0
    end

    if item.buildSeconds then
        return item.buildSeconds
    end

    local footprint = item.footprint or { w = 1, h = 1 }
    local cells = math.max(1, (footprint.w or 1) * (footprint.h or 1))
    return math.ceil(18 + ((tonumber(item.level) or 1) * 7) + (cells * 8))
end

function P.GetBackpackSlots(level)
    local lvl = math.max(tonumber(level) or 1, 1)
    return MBT.Config.BaseBackpackSlots + (math.floor((lvl - 1) / 2) * 2)
end

function P.GetItemCreditCost(itemId)
    local item = P.GetItem(itemId)
    if not item then
        return 0
    end

    return math.max(1, math.ceil((item.shopCost or 0) / 450))
end

function P.IsItemUnlocked(level, totalSoldCash, itemId)
    local item = P.GetItem(itemId)
    if not item then
        return false, "Unknown item."
    end

    if (level or 1) < item.level then
        return false, "Level " .. item.level .. " required."
    end

    return true
end

function P.GetNextChunkInfo(unlockedChunkCount)
    return MBT.Config.PlotChunks[(tonumber(unlockedChunkCount) or 1) + 1]
end

function P.FormatQuestGoal(goal)
    return MBT.FormatNumber and MBT.FormatNumber(goal) or tostring(goal)
end

function P.BuildQuestEntry(lineId, tierIndex)
    local line = P.QuestLines and P.QuestLines[lineId]
    if not line then
        return nil
    end

    tierIndex = math.max(tonumber(tierIndex) or 1, 1)
    local tier = line.tiers and line.tiers[tierIndex]
    if not tier then
        return nil
    end

    local goalText = P.FormatQuestGoal(tier.goal)
    return {
        id = line.id .. "_t" .. tierIndex,
        lineId = line.id,
        tier = tierIndex,
        title = line.title .. " " .. tierIndex,
        description = string.format(line.description or "%s", goalText),
        stat = line.stat,
        targetResource = line.targetResource,
        targetCount = tier.goal,
        targetMoney = line.stat == "earnedCash" and tier.goal or nil,
        rewardCash = tier.rewardCash or 0,
        rewardCredits = tier.rewardCredits or 0,
    }
end

function P.GenerateQuest(seed, state)
    local order = P.QuestOrder or {}
    if #order <= 0 then
        return nil
    end

    local claimed = (state and state.questClaims) or {}
    for offset = 1, #order do
        local index = (((seed or 1) + offset - 2) % #order) + 1
        local lineId = order[index]
        local line = P.QuestLines[lineId]
        local nextTier = (tonumber(claimed[lineId]) or 0) + 1
        if line and line.tiers and line.tiers[nextTier] then
            return P.BuildQuestEntry(lineId, nextTier)
        end
    end

    return nil
end
