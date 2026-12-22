local _,M=...
-- Legacy one-folder installs use the bundled implementations. Once any
-- sibling is installed, only enabled siblings register features at login.
local count=C_AddOns and C_AddOns.GetNumAddOns or GetNumAddOns
local info=C_AddOns and C_AddOns.GetAddOnInfo or GetAddOnInfo
if count and info then
    local names={}
    for _,group in ipairs(M.Packages.groups) do names["mangui_"..group.key:lower()]=true end
    for i=1,count() do
        local name=info(i)
        if name and names[name:lower()] then return end
    end
end
M.Packages.bundled=true
M.Packages.Register("Frames",M.version)
M.Packages.Register("Monitors",M.version)
M.Packages.Register("Utilities",M.version)
M.Packages.Register("Boss",M.version)
