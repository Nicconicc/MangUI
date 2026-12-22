local _,M=...
local D={};M.TargetDistance=D
-- Class tokens keep the saved thresholds independent of the UI language.
D.classes={
    {"WARRIOR","战士",5},{"PALADIN","圣骑士",5},{"HUNTER","猎人",35},
    {"ROGUE","潜行者",5},{"PRIEST","牧师",40},{"DEATHKNIGHT","死亡骑士",5},
    {"SHAMAN","萨满祭司",40},{"MAGE","法师",40},{"WARLOCK","术士",40},{"DRUID","德鲁伊",5},
    {"MONK","武僧",5},{"DEMONHUNTER","恶魔猎手",5},{"EVOKER","唤魔师",25},
}
local classIcons={WARRIOR="Warrior",PALADIN="Paladin",HUNTER="Hunter",ROGUE="Rogue",PRIEST="Priest",
    DEATHKNIGHT="DKnight",SHAMAN="Shaman",MAGE="Mage",WARLOCK="Warlock",DRUID="Druid",
    MONK="Monk",DEMONHUNTER="DHunter",EVOKER="Evoker"}
function D.ClassIcon(token)
    return "Interface\\AddOns\\MangUI\\Assets\\Library\\PartyFrames\\Class\\"..classIcons[token].." icon.blp"
end
function D.AvailableClasses()
    local interface=M.Compat.interface or 0
    -- Forever's modern client exposes only the original Classic classes.
    local expansion=interface==16001 and 1 or math.floor(interface/10000)
    local introduced={DEATHKNIGHT=3,MONK=5,DEMONHUNTER=7,EVOKER=10}
    local _,playerClass=UnitClass("player")
    local result={}
    for _,class in ipairs(D.classes) do
        if not introduced[class[1]] or expansion>=introduced[class[1]] or (interface~=16001 and class[1]==playerClass) then
            result[#result+1]=class
        end
    end
    return result
end
local classColors={
    WARRIOR={.78,.61,.43},PALADIN={.96,.55,.73},HUNTER={.67,.83,.45},ROGUE={1,.96,.41},PRIEST={1,1,1},
    DEATHKNIGHT={.77,.12,.23},SHAMAN={0,.44,.87},MAGE={.25,.78,.92},WARLOCK={.53,.53,.93},DRUID={1,.49,.04},
    MONK={0,1,.6},DEMONHUNTER={.64,.19,.79},EVOKER={.2,.58,.5},
}
function D.ClassColor(token)
    local color=RAID_CLASS_COLORS and RAID_CLASS_COLORS[token]
    if color and color.r and color.g and color.b then return color.r,color.g,color.b end
    local fallback=classColors[token] or {1,1,1};return fallback[1],fallback[2],fallback[3]
end
local function Number(value)
    if type(value)~="number" or (issecretvalue and issecretvalue(value)) then return end
    if value~=value or value==math.huge or value==-math.huge then return end
    return value
end
local function Call(fn,...)
    if type(fn)~="function" then return end
    local ok,a,b,c=pcall(fn,...);if ok then return a,b,c end
end
function D.SpellInput(value)
    if type(value)~="string" then return "" end
    return (value:gsub("^%s+",""):gsub("%s+$",""))
end
local function FillRanges(group)
    if group.showDistanceNumber==nil then group.showDistanceNumber=true end
    if group.hideFriendlyDistanceNumber==nil then group.hideFriendlyDistanceNumber=false end
    group.fontSize=M.Clamp(Number(group.fontSize) or 17,.1,10000)
    if type(group.distanceNumberColor)~="table" then group.distanceNumberColor={1,1,1,1} end
    if group.showOnRing==nil then group.showOnRing=true end
    if group.showOnNameplate==nil then group.showOnNameplate=true end
    group.distanceIconSize=M.Clamp(Number(group.distanceIconSize) or 20,1,256)
    group.distanceX=M.Clamp(Number(group.distanceX) or -5,-150,150)
    group.distanceY=M.Clamp(Number(group.distanceY) or 20,-40,40)
    for _,class in ipairs(D.classes) do
        local token=class[1];local key="range"..token
        group[key]=M.Clamp(Number(group[key]) or class[3],1,100)
        if group["rangeSpell"..token]==nil then group["rangeSpell"..token]="" end
        if group["rangeManual"..token]==nil then group["rangeManual"..token]=false end
    end
end
function D.SyncNodes(design)
    local group,display,number
    for _,n in ipairs(design.nodes) do
        if n.id=="targetDistance" then group=n elseif n.id=="targetDistanceDisplay" then display=n elseif n.id=="targetDistanceNumber" then number=n end
    end
    if not group then return end
    FillRanges(group)
    group.width=math.max(240,math.abs(group.distanceX)*2+group.distanceIconSize)
    group.height=math.max(70,math.abs(group.distanceY)*2+group.distanceIconSize)
    if display then display.width=group.width;display.height=group.height end
    if number then number.width=math.max(80,group.fontSize*3);number.height=math.max(32,group.fontSize*1.5) end
end
local function Templates()
    local group={id="targetDistance",label="目标距离监控",kind="group",compound="targetDistance",scope="player",unit="player",
        x=-190,y=-70,width=240,height=70,scale=1,point="CENTER",anchor="CENTER",alpha=1,enabled=true,locked=true,
        font="Myriad",fontName="Myriad",fontPath=M.MYRIAD,fontSize=17,
        showGuideLines=true,guideLineLength=.3,guideOpacity=.6,guideHorizontalLength=.6,
        showGuideText=true,guideText="Range",guideFontPath=M:DefaultFontPath(),guideFontSize=12,
        layer=950,rules={},conditions={}}
    FillRanges(group)
    return {group,
        {id="targetDistanceNumber",label="目标距离数字",kind="targetdistancenumber",parent="targetDistance",internal=true,locked=true,
            scope="player",unit="player",x=0,y=0,width=80,height=32,scale=1,point="CENTER",anchor="CENTER",alpha=1,enabled=true,layer=952},
        {id="targetDistanceDisplay",label="目标距离监控",kind="targetdistance",parent="targetDistance",internal=true,locked=true,
            scope="player",unit="player",x=0,y=0,width=240,height=70,scale=1,point="CENTER",anchor="CENTER",alpha=1,enabled=true,layer=951},
    }
end
function M:EnsureTargetDistanceModule(design)
    local seen,group,main={}
    for _,n in ipairs(design.nodes) do
        seen[n.id]=true
        if n.id=="targetDistance" then group=n elseif n.id=="mainComposite" then main=n end
        if n.id=="targetDistance" or n.id=="targetDistanceDisplay" then n.label="目标距离监控" end
    end
    if group then
        if group.showOnRing==nil then group.showOnRing=not main or main.targetDistanceHint~=false end
        FillRanges(group)
    end
    for _,n in ipairs(Templates()) do
        if not seen[n.id] then
            if n.id=="targetDistance" and main then n.showOnRing=main.targetDistanceHint~=false end
            design.nodes[#design.nodes+1]=n
        end
    end
    if main then main.targetDistanceHint=nil end
end
M.moduleIDs.targetDistance=true
M:EnsureTargetDistanceModule(M.defaults)
if M.recordedDefaults then M:EnsureTargetDistanceModule(M.recordedDefaults) end

M.Packages.schema["Target/Distance"]={D=D,Number=Number,Call=Call}
