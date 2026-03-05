if not SERVER then return end

resource.AddFile("resource/fonts/poppins.ttf")

local function AddMaterialsRecursive(dir)
    local files, subdirs = file.Find(dir .. "/*", "GAME")
    
    for _, f in ipairs(files or {}) do
        if string.EndsWith(f, ".png") or string.EndsWith(f, ".vmt") or string.EndsWith(f, ".vtf") then
            resource.AddFile(dir .. "/" .. f)
        end
    end
    
    for _, d in ipairs(subdirs or {}) do
        AddMaterialsRecursive(dir .. "/" .. d)
    end
end

AddMaterialsRecursive("materials/opium_ui")

resource.AddFile("materials/opium_ui/trade/bg_pink_trade.png")

print("[Opium's UI] Auto-added resources to FastDL queue!")
