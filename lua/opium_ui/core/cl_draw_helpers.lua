--[[
    Opium's UI - Advanced Drawing Helpers
    Stencils, DrawPoly circles, gradients, diamonds, hexagons, glow effects
    All techniques are 32/64-bit compatible
]]

OPIUM_UI.Draw = {}

local D = OPIUM_UI.Draw

-------------------------------------------------
-- STENCIL: Rounded Rectangle Mask
-- Everything drawn between BeginStencil and EndStencil
-- will be clipped to a rounded rectangle
-------------------------------------------------

function D:BeginStencil(radius, x, y, w, h)
    render.ClearStencil()
    render.SetStencilEnable(true)

    render.SetStencilWriteMask(255)
    render.SetStencilTestMask(255)
    render.SetStencilReferenceValue(1)

    render.SetStencilCompareFunction(STENCILCOMPARISONFUNCTION_ALWAYS)
    render.SetStencilPassOperation(STENCILOPERATION_REPLACE)
    render.SetStencilFailOperation(STENCILOPERATION_KEEP)
    render.SetStencilZFailOperation(STENCILOPERATION_KEEP)

    -- Draw the mask shape (rounded box)
    draw.RoundedBox(radius, x, y, w, h, color_white)

    -- Now only draw where the mask was placed
    render.SetStencilCompareFunction(STENCILCOMPARISONFUNCTION_EQUAL)
    render.SetStencilPassOperation(STENCILOPERATION_KEEP)
end

function D:EndStencil()
    render.SetStencilEnable(false)
end

-------------------------------------------------
-- CIRCLE via DrawPoly
-------------------------------------------------

function D:Circle(cx, cy, radius, color, segments)
    segments = segments or 32
    local poly = {}

    for i = 0, segments - 1 do
        local angle = math.rad((i / segments) * 360)
        poly[#poly + 1] = {
            x = cx + math.cos(angle) * radius,
            y = cy + math.sin(angle) * radius,
        }
    end

    draw.NoTexture()
    surface.SetDrawColor(color)
    surface.DrawPoly(poly)
end

--- Draw a circle outline (ring) using DrawPoly segments
function D:CircleOutline(cx, cy, radius, color, thickness, segments)
    segments = segments or 48
    thickness = thickness or 2

    for i = 0, segments - 1 do
        local a1 = math.rad((i / segments) * 360)
        local a2 = math.rad(((i + 1) / segments) * 360)

        local poly = {
            { x = cx + math.cos(a1) * (radius - thickness), y = cy + math.sin(a1) * (radius - thickness) },
            { x = cx + math.cos(a1) * radius,               y = cy + math.sin(a1) * radius },
            { x = cx + math.cos(a2) * radius,               y = cy + math.sin(a2) * radius },
            { x = cx + math.cos(a2) * (radius - thickness), y = cy + math.sin(a2) * (radius - thickness) },
        }

        draw.NoTexture()
        surface.SetDrawColor(color)
        surface.DrawPoly(poly)
    end
end

-------------------------------------------------
-- ARC (partial ring)
-------------------------------------------------

function D:Arc(cx, cy, radius, thickness, startAngle, endAngle, color, segments)
    segments = segments or 32
    local step = (endAngle - startAngle) / segments

    for i = 0, segments - 1 do
        local a1 = math.rad(startAngle + step * i)
        local a2 = math.rad(startAngle + step * (i + 1))

        local poly = {
            { x = cx + math.cos(a1) * (radius - thickness), y = cy + math.sin(a1) * (radius - thickness) },
            { x = cx + math.cos(a1) * radius,               y = cy + math.sin(a1) * radius },
            { x = cx + math.cos(a2) * radius,               y = cy + math.sin(a2) * radius },
            { x = cx + math.cos(a2) * (radius - thickness), y = cy + math.sin(a2) * (radius - thickness) },
        }

        draw.NoTexture()
        surface.SetDrawColor(color)
        surface.DrawPoly(poly)
    end
end

-------------------------------------------------
-- GRADIENTS
-------------------------------------------------

function D:GradientV(x, y, w, h, colTop, colBot)
    for row = 0, h - 1 do
        local frac = row / math.max(h - 1, 1)
        local r = Lerp(frac, colTop.r, colBot.r)
        local g = Lerp(frac, colTop.g, colBot.g)
        local b = Lerp(frac, colTop.b, colBot.b)
        local a = Lerp(frac, colTop.a or 255, colBot.a or 255)
        surface.SetDrawColor(r, g, b, a)
        surface.DrawRect(x, y + row, w, 1)
    end
end

function D:GradientH(x, y, w, h, colLeft, colRight)
    for col = 0, w - 1 do
        local frac = col / math.max(w - 1, 1)
        local r = Lerp(frac, colLeft.r, colRight.r)
        local g = Lerp(frac, colLeft.g, colRight.g)
        local b = Lerp(frac, colLeft.b, colRight.b)
        local a = Lerp(frac, colLeft.a or 255, colRight.a or 255)
        surface.SetDrawColor(r, g, b, a)
        surface.DrawRect(x + col, y, 1, h)
    end
end

-------------------------------------------------
-- DIAMOND (Rhombus) — JJK Geometric Motif
-------------------------------------------------

function D:Diamond(cx, cy, sizeX, sizeY, color)
    sizeY = sizeY or sizeX
    local poly = {
        { x = cx,          y = cy - sizeY },   -- top
        { x = cx + sizeX,  y = cy },            -- right
        { x = cx,          y = cy + sizeY },    -- bottom
        { x = cx - sizeX,  y = cy },            -- left
    }

    draw.NoTexture()
    surface.SetDrawColor(color)
    surface.DrawPoly(poly)
end

function D:DiamondOutline(cx, cy, sizeX, sizeY, color, thickness)
    sizeY = sizeY or sizeX
    thickness = thickness or 1

    local points = {
        { x = cx,          y = cy - sizeY },
        { x = cx + sizeX,  y = cy },
        { x = cx,          y = cy + sizeY },
        { x = cx - sizeX,  y = cy },
    }

    surface.SetDrawColor(color)
    for i = 1, #points do
        local p1 = points[i]
        local p2 = points[i % #points + 1]
        for t = 0, thickness - 1 do
            surface.DrawLine(p1.x, p1.y + t, p2.x, p2.y + t)
        end
    end
end

-------------------------------------------------
-- HEXAGONAL GRID PATTERN — Domain Expansion
-------------------------------------------------

function D:HexPattern(x, y, w, h, hexSize, color, fadeMargin)
    hexSize = hexSize or 20
    fadeMargin = fadeMargin or 80

    local hexH = hexSize * 2
    local hexW = math.sqrt(3) * hexSize
    local rows = math.ceil(h / (hexH * 0.75)) + 1
    local cols = math.ceil(w / hexW) + 1

    for row = 0, rows do
        for col = 0, cols do
            local cx = x + col * hexW + (row % 2 == 1 and hexW / 2 or 0)
            local cy = y + row * hexH * 0.75

            -- Edge fade
            local fadeX = math.min((cx - x) / fadeMargin, (x + w - cx) / fadeMargin, 1)
            local fadeY = math.min((cy - y) / fadeMargin, (y + h - cy) / fadeMargin, 1)
            local fade = math.max(fadeX * fadeY, 0)

            if fade > 0.02 then
                local alpha = fade * (color.a or 40)
                self:HexOutline(cx, cy, hexSize * 0.9, ColorAlpha(color, alpha), 1)
            end
        end
    end
end

function D:HexOutline(cx, cy, size, color, thickness)
    thickness = thickness or 1
    local points = {}

    for i = 0, 5 do
        local angle = math.rad(60 * i - 30)
        points[#points + 1] = {
            x = cx + math.cos(angle) * size,
            y = cy + math.sin(angle) * size,
        }
    end

    surface.SetDrawColor(color)
    for i = 1, #points do
        local p1 = points[i]
        local p2 = points[i % #points + 1]
        surface.DrawLine(p1.x, p1.y, p2.x, p2.y)
    end
end

-------------------------------------------------
-- GLOW BORDER — Multi-layer Glow
-------------------------------------------------

function D:GlowBorder(x, y, w, h, radius, color, layers, intensity)
    layers = layers or 4
    intensity = intensity or 1

    for i = 1, layers do
        local expand = i * 2
        local alpha = ((layers - i + 1) / layers) * 40 * intensity
        local col = ColorAlpha(color, alpha)

        -- Top
        surface.SetDrawColor(col)
        surface.DrawRect(x + radius, y - expand, w - radius * 2, expand)
        -- Bottom
        surface.DrawRect(x + radius, y + h, w - radius * 2, expand)
        -- Left
        surface.DrawRect(x - expand, y + radius, expand, h - radius * 2)
        -- Right
        surface.DrawRect(x + w, y + radius, expand, h - radius * 2)
    end
end

-------------------------------------------------
-- CURSED ENERGY PARTICLES
-------------------------------------------------

-- Pre-generate particle data (call once)
function D:InitParticles(count)
    count = count or 15
    local particles = {}

    for i = 1, count do
        particles[i] = {
            speedX = math.Rand(0.2, 0.8) * (math.random() > 0.5 and 1 or -1),
            speedY = math.Rand(0.1, 0.4) * (math.random() > 0.5 and 1 or -1),
            size = math.Rand(2, 6),
            offset = math.Rand(0, math.pi * 2),
            alpha = math.Rand(20, 60),
            edge = math.random(1, 4),  -- 1=top, 2=right, 3=bottom, 4=left
        }
    end

    return particles
end

--- Draw floating cursed energy particles along frame edges
function D:DrawParticles(particles, x, y, w, h, color)
    local time = CurTime()

    for _, p in ipairs(particles) do
        local px, py

        if p.edge == 1 then      -- top
            px = x + (math.sin(time * p.speedX + p.offset) * 0.5 + 0.5) * w
            py = y + math.sin(time * p.speedY + p.offset) * 20 + 15
        elseif p.edge == 2 then   -- right
            px = x + w - math.sin(time * p.speedX + p.offset) * 20 - 15
            py = y + (math.sin(time * p.speedY + p.offset) * 0.5 + 0.5) * h
        elseif p.edge == 3 then   -- bottom
            px = x + (math.cos(time * p.speedX + p.offset) * 0.5 + 0.5) * w
            py = y + h - math.sin(time * p.speedY + p.offset) * 20 - 15
        else                      -- left
            px = x + math.sin(time * p.speedX + p.offset) * 20 + 15
            py = y + (math.cos(time * p.speedY + p.offset) * 0.5 + 0.5) * h
        end

        local pulseAlpha = p.alpha + math.sin(time * 2 + p.offset) * 15
        local col = ColorAlpha(color, pulseAlpha)

        -- Glow halo
        self:Circle(px, py, p.size * 2.5, ColorAlpha(color, pulseAlpha * 0.2), 12)
        -- Core particle
        self:Circle(px, py, p.size, col, 12)
    end
end

-------------------------------------------------
-- SHIMMER EFFECT — Diagonal moving bands
-- Draws multiple semi-transparent diagonal bars
-- sweeping across a rectangle from left to right.
-- 
-- x, y, w, h  = rectangle bounds
-- color        = band color (use low alpha, ~20-40)
-- speed        = scroll speed (default 0.8)
-- bandWidth    = width of each band (default 30)
-- bandSpacing  = gap between bands (default 60)
-- skew         = how slanted the bands are (default 0.5)
-------------------------------------------------

function D:Shimmer(x, y, w, h, color, speed, bandWidth, bandSpacing, skew)
    speed = speed or 0.8
    bandWidth = bandWidth or 30
    bandSpacing = bandSpacing or 60
    skew = skew or 0.5
    
    local time = CurTime()
    local cycle = w + h * skew + bandSpacing * 3
    local offset = math.fmod(time * speed * 40, cycle)
    
    draw.NoTexture()
    
    local totalBands = math.ceil(cycle / (bandWidth + bandSpacing)) + 2
    
    for i = -1, totalBands do
        local bandStart = i * (bandWidth + bandSpacing) + offset - cycle
        
        -- Four corners of the diagonal parallelogram
        local x1 = x + bandStart
        local x2 = x + bandStart + bandWidth
        local skewOffset = h * skew
        
        -- Clamp to visible area
        if x2 + skewOffset > x and x1 < x + w then
            local poly = {
                { x = math.max(x1, x),              y = y },
                { x = math.min(x2, x + w),          y = y },
                { x = math.min(x2 + skewOffset, x + w), y = y + h },
                { x = math.max(x1 + skewOffset, x),     y = y + h },
            }
            
            surface.SetDrawColor(color)
            surface.DrawPoly(poly)
        end
    end
end

-------------------------------------------------
-- SWEEP LINE — Single bright diagonal line
-- A single glowing line that sweeps across,
-- useful for "scanning" or "activating" effects.
--
-- x, y, w, h  = rectangle bounds
-- color        = line color
-- speed        = sweep speed (default 1.2)
-- lineWidth    = width of the sweep (default 3)
-- glowWidth    = glow spread around the line (default 20)
-- skew         = diagonal angle (default 0.4)
-------------------------------------------------

function D:SweepLine(x, y, w, h, color, speed, lineWidth, glowWidth, skew)
    speed = speed or 1.2
    lineWidth = lineWidth or 3
    glowWidth = glowWidth or 20
    skew = skew or 0.4
    
    local time = CurTime()
    local cycle = w + h * skew + glowWidth * 2
    local pos = math.fmod(time * speed * 35, cycle) - glowWidth
    local skewOffset = h * skew
    
    draw.NoTexture()
    
    -- Glow layers (wider, more transparent)
    for layer = 3, 1, -1 do
        local expand = layer * (glowWidth / 3)
        local alpha = (color.a or 40) * (1 - layer / 4)
        
        local gx1 = x + pos - expand
        local gx2 = x + pos + lineWidth + expand
        
        if gx2 + skewOffset > x and gx1 < x + w then
            local poly = {
                { x = math.Clamp(gx1, x, x + w),              y = y },
                { x = math.Clamp(gx2, x, x + w),              y = y },
                { x = math.Clamp(gx2 + skewOffset, x, x + w), y = y + h },
                { x = math.Clamp(gx1 + skewOffset, x, x + w), y = y + h },
            }
            
            surface.SetDrawColor(color.r, color.g, color.b, alpha)
            surface.DrawPoly(poly)
        end
    end
    
    -- Core bright line
    local lx1 = x + pos
    local lx2 = x + pos + lineWidth
    if lx2 + skewOffset > x and lx1 < x + w then
        local poly = {
            { x = math.Clamp(lx1, x, x + w),              y = y },
            { x = math.Clamp(lx2, x, x + w),              y = y },
            { x = math.Clamp(lx2 + skewOffset, x, x + w), y = y + h },
            { x = math.Clamp(lx1 + skewOffset, x, x + w), y = y + h },
        }
        
        surface.SetDrawColor(color)
        surface.DrawPoly(poly)
    end
end




