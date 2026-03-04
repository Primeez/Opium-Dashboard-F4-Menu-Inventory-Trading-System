--[[
    Opium's UI - DarkRP Shop Panel
    Displays DarkRP entities, weapons, ammo, and shipments in a styled interface.
    Categories and items are configurable via sh_config.lua
]]

local PANEL = {}

-- Pre-cached materials
local gradUpMat = Material("gui/gradient_up")
local gradDownMat = Material("gui/gradient_down")

function PANEL:Init()
    self.T = OPIUM_UI.Theme
    self.SelectedCategory = nil
    self.Items = {}

    -- Title bar
    self.TopBar = vgui.Create("DPanel", self)
    self.TopBar:Dock(TOP)
    self.TopBar:SetTall(50)
    self.TopBar:DockMargin(0, 0, 0, 5)
    self.TopBar.Paint = function(pnl, w, h)
        local T = self.T
        local time = CurTime()
        T:DrawTextShadow("BOUTIQUE", "OpiumUI_Header", 10, h/2, T.AccentGold, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER, 2)
        
        -- Animated underline
        local lineW = 100 + math.sin(time * 1.5) * 20
        surface.SetDrawColor(T.AccentGold.r, T.AccentGold.g, T.AccentGold.b, 50)
        surface.DrawRect(10, h - 4, lineW, 2)
    end

    -- Category tabs
    self.CatBar = vgui.Create("DPanel", self)
    self.CatBar:Dock(TOP)
    self.CatBar:SetTall(40)
    self.CatBar:DockMargin(15, 0, 15, 5)
    self.CatBar.Paint = function() end

    -- Content scroll area
    self.Scroll = vgui.Create("DScrollPanel", self)
    self.Scroll:Dock(FILL)
    self.Scroll:DockMargin(0, 5, 0, 0)
    self.Scroll.Paint = function() end

    -- Build categories
    self:BuildCategories()
end

function PANEL:BuildCategories()
    self.CatBar:Clear()
    
    local cfg = OPIUM_UI.Config.Shop or {}
    local categories = {}

    if cfg.ShowEntities ~= false and DarkRP and DarkRP.getCategories then
        table.insert(categories, { id = "entities", name = "Entites", icon = ">" })
    end
    if cfg.ShowWeapons ~= false then
        table.insert(categories, { id = "weapons", name = "Armes", icon = ">" })
    end
    if cfg.ShowAmmo ~= false then
        table.insert(categories, { id = "ammo", name = "Munitions", icon = ">" })
    end
    if cfg.ShowShipments ~= false then
        table.insert(categories, { id = "shipments", name = "Cargaisons", icon = ">" })
    end
    if cfg.ShowVehicles then
        table.insert(categories, { id = "vehicles", name = "Vehicules", icon = ">" })
    end
    if cfg.CustomItems and #cfg.CustomItems > 0 then
        table.insert(categories, { id = "custom", name = "Custom", icon = "*" })
    end

    for i, cat in ipairs(categories) do
        local btn = vgui.Create("DButton", self.CatBar)
        btn:Dock(LEFT)
        btn:SetWide(130)
        btn:DockMargin(0, 0, 5, 0)
        btn:SetText("")
        btn.CatID = cat.id
        btn.CatName = cat.name
        btn.CatIcon = cat.icon
        btn.HoverFrac = 0

        btn.Paint = function(pnl, w, h)
            local T = self.T
            pnl.HoverFrac = OPIUM_UI.Anim:SmoothLerp(pnl.HoverFrac, pnl:IsHovered() and 1 or 0, 12)
            local hf = pnl.HoverFrac
            local isSelected = self.SelectedCategory == pnl.CatID

            local bgAlpha = isSelected and 200 or (120 + hf * 80)
            draw.RoundedBox(6, 0, 0, w, h, Color(15, 10, 28, bgAlpha))

            if isSelected then
                surface.SetDrawColor(T.AccentGold.r, T.AccentGold.g, T.AccentGold.b, 150)
                surface.DrawOutlinedRect(0, 0, w, h, 1)
                draw.RoundedBoxEx(6, 0, h - 3, w, 3, T.AccentGold, false, false, true, true)
            elseif hf > 0.01 then
                surface.SetDrawColor(T.Accent.r, T.Accent.g, T.Accent.b, hf * 60)
                surface.DrawOutlinedRect(0, 0, w, h, 1)
            end

            local nameCol = isSelected and T.AccentGold or T:LerpColor(hf, T.TextDim, T.Text)
            draw.SimpleText(pnl.CatName, "OpiumUI_Small", w/2, h/2, nameCol, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        end

        btn.DoClick = function(pnl)
            surface.PlaySound("button_click_opium.wav")
            self.SelectedCategory = pnl.CatID
            self:PopulateItems(pnl.CatID)
        end

        -- Auto-select first category
        if i == 1 then
            self.SelectedCategory = cat.id
            timer.Simple(0.1, function()
                if IsValid(self) then self:PopulateItems(cat.id) end
            end)
        end
    end
end

function PANEL:PopulateItems(catID)
    self.Scroll:Clear()
    self.Items = {}

    local items = self:GetItemsForCategory(catID)

    if #items == 0 then
        local lbl = vgui.Create("DLabel", self.Scroll)
        lbl:SetText("Aucun objet disponible")
        lbl:SetFont("OpiumUI_Body")
        lbl:SetTextColor(self.T.TextDim)
        lbl:Dock(TOP)
        lbl:DockMargin(10, 30, 10, 10)
        lbl:SetContentAlignment(5)
        lbl:SetTall(40)
        return
    end

    for _, item in ipairs(items) do
        self:CreateItemCard(item)
    end
end

function PANEL:GetItemsForCategory(catID)
    local results = {}
    local cfg = OPIUM_UI.Config.Shop or {}
    local ply = LocalPlayer()
    local myTeam = IsValid(ply) and ply:Team() or 0
    local isAdmin = IsValid(ply) and ply:IsAdmin()

    local function IsAllowed(item)
        if item.AdminOnly and not isAdmin then return false end
        if item.allowed and #item.allowed > 0 then
            if not table.HasValue(item.allowed, myTeam) then return false end
        end
        if item.customCheck and not item.customCheck(ply) then return false end
        return true
    end

    if catID == "entities" then
        for _, ent in ipairs(DarkRPEntities or {}) do
            if IsAllowed(ent) then
                table.insert(results, {
                    name = ent.name or "Entity",
                    price = ent.price or 0,
                    model = ent.model or "",
                    command = (ent.cmd or ent.ent or ""),
                    allowed = ent.allowed,
                })
            end
        end
    elseif catID == "weapons" then
        for _, wep in ipairs(CustomShipments or {}) do
            if wep.separate and IsAllowed(wep) then
                table.insert(results, {
                    name = wep.name or "Weapon",
                    price = wep.pricesep or wep.price or 0,
                    model = wep.model or "",
                    command = "buy " .. (wep.name or ""),
                    allowed = wep.allowed,
                })
            end
        end
    elseif catID == "ammo" then
        for _, ammo in ipairs(GAMEMODE and GAMEMODE.AmmoTypes or {}) do
            -- Ammo doesn't typically have 'allowed' in DarkRP, but customCheck is possible
            if not ammo.customCheck or ammo.customCheck(ply) then
                table.insert(results, {
                    name = ammo.name or "Ammo",
                    price = ammo.price or 0,
                    model = ammo.model or "",
                    command = "buyammo " .. (ammo.ammoType or ""),
                })
            end
        end
    elseif catID == "shipments" then
        for _, ship in ipairs(CustomShipments or {}) do
            if not ship.separate and IsAllowed(ship) then
                table.insert(results, {
                    name = (ship.name or "Shipment") .. " (x" .. (ship.amount or 1) .. ")",
                    price = ship.price or 0,
                    model = ship.model or "",
                    command = "buyshipment " .. (ship.name or ""),
                    allowed = ship.allowed,
                })
            end
        end
    elseif catID == "vehicles" then
        for class, veh in pairs(DarkRP and DarkRP.getAvailableVehicles and DarkRP.getAvailableVehicles() or {}) do
            if IsAllowed(veh) then
                table.insert(results, {
                    name = veh.name or class,
                    price = veh.price or 0,
                    model = veh.model or "",
                    command = "buyvehicle " .. class,
                })
            end
        end
    elseif catID == "custom" then
        for _, item in ipairs(cfg.CustomItems or {}) do
            if not item.allowed or table.HasValue(item.allowed, myTeam) then
                table.insert(results, {
                    name = item.name or "Item",
                    price = item.price or 0,
                    model = item.model or "",
                    command = item.command or "",
                })
            end
        end
    end

    return results
end

function PANEL:CreateItemCard(item)
    local card = vgui.Create("DButton", self.Scroll)
    card:Dock(TOP)
    card:SetTall(70)
    card:DockMargin(5, 0, 5, 5)
    card:SetText("")
    card.HoverFrac = 0
    card.Item = item

    card.Paint = function(pnl, w, h)
        local T = self.T
        pnl.HoverFrac = OPIUM_UI.Anim:SmoothLerp(pnl.HoverFrac, pnl:IsHovered() and 1 or 0, 12)
        local hf = pnl.HoverFrac

        -- Background
        draw.RoundedBox(6, 0, 0, w, h, Color(12, 8, 24, 200 + hf * 55))

        -- Subtle gradient
        surface.SetMaterial(gradUpMat)
        surface.SetDrawColor(T.Accent.r, T.Accent.g, T.Accent.b, 5 + hf * 10)
        surface.DrawTexturedRect(0, 0, w, h)

        -- Left accent
        draw.RoundedBoxEx(6, 0, 0, 4, h, ColorAlpha(T.AccentGold, 100 + hf * 155), true, false, true, false)

        -- Hover border
        if hf > 0.01 then
            surface.SetDrawColor(T.AccentGold.r, T.AccentGold.g, T.AccentGold.b, hf * 80)
            surface.DrawOutlinedRect(0, 0, w, h, 1)
        end

        -- Item name
        local nameCol = T:LerpColor(hf, T.Text, T.AccentGold)
        T:DrawTextShadow(pnl.Item.name, "OpiumUI_Small", 20, 20, nameCol, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

        -- Price
        local priceText = DarkRP and DarkRP.formatMoney and DarkRP.formatMoney(pnl.Item.price) or ("$" .. pnl.Item.price)
        T:DrawTextShadow(priceText, "OpiumUI_Small", 20, 48, T.AccentGold, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

        -- Buy button area
        local buyW = 100
        local buyH = 36
        local buyX = w - buyW - 15
        local buyY = (h - buyH) / 2
        local buyCol = T:LerpColor(hf, Color(20, 40, 20, 200), Color(30, 80, 30, 255))

        draw.RoundedBox(6, buyX, buyY, buyW, buyH, buyCol)
        surface.SetDrawColor(T.Success.r, T.Success.g, T.Success.b, 80 + hf * 120)
        surface.DrawOutlinedRect(buyX, buyY, buyW, buyH, 1)
        draw.SimpleText("ACHETER", "OpiumUI_Body", buyX + buyW/2, buyY + buyH/2, ColorAlpha(T.Success, 180 + hf * 75), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)

        -- Job restriction indicator
        if pnl.Item.allowed then
            local ply = LocalPlayer()
            if IsValid(ply) and not table.HasValue(pnl.Item.allowed, ply:Team()) then
                draw.RoundedBox(6, 0, 0, w, h, Color(0, 0, 0, 150))
                T:DrawTextShadow("Metier requis", "OpiumUI_Body", w/2, h/2, T.Danger, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
            end
        end
    end

    card.DoClick = function(pnl)
        surface.PlaySound("button_click_opium.wav")
        if pnl.Item.command and #pnl.Item.command > 0 then
            LocalPlayer():ConCommand("say /" .. pnl.Item.command)
        end
    end
end

function PANEL:Paint(w, h)
    local T = self.T
    local D = OPIUM_UI.Draw
    local time = CurTime()

    -- Base background matching the rest of the F4 UI
    draw.RoundedBox(0, 0, 0, w, h, Color(0, 0, 0, 250))
    draw.RoundedBox(0, 0, 0, w, h, Color(T.Background.r, T.Background.g, T.Background.b, 245))

    -- Gradient overlay (left to right, accent tinted)
    local gradMat = Material("gui/gradient")
    surface.SetMaterial(gradMat)
    surface.SetDrawColor(T.AccentGold.r, T.AccentGold.g, T.AccentGold.b, 8)
    surface.DrawTexturedRect(0, 0, w, h)

    -- Top glass reflection
    draw.RoundedBoxEx(0, 0, 0, w, h * 0.35,
        Color(T.Surface.r, T.Surface.g, T.Surface.b, 20), true, true, false, false)

    -- Subtle animated pattern dots in background
    for i = 1, 12 do
        local px = (math.sin(time * 0.3 + i * 1.7) * 0.5 + 0.5) * w
        local py = (math.cos(time * 0.2 + i * 2.3) * 0.5 + 0.5) * h
        draw.RoundedBox(1, px, py, 2, 2, Color(T.AccentGold.r, T.AccentGold.g, T.AccentGold.b, 15))
    end

    -- Menu Frame Outline
    surface.SetDrawColor(T.Accent.r, T.Accent.g, T.Accent.b, 80)
    surface.DrawOutlinedRect(0, 0, w, h, 2)
end

vgui.Register("OpiumUI_ShopPanel", PANEL, "DPanel")




