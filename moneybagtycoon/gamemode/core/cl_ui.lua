MBT = MBT or {}

local bgFrame = Color(39, 60, 75, 245)
local bgPanel = Color(66, 89, 108, 220)
local bgButton = Color(92, 113, 130)
local bgButtonAlt = Color(96, 138, 100)
local bgButtonBad = Color(126, 78, 78)
local gold = Color(255, 226, 152)

local function sendAction(name, writer)
    net.Start("mbt_action")
    net.WriteString(name)
    if writer then
        writer()
    end
    net.SendToServer()
end

local function closeWindow(name)
    if IsValid(MBT[name]) then
        MBT[name]:Remove()
        MBT[name] = nil
    end
end

local function formatCash(amount)
    return "$" .. MBT.FormatNumber(amount)
end

local function getHotbarEntry(slot)
    return MBT.GetHotbarEntry(MBT.ClientState, slot)
end

local function hotbarItemId(slot)
    return MBT.GetHotbarItemId(MBT.ClientState, slot)
end

local function hotbarResourceId(slot)
    return MBT.GetHotbarResourceId(MBT.ClientState, slot)
end

local function hotbarCount(slot)
    return MBT.GetHotbarStackCount(MBT.ClientState, slot)
end

local function selectedHotbarName(slot)
    if slot == 1 then
        return "Wrench"
    elseif slot == 2 then
        return "Hands"
    elseif slot == 3 then
        return "Crew"
    end

    local item = MBT.Progression.GetItem(hotbarItemId(slot))
    if item then
        return item.name
    end

    local res = MBT.Progression.GetResource(hotbarResourceId(slot))
    return res and res.name or "Empty"
end

local function getVisibleHotbarSlots()
    local slots = { 1, 2, 3 }
    for slot = 4, MBT.Config.InventoryHotbarSlots do
        if getHotbarEntry(slot) then
            slots[#slots + 1] = slot
        end
    end
    return slots
end

local function itemIsAssignedToHotbar(itemId)
    for slot = 4, MBT.Config.InventoryHotbarSlots do
        if hotbarItemId(slot) == itemId then
            return true
        end
    end

    return false
end

local function setupModelPanel(panel, model, camScale, lookAtOffset)
    panel:SetModel(model or "models/props_junk/wood_crate001a.mdl")
    panel:SetFOV(32)
    local ent = panel.Entity
    if IsValid(ent) then
        local mins, maxs = ent:GetRenderBounds()
        local center = (mins + maxs) * 0.5
        local radius = math.max(maxs.x - mins.x, maxs.y - mins.y, maxs.z - mins.z, 32)
        local scale = camScale or 1
        panel:SetCamPos(center + Vector(radius * 0.72 * scale, radius * 0.72 * scale, radius * 0.42 * scale))
        panel:SetLookAt(center + Vector(0, 0, lookAtOffset or 0))
    else
        panel:SetCamPos(Vector(64, 64, 44) * (camScale or 1))
        panel:SetLookAt(Vector(0, 0, 8 + (lookAtOffset or 0)))
    end
    panel.LayoutEntity = function() end
end

local function updateHotbarButtonVisual(btn, slot)
    if not IsValid(btn) then
        return
    end

    local item = nil
    local res = nil
    if slot == 1 then
        item = { model = "models/props_c17/tools_wrench01a.mdl" }
    elseif slot == 2 then
        item = { model = "models/weapons/c_arms_citizen.mdl" }
    elseif slot == 3 then
        item = { model = "models/Humans/Group03/male_04.mdl" }
    else
        item = MBT.Progression.GetItem(hotbarItemId(slot))
        res = MBT.Progression.GetResource(hotbarResourceId(slot))
    end

    if not item and not res then
        if IsValid(btn.Model) then
            btn.Model:SetVisible(false)
        end
        return
    end

    if not IsValid(btn.Model) then
        btn.Model = vgui.Create("DModelPanel", btn)
        btn.Model:SetPos(12, 18)
        btn.Model:SetSize(64, 40)
        btn.Model:SetMouseInputEnabled(false)
    end

    setupModelPanel(btn.Model, item and item.model or res.model, slot <= 3 and 1.25 or 1)
    if slot == 1 then
        btn.Model:SetFOV(42)
        btn.Model:SetCamPos(Vector(30, 42, 24))
        btn.Model:SetLookAt(Vector(0, 0, 2))
    end
    btn.Model:SetVisible(true)
end

local function paintTextButton(self, w, h, label, color)
    draw.RoundedBox(8, 0, 0, w, h, color or bgButton)
    draw.SimpleText(label, "MBT_Small", w * 0.5, h * 0.5, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
end

local function createCardButton(parent, x, y, w, h)
    local btn = vgui.Create("DButton", parent)
    btn:SetText("")
    btn:SetPos(x, y)
    btn:SetSize(w, h)
    btn.Paint = function(_, pw, ph)
        draw.RoundedBox(10, 0, 0, pw, ph, bgPanel)
    end
    return btn
end

function MBT.OpenShopWindow()
    closeWindow("ShopWindow")

    local frame = vgui.Create("DFrame")
    frame:SetSize(880, 700)
    frame:Center()
    frame:SetTitle("")
    frame:ShowCloseButton(false)
    frame:MakePopup()
    frame.Paint = function(_, w, h)
        draw.RoundedBox(10, 0, 0, w, h, bgFrame)
        draw.SimpleText("Shopkeeper", "MBT_Title", 18, 12, gold, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
        draw.SimpleText("Buy new machines, trays, and upgrades for your plot.", "MBT_Small", 18, 46, color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
    end

    local close = vgui.Create("DButton", frame)
    close:SetText("")
    close:SetSize(80, 28)
    close:SetPos(782, 12)
    close.Paint = function(self, w, h)
        paintTextButton(self, w, h, "Close")
    end
    close.DoClick = function()
        frame:Remove()
    end

    local sellMode = vgui.Create("DButton", frame)
    sellMode:SetText("")
    sellMode:SetSize(190, 30)
    sellMode:SetPos(18, 80)
    sellMode.Paint = function(self, w, h)
        paintTextButton(self, w, h, "Sell Inventory Items")
    end
    sellMode.DoClick = function()
        closeWindow("ShopWindow")
        MBT.OpenTraderWindow(true)
    end

    local refreshStock = vgui.Create("DButton", frame)
    refreshStock:SetText("")
    refreshStock:SetSize(140, 30)
    refreshStock:SetPos(220, 80)
    refreshStock.Paint = function(self, w, h)
        paintTextButton(self, w, h, "Refresh Stock")
    end
    refreshStock.DoClick = function()
        sendAction("refresh_shop_stock")
    end

    local refreshPanel = vgui.Create("DPanel", frame)
    refreshPanel:SetPos(372, 80)
    refreshPanel:SetSize(200, 30)
    refreshPanel.Paint = function(_, w, h)
        draw.RoundedBox(8, 0, 0, w, h, Color(60, 82, 101, 220))
        local remaining = math.max(0, (MBT.ClientState.shopRefreshAt or 0) - os.time())
        draw.SimpleText("Restock In " .. remaining .. "s", "MBT_Small", w * 0.5, h * 0.5, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end

    local builders = vgui.Create("DButton", frame)
    builders:SetText("")
    builders:SetSize(270, 30)
    builders:SetPos(592, 80)
    builders.Paint = function(self, w, h)
        local count = tonumber(MBT.ClientState.builderCount) or 1
        local cost = tonumber(MBT.ClientState.builderUpgradeCost) or 0
        paintTextButton(self, w, h, "Builders: " .. count .. " | +1 for " .. cost .. " Cr", Color(96, 96, 148))
    end
    builders.DoClick = function()
        sendAction("upgrade_builders")
    end

    frame.SelectedShopTab = "items"
    frame.SelectedShopSubcategory = "All"
    MBT.ShopTypePriority = MBT.ShopTypePriority or "all"
    frame.TabButtons = {}
    frame.SubButtons = {}

    local rebuildSubcategoryButtons

    local function applyShopTab(tabId)
        frame.SelectedShopTab = tabId
        frame.SelectedShopSubcategory = "All"
        rebuildSubcategoryButtons()
        if frame.RefreshFromState then
            frame:RefreshFromState()
        end
    end

    local tabX = 18
    for _, tab in ipairs(MBT.Progression.ShopTabs or {}) do
        local btn = vgui.Create("DButton", frame)
        btn:SetText("")
        btn:SetSize(130, 30)
        btn:SetPos(tabX, 120)
        btn.Paint = function(self, w, h)
            paintTextButton(self, w, h, tab.name, frame.SelectedShopTab == tab.id and bgButtonAlt or bgButton)
        end
        btn.DoClick = function()
            applyShopTab(tab.id)
        end
        frame.TabButtons[tab.id] = btn
        tabX = tabX + 138
    end

    local scroll = vgui.Create("DScrollPanel", frame)
    scroll:SetPos(18, 190)
    scroll:SetSize(844, 492)

    local layout = vgui.Create("DIconLayout", scroll)
    layout:Dock(FILL)
    layout:SetSpaceX(10)
    layout:SetSpaceY(10)

    rebuildSubcategoryButtons = function()
        for _, btn in pairs(frame.SubButtons or {}) do
            if IsValid(btn) then
                btn:Remove()
            end
        end
        frame.SubButtons = {}

        local subcategories = { "All" }
        for _, tab in ipairs(MBT.Progression.ShopTabs or {}) do
            if tab.id == frame.SelectedShopTab then
                subcategories = tab.subcategories or subcategories
                break
            end
        end

        local shopTabCount = #(MBT.Progression.ShopTabs or {})
        local x = 18 + (shopTabCount * 138)
        for _, sub in ipairs(subcategories) do
            local btn = vgui.Create("DButton", frame)
            btn:SetText("")
            btn:SetSize(120, 30)
            btn:SetPos(x, 120)
            btn.Paint = function(self, w, h)
                paintTextButton(self, w, h, (frame.SelectedShopTab == "items" and sub == "All" and MBT.ShopTypePriority ~= "all") and ("All: " .. string.upper(string.sub(MBT.ShopTypePriority, 1, 1)) .. string.sub(MBT.ShopTypePriority, 2)) or sub, frame.SelectedShopSubcategory == sub and Color(96, 96, 148) or Color(70, 90, 106))
            end
            btn.DoClick = function()
                if frame.SelectedShopTab == "items" and sub == "All" then
                    local cycle = { "all", "weed", "meth", "coke", "heroin", "guns", "crypto", "generator" }
                    local current = table.KeyFromValue(cycle, MBT.ShopTypePriority or "all") or 1
                    MBT.ShopTypePriority = cycle[(current % #cycle) + 1]
                    frame:Remove()
                    MBT.OpenShopWindow()
                    return
                end
                frame.SelectedShopSubcategory = sub
                if frame.RefreshFromState then
                    frame:RefreshFromState()
                end
            end
            frame.SubButtons[#frame.SubButtons + 1] = btn
            x = x + 128
        end
    end

    frame.Cards = {}

    local shopOrder = MBT.Progression.GetSortedItemOrder()
    if (MBT.ShopTypePriority or "all") ~= "all" then
        local priority = MBT.ShopTypePriority
        table.sort(shopOrder, function(a, b)
            local itemA = MBT.Progression.GetItem(a) or {}
            local itemB = MBT.Progression.GetItem(b) or {}
            local aPriority = itemA.category == priority
            local bPriority = itemB.category == priority
            if aPriority ~= bPriority then return aPriority end
            if itemA.level == itemB.level then return (itemA.shopCost or 0) < (itemB.shopCost or 0) end
            return (itemA.level or 1) < (itemB.level or 1)
        end)
    end

    for _, itemId in ipairs(shopOrder) do
        local currentItemId = itemId
        local item = MBT.Progression.GetItem(currentItemId)
        local card = createCardButton(layout, 0, 0, 816, 184)
        layout:Add(card)
        card.ItemId = currentItemId
        card:SetTooltip(item.name)

        local model = vgui.Create("DModelPanel", card)
        model:SetPos(12, 12)
        model:SetSize(136, 136)
        setupModelPanel(model, item.model)

        card.Title = vgui.Create("DLabel", card)
        card.Title:SetPos(160, 14)
        card.Title:SetSize(300, 24)
        card.Title:SetFont("MBT_Text")
        card.Title:SetTextColor(color_white)

        card.Info = vgui.Create("DLabel", card)
        card.Info:SetPos(160, 46)
        card.Info:SetSize(360, 92)
        card.Info:SetFont("MBT_Small")
        card.Info:SetTextColor(Color(220, 230, 235))
        card.Info:SetWrap(true)

        card.PriceLabel = vgui.Create("DLabel", card)
        card.PriceLabel:SetPos(676, 96)
        card.PriceLabel:SetSize(120, 24)
        card.PriceLabel:SetFont("MBT_Text")
        card.PriceLabel:SetTextColor(bgButtonAlt)
        card.PriceLabel:SetContentAlignment(5)

        card.CreditPriceLabel = vgui.Create("DLabel", card)
        card.CreditPriceLabel:SetPos(548, 96)
        card.CreditPriceLabel:SetSize(120, 24)
        card.CreditPriceLabel:SetFont("MBT_Text")
        card.CreditPriceLabel:SetTextColor(Color(178, 196, 255))
        card.CreditPriceLabel:SetContentAlignment(5)

        card.StateLabel = vgui.Create("DLabel", card)
        card.StateLabel:SetPos(160, 150)
        card.StateLabel:SetSize(280, 20)
        card.StateLabel:SetFont("MBT_Small")

        card.CreditBuy = vgui.Create("DButton", card)
        card.CreditBuy:SetText("")
        card.CreditBuy:SetSize(120, 40)
        card.CreditBuy:SetPos(548, 130)
        card.CreditBuy.DoClick = function()
            sendAction("buy_item_credits", function()
                net.WriteString(currentItemId)
            end)
        end
        card.CreditBuy.Paint = function(self, w, h)
            local stock = tonumber((MBT.ClientState.shopStock or {})[currentItemId]) or 0
            local unlocked = select(1, MBT.Progression.IsItemUnlocked(MBT.ClientState.level or 1, 0, currentItemId))
            local item = MBT.Progression.GetItem(currentItemId)
            local canAfford = (tonumber(MBT.ClientState.credits) or 0) >= (MBT.Progression.GetItemCreditCost(currentItemId) or 0)
            local color = (stock > 0 and unlocked and canAfford) and Color(96, 96, 148) or Color(92, 92, 92)
            draw.RoundedBox(8, 0, 0, w, h, color)
            draw.SimpleText((stock > 0 and unlocked and canAfford) and "Buy" or (stock <= 0 and "Out" or (not unlocked and "Locked" or "No Cr")), "MBT_Small", w * 0.5, h * 0.5, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        end

        card.Buy = vgui.Create("DButton", card)
        card.Buy:SetText("")
        card.Buy:SetSize(120, 40)
        card.Buy:SetPos(676, 130)
        card.Buy.DoClick = function()
            sendAction("buy_item", function()
                net.WriteString(currentItemId)
            end)
        end
        card.Buy.Paint = function(self, w, h)
            local stock = tonumber((MBT.ClientState.shopStock or {})[currentItemId]) or 0
            local unlocked = select(1, MBT.Progression.IsItemUnlocked(MBT.ClientState.level or 1, 0, currentItemId))
            local item = MBT.Progression.GetItem(currentItemId)
            local canAfford = item and ((tonumber(MBT.ClientState.cash) or 0) >= (tonumber(item.shopCost) or 0))
            local color = (stock > 0 and unlocked and canAfford) and bgButtonAlt or Color(92, 92, 92)
            draw.RoundedBox(8, 0, 0, w, h, color)
            draw.SimpleText((stock > 0 and unlocked and canAfford) and "Buy" or (stock <= 0 and "Out" or (not unlocked and "Locked" or "No Cash")), "MBT_Small", w * 0.5, h * 0.5, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        end

        frame.Cards[currentItemId] = card
    end

    function frame:RefreshFromState()
        local st = MBT.ClientState
        for itemId, card in pairs(self.Cards or {}) do
            local item = MBT.Progression.GetItem(itemId)
            local stock = tonumber((st.shopStock or {})[itemId]) or 0
            local unlocked, reason = MBT.Progression.IsItemUnlocked(st.level or 1, 0, itemId)
            local show = item.shopCategory == self.SelectedShopTab and (self.SelectedShopSubcategory == "All" or item.shopSubcategory == self.SelectedShopSubcategory)
            card:SetVisible(show)
            if not show then
                continue
            end

            local width, height = MBT.GetFootprintSize(item, 0)
            local yieldType = item.yieldType == "cash" and "Cash" or ((MBT.Progression.GetResource(item.yieldType) or {}).name or item.yieldType)
            local outputLine = item.decorative and "Decoration only" or ("Makes " .. item.yieldAmount .. " " .. yieldType .. " every " .. item.growthSeconds .. "s")

            card.Title:SetText(item.name)
            card.Info:SetText(table.concat({
                (item.shopSubcategory or "General") .. " | " .. width .. "x" .. height .. " footprint",
                "Level " .. item.level,
                "Build " .. MBT.FormatNumber(MBT.Progression.GetBuildSeconds and MBT.Progression.GetBuildSeconds(item) or item.buildSeconds or math.ceil((item.level or 1) * 8)) .. "s",
                outputLine,
            }, "\n"))
            card.PriceLabel:SetText("Cash " .. formatCash(item.shopCost))
            card.CreditPriceLabel:SetText(MBT.Progression.GetItemCreditCost(itemId) .. " Cr")

            if stock <= 0 then
                card.StateLabel:SetText("OUT OF STOCK")
                card.StateLabel:SetTextColor(Color(255, 120, 120))
            elseif not unlocked then
                card.StateLabel:SetText(reason or "Locked")
                card.StateLabel:SetTextColor(Color(255, 160, 160))
            else
                card.StateLabel:SetText("Stock: " .. MBT.FormatNumber(stock))
                card.StateLabel:SetTextColor(gold)
            end

            local canAffordCash = (tonumber(st.cash) or 0) >= (tonumber(item.shopCost) or 0)
            local canAffordCredits = (tonumber(st.credits) or 0) >= (MBT.Progression.GetItemCreditCost(itemId) or 0)
            card.Buy:SetEnabled(unlocked and stock > 0 and canAffordCash)
            card.CreditBuy:SetEnabled(unlocked and stock > 0 and canAffordCredits)
        end
        layout:InvalidateLayout(true)
    end

    frame.Think = function(self)
        self:RefreshFromState()
    end

    rebuildSubcategoryButtons()
    frame:RefreshFromState()
    MBT.ShopWindow = frame
end

function MBT.OpenTraderWindow(fromShop)
    closeWindow("TraderWindow")

    local frame = vgui.Create("DFrame")
    frame:SetSize(820, 610)
    frame:Center()
    frame:SetTitle("")
    frame:ShowCloseButton(false)
    frame:MakePopup()
    frame.FromShop = fromShop
    frame.Paint = function(_, w, h)
        draw.RoundedBox(10, 0, 0, w, h, bgFrame)
        draw.SimpleText("Trader", "MBT_Title", 18, 12, gold, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
        draw.SimpleText("Sell products for full value and bought items back for a partial refund.", "MBT_Small", 18, 46, color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
    end

    local close = vgui.Create("DButton", frame)
    close:SetText("")
    close:SetSize(120, 30)
    close:SetPos(682, 12)
    close.Paint = function(self, w, h)
        paintTextButton(self, w, h, fromShop and "Back To Shop" or "Close")
    end
    close.DoClick = function()
        frame:Remove()
        if fromShop then
            MBT.OpenShopWindow()
        end
    end

    frame.SellAll = vgui.Create("DButton", frame)
    frame.SellAll:SetText("")
    frame.SellAll:SetSize(300, 38)
    frame.SellAll:SetPos(18, 80)
    frame.SellAll.Paint = function(self, w, h)
        paintTextButton(self, w, h, self.Label or "Sell All Products", bgButtonAlt)
    end
    frame.SellAll.DoClick = function()
        sendAction("sell_all")
    end

    local scroll = vgui.Create("DScrollPanel", frame)
    scroll:SetPos(18, 132)
    scroll:SetSize(784, 460)

    local layout = vgui.Create("DIconLayout", scroll)
    layout:Dock(FILL)
    layout:SetSpaceX(10)
    layout:SetSpaceY(10)

    function frame:RefreshFromState(force)
        local signature = util.TableToJSON({
            resources = MBT.ClientState.resources or {},
            hotbar = MBT.ClientState.hotbar or {},
        }) or ""
        if not force and self.LastSignature == signature then
            local totalProductValue = 0
            for resourceId, amount in SortedPairs(MBT.ClientState.resources or {}) do
                local res = MBT.Progression.GetResource(resourceId)
                local count = tonumber(amount) or 0
                if res and count > 0 then
                    totalProductValue = totalProductValue + (res.sellPrice * count)
                end
            end
            self.SellAll.Label = "Sell All Products (" .. formatCash(totalProductValue) .. ")"
            return
        end
        self.LastSignature = signature

        layout:Clear()

        local totalProductValue = 0
        for resourceId, amount in SortedPairs(MBT.ClientState.resources or {}) do
            local res = MBT.Progression.GetResource(resourceId)
            local count = tonumber(amount) or 0
            if res and count > 0 then
                totalProductValue = totalProductValue + (res.sellPrice * count)
            end
        end

        self.SellAll.Label = "Sell All Products (" .. formatCash(totalProductValue) .. ")"

        for resourceId, amount in SortedPairs(MBT.ClientState.resources or {}) do
            local res = MBT.Progression.GetResource(resourceId)
            local count = tonumber(amount) or 0
            if res and count > 0 then
                local currentResourceId = resourceId
                if (res.sellPrice or 0) <= 0 then
                    continue
                end

                local payout = res.sellPrice * count
                local card = createCardButton(layout, 0, 0, 232, 126)
                layout:Add(card)
                card:SetTooltip(res.name .. " x" .. MBT.FormatNumber(count))

                local model = vgui.Create("DModelPanel", card)
                model:SetPos(8, 10)
                model:SetSize(84, 96)
                setupModelPanel(model, res.model)

                local btn = vgui.Create("DButton", card)
                btn:SetText("")
                btn:SetSize(70, 30)
                btn:SetPos(154, 86)
                btn.Paint = function(self, w, h)
                    paintTextButton(self, w, h, "Sell", bgButtonAlt)
                end
                btn.DoClick = function()
                    sendAction("sell_resource", function()
                        net.WriteString(currentResourceId)
                    end)
                end

                card.Paint = function(_, w, h)
                    draw.RoundedBox(10, 0, 0, w, h, bgPanel)
                    draw.SimpleText(res.name, "MBT_Text", 100, 10, color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
                    draw.SimpleText("x" .. MBT.FormatNumber(count), "MBT_Text", 100, 34, res.color or color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
                    draw.SimpleText(formatCash(payout), "MBT_Small", 100, 62, gold, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
                end
            end
        end

        for slot = 2, MBT.Config.InventoryHotbarSlots do
            local entry = getHotbarEntry(slot)
            if entry and entry.count > 0 then
                local currentItemId = entry.itemId
                local item = MBT.Progression.GetItem(currentItemId)
                if item then
                    local payout = math.floor((item.shopCost or 0) * 0.6) * entry.count
                    local card = createCardButton(layout, 0, 0, 232, 126)
                    layout:Add(card)
                    card:SetTooltip(item.name .. " x" .. MBT.FormatNumber(entry.count))

                    local model = vgui.Create("DModelPanel", card)
                    model:SetPos(8, 10)
                    model:SetSize(84, 96)
                    setupModelPanel(model, item.model)

                    local btn = vgui.Create("DButton", card)
                    btn:SetText("")
                    btn:SetSize(70, 30)
                    btn:SetPos(154, 86)
                    btn.Paint = function(self, w, h)
                        paintTextButton(self, w, h, "Sell", bgButtonBad)
                    end
                    btn.DoClick = function()
                        sendAction("sell_backpack_item", function()
                            net.WriteString(currentItemId)
                        end)
                    end

                    card.Paint = function(_, w, h)
                        draw.RoundedBox(10, 0, 0, w, h, bgPanel)
                        draw.SimpleText(item.name, "MBT_Text", 100, 10, color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
                        draw.SimpleText("x" .. MBT.FormatNumber(entry.count), "MBT_Text", 100, 34, color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
                        draw.SimpleText("Sell Back: " .. formatCash(payout), "MBT_Small", 100, 62, gold, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
                    end
                end
            end
        end
    end

    frame:RefreshFromState(true)
    MBT.TraderWindow = frame
end

local function buildInventoryWindow()
    closeWindow("InventoryWindow")

    local frame = vgui.Create("DFrame")
    frame:SetSize(820, 520)
    frame:Center()
    frame:SetTitle("")
    frame:ShowCloseButton(false)
    frame:MakePopup()
    frame.Paint = function(_, w, h)
        draw.RoundedBox(10, 0, 0, w, h, bgFrame)
        draw.SimpleText("Backpack", "MBT_Title", 18, 12, gold, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
        draw.SimpleText("Click a stack to move the whole stack into a hotbar slot.", "MBT_Small", 18, 46, color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
    end

    local close = vgui.Create("DButton", frame)
    close:SetText("")
    close:SetSize(80, 28)
    close:SetPos(722, 12)
    close.Paint = function(self, w, h)
        paintTextButton(self, w, h, "Close")
    end
    close.DoClick = function()
        frame:Remove()
    end

    local scroll = vgui.Create("DScrollPanel", frame)
    scroll:SetPos(18, 86)
    scroll:SetSize(784, 416)

    local layout = vgui.Create("DIconLayout", scroll)
    layout:Dock(FILL)
    layout:SetSpaceX(10)
    layout:SetSpaceY(10)

    function frame:RefreshFromState(force)
        local signature = util.TableToJSON({
            backpack = MBT.ClientState.backpack or {},
            hotbar = MBT.ClientState.hotbar or {},
            resources = MBT.ClientState.resources or {},
        }) or ""
        if not force and self.LastSignature == signature then
            return
        end
        self.LastSignature = signature

        layout:Clear()

        for itemId, count in SortedPairs(MBT.ClientState.backpack or {}) do
            local currentItemId = itemId
            local item = MBT.Progression.GetItem(currentItemId)
            local amount = tonumber(count) or 0
            if item and amount > 0 and not itemIsAssignedToHotbar(currentItemId) then
                local card = createCardButton(layout, 0, 0, 232, 110)
                layout:Add(card)
                card:SetTooltip(item.name .. " x" .. MBT.FormatNumber(amount))

                local model = vgui.Create("DModelPanel", card)
                model:SetPos(8, 8)
                model:SetSize(84, 94)
                setupModelPanel(model, item.model)

                local move = vgui.Create("DButton", card)
                move:SetText("")
                move:SetSize(74, 30)
                move:SetPos(150, 72)
                move.Paint = function(self, w, h)
                    paintTextButton(self, w, h, "Hotbar")
                end
                move.DoClick = function()
                    sendAction("backpack_to_hotbar", function()
                        net.WriteString(currentItemId)
                    end)
                end

                card.Paint = function(_, w, h)
                    draw.RoundedBox(10, 0, 0, w, h, bgPanel)
                    draw.SimpleText(item.name, "MBT_Text", 100, 12, color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
                    draw.SimpleText("x" .. MBT.FormatNumber(amount), "MBT_Text", 100, 40, gold, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
                end
            end
        end

        for resourceId, count in SortedPairs(MBT.ClientState.resources or {}) do
            local currentResourceId = resourceId
            local res = MBT.Progression.GetResource(currentResourceId)
            local amount = tonumber(count) or 0
            if res and amount > 0 then
                local card = createCardButton(layout, 0, 0, 232, 110)
                layout:Add(card)
                card:SetTooltip(res.name .. " x" .. MBT.FormatNumber(amount))

                local model = vgui.Create("DModelPanel", card)
                model:SetPos(8, 8)
                model:SetSize(84, 94)
                setupModelPanel(model, res.model)

                local move = vgui.Create("DButton", card)
                move:SetText("")
                move:SetSize(74, 30)
                move:SetPos(150, 72)
                move.Paint = function(self, w, h)
                    paintTextButton(self, w, h, "Hotbar")
                end
                move.DoClick = function()
                    sendAction("resource_to_hotbar", function()
                        net.WriteString(currentResourceId)
                    end)
                end

                card.Paint = function(_, w, h)
                    draw.RoundedBox(10, 0, 0, w, h, bgPanel)
                    draw.SimpleText(res.name, "MBT_Text", 100, 12, color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
                    draw.SimpleText("x" .. MBT.FormatNumber(amount), "MBT_Text", 100, 40, res.color or gold, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
                end
            end
        end
    end

    frame:RefreshFromState(true)
    MBT.InventoryWindow = frame
end

local function buildQuestWindow()
    closeWindow("QuestWindow")

    local frame = vgui.Create("DFrame")
    frame:SetSize(520, 420)
    frame:Center()
    frame:SetTitle("")
    frame:ShowCloseButton(false)
    frame:MakePopup()
    frame.Paint = function(_, w, h)
        draw.RoundedBox(10, 0, 0, w, h, bgFrame)
        draw.SimpleText("Quest Board", "MBT_Title", 18, 12, gold, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
        draw.SimpleText("Refresh costs 1 credit.", "MBT_Small", 18, 366, gold, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
    end
    frame.Scroll = vgui.Create("DScrollPanel", frame)
    frame.Scroll:SetPos(18, 56)
    frame.Scroll:SetSize(484, 312)

    frame.List = vgui.Create("DIconLayout", frame.Scroll)
    frame.List:Dock(FILL)
    frame.List:SetSpaceY(10)

    local refresh = vgui.Create("DButton", frame)
    refresh:SetText("")
    refresh:SetSize(110, 32)
    refresh:SetPos(24, 382)
    refresh.Paint = function(self, w, h)
        paintTextButton(self, w, h, "Refresh")
    end
    refresh.DoClick = function()
        sendAction("refresh_quest")
    end

    local close = vgui.Create("DButton", frame)
    close:SetText("")
    close:SetSize(110, 32)
    close:SetPos(386, 382)
    close.Paint = function(self, w, h)
        paintTextButton(self, w, h, "Close")
    end
    close.DoClick = function()
        frame:Remove()
    end

    function frame:RefreshFromState()
        self.List:Clear()
        for index, questEntry in ipairs(MBT.ClientState.quests or {}) do
            local quest = questEntry.template or {}
            local card = createCardButton(self.List, 0, 0, 468, 92)
            self.List:Add(card)
            local target = quest.targetCount or quest.targetMoney or 1
            local progress = questEntry.progress or 0

            local claim = vgui.Create("DButton", card)
            claim:SetText("")
            claim:SetSize(86, 32)
            claim:SetPos(370, 50)
            claim.Paint = function(self, w, h)
                paintTextButton(self, w, h, questEntry.claimable and "Claim" or "Active", questEntry.claimable and bgButtonBad or bgButton)
            end
            claim:SetEnabled(questEntry.claimable)
            claim.DoClick = function()
                sendAction("claim_quest", function()
                    net.WriteUInt(index, 4)
                end)
            end

            card.Paint = function(_, w, h)
                draw.RoundedBox(10, 0, 0, w, h, bgPanel)
                draw.SimpleText(quest.title or "Quest", "MBT_Text", 16, 10, color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
                draw.SimpleText(quest.description or "", "MBT_Small", 16, 34, color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
                draw.RoundedBox(6, 16, 62, 330, 16, Color(38, 52, 63))
                draw.RoundedBox(6, 16, 62, math.floor(330 * math.Clamp(progress / math.max(target, 1), 0, 1)), 16, Color(104, 182, 118))
                draw.SimpleText(MBT.FormatNumber(progress) .. " / " .. MBT.FormatNumber(target), "MBT_Small", 181, 70, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
            end
        end
    end

    frame:RefreshFromState()

    MBT.QuestWindow = frame
end

function MBT.OpenOfflinePopup()
    if not MBT.PendingOfflineRewards or table.Count(MBT.PendingOfflineRewards) == 0 then
        return
    end

    closeWindow("OfflineWindow")

    local frame = vgui.Create("DFrame")
    frame:SetSize(540, 360)
    frame:Center()
    frame:SetTitle("")
    frame:ShowCloseButton(false)
    frame:MakePopup()
    frame.Paint = function(_, w, h)
        draw.RoundedBox(12, 0, 0, w, h, bgFrame)
        draw.SimpleText("Your plot worked offline!", "MBT_Title", 18, 16, gold, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
        draw.SimpleText("Claim the goods your placed items made while you were away.", "MBT_Small", 18, 48, color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
    end

    local scroll = vgui.Create("DScrollPanel", frame)
    scroll:SetPos(18, 88)
    scroll:SetSize(504, 190)

    local layout = vgui.Create("DIconLayout", scroll)
    layout:Dock(FILL)
    layout:SetSpaceY(8)

    local total = 0
    for resourceId, amount in pairs(MBT.PendingOfflineRewards) do
        local res = MBT.Progression.GetResource(resourceId)
        total = total + amount
        local panel = vgui.Create("DPanel", layout)
        panel:SetSize(504, 74)
        layout:Add(panel)
        panel.Paint = function(_, w, h)
            draw.RoundedBox(8, 0, 0, w, h, bgPanel)
            draw.SimpleText(res.name, "MBT_Text", 86, 14, color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
            draw.SimpleText("x" .. MBT.FormatNumber(amount), "MBT_Title", 86, 34, res.color or color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
        end

        local mdl = vgui.Create("DModelPanel", panel)
        mdl:SetPos(8, 6)
        mdl:SetSize(64, 64)
        setupModelPanel(mdl, res.model)
    end

    local buttonY = 292

    local claim = vgui.Create("DButton", frame)
    claim:SetText("")
    claim:SetSize(188, 52)
    claim:SetPos(334, buttonY)
    claim.Paint = function(_, w, h)
        draw.RoundedBox(8, 0, 0, w, h, bgButtonAlt)
        draw.SimpleText("Claim!", "MBT_Text", w * 0.5, 10, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
        draw.SimpleText("x" .. MBT.FormatNumber(total), "MBT_Small", w * 0.5, 30, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
    end
    claim.DoClick = function()
        sendAction("claim_offline", function()
            net.WriteBool(false)
        end)
        MBT.PendingOfflineRewards = nil
        frame:Remove()
    end

    local double = vgui.Create("DButton", frame)
    double:SetText("")
    double:SetSize(188, 52)
    double:SetPos(18, buttonY)
    double.Paint = function(_, w, h)
        draw.RoundedBox(8, 0, 0, w, h, bgButton)
        draw.SimpleText("Double Claim", "MBT_Small", w * 0.5, 10, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
        draw.SimpleText("(5 Credits)", "MBT_Small", w * 0.5, 29, gold, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
    end
    double.DoClick = function()
        if (MBT.ClientState.credits or 0) < 5 then
            return
        end

        sendAction("claim_offline", function()
            net.WriteBool(true)
        end)
        MBT.PendingOfflineRewards = nil
        frame:Remove()
    end

    MBT.OfflineWindow = frame
end

function MBT.OpenCosmeticsWindow()
    closeWindow("CosmeticsWindow")

    local frame = vgui.Create("DFrame")
    frame:SetSize(960, 660)
    frame:Center()
    frame:SetTitle("")
    frame:ShowCloseButton(false)
    frame:MakePopup()
    frame.Cart = {}
    frame.Paint = function(_, w, h)
        draw.RoundedBox(10, 0, 0, w, h, bgFrame)
        draw.SimpleText("Cosmetics Boutique", "MBT_Title", 18, 12, gold, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
        draw.SimpleText("Buy expensive looks with cash or premium sets with credits.", "MBT_Small", 18, 46, color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
    end

    local close = vgui.Create("DButton", frame)
    close:SetText("")
    close:SetSize(80, 28)
    close:SetPos(862, 12)
    close.Paint = function(self, w, h)
        paintTextButton(self, w, h, "Close")
    end
    close.DoClick = function()
        frame:Remove()
    end

    local scroll = vgui.Create("DScrollPanel", frame)
    scroll:SetPos(18, 82)
    scroll:SetSize(628, 560)

    local layout = vgui.Create("DIconLayout", scroll)
    layout:Dock(FILL)
    layout:SetSpaceX(10)
    layout:SetSpaceY(10)

    frame.CartPanel = vgui.Create("DPanel", frame)
    frame.CartPanel:SetPos(662, 82)
    frame.CartPanel:SetSize(280, 560)

    function frame:RefreshCart()
        self.CartPanel.Paint = function(panel, w, h)
            draw.RoundedBox(10, 0, 0, w, h, bgPanel)
            draw.SimpleText("Cart", "MBT_Text", 14, 12, color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
            local totalCash = 0
            local totalCredits = 0
            local mouseX, mouseY = panel:CursorPos()
            local y = 46
            for _, cosmeticId in ipairs(self.Cart) do
                local cosmetic = MBT.Progression.GetCosmetic(cosmeticId)
                if cosmetic then
                    local priceColor = (cosmetic.creditCost or 0) > 0 and Color(178, 196, 255) or gold
                    local hoveringRemove = mouseX >= (w - 52) and mouseX <= (w - 18) and mouseY >= (y - 2) and mouseY <= (y + 22)
                    draw.SimpleText(cosmetic.name, "MBT_Small", 14, y, color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
                    draw.SimpleText((cosmetic.cashCost and cosmetic.cashCost > 0 and formatCash(cosmetic.cashCost) or (cosmetic.creditCost .. " Cr")), "MBT_Small", w - 62, y, priceColor, TEXT_ALIGN_RIGHT, TEXT_ALIGN_TOP)
                    draw.RoundedBox(4, w - 52, y - 2, 34, 22, hoveringRemove and Color(170, 42, 48, 245) or Color(96, 42, 48, 210))
                    draw.SimpleText("X", "MBT_Small", w - 35, y + 9, hoveringRemove and color_white or Color(255, 150, 150), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
                    totalCash = totalCash + (cosmetic.cashCost or 0)
                    totalCredits = totalCredits + (cosmetic.creditCost or 0)
                    y = y + 28
                end
            end

            draw.SimpleText("Cash Total: " .. formatCash(totalCash), "MBT_Small", 14, h - 124, color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
            draw.SimpleText("Credit Total: " .. MBT.FormatNumber(totalCredits), "MBT_Small", 14, h - 100, color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
        end
    end

    local buy = vgui.Create("DButton", frame.CartPanel)
    buy:SetText("")
    buy:SetSize(252, 42)
    buy:SetPos(14, 504)
    buy.Paint = function(self, w, h)
        paintTextButton(self, w, h, "Buy Cart", bgButtonAlt)
    end

    frame.CartPanel.OnMousePressed = function(_, mouseCode)
        if mouseCode ~= MOUSE_LEFT then return end
        local x, y = frame.CartPanel:CursorPos()
        local w = frame.CartPanel:GetWide()
        if x < (w - 52) or x > (w - 18) then return end
        local index = math.floor((y - 46) / 28) + 1
        if frame.Cart[index] then
            table.remove(frame.Cart, index)
            frame:RefreshCart()
        end
    end
    buy.DoClick = function()
        sendAction("buy_cosmetics", function()
            net.WriteTable(frame.Cart)
        end)
        frame.Cart = {}
        frame:RefreshCart()
    end

    for _, cosmeticId in ipairs(MBT.Progression.CosmeticOrder or {}) do
        local cosmetic = MBT.Progression.GetCosmetic(cosmeticId)
        local currentId = cosmeticId
        local card = createCardButton(layout, 0, 0, 300, 160)
        layout:Add(card)

        local model = vgui.Create("DModelPanel", card)
        model:SetPos(10, 12)
        model:SetSize(112, 132)
        setupModelPanel(model, cosmetic.model, 1.18, 2)

        local add = vgui.Create("DButton", card)
        add:SetText("")
        add:SetSize(88, 34)
        add:SetPos(200, 104)
        add.Paint = function(self, w, h)
            local inCart = table.HasValue(frame.Cart, currentId)
            paintTextButton(self, w, h, inCart and "Added" or "Add", inCart and Color(92, 92, 92) or nil)
        end
        add.DoClick = function()
            if table.HasValue(frame.Cart, currentId) then return end
            frame.Cart[#frame.Cart + 1] = currentId
            frame:RefreshCart()
        end

        local equip = vgui.Create("DButton", card)
        equip:SetText("")
        equip:SetSize(88, 34)
        equip:SetPos(200, 120)
        equip.Paint = function(self, w, h)
            local owned = (MBT.ClientState.ownedCosmetics or {})[currentId] == true
            local equipped = MBT.ClientState.equippedCosmetic == currentId
            self:SetVisible(owned)
            paintTextButton(self, w, h, equipped and "Unequip" or "Equip", equipped and bgButtonBad or bgButtonAlt)
        end
        equip.DoClick = function()
            sendAction("equip_cosmetic", function()
                net.WriteString(currentId)
            end)
        end

        card.Paint = function(_, w, h)
            draw.RoundedBox(10, 0, 0, w, h, bgPanel)
            draw.SimpleText(cosmetic.name, "MBT_Text", 130, 14, color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
            if (cosmetic.cashCost or 0) > 0 then
                draw.SimpleText(formatCash(cosmetic.cashCost), "MBT_Text", 130, 44, gold, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
            else
                draw.SimpleText(MBT.FormatNumber(cosmetic.creditCost or 0) .. " Credits", "MBT_Text", 130, 44, Color(184, 196, 255), TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
            end
        end
    end

    frame:RefreshCart()
    MBT.CosmeticsWindow = frame
end

function MBT.OpenCreditShopWindow()
    closeWindow("CreditShopWindow")

    local frame = vgui.Create("DFrame")
    frame:SetSize(880, 640)
    frame:Center()
    frame:SetTitle("")
    frame:ShowCloseButton(false)
    frame:MakePopup()
    frame.SelectedTab = "featured"
    frame.Paint = function(_, w, h)
        draw.RoundedBox(10, 0, 0, w, h, bgFrame)
        draw.SimpleText("Credit Shop", "MBT_Title", 22, 14, gold, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
        draw.SimpleText("Premium bundles and boosts. Credits are the premium currency.", "MBT_Small", 22, 50, color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
        draw.SimpleText("Credits: " .. MBT.FormatNumber((MBT.ClientState or {}).credits or 0), "MBT_Text", w - 22, 18, Color(184, 196, 255), TEXT_ALIGN_RIGHT, TEXT_ALIGN_TOP)
    end

    local close = vgui.Create("DButton", frame)
    close:SetText("")
    close:SetSize(84, 30)
    close:SetPos(774, 54)
    close.Paint = function(self, w, h) paintTextButton(self, w, h, "Close") end
    close.DoClick = function() frame:Remove() end

    local tabs = {
        { id = "featured", name = "Featured" },
        { id = "credits", name = "Credits" },
        { id = "money", name = "Money" },
        { id = "boosts", name = "Boosts" },
    }

    local content = vgui.Create("DPanel", frame)
    content:SetPos(22, 130)
    content:SetSize(836, 488)
    content.Paint = nil

    local function clearContent()
        for _, child in ipairs(content:GetChildren()) do
            child:Remove()
        end
    end

    local function addDealCard(x, y, w, h, title, subtitle, price, buttonText, onClick, accent, modelPath)
        local card = vgui.Create("DPanel", content)
        card:SetPos(x, y)
        card:SetSize(w, h)
        card.Paint = function(_, pw, ph)
            draw.RoundedBox(8, 0, 0, pw, ph, accent or bgPanel)
            local textX = modelPath and 104 or 16
            draw.SimpleText(title, "MBT_Text", textX, 14, color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
            draw.SimpleText(subtitle or "", "MBT_Small", textX, 44, Color(224, 232, 238), TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
            draw.SimpleText(price or "", "MBT_Text", textX, ph - 40, Color(184, 196, 255), TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
        end

        if modelPath then
            local model = vgui.Create("DModelPanel", card)
            model:SetPos(12, 16)
            model:SetSize(78, 78)
            setupModelPanel(model, modelPath, 1.25)
        end

        local buy = vgui.Create("DButton", card)
        buy:SetText("")
        buy:SetSize(118, 34)
        buy:SetPos(w - 132, h - 48)
        buy.Paint = function(self, bw, bh)
            paintTextButton(self, bw, bh, buttonText or "Buy", bgButtonAlt)
        end
        buy.DoClick = onClick or function() end
        return card
    end

    function frame:BuildContent()
        clearContent()
        local tab = self.SelectedTab
        if tab == "credits" then
            for i, pack in ipairs(MBT.Progression.CreditPackages or {}) do
                local x = ((i - 1) % 2) * 424
                local y = math.floor((i - 1) / 2) * 136
                addDealCard(x, y, 404, 124, pack.name, pack.bonus .. " | " .. MBT.FormatNumber(pack.credits) .. " credits", pack.price, "Get Credits", function()
                    gui.OpenURL((MBT.Config and MBT.Config.CreditPurchaseURL) or "https://shop.lowkeynetworks.com")
                end, Color(62, 76, 116, 235), "models/props/cs_assault/money.mdl")
            end
            addDealCard(0, 286, 828, 130, "Premium Currency", "Credits can buy normal shop items, premium boosts, and limited deals. Levels stay progression-only.", "Website checkout", "Open Website", function()
                gui.OpenURL((MBT.Config and MBT.Config.CreditPurchaseURL) or "https://shop.lowkeynetworks.com")
            end, Color(66, 89, 108, 220), "models/props/cs_assault/money.mdl")
        elseif tab == "money" then
            addDealCard(0, 0, 404, 124, "Cash Catch-Up", "Use credits as an alternate payment in the regular shop.", "No level spending", "Open Shop", function()
                frame:Remove()
                MBT.OpenShopWindow()
            end, Color(70, 92, 80, 235), "models/props/cs_assault/money.mdl")
            addDealCard(424, 0, 404, 124, "Production Boosts", "Boost production instead of directly skipping all progression.", "Fair economy", "Boosts", function()
                frame.SelectedTab = "boosts"
                frame:BuildContent()
            end, Color(64, 78, 104, 235), "models/props_lab/reciever01a.mdl")
            addDealCard(0, 146, 828, 124, "Best Value Path", "Buy credits on the website, then choose either alternate shop purchases or account boosts here.", "Premium route", "Get Credits", function()
                gui.OpenURL((MBT.Config and MBT.Config.CreditPurchaseURL) or "https://shop.lowkeynetworks.com")
            end, Color(62, 76, 116, 235), "models/props_c17/suitcase_passenger_physics.mdl")
        elseif tab == "boosts" then
            for i, boostId in ipairs(MBT.Progression.CreditBoostOrder or {}) do
                local boost = MBT.Progression.GetCreditBoost(boostId)
                if not boost then continue end
                local x = ((i - 1) % 2) * 424
                local y = math.floor((i - 1) / 2) * 104
                addDealCard(x, y, 404, 92, boost.name, boost.description or "", MBT.FormatNumber(boost.creditCost or 0) .. " Credits", "Buy", function()
                    sendAction("buy_credit_boost", function()
                        net.WriteString(boostId)
                    end)
                end, Color(64, 78, 104, 235), boost.kind and string.find(boost.kind, "crew", 1, true) and "models/Humans/Group03/male_04.mdl" or "models/props_lab/reciever01a.mdl")
            end
        else
            addDealCard(0, 0, 404, 132, "Featured Boost", "+10% production for this prestige.", "45 Credits", "Buy", function()
                sendAction("buy_credit_boost", function() net.WriteString("production_prestige_10") end)
            end, Color(92, 78, 112, 235), "models/props_lab/reciever01a.mdl")
            addDealCard(424, 0, 404, 132, "Permanent Growth", "+5% production forever.", "180 Credits", "Buy", function()
                sendAction("buy_credit_boost", function() net.WriteString("production_perma_5") end)
            end, Color(72, 96, 90, 235), "models/props_lab/servers.mdl")
            addDealCard(0, 154, 404, 132, "Credits Deal", "Starter Stack: 100 premium credits.", "$4.99", "Get Credits", function()
                gui.OpenURL((MBT.Config and MBT.Config.CreditPurchaseURL) or "https://shop.lowkeynetworks.com")
            end, Color(62, 76, 116, 235), "models/props/cs_assault/money.mdl")
            addDealCard(424, 154, 404, 132, "Crew Power", "+5 crew HP forever.", "55 Credits", "Buy", function()
                sendAction("buy_credit_boost", function() net.WriteString("crew_hp_perma_5") end)
            end, Color(116, 76, 68, 235), "models/Humans/Group03/male_04.mdl")
            addDealCard(0, 308, 828, 112, "Website Checkout", "The Get Credits buttons open your configured Prometheus/website credit checkout URL.", "Premium currency", "Get Credits", function()
                gui.OpenURL((MBT.Config and MBT.Config.CreditPurchaseURL) or "https://shop.lowkeynetworks.com")
            end, Color(66, 89, 108, 220), "models/props_c17/suitcase_passenger_physics.mdl")
        end
    end

    local x = 22
    for _, tab in ipairs(tabs) do
        local btn = vgui.Create("DButton", frame)
        btn:SetText("")
        btn:SetSize(150, 32)
        btn:SetPos(x, 88)
        btn.Paint = function(self, w, h)
            paintTextButton(self, w, h, tab.name, frame.SelectedTab == tab.id and bgButtonAlt or bgButton)
        end
        btn.DoClick = function()
            frame.SelectedTab = tab.id
            frame:BuildContent()
        end
        x = x + 158
    end

    frame:BuildContent()
    MBT.CreditShopWindow = frame
end

function MBT.OpenTerritoryWindow(point)
    if not IsValid(point) then
        return
    end

    closeWindow("TerritoryWindow")
    local frame = vgui.Create("DFrame")
    frame:SetSize(620, 360)
    frame:Center()
    frame:SetTitle("")
    frame:ShowCloseButton(false)
    frame:MakePopup()
    frame.Paint = function(_, w, h)
        local st = MBT.ClientState or {}
        local crew = tonumber((st.resources or {}).crew_token) or 0
        draw.RoundedBox(10, 0, 0, w, h, bgFrame)
        draw.SimpleText(point:GetPointName() or "Territory", "MBT_Title", 18, 12, gold, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
        draw.SimpleText("Owner: " .. ((point:GetOwnerName() ~= "" and point:GetOwnerName()) or "Neutral"), "MBT_Small", 18, 46, color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
        draw.SimpleText("Available crew: " .. MBT.FormatNumber(crew) .. " / " .. MBT.FormatNumber(st.crewCapacity or 0), "MBT_Text", 24, 92, color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
        draw.SimpleText("Send one member for light pressure or send all ready crew for a real push.", "MBT_Small", 24, 122, Color(220, 230, 235), TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
    end

    local close = vgui.Create("DButton", frame)
    close:SetText("")
    close:SetSize(80, 28)
    close:SetPos(522, 12)
    close.Paint = function(self, w, h) paintTextButton(self, w, h, "Close") end
    close.DoClick = function() frame:Remove() end

    local function actionButton(label, sub, x, y, color, action)
        local btn = vgui.Create("DButton", frame)
        btn:SetText("")
        btn:SetSize(274, 66)
        btn:SetPos(x, y)
        btn.Paint = function(_, w, h)
            local crew = tonumber(((MBT.ClientState or {}).resources or {}).crew_token) or 0
            draw.RoundedBox(8, 0, 0, w, h, crew > 0 and color or Color(92, 92, 92))
            draw.SimpleText(label, "MBT_Text", 16, 10, color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
            draw.SimpleText(sub, "MBT_Small", 16, 38, Color(230, 236, 240), TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
        end
        btn.DoClick = action
        return btn
    end

    actionButton("Send 1 Crew", "Careful pressure on this point.", 24, 172, bgButtonAlt, function()
        sendAction("dispatch_crew_to_point", function()
            net.WriteEntity(point)
        end)
        frame:Remove()
    end)

    actionButton("Send All", "Deploy up to 16 ready crew at once.", 322, 172, Color(96, 96, 148), function()
        sendAction("dispatch_all_crew_to_point", function()
            net.WriteEntity(point)
        end)
        frame:Remove()
    end)

    actionButton("Drive-By Car", "Vehicle troop type planned next.", 24, 254, Color(70, 90, 106), function() end)

    MBT.TerritoryWindow = frame
end

function MBT.OpenCrewWindow()
    closeWindow("CrewWindow")

    local frame = vgui.Create("DFrame")
    frame:SetSize(680, 500)
    frame:Center()
    frame:SetTitle("")
    frame:ShowCloseButton(false)
    frame:MakePopup()
    frame.PointButtons = {}
    frame.Paint = function(_, w, h)
        local st = MBT.ClientState or {}
        local crewStored = tonumber((st.resources or {}).crew_token) or 0
        local cap = tonumber(st.crewCapacity) or 0
        draw.RoundedBox(10, 0, 0, w, h, bgFrame)
        draw.SimpleText("Crew Control", "MBT_Title", 18, 12, gold, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
        draw.SimpleText("Manage crew movement and territory pressure.", "MBT_Small", 18, 46, color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
        draw.RoundedBox(8, 18, 82, 222, 76, bgPanel)
        draw.SimpleText("Available Crew", "MBT_Small", 34, 96, color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
        draw.SimpleText(MBT.FormatNumber(crewStored) .. " / " .. MBT.FormatNumber(cap), "MBT_Title", 34, 120, gold, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
        draw.RoundedBox(8, 260, 82, 394, 342, bgPanel)
        draw.SimpleText("Territory Map", "MBT_Text", 278, 98, color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
        draw.SimpleText("Click a dot to send crew or inspect that point.", "MBT_Small", 278, 124, Color(220, 230, 235), TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
    end

    local close = vgui.Create("DButton", frame)
    close:SetText("")
    close:SetSize(80, 28)
    close:SetPos(582, 12)
    close.Paint = function(self, w, h) paintTextButton(self, w, h, "Close") end
    close.DoClick = function() frame:Remove() end

    local withhold = vgui.Create("DButton", frame)
    withhold:SetText("")
    withhold:SetSize(222, 42)
    withhold:SetPos(18, 176)
    withhold.Paint = function(self, w, h)
        paintTextButton(self, w, h, "Withhold All Crew", Color(96, 96, 148))
    end
    withhold.DoClick = function()
        sendAction("withhold_crew")
    end

    local info = vgui.Create("DPanel", frame)
    info:SetPos(18, 238)
    info:SetSize(222, 186)
    info.Paint = function(_, w, h)
        draw.RoundedBox(8, 0, 0, w, h, bgPanel)
        local st = MBT.ClientState or {}
        draw.SimpleText("Current Target", "MBT_Small", 16, 16, Color(178, 196, 255), TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
        draw.SimpleText(tostring(st.activeControlPointId or "Withheld"), "MBT_Text", 16, 42, color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
        draw.SimpleText("Crew buildings store crew until you send them. Withhold pulls active crew back into storage.", "MBT_Small", 16, 86, Color(220, 230, 235), TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
    end

    local points = ents.FindByClass("mbt_control_point")
    local minX, maxX, minY, maxY = math.huge, -math.huge, math.huge, -math.huge
    for _, point in ipairs(points) do
        if IsValid(point) then
            local pos = point:GetPos()
            minX = math.min(minX, pos.x)
            maxX = math.max(maxX, pos.x)
            minY = math.min(minY, pos.y)
            maxY = math.max(maxY, pos.y)
        end
    end
    if minX == math.huge then minX, maxX, minY, maxY = -1, 1, -1, 1 end

    for _, point in ipairs(points) do
        if not IsValid(point) then continue end
        local pos = point:GetPos()
        local nx = (pos.x - minX) / math.max(maxX - minX, 1)
        local ny = (pos.y - minY) / math.max(maxY - minY, 1)
        local bx = 300 + math.floor(nx * 310)
        local by = 170 + math.floor((1 - ny) * 210)
        local btn = vgui.Create("DButton", frame)
        btn:SetText("")
        btn:SetSize(28, 28)
        btn:SetPos(bx, by)
        btn.Paint = function(self, w, h)
            local owned = point:GetOwnerSid64() == LocalPlayer():SteamID64()
            draw.RoundedBox(14, 0, 0, w, h, owned and Color(104, 182, 118) or (self:IsHovered() and gold or Color(178, 196, 255)))
            draw.SimpleText(point:GetPointName() == "Kingpin Center" and "K" or "", "MBT_Small", w * 0.5, h * 0.5, Color(18, 20, 24), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        end
        btn.DoClick = function()
            MBT.OpenTerritoryWindow(point)
        end
        btn:SetTooltip(point:GetPointName())
    end

    MBT.CrewWindow = frame
end

function MBT.OpenWeaponShopWindow()
    closeWindow("WeaponShopWindow")

    local frame = vgui.Create("DFrame")
    frame:SetSize(460, 260)
    frame:Center()
    frame:SetTitle("")
    frame:ShowCloseButton(false)
    frame:MakePopup()
    frame.Paint = function(_, w, h)
        local st = MBT.ClientState or {}
        local weaponLevel = math.max(tonumber(st.weaponLevel) or 1, 1)
        local cost = tonumber(st.weaponUpgradeCost) or 0
        draw.RoundedBox(10, 0, 0, w, h, bgFrame)
        draw.SimpleText("Weapon Upgrades", "MBT_Title", 18, 12, gold, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
        draw.SimpleText("Crew weapon tier " .. MBT.FormatNumber(weaponLevel), "MBT_Text", 28, 76, color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
        draw.SimpleText("Next tier: +10 crew health and +5 territory damage", "MBT_Small", 28, 108, Color(220, 230, 235), TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
        draw.SimpleText("Cost: " .. MBT.FormatNumber(cost) .. " Credits", "MBT_Text", 28, 144, Color(178, 196, 255), TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
    end

    local close = vgui.Create("DButton", frame)
    close:SetText("")
    close:SetSize(94, 30)
    close:SetPos(348, 12)
    close.Paint = function(self, w, h) paintTextButton(self, w, h, "Close", bgButtonBad) end
    close.DoClick = function() frame:Remove() end

    local upgrade = vgui.Create("DButton", frame)
    upgrade:SetText("")
    upgrade:SetSize(180, 42)
    upgrade:SetPos(140, 194)
    upgrade.Paint = function(self, w, h)
        local st = MBT.ClientState or {}
        local cost = tonumber(st.weaponUpgradeCost) or 0
        local canAfford = (tonumber(st.credits) or 0) >= cost
        paintTextButton(self, w, h, canAfford and "Upgrade" or "Need Credits", canAfford and Color(96, 96, 148) or Color(92, 92, 92))
    end
    upgrade.DoClick = function()
        sendAction("upgrade_weapons")
    end

    MBT.WeaponShopWindow = frame
end

function MBT.OpenPrestigeWindow()
    closeWindow("PrestigeWindow")

    local frame = vgui.Create("DFrame")
    frame:SetSize(660, 455)
    frame:Center()
    frame:SetTitle("")
    frame:ShowCloseButton(false)
    frame:MakePopup()

    frame.Paint = function(_, w, h)
        local st = MBT.ClientState or {}
        local currentPrestige = tonumber(st.prestigeLevel) or 0
        local cost = tonumber(st.nextPrestigeCost) or 1000000
        local netWorth = tonumber(st.netWorth) or 0
        local progress = math.Clamp(cost > 0 and (netWorth / cost) or 0, 0, 1)
        local multiplier = tonumber(st.prestigeMultiplier) or 1
        local nextBoost = tonumber(st.nextPrestigeBoost) or ((currentPrestige + 1) * 0.1)

        draw.RoundedBox(10, 0, 0, w, h, bgFrame)
        draw.SimpleText("Prestige", "MBT_Title", 18, 12, gold, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
        draw.SimpleText("A full reset that starts the next chapter stronger.", "MBT_Small", 18, 46, color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)

        draw.RoundedBox(8, 18, 88, w - 36, 104, bgPanel)
        draw.SimpleText("Current Prestige", "MBT_Small", 34, 104, Color(220, 230, 235), TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
        draw.SimpleText(MBT.FormatNumber(currentPrestige), "MBT_Title", 34, 130, gold, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
        draw.SimpleText("Cash Boost", "MBT_Small", w - 190, 104, Color(220, 230, 235), TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
        draw.SimpleText("x" .. string.format("%.2f", multiplier), "MBT_Title", w - 190, 130, Color(178, 196, 255), TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)

        draw.RoundedBox(8, 18, 210, w - 36, 138, bgPanel)
        local tierTitle = tostring(st.nextPrestigeTitle or "Next Prestige") .. " - Tier " .. (currentPrestige + 1)
        if #tierTitle > 42 then
            tierTitle = string.sub(tierTitle, 1, 39) .. "..."
        end
        draw.SimpleText(tierTitle, "MBT_Text", 34, 226, color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
        draw.SimpleText("Cost: $" .. MBT.FormatNumber(cost) .. " net worth", "MBT_Small", 34, 260, gold, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
        draw.SimpleText("Progress: $" .. MBT.FormatNumber(netWorth) .. " / $" .. MBT.FormatNumber(cost), "MBT_Small", 34, 284, Color(220, 230, 235), TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
        draw.RoundedBox(6, 34, 316, w - 68, 14, Color(18, 24, 28, 245))
        draw.RoundedBox(6, 34, 316, (w - 68) * progress, 14, progress >= 1 and Color(96, 205, 130) or Color(178, 196, 255))

        draw.SimpleText("Next cash boost: +" .. math.floor(nextBoost * 100) .. "%", "MBT_Small", 34, 362, Color(220, 230, 235), TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
        draw.SimpleText("Resets cash, plot, resources, quests, crew, builders,", "MBT_Small", 34, 386, Color(255, 180, 150), TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
        draw.SimpleText("and territory ownership.", "MBT_Small", 34, 408, Color(255, 180, 150), TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
    end

    local close = vgui.Create("DButton", frame)
    close:SetText("")
    close:SetSize(80, 28)
    close:SetPos(562, 12)
    close.Paint = function(self, w, h)
        paintTextButton(self, w, h, "Close")
    end
    close.DoClick = function()
        frame:Remove()
    end

    local prestige = vgui.Create("DButton", frame)
    prestige:SetText("")
    prestige:SetSize(160, 38)
    prestige:SetPos(482, 382)
    prestige.Paint = function(self, w, h)
        local st = MBT.ClientState or {}
        local ready = (tonumber(st.netWorth) or 0) >= (tonumber(st.nextPrestigeCost) or math.huge)
        paintTextButton(self, w, h, ready and "Prestige" or "Locked", ready and bgButtonAlt or Color(86, 86, 92))
    end
    prestige.DoClick = function()
        sendAction("prestige")
    end

    MBT.PrestigeWindow = frame
end

function MBT.OpenOrganizationWindow()
    closeWindow("OrganizationWindow")

    local frame = vgui.Create("DFrame")
    frame:SetSize(660, 520)
    frame:Center()
    frame:SetTitle("")
    frame:ShowCloseButton(false)
    frame:MakePopup()
    frame.Paint = function(_, w, h)
        local org = (MBT.ClientState or {}).organization
        draw.RoundedBox(10, 0, 0, w, h, bgFrame)
        draw.SimpleText("Organization", "MBT_Title", 18, 12, gold, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
        draw.SimpleText(org and ("Current: " .. org.name) or ("Create one for $" .. MBT.FormatNumber(MBT.Config.OrganizationCreateCost or 25000)), "MBT_Small", 18, 46, color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
    end

    local close = vgui.Create("DButton", frame)
    close:SetText("")
    close:SetSize(80, 28)
    close:SetPos(562, 12)
    close.Paint = function(self, w, h) paintTextButton(self, w, h, "Close") end
    close.DoClick = function() frame:Remove() end

    local nameEntry = vgui.Create("DTextEntry", frame)
    nameEntry:SetPos(18, 88)
    nameEntry:SetSize(220, 30)
    nameEntry:SetValue(LocalPlayer():Nick() .. " Crew")

    local colors = {
        { "Gold", Color(255, 196, 64) },
        { "Blue", Color(64, 160, 255) },
        { "Green", Color(80, 230, 150) },
        { "Red", Color(255, 96, 96) },
        { "Purple", Color(180, 120, 255) },
    }
    frame.SelectedColor = colors[1][2]

    local x = 250
    for _, option in ipairs(colors) do
        local swatch = vgui.Create("DButton", frame)
        swatch:SetText("")
        swatch:SetPos(x, 88)
        swatch:SetSize(34, 30)
        local c = option[2]
        swatch.Paint = function(_, w, h)
            draw.RoundedBox(6, 0, 0, w, h, c)
            if frame.SelectedColor == c then
                surface.SetDrawColor(255, 255, 255, 240)
                surface.DrawOutlinedRect(2, 2, w - 4, h - 4, 2)
            end
        end
        swatch.DoClick = function()
            frame.SelectedColor = c
        end
        x = x + 42
    end

    local create = vgui.Create("DButton", frame)
    create:SetText("")
    create:SetPos(480, 88)
    create:SetSize(142, 30)
    create.Paint = function(self, w, h) paintTextButton(self, w, h, "Create", bgButtonAlt) end
    create.DoClick = function()
        local c = frame.SelectedColor or color_white
        sendAction("create_org", function()
            net.WriteString(nameEntry:GetValue())
            net.WriteUInt(c.r, 8)
            net.WriteUInt(c.g, 8)
            net.WriteUInt(c.b, 8)
        end)
    end

    local accept = vgui.Create("DButton", frame)
    accept:SetText("")
    accept:SetPos(18, 134)
    accept:SetSize(142, 32)
    accept.Paint = function(self, w, h) paintTextButton(self, w, h, "Accept Invite") end
    accept.DoClick = function() sendAction("accept_org_invite") end

    local leave = vgui.Create("DButton", frame)
    leave:SetText("")
    leave:SetPos(176, 134)
    leave:SetSize(142, 32)
    leave.Paint = function(self, w, h) paintTextButton(self, w, h, "Leave", bgButtonBad) end
    leave.DoClick = function() sendAction("leave_org") end

    local giveUp = vgui.Create("DButton", frame)
    giveUp:SetText("")
    giveUp:SetPos(334, 134)
    giveUp:SetSize(188, 32)
    giveUp.Paint = function(self, w, h) paintTextButton(self, w, h, "Give Up Plot", bgButtonBad) end
    giveUp.DoClick = function() sendAction("give_up_plot") end

    local list = vgui.Create("DScrollPanel", frame)
    list:SetPos(18, 190)
    list:SetSize(604, 312)
    local y = 0
    for _, ply in ipairs(player.GetAll()) do
        local row = vgui.Create("DPanel", list)
        row:SetPos(0, y)
        row:SetSize(584, 44)
        row.Paint = function(_, w, h)
            draw.RoundedBox(8, 0, 0, w, h, bgPanel)
            local orgName = ply:GetNWString("MBT_OrgName", "")
            draw.SimpleText(ply:Nick(), "MBT_Text", 12, 6, color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
            draw.SimpleText(orgName ~= "" and orgName or "No crew", "MBT_Small", 12, 25, orgName ~= "" and gold or Color(190, 200, 205), TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
        end

        if ply ~= LocalPlayer() then
            local invite = vgui.Create("DButton", row)
            invite:SetText("")
            invite:SetPos(478, 7)
            invite:SetSize(94, 30)
            invite.Paint = function(self, w, h) paintTextButton(self, w, h, "Invite") end
            invite.DoClick = function()
                sendAction("invite_org", function()
                    net.WriteString(ply:SteamID64())
                end)
            end
        end
        y = y + 50
    end

    MBT.OrganizationWindow = frame
end

function MBT.ShowDailyRewardResult(reward)
    if not IsValid(MBT.DailyRewardWindow) or not MBT.DailyRewardWindow.ShowResult then
        MBT.OpenDailyRewardWindow()
    end

    if IsValid(MBT.DailyRewardWindow) and MBT.DailyRewardWindow.ShowResult then
        MBT.DailyRewardWindow:ShowResult(reward)
    end
end

function MBT.OpenDailyRewardWindow()
    closeWindow("DailyRewardWindow")

    local frame = vgui.Create("DFrame")
    frame:SetSize(860, 610)
    frame:Center()
    frame:SetTitle("")
    frame:ShowCloseButton(false)
    frame:MakePopup()
    frame.Opening = false
    frame.OpenStarted = 0
    frame.Result = MBT.PendingDailyReward
    frame.Paint = function(self, w, h)
        draw.RoundedBox(10, 0, 0, w, h, bgFrame)
        draw.SimpleText("Daily Rewards", "MBT_Title", 22, 16, gold, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
        draw.SimpleText("Claim a free crate every day and keep the streak alive for better rewards.", "MBT_Small", 22, 50, color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
        draw.SimpleText("Credits: " .. MBT.FormatNumber((MBT.ClientState or {}).credits or 0), "MBT_Text", w - 22, 18, Color(184, 196, 255), TEXT_ALIGN_RIGHT, TEXT_ALIGN_TOP)
    end

    local close = vgui.Create("DButton", frame)
    close:SetText("")
    close:SetSize(86, 30)
    close:SetPos(752, 18)
    close.Paint = function(self, w, h) paintTextButton(self, w, h, "Close", bgButtonBad) end
    close.DoClick = function() frame:Remove() end

    local hero = vgui.Create("DPanel", frame)
    hero:SetPos(22, 86)
    hero:SetSize(510, 252)
    hero.Paint = function(self, w, h)
        local remaining = math.max(0, (tonumber(MBT.ClientState.lastDailyRewardAt) or 0) + (MBT.Config.DailyRewardSeconds or 86400) - os.time())
        local ready = remaining <= 0
        local cx, cy = 154, 126
        local pulse = frame.Opening and (math.sin(CurTime() * 18) * 10) or 0
        draw.RoundedBox(8, 0, 0, w, h, Color(52, 70, 92, 238))
        draw.SimpleText("Free Daily Crate", "MBT_Title", 238, 28, gold, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
        draw.SimpleText(frame.Result and (frame.Result.label or "Reward Claimed") or "Mystery reward bundle", "MBT_Text", 238, 70, color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
        local status = frame.Opening and "Opening..." or (frame.Result and (frame.Result.text or "Reward claimed") or (ready and "Ready to claim" or ("Ready in " .. (MBT.FormatDuration and MBT.FormatDuration(remaining) or (remaining .. "s")))))
        draw.SimpleText(status, "MBT_Text", 238, 112, ready and Color(170, 255, 170) or Color(255, 190, 150), TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
        draw.SimpleText("Possible: cash, credits, builders, and starter items.", "MBT_Small", 238, 150, Color(220, 230, 235), TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)

        draw.RoundedBox(12, cx - 98 - pulse * 0.25, cy - 66 - pulse * 0.2, 196 + pulse * 0.5, 132 + pulse * 0.4, Color(28, 36, 48, 245))
        draw.RoundedBox(10, cx - 72, cy - 42, 144, 84, frame.Opening and Color(132, 94, 45, 245) or Color(82, 105, 130, 245))
        draw.RoundedBox(6, cx - 72, cy - 6, 144, 12, Color(255, 226, 152, 235))
        draw.SimpleText("DAILY", "MBT_Text", cx, cy - 22, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        if frame.Opening then
            local pct = math.Clamp((CurTime() - frame.OpenStarted) / 3.4, 0, 1)
            draw.RoundedBox(5, 238, 196, 230, 12, Color(24, 30, 36, 235))
            draw.RoundedBox(5, 238, 196, math.floor(230 * pct), 12, Color(255, 226, 152, 245))
        end
    end

    local open = vgui.Create("DButton", hero)
    open:SetText("")
    open:SetSize(210, 44)
    open:SetPos(238, 196)
    open.Paint = function(self, w, h)
        local remaining = math.max(0, (tonumber(MBT.ClientState.lastDailyRewardAt) or 0) + (MBT.Config.DailyRewardSeconds or 86400) - os.time())
        local enabled = remaining <= 0 and not frame.Opening
        draw.RoundedBox(8, 0, 0, w, h, enabled and Color(96, 138, 100) or Color(92, 92, 92))
        draw.SimpleText(frame.Opening and "Opening" or (enabled and "Claim Free Crate" or "Come Back Soon"), "MBT_Text", w * 0.5, h * 0.5, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end
    open.DoClick = function()
        local remaining = math.max(0, (tonumber(MBT.ClientState.lastDailyRewardAt) or 0) + (MBT.Config.DailyRewardSeconds or 86400) - os.time())
        if remaining > 0 or frame.Opening then return end

        frame.Opening = true
        frame.OpenStarted = CurTime()
        frame.Result = nil
        surface.PlaySound("ambient/levels/labs/coinslot1.wav")
        timer.Simple(0.75, function() if IsValid(frame) then surface.PlaySound("buttons/button17.wav") end end)
        timer.Simple(1.65, function() if IsValid(frame) then surface.PlaySound("buttons/button15.wav") end end)
        timer.Simple(3.4, function()
            if not IsValid(frame) then return end
            sendAction("claim_daily_reward")
        end)
    end

    local pass = vgui.Create("DPanel", frame)
    pass:SetPos(552, 86)
    pass:SetSize(286, 252)
    pass.Paint = function(_, w, h)
        draw.RoundedBox(8, 0, 0, w, h, Color(62, 76, 116, 238))
        draw.SimpleText("Featured", "MBT_Text", 18, 18, gold, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
        draw.SimpleText("Credit Deals", "MBT_Title", 18, 50, color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
        draw.SimpleText("Need more premium currency? Open the credit shop and choose a web bundle.", "MBT_Small", 18, 94, Color(230, 236, 246), TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
        draw.SimpleText("Daily crates stay free.", "MBT_Small", 18, 144, Color(190, 215, 255), TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
    end

    local creditBtn = vgui.Create("DButton", pass)
    creditBtn:SetText("")
    creditBtn:SetSize(210, 38)
    creditBtn:SetPos(38, 192)
    creditBtn.Paint = function(self, w, h)
        paintTextButton(self, w, h, "Get Credits", Color(96, 96, 148))
    end
    creditBtn.DoClick = function()
        if MBT.OpenCreditShopWindow then
            frame:Remove()
            MBT.OpenCreditShopWindow()
        end
    end

    local rewardTitle = vgui.Create("DPanel", frame)
    rewardTitle:SetPos(22, 358)
    rewardTitle:SetSize(816, 34)
    rewardTitle.Paint = function(_, w, h)
        draw.SimpleText("Reward Pool", "MBT_Text", 0, 2, gold, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
        draw.SimpleText("Every claim rolls one of these reward types.", "MBT_Small", w, 8, color_white, TEXT_ALIGN_RIGHT, TEXT_ALIGN_TOP)
    end

    local rewards = {
        { title = "Cash Drop", detail = "$1,500 - $6,500", color = Color(78, 110, 82) },
        { title = "Credits", detail = "Premium currency chance", color = Color(72, 82, 130) },
        { title = "Builder Boost", detail = "+1 builder chance", color = Color(104, 84, 60) },
        { title = "Starter Items", detail = "Generators and weed pots", color = Color(88, 110, 92) },
    }

    for i, reward in ipairs(rewards) do
        local card = vgui.Create("DPanel", frame)
        card:SetPos(22 + ((i - 1) * 204), 400)
        card:SetSize(190, 88)
        card.Paint = function(_, w, h)
            draw.RoundedBox(8, 0, 0, w, h, reward.color)
            draw.SimpleText(reward.title, "MBT_Text", 14, 14, color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
            draw.SimpleText(reward.detail, "MBT_Small", 14, 48, Color(226, 234, 240), TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
        end
    end

    local streak = vgui.Create("DPanel", frame)
    streak:SetPos(22, 510)
    streak:SetSize(816, 70)
    streak.Paint = function(_, w, h)
        draw.RoundedBox(8, 0, 0, w, h, Color(46, 62, 78, 235))
        draw.SimpleText("7-Day Streak Preview", "MBT_Text", 16, 10, gold, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
        for day = 1, 7 do
            local x = 210 + ((day - 1) * 82)
            draw.RoundedBox(8, x, 16, 54, 38, day == 7 and Color(96, 96, 148) or Color(70, 92, 106))
            draw.SimpleText(day == 7 and "BIG" or ("D" .. day), "MBT_Small", x + 27, 35, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        end
    end

    function frame:ShowResult(reward)
        self.Opening = false
        self.Result = reward
        surface.PlaySound("garrysmod/content_downloaded.wav")
        timer.Simple(0.12, function() surface.PlaySound("items/suitchargeok1.wav") end)
    end

    MBT.DailyRewardWindow = frame
end

function MBT.GetLocalLotData()
    local tr = IsValid(LocalPlayer()) and LocalPlayer():GetEyeTrace() or nil
    local aimedLot = tr and MBT.GetLotDataByWorldPos and MBT.GetLotDataByWorldPos(tr.HitPos) or nil
    return aimedLot or (MBT.ClientState.ownedLotId and MBT.GetLotDataById(MBT.ClientState.ownedLotId) or nil)
end

function MBT.GetAimCell()
    local lotData = MBT.GetLocalLotData()
    if not lotData then
        return nil, nil, nil
    end

    local tr = LocalPlayer():GetEyeTrace()
    local localPos = tr.HitPos - lotData.grid_origin
    local gx = math.floor(localPos.x / MBT.Config.GridSize) + 1
    local gy = math.floor(localPos.y / MBT.Config.GridSize) + 1
    return gx, gy, lotData.id
end

hook.Add("Think", "MBT_BuildUI", function()
    if IsValid(MBT.RootUI) then
        return
    end

    local root = vgui.Create("EditablePanel")
    root:SetSize(ScrW(), ScrH())
    root:SetPos(0, 0)
    root:SetMouseInputEnabled(true)
    root:SetKeyboardInputEnabled(false)
    root.Paint = function(_, _, h)
        if MBT.CursorMode then
            draw.SimpleText("Cursor Unlocked", "MBT_Small", 24, h - 34, gold, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
        end
    end

    local function addSidebarButton(text, y, onClick)
        local btn = vgui.Create("DButton", root)
        btn:SetText("")
        btn:SetSize(144, 48)
        btn:SetPos(24, 338 + y)
        btn.Paint = function(_, w, h)
            draw.RoundedBox(8, 0, 0, w, h, Color(56, 79, 96, 235))
            draw.SimpleText(text, "MBT_Text", w * 0.5, h * 0.5, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        end
        btn.DoClick = onClick
        return btn
    end

    local function addRightButton(text, y, onClick)
        local btn = vgui.Create("DButton", root)
        btn:SetText("")
        btn:SetSize(178, 48)
        btn:SetPos(ScrW() - 206, y)
        btn.Paint = function(_, w, h)
            draw.RoundedBox(8, 0, 0, w, h, Color(56, 79, 96, 235))
            draw.SimpleText(text, "MBT_Text", w * 0.5, h * 0.5, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        end
        btn.DoClick = onClick
        return btn
    end

    addSidebarButton("Shop", 0, function()
        sendAction("tp_shop")
    end)

    addSidebarButton("Home", 54, function()
        sendAction("tp_home")
    end)

    root.QuestButton = addSidebarButton("Quests", 108, function()
        buildQuestWindow()
    end)

    root.QuestBadge = vgui.Create("DPanel", root)
    root.QuestBadge:SetSize(34, 26)
    root.QuestBadge:SetMouseInputEnabled(false)
    root.QuestBadge.Paint = function(_, w, h)
        local claimable = tonumber(MBT.ClientState.claimableQuestCount) or 0
        if claimable <= 0 then return end

        draw.RoundedBox(10, 0, 0, w, h, Color(192, 66, 66))
        draw.SimpleText(MBT.FormatNumber(claimable), "MBT_Small", w * 0.5, h * 0.5, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end

    addSidebarButton("Backpack", 162, function()
        buildInventoryWindow()
    end)

    addSidebarButton("Weapons", 216, function()
        MBT.OpenWeaponShopWindow()
    end)

    root.OrganizationButton = addSidebarButton("Org", 270, function()
        MBT.OpenOrganizationWindow()
    end)

    root.OrganizationBadge = vgui.Create("DPanel", root)
    root.OrganizationBadge:SetSize(34, 26)
    root.OrganizationBadge:SetMouseInputEnabled(false)
    root.OrganizationBadge.Paint = function(_, w, h)
        local count = (MBT.ClientState.organizationInvite and 1) or 0
        if count <= 0 then return end

        draw.RoundedBox(10, 0, 0, w, h, Color(192, 66, 66))
        draw.SimpleText(MBT.FormatNumber(count), "MBT_Small", w * 0.5, h * 0.5, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end

    addSidebarButton("Prestige", 324, function()
        MBT.OpenPrestigeWindow()
    end)

    root.DailyButton = addRightButton("Daily", 296, function()
        MBT.OpenDailyRewardWindow()
    end)

    root.CreditShopButton = addRightButton("Credit Shop", 350, function()
        MBT.OpenCreditShopWindow()
    end)

    local autoCollect = vgui.Create("DButton", root)
    autoCollect:SetText("")
    autoCollect:SetSize(178, 56)
    autoCollect:SetPos(ScrW() - 206, 414)
    autoCollect.Paint = function(_, w, h)
        local remaining = math.max(0, (MBT.ClientState.autoCollectUntil or 0) - os.time())
        local active = remaining > 0
        local label = active and ("Auto Collect " .. math.ceil(remaining / 60) .. "m") or "Activate Auto Collect"
        local sub = active and "Collects for you" or (MBT.Config.AutoBuffCreditCost .. " Credits / " .. math.floor((MBT.Config.AutoBuffSeconds or 1800) / 60) .. "m")
        draw.RoundedBox(8, 0, 0, w, h, active and bgButtonAlt or Color(108, 88, 48, 235))
        draw.SimpleText(label, "MBT_Small", w * 0.5, 11, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
        draw.SimpleText(sub, "MBT_Small", w * 0.5, 29, gold, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
    end
    autoCollect.DoClick = function()
        sendAction("toggle_auto_collect")
    end

    local autoSell = vgui.Create("DButton", root)
    autoSell:SetText("")
    autoSell:SetSize(178, 56)
    autoSell:SetPos(ScrW() - 206, 478)
    autoSell.Paint = function(_, w, h)
        local remaining = math.max(0, (MBT.ClientState.autoSellUntil or 0) - os.time())
        local active = remaining > 0
        local label = active and ("Auto Sell " .. math.ceil(remaining / 60) .. "m") or "Activate Auto Sell"
        local sub = active and "Sells goods for you" or (MBT.Config.AutoBuffCreditCost .. " Credits / " .. math.floor((MBT.Config.AutoBuffSeconds or 1800) / 60) .. "m")
        draw.RoundedBox(8, 0, 0, w, h, active and bgButtonAlt or Color(108, 88, 48, 235))
        draw.SimpleText(label, "MBT_Small", w * 0.5, 11, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
        draw.SimpleText(sub, "MBT_Small", w * 0.5, 29, gold, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
    end
    autoSell.DoClick = function()
        sendAction("toggle_auto_sell")
    end

    root.HotbarButtons = {}
    for slot = 1, MBT.Config.InventoryHotbarSlots do
        local btn = vgui.Create("DButton", root)
        btn:SetText("")
        btn:SetSize(88, 88)
        btn.Paint = function() end
        btn.DoClick = function()
            if IsValid(MBT.InventoryWindow) and slot > 2 and getHotbarEntry(slot) then
                sendAction("hotbar_to_backpack", function()
                    net.WriteUInt(slot, 8)
                end)
            else
                sendAction("select_hotbar", function()
                    net.WriteUInt(slot, 8)
                end)
            end
        end
        root.HotbarButtons[slot] = btn
    end

    root.Think = function(self)
        local visible = getVisibleHotbarSlots()
        local totalWidth = (#visible * 98) - 10
        local startX = (ScrW() - totalWidth) * 0.5
        local seen = {}

        for index, slot in ipairs(visible) do
            local btn = self.HotbarButtons[slot]
            if IsValid(btn) then
                btn:SetVisible(true)
                btn:SetPos(startX + ((index - 1) * 98), ScrH() - 118)
                seen[slot] = true
            end
        end

        if IsValid(self.QuestBadge) and IsValid(self.QuestButton) then
            local qx, qy = self.QuestButton:GetPos()
            self.QuestBadge:SetPos(qx + 118, qy - 9)
            self.QuestBadge:SetVisible((tonumber(MBT.ClientState.claimableQuestCount) or 0) > 0)
            self.QuestBadge:MoveToFront()
        end

        if IsValid(self.OrganizationBadge) and IsValid(self.OrganizationButton) then
            local ox, oy = self.OrganizationButton:GetPos()
            local pending = MBT.ClientState.organizationInvite and 1 or 0
            self.OrganizationBadge:SetPos(ox + 118, oy - 9)
            self.OrganizationBadge:SetVisible(pending > 0)
            self.OrganizationBadge:MoveToFront()
        end

        if IsValid(self.DailyButton) then
            local remaining = math.max(0, (tonumber(MBT.ClientState.lastDailyRewardAt) or 0) + (MBT.Config.DailyRewardSeconds or 86400) - os.time())
            self.DailyButton:SetVisible(remaining <= 0)
            self.DailyButton:SetPos(ScrW() - 206, 296)
        end

        for slot, btn in pairs(self.HotbarButtons or {}) do
            if IsValid(btn) and not seen[slot] then
                btn:SetVisible(false)
            end
        end

        for slot, btn in pairs(self.HotbarButtons or {}) do
            updateHotbarButtonVisual(btn, slot)
        end
    end

    MBT.RootUI = root
end)

hook.Add("Think", "MBT_AutoRefreshShopStock", function()
    if not IsValid(MBT.ShopWindow) then
        MBT._ShopRefreshRequested = false
        return
    end

    local remaining = math.max(0, (MBT.ClientState.shopRefreshAt or 0) - os.time())
    if remaining <= 0 and not MBT._ShopRefreshRequested then
        MBT._ShopRefreshRequested = true
        sendAction("refresh_shop_stock")
    elseif remaining > 0 then
        MBT._ShopRefreshRequested = false
    end
end)

function MBT.RefreshOpenWindows()
    if IsValid(MBT.ShopWindow) and MBT.ShopWindow.RefreshFromState then
        MBT.ShopWindow:RefreshFromState()
    end

    if IsValid(MBT.TraderWindow) and MBT.TraderWindow.RefreshFromState then
        MBT.TraderWindow:RefreshFromState()
    end

    if IsValid(MBT.InventoryWindow) and MBT.InventoryWindow.RefreshFromState then
        MBT.InventoryWindow:RefreshFromState()
    end

    if IsValid(MBT.CosmeticsWindow) and MBT.CosmeticsWindow.RefreshCart then
        MBT.CosmeticsWindow:RefreshCart()
    end

    if IsValid(MBT.QuestWindow) then
        MBT.QuestWindow:RefreshFromState()
    end
end

hook.Add("PostDrawTranslucentRenderables", "MBT_DrawShopkeeperLabel", function()
    for _, ent in ipairs(ents.GetAll()) do
        if ent:GetNWBool("MBTShopkeeper", false) then
            local ang = LocalPlayer():EyeAngles()
            ang:RotateAroundAxis(ang:Right(), 90)
            ang:RotateAroundAxis(ang:Up(), -90)
            cam.Start3D2D(ent:GetPos() + Vector(0, 0, 86), ang, 0.09)
                draw.RoundedBox(8, -110, -26, 220, 52, Color(14, 18, 22, 220))
                draw.SimpleText(ent:GetShopTitle() or "Vendor", "MBT_Text", 0, -6, gold, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
                draw.SimpleText("Press E", "MBT_Small", 0, 14, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
            cam.End3D2D()
        end
    end
end)

hook.Add("HUDPaint", "MBT_DrawHotbar", function()
    local st = MBT.ClientState or {}
    local visible = getVisibleHotbarSlots()
    local totalWidth = (#visible * 98) - 10
    local startX = (ScrW() - totalWidth) * 0.5
    local y = ScrH() - 118

    for index, slot in ipairs(visible) do
        local x = startX + ((index - 1) * 98)
        local selected = (st.selectedHotbar or 1) == slot
        draw.RoundedBox(8, x, y, 88, 88, selected and Color(255, 226, 152, 245) or Color(56, 79, 96, 235))
        draw.SimpleText(slot, "MBT_Small", x + 8, y + 6, selected and Color(22, 22, 24) or color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
        draw.SimpleText(selectedHotbarName(slot), "MBT_Small", x + 44, y + 70, selected and Color(22, 22, 24) or color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        if slot == 1 then
            local iconColor = selected and Color(50, 50, 54) or Color(190, 205, 215)
            surface.SetDrawColor(iconColor.r, iconColor.g, iconColor.b, 230)
            surface.DrawRect(x + 30, y + 36, 34, 8)
            surface.DrawRect(x + 28, y + 34, 10, 12)
            surface.DrawRect(x + 58, y + 32, 10, 16)
        end
        if slot > 3 and getHotbarEntry(slot) then
            draw.SimpleText("x" .. MBT.FormatNumber(hotbarCount(slot)), "MBT_Small", x + 44, y + 14, selected and Color(22, 22, 24) or Color(220, 230, 235), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        end
    end
end)

hook.Add("PlayerBindPress", "MBT_HotbarCycle", function(_, bind, pressed)
    if not pressed then
        return
    end

    bind = string.lower(bind)
    local selected = MBT.ClientState.selectedHotbar or 1

    local slotBind = string.match(bind, "slot(%d)")
    if slotBind then
        local slot = math.Clamp(tonumber(slotBind) or 1, 1, MBT.Config.InventoryHotbarSlots)
        sendAction("select_hotbar", function()
            net.WriteUInt(slot, 8)
        end)
        return true
    end

    if string.find(bind, "invnext", 1, true) then
        selected = selected + 1
        if selected > MBT.Config.InventoryHotbarSlots then
            selected = 1
        end

        sendAction("select_hotbar", function()
            net.WriteUInt(selected, 8)
        end)
        return true
    elseif string.find(bind, "invprev", 1, true) then
        selected = selected - 1
        if selected < 1 then
            selected = MBT.Config.InventoryHotbarSlots
        end

        sendAction("select_hotbar", function()
            net.WriteUInt(selected, 8)
        end)
        return true
    elseif bind == "+reload" then
        local selectedItemId = hotbarItemId(selected)
        if selected > 3 and selectedItemId then
            MBT.PlacementRotation = ((MBT.PlacementRotation or 0) + 1) % 4
            return true
        end
    end
end)

hook.Add("PlayerButtonDown", "MBT_OpenBackpackKey", function(ply, button)
    if ply ~= LocalPlayer() or button ~= KEY_B then
        return
    end

    if gui.IsGameUIVisible() or gui.IsConsoleVisible() or vgui.GetKeyboardFocus() then
        return
    end

    if vgui.CursorVisible() and not MBT.CursorMode then
        return
    end

    buildInventoryWindow()
end)

hook.Add("PostDrawTranslucentRenderables", "MBT_DrawAllPlotOutlines", function()
    local cell = MBT.Config.GridSize
    cam.Start3D()
        for _, lotData in ipairs(MBT.GetMapLotData()) do
            local maxW, maxH = MBT.GetLotSizeInCells(lotData)
            local origin = lotData.grid_origin
            local z = origin.z + 2
            local col = lotData.color or gold
            render.DrawLine(Vector(origin.x, origin.y, z), Vector(origin.x + (maxW * cell), origin.y, z), col, true)
            render.DrawLine(Vector(origin.x + (maxW * cell), origin.y, z), Vector(origin.x + (maxW * cell), origin.y + (maxH * cell), z), col, true)
            render.DrawLine(Vector(origin.x + (maxW * cell), origin.y + (maxH * cell), z), Vector(origin.x, origin.y + (maxH * cell), z), col, true)
            render.DrawLine(Vector(origin.x, origin.y + (maxH * cell), z), Vector(origin.x, origin.y, z), col, true)
        end
    cam.End3D()
end)

hook.Add("PreDrawHalos", "MBT_DrawTargetHalos", function()
    local ply = LocalPlayer()
    if not IsValid(ply) then
        return
    end

    local tr = ply:GetEyeTrace()
    if not IsValid(tr.Entity) or tr.Entity:GetClass() ~= "mbt_machine" then
        return
    end

    if tr.Entity:GetOwnerSid64() ~= ply:SteamID64() then
        return
    end

    if (MBT.ClientState.selectedHotbar or 1) == 1 then
        halo.Add({ tr.Entity }, Color(255, 84, 84), 2, 2, 1, true, true)
    elseif tr.Entity:GetStoredAmount() > 0 then
        halo.Add({ tr.Entity }, Color(255, 255, 255), 2, 2, 1, true, true)
    end
end)

hook.Add("Think", "MBT_WrenchPickupClick", function()
    if MBT.CursorMode or (MBT.ClientState or {}).selectedHotbar ~= 1 then
        MBT._WrenchWasDown = input.IsMouseDown(MOUSE_LEFT)
        return
    end

    local down = input.IsMouseDown(MOUSE_LEFT)
    if not down or MBT._WrenchWasDown then
        MBT._WrenchWasDown = down
        return
    end
    MBT._WrenchWasDown = down

    local ply = LocalPlayer()
    if not IsValid(ply) then return end
    local tr = ply:GetEyeTrace()
    if IsValid(tr.Entity) and tr.Entity:GetClass() == "mbt_machine" and tr.Entity:GetOwnerSid64() == ply:SteamID64() then
        sendAction("destroy_machine", function()
            net.WriteUInt(tr.Entity:GetMachineId(), 16)
        end)
    end
end)

hook.Add("PlayerBindPress", "MBT_PlacementInput", function(_, bind, pressed)
    if not pressed or MBT.CursorMode then
        return
    end

    bind = string.lower(bind)
    if string.find(bind, "+attack", 1, true) then
        local slot = MBT.ClientState.selectedHotbar or 1
        if slot <= 3 or hotbarResourceId(slot) then
            local tr = LocalPlayer():GetEyeTrace()
            if slot == 1 and IsValid(tr.Entity) and tr.Entity:GetClass() == "mbt_machine" and tr.Entity:GetOwnerSid64() == LocalPlayer():SteamID64() then
                sendAction("destroy_machine", function()
                    net.WriteUInt(tr.Entity:GetMachineId(), 16)
                end)
                return true
            elseif slot == 3 then
                MBT.OpenCrewWindow()
                return true
            end
        else
            local gx, gy = MBT.GetAimCell()
            if gx and gy then
                sendAction("place_selected", function()
                    net.WriteUInt(gx, 8)
                    net.WriteUInt(gy, 8)
                    net.WriteUInt((MBT.PlacementRotation or 0) % 4, 3)
                end)
                return true
            end
        end
    end
end)


function MBT.OpenPlayerDetailsWindow(target)
    if not IsValid(target) then
        return
    end

    closeWindow("PlayerDetailsWindow")
    local frame = vgui.Create("DFrame")
    frame:SetSize(520, 380)
    frame:SetPos((ScrW() - 520) * 0.5, 470)
    frame:SetTitle("")
    frame:ShowCloseButton(false)
    frame:MakePopup()
    frame.Paint = function(_, w, h)
        draw.RoundedBox(10, 0, 0, w, h, bgFrame)
        draw.SimpleText(target:Nick(), "MBT_Title", 18, 12, gold, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
        draw.SimpleText(target:SteamID(), "MBT_Small", 18, 46, color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
    end

    local close = vgui.Create("DButton", frame)
    close:SetText("")
    close:SetSize(80, 28)
    close:SetPos(422, 12)
    close.Paint = function(self, w, h) paintTextButton(self, w, h, "Close") end
    close.DoClick = function() frame:Remove() end

    local model = vgui.Create("DModelPanel", frame)
    model:SetPos(18, 84)
    model:SetSize(168, 240)
    setupModelPanel(model, target:GetModel(), 1.2, 8)

    local stats = vgui.Create("DPanel", frame)
    stats:SetPos(206, 84)
    stats:SetSize(296, 240)
    stats.Paint = function(_, w, h)
        draw.RoundedBox(8, 0, 0, w, h, bgPanel)
        local lines = {
            { "Ping", target:Ping() .. " ms" },
            { "Level", MBT.FormatNumber(target:GetNWInt("MBT_Level", 1)) },
            { "Prestige", MBT.FormatNumber(target:GetNWInt("MBT_Prestige", 0)) },
            { "Cash", formatCash(target:GetNWInt("MBT_Cash", 0)) },
            { "Net Worth", formatCash(target:GetNWInt("MBT_NetWorth", target:GetNWInt("MBT_Cash", 0))) },
            { "Organization", target:GetNWString("MBT_OrgName", "") ~= "" and target:GetNWString("MBT_OrgName", "") or "None" },
        }
        local y = 18
        for _, row in ipairs(lines) do
            draw.SimpleText(row[1], "MBT_Small", 18, y, Color(220, 230, 235), TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
            draw.SimpleText(row[2], "MBT_Text", w - 18, y - 2, color_white, TEXT_ALIGN_RIGHT, TEXT_ALIGN_TOP)
            y = y + 34
        end
    end

    local profile = vgui.Create("DButton", frame)
    profile:SetText("")
    profile:SetSize(230, 34)
    profile:SetPos(206, 332)
    profile.Paint = function(self, w, h)
        paintTextButton(self, w, h, "Open Steam Profile", Color(96, 96, 148))
    end
    profile.DoClick = function()
        gui.OpenURL("https://steamcommunity.com/profiles/" .. target:SteamID64())
    end

    MBT.PlayerDetailsWindow = frame
end

hook.Add("ScoreboardShow", "MBT_ShowScoreboard", function()
    MBT._ScoreboardPrevCursorMode = MBT.CursorMode
    MBT.CursorMode = true
    gui.EnableScreenClicker(true)
    if IsValid(MBT.RootUI) then
        MBT.RootUI:SetMouseInputEnabled(MBT.CursorMode)
    end

    closeWindow("Scoreboard")

    local frame = vgui.Create("DFrame")
    frame:SetSize(540, 340)
    frame:SetPos((ScrW() - 540) * 0.5, 110)
    frame:SetTitle("")
    frame:ShowCloseButton(false)
    frame:SetMouseInputEnabled(true)
    frame:SetKeyboardInputEnabled(false)
    frame.Paint = function(_, w, h)
        draw.RoundedBox(10, 0, 0, w, h, bgFrame)
        draw.SimpleText("Server Players", "MBT_Title", 18, 12, gold, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
        draw.SimpleText("Click a player for details", "MBT_Small", w - 18, 22, color_white, TEXT_ALIGN_RIGHT, TEXT_ALIGN_TOP)
    end

    local y = 58
    for _, ply in ipairs(player.GetAll()) do
        local row = vgui.Create("DButton", frame)
        row:SetText("")
        row:SetPos(18, y)
        row:SetSize(504, 44)
        row.Paint = function(self, w, h)
            draw.RoundedBox(8, 0, 0, w, h, self:IsHovered() and Color(82, 106, 126, 235) or bgPanel)
            draw.SimpleText(ply:Nick(), "MBT_Text", 12, 8, color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
            draw.SimpleText("Ping " .. ply:Ping() .. " ms", "MBT_Small", 12, 27, Color(220, 230, 235), TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
            draw.SimpleText(formatCash(ply:GetNWInt("MBT_NetWorth", ply:GetNWInt("MBT_Cash", 0))) .. " | Lv " .. ply:GetNWInt("MBT_Level", 1), "MBT_Small", w - 12, 14, Color(220, 230, 235), TEXT_ALIGN_RIGHT, TEXT_ALIGN_TOP)
        end
        row.DoClick = function()
            MBT.OpenPlayerDetailsWindow(ply)
        end
        y = y + 50
    end

    MBT.Scoreboard = frame
    return false
end)

hook.Add("ScoreboardHide", "MBT_HideScoreboard", function()
    closeWindow("Scoreboard")
    closeWindow("PlayerDetailsWindow")

    MBT.CursorMode = MBT._ScoreboardPrevCursorMode or false
    gui.EnableScreenClicker(MBT.CursorMode)
    if IsValid(MBT.RootUI) then
        MBT.RootUI:SetMouseInputEnabled(MBT.CursorMode)
    end
    return false
end)

hook.Add("PostDrawTranslucentRenderables", "MBT_DrawPlacementPreview", function()
    local ply = LocalPlayer()
    local st = MBT.ClientState or {}
    local lotData = MBT.GetLocalLotData()
    if not IsValid(ply) or not lotData then
        return
    end

    local selectedSlot = st.selectedHotbar or 1
    local selectedItemId = hotbarItemId(selectedSlot)
    local selectedItem = selectedSlot == 1 and nil or MBT.Progression.GetItem(selectedItemId)
    local gx, gy = MBT.GetAimCell()
    local rotation = MBT.PlacementRotation or 0
    local maxW, maxH = MBT.GetLotSizeInCells(lotData)

    cam.Start3D()
        local origin = lotData.grid_origin
        local cell = MBT.Config.GridSize
        local z = origin.z + 1

        for x = 0, maxW do
            render.DrawLine(
                Vector(origin.x + (x * cell), origin.y, z),
                Vector(origin.x + (x * cell), origin.y + (maxH * cell), z),
                Color(110, 140, 150, 180),
                true
            )
        end

        for yLine = 0, maxH do
            render.DrawLine(
                Vector(origin.x, origin.y + (yLine * cell), z),
                Vector(origin.x + (maxW * cell), origin.y + (yLine * cell), z),
                Color(110, 140, 150, 180),
                true
            )
        end

        render.DrawLine(Vector(origin.x, origin.y, z + 1), Vector(origin.x + (maxW * cell), origin.y, z + 1), gold, true)
        render.DrawLine(Vector(origin.x + (maxW * cell), origin.y, z + 1), Vector(origin.x + (maxW * cell), origin.y + (maxH * cell), z + 1), gold, true)
        render.DrawLine(Vector(origin.x + (maxW * cell), origin.y + (maxH * cell), z + 1), Vector(origin.x, origin.y + (maxH * cell), z + 1), gold, true)
        render.DrawLine(Vector(origin.x, origin.y + (maxH * cell), z + 1), Vector(origin.x, origin.y, z + 1), gold, true)

        for _, machine in ipairs(st.placedMachines or {}) do
            local item = MBT.Progression.GetItem(machine.itemId)
            if item then
                local width, height = MBT.GetFootprintSize(item, machine.rot)
                local px = origin.x + ((machine.gx - 1) * cell)
                local py = origin.y + ((machine.gy - 1) * cell)
                render.DrawWireframeBox(
                    Vector(px, py, z + 4),
                    Angle(0, 0, 0),
                    Vector(0, 0, 0),
                    Vector(width * cell, height * cell, 8),
                    Color(90, 140, 200, 180),
                    true
                )
            end
        end

        if selectedSlot == 1 then
            local tr = LocalPlayer():GetEyeTrace()
            if IsValid(tr.Entity) and tr.Entity:GetClass() == "mbt_machine" and tr.Entity:GetOwnerSid64() == LocalPlayer():SteamID64() then
                for _, machine in ipairs(st.placedMachines or {}) do
                    if machine.id == tr.Entity:GetMachineId() then
                        local item = MBT.Progression.GetItem(machine.itemId)
                        if item then
                            local width, height = MBT.GetFootprintSize(item, machine.rot)
                            local hx = origin.x + ((machine.gx - 1) * cell)
                            local hy = origin.y + ((machine.gy - 1) * cell)
                            render.DrawWireframeBox(
                                Vector(hx, hy, z + 8),
                                Angle(0, 0, 0),
                                Vector(0, 0, 0),
                                Vector(width * cell, height * cell, 14),
                                Color(255, 84, 84),
                                true
                            )
                        end
                        break
                    end
                end
            end
        end

        local hoveredChunk = nil
        for _, chunk in ipairs(MBT.Config.PlotChunks) do
            local unlocked = st.unlockedChunks and st.unlockedChunks[chunk.id]
            if not unlocked then
                local isHovered = gx and gy and gx >= chunk.gx and gx < (chunk.gx + chunk.w) and gy >= chunk.gy and gy < (chunk.gy + chunk.h)
                local chunkColor = isHovered and gold or Color(52, 58, 66)
                local px = origin.x + ((chunk.gx - 1) * cell)
                local py = origin.y + ((chunk.gy - 1) * cell)
                render.DrawWireframeBox(
                    Vector(px, py, z + 2),
                    Angle(0, 0, 0),
                    Vector(0, 0, 0),
                    Vector(chunk.w * cell, chunk.h * cell, 4),
                    chunkColor,
                    true
                )

                if isHovered then
                    hoveredChunk = chunk
                end
            end
        end

        if selectedItem and gx and gy then
            local width, height = MBT.GetFootprintSize(selectedItem, rotation)
            local canPlace = MBT.CanPlaceRect(st, gx, gy, width, height)
            local previewColor = canPlace and Color(120, 255, 160) or Color(255, 96, 96)
            local px = origin.x + ((gx - 1) * cell)
            local py = origin.y + ((gy - 1) * cell)

            render.DrawWireframeBox(
                Vector(px, py, z + 6),
                Angle(0, 0, 0),
                Vector(0, 0, 0),
                Vector(width * cell, height * cell, 12),
                previewColor,
                true
            )

            if not canPlace then
                for _, machine in ipairs(st.placedMachines or {}) do
                    local item = MBT.Progression.GetItem(machine.itemId)
                    if item then
                        local mw, mh = MBT.GetFootprintSize(item, machine.rot)
                        local overlaps = gx <= (machine.gx + mw - 1)
                            and (gx + width - 1) >= machine.gx
                            and gy <= (machine.gy + mh - 1)
                            and (gy + height - 1) >= machine.gy

                        if overlaps then
                            local mx = origin.x + ((machine.gx - 1) * cell)
                            local my = origin.y + ((machine.gy - 1) * cell)
                            render.DrawWireframeBox(
                                Vector(mx, my, z + 7),
                                Angle(0, 0, 0),
                                Vector(0, 0, 0),
                                Vector(mw * cell, mh * cell, 14),
                                Color(255, 120, 120),
                                true
                            )
                        end
                    end
                end
            end
        end

        if hoveredChunk then
            local center = Vector(
                origin.x + ((hoveredChunk.gx - 1 + (hoveredChunk.w * 0.5)) * cell),
                origin.y + ((hoveredChunk.gy - 1 + (hoveredChunk.h * 0.5)) * cell),
                z + 18
            )
            local ang = LocalPlayer():EyeAngles()
            ang:RotateAroundAxis(ang:Right(), 90)
            ang:RotateAroundAxis(ang:Up(), -90)
            cam.Start3D2D(center, ang, 0.09)
                draw.RoundedBox(8, -132, -32, 264, 64, Color(14, 18, 22, 230))
                draw.SimpleText("Expand Land", "MBT_Text", 0, -10, gold, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
                draw.SimpleText("Press F - " .. formatCash(hoveredChunk.cost), "MBT_Small", 0, 12, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
            cam.End3D2D()
        end
    cam.End3D()
end)

hook.Add("CalcView", "MBT_ThirdPersonView", function(ply, pos, angles, fov)
    if not MBT.ThirdPersonEnabled then
        return
    end

    local focus = pos + Vector(0, 0, 28)
    local desired = focus - angles:Forward() * 120
    local tr = util.TraceHull({
        start = focus,
        endpos = desired,
        mins = Vector(-5, -5, -5),
        maxs = Vector(5, 5, 5),
        filter = ply,
    })

    local view = {}
    view.origin = tr.Hit and (tr.HitPos + tr.HitNormal * 6) or desired
    view.angles = angles
    view.fov = fov
    view.drawviewer = true
    return view
end)
