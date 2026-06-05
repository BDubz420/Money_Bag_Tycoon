# Money Bag Tycoon

Money Bag Tycoon is a Garry's Mod tycoon gamemode built around plot ownership, production items, crew management, territories, organizations, quests, prestige, and a premium credit economy.

## Install

Place the `moneybagtycoon` folder in your server's `garrysmod/gamemodes` directory, then start the server with:

```cfg
+gamemode moneybagtycoon
```

The gamemode stores player data in Garry's Mod `DATA` under:

```text
moneybagtycoon/<steamid64>.json
```

## Configuration

Primary configuration lives in:

```text
gamemode/core/sh_config.lua
```

Important values:

| Setting | Purpose |
| --- | --- |
| `MBT.Config.CreditPurchaseURL` | Website opened by the credit shop Get Credits buttons. |
| `MBT.Config.AutoBuffSeconds` | Duration granted by auto collect and auto sell purchases. |
| `MBT.Config.AutoBuffCreditCost` | Credit cost for auto collect and auto sell. |
| `MBT.Config.AutoSaveSeconds` | Player save interval. |
| `MBT.Config.ShopByMap` | Shop, trader, cosmetic, and credit vendor map positions. |
| `MBT.Config.LeaderboardsByMap` | 3D leaderboard map positions. |

The current credit purchase URL is:

```text
https://shop.lowkeynetworks.com
```

## Timed Perks And Disconnect Safety

Auto collect, auto sell, and timed credit boosts are saved with their remaining seconds. When a player disconnects, the server restarts, or autosave runs, the remaining time is written to the player save file. When the player returns, the remaining time is restored from that saved value so paid time does not drain while the player is offline.

Current persisted timed fields:

| Field | Purpose |
| --- | --- |
| `autoCollectRemainingSeconds` | Remaining auto collect time. |
| `autoSellRemainingSeconds` | Remaining auto sell time. |
| `activeTimedBoosts` | Remaining time for credit boosts that define `durationSeconds`. |

## Prometheus Integration

The server exposes helpers that Prometheus or another website bridge can call after a completed checkout.

### Grant Credits

```lua
MBT.PrometheusGrantCredits("76561198234962620", 550, "prometheus_hustler_pack")
```

Alias:

```lua
MBT.GrantCreditsBySteamID64("76561198234962620", 550, "prometheus_hustler_pack")
```

### Grant A Bundle

```lua
MBT.PrometheusGrantPurchase("76561198234962620", {
    credits = 550,
    cash = 25000,
    items = {
        cash_crate = 1,
        meth_cooker = 1,
    },
    source = "prometheus_bundle"
})
```

Supported grant keys:

| Key | Type | Notes |
| --- | --- | --- |
| `credits` | number | Adds premium credits. |
| `cash` | number | Adds cash. Online players receive it through the normal cash helper. |
| `items` | table | Item IDs mapped to counts. Valid shop item IDs only. |
| `source` | string | Stored in purchase history for reference. |

The grant functions work for online and offline players. Online players receive a notification, sound, and world popup. Offline players receive the grant directly in their saved data and will see it next time they connect.

### Server Console Command

```cfg
mbt_prometheus_grant_credits <steamid64> <amount> [source]
```

Example:

```cfg
mbt_prometheus_grant_credits 76561198234962620 550 prometheus_hustler_pack
```

### Grant Hook

After a successful grant, the gamemode runs:

```lua
hook.Run("MBT_PurchaseGranted", steamId64, grantTable, playerOrNil)
```

Use this if another server-side addon needs to react to website purchases.

## Premium Currency Rules

Credits are the premium currency. Credits can buy premium boosts and can also be used as an alternative way to purchase normal shop items. XP and levels are progression gates only and should never be used as spendable shop currency.

## Shop Structure

Shopkeeper tabs are intentionally simple:

| Tab | Purpose |
| --- | --- |
| Items | Production and income items sorted by level requirement. |
| Crew | Crew buildings and crew progression items. |

The `All` button cycles the item priority view so production types such as weed, meth, coke, heroin, guns, crypto, and generators can be brought to the top without splitting the shop into too many tabs.

## Admin Utilities

Useful admin commands:

```cfg
mbt_add_cash <amount>
mbt_add_credits <amount>
mbt_set_shop_here
mbt_set_trader_here
mbt_set_cosmetics_here
mbt_set_credit_vendor_here
```

## Save Reliability Notes

The gamemode saves on autosave, important purchases, disconnect, and server shutdown. Timed premium perks should be bought through the existing server actions or Prometheus helpers so the save path can record them correctly.
