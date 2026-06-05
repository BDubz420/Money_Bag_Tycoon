MBT = MBT or {}
MBT.Config = MBT.Config or {}

MBT.Config.DataFolder = "moneybagtycoon"
MBT.Config.GridSize = 24
MBT.Config.UseDistance = 148
MBT.Config.AutoSaveSeconds = 60
MBT.Config.OfflineHoursCap = 8
MBT.Config.F3Hint = "Press F3 to unlock your cursor / mouse."

MBT.Config.InventoryHotbarSlots = 9
MBT.Config.StartingCash = 350
MBT.Config.StartingCredits = 0
MBT.Config.BaseBackpackSlots = 12
MBT.Config.AutoBuffSeconds = 1800
MBT.Config.AutoBuffCreditCost = 10
MBT.Config.RaidCreditCost = 1
MBT.Config.RaidStealFraction = 0.35
MBT.Config.StartingBuilders = 1
MBT.Config.OrganizationCreateCost = 25000
MBT.Config.DailyRewardSeconds = 86400
MBT.Config.CreditPurchaseURL = "https://shop.lowkeynetworks.com"

MBT.Config.Sounds = {
    collect = "items/ammo_pickup.wav",
    cash = "garrysmod/content_downloaded.wav",
    sell = "items/itempickup.wav",
    denied = "buttons/combine_button_locked.wav",
    buy = "buttons/button14.wav",
    place = "physics/wood/wood_box_impact_soft3.wav",
    destroy = "physics/wood/wood_crate_break1.wav",
    quest = "ambient/levels/labs/coinslot1.wav",
    levelup = "garrysmod/ui_click.wav",
}

MBT.Config.ShopByMap = {
    gm_test = {
        npc_pos = Vector(1560, -1010, -608),
        npc_ang = Angle(0, 180, 0),
        trader_npc_pos = Vector(1680, -1010, -608),
        cosmetic_npc_pos = Vector(1440, -1010, -608),
        credit_npc_pos = Vector(1560, -890, -608),
        tp_pos = Vector(1560, -1180, -608),
        shop_tp_pos = Vector(1560, -1180, -608),
        trader_tp_pos = Vector(1680, -1180, -608),
        cosmetic_tp_pos = Vector(1440, -1180, -608),
        credit_tp_pos = Vector(1560, -1060, -608),
    },
    gm_flatgrass = {
        npc_pos = Vector(-2600, -780, -12800),
        npc_ang = Angle(0, 90, 0),
        tp_pos = Vector(-2480, -780, -12800),
        shop_tp_pos = Vector(-2480, -780, -12800),
        trader_tp_pos = Vector(-2360, -780, -12800),
        cosmetic_tp_pos = Vector(-2600, -780, -12800),
    },
    gm_construct = {
        npc_pos = Vector(672, -960, -143),
        npc_ang = Angle(0, 0, 0),
        tp_pos = Vector(560, -960, -143),
        shop_tp_pos = Vector(560, -960, -143),
        trader_tp_pos = Vector(680, -960, -143),
        cosmetic_tp_pos = Vector(440, -960, -143),
    }
}

MBT.Config.LeaderboardsByMap = {
    gm_test = {
        {
            pos = Vector(1560, -780, -560),
            ang = Angle(90, 180, 0),
        },
    },
    gm_flatgrass = {
        {
            pos = Vector(-2600, -520, -12670),
            ang = Angle(90, 90, 0),
        },
    },
    gm_construct = {
        {
            pos = Vector(672, -700, -12),
            ang = Angle(90, 0, 0),
        },
    },
}

MBT.Config.MapDecorByMap = {
    gm_test = {
        { model = "models/props_buildings/factory_skybox001a.mdl", pos = Vector(-720, -2920, -608), ang = Angle(0, 35, 0), scale = 0.75 },
        { model = "models/props_canal/refinery_03_skybox.mdl", pos = Vector(2220, -2920, -608), ang = Angle(0, -24, 0), scale = 0.55 },
        { model = "models/props_buildings/watertower_001a.mdl", pos = Vector(-520, -820, -608), ang = Angle(0, 0, 0), scale = 0.55 },
        { model = "models/props_radiostation/radio_antenna01_skybox.mdl", pos = Vector(2180, -820, -608), ang = Angle(0, 0, 0), scale = 0.65 },
        { model = "models/props_foliage/tree_pine_card_cluster_01_skybox.mdl", pos = Vector(-420, -1200, -608), ang = Angle(0, 42, 0), scale = 0.555 },
        { model = "models/props_foliage/tree_pine_card_cluster_02_skybox.mdl", pos = Vector(1920, -1120, -608), ang = Angle(0, -18, 0), scale = 0.555 },
        { model = "models/cliffs/rocks_medium02_veg.mdl", pos = Vector(2480, -2060, -608), ang = Angle(0, 88, 0), scale = 0.555 },
        { model = "models/cliffs/rocks_small03_veg.mdl", pos = Vector(-760, -2050, -608), ang = Angle(0, -30, 0), scale = 0.555 },
    },
}

MBT.Config.ControlPointsByMap = {
    gm_test = {
        {
            id = "test_center_kingpin",
            name = "Kingpin Center",
            pos = Vector(732, -1880, -608),
            ang = Angle(0, 144, 0),
            payout = 240,
            perk = "+$240 / 20s, +$15,000 net worth, +10% territory pressure",
            model = "models/hunter/blocks/cube1x1x1.mdl",
            modelScale = 1.15,
        },
        {
            id = "test_corner_1",
            name = "North Block",
            pos = Vector(732, -980, -608),
            ang = Angle(0, 180, 0),
        },
        {
            id = "test_corner_2",
            name = "East Yard",
            pos = Vector(1632, -1880, -608),
            ang = Angle(0, 90, 0),
        },
        {
            id = "test_corner_3",
            name = "West Yard",
            pos = Vector(-168, -1880, -608),
            ang = Angle(0, -90, 0),
        },
        {
            id = "test_corner_4",
            name = "South Lot",
            pos = Vector(732, -2780, -608),
            ang = Angle(0, 0, 0),
            payout = 95,
            perk = "+$95 / 20s",
        },
        {
            id = "test_alley_1",
            name = "Alley Corner",
            pos = Vector(240, -1280, -608),
            ang = Angle(0, 135, 0),
            payout = 55,
            perk = "+$55 / 20s",
        },
        {
            id = "test_alley_2",
            name = "Warehouse Door",
            pos = Vector(1240, -2480, -608),
            ang = Angle(0, -35, 0),
            payout = 65,
            perk = "+$65 / 20s",
        },
    },
    gm_flatgrass = {
        {
            id = "flat_center_kingpin",
            name = "Kingpin Center",
            pos = Vector(240, -520, -12800),
            ang = Angle(0, 0, 0),
            payout = 240,
            perk = "+$240 / 20s, +$15,000 net worth, +10% territory pressure",
            model = "models/hunter/blocks/cube1x1x1.mdl",
            modelScale = 1.15,
        },
        {
            id = "flat_corner_1",
            name = "Riverside Corner",
            pos = Vector(-1100, -250, -12800),
            ang = Angle(0, 90, 0),
        },
        {
            id = "flat_corner_2",
            name = "Warehouse Block",
            pos = Vector(180, 320, -12800),
            ang = Angle(0, 0, 0),
        },
        {
            id = "flat_corner_3",
            name = "Highway Turn",
            pos = Vector(1550, -120, -12800),
            ang = Angle(0, 180, 0),
        },
    },
    gm_construct = {
        {
            id = "construct_center_kingpin",
            name = "Kingpin Center",
            pos = Vector(1660, 0, -143),
            ang = Angle(0, 180, 0),
            payout = 240,
            perk = "+$240 / 20s, +$15,000 net worth, +10% territory pressure",
            model = "models/hunter/blocks/cube1x1x1.mdl",
            modelScale = 1.15,
        },
        {
            id = "construct_corner_1",
            name = "Tunnel Mouth",
            pos = Vector(1680, -320, -143),
            ang = Angle(0, 180, 0),
        },
        {
            id = "construct_corner_2",
            name = "Canal Wall",
            pos = Vector(1760, 320, -143),
            ang = Angle(0, 180, 0),
        },
        {
            id = "construct_corner_3",
            name = "Upper Yard",
            pos = Vector(1960, 980, -143),
            ang = Angle(0, 180, 0),
        },
    },
}

MBT.Config.LotsByMap = {
    gm_test = {
        { id = "test_lot_1", name = "North Plot", spawn_pos = Vector(732, 920, -608), grid_origin = Vector(372, 560, -608), bounds = { Vector(372, 560, -608), Vector(1092, 1280, -416) }, color = Color(255, 196, 64, 255) },
        { id = "test_lot_2", name = "North East Plot", spawn_pos = Vector(2712, 100, -608), grid_origin = Vector(2352, -260, -608), bounds = { Vector(2352, -260, -608), Vector(3072, 460, -416) }, color = Color(64, 200, 255, 255) },
        { id = "test_lot_3", name = "East Plot", spawn_pos = Vector(3532, -1880, -608), grid_origin = Vector(3172, -2240, -608), bounds = { Vector(3172, -2240, -608), Vector(3892, -1520, -416) }, color = Color(80, 255, 160, 255) },
        { id = "test_lot_4", name = "South East Plot", spawn_pos = Vector(2712, -3860, -608), grid_origin = Vector(2352, -4220, -608), bounds = { Vector(2352, -4220, -608), Vector(3072, -3500, -416) }, color = Color(255, 96, 96, 255) },
        { id = "test_lot_5", name = "South Plot", spawn_pos = Vector(732, -4680, -608), grid_origin = Vector(372, -5040, -608), bounds = { Vector(372, -5040, -608), Vector(1092, -4320, -416) }, color = Color(196, 128, 255, 255) },
        { id = "test_lot_6", name = "South West Plot", spawn_pos = Vector(-1248, -3860, -608), grid_origin = Vector(-1608, -4220, -608), bounds = { Vector(-1608, -4220, -608), Vector(-888, -3500, -416) }, color = Color(255, 140, 64, 255) },
        { id = "test_lot_7", name = "West Plot", spawn_pos = Vector(-2068, -1880, -608), grid_origin = Vector(-2428, -2240, -608), bounds = { Vector(-2428, -2240, -608), Vector(-1708, -1520, -416) }, color = Color(120, 170, 255, 255) },
        { id = "test_lot_8", name = "North West Plot", spawn_pos = Vector(-1248, 100, -608), grid_origin = Vector(-1608, -260, -608), bounds = { Vector(-1608, -260, -608), Vector(-888, 460, -416) }, color = Color(255, 120, 190, 255) },
    },
    gm_flatgrass = {
        { id = "flatgrass_lot_1", name = "North Plot", spawn_pos = Vector(0, 1320, -12800), grid_origin = Vector(-360, 960, -12800), bounds = { Vector(-360, 960, -12800), Vector(360, 1680, -12608) }, color = Color(255, 196, 64, 255) },
        { id = "flatgrass_lot_2", name = "North East Plot", spawn_pos = Vector(1080, 1080, -12800), grid_origin = Vector(720, 720, -12800), bounds = { Vector(720, 720, -12800), Vector(1440, 1440, -12608) }, color = Color(64, 200, 255, 255) },
        { id = "flatgrass_lot_3", name = "East Plot", spawn_pos = Vector(1320, 0, -12800), grid_origin = Vector(960, -360, -12800), bounds = { Vector(960, -360, -12800), Vector(1680, 360, -12608) }, color = Color(80, 255, 160, 255) },
        { id = "flatgrass_lot_4", name = "South East Plot", spawn_pos = Vector(1080, -1080, -12800), grid_origin = Vector(720, -1440, -12800), bounds = { Vector(720, -1440, -12800), Vector(1440, -720, -12608) }, color = Color(255, 96, 96, 255) },
        { id = "flatgrass_lot_5", name = "South Plot", spawn_pos = Vector(0, -1320, -12800), grid_origin = Vector(-360, -1680, -12800), bounds = { Vector(-360, -1680, -12800), Vector(360, -960, -12608) }, color = Color(196, 128, 255, 255) },
        { id = "flatgrass_lot_6", name = "South West Plot", spawn_pos = Vector(-1080, -1080, -12800), grid_origin = Vector(-1440, -1440, -12800), bounds = { Vector(-1440, -1440, -12800), Vector(-720, -720, -12608) }, color = Color(255, 140, 64, 255) },
        { id = "flatgrass_lot_7", name = "West Plot", spawn_pos = Vector(-1320, 0, -12800), grid_origin = Vector(-1680, -360, -12800), bounds = { Vector(-1680, -360, -12800), Vector(-960, 360, -12608) }, color = Color(120, 170, 255, 255) },
        { id = "flatgrass_lot_8", name = "North West Plot", spawn_pos = Vector(-1080, 1080, -12800), grid_origin = Vector(-1440, 720, -12800), bounds = { Vector(-1440, 720, -12800), Vector(-720, 1440, -12608) }, color = Color(255, 120, 190, 255) },
    },
    gm_construct = {
        {
            id = "construct_lot_1",
            name = "Home Plot 1",
            spawn_pos = Vector(1120, -960, -143),
            grid_origin = Vector(832, -1152, -143),
            bounds = {
                Vector(832, -1152, -143),
                Vector(1552, -576, -15),
            },
            color = Color(255, 196, 64, 255),
        },
        {
            id = "construct_lot_2",
            name = "Home Plot 2",
            spawn_pos = Vector(1120, -320, -143),
            grid_origin = Vector(832, -512, -143),
            bounds = {
                Vector(832, -512, -143),
                Vector(1552, 64, -15),
            },
            color = Color(64, 200, 255, 255),
        },
        {
            id = "construct_lot_3",
            name = "Home Plot 3",
            spawn_pos = Vector(1120, 320, -143),
            grid_origin = Vector(832, 128, -143),
            bounds = {
                Vector(832, 128, -143),
                Vector(1552, 704, -15),
            },
            color = Color(80, 255, 160, 255),
        },
        {
            id = "construct_lot_4",
            name = "Home Plot 4",
            spawn_pos = Vector(1120, 960, -143),
            grid_origin = Vector(832, 768, -143),
            bounds = {
                Vector(832, 768, -143),
                Vector(1552, 1344, -15),
            },
            color = Color(255, 96, 96, 255),
        },
    }
}

MBT.Config.PlotChunks = {
    { id = "base", gx = 1, gy = 1, w = 12, h = 12, cost = 0 },
    { id = "east_1", gx = 13, gy = 1, w = 6, h = 6, cost = 1250 },
    { id = "east_2", gx = 13, gy = 7, w = 6, h = 6, cost = 2050 },
    { id = "north_1", gx = 1, gy = 13, w = 6, h = 6, cost = 2850 },
    { id = "north_2", gx = 7, gy = 13, w = 6, h = 6, cost = 3650 },
    { id = "center_1", gx = 13, gy = 13, w = 6, h = 6, cost = 4700 },
    { id = "far_east_1", gx = 19, gy = 1, w = 6, h = 6, cost = 5900 },
    { id = "far_east_2", gx = 19, gy = 7, w = 6, h = 6, cost = 7200 },
    { id = "north_3", gx = 1, gy = 19, w = 6, h = 6, cost = 8600 },
    { id = "north_4", gx = 7, gy = 19, w = 6, h = 6, cost = 10100 },
    { id = "center_2", gx = 13, gy = 19, w = 6, h = 6, cost = 11800 },
    { id = "mega_east_1", gx = 25, gy = 1, w = 6, h = 6, cost = 13600 },
    { id = "mega_east_2", gx = 25, gy = 7, w = 6, h = 6, cost = 15600 },
    { id = "mega_mid_1", gx = 19, gy = 13, w = 6, h = 6, cost = 17800 },
    { id = "mega_mid_2", gx = 19, gy = 19, w = 6, h = 6, cost = 20200 },
    { id = "mega_north_1", gx = 1, gy = 25, w = 6, h = 6, cost = 22800 },
    { id = "mega_north_2", gx = 7, gy = 25, w = 6, h = 6, cost = 25600 },
    { id = "mega_center_1", gx = 13, gy = 25, w = 6, h = 6, cost = 28600 },
    { id = "mega_center_2", gx = 19, gy = 25, w = 6, h = 6, cost = 31800 },
    { id = "mega_corner_1", gx = 25, gy = 13, w = 6, h = 6, cost = 35200 },
    { id = "mega_corner_2", gx = 25, gy = 19, w = 6, h = 6, cost = 38800 },
    { id = "mega_corner_3", gx = 25, gy = 25, w = 6, h = 6, cost = 42600 },
}
