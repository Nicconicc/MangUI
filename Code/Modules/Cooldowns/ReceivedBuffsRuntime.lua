local _,M=...
if not M.Packages.bundled then return end
local I,S=M.ReceivedBuffs,M.PlayerSkillMonitor

I.Configure=S.Configure
I.Paint=S.Paint

function I.Remove(_,object)
    for _,slot in ipairs(object.skillIcons or {})do
        if slot.nativeAuras then slot.nativeAuras:SetEnabled(false)end
    end
    M.CustomMonitor.Remove(object)
end
