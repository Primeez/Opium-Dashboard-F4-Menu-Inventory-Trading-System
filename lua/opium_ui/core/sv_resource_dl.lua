--[[
    Opium's UI - Resource Downloader
    Automatically adds all custom materials and fonts to the FastDL
]]

if not SERVER then return end

-- Add Fonts
resource.AddFile("resource/fonts/jujutsu_kaisen.ttf")
resource.AddFile("resource/fonts/poppins_base.ttf")

-- Helper to recursively add materials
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

-- Start adding from our material directory
AddMaterialsRecursive("materials/opium_ui")

-- Explicit adds for critical files that may be missed by recursive scan
resource.AddFile("materials/opium_ui/trade/bg_pink_trade.png")

print("[Opium's UI] Auto-added resources to FastDL queue!")
