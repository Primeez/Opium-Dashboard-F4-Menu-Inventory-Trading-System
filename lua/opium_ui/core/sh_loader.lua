function OpiumUI_LoadFile(path)
    local prefix = string.sub(string.GetFileFromFilename(path), 1, 3)

    if prefix == "sv_" then
        if SERVER then
            include(path)
        end
    elseif prefix == "cl_" then
        if SERVER then
            AddCSLuaFile(path)
        else
            include(path)
        end
    else 
        if SERVER then
            AddCSLuaFile(path)
        end
        include(path)
    end
end

function OpiumUI_LoadDirectory(dir)
    local files, dirs = file.Find(dir .. "/*", "LUA")

    local sorted = {}
    for _, f in ipairs(files or {}) do
        if string.GetExtensionFromFilename(f) == "lua" then
            local prefix = string.sub(f, 1, 3)
            local priority = 2
            if prefix == "sh_" then priority = 1
            elseif prefix == "sv_" then priority = 2
            elseif prefix == "cl_" then priority = 3 end
            table.insert(sorted, { file = f, priority = priority })
        end
    end

    table.sort(sorted, function(a, b) return a.priority < b.priority end)

    for _, entry in ipairs(sorted) do
        OpiumUI_LoadFile(dir .. "/" .. entry.file)
    end

    for _, subdir in ipairs(dirs or {}) do
        OpiumUI_LoadDirectory(dir .. "/" .. subdir)
    end
end
