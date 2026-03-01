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
        { id = "economy",   label = "Administration Economie" },
        { id = "blacklist", label = "Blacklist Inventaire" },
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
            draw.RoundedBox(6, 0, 0, w, h, Color(self.T.Surface.r, self.T.Surface.g, self.T.Surface.b, bgAlpha))

            if isActive then
                surface.SetDrawColor(self.T.AccentGold.r, self.T.AccentGold.g, self.T.AccentGold.b, 150)
                surface.DrawOutlinedRect(0, 0, w, h, 1)
                draw.RoundedBoxEx(6, 0, h - 3, w, 3, self.T.AccentGold, false, false, true, true)
            elseif hf > 0.01 then
                surface.SetDrawColor(self.T.Accent.r, self.T.Accent.g, self.T.Accent.b, hf * 60)
                surface.DrawOutlinedRect(0, 0, w, h, 1)
            end

            local col = isActive and self.T.AccentGold or self.T:LerpColor(hf, self.T.TextDim, self.T.Text)
            draw.SimpleText(tab.label, "OpiumUI_Body", w/2, h/2, col, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        end
        btn.DoClick = function(pnl)
            surface.PlaySound("UI/buttonclick.wav")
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
        draw.RoundedBox(6, 0, 0, w, h, Color(self.T.Surface.r, self.T.Surface.g, self.T.Surface.b, 200))
        surface.SetDrawColor(self.T.Accent.r, self.T.Accent.g, self.T.Accent.b, 50)
        surface.DrawOutlinedRect(0, 0, w, h, 1)
    end

    local playerList = vgui.Create("DScrollPanel", playerListWrapper)
    playerList:Dock(FILL)
    playerList:DockMargin(5, 5, 5, 5)
    playerList.Paint = function() end

    local detailsArea = vgui.Create("DPanel", container)
    detailsArea:Dock(FILL)
    detailsArea.Paint = function(pnl, w, h)
        draw.RoundedBox(6, 0, 0, w, h, Color(self.T.Surface.r, self.T.Surface.g, self.T.Surface.b, 150))
        surface.SetDrawColor(self.T.Accent.r, self.T.Accent.g, self.T.Accent.b, 50)
        surface.DrawOutlinedRect(0, 0, w, h, 1)
    end

    self._ecoSelectedPlayer = nil
    self._ecoDetailsArea = detailsArea

    -- Populate players
    for _, ply in ipairs(player.GetHumans()) do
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
            draw.RoundedBox(4, 0, 0, w, h, ColorAlpha(self.T.Accent, bgAlpha))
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
                surface.PlaySound("UI/buttonclick.wav")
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
        draw.RoundedBox(6, 0, 0, w, h, Color(self.T.Surface.r, self.T.Surface.g, self.T.Surface.b, 200))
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
        draw.RoundedBox(4, 0, 0, w, h, Color(self.T.Background.r, self.T.Background.g, self.T.Background.b, 255))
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
        surface.PlaySound("buttons/blip1.wav")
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
            draw.RoundedBox(4, 0, 0, w, h, self.T:LerpColor(pnl.HoverFrac, bgFrom, bgTo))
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
        draw.RoundedBox(4, 0, 0, w, h, Color(self.T.Background.r, self.T.Background.g, self.T.Background.b, 255))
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
        draw.RoundedBox(4, 0, 0, w, h, self.T:LerpColor(pnl.HoverFrac, Color(45, 20, 20, 200), Color(80, 30, 30, 255)))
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
        surface.PlaySound("buttons/blip1.wav")
    end

    -- Search bar
    local searchEntry = vgui.Create("DTextEntry", container)
    searchEntry:Dock(TOP)
    searchEntry:SetTall(32)
    searchEntry:DockMargin(0, 0, 0, 8)
    searchEntry:SetFont("OpiumUI_Body")
    searchEntry:SetPlaceholderText("Rechercher une arme...")
    searchEntry.Paint = function(pnl, w, h)
        draw.RoundedBox(4, 0, 0, w, h, Color(self.T.Background.r, self.T.Background.g, self.T.Background.b, 200))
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
        draw.RoundedBox(4, 0, 0, w, h, Color(self.T.Background.r, self.T.Background.g, self.T.Background.b, 180))
        surface.SetDrawColor(self.T.Accent.r, self.T.Accent.g, self.T.Accent.b, 30)
        surface.DrawOutlinedRect(0, 0, w, h, 1)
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
        draw.RoundedBox(2, 0, 0, w, h, Color(self.T.AccentGold.r, self.T.AccentGold.g, self.T.AccentGold.b, 150))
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
                    draw.RoundedBox(4, 0, 0, w, h, Color(self.T.Surface.r, self.T.Surface.g, self.T.Surface.b, 150 + hf * 80))
                    draw.RoundedBoxEx(4, 0, 0, 3, h, ColorAlpha(self.T.Danger, 150 + hf * 105), true, false, true, false)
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
                    draw.RoundedBox(4, 0, 0, w, h, self.T:LerpColor(pnl.HoverFrac, Color(20, 40, 20, 150), Color(30, 70, 30, 255)))
                    surface.SetDrawColor(self.T.Success)
                    surface.DrawOutlinedRect(0, 0, w, h, 1)
                    draw.SimpleText("RETIRER", "OpiumUI_Tag", w/2, h/2, self.T.Success, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
                end
                removeBtn.DoClick = function()
                    net.Start("OpiumUI_BlacklistRemove")
                    net.WriteString(wepClass)
                    net.SendToServer()
                    surface.PlaySound("buttons/blip1.wav")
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

function PANEL:Paint(w, h)
    -- Transparent
end

vgui.Register("OpiumUI_AdminPanel", PANEL, "DPanel")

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
