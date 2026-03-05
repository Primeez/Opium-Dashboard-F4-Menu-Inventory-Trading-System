OPIUM_UI.Anim = {}

function OPIUM_UI.Anim:SmoothLerp(current, target, speed)
    speed = speed or 10
    return Lerp(FrameTime() * speed, current, target)
end

function OPIUM_UI.Anim:EaseOutCubic(t)
    return 1 - math.pow(1 - t, 3)
end

function OPIUM_UI.Anim:EaseInOutCubic(t)
    if t < 0.5 then
        return 4 * t * t * t
    else
        return 1 - math.pow(-2 * t + 2, 3) / 2
    end
end

function OPIUM_UI.Anim:EaseOutBack(t)
    local c1 = 1.70158
    local c3 = c1 + 1
    return 1 + c3 * math.pow(t - 1, 3) + c1 * math.pow(t - 1, 2)
end

function OPIUM_UI.Anim:Create(duration, callback, onComplete, easeFunc)
    easeFunc = easeFunc or self.EaseOutCubic

    local startTime = CurTime()
    local hookName = "OpiumUI_Anim_" .. tostring(math.random(100000, 999999))

    hook.Add("Think", hookName, function()
        local elapsed = CurTime() - startTime
        local progress = math.Clamp(elapsed / duration, 0, 1)
        local eased = easeFunc(self, progress)

        callback(progress, eased)

        if progress >= 1 then
            hook.Remove("Think", hookName)
            if onComplete then onComplete() end
        end
    end)

    return hookName
end

function OPIUM_UI.Anim:Stop(hookName)
    if hookName then
        hook.Remove("Think", hookName)
    end
end
