local _,M=...
local T={};M.TargetThreat=T
local function Templates()
    return {
        -- The supplied WA was attached to the original main group's 0.6 scale.
        {id="targetThreat",label="目标仇恨监控",kind="group",compound="targetThreat",scope="player",unit="player",
            x=-180,y=-314,width=200,height=32,scale=.6,point="LEFT",anchor="CENTER",alpha=1,enabled=true,locked=true,
            font="Myriad",fontSize=28,instanceOnly=true,layer=900,rules={},conditions={}},
        {id="targetThreatDisplay",label="目标仇恨监控",kind="targetthreat",parent="targetThreat",internal=true,locked=true,
            scope="player",unit="player",x=0,y=0,width=200,height=32,scale=1,point="CENTER",anchor="CENTER",alpha=1,enabled=true,layer=901},
    }
end
function M:EnsureTargetThreatModule(design)
    local seen={}
    for _,n in ipairs(design.nodes) do
        seen[n.id]=true
        if n.id=="targetThreat" or n.id=="targetThreatDisplay" then n.label="目标仇恨监控" end
        if n.id=="targetThreat" and n.instanceOnly==nil then n.instanceOnly=true end
    end
    for _,n in ipairs(Templates()) do if not seen[n.id] then design.nodes[#design.nodes+1]=n end end
end
function T.SyncNodes(design)
    local group,display
    for _,n in ipairs(design.nodes) do
        if n.id=="targetThreat" then group=n elseif n.id=="targetThreatDisplay" then display=n end
    end
    if group then
        if group.instanceOnly==nil then group.instanceOnly=true end
        group.height=math.max(.1,group.fontSize or 28)+4
    end
    if group and display then display.height=group.height end
end
M.moduleIDs.targetThreat=true
M:EnsureTargetThreatModule(M.defaults)
if M.recordedDefaults then M:EnsureTargetThreatModule(M.recordedDefaults) end

M.Packages.schema["Target/Threat"]={T=T}
