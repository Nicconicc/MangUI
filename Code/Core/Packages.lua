local _,M=...
local P={schema={},groups={},owner={},ids={},active={}}
M.Packages=P
local function Define(key,label,ids)
    P.groups[#P.groups+1]={key=key,label=label,ids=ids}
    for _,id in ipairs(ids) do
        assert(not P.owner[id],id)
        P.ids[#P.ids+1]=id
        P.owner[id]=key
    end
end
Define("Frames","框体",{"mainComposite","wa8d650f8d3a","petComposite","totComposite","focusComposite","partyFrames","bossFrames"})
Define("Monitors","监控",{"playerSkillMonitor","playerSkillMonitor2","cooldownMonitor","receivedBuffs","raidVulnerability","raidBuffs","commonItems","targetDistance","targetThreat"})
Define("Utilities","辅助",{"chatButtons","systemMenu","experienceBar","mouseCircle","combatNotices","attackVoice"})
Define("Boss","首领",select(4,GetBuildInfo())==16001 and {"bossTimeline","raidAlerts"} or {"bossTimeline"})

Define("ClassVoice","职业语音",{})

-- Only loaded packages participate. Never change saved enabled flags to hide absent packages.
function P.Register(key,version)
    if version~=M.version then M:Report("MangUI_"..key,tostring(version).." / "..M.version);return end
    P.active[key]=true
end
local projections=setmetatable({},{__mode="k"})
function P.Project(design)
    for _,group in ipairs(P.groups) do
        if #group.ids>0 and not P.active[group.key] then
            local index,result,count={},projections[design] or {nodes={}},0
            projections[design]=result
            for _,node in ipairs(design.nodes) do index[node.id]=node end
            for _,node in ipairs(design.nodes) do
                local id=M:ModuleID(node,index) or M:ModuleID(node)
                if P.active[P.owner[id] or "Frames"] then count=count+1;result.nodes[count]=node end
            end
            for i=#result.nodes,count+1,-1 do result.nodes[i]=nil end
            return result
        end
    end
    return design
end
