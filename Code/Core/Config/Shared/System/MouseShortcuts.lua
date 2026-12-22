local _,M=...
function M:NormalizeCombatMarkerKey(value)
    if type(value)~="string" then return nil end
    local key=value:upper():gsub("%s+",""):gsub("%+","-")
    if key=="" then return "" end
    local modifiers={}
    while true do
        local modifier,rest=key:match("^(%a+)%-(.+)$")
        if not modifier then break end
        if modifiers[modifier] or (modifier~="ALT" and modifier~="CTRL" and modifier~="SHIFT") then return nil end
        modifiers[modifier]=true
        key=rest
    end
    if not (key:match("^[A-Z0-9]$") or key:match("^F[1-9]$") or key:match("^F1[0-2]$")) then return nil end
    return (modifiers.ALT and "ALT-" or "")..(modifiers.CTRL and "CTRL-" or "")
        ..(modifiers.SHIFT and "SHIFT-" or "")..key
end
