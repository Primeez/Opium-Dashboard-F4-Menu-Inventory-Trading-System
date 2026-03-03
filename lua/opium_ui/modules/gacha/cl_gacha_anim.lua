--[[
    Opium's UI - Gacha Animation
    Fullscreen Custom-style animated reveal
]]

OPIUM_UI.GachaAnim = {}

--- Get the color for a rarity level
function OPIUM_UI.GachaAnim:GetRarityColor(rarity)
    local colors = {
        common       = Color(180, 180, 180),
        rare         = Color(59, 130, 246),
        epic         = Color(138, 43, 226),
        legend       = Color(255, 185, 50),
        transcendent = Color(255, 60, 100), -- Intense Pinkish Red for ultimate rarity
    }
    return colors[rarity] or colors.common
end

--- Get rarity display name
function OPIUM_UI.GachaAnim:GetRarityName(rarity)
    local names = {
        common       = "Commun",
        rare         = "Rare",
        epic         = "Épique",
        legend       = "Légendaire",
        transcendent = "Transcendant",
    }
    return names[rarity] or "Commun"
end

--- Get rarity icon
function OPIUM_UI.GachaAnim:GetRarityIcon(rarity)
    if not OPIUM_UI.GachaAnim.RarityIcons then
        OPIUM_UI.GachaAnim.RarityIcons = {
            common       = Material("opium_ui/gacha/card_rarity/common.png", "noclamp smooth"),
            rare         = Material("opium_ui/gacha/card_rarity/rare.png", "noclamp smooth"),
            epic         = Material("opium_ui/gacha/card_rarity/epic.png", "noclamp smooth"),
            legend       = Material("opium_ui/gacha/card_rarity/legendary.png", "noclamp smooth"),
            transcendent = Material("opium_ui/gacha/card_rarity/transcendent.png", "noclamp smooth"),
        }
    end
    return OPIUM_UI.GachaAnim.RarityIcons[rarity] or OPIUM_UI.GachaAnim.RarityIcons.common
end

OPIUM_UI.TestForceTranscendent = false

hook.Add("OnPlayerChat", "OpiumUI_ForceTranscendentCommand", function(ply, text)
    if ply == LocalPlayer() and string.lower(text) == "/force_transcendant" then
        OPIUM_UI.TestForceTranscendent = not OPIUM_UI.TestForceTranscendent
        chat.AddText(Color(255, 60, 100), "[Opium Gacha] ", color_white, "Force Transcendant (100% Drop): " .. (OPIUM_UI.TestForceTranscendent and "ACTIVÉ" or "DÉSACTIVÉ"))
        return true -- Hide from public chat
    end
end)

--- Generate mock results for testing
function OPIUM_UI.GachaAnim:MockResults(count)
    local pool = {
        { name = "Itadori Yuji",      rarity = "rare" },
        { name = "Fushiguro Megumi",  rarity = "rare" },
        { name = "Nobara Kugisaki",   rarity = "rare" },
        { name = "Gojo Satoru",       rarity = "transcendent" },
        { name = "Sukuna",            rarity = "legend" },
        { name = "Todo Aoi",          rarity = "epic" },
        { name = "Nanami Kento",      rarity = "epic" },
        { name = "Maki Zenin",        rarity = "common" },
        { name = "Panda",             rarity = "common" },
        { name = "Inumaki Toge",      rarity = "rare" },
    }

    local results = {}
    for i = 1, count do
        if OPIUM_UI.TestForceTranscendent then
            table.insert(results, { name = "Gojo Satoru", rarity = "transcendent" })
            continue
        end

        local roll = math.random(1, 100)
        local pick
        if roll <= 2 then
            pick = pool[4] -- transcendent (Gojo) 2%
        elseif roll <= 8 then
            pick = pool[5] -- legend (Sukuna) 6%
        elseif roll <= 20 then
            pick = pool[math.random(6, 7)] -- epic 12%
        elseif roll <= 55 then
            pick = pool[math.random(1, 3)] -- rare 35%
        else
            pick = pool[math.random(8, 10)] -- common 45%
        end
        table.insert(results, { name = pick.name, rarity = pick.rarity })
    end
    return results
end

--- Play the full summoning animation
function OPIUM_UI.GachaAnim:Play(results)
    local T = OPIUM_UI.Theme

    -- Create fullscreen overlay
    local overlay = vgui.Create("DPanel")
    overlay:SetSize(ScrW(), ScrH())
    overlay:MakePopup()
    overlay:SetKeyboardInputEnabled(false)
    overlay.StartTime = CurTime()
    overlay.Phase = 1  -- 1=buildup, 2=flash, 3=reveal
    overlay.Results = results
    overlay.RevealIndex = 0
    overlay.LastReveal = 0
    overlay.T = T

    -- Sort by rarity (best last)
    local rarityOrder = { common = 1, rare = 2, epic = 3, legend = 4, transcendent = 5 }
    table.sort(overlay.Results, function(a, b)
        return (rarityOrder[a.rarity] or 0) < (rarityOrder[b.rarity] or 0)
    end)

    -- Detect if we have any transcendent cards (for Phase 4)
    overlay.HasTranscendent = false
    for _, res in ipairs(overlay.Results) do
        if res.rarity == "transcendent" then
            overlay.HasTranscendent = true
            break
        end
    end

    -- Phase descriptions:
    -- 1: Buildup
    -- 2: Flash
    -- 3: Reveal cards
    -- 4: Transcendent solo presentation
    -- 5: Final layout summary
    overlay.Phase = 1

    overlay.Think = function(pnl)
        local elapsed = CurTime() - pnl.StartTime

        if pnl.Phase == 1 and elapsed > 2.2 then
            pnl.Phase = 2
            pnl.FlashStart = CurTime()
            surface.PlaySound("ambient/energy/whiteflash.wav")
        elseif pnl.Phase == 2 and elapsed > 3.0 then
            pnl.Phase = 3
            pnl.RevealStart = CurTime()
            pnl.RevealIndex = 0
            pnl.LastReveal = CurTime()
        end

        if pnl.Phase == 3 then
            local revealDelay = (#pnl.Results > 1) and 0.6 or 0
            if pnl.RevealIndex < #pnl.Results then
                if CurTime() - pnl.LastReveal > revealDelay then
                    pnl.RevealIndex = pnl.RevealIndex + 1
                    pnl.LastReveal = CurTime()
                    surface.PlaySound("buttons/button9.wav")
                    
                    -- NEW: Auto transition to Phase 4 on transcendent draw
                    if pnl.Results[pnl.RevealIndex].rarity == "transcendent" then
                        pnl.Phase = 4
                        pnl.TranscendentStart = CurTime()
                        pnl.TranscendentCardIdx = pnl.RevealIndex
                        surface.PlaySound("weapons/physcannon/energy_sing_explosion2.wav")
                    end
                end
            else
                -- Auto transition to Phase 5 when all cards are revealed and no transcendent stopped it
                if CurTime() - pnl.LastReveal > 1.2 then
                    pnl.Phase = 5
                    pnl.Phase5TransitionStart = CurTime()
                end
            end
        end
    end

    overlay.OnMousePressed = function(pnl, key)
        if pnl.Phase == 3 then
            if pnl.RevealIndex < #pnl.Results then
                -- Still revealing? Skip remainder of drawing
                pnl.RevealIndex = #pnl.Results
            else
                -- Finished revealing, advance to next step
                if pnl.HasTranscendent then
                    pnl.Phase = 4
                    pnl.TranscendentStart = CurTime()
                    for i=1, #pnl.Results do
                        if pnl.Results[i].rarity == "transcendent" then pnl.TranscendentCardIdx = i break end
                    end
                    surface.PlaySound("weapons/physcannon/energy_sing_explosion2.wav")
                else
                    pnl.Phase = 5
                    pnl.Phase5TransitionStart = CurTime()
                end
            end
        elseif pnl.Phase == 4 then
            -- Click to transition to Phase 5
            pnl.Phase = 5
            pnl.RevealIndex = #pnl.Results -- Just in case
            pnl.Phase5TransitionStart = CurTime() -- Start transition animation
        elseif pnl.Phase == 5 then
            local p5Elapsed = CurTime() - (pnl.Phase5TransitionStart or 0)
            if p5Elapsed > 0.5 then
                pnl:Remove()
            end
        end
    end

    overlay.Paint = function(pnl, w, h)
        local T = pnl.T
        local time = CurTime()
        local elapsed = time - pnl.StartTime
        local cx, cy = w / 2, h / 2

        -- ═══════════════════════════════════
        -- PHASE 1: CURSED ENERGY BUILDUP
        -- ═══════════════════════════════════
        if pnl.Phase == 1 then
            local bgAlpha = math.min(elapsed / 2 * 220, 220)
            surface.SetDrawColor(5, 2, 15, bgAlpha)
            surface.DrawRect(0, 0, w, h)

            local intensity = math.min(elapsed / 2, 1)

            for layer = 5, 1, -1 do
                local auraR = 50 + layer * 40 * intensity + math.sin(time * 3) * 10
                local auraAlpha = intensity * (30 - layer * 4)
                draw.RoundedBox(auraR, cx - auraR, cy - auraR, auraR * 2, auraR * 2,
                    ColorAlpha(T.Accent, auraAlpha))
            end

            local ringSpeed = 1 + intensity * 8
            for ring = 1, 4 do
                local ringR = 80 + ring * 30 * intensity
                local dir = (ring % 2 == 0) and -1 or 1
                local rot = time * ringSpeed * dir * (0.5 + ring * 0.2)
                local segs = 48

                for i = 0, segs - 1 do
                    if i % 6 < 3 then
                        local a1 = rot + (i / segs) * math.pi * 2
                        local a2 = rot + ((i + 1) / segs) * math.pi * 2
                        local x1, y1 = cx + math.cos(a1) * ringR, cy + math.sin(a1) * ringR
                        local x2, y2 = cx + math.cos(a2) * ringR, cy + math.sin(a2) * ringR
                        surface.SetDrawColor(T.Accent.r, T.Accent.g, T.Accent.b, 60 + intensity * 120)
                        surface.DrawLine(x1, y1, x2, y2)
                    end
                end
            end

            for i = 1, 20 do
                local angle = (i / 20) * math.pi * 2 + time * 0.5
                local dist = (300 - intensity * 250) + math.sin(time * 4 + i) * 20
                local px = cx + math.cos(angle) * dist
                local py = cy + math.sin(angle) * dist
                local pSize = 2 + intensity * 3
                local pAlpha = intensity * 150

                draw.RoundedBox(pSize, px - pSize, py - pSize,
                    pSize * 2, pSize * 2,
                    ColorAlpha(T.AccentGold, pAlpha))
            end

            if intensity > 0.5 then
                local textFade = (intensity - 0.5) * 2
                T:DrawTextShadow("Tirage en cours", "OpiumUI_GachaTitle", cx, cy + 80,
                    ColorAlpha(T.AccentGold, textFade * 200), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
            end

            if intensity > 0.7 then
                local shake = (intensity - 0.7) * 10
                local ox = math.sin(time * 30) * shake
                local oy = math.cos(time * 25) * shake
                pnl:SetPos(ox, oy)
            end

        -- ═══════════════════════════════════
        -- PHASE 2: FLASH
        -- ═══════════════════════════════════
        elseif pnl.Phase == 2 then
            pnl:SetPos(0, 0)

            local flashElapsed = time - pnl.FlashStart
            local flashAlpha = 255
            if flashElapsed < 0.3 then
                flashAlpha = (flashElapsed / 0.3) * 255
            elseif flashElapsed > 0.5 then
                flashAlpha = math.max(0, 255 - (flashElapsed - 0.5) * 500)
            end

            surface.SetDrawColor(5, 2, 15, 240)
            surface.DrawRect(0, 0, w, h)

            surface.SetDrawColor(255, 255, 255, flashAlpha)
            surface.DrawRect(0, 0, w, h)

            if flashElapsed > 0.1 then
                local ringR = (flashElapsed - 0.1) * 800
                local ringAlpha = math.max(0, 200 - flashElapsed * 300)
                draw.RoundedBox(ringR, cx - ringR, cy - ringR, ringR * 2, ringR * 2,
                    ColorAlpha(T.AccentGold, ringAlpha))
            end

        -- ═══════════════════════════════════
        -- PHASE 3: CARD REVEAL (and PHASE 5 Final)
        -- ═══════════════════════════════════
        elseif pnl.Phase == 3 or pnl.Phase == 5 then
            -- Blur the background to focus on cards
            local blurMat = OPIUM_UI._blurMat
            if not blurMat then
                OPIUM_UI._blurMat = Material("pp/blurscreen")
                blurMat = OPIUM_UI._blurMat
            end
            surface.SetDrawColor(255, 255, 255, 255)
            surface.SetMaterial(blurMat)
            render.UpdateScreenEffectTexture()
            
            for i = 1, 3 do
                blurMat:SetFloat("$blur", i * 2)
                blurMat:Recompute()
                render.UpdateScreenEffectTexture()
                surface.DrawTexturedRect(0, 0, w, h)
            end
            
            -- Darken the blur
            surface.SetDrawColor(8, 4, 18, 220)
            surface.DrawRect(0, 0, w, h)

            for i = 1, 15 do
                local px = (math.sin(time * 0.3 + i * 1.7) * 0.5 + 0.5) * w
                local py = (math.cos(time * 0.2 + i * 2.3) * 0.5 + 0.5) * h
                local pAlpha = 30 + math.sin(time * 2 + i) * 20
                draw.RoundedBox(2, px - 2, py - 2, 4, 4, ColorAlpha(T.Accent, pAlpha))
            end

            local SHARD_IMAGES = {
                "opium_ui/jobs/suguru_job_shard.png",
                "opium_ui/jobs/mahito_job_shard.png",
                "opium_ui/jobs/maki_job_shard.png",
                "opium_ui/jobs/gojo_two_job_shard.png",
                "opium_ui/jobs/yuta_job_shard.png",
                "opium_ui/jobs/kasumi_miwa_shard.png",
                "opium_ui/jobs/nobara_job_shard.png",
                "opium_ui/jobs/itadori_two_job_shard.png",
                "opium_ui/jobs/yuta_two_job_shard.png"
            }

            local SHARD_MAP = {
                ["Itadori Yuji"] = "opium_ui/jobs/itadori_two_job_shard.png",
                ["Nobara Kugisaki"] = "opium_ui/jobs/nobara_job_shard.png",
                ["Gojo Satoru"] = "opium_ui/jobs/gojo_two_job_shard.png",
                ["Maki Zenin"] = "opium_ui/jobs/maki_job_shard.png",
                ["Yuta Okkotsu"] = "opium_ui/jobs/yuta_job_shard.png",
                ["Yuta (Awakened)"] = "opium_ui/jobs/yuta_two_job_shard.png",
                ["Geto Suguru"] = "opium_ui/jobs/suguru_job_shard.png",
                ["Mahito"] = "opium_ui/jobs/mahito_job_shard.png",
                ["Miwa Kasumi"] = "opium_ui/jobs/kasumi_miwa_shard.png"
            }

            local skewAngle = 8
            local spacing = 20
            
            local numCards = #pnl.Results
            -- Logic to separate normal cards from transcendent in Phase 5
            local regularCards = {}
            local transCards = {}
            
            if pnl.Phase == 5 then
                for i = 1, numCards do
                    if pnl.Results[i].rarity == "transcendent" then
                        table.insert(transCards, i)
                    else
                        table.insert(regularCards, i)
                    end
                end
            end
            
            local cardsPerRow = numCards > 5 and math.ceil(numCards / 2) or numCards
            if pnl.Phase == 5 and #regularCards > 0 then
                cardsPerRow = #regularCards > 5 and math.ceil(#regularCards / 2) or #regularCards
            end
            
            local numRows = (pnl.Phase == 5 and #regularCards > 5) and 2 or (numCards > 5 and 2 or 1)
            
            local maxW = math.min(180, (w - spacing * (cardsPerRow + 1)) / cardsPerRow)
            if numRows > 1 then maxW = math.min(150, maxW) end
            
            local cardW = math.max(120, maxW)
            local cardH = cardW * 1.6
            local skewOffset = math.tan(math.rad(skewAngle)) * cardH
            
            if not pnl.ShardShapes then
                pnl.ShardShapes = {}
                pnl.CardMats = {}
                for idx, res in ipairs(pnl.Results) do
                    local isLeftLeaning = math.random() > 0.5
                    local shape = {}
                    if isLeftLeaning then
                        shape = {
                            { u = math.Rand(0.1, 0.4), v = 0.0 },
                            { u = math.Rand(0.8, 1.0), v = math.Rand(0.0, 0.2) },
                            { u = math.Rand(0.6, 0.9), v = 1.0 },
                            { u = math.Rand(0.0, 0.2), v = math.Rand(0.7, 0.9) },
                        }
                    else
                        shape = {
                            { u = math.Rand(0.0, 0.2), v = math.Rand(0.0, 0.2) },
                            { u = math.Rand(0.6, 0.9), v = 0.0 },
                            { u = math.Rand(0.8, 1.0), v = math.Rand(0.7, 0.9) },
                            { u = math.Rand(0.1, 0.4), v = 1.0 },
                        }
                    end
                    pnl.ShardShapes[idx] = shape
                    
                    local matPath = SHARD_MAP[res.name]
                    if not matPath then
                        matPath = SHARD_IMAGES[math.random(1, #SHARD_IMAGES)]
                    end
                    pnl.CardMats[idx] = Material(matPath, "noclamp smooth")
                end
            end

            -- Depending on Phase, we draw a different subset or in a different layout
            local drawIndices = {}
            if pnl.Phase == 3 then
                for i = 1, pnl.RevealIndex do table.insert(drawIndices, i) end
            else
                for i = 1, #regularCards do table.insert(drawIndices, regularCards[i]) end
                for i = 1, #transCards do table.insert(drawIndices, transCards[i]) end
            end

            for drawPos, i in ipairs(drawIndices) do
                local result = pnl.Results[i]
                local rarityCol = OPIUM_UI.GachaAnim:GetRarityColor(result.rarity)
                local shapeNorm = pnl.ShardShapes[i]
                
                -- Only move Transcendent cards to the bottom if there are actually regular cards above them (not a x1 pull)
                local isTransAtBottom = (pnl.Phase == 5 and result.rarity == "transcendent" and #regularCards > 0)
                
                local row, col, cardsInThisRow
                if not isTransAtBottom then
                    local indexInNormal = drawPos
                    row = (indexInNormal - 1) >= cardsPerRow and 2 or 1
                    col = (indexInNormal - 1) % cardsPerRow + 1
                    
                    local totalNormal = (pnl.Phase == 5) and #regularCards or numCards
                    cardsInThisRow = (row == 1) and cardsPerRow or (totalNormal - cardsPerRow)
                else
                    -- For transcendent cards at the bottom
                    row = 3
                    local tIdx = 1
                    for ti, ori in ipairs(transCards) do if ori == i then tIdx = ti break end end
                    col = tIdx
                    cardsInThisRow = #transCards
                end
                
                local totalRowW = cardsInThisRow * cardW + (cardsInThisRow - 1) * spacing
                local startRowX = (w - totalRowW) / 2
                
                local cardX = startRowX + (col - 1) * (cardW + spacing)
                
                local rowSpacing = 30
                local totalH = numRows * cardH + (numRows - 1) * rowSpacing
                -- If we have transcendent cards below, we bump the main grid up slightly
                local startY = cy - totalH / 2
                if pnl.Phase == 5 and #transCards > 0 then
                    startY = startY - 80
                end
                
                local cardY = startY + (row - 1) * (cardH + rowSpacing)
                
                if isTransAtBottom then
                    -- Position transcendent cards in the 3rd row but with extra gap
                    cardY = startY + 2 * (cardH + rowSpacing) + 20
                end
                
                -- INTERPOLATE FROM PHASE 4 IF TRANSITIONING
                local drawCardW = cardW
                local drawCardH = cardH
                local drawAlpha = 255
                local p5Elapsed = pnl.Phase5TransitionStart and (time - pnl.Phase5TransitionStart) or 0
                local isTransitioning = pnl.Phase == 5 and pnl.Phase5TransitionStart and p5Elapsed < 0.5
                local transProg = 1
                
                if isTransitioning then
                    local p5Elapsed = time - pnl.Phase5TransitionStart
                    local rawProg = math.Clamp(p5Elapsed * 2, 0, 1) -- 0.5s transition
                    transProg = math.ease.InOutCubic(rawProg)
                    
                    if isTransAtBottom then
                        -- Transcendent card moving from center to bottom row
                        local originW = h * 0.55 * 0.6
                        local originH = h * 0.55
                        local originX = cx - originW / 2
                        local originY = cy - originH / 2
                        
                        cardX = originX + (cardX - originX) * transProg
                        cardY = originY + (cardY - originY) * transProg
                        drawCardW = originW + (cardW - originW) * transProg
                        drawCardH = originH + (cardH - originH) * transProg
                    else
                        -- If coming from Phase 4, the regular cards need to fade in.
                        -- If coming from Phase 3, they are already visible. We can check pnl.HasTranscendent.
                        if pnl.HasTranscendent then
                            drawAlpha = 255 * transProg
                        else
                            drawAlpha = 255 -- don't fade, they are already there
                        end
                    end
                end

                local cardAge = time - (pnl.RevealStart + (i - 1) * 0.6)
                if pnl.Phase == 5 then cardAge = 1 end -- fully revealed
                
                local slideIn = pnl.Phase == 5 and 1 or math.min(cardAge * 4, 1)
                local popInScale = 1
                
                if pnl.Phase == 5 and not isTransitioning then
                    -- Floating animation after transition
                    local floatY = math.sin(time * 1.5 + i * 0.5) * 12
                    cardY = cardY + floatY
                elseif pnl.Phase == 3 then
                    -- Bounce down for phase 3 reveals using OutBack easing for a fluid snap
                    local easeSlide = math.ease.OutBack(slideIn)
                    cardY = cardY + (1 - easeSlide) * 150
                    
                    -- Start floating immediately once settled in Phase 3
                    if slideIn >= 1 then
                        local floatY = math.sin(time * 1.5 + i * 0.5) * 12
                        cardY = cardY + floatY
                    end
                elseif pnl.Phase == 5 and isTransitioning then
                    -- If we are transitioning, only hold the Transcendent card still.
                    -- Normal cards should keep floating if they are fully visible.
                    if not isTransAtBottom then
                        local floatY = math.sin(time * 1.5 + i * 0.5) * 12
                        cardY = cardY + floatY
                    end
                end

                local cardAlpha = (pnl.Phase == 5 and not isTransAtBottom) and drawAlpha or (slideIn * 255)
                
                -- HOVER MECHANIC
                pnl.HoverScales = pnl.HoverScales or {}
                local currentScale = pnl.HoverScales[i] or 1
                local isHovered = false
                
                if pnl.Phase == 5 and not isTransitioning then
                    local mx, my = gui.MousePos()
                    local hitX = (mx >= cardX) and (mx <= cardX + cardW)
                    local hitY = (my >= cardY) and (my <= cardY + cardH)
                    if hitX and hitY then
                        isHovered = true
                        pnl.HoveredCard = i -- Track which card to draw tooltip for
                    elseif pnl.HoveredCard == i then
                        -- If we were hovering this card but no longer are, clear it.
                        -- Note: we only clear it if we are the one who was hovered, to prevent
                        -- another card from clearing our newly set hover state.
                        pnl.HoveredCard = nil 
                    end
                end
                
                local targetScale = isHovered and 1.1 or 1
                pnl.HoverScales[i] = Lerp(FrameTime() * 15, currentScale, targetScale)
                
                local scl = pnl.HoverScales[i]
                local sclW = drawCardW * scl
                local sclH = drawCardH * scl
                
                -- Center the scale offset
                local offX = (sclW - drawCardW) / 2
                local offY = (sclH - drawCardH) / 2
                
                local cX = cardX - offX
                local cY = cardY - offY
                
                local poly = {
                    { x = math.Round(cX + shapeNorm[1].u * sclW), y = math.Round(cY + shapeNorm[1].v * sclH) },
                    { x = math.Round(cX + shapeNorm[2].u * sclW), y = math.Round(cY + shapeNorm[2].v * sclH) },
                    { x = math.Round(cX + shapeNorm[3].u * sclW), y = math.Round(cY + shapeNorm[3].v * sclH) },
                    { x = math.Round(cX + shapeNorm[4].u * sclW), y = math.Round(cY + shapeNorm[4].v * sclH) },
                }
                
                -- Store the final screen bounds for the tooltip later
                if isHovered then
                    pnl.HoverX = math.Round(cX + sclW / 2)
                    pnl.HoverYTop = math.Round(cY)
                    pnl.HoverYBot = math.Round(cY + sclH)
                    pnl.HoverAtBottom = isTransAtBottom
                    pnl.HoverRow = row
                end
                
                local midX = math.Round((poly[1].x + poly[2].x + poly[3].x + poly[4].x) / 4)
                local midY = math.Round((poly[1].y + poly[2].y + poly[3].y + poly[4].y) / 4)

                -- 3D Drop Shadow effect (Static, no pulsing glow)
                draw.NoTexture()
                local shadowLayers = 6
                for s = 1, shadowLayers do
                    local shadowAlpha = (150 / shadowLayers) * (1 - s / shadowLayers) * slideIn
                    surface.SetDrawColor(0, 0, 0, shadowAlpha)
                    
                    local shadowPoly = {}
                    local sOffset = s * 2 -- Expands downward and outward
                    for p = 1, #poly do
                        local px, py = poly[p].x, poly[p].y
                        local dx = (px - midX) * 0.05
                        local dy = (py - midY) * 0.05 + sOffset
                        table.insert(shadowPoly, { x = px + dx, y = py + dy })
                    end
                    surface.DrawPoly(shadowPoly)
                end

                surface.SetDrawColor(12, 6, 25, 230 * slideIn)
                draw.NoTexture()
                surface.DrawPoly(poly)

                local shardMat = pnl.CardMats[i]
                if shardMat and not shardMat:IsError() then
                    surface.SetDrawColor(255, 255, 255, 200 * slideIn)
                    surface.SetMaterial(shardMat)
                    surface.DrawPoly({
                        { x = poly[1].x, y = poly[1].y, u = shapeNorm[1].u, v = shapeNorm[1].v },
                        { x = poly[2].x, y = poly[2].y, u = shapeNorm[2].u, v = shapeNorm[2].v },
                        { x = poly[3].x, y = poly[3].y, u = shapeNorm[3].u, v = shapeNorm[3].v },
                        { x = poly[4].x, y = poly[4].y, u = shapeNorm[4].u, v = shapeNorm[4].v },
                    })
                else
                    -- PROCEDURAL BACKGROUND FALLBACK
                    local rCol = (result.rarity == "transcendent" or result.rarity == "legend") and T.AccentGold or rarityCol
                    
                    -- Gradient glow
                    local gradMat = Material("gui/gradient_up")
                    if not gradMat:IsError() then
                        surface.SetMaterial(gradMat)
                        surface.SetDrawColor(rCol.r, rCol.g, rCol.b, 100 * slideIn)
                        surface.DrawPoly({
                            { x = poly[1].x, y = poly[1].y, u = shapeNorm[1].u, v = shapeNorm[1].v },
                            { x = poly[2].x, y = poly[2].y, u = shapeNorm[2].u, v = shapeNorm[2].v },
                            { x = poly[3].x, y = poly[3].y, u = shapeNorm[3].u, v = shapeNorm[3].v },
                            { x = poly[4].x, y = poly[4].y, u = shapeNorm[4].u, v = shapeNorm[4].v },
                        })
                    end
                    
                    -- Rarity Icon in center
                    local iconMat = self:GetRarityIcon(result.rarity)
                    if iconMat and not iconMat:IsError() then
                        surface.SetMaterial(iconMat)
                        surface.SetDrawColor(255, 255, 255, 60 * slideIn)
                        -- Calculate bounds of the polygon for centering
                        local minX, maxX = poly[1].x, poly[1].x
                        local minY, maxY = poly[1].y, poly[1].y
                        for p=2,4 do
                            if poly[p].x < minX then minX = poly[p].x end
                            if poly[p].x > maxX then maxX = poly[p].x end
                            if poly[p].y < minY then minY = poly[p].y end
                            if poly[p].y > maxY then maxY = poly[p].y end
                        end
                        
                        local pWidth = maxX - minX
                        local pHeight = maxY - minY
                        
                        -- Center icon with 1:1 aspect ratio based on width
                        local iconSize = pWidth * 0.6
                        
                        surface.SetMaterial(iconMat)
                        surface.SetDrawColor(255, 255, 255, 40 * slideIn)
                        surface.DrawTexturedRect(minX + (pWidth - iconSize)/2, minY + (pHeight - iconSize)/2, iconSize, iconSize)
                    end
                end
                
                local gradientH = cardH * 0.5
                local gradientYMax = math.max(poly[1].y, poly[2].y, poly[3].y, poly[4].y)
                local gradientYMin = gradientYMax - gradientH
                render.ClearStencil()
                render.SetStencilEnable(true)
                render.SetStencilWriteMask(255)
                render.SetStencilTestMask(255)
                render.SetStencilReferenceValue(1)
                render.SetStencilFailOperation(STENCIL_KEEP)
                render.SetStencilZFailOperation(STENCIL_KEEP)
                render.SetStencilPassOperation(STENCIL_REPLACE)
                render.SetStencilCompareFunction(STENCIL_ALWAYS)
                
                draw.NoTexture()
                surface.SetDrawColor(255,255,255,255)
                render.OverrideColorWriteEnable(true, false)
                surface.DrawPoly(poly)
                render.OverrideColorWriteEnable(false, false)
                
                render.SetStencilCompareFunction(STENCIL_EQUAL)

                for gy = 0, gradientH do
                    local gAlpha = (gy / gradientH) * 200 * slideIn
                    surface.SetDrawColor(6, 3, 15, gAlpha)
                    local lineY = gradientYMin + gy
                    surface.DrawLine(cardX - cardW, lineY, cardX + cardW * 2, lineY)
                end
                render.SetStencilEnable(false)

                local borderPulse = slideIn * (0.8 + math.sin(time * 3 + i) * 0.2)
                -- (Flickering border lines removed per user request)
                
                local inset = 4
                local innerPoly = {}
                for p = 1, #poly do
                    local dirX = midX - poly[p].x
                    local dirY = midY - poly[p].y
                    local len = math.sqrt(dirX*dirX + dirY*dirY)
                    if len > 0 then dirX, dirY = dirX/len, dirY/len end
                    table.insert(innerPoly, { x = poly[p].x + dirX * inset, y = poly[p].y + dirY * inset })
                end
                
                local innerCol = (result.rarity == "transcendent" or result.rarity == "legend") and T.AccentGold or rarityCol
                surface.SetDrawColor(innerCol.r, innerCol.g, innerCol.b, 60 * slideIn)
                for p = 1, #innerPoly do
                    local p1 = innerPoly[p]
                    local p2 = innerPoly[p % #innerPoly + 1]
                    surface.DrawLine(p1.x, p1.y, p2.x, p2.y)
                end

                render.ClearStencil()
                render.SetStencilEnable(true)
                render.SetStencilWriteMask(255)
                render.SetStencilTestMask(255)
                render.SetStencilReferenceValue(1)
                render.SetStencilFailOperation(STENCIL_KEEP)
                render.SetStencilZFailOperation(STENCIL_KEEP)
                render.SetStencilPassOperation(STENCIL_REPLACE)
                render.SetStencilCompareFunction(STENCIL_ALWAYS)
                
                draw.NoTexture()
                surface.SetDrawColor(255,255,255,255)
                render.OverrideColorWriteEnable(true, false)
                surface.DrawPoly(poly)
                render.OverrideColorWriteEnable(false, false)
                
                render.SetStencilCompareFunction(STENCIL_EQUAL)

                for gy = 0, gradientH do
                    local gAlpha = (gy / gradientH) * 200 * slideIn
                    surface.SetDrawColor(6, 3, 15, gAlpha)
                    local lineY = gradientYMin + gy
                    surface.DrawLine(cardX - cardW, lineY, cardX + cardW * 2, lineY)
                end
                
                -- DISABLE STENCIL HERE so the icon overflowing the top edge is drawn correctly
                render.SetStencilEnable(false)

                -- Icon at top edge instead of text
                local topEdgeX = (poly[1].x + poly[2].x) / 2
                local topEdgeY = (poly[1].y + poly[2].y) / 2
                
                local transScale = 1
                if isTransitioning and isTransAtBottom then
                    local originScale = 2
                    transScale = originScale + (1 - originScale) * transProg
                end

                local rarityIcon = OPIUM_UI.GachaAnim:GetRarityIcon(result.rarity)
                local iconSz = 48 * transScale
                local tagY = topEdgeY - iconSz * 0.6
                
                if rarityIcon and not rarityIcon:IsError() then
                    surface.SetDrawColor(255, 255, 255, drawAlpha * (cardAlpha/255))
                    surface.SetMaterial(rarityIcon)
                    surface.DrawTexturedRect(topEdgeX - iconSz/2, tagY, iconSz, iconSz)
                else
                    local rarityName = OPIUM_UI.GachaAnim:GetRarityName(result.rarity) or "Inconnu"
                    local matrix = Matrix()
                    matrix:SetTranslation(Vector(topEdgeX, tagY + 20 * transScale, 0))
                    matrix:Scale(Vector(transScale, transScale, 1))
                    cam.PushModelMatrix(matrix)
                    T:DrawTextShadow(rarityName, "OpiumUI_Body", 0, 0,
                        ColorAlpha(rarityCol, drawAlpha * (cardAlpha/255)), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
                    cam.PopModelMatrix()
                end

            end

            -- Tooltip Drawing (Job Shard Style)
            if pnl.Phase == 5 and pnl.HoveredCard and pnl.HoverX then
                local res = pnl.Results[pnl.HoveredCard]
                local rarityColor = OPIUM_UI.GachaAnim:GetRarityColor(res.rarity)
                local rarityName = OPIUM_UI.GachaAnim:GetRarityName(res.rarity)
                
                local rates = OPIUM_UI.Config.Gacha and OPIUM_UI.Config.Gacha.Rates or {common=60, rare=25, epic=10, legend=4, transcendent=1}
                local totalWeight = 0
                for k,v in pairs(rates) do totalWeight = totalWeight + v end
                
                local dRate = "??"
                if totalWeight > 0 then
                    local weight = rates[res.rarity] or 0
                    local pct = (weight / totalWeight) * 100
                    if pct == math.floor(pct) then dRate = string.format("%d%%", pct)
                    else dRate = string.format("%.1f%%", pct) end
                end
                
                surface.SetFont("OpiumUI_StandardBody")
                local text1 = "Rareté : " .. rarityName
                local text2 = "Taux de drop : " .. dRate
                local w1 = surface.GetTextSize(text1)
                local w2 = surface.GetTextSize(text2)
                
                local boxW = math.max(160, math.max(w1, w2) + 30)
                local boxH = 50
                local ttX, ttY
                
                local arrowSize = 8
                local arrowPoly = {}
                local drawArrowLine1, drawArrowLine2
                
                if pnl.HoverAtBottom then
                    -- Transcendent isolated = Right side
                    ttX = pnl.HoverX + 90
                    ttY = (pnl.HoverYTop + pnl.HoverYBot) / 2 - boxH / 2
                    
                    arrowPoly = {
                        { x = ttX, y = ttY + boxH / 2 - arrowSize },
                        { x = ttX, y = ttY + boxH / 2 + arrowSize },
                        { x = ttX - arrowSize, y = ttY + boxH / 2 }
                    }
                    drawArrowLine1 = { arrowPoly[1], arrowPoly[3] }
                    drawArrowLine2 = { arrowPoly[2], arrowPoly[3] }
                elseif pnl.HoverRow == 1 and numRows > 1 then
                    -- Top row = Above card
                    ttX = pnl.HoverX - boxW / 2
                    ttY = pnl.HoverYTop - boxH - 25
                    
                    local cLineX = ttX + boxW / 2
                    arrowPoly = {
                        { x = cLineX - arrowSize, y = ttY + boxH },
                        { x = cLineX + arrowSize, y = ttY + boxH },
                        { x = cLineX, y = ttY + boxH + arrowSize }
                    }
                    drawArrowLine1 = { arrowPoly[1], arrowPoly[3] }
                    drawArrowLine2 = { arrowPoly[2], arrowPoly[3] }
                else
                    -- Bottom row = Below card
                    ttX = pnl.HoverX - boxW / 2
                    ttY = pnl.HoverYBot + 25
                    
                    local cLineX = ttX + boxW / 2
                    arrowPoly = {
                        { x = cLineX - arrowSize, y = ttY },
                        { x = cLineX + arrowSize, y = ttY },
                        { x = cLineX, y = ttY - arrowSize }
                    }
                    drawArrowLine1 = { arrowPoly[1], arrowPoly[3] }
                    drawArrowLine2 = { arrowPoly[2], arrowPoly[3] }
                end
                
                local skew = 3
                local sx = ttX
                local boxPoly = {
                    { x = sx + skew, y = ttY },
                    { x = sx + boxW + skew, y = ttY },
                    { x = sx + boxW, y = ttY + boxH },
                    { x = sx, y = ttY + boxH }
                }

                -- Draw Box Background
                draw.NoTexture()
                surface.SetDrawColor(12, 6, 24, 240)
                surface.DrawPoly(boxPoly)

                -- Draw Box Border matching rarity
                surface.SetDrawColor(rarityColor.r, rarityColor.g, rarityColor.b, 150)
                for i = 1, #boxPoly do
                    local p1 = boxPoly[i]
                    local p2 = boxPoly[i % #boxPoly + 1]
                    surface.DrawLine(p1.x, p1.y, p2.x, p2.y)
                end
                
                -- Draw Arrow Background and Border
                if #arrowPoly > 0 then
                    draw.NoTexture()
                    surface.SetDrawColor(12, 6, 24, 240)
                    surface.DrawPoly(arrowPoly)
                    
                    surface.SetDrawColor(rarityColor.r, rarityColor.g, rarityColor.b, 150)
                    surface.DrawLine(drawArrowLine1[1].x, drawArrowLine1[1].y, drawArrowLine1[2].x, drawArrowLine1[2].y)
                    surface.DrawLine(drawArrowLine2[1].x, drawArrowLine2[1].y, drawArrowLine2[2].x, drawArrowLine2[2].y)
                end
                
                -- Text
                draw.SimpleText(text1, "OpiumUI_StandardBody", ttX + 15 + skew/2, ttY + 14, rarityColor, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
                draw.SimpleText(text2, "OpiumUI_Small", ttX + 15 - skew/2, ttY + 34, T.TextDim, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            end

            -- Only prompt to close on Phase 5
            if pnl.Phase == 5 then
                local blink = math.sin(time * 3) * 0.5 + 0.5
                draw.SimpleText("Cliquez pour fermer", "OpiumUI_Small",
                    w / 2, h - 40,
                    ColorAlpha(T.TextDim, 100 + blink * 100), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
            end

        -- ═══════════════════════════════════
        -- PHASE 4: TRANSCENDENT SOLO ANIMATION
        -- ═══════════════════════════════════
        elseif pnl.Phase == 4 then
            local transElapsed = time - pnl.TranscendentStart
            
            -- Screen flare/shake for first 0.3s
            if transElapsed < 0.3 then
                local flareA = 255 * (1 - (transElapsed / 0.3))
                surface.SetDrawColor(255, 255, 255, flareA)
                surface.DrawRect(0, 0, w, h)
                -- Add violent shake to drawing origin
                local oX, oY = math.Rand(-15, 15) * (1 - transElapsed/0.3), math.Rand(-15, 15) * (1 - transElapsed/0.3)
                cx, cy = cx + oX, cy + oY
            end
            
            local rawPopIn = math.min(transElapsed * 1.5, 1)
            local popIn = math.ease.OutBack(rawPopIn)
            
            local bgAlpha = math.min(transElapsed * 2, 1) * 240
            surface.SetDrawColor(10, 0, 15, bgAlpha)
            surface.DrawRect(0, 0, w, h)
                
            -- Slowed down lightning: time factor reduced from 15/20 down to 2/3
            if transElapsed > 0.3 then
                for l = 1, 6 do
                    -- Slower blink chance
                    if math.random() > 0.7 then
                        local ang = (l / 6) * math.pi * 2 + math.Rand(-0.2, 0.2) + time * 0.5
                        local lx, ly = cx, cy
                        surface.SetDrawColor(255, 100, 255, 255 * popIn)
                        for seg = 1, 5 do
                            local nextX = lx + math.cos(ang) * math.Rand(50, 150)
                            local nextY = ly + math.sin(ang) * math.Rand(50, 150)
                            ang = ang + math.Rand(-0.5, 0.5)
                            surface.DrawLine(lx, ly, nextX, nextY)
                            lx, ly = nextX, nextY
                        end
                    end
                end
            end
            
            local tIndex = pnl.TranscendentCardIdx or #pnl.Results
            if not pnl.TranscendentCardIdx then
                for i=1, #pnl.Results do if pnl.Results[i].rarity == "transcendent" then tIndex = i break end end
            end
            
            local transCardSize = h * 0.55
            local cardW = transCardSize * 0.6
            local cardH = transCardSize
            
            local tScale = 3 - (popIn * 2)
            if tScale < 1 then tScale = 1 end
            
            cardW = cardW * tScale
            cardH = cardH * tScale
            
            local cardX = cx - cardW / 2
            local cardY = cy - cardH / 2 + math.sin(time * 2) * 15
            
            local shapeNorm = pnl.ShardShapes[tIndex] or {
                { u = 0.1, v = 0 }, { u = 0.9, v = 0.1 }, { u = 0.8, v = 0.9 }, { u = 0.2, v = 1 }
            }
            local shardMat = pnl.CardMats[tIndex]
            local result = pnl.Results[tIndex]
            
            local poly = {
                { x = math.Round(cardX + shapeNorm[1].u * cardW), y = math.Round(cardY + shapeNorm[1].v * cardH) },
                { x = math.Round(cardX + shapeNorm[2].u * cardW), y = math.Round(cardY + shapeNorm[2].v * cardH) },
                { x = math.Round(cardX + shapeNorm[3].u * cardW), y = math.Round(cardY + shapeNorm[3].v * cardH) },
                { x = math.Round(cardX + shapeNorm[4].u * cardW), y = math.Round(cardY + shapeNorm[4].v * cardH) },
            }
            
            -- Phase 4 3D Drop Shadow
            local midX = math.Round((poly[1].x + poly[2].x + poly[3].x + poly[4].x) / 4)
            local midY = math.Round((poly[1].y + poly[2].y + poly[3].y + poly[4].y) / 4)
            draw.NoTexture()
            local shadowLayers = 8
            for s = 1, shadowLayers do
                local shadowAlpha = (200 / shadowLayers) * (1 - s / shadowLayers) * popIn
                surface.SetDrawColor(0, 0, 0, shadowAlpha)
                
                local shadowPoly = {}
                local sOffset = s * 4 -- Deeper shadow for larger card
                for p = 1, #poly do
                    local px, py = poly[p].x, poly[p].y
                    local dx = (px - midX) * 0.05
                    local dy = (py - midY) * 0.05 + sOffset
                    table.insert(shadowPoly, { x = px + dx, y = py + dy })
                end
                surface.DrawPoly(shadowPoly)
            end
            
            surface.SetDrawColor(12, 6, 25, 255)
            draw.NoTexture()
            surface.DrawPoly(poly)
            
            if shardMat and not shardMat:IsError() then
                surface.SetDrawColor(255, 255, 255, 255)
                surface.SetMaterial(shardMat)
                surface.DrawPoly({
                    { x = poly[1].x, y = poly[1].y, u = shapeNorm[1].u, v = shapeNorm[1].v },
                    { x = poly[2].x, y = poly[2].y, u = shapeNorm[2].u, v = shapeNorm[2].v },
                    { x = poly[3].x, y = poly[3].y, u = shapeNorm[3].u, v = shapeNorm[3].v },
                    { x = poly[4].x, y = poly[4].y, u = shapeNorm[4].u, v = shapeNorm[4].v },
                })
            else
                -- PROCEDURAL BACKGROUND FALLBACK
                local gradMat = Material("gui/gradient_up")
                if not gradMat:IsError() then
                    surface.SetMaterial(gradMat)
                    surface.SetDrawColor(T.AccentGold.r, T.AccentGold.g, T.AccentGold.b, 100)
                    surface.DrawPoly({
                        { x = poly[1].x, y = poly[1].y, u = shapeNorm[1].u, v = shapeNorm[1].v },
                        { x = poly[2].x, y = poly[2].y, u = shapeNorm[2].u, v = shapeNorm[2].v },
                        { x = poly[3].x, y = poly[3].y, u = shapeNorm[3].u, v = shapeNorm[3].v },
                        { x = poly[4].x, y = poly[4].y, u = shapeNorm[4].u, v = shapeNorm[4].v },
                    })
                end
                
                local minX, maxX = poly[1].x, poly[1].x
                local minY, maxY = poly[1].y, poly[1].y
                for p=2,4 do
                    if poly[p].x < minX then minX = poly[p].x end
                    if poly[p].x > maxX then maxX = poly[p].x end
                    if poly[p].y < minY then minY = poly[p].y end
                    if poly[p].y > maxY then maxY = poly[p].y end
                end
                
                local pWidth = maxX - minX
                local pHeight = maxY - minY
                local iconSize = pWidth * 0.6
                
                local iconMat = OPIUM_UI.GachaAnim:GetRarityIcon(result.rarity)
                if iconMat and not iconMat:IsError() then
                    surface.SetMaterial(iconMat)
                    surface.SetDrawColor(255, 255, 255, 40)
                    surface.DrawTexturedRect(minX + (pWidth - iconSize)/2, minY + (pHeight - iconSize)/2, iconSize, iconSize)
                end
            end
            
            surface.SetDrawColor(255, 60, 150, 255)
            draw.NoTexture()
            for p = 1, #poly do
                local p1 = poly[p]
                local p2 = poly[p % #poly + 1]
                surface.DrawLine(p1.x, p1.y, p2.x, p2.y)
            end
            
            local topEdgeX = (poly[1].x + poly[2].x) / 2
            local topEdgeY = (poly[1].y + poly[2].y) / 2
            
            local rarityIcon = OPIUM_UI.GachaAnim:GetRarityIcon(result.rarity)
            local iconSz = 96 -- larger icon for transcendent card
            local tagY = topEdgeY - iconSz * 0.6
            
            if rarityIcon and not rarityIcon:IsError() then
                surface.SetDrawColor(255, 255, 255, 255 * popIn)
                surface.SetMaterial(rarityIcon)
                surface.DrawTexturedRect(topEdgeX - iconSz/2, tagY, iconSz, iconSz)
            end
                
            if transElapsed > 1.5 then
                local blink = math.sin(time * 3) * 0.5 + 0.5
                draw.SimpleText("Cliquez pour afficher le tirage complet", "OpiumUI_Small",
                    w / 2, h - 30,
                    ColorAlpha(T.TextDim, 100 + blink * 100), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
            end
        end
    end
end




