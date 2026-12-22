local _,M=...
local I={};M.RaidBuffMonitor=I
local S,O=M.PlayerSkillMonitor,M.PlayerOtherMonitor
I.Safe,I.Number,I.Readable=O.Safe,O.Number,O.Readable
function I.DefaultGuideText(group)
    if M.ModuleGuides then return M.ModuleGuides.DefaultText(group)end
    local english=M.localeTables and M.localeTables.enUS
    local text=english and english["Buff缺失监控"]or "Missing raid buff tracking"
    return (text:gsub("[Tt][Rr][Aa][Cc][Kk][Ii][Nn][Gg]",""):gsub("%s+"," "):match("^%s*(.-)%s*$"))
end
function I.GuideText(group)
    return type(group.guideText)=="string"and group.guideText or I.DefaultGuideText(group)
end
function I.GuideLength(group)
    return M.Clamp(I.Number(group.guideLineLength)or 1,0,1)
end
function I.GuideHorizontalLength(group)
    return M.Clamp(I.Number(group.guideHorizontalLength)or 1,0,1)
end
function I.GuideLinesShown(group)
    if type(group.showGuideLines)=="boolean"then return group.showGuideLines end
    return group.id=="mouseCircle"
end
function I.GuideOpacity(group)
    return M.Clamp(I.Number(group.guideOpacity)or .6,0,1)
end
function I.GuideFontSize(group)
    return M.Clamp(I.Number(group.guideFontSize)or 12,4,150)
end
function I.GuideFontPath(group)
    local path=group.guideFontPath
    return M:ResolveFontPath(type(path)=="string"and path~=""and #path<=512 and path or M:DefaultFontPath())
end
I.classes={
    {"WARRIOR","战士","Warrior",.78,.61,.43},{"PALADIN","圣骑士","Paladin",.96,.55,.73},
    {"HUNTER","猎人","Hunter",.67,.83,.45},{"ROGUE","潜行者","Rogue",1,.96,.41},
    {"PRIEST","牧师","Priest",1,1,1},{"DEATHKNIGHT","死亡骑士","Death Knight",.77,.12,.23},
    {"SHAMAN","萨满祭司","Shaman",0,.44,.87},{"MAGE","法师","Mage",.25,.78,.92},
    {"WARLOCK","术士","Warlock",.53,.53,.93},{"MONK","武僧","Monk",0,1,.60},
    {"DRUID","德鲁伊","Druid",1,.49,.04},{"DEMONHUNTER","恶魔猎手","Demon Hunter",.64,.19,.79},
    {"EVOKER","唤魔师","Evoker",.20,.58,.50},
}
function I.AvailableClasses()
    local interface=M.Compat.interface or 0
    local family=interface==16001 and 1 or math.floor(interface/10000)
    local introduced={DEATHKNIGHT=3,MONK=5,DEMONHUNTER=7,EVOKER=10}
    local result={}
    for _,info in ipairs(I.classes)do if family>=(introduced[info[1]]or 1)then result[#result+1]=info end end
    return result
end
function I.AllClasses()
    local result={};for _,class in ipairs(I.classes)do result[class[1]]=true end;return result
end
function I.ForClass(entry,class)return entry.classes==nil or entry.classes[class]==true end
function I.ClassMask(entry)return M.Copy(entry.classes or I.AllClasses())end
function I.NewEntry()return {value="",alternative=""}end
function I.Kind(entry)return entry.type or "buff"end
function I.ReminderSeconds(entry)
    entry=entry.source or entry
    return entry.earlyWarning==true and (entry.earlyMinutes or 3)*60 or 0
end
function I.ValidEntries(entries)
    if type(entries)~="table"or #entries>4096 then return false end
    for k,entry in pairs(entries)do
        if type(k)~="number"or k%1~=0 or k<1 or k>#entries or type(entry)~="table"then return false end
        if type(entry.value)~="string"or #entry.value>384 then return false end
        if entry.alternative~=nil and (type(entry.alternative)~="string"or #entry.alternative>384)then return false end
        if entry.type~=nil and entry.type~="buff"and entry.type~="classWeapon"and entry.type~="consumable"then return false end
        if entry.slot~=nil and entry.slot~="main"and entry.slot~="off"and entry.slot~="both"and entry.slot~="any"then return false end
        if entry.classes~=nil then
            if type(entry.classes)~="table"then return false end
            for class,enabled in pairs(entry.classes)do if not S.ValidClass(class)or type(enabled)~="boolean"then return false end end
        end
        if entry.earlyWarning~=nil and type(entry.earlyWarning)~="boolean" then return false end
        if entry.earlyMinutes~=nil and (type(entry.earlyMinutes)~="number" or not (entry.earlyMinutes>=0 and entry.earlyMinutes<=1440)) then return false end
        if entry.triggerGlow~=nil and type(entry.triggerGlow)~="boolean" then return false end
        for field,value in pairs(entry)do
            if field~="value"and field~="alternative"and field~="type"and field~="slot"and field~="classes"
                and field~="earlyWarning"and field~="earlyMinutes"and field~="triggerGlow" and not M.PlayerOtherMonitor.AuraOption(field,value) then return false end
        end
    end
    for index=1,#entries do if type(entries[index])~="table"then return false end end
    return true
end
function I.ValidProfiles(profiles)
    if type(profiles)~="table"then return false end
    for class,entries in pairs(profiles)do if not S.ValidClass(class)or not I.ValidEntries(entries)then return false end end
    return true
end
function I.Group(design)
    for _,node in ipairs(design and design.nodes or {})do if node.id=="raidBuffs"then return node end end
end
function I.NormalizeEntries(entries)
    for _,entry in ipairs(entries or {})do
        if entry.combatVisibility=="hide"then entry.combatVisibility=nil end
        if entry.type=="consumable"then
            local value=S.Input(entry.value)
            local id=tonumber(value)or tonumber(value:match("item:(%d+)"))
            if id==267773 or value=="尤亚姆巴巫师之油"or value:lower()=="yojamba wizard oil"then
                -- This Titan consumable grants a player aura, not a weapon enchant.
                entry.type,entry.value,entry.alternative,entry.slot="buff","1282985","",nil
            end
        end
    end
end
function I.Entries(group)
    local entries={}
    I.NormalizeEntries(group.raidBuffs)
    for _,entry in ipairs(group.raidBuffs or {})do
        if I.Kind(entry)=="buff"then
            if entry.value~=""or (entry.alternative or "")~=""then entries[#entries+1]=entry end
        elseif M.WeaponEnhancements then
            for _,rule in ipairs(M.WeaponEnhancements.Expand(entry))do entries[#entries+1]=rule end
        end
    end
    return entries
end
function I.MoveBounds(group)
    local count=math.max(1,#I.Entries(group))
    return S.RowOffset(group,count),-25,math.max(320,S.IconRowWidth(group,count)+164),156
end
function I.RestorePosition(group,reference)
    local x,y=320,-380
    if reference then local cx,cy=I.MoveBounds(reference);local scale=M:NodeScale(reference);x,y=((reference.x or 0)+cx)*scale,((reference.y or 0)+cy)*scale end
    local cx,cy=I.MoveBounds(group);local scale=math.max(.001,M:NodeScale(group));group.x,group.y=x/scale-cx,y/scale-cy
end
function M:EnsureRaidBuffMonitor(design)
    if not design or not design.nodes then return end
    local group=I.Group(design)
    if not group then
        local source
        for _,node in ipairs(design.nodes)do if node.id=="playerSkillMonitor"then source=node;break end end
        source=source or S and self.defaults and self.defaults.nodes[1]
        group={id="raidBuffs",label="玩家常驻团队增益监控",kind="group",compound="raidBuffs",scope="player",unit="player",
            width=2,height=2,scale=source and source.scale or 1,scaleReference=source and (source.scaleReference or source.scale)or 1,
            point="CENTER",anchor="CENTER",alpha=1,enabled=true,layer=350,hideWithoutTarget=false,raidOnly=false,growthDirection="CENTER",
            raidBuffs={I.NewEntry()}}
        I.RestorePosition(group);design.nodes[#design.nodes+1]=group
    end
    if not I.ValidEntries(group.raidBuffs)then group.raidBuffs={}end
    I.NormalizeEntries(group.raidBuffs)
    if I.ValidEntries(group.classBuffs)then I.NormalizeEntries(group.classBuffs)end
    if group.hideWithoutTarget==nil then group.hideWithoutTarget=false end
    if group.raidOnly==nil then group.raidOnly=false end
    group.showGuideLines=I.GuideLinesShown(group);group.hideGuideLines=nil
    if type(group.showGuideText)~="boolean"then group.showGuideText=true end
    group.guideLineLength=I.GuideLength(group)
    group.guideHorizontalLength=I.GuideHorizontalLength(group)
    group.guideOpacity=I.GuideOpacity(group)
    group.guideFontSize=I.GuideFontSize(group)
    group.guideFontPath=I.GuideFontPath(group)
    if type(group.guideText)~="string"or #group.guideText>384 then group.guideText=I.DefaultGuideText()end
    group.growthDirection=S.Direction(group)
    S.EnsureIconAppearance(group)
    for _,node in ipairs(design.nodes)do if node.id=="raidBuffsIcons"then return end end
    design.nodes[#design.nodes+1]={id="raidBuffsIcons",label="玩家常驻团队增益监控",kind="raidbuffs",parent="raidBuffs",
        internal=true,locked=true,scope="player",unit="player",x=0,y=0,width=40,height=66,autoWidth=true,
        scale=1,point="CENTER",anchor="CENTER",alpha=1,enabled=true,layer=351}
end
function I.ResolveValue(value,exact)
    value=S.Input(value)
    local name,id,icon,ids,revision=I.ResolveName(value)
    local spell={value=value,name=name or value,id=tonumber(value)or id,icon=I.Readable(icon)and icon or nil,ids=ids,revision=revision}
    if not exact then I.ExpandBuffRanks(spell)end
    return spell
end
function I.Options(entry)
    if entry.type=="weaponAura"then return M.WeaponEnhancements.AuraOptions(entry)end
    if I.Kind(entry)~="buff"then return {}end
    local result={}
    for _,value in ipairs({entry.value,entry.alternative or ""})do
        if S.Input(value)~=""then result[#result+1]=I.ResolveValue(value)end
    end
    return result
end
function I.Resolve(entry)
    if I.Kind(entry)~="buff"then return M.WeaponEnhancements.Resolve(entry)end
    local first=I.ResolveValue(entry.value)
    if first.value~=""and first.icon then return first end
    local second=I.ResolveValue(entry.alternative or "")
    return second.icon and second or (first.value~=""and first or second)
end
M.moduleIDs.raidBuffs=true
M:EnsureRaidBuffMonitor(M.defaults);M:EnsureRaidBuffMonitor(M.recordedDefaults)
