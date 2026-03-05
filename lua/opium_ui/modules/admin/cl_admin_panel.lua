--[[
    Opium's UI - Admin Panel
    Tabbed admin dashboard: Economy + Weapon Blacklist
]]

local PANEL = {}

function PANEL:Init()
    self.T = OPIUM_UI.Theme
    self.ActiveTab = "economy"

    -- Tab Bar
    self.TabBar = vgui.Create("DPanel", self)
    self.TabBar:Dock(TOP)
    self.TabBar:SetTall(45)
    self.TabBar:DockMargin(10, 10, 10, 5)
    self.TabBar.Paint = function() end

    local tabs = {
        { id = "economy",   label = "Administration Gacha" },
        { id = "blacklist", label = "Blacklist Inventaire" },
        { id = "inventory", label = "Gest. Inventaires Joueurs" },
        { id = "config",    label = "Configuration Globale" },
    }

    for _, tab in ipairs(tabs) do
        local btn = vgui.Create("DButton", self.TabBar)
        btn:Dock(LEFT)
        btn:SetWide(220)
        btn:DockMargin(0, 0, 8, 0)
        btn:SetText("")
        btn.TabID = tab.id
        btn.HoverFrac = 0
        btn.Paint = function(pnl, w, h)
            pnl.HoverFrac = OPIUM_UI.Anim:SmoothLerp(pnl.HoverFrac, pnl:IsHovered() and 1 or 0, 12)
            local hf = pnl.HoverFrac
            local isActive = self.ActiveTab == pnl.TabID

            local bgAlpha = isActive and 200 or (120 + hf * 80)
            draw.RoundedBox(0, 0, 0, w, h, Color(self.T.Surface.r, self.T.Surface.g, self.T.Surface.b, bgAlpha))

            if isActive then
                surface.SetDrawColor(self.T.AccentGold.r, self.T.AccentGold.g, self.T.AccentGold.b, 150)
                surface.DrawOutlinedRect(0, 0, w, h, 1)
                draw.RoundedBoxEx(0, 0, h - 3, w, 3, self.T.AccentGold, false, false, true, true)
            elseif hf > 0.01 then
                surface.SetDrawColor(self.T.Accent.r, self.T.Accent.g, self.T.Accent.b, hf * 60)
                surface.DrawOutlinedRect(0, 0, w, h, 1)
            end

            local col = isActive and self.T.AccentGold or self.T:LerpColor(hf, self.T.TextDim, self.T.Text)
            draw.SimpleText(tab.label, "OpiumUI_Body", w/2, h/2, col, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        end
        btn.DoClick = function(pnl)
            surface.PlaySound("button_click_opium.wav")
            self.ActiveTab = pnl.TabID
            self:SwitchTab(pnl.TabID)
        end
    end

    -- Content container
    self.ContentPanel = vgui.Create("DPanel", self)
    self.ContentPanel:Dock(FILL)
    self.ContentPanel:DockMargin(10, 0, 10, 10)
    self.ContentPanel.Paint = function() end

    self:SwitchTab("economy")
end

function PANEL:SwitchTab(tabID)
    self.ContentPanel:Clear()

    if tabID == "economy" then
        self:BuildEconomyTab()
    elseif tabID == "blacklist" then
        self:BuildBlacklistTab()
    elseif tabID == "inventory" then
        self:BuildInventoryTab()
    elseif tabID == "config" then
        self:BuildConfigTab()
    end
end

-------------------------------------------------
-- ECONOMY TAB
-------------------------------------------------
function PANEL:BuildEconomyTab()
    local container = self.ContentPanel

    -- Layout: Player list (left) + Details (right)
    local playerListWrapper = vgui.Create("DPanel", container)
    playerListWrapper:Dock(LEFT)
    playerListWrapper:SetWide(250)
    playerListWrapper:DockMargin(0, 0, 15, 0)
    playerListWrapper.Paint = function(pnl, w, h)
        draw.RoundedBox(0, 0, 0, w, h, Color(self.T.Surface.r, self.T.Surface.g, self.T.Surface.b, 200))
        surface.SetDrawColor(self.T.Accent.r, self.T.Accent.g, self.T.Accent.b, 25)
        surface.DrawOutlinedRect(0, 0, w, h, 1)
        
        -- Top glass
        draw.RoundedBoxEx(0, 0, 0, w, h * 0.15,
            Color(self.T.SurfaceLight.r, self.T.SurfaceLight.g, self.T.SurfaceLight.b, 10), true, true, false, false)
    end

    local playerList = vgui.Create("DScrollPanel", playerListWrapper)
    playerList:Dock(FILL)
    playerList:DockMargin(5, 5, 5, 5)
    playerList.Paint = function() end

    local detailsArea = vgui.Create("DPanel", container)
    detailsArea:Dock(FILL)
    detailsArea.Paint = function(pnl, w, h)
        draw.RoundedBox(0, 0, 0, w, h, Color(self.T.Surface.r, self.T.Surface.g, self.T.Surface.b, 150))
        surface.SetDrawColor(self.T.Accent.r, self.T.Accent.g, self.T.Accent.b, 25)
        surface.DrawOutlinedRect(0, 0, w, h, 1)

        -- Top glass
        draw.RoundedBoxEx(0, 0, 0, w, h * 0.15,
            Color(self.T.SurfaceLight.r, self.T.SurfaceLight.g, self.T.SurfaceLight.b, 10), true, true, false, false)
    end

    self._ecoSelectedPlayer = nil
    self._ecoDetailsArea = detailsArea

    -- Populate players
    for _, ply in ipairs(player.GetAll()) do
        local btn = vgui.Create("DButton", playerList)
        btn:Dock(TOP)
        btn:SetTall(40)
        btn:DockMargin(0, 0, 0, 5)
        btn:SetText("")
        btn.Ply = ply
        btn.HoverFrac = 0
        btn.Paint = function(pnl, w, h)
            pnl.HoverFrac = OPIUM_UI.Anim:SmoothLerp(pnl.HoverFrac, pnl:IsHovered() and 1 or 0, 10)
            local isSelected = (self._ecoSelectedPlayer == pnl.Ply)
            local bgAlpha = isSelected and 80 or (pnl.HoverFrac * 40)
            draw.RoundedBox(0, 0, 0, w, h, ColorAlpha(self.T.Accent, bgAlpha))
            if isSelected then
                surface.SetDrawColor(self.T.AccentGold)
                surface.DrawRect(0, 0, 4, h)
            end
            local name = IsValid(pnl.Ply) and pnl.Ply:Nick() or "Unknown"
            draw.SimpleText(name, "OpiumUI_Body", 15, h/2, self.T.Text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        end
        btn.DoClick = function(pnl)
            if IsValid(pnl.Ply) then
                self._ecoSelectedPlayer = pnl.Ply
                self:BuildEcoDetails()
                surface.PlaySound("button_click_opium.wav")
            end
        end
    end

    -- Default empty state
    self:BuildEcoDetails()
end

function PANEL:BuildEcoDetails()
    local area = self._ecoDetailsArea
    if not IsValid(area) then return end
    area:Clear()

    if not IsValid(self._ecoSelectedPlayer) then
        local lbl = vgui.Create("DLabel", area)
        lbl:SetText("Selectionnez un joueur.")
        lbl:SetFont("OpiumUI_Body")
        lbl:SetTextColor(self.T.TextDim)
        lbl:Dock(FILL)
        lbl:SetContentAlignment(5)
        return
    end

    local ply = self._ecoSelectedPlayer

    -- Player header
    local header = vgui.Create("DPanel", area)
    header:Dock(TOP)
    header:SetTall(80)
    header:DockMargin(20, 20, 20, 20)
    header.Paint = function(pnl, w, h)
        draw.RoundedBox(0, 0, 0, w, h, Color(self.T.Surface.r, self.T.Surface.g, self.T.Surface.b, 200))
        surface.SetDrawColor(self.T.AccentGold.r, self.T.AccentGold.g, self.T.AccentGold.b, 100)
        surface.DrawOutlinedRect(0, 0, w, h, 1)
        if IsValid(ply) then
            draw.SimpleText(ply:Nick(), "OpiumUI_Header", 80, h/2 - 12, self.T.Text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            draw.SimpleText(ply:SteamID(), "OpiumUI_Small", 80, h/2 + 12, self.T.TextDim, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        end
    end

    local avatar = vgui.Create("AvatarImage", header)
    avatar:SetSize(60, 60)
    avatar:SetPos(10, 10)
    avatar:SetPlayer(ply, 64)

    -- Amount input
    local controls = vgui.Create("DPanel", area)
    controls:Dock(TOP)
    controls:SetTall(200)
    controls:DockMargin(20, 0, 20, 20)
    controls.Paint = function() end

    local lblAmount = vgui.Create("DLabel", controls)
    lblAmount:SetText("Montant de Talismans :")
    lblAmount:SetFont("OpiumUI_Body")
    lblAmount:SetTextColor(self.T.Text)
    lblAmount:Dock(TOP)
    lblAmount:DockMargin(0, 0, 0, 5)

    local amountEntry = vgui.Create("DTextEntry", controls)
    amountEntry:Dock(TOP)
    amountEntry:SetTall(40)
    amountEntry:DockMargin(0, 0, 0, 20)
    amountEntry:SetFont("OpiumUI_Body")
    amountEntry:SetNumeric(true)
    amountEntry:SetValue("10")
    amountEntry.Paint = function(pnl, w, h)
        draw.RoundedBox(0, 0, 0, w, h, Color(self.T.Background.r, self.T.Background.g, self.T.Background.b, 255))
        surface.SetDrawColor(pnl:IsEditing() and self.T.AccentGold or self.T.Accent)
        surface.DrawOutlinedRect(0, 0, w, h, 1)
        pnl:DrawTextEntryText(self.T.Text, self.T.Accent, self.T.Text)
    end

    local btnRow = vgui.Create("DPanel", controls)
    btnRow:Dock(TOP)
    btnRow:SetTall(45)
    btnRow.Paint = function() end

    local function DoAdminAction(action)
        local amt = tonumber(amountEntry:GetValue()) or 0
        if amt <= 0 then return end
        if not IsValid(self._ecoSelectedPlayer) then return end
        net.Start("OpiumUI_AdminAction")
        net.WriteString(action)
        net.WriteString(self._ecoSelectedPlayer:SteamID64() or self._ecoSelectedPlayer:SteamID())
        net.WriteUInt(amt, 32)
        net.SendToServer()
        surface.PlaySound("button_click_opium.wav")
    end

    local function MakeActionBtn(parent, label, action, bgFrom, bgTo, textCol)
        local btn = vgui.Create("DButton", parent)
        btn:Dock(LEFT)
        btn:SetWide(150)
        btn:DockMargin(0, 0, 10, 0)
        btn:SetText("")
        btn.HoverFrac = 0
        btn.Paint = function(pnl, w, h)
            pnl.HoverFrac = OPIUM_UI.Anim:SmoothLerp(pnl.HoverFrac, pnl:IsHovered() and 1 or 0, 15)
            draw.RoundedBox(0, 0, 0, w, h, self.T:LerpColor(pnl.HoverFrac, bgFrom, bgTo))
            surface.SetDrawColor(textCol)
            surface.DrawOutlinedRect(0, 0, w, h, 1)
            draw.SimpleText(label, "OpiumUI_Body", w/2, h/2, textCol, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        end
        btn.DoClick = function() DoAdminAction(action) end
        return btn
    end

    MakeActionBtn(btnRow, "DONNER (+)", "give", Color(20, 45, 20, 200), Color(40, 80, 40, 255), self.T.Success)
    MakeActionBtn(btnRow, "RETIRER (-)", "take", Color(45, 20, 20, 200), Color(80, 40, 40, 255), self.T.Danger)
    MakeActionBtn(btnRow, "DEFINIR (=)", "set", Color(20, 20, 45, 200), Color(40, 40, 80, 255), self.T.AccentGold)
end

-------------------------------------------------
-- BLACKLIST TAB
-------------------------------------------------
function PANEL:BuildBlacklistTab()
    local container = self.ContentPanel

    -- Title
    local title = vgui.Create("DPanel", container)
    title:Dock(TOP)
    title:SetTall(40)
    title:DockMargin(0, 5, 0, 10)
    title.Paint = function(pnl, w, h)
        self.T:DrawTextShadow("Gestion Blacklist Armes", "OpiumUI_Header", 15, h/2, self.T.AccentGold, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER, 2)
        surface.SetDrawColor(self.T.AccentGold.r, self.T.AccentGold.g, self.T.AccentGold.b, 50)
        surface.DrawRect(15, h - 2, w - 30, 1)
    end

    -- Add weapon input
    local addRow = vgui.Create("DPanel", container)
    addRow:Dock(TOP)
    addRow:SetTall(40)
    addRow:DockMargin(0, 0, 0, 10)
    addRow.Paint = function() end

    local wepEntry = vgui.Create("DTextEntry", addRow)
    wepEntry:Dock(FILL)
    wepEntry:DockMargin(0, 0, 10, 0)
    wepEntry:SetFont("OpiumUI_Body")
    wepEntry:SetPlaceholderText("Nom de l'arme (ex: weapon_ak47)")
    wepEntry.Paint = function(pnl, w, h)
        draw.RoundedBox(0, 0, 0, w, h, Color(self.T.Background.r, self.T.Background.g, self.T.Background.b, 255))
        surface.SetDrawColor(pnl:IsEditing() and self.T.AccentGold or self.T.Accent)
        surface.DrawOutlinedRect(0, 0, w, h, 1)
        pnl:DrawTextEntryText(self.T.Text, self.T.Accent, self.T.Text)
    end

    local btnAdd = vgui.Create("DButton", addRow)
    btnAdd:Dock(RIGHT)
    btnAdd:SetWide(140)
    btnAdd:SetText("")
    btnAdd.HoverFrac = 0
    btnAdd.Paint = function(pnl, w, h)
        pnl.HoverFrac = OPIUM_UI.Anim:SmoothLerp(pnl.HoverFrac, pnl:IsHovered() and 1 or 0, 15)
        draw.RoundedBox(0, 0, 0, w, h, self.T:LerpColor(pnl.HoverFrac, Color(45, 20, 20, 200), Color(80, 30, 30, 255)))
        surface.SetDrawColor(self.T.Danger)
        surface.DrawOutlinedRect(0, 0, w, h, 1)
        draw.SimpleText("BLACKLISTER", "OpiumUI_Body", w/2, h/2, self.T.Danger, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end
    btnAdd.DoClick = function()
        local val = string.Trim(wepEntry:GetValue())
        if #val == 0 then return end
        net.Start("OpiumUI_BlacklistAdd")
        net.WriteString(val)
        net.SendToServer()
        wepEntry:SetValue("")
        surface.PlaySound("button_click_opium.wav")
    end

    -- Search bar
    local searchEntry = vgui.Create("DTextEntry", container)
    searchEntry:Dock(TOP)
    searchEntry:SetTall(32)
    searchEntry:DockMargin(0, 0, 0, 8)
    searchEntry:SetFont("OpiumUI_Body")
    searchEntry:SetPlaceholderText("Rechercher une arme...")
    searchEntry.Paint = function(pnl, w, h)
        draw.RoundedBox(0, 0, 0, w, h, Color(self.T.Background.r, self.T.Background.g, self.T.Background.b, 200))
        surface.SetDrawColor(self.T.Accent.r, self.T.Accent.g, self.T.Accent.b, 80)
        surface.DrawOutlinedRect(0, 0, w, h, 1)
        pnl:DrawTextEntryText(self.T.Text, self.T.Accent, self.T.Text)
        
        -- Magnifying glass icon
        local ix, iy = w - 22, h/2 - 6
        local r = 5
        surface.SetDrawColor(self.T.TextDim.r, self.T.TextDim.g, self.T.TextDim.b, 150)
        for a = 0, 360, 15 do
            local rad = math.rad(a)
            local rad2 = math.rad(a + 15)
            surface.DrawLine(ix + math.cos(rad) * r, iy + math.sin(rad) * r, ix + math.cos(rad2) * r, iy + math.sin(rad2) * r)
        end
        surface.DrawLine(ix + r * 0.7, iy + r * 0.7, ix + r * 0.7 + 5, iy + r * 0.7 + 5)
    end

    -- Blacklist list wrapper
    local listWrapper = vgui.Create("DPanel", container)
    listWrapper:Dock(FILL)
    listWrapper.Paint = function(pnl, w, h)
        draw.RoundedBox(0, 0, 0, w, h, Color(self.T.Background.r, self.T.Background.g, self.T.Background.b, 180))
        surface.SetDrawColor(self.T.Accent.r, self.T.Accent.g, self.T.Accent.b, 25)
        surface.DrawOutlinedRect(0, 0, w, h, 1)
        
        -- Top glass
        draw.RoundedBoxEx(0, 0, 0, w, h * 0.15,
            Color(self.T.SurfaceLight.r, self.T.SurfaceLight.g, self.T.SurfaceLight.b, 10), true, true, false, false)
    end

    local blScroll = vgui.Create("DScrollPanel", listWrapper)
    blScroll:Dock(FILL)
    blScroll:DockMargin(5, 5, 5, 5)
    blScroll.Paint = function() end
    local bbar = blScroll:GetVBar()
    bbar:SetWide(4)
    bbar:SetHideButtons(true)
    bbar.Paint = function(pnl, w, h)
        surface.SetDrawColor(self.T.Surface.r, self.T.Surface.g, self.T.Surface.b, 100)
        surface.DrawRect(0, 0, w, h)
    end
    bbar.btnGrip.Paint = function(pnl, w, h)
        draw.RoundedBox(0, 0, 0, w, h, Color(self.T.AccentGold.r, self.T.AccentGold.g, self.T.AccentGold.b, 150))
    end

    local function PopulateBlacklist(filter)
        blScroll:Clear()
        local cfg = OPIUM_UI.Config.Inventory or {}
        local list = cfg.BlacklistedWeapons or {}
        filter = filter and string.lower(string.Trim(filter)) or ""

        local count = 0
        for _, wepClass in ipairs(list) do
            if filter == "" or string.find(string.lower(wepClass), filter, 1, true) then
                count = count + 1
                local row = vgui.Create("DPanel", blScroll)
                row:Dock(TOP)
                row:SetTall(36)
                row:DockMargin(0, 0, 0, 4)
                row.HoverFrac = 0
                row.Paint = function(pnl, w, h)
                    pnl.HoverFrac = OPIUM_UI.Anim:SmoothLerp(pnl.HoverFrac, pnl:IsHovered() and 1 or 0, 12)
                    local hf = pnl.HoverFrac
                    draw.RoundedBox(0, 0, 0, w, h, Color(self.T.Surface.r, self.T.Surface.g, self.T.Surface.b, 150 + hf * 80))
                    draw.RoundedBoxEx(0, 0, 0, 3, h, ColorAlpha(self.T.Danger, 150 + hf * 105), true, false, true, false)
                    draw.SimpleText(wepClass, "OpiumUI_Body", 18, h/2, self.T.Text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
                end

                local removeBtn = vgui.Create("DButton", row)
                removeBtn:Dock(RIGHT)
                removeBtn:SetWide(100)
                removeBtn:DockMargin(5, 4, 5, 4)
                removeBtn:SetText("")
                removeBtn.HoverFrac = 0
                removeBtn.Paint = function(pnl, w, h)
                    pnl.HoverFrac = OPIUM_UI.Anim:SmoothLerp(pnl.HoverFrac, pnl:IsHovered() and 1 or 0, 15)
                    draw.RoundedBox(0, 0, 0, w, h, self.T:LerpColor(pnl.HoverFrac, Color(20, 40, 20, 150), Color(30, 70, 30, 255)))
                    surface.SetDrawColor(self.T.Success)
                    surface.DrawOutlinedRect(0, 0, w, h, 1)
                    draw.SimpleText("RETIRER", "OpiumUI_Body", w/2, h/2, self.T.Success, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
                end
                removeBtn.DoClick = function()
                    net.Start("OpiumUI_BlacklistRemove")
                    net.WriteString(wepClass)
                    net.SendToServer()
                    surface.PlaySound("button_click_opium.wav")
                end
            end
        end

        if count == 0 then
            local empty = vgui.Create("DLabel", blScroll)
            empty:SetText("Aucune arme blacklistee")
            empty:SetFont("OpiumUI_Body")
            empty:SetTextColor(self.T.TextDim)
            empty:Dock(TOP)
            empty:DockMargin(10, 20, 10, 10)
            empty:SetContentAlignment(5)
            empty:SetTall(30)
        end
    end

    PopulateBlacklist()

    searchEntry.OnChange = function(pnl)
        PopulateBlacklist(pnl:GetValue())
    end

    -- Refresh on sync
    hook.Add("OpiumUI_BlacklistUpdated", container, function()
        if IsValid(blScroll) then
            PopulateBlacklist(searchEntry:GetValue())
        end
    end)
end

local function CustomAdminInput(title, desc, callback, validator, placeholder)
    local T = OPIUM_UI.Theme
    local frame = vgui.Create("DFrame")
    frame:SetSize(400, 200)
    frame:Center()
    frame:MakePopup()
    frame:SetTitle("")
    frame:ShowCloseButton(false)
    frame.Paint = function(pnl, w, h)
        local time = CurTime()
        draw.RoundedBox(0, 0, 0, w, h, Color(T.Background.r, T.Background.g, T.Background.b, 250))
        
        local gradMat = Material("gui/gradient")
        surface.SetMaterial(gradMat)
        surface.SetDrawColor(T.AccentGold.r, T.AccentGold.g, T.AccentGold.b, 8)
        surface.DrawTexturedRect(0, 0, w, h)

        draw.RoundedBoxEx(0, 0, 0, w, h * 0.35,
            Color(T.Surface.r, T.Surface.g, T.Surface.b, 20), true, true, false, false)

        for i = 1, 12 do
            local px = (math.sin(time * 0.3 + i * 1.7) * 0.5 + 0.5) * w
            local py = (math.cos(time * 0.2 + i * 2.3) * 0.5 + 0.5) * h
            draw.RoundedBox(0, px, py, 2, 2, Color(T.AccentGold.r, T.AccentGold.g, T.AccentGold.b, 8))
        end

        local bl = 15
        surface.SetDrawColor(T.AccentGold.r, T.AccentGold.g, T.AccentGold.b, 40)
        surface.DrawRect(0, 0, bl, 1) surface.DrawRect(0, 0, 1, bl)
        surface.DrawRect(w - bl, 0, bl, 1) surface.DrawRect(w - 1, 0, 1, bl)
        surface.DrawRect(0, h - 1, bl, 1) surface.DrawRect(0, h - bl, 1, bl)
        surface.DrawRect(w - bl, h - 1, bl, 1) surface.DrawRect(w - 1, h - bl, 1, bl)

        surface.SetDrawColor(T.Accent.r, T.Accent.g, T.Accent.b, 25)
        surface.DrawOutlinedRect(0, 0, w, h, 1)

        T:DrawTextShadow(title, "OpiumUI_Header", w/2, 20, T.AccentGold, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        draw.SimpleText(desc, "OpiumUI_Body", w/2, 60, T.Text, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end

    local close = vgui.Create("DButton", frame)
    close:SetSize(30, 30)
    close:SetPos(frame:GetWide()-35, 5)
    close:SetText("X")
    close:SetTextColor(T.Danger)
    close:SetFont("OpiumUI_Body")
    close.Paint = function() end
    close.DoClick = function() frame:Remove() end

    local textEntry = vgui.Create("DTextEntry", frame)
    textEntry:SetSize(300, 40)
    textEntry:SetPos(50, 90)
    textEntry:SetFont("OpiumUI_Body")
    textEntry.ErrorFlash = 0
    if placeholder then textEntry:SetPlaceholderText(placeholder) end
    textEntry.Paint = function(pnl, w, h)
        local bgCol = Color(T.Surface.r, T.Surface.g, T.Surface.b, 200)
        if pnl.ErrorFlash > CurTime() then
            bgCol = Color(100, 30, 30, 200) -- Red flash
        end
        draw.RoundedBox(0, 0, 0, w, h, bgCol)
        surface.SetDrawColor(pnl:IsEditing() and T.AccentGold or (pnl.ErrorFlash > CurTime() and T.Danger or T.Accent))
        surface.DrawOutlinedRect(0, 0, w, h, 1)
        pnl:DrawTextEntryText(T.Text, T.Accent, T.Text)
        
        -- Draw custom placeholder if text is empty and unfocused
        if pnl:GetValue() == "" and not pnl:HasFocus() and placeholder then
            draw.SimpleText(placeholder, "OpiumUI_Body", 5, h/2 - 1, Color(255, 255, 255, 50), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        end
    end

    local btn = vgui.Create("DButton", frame)
    btn:SetSize(140, 40)
    btn:SetPos(130, 145)
    btn:SetText("Valider")
    btn:SetFont("OpiumUI_Button")
    btn:SetTextColor(T.Text)
    btn.Paint = function(pnl, w, h)
        draw.RoundedBox(0, 0, 0, w, h, pnl:IsHovered() and Color(T.Accent.r, T.Accent.g, T.Accent.b, 200) or Color(T.Accent.r, T.Accent.g, T.Accent.b, 100))
        surface.SetDrawColor(T.AccentGold)
        surface.DrawOutlinedRect(0, 0, w, h, 1)
    end
    btn.DoClick = function()
        local val = string.Trim(textEntry:GetValue())
        if val ~= "" then
            if validator and not validator(val) then
                textEntry.ErrorFlash = CurTime() + 1
                surface.PlaySound("button_click_opium.wav")
                return
            end
            callback(val)
            frame:Remove()
        end
    end
end

-------------------------------------------------
-- INVENTORY TAB
-------------------------------------------------
function PANEL:BuildInventoryTab()
    local container = self.ContentPanel

    local playerListWrapper = vgui.Create("DPanel", container)
    playerListWrapper:Dock(LEFT)
    playerListWrapper:SetWide(250)
    playerListWrapper:DockMargin(0, 0, 15, 0)
    playerListWrapper.Paint = function(pnl, w, h)
        draw.RoundedBox(0, 0, 0, w, h, Color(self.T.Surface.r, self.T.Surface.g, self.T.Surface.b, 200))
        surface.SetDrawColor(self.T.Accent.r, self.T.Accent.g, self.T.Accent.b, 25)
        surface.DrawOutlinedRect(0, 0, w, h, 1)

        -- Top glass
        draw.RoundedBoxEx(0, 0, 0, w, h * 0.15,
            Color(self.T.SurfaceLight.r, self.T.SurfaceLight.g, self.T.SurfaceLight.b, 10), true, true, false, false)
    end
    
    local offlineControls = vgui.Create("DPanel", playerListWrapper)
    offlineControls:Dock(BOTTOM)
    offlineControls:SetTall(90)
    offlineControls:DockMargin(5, 5, 5, 5)
    offlineControls.Paint = function(pnl, w, h)
        draw.RoundedBox(0, 0, 0, w, h, Color(30, 30, 30, 150))
        draw.SimpleText("Actions Hors-Ligne", "OpiumUI_Body", w/2, 10, self.T.AccentGold, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end
    
    local btnOfflineItem = vgui.Create("DButton", offlineControls)
    btnOfflineItem:Dock(TOP)
    btnOfflineItem:SetTall(30)
    btnOfflineItem:DockMargin(10, 20, 10, 5)
    btnOfflineItem:SetText("Donner Arme (SteamID)")
    btnOfflineItem:SetFont("OpiumUI_Small")
    btnOfflineItem:SetTextColor(self.T.Text)
    btnOfflineItem.Paint = function(pnl, w, h)
        draw.RoundedBox(0, 0, 0, w, h, pnl:IsHovered() and Color(30, 60, 30, 200) or Color(20, 40, 20, 200))
        surface.SetDrawColor(self.T.Success)
        surface.DrawOutlinedRect(0, 0, w, h, 1)
    end
    btnOfflineItem.DoClick = function()
        CustomAdminInput("SteamID Cible :", "Entrez le STEAM_ID :", function(sidText)
            CustomAdminInput("Donner Item", "Entrez l'ID de l'arme :", function(wepText)
                net.Start("OpiumUI_AdminGiveItem")
                net.WriteEntity(game.GetWorld())
                net.WriteString(sidText)
                net.WriteString(wepText)
                net.WriteUInt(1, 8)
                net.SendToServer()
            end)
        end, function(text) return string.match(text, "^STEAM_%d:%d:%d+$") ~= nil end, "STEAM_0:1:12345678")
    end

    local btnOfflineCard = vgui.Create("DButton", offlineControls)
    btnOfflineCard:Dock(TOP)
    btnOfflineCard:SetTall(30)
    btnOfflineCard:DockMargin(10, 0, 10, 5)
    btnOfflineCard:SetText("Donner Carte (SteamID)")
    btnOfflineCard:SetFont("OpiumUI_Small")
    btnOfflineCard:SetTextColor(self.T.Text)
    btnOfflineCard.Paint = function(pnl, w, h)
        draw.RoundedBox(0, 0, 0, w, h, pnl:IsHovered() and Color(60, 30, 60, 200) or Color(40, 20, 40, 200))
        surface.SetDrawColor(self.T.AccentGold)
        surface.DrawOutlinedRect(0, 0, w, h, 1)
    end
    btnOfflineCard.DoClick = function()
        CustomAdminInput("SteamID Cible :", "Entrez le STEAM_ID :", function(sidText)
            CustomAdminInput("Donner Carte", "common, rare, epic, legend, transcendent :", function(cardText)
                net.Start("OpiumUI_AdminGiveCard")
                net.WriteEntity(game.GetWorld())
                net.WriteString(sidText)
                net.WriteString(cardText)
                net.SendToServer()
            end)
        end, function(text) return string.match(text, "^STEAM_%d:%d:%d+$") ~= nil end, "STEAM_0:1:12345678")
    end

    local playerList = vgui.Create("DScrollPanel", playerListWrapper)
    playerList:Dock(FILL)
    playerList:DockMargin(5, 5, 5, 5)
    playerList.Paint = function() end

    local detailsArea = vgui.Create("DPanel", container)
    detailsArea:Dock(FILL)
    detailsArea.Paint = function(pnl, w, h)
        draw.RoundedBox(0, 0, 0, w, h, Color(self.T.Surface.r, self.T.Surface.g, self.T.Surface.b, 150))
        surface.SetDrawColor(self.T.Accent.r, self.T.Accent.g, self.T.Accent.b, 50)
        surface.DrawOutlinedRect(0, 0, w, h, 1)
    end

    self._invSelectedPlayer = nil
    self._invDetailsArea = detailsArea

    for _, ply in ipairs(player.GetAll()) do
        local btn = vgui.Create("DButton", playerList)
        btn:Dock(TOP)
        btn:SetTall(40)
        btn:DockMargin(0, 0, 0, 5)
        btn:SetText("")
        btn.Ply = ply
        btn.HoverFrac = 0
        btn.Paint = function(pnl, w, h)
            pnl.HoverFrac = OPIUM_UI.Anim:SmoothLerp(pnl.HoverFrac, pnl:IsHovered() and 1 or 0, 10)
            local isSelected = (self._invSelectedPlayer == pnl.Ply)
            local bgAlpha = isSelected and 80 or (pnl.HoverFrac * 40)
            draw.RoundedBox(0, 0, 0, w, h, ColorAlpha(self.T.Accent, bgAlpha))
            if isSelected then
                surface.SetDrawColor(self.T.AccentGold)
                surface.DrawRect(0, 0, 4, h)
            end
            local name = IsValid(pnl.Ply) and pnl.Ply:Nick() or "Unknown"
            draw.SimpleText(name, "OpiumUI_Body", 15, h/2, self.T.Text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        end
        btn.DoClick = function(pnl)
            if IsValid(pnl.Ply) then
                self._invSelectedPlayer = pnl.Ply
                self:BuildInvDetails()
                surface.PlaySound("button_click_opium.wav")
            end
        end
    end

    self:BuildInvDetails()
end

function PANEL:BuildInvDetails()
    local area = self._invDetailsArea
    if not IsValid(area) then return end
    area:Clear()

    if not IsValid(self._invSelectedPlayer) then
        local lbl = vgui.Create("DLabel", area)
        lbl:SetText("Selectionnez un joueur.")
        lbl:SetFont("OpiumUI_Body")
        lbl:SetTextColor(self.T.TextDim)
        lbl:Dock(FILL)
        lbl:SetContentAlignment(5)
        return
    end

    local ply = self._invSelectedPlayer

    local header = vgui.Create("DPanel", area)
    header:Dock(TOP)
    header:SetTall(80)
    header:DockMargin(20, 20, 20, 20)
    header.Paint = function(pnl, w, h)
        draw.RoundedBox(0, 0, 0, w, h, Color(self.T.Surface.r, self.T.Surface.g, self.T.Surface.b, 200))
        surface.SetDrawColor(self.T.AccentGold.r, self.T.AccentGold.g, self.T.AccentGold.b, 100)
        surface.DrawOutlinedRect(0, 0, w, h, 1)
        if IsValid(ply) then
            draw.SimpleText(ply:Nick(), "OpiumUI_Header", 80, h/2 - 12, self.T.Text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            draw.SimpleText(ply:SteamID(), "OpiumUI_Small", 80, h/2 + 12, self.T.TextDim, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        end
    end

    local avatar = vgui.Create("AvatarImage", header)
    avatar:SetSize(60, 60)
    avatar:SetPos(10, 10)
    avatar:SetPlayer(ply, 64)

    local invContainer = vgui.Create("DPanel", area)
    invContainer:Dock(FILL)
    invContainer:DockMargin(20, 0, 20, 20)
    invContainer.Paint = function() end

    self.InvScroll = vgui.Create("DScrollPanel", invContainer)
    self.InvScroll:Dock(FILL)
    self.InvScroll.Paint = function() end

    self.InvGrid = vgui.Create("DIconLayout", self.InvScroll)
    self.InvGrid:Dock(TOP)
    self.InvGrid:SetSpaceY(5)
    self.InvGrid:SetSpaceX(5)

    local controls = vgui.Create("DPanel", area)
    controls:Dock(BOTTOM)
    controls:SetTall(50)
    controls:DockMargin(20, 0, 20, 20)
    controls.Paint = function() end

    local btnGiveItem = vgui.Create("DButton", controls)
    btnGiveItem:Dock(LEFT)
    btnGiveItem:SetWide(180)
    btnGiveItem:DockMargin(0,0,10,0)
    btnGiveItem:SetText("Donner Arme")
    btnGiveItem:SetFont("OpiumUI_Small")
    btnGiveItem:SetTextColor(self.T.Text)
    btnGiveItem.Paint = function(pnl, w, h)
        draw.RoundedBox(0, 0, 0, w, h, pnl:IsHovered() and Color(30, 60, 30, 200) or Color(20, 40, 20, 200))
        surface.SetDrawColor(self.T.Success)
        surface.DrawOutlinedRect(0, 0, w, h, 1)
    end
    btnGiveItem.DoClick = function()
        CustomAdminInput("Donner Item", "Entrez l'ID de l'arme :", function(text)
            net.Start("OpiumUI_AdminGiveItem")
            net.WriteEntity(ply)
            net.WriteString(text)
            net.WriteUInt(1, 8)
            net.SendToServer()
            timer.Simple(0.5, function() if IsValid(self) and IsValid(ply) then self:BuildInvDetails() end end)
        end, nil, "weapon_...")
    end

    local btnGiveCard = vgui.Create("DButton", controls)
    btnGiveCard:Dock(LEFT)
    btnGiveCard:SetWide(180)
    btnGiveCard:SetText("Donner Carte")
    btnGiveCard:SetFont("OpiumUI_Small")
    btnGiveCard:SetTextColor(self.T.Text)
    btnGiveCard.Paint = function(pnl, w, h)
        draw.RoundedBox(0, 0, 0, w, h, pnl:IsHovered() and Color(60, 30, 60, 200) or Color(40, 20, 40, 200))
        surface.SetDrawColor(self.T.AccentGold)
        surface.DrawOutlinedRect(0, 0, w, h, 1)
    end
    btnGiveCard.DoClick = function()
        CustomAdminInput("Donner Carte", "common, rare, epic, legend, transcendent :", function(text)
            net.Start("OpiumUI_AdminGiveCard")
            net.WriteEntity(ply)
            net.WriteString(text)
            net.SendToServer()
            timer.Simple(0.5, function() if IsValid(self) and IsValid(ply) then self:BuildInvDetails() end end)
        end, nil, "rare")
    end

    net.Start("OpiumUI_AdminRequestInv")
    net.WriteEntity(ply)
    net.SendToServer()
end

function PANEL:RefreshInventory(items, cards)
    if not IsValid(self.InvGrid) then return end
    self.InvGrid:Clear()
    self.SelectedInvItems = {}
    local T = self.T
    local selfRef = self

    -- Helper: show a small confirmation popup near the mouse
    local function ShowConfirmPopup(text, onConfirm)
        if IsValid(selfRef._confirmPopup) then selfRef._confirmPopup:Remove() end

        local popup = vgui.Create("DPanel")
        popup:SetSize(220, 70)
        popup:MakePopup()
        popup:MoveToFront()
        local mx, my = gui.MousePos()
        popup:SetPos(mx + 10, my - 35)
        popup.OpenFrac = 0
        popup.Paint = function(s, w, h)
            s.OpenFrac = OPIUM_UI.Anim:SmoothLerp(s.OpenFrac, 1, 15)
            local af = s.OpenFrac
            draw.RoundedBox(6, 0, 0, w, h, Color(15, 8, 25, 240 * af))
            surface.SetDrawColor(T.Accent.r, T.Accent.g, T.Accent.b, 80 * af)
            surface.DrawOutlinedRect(0, 0, w, h, 1)
            draw.SimpleText(text, "OpiumUI_Small", w/2, 16, ColorAlpha(T.Text, 255 * af), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        end
        popup.Think = function(s)
            if not s.CreationTime then s.CreationTime = CurTime() end
            if CurTime() - s.CreationTime < 0.3 then return end
            if input.IsMouseDown(MOUSE_LEFT) or input.IsMouseDown(MOUSE_RIGHT) then
                local cx, cy = s:CursorPos()
                if cx < 0 or cy < 0 or cx > s:GetWide() or cy > s:GetTall() then
                    timer.Simple(0, function() if IsValid(s) then s:Remove() end end)
                end
            end
        end

        local confirmBtn = vgui.Create("DButton", popup)
        confirmBtn:SetSize(90, 28)
        confirmBtn:SetPos(10, 36)
        confirmBtn:SetText("")
        confirmBtn.HoverFrac = 0
        confirmBtn.Paint = function(s, w, h)
            s.HoverFrac = OPIUM_UI.Anim:SmoothLerp(s.HoverFrac, s:IsHovered() and 1 or 0, 15)
            local col = s:IsHovered() and Color(200, 50, 50, 220) or Color(150, 40, 40, 200)
            draw.RoundedBox(4, 0, 0, w, h, col)
            draw.SimpleText(OPIUM_UI:Lang("admin_confirm_remove") or "Retirer", "OpiumUI_Small", w/2, h/2, T.Text, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        end
        confirmBtn.DoClick = function()
            surface.PlaySound("button_click_opium.wav")
            onConfirm()
            popup:Remove()
        end

        local cancelBtn = vgui.Create("DButton", popup)
        cancelBtn:SetSize(90, 28)
        cancelBtn:SetPos(120, 36)
        cancelBtn:SetText("")
        cancelBtn.HoverFrac = 0
        cancelBtn.Paint = function(s, w, h)
            s.HoverFrac = OPIUM_UI.Anim:SmoothLerp(s.HoverFrac, s:IsHovered() and 1 or 0, 15)
            local col = s:IsHovered() and Color(60, 60, 60, 220) or Color(40, 40, 40, 200)
            draw.RoundedBox(4, 0, 0, w, h, col)
            draw.SimpleText(OPIUM_UI:Lang("close") or "Annuler", "OpiumUI_Small", w/2, h/2, T.TextDim, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        end
        cancelBtn.DoClick = function()
            popup:Remove()
        end

        -- Keep popup inside screen
        local sw, sh = ScrW(), ScrH()
        if mx + 10 + popup:GetWide() > sw then popup:SetPos(sw - popup:GetWide() - 5, my - 35) end
        if my - 35 + popup:GetTall() > sh then popup:SetPos(popup:GetX(), sh - popup:GetTall() - 5) end

        selfRef._confirmPopup = popup
    end

    -- Helper: mass remove confirmation button
    local function CreateMassRemoveButton()
        if IsValid(selfRef.MassRemoveBtn) then selfRef.MassRemoveBtn:Remove() end
        if table.Count(selfRef.SelectedInvItems) == 0 then return end

        selfRef.MassRemoveBtn = vgui.Create("DButton", selfRef.InvPanel or selfRef.InvScroll)
        selfRef.MassRemoveBtn:Dock(BOTTOM)
        selfRef.MassRemoveBtn:SetTall(40)
        selfRef.MassRemoveBtn:DockMargin(0, 10, 0, 0)
        selfRef.MassRemoveBtn:SetText("")
        selfRef.MassRemoveBtn.Paint = function(s, w, h)
            local col = s:IsHovered() and Color(200, 50, 50, 200) or Color(150, 40, 40, 200)
            draw.RoundedBox(6, 0, 0, w, h, col)
            draw.SimpleText((OPIUM_UI:Lang("admin_mass_remove") or "SUPPRIMER LA S\195\137LECTION") .. " (" .. table.Count(selfRef.SelectedInvItems) .. ")", "OpiumUI_Body", w/2, h/2, T.Text, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        end
        selfRef.MassRemoveBtn.DoClick = function()
            ShowConfirmPopup(OPIUM_UI:Lang("admin_confirm_mass") or "Supprimer " .. table.Count(selfRef.SelectedInvItems) .. " objets ?", function()
                local p = selfRef._invSelectedPlayer
                if not IsValid(p) then return end
                
                for id, data in pairs(selfRef.SelectedInvItems) do
                    if data.type == "item" then
                        net.Start("OpiumUI_AdminRemoveItem")
                        net.WriteEntity(p)
                        net.WriteString(data.id)
                        net.WriteUInt(1, 8)
                        net.SendToServer()
                    elseif data.type == "card" then
                        net.Start("OpiumUI_AdminRemoveCard")
                        net.WriteEntity(p)
                        net.WriteUInt(data.id, 16)
                        net.SendToServer()
                    end
                end
                selfRef.SelectedInvItems = {}
                timer.Simple(0.8, function() if IsValid(selfRef) then selfRef:BuildInvDetails() end end)
                if IsValid(selfRef.MassRemoveBtn) then selfRef.MassRemoveBtn:Remove() end
            end)
        end
    end

    local cfg = OPIUM_UI.Config.Inventory or { Columns = 5, SlotCount = 25 }
    local cols = 4 
    local slotCount = cfg.SlotCount or 36
    
    local w = 85 -- Base width

    -- Convert items and cards into a single list
    local displayList = {}
    for class, amount in pairs(items) do
        table.insert(displayList, { type = "item", class = class, amount = amount })
    end
    for idx, rarity in pairs(cards) do
        table.insert(displayList, { type = "card", idx = idx, rarity = rarity })
    end
    
    local totalSlots = math.max(slotCount, #displayList)

    for i = 1, totalSlots do
        local slot = self.InvGrid:Add("OpiumUI_ItemSlot")
        slot:SetSize(85, 85)
        slot:SetSlotIndex(i)

        local data = displayList[i]
        if data then
            if data.type == "item" then
                local class = data.class
                local amount = data.amount
                local name = class
                local mdl = ""
                local wepTable = weapons.Get(class) or weapons.GetStored(class)
                if wepTable then
                    name = wepTable.PrintName or class
                    mdl = wepTable.WorldModel or wepTable.ViewModel or ""
                end
                if class == "spawned_weapon" then name = "Arme Spawnée" end
                
                slot:SetItem({
                    id = class,
                    name = name,
                    quantity = amount,
                    model = mdl,
                    rarity = "common"
                })
                
                slot.InTradeMode = true
                slot.DoClick = function()
                    if input.IsKeyDown(KEY_LCONTROL) or input.IsKeyDown(KEY_RCONTROL) then
                        if selfRef.SelectedInvItems[class] then
                            selfRef.SelectedInvItems[class] = nil
                            slot.IsSelected = false
                        else
                            selfRef.SelectedInvItems[class] = { type = "item", id = class }
                            slot.IsSelected = true
                        end
                        CreateMassRemoveButton()
                        return
                    end
                    -- Single click: show confirmation popup
                    ShowConfirmPopup((OPIUM_UI:Lang("admin_confirm_remove_item") or "Retirer") .. " " .. name .. " ?", function()
                        net.Start("OpiumUI_AdminRemoveItem")
                        net.WriteEntity(selfRef._invSelectedPlayer)
                        net.WriteString(class)
                        net.WriteUInt(1, 8)
                        net.SendToServer()
                        timer.Simple(0.5, function() if IsValid(selfRef) then selfRef:BuildInvDetails() end end)
                    end)
                end
                
                local oldPaintOver = slot.PaintOver
                slot.PaintOver = function(s, w, h)
                    if oldPaintOver then oldPaintOver(s, w, h) end
                    if s.IsSelected then
                        surface.SetDrawColor(T.AccentGold)
                        surface.DrawOutlinedRect(0, 0, w, h, 2)
                    end
                end
                slot.DoRightClick = slot.DoClick
                
                local oldHover = slot.OnCursorEntered
                slot.OnCursorEntered = function(s) 
                    if oldHover then oldHover(s) end
                    s:SetTooltip(OPIUM_UI:Lang("admin_inv_click_hint") or "Clic = Retirer | Ctrl+Clic = S\195\169lectionner")
                end
            elseif data.type == "card" then
                local idx = data.idx
                local rarity = data.rarity
                local langRarity = OPIUM_UI:Lang("rarity_" .. rarity) or rarity
                local cardIcon = OPIUM_UI.GachaAnim and OPIUM_UI.GachaAnim:GetRarityIcon(rarity) or nil
                local rarityColors = {
                    common = Color(180, 180, 180),
                    rare = Color(59, 130, 246),
                    epic = Color(138, 43, 226),
                    legend = Color(255, 170, 0),
                    transcendent = Color(255, 0, 85)
                }
                
                slot:SetItem({
                    id = idx,
                    name = langRarity .. " #" .. idx,
                    quantity = 1,
                    rarity = rarity,
                    icon = cardIcon,
                    rarityColor = rarityColors[rarity] or Color(180, 180, 180)
                })
                
                slot.InTradeMode = true
                slot.DoClick = function()
                    if input.IsKeyDown(KEY_LCONTROL) or input.IsKeyDown(KEY_RCONTROL) then
                        if selfRef.SelectedInvItems["card_"..idx] then
                            selfRef.SelectedInvItems["card_"..idx] = nil
                            slot.IsSelected = false
                        else
                            selfRef.SelectedInvItems["card_"..idx] = { type = "card", id = idx }
                            slot.IsSelected = true
                        end
                        CreateMassRemoveButton()
                        return
                    end
                    -- Single click: show confirmation popup
                    ShowConfirmPopup((OPIUM_UI:Lang("admin_confirm_remove_card") or "Retirer la carte") .. " " .. langRarity .. " ?", function()
                        net.Start("OpiumUI_AdminRemoveCard")
                        net.WriteEntity(selfRef._invSelectedPlayer)
                        net.WriteUInt(idx, 16)
                        net.SendToServer()
                        timer.Simple(0.5, function() if IsValid(selfRef) then selfRef:BuildInvDetails() end end)
                    end)
                end
                
                local oldPaintOver = slot.PaintOver
                slot.PaintOver = function(s, w, h)
                    if oldPaintOver then oldPaintOver(s, w, h) end
                    if s.IsSelected then
                        surface.SetDrawColor(T.AccentGold)
                        surface.DrawOutlinedRect(0, 0, w, h, 2)
                    end
                end
                slot.DoRightClick = slot.DoClick
                
                local oldHover = slot.OnCursorEntered
                slot.OnCursorEntered = function(s) 
                    if oldHover then oldHover(s) end
                    s:SetTooltip(OPIUM_UI:Lang("admin_inv_click_hint") or "Clic = Retirer | Ctrl+Clic = S\195\169lectionner")
                end
            end
        else
            -- Force rendering of empty slots
            slot:SetItem({
                id = "empty",
                name = "Vide",
                quantity = 0,
                rarity = "common"
            })
            slot.InTradeMode = true
            -- Empty slots don't have events
            slot.DoClick = function() end
            slot.DoRightClick = function() end
            slot.OnCursorEntered = function(s) s:SetTooltip("Vide") end
        end
    end
    
    self.InvGrid:Layout()
end

-------------------------------------------------
-- CONFIGURATION TAB
-------------------------------------------------
function PANEL:BuildConfigTab()
    local container = self.ContentPanel

    -- Header / Title
    local header = vgui.Create("DPanel", container)
    header:Dock(TOP)
    header:SetTall(50)
    header:DockMargin(0, 0, 0, 10)
    header.Paint = function(pnl, w, h)
        self.T:DrawTextShadow("Configuration Globale", "OpiumUI_Header", 10, h/2, self.T.AccentGold, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER, 2)
        draw.SimpleText("Modifiez les paramètres du serveur en direct (Synchronisé avec tous les joueurs).", "OpiumUI_Body", w - 10, h/2, self.T.TextDim, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
        surface.SetDrawColor(self.T.AccentGold.r, self.T.AccentGold.g, self.T.AccentGold.b, 50)
        surface.DrawRect(10, h - 2, w - 20, 1)
    end

    -- Scroll Area
    local scroll = vgui.Create("OpiumUI_ScrollPanel", container)
    scroll:Dock(FILL)
    scroll:DockMargin(5, 5, 5, 5)

    -- Local working copy of the config table to edit
    -- Deep copy the current config
    local function DeepCopy(orig)
        local orig_type = type(orig)
        local copy
        if orig_type == 'table' then
            copy = {}
            for orig_key, orig_value in next, orig, nil do
                copy[DeepCopy(orig_key)] = DeepCopy(orig_value)
            end
        else
            copy = orig
        end
        return copy
    end
    
    self.TempConfig = DeepCopy(OPIUM_UI.Config)

    -- Helper to create a category section
    local function CreateCategoryTitle(titleText)
        local pnl = vgui.Create("DPanel", scroll)
        pnl:Dock(TOP)
        pnl:SetTall(40)
        pnl:DockMargin(0, 15, 0, 5)
        pnl.Paint = function(s, w, h)
            draw.RoundedBox(0, 0, 0, w, h, Color(self.T.Surface.r, self.T.Surface.g, self.T.Surface.b, 100))
            self.T:DrawTextShadow(string.upper(titleText), "OpiumUI_Body", 15, h/2, self.T.Accent, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        end
        return pnl
    end

    -- Helper to create a boolean toggle
    local function CreateToggle(parentLabel, configTable, key, desc)
        local pnl = vgui.Create("DPanel", scroll)
        pnl:Dock(TOP)
        pnl:SetTall(50)
        pnl:DockMargin(10, 0, 10, 5)
        pnl.Paint = function(s, w, h)
            draw.RoundedBox(0, 0, 0, w, h, Color(self.T.Surface.r, self.T.Surface.g, self.T.Surface.b, 60))
        end

        local lbl = vgui.Create("DLabel", pnl)
        lbl:SetText(parentLabel)
        lbl:SetFont("OpiumUI_Body")
        lbl:SetTextColor(self.T.Text)
        lbl:SetPos(15, 10)
        lbl:SizeToContents()

        if desc then
            local descLbl = vgui.Create("DLabel", pnl)
            descLbl:SetText(desc)
            descLbl:SetFont("OpiumUI_Small")
            descLbl:SetTextColor(self.T.TextDim)
            descLbl:SetPos(15, 28)
            descLbl:SizeToContents()
        end

        local btn = vgui.Create("DButton", pnl)
        btn:SetSize(50, 24)
        btn:SetText("")
        -- Align to right
        btn.PerformLayout = function(s, w, h)
            s:SetPos(pnl:GetWide() - w - 15, pnl:GetTall()/2 - h/2)
        end
        
        btn.IsOn = configTable[key] or false
        btn.AnimFrac = btn.IsOn and 1 or 0
        btn.DoClick = function(s)
            s.IsOn = not s.IsOn
            configTable[key] = s.IsOn
            surface.PlaySound("button_click_opium.wav")
        end
        btn.Paint = function(s, w, h)
            s.AnimFrac = OPIUM_UI.Anim:SmoothLerp(s.AnimFrac, s.IsOn and 1 or 0, 15)
            local trackCol = self.T:LerpColor(s.AnimFrac, Color(30, 20, 30), self.T.Success)
            
            -- Anti-aliased track
            local rad = h / 2
            OPIUM_UI.Draw:Circle(rad, rad, rad, trackCol, 32)
            OPIUM_UI.Draw:Circle(w - rad, rad, rad, trackCol, 32)
            surface.SetDrawColor(trackCol)
            surface.DrawRect(rad, 0, w - rad * 2, h)

            -- Anti-aliased knob
            local knobM = 2
            local knobS = h - knobM * 2
            local knobR = knobS / 2
            local knobX = knobM + knobR + (w - knobS - knobM * 2) * s.AnimFrac
            OPIUM_UI.Draw:Circle(knobX, h / 2, knobR, color_white, 32)
        end
    end

    -- Helper to create a number entry
    local function CreateNumberEntry(parentLabel, configTable, key, desc)
        local pnl = vgui.Create("DPanel", scroll)
        pnl:Dock(TOP)
        pnl:SetTall(50)
        pnl:DockMargin(10, 0, 10, 5)
        pnl.Paint = function(s, w, h)
            draw.RoundedBox(0, 0, 0, w, h, Color(self.T.Surface.r, self.T.Surface.g, self.T.Surface.b, 60))
        end

        local lbl = vgui.Create("DLabel", pnl)
        lbl:SetText(parentLabel)
        lbl:SetFont("OpiumUI_Body")
        lbl:SetTextColor(self.T.Text)
        lbl:SetPos(15, 10)
        lbl:SizeToContents()

        if desc then
            local descLbl = vgui.Create("DLabel", pnl)
            descLbl:SetText(desc)
            descLbl:SetFont("OpiumUI_Small")
            descLbl:SetTextColor(self.T.TextDim)
            descLbl:SetPos(15, 28)
            descLbl:SizeToContents()
        end

        local entry = vgui.Create("DTextEntry", pnl)
        entry:SetSize(80, 26)
        entry:SetFont("OpiumUI_Body")
        entry:SetNumeric(true)
        entry:SetValue(tostring(configTable[key] or 0))
        entry.PerformLayout = function(s, w, h)
            s:SetPos(pnl:GetWide() - w - 15, pnl:GetTall()/2 - h/2)
        end
        entry.Paint = function(s, w, h)
            draw.RoundedBox(0, 0, 0, w, h, Color(self.T.Background.r, self.T.Background.g, self.T.Background.b, 255))
            surface.SetDrawColor(s:IsEditing() and self.T.AccentGold or self.T.Accent)
            surface.DrawOutlinedRect(0, 0, w, h, 1)
            s:DrawTextEntryText(self.T.Text, self.T.Accent, self.T.Text)
        end
        entry.OnChange = function(s)
            local val = tonumber(s:GetValue())
            if val then configTable[key] = val end
        end
    end
    
    -- Helper to create text entry
    local function CreateTextEntry(parentLabel, configTable, key, desc)
        local pnl = vgui.Create("DPanel", scroll)
        pnl:Dock(TOP)
        pnl:SetTall(50)
        pnl:DockMargin(10, 0, 10, 5)
        pnl.Paint = function(s, w, h)
            draw.RoundedBox(0, 0, 0, w, h, Color(self.T.Surface.r, self.T.Surface.g, self.T.Surface.b, 60))
        end

        local lbl = vgui.Create("DLabel", pnl)
        lbl:SetText(parentLabel)
        lbl:SetFont("OpiumUI_Body")
        lbl:SetTextColor(self.T.Text)
        lbl:SetPos(15, 10)
        lbl:SizeToContents()

        if desc then
            local descLbl = vgui.Create("DLabel", pnl)
            descLbl:SetText(desc)
            descLbl:SetFont("OpiumUI_Small")
            descLbl:SetTextColor(self.T.TextDim)
            descLbl:SetPos(15, 28)
            descLbl:SizeToContents()
        end

        local entry = vgui.Create("DTextEntry", pnl)
        entry:SetSize(120, 26)
        entry:SetFont("OpiumUI_Body")
        entry:SetValue(tostring(configTable[key] or ""))
        entry.PerformLayout = function(s, w, h)
            s:SetPos(pnl:GetWide() - w - 15, pnl:GetTall()/2 - h/2)
        end
        entry.Paint = function(s, w, h)
            draw.RoundedBox(0, 0, 0, w, h, Color(self.T.Background.r, self.T.Background.g, self.T.Background.b, 255))
            surface.SetDrawColor(s:IsEditing() and self.T.AccentGold or self.T.Accent)
            surface.DrawOutlinedRect(0, 0, w, h, 1)
            s:DrawTextEntryText(self.T.Text, self.T.Accent, self.T.Text)
        end
        entry.OnChange = function(s)
            configTable[key] = s:GetValue()
        end
    end

    -------------------------------------------------
    -- General
    -------------------------------------------------
    CreateCategoryTitle(OPIUM_UI:Lang("admin_cfg_general") or "Général")
    CreateTextEntry("Language", self.TempConfig, "Language", OPIUM_UI:Lang("admin_cfg_lang_desc") or "'en' pour Anglais, 'fr' pour Français")

    -------------------------------------------------
    -- HUD Interface
    -------------------------------------------------
    CreateCategoryTitle(OPIUM_UI:Lang("admin_cfg_hud") or "Interface HUD")
    self.TempConfig.HUD = self.TempConfig.HUD or {}
    local hudGrp = self.TempConfig.HUD
    CreateToggle(OPIUM_UI:Lang("admin_cfg_hud_enabled") or "Activer HUD Opium", hudGrp, "Enabled", OPIUM_UI:Lang("admin_cfg_hud_enabled_desc") or "Affiche ou cache l'HUD personnalisé")
    CreateTextEntry(OPIUM_UI:Lang("admin_cfg_hud_side") or "Côté du HUD", hudGrp, "LeftSide", OPIUM_UI:Lang("admin_cfg_hud_side_desc") or "'left' ou 'right'")
    CreateNumberEntry(OPIUM_UI:Lang("admin_cfg_hud_scale") or "Échelle du HUD", hudGrp, "Scale", OPIUM_UI:Lang("admin_cfg_hud_scale_desc") or "Multiplicateur de taille (ex: 1.0, 0.8)")
    CreateToggle(OPIUM_UI:Lang("admin_cfg_hud_anim") or "Arrière-plan Animé", hudGrp, "ShowAnimatedBackground", OPIUM_UI:Lang("admin_cfg_hud_anim_desc") or "Afficher l'effet matrix en fond")
    CreateToggle(OPIUM_UI:Lang("admin_cfg_hud_job") or "Afficher Métier", hudGrp, "ShowJob", OPIUM_UI:Lang("admin_cfg_hud_job_desc") or "Afficher le nom du métier sur l'HUD")
    CreateToggle(OPIUM_UI:Lang("admin_cfg_hud_sal") or "Afficher Salaire", hudGrp, "ShowSalary", OPIUM_UI:Lang("admin_cfg_hud_sal_desc") or "Afficher le salaire sur l'HUD")
    CreateToggle(OPIUM_UI:Lang("admin_cfg_hud_ammo") or "Afficher Munitions", hudGrp, "ShowAmmo", OPIUM_UI:Lang("admin_cfg_hud_ammo_desc") or "Afficher les munitions")

    -------------------------------------------------
    -- Personnalisation Visuelle
    -------------------------------------------------
    CreateCategoryTitle(OPIUM_UI:Lang("admin_cfg_visual") or "Personnalisation Visuelle")
    self.TempConfig.Branding = self.TempConfig.Branding or { Title = "OPIUM'S", LogoURL = "" }
    local brand = self.TempConfig.Branding
    CreateTextEntry(OPIUM_UI:Lang("admin_cfg_menu_title") or "Titre du Menu", brand, "Title", OPIUM_UI:Lang("admin_cfg_menu_title_desc") or "Texte principal en haut à gauche")
    CreateTextEntry(OPIUM_UI:Lang("admin_cfg_logo_url") or "URL du Logo", brand, "LogoURL", OPIUM_UI:Lang("admin_cfg_logo_url_desc") or "Lien vers l'image du logo")

    -------------------------------------------------
    -- Modules
    -------------------------------------------------
    CreateCategoryTitle(OPIUM_UI:Lang("admin_cfg_modules") or "Modules (Activation)")
    self.TempConfig.Modules = self.TempConfig.Modules or {}
    local mods = self.TempConfig.Modules
    CreateToggle(OPIUM_UI:Lang("admin_cfg_mod_info") or "Module Informations", mods, "Info", OPIUM_UI:Lang("admin_cfg_mod_info_desc") or "Active/Désactive l'onglet des infos")
    CreateToggle(OPIUM_UI:Lang("admin_cfg_mod_jobs") or "Module Métiers", mods, "Jobs", OPIUM_UI:Lang("admin_cfg_mod_jobs_desc") or "Active/Désactive la sélection des métiers")
    CreateToggle(OPIUM_UI:Lang("admin_cfg_mod_inv") or "Module Inventaire", mods, "Inventory", OPIUM_UI:Lang("admin_cfg_mod_inv_desc") or "Active/Désactive l'inventaire et les caisses")
    CreateToggle(OPIUM_UI:Lang("admin_cfg_mod_gacha") or "Module Tirage (Gacha)", mods, "Gacha", OPIUM_UI:Lang("admin_cfg_mod_gacha_desc") or "Active/Désactive le système de tirage (gacha)")
    CreateToggle(OPIUM_UI:Lang("admin_cfg_mod_char") or "Module Personnage", mods, "Character", OPIUM_UI:Lang("admin_cfg_mod_char_desc") or "Active/Désactive l'aperçu du personnage")
    CreateToggle(OPIUM_UI:Lang("admin_cfg_mod_trade") or "Module Échange", mods, "Trade", OPIUM_UI:Lang("admin_cfg_mod_trade_desc") or "Active/Désactive les échanges sécurisés entre joueurs")
    
    -------------------------------------------------
    -- Jobs
    -------------------------------------------------
    CreateCategoryTitle(OPIUM_UI:Lang("admin_cfg_jobs") or "Paramètres des Métiers")
    self.TempConfig.Jobs = self.TempConfig.Jobs or {}
    local jobsGrp = self.TempConfig.Jobs
    CreateToggle(OPIUM_UI:Lang("admin_cfg_jobs_salary") or "Afficher le salaire", jobsGrp, "ShowSalary", OPIUM_UI:Lang("admin_cfg_jobs_salary_desc") or "Affiche le salaire sur la carte métier")
    CreateToggle(OPIUM_UI:Lang("admin_cfg_jobs_max") or "Afficher les joueurs max", jobsGrp, "ShowMaxPlayers", OPIUM_UI:Lang("admin_cfg_jobs_max_desc") or "Affiche la limite de joueurs (0/4)")
    CreateToggle(OPIUM_UI:Lang("admin_cfg_jobs_cat") or "Afficher les catégories", jobsGrp, "ShowCategories", OPIUM_UI:Lang("admin_cfg_jobs_cat_desc") or "Groupe les métiers par catégorie DarkRP")
    
    -------------------------------------------------
    -- Inventory
    -------------------------------------------------
    CreateCategoryTitle(OPIUM_UI:Lang("admin_cfg_inv") or "Paramètres de l'Inventaire")
    self.TempConfig.Inventory = self.TempConfig.Inventory or {}
    local invGrp = self.TempConfig.Inventory
    CreateNumberEntry(OPIUM_UI:Lang("admin_cfg_inv_slots") or "Nombre d'emplacements", invGrp, "SlotCount", OPIUM_UI:Lang("admin_cfg_inv_slots_desc") or "Capacité maximale de l'inventaire")
    CreateNumberEntry(OPIUM_UI:Lang("admin_cfg_inv_col") or "Nombre de colonnes", invGrp, "Columns", OPIUM_UI:Lang("admin_cfg_inv_col_desc") or "Combien d'objets par ligne")

    -------------------------------------------------
    -- Gacha
    -------------------------------------------------
    CreateCategoryTitle(OPIUM_UI:Lang("admin_cfg_gacha") or "Paramètres du Tirage (Gacha)")
    self.TempConfig.Gacha = self.TempConfig.Gacha or {}
    local gachaGrp = self.TempConfig.Gacha
    CreateToggle(OPIUM_UI:Lang("admin_cfg_gacha_glow") or "Glow de Rareté", gachaGrp, "ShowRarityGlow", OPIUM_UI:Lang("admin_cfg_gacha_glow_desc") or "Active les effets brillants sur les cartes")
    CreateNumberEntry(OPIUM_UI:Lang("admin_cfg_gacha_anim") or "Durée de l'animation", gachaGrp, "AnimationDuration", OPIUM_UI:Lang("admin_cfg_gacha_anim_desc") or "Durée du tirage gacha (ex: 3)")
    
    -- Gacha Rates
    gachaGrp.Rates = gachaGrp.Rates or { common=60, rare=25, epic=10, legend=0.9, transcendent=0.12 }
    CreateCategoryTitle(OPIUM_UI:Lang("admin_cfg_gacha_rates") or "Taux de Drop Gacha (Poids)")
    CreateNumberEntry(OPIUM_UI:Lang("rarity_common") or "Commun (Common)", gachaGrp.Rates, "common", "")
    CreateNumberEntry(OPIUM_UI:Lang("rarity_rare") or "Rare (Rare)", gachaGrp.Rates, "rare", "")
    CreateNumberEntry(OPIUM_UI:Lang("rarity_epic") or "Épique (Epic)", gachaGrp.Rates, "epic", "")
    CreateNumberEntry(OPIUM_UI:Lang("rarity_legend") or "Légendaire (Legend)", gachaGrp.Rates, "legend", "")
    CreateNumberEntry(OPIUM_UI:Lang("rarity_transcendent") or "Transcendant", gachaGrp.Rates, "transcendent", "")
    
    -- Gacha Sell Prices
    gachaGrp.CardSellPrices = gachaGrp.CardSellPrices or { common=100, rare=500, epic=2000, legend=8000, transcendent=50000 }
    CreateCategoryTitle(OPIUM_UI:Lang("admin_cfg_gacha_sell") or "Prix de Vente des Cartes")
    CreateNumberEntry(OPIUM_UI:Lang("rarity_common") or "Commun (Common)", gachaGrp.CardSellPrices, "common", OPIUM_UI:Lang("admin_cfg_gacha_received") or "Argent reçu")
    CreateNumberEntry(OPIUM_UI:Lang("rarity_rare") or "Rare (Rare)", gachaGrp.CardSellPrices, "rare", OPIUM_UI:Lang("admin_cfg_gacha_received") or "Argent reçu")
    CreateNumberEntry(OPIUM_UI:Lang("rarity_epic") or "Épique (Epic)", gachaGrp.CardSellPrices, "epic", OPIUM_UI:Lang("admin_cfg_gacha_received") or "Argent reçu")
    CreateNumberEntry(OPIUM_UI:Lang("rarity_legend") or "Légendaire (Legend)", gachaGrp.CardSellPrices, "legend", OPIUM_UI:Lang("admin_cfg_gacha_received") or "Argent reçu")
    CreateNumberEntry(OPIUM_UI:Lang("rarity_transcendent") or "Transcendant", gachaGrp.CardSellPrices, "transcendent", OPIUM_UI:Lang("admin_cfg_gacha_received") or "Argent reçu")

    -------------------------------------------------
    -- Character
    -------------------------------------------------
    CreateCategoryTitle(OPIUM_UI:Lang("admin_cfg_char") or "Paramètres du Personnage")
    self.TempConfig.Character = self.TempConfig.Character or {}
    local charGrp = self.TempConfig.Character
    CreateToggle(OPIUM_UI:Lang("admin_cfg_char_rot") or "Autoriser la rotation", charGrp, "AllowRotation", OPIUM_UI:Lang("admin_cfg_char_rot_desc") or "Peut-on tourner le modèle 3D ?")
    CreateNumberEntry(OPIUM_UI:Lang("admin_cfg_char_fov") or "FOV Caméra", charGrp, "CameraFOV", OPIUM_UI:Lang("admin_cfg_char_fov_desc") or "Champ de vision (ex: 60)")

    -------------------------------------------------
    -- Shop
    -------------------------------------------------
    CreateCategoryTitle(OPIUM_UI:Lang("admin_cfg_shop") or "Paramètres de la Boutique")
    self.TempConfig.Shop = self.TempConfig.Shop or {}
    local shopGrp = self.TempConfig.Shop
    CreateToggle(OPIUM_UI:Lang("admin_cfg_shop_ent") or "Afficher Entités", shopGrp, "ShowEntities", "Printers, etc")
    CreateToggle(OPIUM_UI:Lang("admin_cfg_shop_wep") or "Afficher Armes", shopGrp, "ShowWeapons", "")
    CreateToggle(OPIUM_UI:Lang("admin_cfg_shop_ammo") or "Afficher Munitions", shopGrp, "ShowAmmo", "")
    CreateToggle(OPIUM_UI:Lang("admin_cfg_shop_ship") or "Afficher Shipments", shopGrp, "ShowShipments", "Caisses d'armes")
    CreateToggle(OPIUM_UI:Lang("admin_cfg_shop_veh") or "Afficher Véhicules", shopGrp, "ShowVehicles", "")

    -- Spacer
    local spacer = vgui.Create("DPanel", scroll)
    spacer:Dock(TOP)
    spacer:SetTall(80)
    spacer.Paint = function() end

    -------------------------------------------------
    -- Save Button (Fixed at Bottom)
    -------------------------------------------------
    local btnContainer = vgui.Create("DPanel", container)
    btnContainer:Dock(BOTTOM)
    btnContainer:SetTall(60)
    btnContainer:DockMargin(0, 10, 0, 0)
    btnContainer.Paint = function(s, w, h)
        draw.RoundedBox(0, 0, 0, w, h, Color(20, 20, 25, 240))
        surface.SetDrawColor(self.T.AccentGold.r, self.T.AccentGold.g, self.T.AccentGold.b, 100)
        surface.DrawOutlinedRect(0, 0, w, h, 1)
    end

    local saveBtn = vgui.Create("DButton", btnContainer)
    saveBtn:Dock(FILL)
    saveBtn:DockMargin(15, 10, 15, 10)
    saveBtn:SetText("")
    saveBtn.HoverFrac = 0
    saveBtn.Paint = function(s, w, h)
        s.HoverFrac = OPIUM_UI.Anim:SmoothLerp(s.HoverFrac, s:IsHovered() and 1 or 0, 15)
        local bg = self.T:LerpColor(s.HoverFrac, Color(30, 50, 30, 200), Color(40, 80, 40, 255))
        draw.RoundedBox(0, 0, 0, w, h, bg)
        surface.SetDrawColor(self.T.Success)
        surface.DrawOutlinedRect(0, 0, w, h, 1)
        draw.SimpleText(OPIUM_UI:Lang("admin_cfg_save") or "SAUVEGARDER ET APPLIQUER", "OpiumUI_Small", w/2, h/2, self.T.Success, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end
    saveBtn.DoClick = function()
        surface.PlaySound("button_click_opium.wav")
        
        -- Filter out functions and weird things just in case before sending
        -- Serialize to JSON (use bIgnoreAutoType = true to preserve mixed keys)
        local payload = util.TableToJSON(self.TempConfig, true)
        if not payload then return end
        
        local compressed = util.Compress(payload)
        
        net.Start("OpiumUI_AdminUpdateConfig")
        net.WriteUInt(#compressed, 32)
        net.WriteData(compressed, #compressed)
        net.SendToServer()
    end
end

function PANEL:Paint(w, h)
    -- Transparent
end

vgui.Register("OpiumUI_AdminPanel", PANEL, "DPanel")

-- Listen for inventory from server (Admin View)
net.Receive("OpiumUI_AdminSendInv", function()
    local target = net.ReadEntity()
    local itemsCount = net.ReadUInt(16)
    local items = {}
    for i = 1, itemsCount do
        local class = net.ReadString()
        local qty = net.ReadUInt(16)
        items[class] = qty
    end
    
    local cardsCount = net.ReadUInt(16)
    local cards = {}
    for i = 1, cardsCount do
        local idx = net.ReadUInt(16)
        local rarity = net.ReadString()
        cards[idx] = rarity
    end
    
    -- Search inside the admin popup (OPIUM_UI.AdminPopup) for the admin panel
    local popup = OPIUM_UI.AdminPopup
    if IsValid(popup) then
        for _, child in ipairs(popup:GetChildren()) do
            if child.ClassName == "OpiumUI_AdminPanel" and child._invSelectedPlayer == target then
                child:RefreshInventory(items, cards)
                return
            end
        end
    end

    -- Fallback: also search via the main menu structure
    local mainFrame = OPIUM_UI.Menu
    if IsValid(mainFrame) then
        local content = mainFrame.ContentArea
        if IsValid(content) then
            for _, child in ipairs(content:GetChildren()) do
                if child.ClassName == "OpiumUI_SettingsPanel" then
                    if IsValid(child.Container) then
                        for _, pnl in ipairs(child.Container:GetChildren()) do
                            if pnl.ClassName == "OpiumUI_AdminPanel" and pnl._invSelectedPlayer == target then
                                pnl:RefreshInventory(items, cards)
                                return
                            end
                        end
                    end
                end
            end
        end
    end
end)

-- Blacklist sync from server
net.Receive("OpiumUI_BlacklistSync", function()
    local count = net.ReadUInt(16)
    local list = {}
    for i = 1, count do
        table.insert(list, net.ReadString())
    end
    OPIUM_UI.Config.Inventory = OPIUM_UI.Config.Inventory or {}
    OPIUM_UI.Config.Inventory.BlacklistedWeapons = list
    hook.Run("OpiumUI_BlacklistUpdated")
end)

-- Global Config sync from server
net.Receive("OpiumUI_ConfigSync", function()
    local dataLen = net.ReadUInt(32)
    if dataLen > 1024 * 50 then return end -- Sanity check

    local compressed = net.ReadData(dataLen)
    local jsonStr = util.Decompress(compressed)
    if not jsonStr then return end

    local ok, newConfig = pcall(util.JSONToTable, jsonStr)
    if ok and istable(newConfig) then
        table.Merge(OPIUM_UI.Config, newConfig)
        hook.Run("OpiumUI_ConfigUpdated")
    end
end)




