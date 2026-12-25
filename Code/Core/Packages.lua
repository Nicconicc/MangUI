local _,M=...
local P={api="1",schema={},groups={},owner={},ids={},active={}}
M.Packages=P

-- Both alert modules use the same choices, but save their selections independently.
P.alertVoices={
    {1,"侏儒女声","选择提示音色"},
    {2,"血精灵女声","选择提示音色"},
    {3,"侏儒男声","选择提示音色"},
    {4,"德莱尼男声","选择提示音色"},
}
P.voiceFolders={"gnome","bloodelf","gnomemale","draeneimale"}
function P.AlertTone(value,bloodElf)
    if type(value)=="number" and P.alertVoices[value] then return value end
    return bloodElf and 2 or 1
end
function P.VoiceFolder(value,bloodElf)
    local index=P.AlertTone(value,bloodElf)
    return index==1 and "" or P.voiceFolders[index].."\\"
end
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
function P.Register(key,api)
    if api~=P.api then M:Report("MangUI_"..key,tostring(api).." / "..P.api);return end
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
