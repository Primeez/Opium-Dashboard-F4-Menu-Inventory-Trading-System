--[[
    Opium's UI - Cosmetics Selection Panel
    Bodygroups, skins, and accessories customization
]]

local PANEL = {}

function PANEL:Init()
    self.T = OPIUM_UI.Theme
    self.ModelPanelRef = nil

    -- Section title
    self.Title = vgui.Create("DLabel", self)
    self.Title:SetText(OPIUM_UI:Lang("char_cosmetics"))
    self.Title:SetFont("OpiumUI_SubHeader")
    self.Title:SetTextColor(self.T.Text)
    self.Title:Dock(TOP)
    self.Title:DockMargin(0, 0, 0, 10)
    self.Title:SetTall(25)

    -- Scrollable options list
    self.Scroll = vgui.Create("OpiumUI_ScrollPanel", self)
    self.Scroll:Dock(FILL)

    -- Options container
    self.OptionsList = vgui.Create("DListLayout", self.Scroll)
    self.OptionsList:Dock(FILL)
    self.OptionsList:DockMargin(0, 0, 0, 0)

    -- Buttons at the bottom
    self.BtnArea = vgui.Create("DPanel", self)
    self.BtnArea:Dock(BOTTOM)
    self.BtnArea:SetTall(50)
    self.BtnArea:DockMargin(0, 10, 0, 0)
    self.BtnArea.Paint = function() end

    self.ApplyBtn = vgui.Create("DButton", self.BtnArea)
    self.ApplyBtn:Dock(LEFT)
    self.ApplyBtn:SetWide(160)
    self.ApplyBtn:DockMargin(0, 5, 10, 5)
    self.ApplyBtn:SetText("")
    self.ApplyBtn.HoverFrac = 0
    self.ApplyBtn.Paint = function(pnl, w, h)
        pnl.HoverFrac = OPIUM_UI.Anim:SmoothLerp(pnl.HoverFrac, pnl:IsHovered() and 1 or 0, 15)
        local hf = pnl.HoverFrac
        
        local skew = 10
        local poly = {
            { x = skew, y = 0 }, { x = w, y = 0 },
            { x = w - skew, y = h }, { x = 0, y = h },
        }
        
        draw.NoTexture()
        local bgBase = Color(30, 45, 30, 220)
        local bgHover = Color(40, 65, 40, 255)
        surface.SetDrawColor(self.T:LerpColor(hf, bgBase, bgHover))
        surface.DrawPoly(poly)
        
        surface.SetDrawColor(self.T.Success.r, self.T.Success.g, self.T.Success.b, 100 + hf * 155)
        surface.DrawLine(poly[4].x, poly[4].y, poly[3].x, poly[3].y)
        surface.DrawLine(poly[4].x, poly[4].y-1, poly[3].x, poly[3].y-1)
        
        draw.SimpleText(OPIUM_UI:Lang("char_apply"), "OpiumUI_Body", w/2, h/2, self.T.Text, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end
    self.ApplyBtn.DoClick = function() self:ApplyChanges() end

    self.ResetBtn = vgui.Create("DButton", self.BtnArea)
    self.ResetBtn:Dock(LEFT)
    self.ResetBtn:SetWide(160)
    self.ResetBtn:DockMargin(0, 5, 0, 5)
    self.ResetBtn:SetText("")
    self.ResetBtn.HoverFrac = 0
    self.ResetBtn.Paint = function(pnl, w, h)
        pnl.HoverFrac = OPIUM_UI.Anim:SmoothLerp(pnl.HoverFrac, pnl:IsHovered() and 1 or 0, 15)
        local hf = pnl.HoverFrac
        
        local skew = 10
        local poly = {
            { x = skew, y = 0 }, { x = w, y = 0 },
            { x = w - skew, y = h }, { x = 0, y = h },
        }
        
        draw.NoTexture()
        local bgBase = Color(45, 25, 25, 220)
        local bgHover = Color(65, 30, 30, 255)
        surface.SetDrawColor(self.T:LerpColor(hf, bgBase, bgHover))
        surface.DrawPoly(poly)
        
        surface.SetDrawColor(self.T.Danger.r, self.T.Danger.g, self.T.Danger.b, 100 + hf * 155)
        surface.DrawLine(poly[4].x, poly[4].y, poly[3].x, poly[3].y)
        surface.DrawLine(poly[4].x, poly[4].y-1, poly[3].x, poly[3].y-1)
        
        draw.SimpleText(OPIUM_UI:Lang("char_reset"), "OpiumUI_Body", w/2, h/2, self.T.Text, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end
    self.ResetBtn.DoClick = function() self:ResetChanges() end
end

function PANEL:SetModelPanel(modelPanel)
    self.ModelPanelRef = modelPanel
    self:PopulateOptions()
end

function PANEL:PopulateOptions()
    self.OptionsList:Clear()

    if not IsValid(self.ModelPanelRef) then return end

    local ent = self.ModelPanelRef:GetEntity()
    if not IsValid(ent) then return end

    -- Skin selector
    local skinCount = ent:SkinCount()
    if skinCount and skinCount > 1 then
        self:AddSkinSelector(skinCount)
    end

    -- Bodygroup selectors
    local bgCount = ent:GetNumBodyGroups()
    for i = 0, bgCount - 1 do
        local bgName = ent:GetBodygroupName(i)
        local bgMax = ent:GetBodygroupCount(i) - 1

        if bgMax > 0 then
            self:AddBodygroupSelector(i, bgName, bgMax)
        end
    end

    if skinCount <= 1 and bgCount <= 1 then
        local noOptions = vgui.Create("DLabel", self.OptionsList)
        noOptions:SetText("Aucune option disponible pour ce modèle")
        noOptions:SetFont("OpiumUI_Body")
        noOptions:SetTextColor(self.T.TextDim)
        noOptions:SetTall(40)
        noOptions:SetContentAlignment(5)
        noOptions:Dock(TOP)
    end
end

function PANEL:AddSkinSelector(skinCount)
    local container = self:CreateOptionContainer(OPIUM_UI:Lang("char_skin"))

    local leftBtn = vgui.Create("DButton", container)
    leftBtn:Dock(LEFT)
    leftBtn:SetWide(30)
    leftBtn:SetText("<")
    leftBtn:SetFont("OpiumUI_Body")
    leftBtn:SetTextColor(self.T.Text)
    leftBtn.Paint = function(pnl, w, h)
        if pnl:IsHovered() then draw.RoundedBox(4, 0, 0, w, h, ColorAlpha(self.T.Accent, 100)) end
    end

    local rightBtn = vgui.Create("DButton", container)
    rightBtn:Dock(RIGHT)
    rightBtn:SetWide(30)
    rightBtn:SetText(">")
    rightBtn:SetFont("OpiumUI_Body")
    rightBtn:SetTextColor(self.T.Text)
    rightBtn.Paint = function(pnl, w, h)
        if pnl:IsHovered() then draw.RoundedBox(4, 0, 0, w, h, ColorAlpha(self.T.Accent, 100)) end
    end

    local currentSkin = 0
    if IsValid(self.ModelPanelRef) then
        local ent = self.ModelPanelRef:GetEntity()
        if IsValid(ent) then
            currentSkin = ent:GetSkin() or 0
        end
    end
    
    local valLabel = vgui.Create("DLabel", container)
    valLabel:Dock(FILL)
    valLabel:SetText(currentSkin .. " / " .. (skinCount - 1))
    valLabel:SetFont("OpiumUI_Body")
    valLabel:SetTextColor(self.T.AccentGold)
    valLabel:SetContentAlignment(5)
    leftBtn.DoClick = function()
        currentSkin = math.Clamp(currentSkin - 1, 0, skinCount - 1)
        valLabel:SetText(currentSkin .. " / " .. (skinCount - 1))
        if IsValid(self.ModelPanelRef) then
            local ent = self.ModelPanelRef:GetEntity()
            if IsValid(ent) then ent:SetSkin(currentSkin) end
        end
        surface.PlaySound("UI/buttonrol.wav")
    end
    rightBtn.DoClick = function()
        currentSkin = math.Clamp(currentSkin + 1, 0, skinCount - 1)
        valLabel:SetText(currentSkin .. " / " .. (skinCount - 1))
        if IsValid(self.ModelPanelRef) then
            local ent = self.ModelPanelRef:GetEntity()
            if IsValid(ent) then ent:SetSkin(currentSkin) end
        end
        surface.PlaySound("UI/buttonrol.wav")
    end
end

function PANEL:AddBodygroupSelector(bgIndex, bgName, bgMax)
    local container = self:CreateOptionContainer(bgName)

    local leftBtn = vgui.Create("DButton", container)
    leftBtn:Dock(LEFT)
    leftBtn:SetWide(30)
    leftBtn:SetText("<")
    leftBtn:SetFont("OpiumUI_Body")
    leftBtn:SetTextColor(self.T.Text)
    leftBtn.Paint = function(pnl, w, h)
        if pnl:IsHovered() then draw.RoundedBox(4, 0, 0, w, h, ColorAlpha(self.T.Accent, 100)) end
    end

    local rightBtn = vgui.Create("DButton", container)
    rightBtn:Dock(RIGHT)
    rightBtn:SetWide(30)
    rightBtn:SetText(">")
    rightBtn:SetFont("OpiumUI_Body")
    rightBtn:SetTextColor(self.T.Text)
    rightBtn.Paint = function(pnl, w, h)
        if pnl:IsHovered() then draw.RoundedBox(4, 0, 0, w, h, ColorAlpha(self.T.Accent, 100)) end
    end

    local currentBg = 0
    if IsValid(self.ModelPanelRef) then
        local ent = self.ModelPanelRef:GetEntity()
        if IsValid(ent) then
            currentBg = ent:GetBodygroup(bgIndex) or 0
        end
    end

    local valLabel = vgui.Create("DLabel", container)
    valLabel:Dock(FILL)
    valLabel:SetText(currentBg .. " / " .. bgMax)
    valLabel:SetFont("OpiumUI_Body")
    valLabel:SetTextColor(self.T.AccentGold)
    valLabel:SetContentAlignment(5)
    leftBtn.DoClick = function()
        currentBg = math.Clamp(currentBg - 1, 0, bgMax)
        valLabel:SetText(currentBg .. " / " .. bgMax)
        if IsValid(self.ModelPanelRef) then
            local ent = self.ModelPanelRef:GetEntity()
            if IsValid(ent) then ent:SetBodygroup(bgIndex, currentBg) end
        end
        surface.PlaySound("UI/buttonrol.wav")
    end
    rightBtn.DoClick = function()
        currentBg = math.Clamp(currentBg + 1, 0, bgMax)
        valLabel:SetText(currentBg .. " / " .. bgMax)
        if IsValid(self.ModelPanelRef) then
            local ent = self.ModelPanelRef:GetEntity()
            if IsValid(ent) then ent:SetBodygroup(bgIndex, currentBg) end
        end
        surface.PlaySound("UI/buttonrol.wav")
    end
end

function PANEL:CreateOptionContainer(label)
    local wrap = vgui.Create("DPanel", self.OptionsList)
    wrap:Dock(TOP)
    wrap:SetTall(60)
    wrap:DockMargin(0, 0, 0, 10)
    wrap.HoverFrac = 0
    wrap.Paint = function(pnl, w, h)
        pnl.HoverFrac = OPIUM_UI.Anim:SmoothLerp(pnl.HoverFrac, pnl:IsChildHovered() and 1 or 0, 12)
        local hf = pnl.HoverFrac
        
        -- Angled Shard Background
        local skew = 10
        local poly = {
            { x = skew, y = 0 },
            { x = w, y = 0 },
            { x = w - skew, y = h },
            { x = 0, y = h },
        }
        
        draw.NoTexture()
        local bgDark = self.T:LerpColor(hf * 0.5, Color(16, 12, 24, 200), Color(24, 18, 36, 240))
        surface.SetDrawColor(bgDark)
        surface.DrawPoly(poly)
        
        -- Left glowing accent
        surface.SetDrawColor(self.T.Accent.r, self.T.Accent.g, self.T.Accent.b, 100 + hf * 155)
        surface.DrawLine(poly[1].x, poly[1].y, poly[4].x, poly[4].y)
        surface.DrawLine(poly[1].x+1, poly[1].y, poly[4].x+1, poly[4].y)
    end

    local lbl = vgui.Create("DLabel", wrap)
    lbl:SetText(string.upper(label))
    lbl:SetFont("OpiumUI_Small")
    lbl:SetTextColor(self.T.TextDim)
    lbl:Dock(TOP)
    lbl:DockMargin(15, 4, 8, 0)
    lbl:SetTall(16)

    local controlArea = vgui.Create("DPanel", wrap)
    controlArea:Dock(FILL)
    controlArea:DockMargin(15, 0, 15, 5)
    controlArea.Paint = function() end

    return controlArea
end

function PANEL:ApplyChanges()
    if not IsValid(self.ModelPanelRef) then return end
    local ent = self.ModelPanelRef:GetEntity()
    if not IsValid(ent) then return end

    local currentSkin = ent:GetSkin() or 0
    local bgCount = ent:GetNumBodyGroups()
    
    -- Count how many bodygroups we are actually sending
    local validBgs = {}
    for i = 0, bgCount - 1 do
        local val = ent:GetBodygroup(i)
        if val then
            table.insert(validBgs, { id = i, val = val })
        end
    end

    net.Start("OpiumUI_UpdateCosmetics")
        net.WriteUInt(currentSkin, 8)
        net.WriteUInt(#validBgs, 8)
        for _, bg in ipairs(validBgs) do
            net.WriteUInt(bg.id, 8)
            net.WriteUInt(bg.val, 8)
        end
    net.SendToServer()

    surface.PlaySound("UI/buttonclick.wav")
    
    -- Notification
    if DarkRP and DarkRP.notify then
        DarkRP.notify(LocalPlayer(), 0, 3, "Cosmétiques appliqués avec succès.")
    else
        MsgC(Color(34, 197, 94), "[Opium's UI] ", Color(255, 255, 255), "Apparence sauvegardée !\n")
    end
end

function PANEL:ResetChanges()
    if IsValid(self.ModelPanelRef) then
        local ent = self.ModelPanelRef:GetEntity()
        if IsValid(ent) then
            ent:SetSkin(0)
            for i = 0, ent:GetNumBodyGroups() - 1 do
                ent:SetBodygroup(i, 0)
            end
        end
    end
    self:PopulateOptions()
    surface.PlaySound("UI/buttonclick.wav")
end

function PANEL:Paint(w, h)
    -- Transparent
end

vgui.Register("OpiumUI_Cosmetics", PANEL, "DPanel")
