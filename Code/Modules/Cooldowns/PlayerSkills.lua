local _,M=...
local S={};M.PlayerSkillMonitor=S
local samples={{type="cooldown",value="116"},{type="debuff",value="172"},{type="cooldown",value="133"}}
local auraTypes={
    buff={unit="player",filter="HELPFUL"},
    debuff={unit="target",filter="HARMFUL|PLAYER"},
    targetBuff={unit="target",filter="HELPFUL"},
    playerDebuff={unit="player",filter="HARMFUL"},
}
local auraKinds={"buff","debuff","targetBuff","playerDebuff"}
local skillNumeric={skillIconScale={.5,2,1},skillIconSpacing={0,10,4}}
S.IconLimits=skillNumeric
local skillChecks={"skillCooldownSwipe","skillShowGCD","skillShowShortcut"}
local function SkillChecked(group,key)
    if key=="skillRangeRed" or key=="hideWithoutTarget" then return group[key]==true end
    return group[key]~=false
end
local extraEntryFields={selectedSpellID=true,selectedSpellLine=true,triggerGlow=true,maxStackGlow=true,triggerGlowColor=true,maxStackGlowColor=true,maxStacks=true,slot=true,blizzardCategory=true,onlyWhenTriggered=true,auraBeforeCooldown=true,combatVisibility=true,bossVisibility=true}
local soundFields={soundEnabled=true,soundWhen=true,sound=true,soundPath=true,soundID=true}
local whiteGlow={1,1,1,1}
local validBlizzardCategories={Essential=true,Utility=true,TrackedBuff=true}
local effectTypes={buffCooldown="buff",debuffCooldown="debuff"}
local unsealedWrathID=1310735
-- These casts apply an aura to the player directly. Track the observed cast
-- when the client withholds the aura, without inferring procs from other casts.
local selfCastAuraDurations={[12328]=30} -- Death Wish
local sealEchoes={
    [1311704]={"Echo of Righteousness","正义回响","正義迴響"},
    [1311703]={"Echo of Command","命令回响","命令迴響"},
    [1311701]={"Echo of Fury","愤怒回响","憤怒迴響"},
    [1311705]={"Echo of Justice","公正回响","公正迴響"},
    [1328198]={"Echo of Light","光明回响","光明迴響"},
    [1328206]={"Echo of Wisdom","智慧回响","智慧迴響"},
}
local sealEchoIDs,sealEchoAliases={},{}
for id,aliases in pairs(sealEchoes)do
    sealEchoIDs[id]=true
    for _,alias in ipairs(aliases)do sealEchoAliases[alias:lower()]=id end
end
local function ExplicitSealEcho(value)
    if M.Compat.interface~=16001 or type(value)~="string" then return end
    local id=tonumber(value)
    if id then return sealEchoIDs[id] and id end
    return sealEchoAliases[value:lower()]
end
local function IsCombined(entry)return entry.type=="blizzard" or effectTypes[entry.type]~=nil end
local function AuraFilter(aura,onlyMine)
    local filter=aura.filter:gsub("|PLAYER","")
    return onlyMine and filter.."|PLAYER" or filter
end
local function IsSpellIcon(entry)
    return IsCombined(entry) or entry.type=="cooldown" or entry.type=="usable"
end
local function TriggerGlowEnabled(entry)
    return entry.triggerGlow==true or (entry.type=="usable" and entry.triggerGlow==nil)
end
local function TracksStacks(entry)
    return auraTypes[entry.type]~=nil or effectTypes[entry.type]~=nil
        or (entry.type=="blizzard" and entry.blizzardCategory=="TrackedBuff")
end
local function StackGlowThreshold(entry)
    if TracksStacks(entry) and entry.maxStackGlow==true then return math.max(2,entry.maxStacks or 2)end
end
local function Readable(v)return not issecretvalue or not issecretvalue(v)end
local function Number(v)return Readable(v) and type(v)=="number" and v or nil end
local function Safe(fn,...)
    if not fn then return end
    local ok,a,b,c,d,e=pcall(fn,...);if ok then return a,b,c,d,e end
end
local function AuraSourceIsPlayer(aura)
    local source=aura.sourceUnit
    return Readable(source) and (source=="player"
        or (source~=nil and M.Compat.Bool(Safe(UnitIsUnit,source,"player"))))
end
function S.FormatCountdown(seconds)
    seconds=Number(seconds)
    return seconds and M.CooldownMonitor.RemainingText(seconds) or ""
end
local countdownFormatter
function S.CountdownFormatter()
    if countdownFormatter then return countdownFormatter end
    if not C_StringUtil or not C_StringUtil.CreateNumericRuleFormatter
        or not Enum or not Enum.NumericRuleFormatRounding then return end
    local formatter=Safe(C_StringUtil.CreateNumericRuleFormatter)
    if not formatter then return end
    local rounding=Enum.NumericRuleFormatRounding
    -- The engine selects a rule from the raw time, then rounds its display.
    -- Keep exact seconds at the upper edge of each band, as in RemainingText.
    local edge=.000001
    local ok=pcall(formatter.SetBreakpoints,formatter,{
        {threshold=0,format="|cffff0000%d|r",rounding=rounding.Up,step=1},
        {threshold=4+edge,format="|cffffa500%d|r",rounding=rounding.Down,step=1},
        {threshold=10+edge,format="%d",rounding=rounding.Down,step=1},
        {threshold=60+edge,format="%d"..M.CooldownMonitor.MinuteSuffix(),
            components={{div=60,step=1,rounding=rounding.Down}}},
    })
    if ok then countdownFormatter=formatter;return formatter end
end
function S.DurationTextOptions()
    return {textFormatter=S.CountdownFormatter()}
end
function S.Input(value)
    if type(value)~="string" then return "" end
    return value:gsub("[%c]",""):match("^%s*(.-)%s*$")
end
function S.NewEntry()
    return {type="cooldown",value="",showShortcut=true,shortcut="",shortcutColor={1,1,1,1}}
end
local function IsBlizzardImport(entry)
    return entry and entry.type=="blizzard" and entry.blizzardCooldownID~=nil
end
local function NormalizeManualTypes(entries)
    for _,entry in ipairs(entries)do
        if entry.type=="blizzard" and not IsBlizzardImport(entry)then
            entry.type="cooldown"
            entry.blizzardCategory=nil
        end
    end
end
S.directionChoices={{name="从左向右",path="RIGHT"},{name="从中间向两边",path="CENTER"},{name="从右向左",path="LEFT"}}
function S.Direction(group)
    local direction=group and group.growthDirection
    return (direction=="LEFT"or direction=="RIGHT")and direction or "CENTER"
end
local function UsesIconAppearance(group)
    return group and group.skillIconScale~=nil
end
function S.EnsureIconAppearance(group)
    for key,limits in pairs(skillNumeric)do group[key]=M.Clamp(tonumber(group[key]) or limits[3],limits[1],limits[2])end
end
function S.IconRowWidth(group,count)
    return count>0 and S.IconSize(group)+(count-1)*S.IconPitch(group) or 1
end
function S.PreviewEntries(entries,draft,configured)
    local result={}
    for _,entry in ipairs(entries or {})do
        if entry==draft or configured(entry)then result[#result+1]=entry end
    end
    return result
end
function S.IconSize(group)
    return 40*(UsesIconAppearance(group) and group.skillIconScale or 1)
end
function S.IconPitch(group)
    return S.IconSize(group)+(UsesIconAppearance(group) and group.skillIconSpacing or 4)
end
function S.RowOffset(group,count)
    local extent=math.max(0,count-1)*S.IconPitch(group)/2;local direction=S.Direction(group)
    return direction=="LEFT"and -extent or (direction=="CENTER"and 0 or extent)
end
function S.IconOffset(group,index,count)
    local direction=S.Direction(group)
    local pitch=S.IconPitch(group)
    if direction=="LEFT"then return -(index-1)*pitch end
    return (direction=="CENTER"and -(count-1)*pitch/2 or 0)+(index-1)*pitch
end
function S.ValidSpellChoice(entry)
    local id,line=entry.selectedSpellID,entry.selectedSpellLine
    if id~=nil and (type(id)~="number" or id<=0 or id>2147483647 or id%1~=0)then return false end
    return line==nil or (id~=nil and type(line)=="string" and #line<=256)
end
function S.ValidEntries(entries)
    if type(entries)~="table" then return false end
    for key,entry in pairs(entries) do
        if type(key)~="number" or key%1~=0 or key<1 or key>#entries or type(entry)~="table" then return false end
        if entry.type~="cooldown" and entry.type~="usable" and entry.type~="stance" and entry.type~="equipment" and not auraTypes[entry.type] and entry.type~="custom" and not IsCombined(entry)then return false end
        if not M.CustomMonitor.Valid(entry)then return false end
        if entry.soundEnabled~=nil and type(entry.soundEnabled)~="boolean"then return false end
        if entry.soundWhen~=nil and entry.soundWhen~="start" and entry.soundWhen~="finish" then return false end
        for _,key in ipairs({"sound","soundPath","soundID"})do
            if entry[key]~=nil and (type(entry[key])~="string" or #entry[key]>512)then return false end
        end
        for _,key in ipairs({"triggerGlowColor","maxStackGlowColor"})do
            local color=entry[key]
            if color~=nil then
                if type(color)~="table" or #color~=4 then return false end
                for index=1,4 do
                    local value=color[index]
                    if type(value)~="number" or value~=value or value<0 or value>1 then return false end
                end
            end
        end
        if type(entry.value)~="string" or #entry.value>384 then return false end
        if entry.effect~=nil and (type(entry.effect)~="string" or #entry.effect>384)then return false end
        if entry.blizzardCategory~=nil and not validBlizzardCategories[entry.blizzardCategory]then return false end
        if not S.ValidSpellChoice(entry) then return false end
        local cooldownID=entry.blizzardCooldownID
        if cooldownID~=nil and (type(cooldownID)~="number" or cooldownID<=0 or cooldownID>2147483647 or cooldownID%1~=0)then return false end
        if entry.showShortcut~=nil and type(entry.showShortcut)~="boolean" then return false end
        if entry.reverseDisplay~=nil and type(entry.reverseDisplay)~="boolean" then return false end
        if entry.onlyMine~=nil and type(entry.onlyMine)~="boolean" then return false end
        if entry.shortcut~=nil and (type(entry.shortcut)~="string" or #entry.shortcut>128) then return false end
        if entry.shortcutColor~=nil then
            if type(entry.shortcutColor)~="table" then return false end
            for i=1,4 do
                local v=entry.shortcutColor[i]
                if type(v)~="number" or v~=v or v<0 or v>1 then return false end
            end
            for k in pairs(entry.shortcutColor)do if type(k)~="number" or k%1~=0 or k<1 or k>4 then return false end end
        end
        for _,key in ipairs({"triggerGlow","maxStackGlow","onlyWhenTriggered","auraBeforeCooldown"})do
            if entry[key]~=nil and type(entry[key])~="boolean" then return false end
        end
        for _,key in ipairs({"combatVisibility","bossVisibility"})do
            if entry[key]~=nil and entry[key]~="only" and entry[key]~="hide" then return false end
        end
        if entry.maxStacks~=nil and (type(entry.maxStacks)~="number" or entry.maxStacks%1~=0 or entry.maxStacks<0 or entry.maxStacks>999)then return false end
        if entry.slot~=nil and (type(entry.slot)~="number" or entry.slot%1~=0 or entry.slot<1 or entry.slot>19)then return false end
        for field in pairs(entry)do
            if field~="type" and field~="value" and field~="showShortcut" and field~="shortcut" and field~="shortcutColor"
                and field~="reverseDisplay" and field~="onlyMine" and field~="effect" and field~="blizzardCooldownID"
                and not extraEntryFields[field] and not soundFields[field] and not M.CustomMonitor.fields[field]then return false end
        end
    end
    for i=1,#entries do if type(entries[i])~="table" then return false end end
    return true
end
local classes={WARRIOR=true,PALADIN=true,HUNTER=true,ROGUE=true,PRIEST=true,DEATHKNIGHT=true,
    SHAMAN=true,MAGE=true,WARLOCK=true,MONK=true,DRUID=true,DEMONHUNTER=true,EVOKER=true}
function S.ValidClassProfiles(profiles)
    if type(profiles)~="table"then return false end
    for class,entries in pairs(profiles)do if not classes[class]or not S.ValidEntries(entries)then return false end end
    return true
end
function S.ValidClass(class)return type(class)=="string"and classes[class]==true end
local function CurrentClass()
    local _,class=Safe(UnitClass,"player")
    return S.ValidClass(class)and class or nil
end
local function MonitorGroup(design)
    for _,node in ipairs(design and design.nodes or {})do if node.id=="playerSkillMonitor"then return node end end
end
function S.ValidCharacter(key)
    return type(key)=="string"and #key>0 and #key<=128 and not key:find("[%c]")
end
local function CharacterNameKey()
    local name,realm=Safe(UnitFullName or UnitName,"player")
    realm=realm and realm~=""and realm or Safe(GetNormalizedRealmName or GetRealmName)
    if type(name)=="string"and name~=""and type(realm)=="string"and realm~=""then return "char:"..name.."-"..realm end
end
function S.CurrentCharacter()
    local guid=Safe(UnitGUID,"player")
    if S.ValidCharacter(guid)then return guid end
    local key=CharacterNameKey();return S.ValidCharacter(key)and key
end
function S.TalentContext()
    local count=Number(Safe(GetNumTalentGroups,false,false))or Number(Safe(GetNumSpecGroups,false,false))or 1
    local active=Number(Safe(GetActiveTalentGroup,false,false))or Number(Safe(GetActiveSpecGroup,false,false))
        or Number(Safe(C_SpecializationInfo and C_SpecializationInfo.GetActiveSpecGroup,false,false))or 1
    active=math.max(1,math.floor(active));count=math.max(active,math.floor(count))
    local interface=M.Compat.interface or 0
    if interface>=70000 then
        local index=Number(Safe(GetSpecialization or (C_SpecializationInfo and C_SpecializationInfo.GetSpecialization)))
        local spec=index and Number(Safe(GetSpecializationInfo or (C_SpecializationInfo and C_SpecializationInfo.GetSpecializationInfo),index))
        if spec and spec>0 then
            -- The active config is the working spec tree, not the saved loadout.
            local saved=interface>=100000 and Number(Safe(C_ClassTalents and C_ClassTalents.GetLastSelectedSavedConfigID,spec))
            if saved and saved>0 and saved<=1000000000 and saved%1==0 then
                return "spec:"..spec..":loadout:"..saved,active,count,saved
            end
            return "spec:"..spec,active,count
        end
    end
    return "talent:"..active,active,count
end
function S.CurrentProfile()
    local character=S.CurrentCharacter();if not character then return end
    local suffix=S.TalentContext();local key=character.."#"..suffix
    return S.ValidCharacter(key)and key
end
function S.RefreshMonitorTitle(title)
    local _,active,count,loadout=S.TalentContext();local text=M:T("监控设置")
    if loadout then
        local info=Safe(C_Traits and C_Traits.GetConfigInfo,loadout)
        if type(info)=="table"and type(info.name)=="string"and info.name~=""then text=text.." · "..info.name end
    elseif count==2 then text=text.." "..(active==1 and "|cffff80c0"..M:T("主天赋")or "|cff40ff80"..M:T("副天赋")).."|r"end
    title:SetText(text);title:SetJustifyH("CENTER");title:SetWordWrap(false)
end
local function CharacterDefinition(id)
    if id=="playerSkillMonitor"then
        return {api=S,list="monitors",profiles="playerSkillMonitorsByCharacter",owner="playerSkillMonitorCharacter",legacy="playerSkillMonitorsByClass",class="playerSkillMonitorClass",revision="playerSkillMonitorCharacterRevision",ensure="EnsurePlayerSkillMonitor"}
    elseif id=="playerSkillMonitor2"then
        return {api=S,list="monitors",profiles="playerSkillMonitor2ByCharacter",owner="playerSkillMonitor2Character",legacy="playerSkillMonitor2ByClass",class="playerSkillMonitor2Class",revision="playerSkillMonitor2CharacterRevision",ensure="EnsurePlayerSkillMonitor"}
    elseif id=="playerOtherMonitor"then
        return {api=M.PlayerOtherMonitor,list="otherMonitors",profiles="playerOtherMonitorsByCharacter",owner="playerOtherMonitorCharacter",legacy="playerOtherMonitorsByClass",class="playerOtherMonitorClass",revision="playerOtherMonitorCharacterRevision",ensure="EnsurePlayerOtherMonitor"}
    end
end
local function CharacterGroup(id,design)
    for _,node in ipairs(design and design.nodes or {})do if node.id==id then return node end end
end
function S.ValidCharacterProfiles(profiles,valid)
    if type(profiles)~="table"then return false end
    local count=0
    for key,entries in pairs(profiles)do
        count=count+1;if count>512 or not S.ValidCharacter(key)or not valid(entries)then return false end
    end
    return true
end
local characterModules={"playerSkillMonitor","playerSkillMonitor2"}
function S.ValidTalentKey(key)
    if type(key)~="string"or #key>48 then return false end
    local spec,loadout=key:match("^spec:(%d+):loadout:(%d+)$")
    if spec then return tonumber(spec)>0 and tonumber(spec)<=1000000000 and tonumber(loadout)>0 and tonumber(loadout)<=1000000000 end
    local value=key:match("^talent:(%d+)$")or key:match("^spec:(%d+)$")
    return value~=nil and tonumber(value)>0 and tonumber(value)<=1000000000
end
local function SameCharacter(owner,character,name,class)
    if not S.ValidCharacter(owner.character)then return false end
    if owner.class and class and owner.class~=class then return false end
    if owner.character==character then return true end
    -- A GUID may be unavailable during early login. Only use the name alias
    -- when at least one identity is a fallback; two different GUIDs never match.
    return (owner.character:sub(1,5)=="char:"or character:sub(1,5)=="char:")
        and name~=nil and owner.name==name
end
local function GuardCharacterStore(root)
    local character=S.CurrentCharacter();if not character then return end
    local name,class=CharacterNameKey(),CurrentClass()
    local owner=root.owner
    local same=type(owner)=="table"and SameCharacter(owner,character,name,class)
    if type(owner)=="table"and not same then
        -- Preserve the foreign lists in the character file, but never bind or
        -- save the visible account layout over them on this character.
        if type(root.quarantinedMonitors)~="table"then root.quarantinedMonitors={}end
        root.quarantinedMonitors[#root.quarantinedMonitors+1]={owner=M.Copy(owner),monitors=M.Copy(root.monitors),
            designModes=M.Copy(root.designModes),sharedDesign=M.Copy(root.sharedDesign),skillMonitorModes=M.Copy(root.skillMonitorModes)}
        root.monitors={}
        root.attackVoiceID=nil;root.designModes=nil;root.designModesSeeded=nil;root.sharedDesign=nil;root.skillMonitorModes=nil
        for _,id in ipairs(characterModules)do
            root.monitors[id]={migrated=true,profiles={},template={}}
        end
        S.profileBindings={}
        if M.Print then M:Print("监控存档所属角色或职业不匹配，原列表已隔离保留。请为当前角色重新配置或使用配置导入。")end
    end
    -- Untagged legacy files are claimed without guessing their spell class or
    -- replacing existing lists. Explicit imports remain the portable path.
    if same and character:sub(1,5)=="char:"and owner.character:sub(1,5)~="char:"then
        owner.name=name or owner.name;owner.class=class or owner.class
    else
        root.owner={character=character,name=name or(same and owner.name or nil),class=class or(same and owner.class or nil)}
    end
end
local function HasConfiguredSkills(entries)
    if not S.ValidEntries(entries) then return false end
    for _,entry in ipairs(entries)do
        if entry.type=="custom" or entry.type=="equipment" or entry.value~="" then return true end
    end
    return false
end

function S.MergeSkillModeStore(primary,alternate)
    local function Entries(store,profile)
        local profiles=store.profiles or {}
        local spec=profile:match("^(spec:%d+):loadout:%d+$")
        return profiles[profile] or (spec and profiles[spec]) or store.template
    end
    local profile=S.TalentContext()
    if not primary then return M.Copy(alternate),alternate and HasConfiguredSkills(Entries(alternate,profile)) end
    if not alternate then return M.Copy(primary),false end
    local preferAlternate=not HasConfiguredSkills(Entries(primary,profile)) and HasConfiguredSkills(Entries(alternate,profile))
    local result=M.Copy(preferAlternate and alternate or primary)
    result.profiles=result.profiles or {}
    -- Prefer the current mode for conflicts. Recover populated talent lists
    -- that were absent or empty on that side of the old split.
    for key,entries in pairs(primary.profiles or {})do
        if HasConfiguredSkills(entries) or result.profiles[key]==nil then result.profiles[key]=M.Copy(entries)end
    end
    for key,entries in pairs(alternate.profiles or {})do
        if HasConfiguredSkills(entries) and not HasConfiguredSkills(result.profiles[key]) then
            result.profiles[key]=M.Copy(entries)
        end
    end
    if preferAlternate then result.profiles[profile]=M.Copy(Entries(alternate,profile))end
    if not HasConfiguredSkills(result.template) and HasConfiguredSkills(alternate.template) then result.template=M.Copy(alternate.template)end
    return result,preferAlternate
end

function S.InitCharacterStore()
    local loaded=type(MangUICharacterDB)=="table"
    if type(MangUICharacterDB)~="table"then MangUICharacterDB={}end
    local root=MangUICharacterDB
    if type(root.schema)=="number"and root.schema>3 then error("角色配置由更新版本创建，请更新 MangUI；现有配置未修改。")end
    root.schema=3
    if M.characterDB~=root then M.characterDB=root;S.profileBindings={};S.characterStorageLoaded=loaded;S.recoveredModeSkills=nil end
    GuardCharacterStore(root)
    local shared=M.DisplayModes.CharacterProfile(root)
    if root.skillMonitorModes and M.db then
        local mode=M.DisplayModes.Minimal() and "minimal" or "standard"
        local primary=root.skillMonitorModes[mode] or {}
        local alternate=root.skillMonitorModes[M.DisplayModes.Other(mode)] or {}
        S.recoveredModeSkills={}
        for _,id in ipairs(characterModules)do
            if primary[id] or alternate[id] then
                shared.monitors[id],S.recoveredModeSkills[id]=S.MergeSkillModeStore(primary[id],alternate[id])
            end
        end
        root.skillMonitorModes=nil
        S.profileBindings={}
    end
    if not M.characterSaveEvents then
        local frame=CreateFrame("Frame");M.characterSaveEvents=frame;frame:RegisterEvent("PLAYER_LOGOUT")
        frame:SetScript("OnEvent",function()
            if not M.db then return end
            M:SavePlayerSkillMonitorClass()
            M.MonitorSharing.SaveCharacterMonitors()
            MangUIUFDB=S.AccountSnapshot(M.db)
        end)
    end
    return root
end
local function CharacterStore(id)
    local root=S.InitCharacterStore()
    local stores=M.DisplayModes.CharacterProfile(root).monitors
    local d=CharacterDefinition(id);local store=stores[id]
    if type(store)~="table"then store={};stores[id]=store end
    if type(store.profiles)~="table"then store.profiles={}end
    for key,entries in pairs(store.profiles)do if not S.ValidTalentKey(key)or not d.api.ValidEntries(entries)then store.profiles[key]=nil end end
    if store.template~=nil and not d.api.ValidEntries(store.template)then store.template=nil end
    return store,d
end
function S.IsProfileBound(id)
    local binding=S.profileBindings and S.profileBindings[id]
    return binding and binding.root==MangUICharacterDB and binding.character==S.CurrentCharacter()and binding.profile==S.TalentContext()
end
function S.SaveCharacter(id)
    local store,d=CharacterStore(id);local group=M.db and CharacterGroup(id,M.db.design)
    if not group or not S.IsProfileBound(id)or not d.api.ValidEntries(group[d.list])then return end
    local profile=S.TalentContext();store.profiles[profile]=M.Copy(group[d.list])
    -- Retain a migration copy until a later login confirms the new character
    -- variable was loaded from disk, including clients still using an old TOC.
    if not S.characterStorageLoaded then
        local key=S.CurrentProfile()
        local db=M.db;db[d.profiles]=type(db[d.profiles])=="table"and db[d.profiles]or {}
        db[d.profiles][key]=M.Copy(group[d.list])
    end
end
local function LegacyCharacterProfiles(id,config,store,portable)
    local d=CharacterDefinition(id);local profiles=config[d.profiles]or {};local character=S.CurrentCharacter();local fallback=CharacterNameKey()
    local identities={}
    if character then identities[character]=true end;if fallback then identities[fallback]=true end
    if portable and S.ValidCharacter(config[d.owner])then identities[config[d.owner]:match("^(.-)#")or config[d.owner]]=true end
    local consumed={}
    for key,entries in pairs(type(profiles)=="table"and profiles or {})do
        local identity,profile
        if type(key)=="string"then identity,profile=key:match("^(.-)#(.+)$")end
        if identities[key]and d.api.ValidEntries(entries)then store.template=M.Copy(entries);consumed[#consumed+1]=key
        elseif identity and identities[identity]and S.ValidTalentKey(profile)and d.api.ValidEntries(entries)then
            store.profiles[profile]=M.Copy(entries);consumed[#consumed+1]=key
        end
    end
    local owner=config[d.owner];local group=CharacterGroup(id,config.design)
    if group and d.api.ValidEntries(group[d.list])and S.ValidCharacter(owner)then
        local identity,profile=owner:match("^(.-)#(.+)$")
        if identities[owner]then store.template=M.Copy(group[d.list])
        elseif identities[identity]and S.ValidTalentKey(profile)then store.profiles[profile]=M.Copy(group[d.list])end
    end
    local class=CurrentClass();local legacy=config[d.legacy]
    if not store.template then
        local candidate=type(legacy)=="table"and legacy[class]
        local owned=identities[owner]or (type(owner)=="string"and identities[owner:match("^(.-)#")])
        if not candidate and group and config[d.profiles]==nil and config[d.legacy]==nil
            and (portable or owned or (owner==nil and config[d.class]==class and class~=nil))then candidate=group[d.list]end
        -- Account-wide module reset presets have no character ownership.
        -- Never seed a new character from another character's reset list.
        store.template=M.Copy(d.api.ValidEntries(candidate)and candidate or {d.api.NewEntry()})
    end
    return consumed
end
local function IsStarterList(entries)
    if not entries or #entries==0 then return true end
    local entry=entries and #entries==1 and entries[1]
    if not entry or entry.type~="cooldown" or entry.value~="" or (entry.shortcut or "")~=""
        or entry.reverseDisplay or entry.showShortcut==false or entry.effect or entry.blizzardCooldownID
        or entry.auraBeforeCooldown==false or entry.combatVisibility or entry.bossVisibility then return false end
    local color=entry.shortcutColor
    return not color or (color[1]==1 and color[2]==1 and color[3]==1 and color[4]==1)
end
function S.BindCharacter(id)
    local store,d=CharacterStore(id);local db=M.db;local group=db and CharacterGroup(id,db.design)
    local character=S.CurrentCharacter();local profile=S.TalentContext();if not group or not character then return end
    local prior=S.profileBindings[id]
    if prior and prior.root==MangUICharacterDB and prior.character==character and d.api.ValidEntries(group[d.list])then
        store.profiles[prior.profile]=M.Copy(group[d.list])
    end
    if not store.migrated then
        LegacyCharacterProfiles(id,db,store,false)
        if id=="playerSkillMonitor2" and not next(store.profiles) then
            local source=CharacterStore("playerSkillMonitor")
            store.template=M.Copy(source.template or {S.NewEntry()})
            store.profiles=M.Copy(source.profiles)
        end
        store.migrated=true
    end
    if S.characterStorageLoaded then
        local consumed=LegacyCharacterProfiles(id,db,{profiles={}},false)
        for _,key in ipairs(consumed)do db[d.profiles][key]=nil end
    end
    -- Keep the previous spec-wide list frozen as the seed for every loadout.
    local specProfile=profile:match("^(spec:%d+):loadout:%d+$")
    group[d.list]=M.Copy(store.profiles[profile]or (specProfile and store.profiles[specProfile])or store.template or {d.api.NewEntry()})
    NormalizeManualTypes(group[d.list])
    M[d.ensure](M,db.design);store.profiles[profile]=M.Copy(group[d.list])
    S.profileBindings[id]={root=MangUICharacterDB,character=character,profile=profile}
end
function S.BlizzardSyncEnabled(key,id)
    if not id and not key then
        for _,module in ipairs(characterModules)do if S.BlizzardSyncEnabled(nil,module) then return true end end
        return false
    end
    id=id or "playerSkillMonitor"
    local store=M.characterDB and M.DisplayModes.CharacterProfile(M.characterDB).monitors[id]
    if not key then
        for _,category in ipairs(S.BlizzardCategories or {})do
            if S.BlizzardSyncEnabled(category.key,id)then return true end
        end
        return false
    end
    local value=store and type(store.blizzardSyncCategories)=="table" and store.blizzardSyncCategories[key]
    if type(value)=="boolean" then return value end
    return id=="playerSkillMonitor" and key=="Essential" and (not store or store.useBlizzardCooldownManager~=false)
end
local observed,requestedSync={},{}
function S.SetBlizzardSyncEnabled(enabled,key,id)
    id=id or "playerSkillMonitor"
    if M.Compat.interface~=16001 or not S.IsProfileBound(id) or not M:CanEdit() then return end
    key=key or "Essential"
    if not validBlizzardCategories[key]then return end
    local store=CharacterStore(id)
    if type(store.blizzardSyncCategories)~="table"then store.blizzardSyncCategories={} end
    store.blizzardSyncCategories[key]=enabled==true
    observed[id..key]=nil
    local profile=S.CurrentProfile()
    requestedSync[id..key]=enabled and profile or nil
    if enabled then S.QueueBlizzardSync()end
end

local function NeedsBlizzardStarter(store,group)
    if store.blizzardStarterImported or not IsStarterList(group.monitors)
        or not IsStarterList(store.template) then return false end
    for _,entries in pairs(store.profiles) do
        if not IsStarterList(entries) then return false end
    end
    return true
end

local observingBlizzard,blizzardSyncTimer,blizzardSyncAfterCombat
local BLIZZARD_SYNC_FAST_RETRIES=4
local BLIZZARD_STARTER_RETRIES=12
local function ObserveBlizzardModule(id)
    if not M.db or not S.IsProfileBound(id)then return false,false end
    local profile=S.CurrentProfile()
    local group=CharacterGroup(id,M.db.design)
    if not group or not profile then return false,false end
    local store=CharacterStore(id)
    local ready,waitingForStarter=true,false
    for _,category in ipairs(S.BlizzardCategories or {})do
        local key=category.key
        if S.BlizzardSyncEnabled(key,id)then
            local starter=id=="playerSkillMonitor" and key=="Essential" and NeedsBlizzardStarter(store,group)
            local desired=Safe(S.ReadBlizzardCooldowns,key)
            if not desired or (starter and #desired==0)then
                ready=false;waitingForStarter=waitingForStarter or starter
            else
                local signature={}
                for i,entry in ipairs(desired)do signature[i]=entry.blizzardCooldownID..":"..entry.value end
                signature=table.concat(signature,",")
                local last=observed[id..key]
                local changed=last and (profile~=last.profile or signature~=last.signature)
                if changed or starter or requestedSync[id..key]==profile or (not last and (id=="playerSkillMonitor2" or key~="Essential")) then
                    local synced,imported=Safe(S.SyncBlizzardCooldowns,group,desired,key)
                    if not synced or (starter and not imported)then return false,starter end
                    if starter then
                        store.blizzardStarterImported=true
                        store.blizzardStarterPending=nil
                    end
                end
                requestedSync[id..key]=nil
                observed[id..key]={profile=profile,signature=signature}
            end
        end
    end
    return ready,waitingForStarter
end
local function ObserveBlizzardCooldowns()
    local ready,waitingForStarter=true,false
    for _,id in ipairs(characterModules)do
        if S.BlizzardSyncEnabled(nil,id)then
            local synced,waiting=ObserveBlizzardModule(id)
            ready=ready and synced
            waitingForStarter=waitingForStarter or waiting
        end
    end
    return ready,waitingForStarter
end


function S.QueueBlizzardSync(attempt)
    if not observingBlizzard or not S.BlizzardSyncEnabled() or blizzardSyncTimer then return end
    if InCombatLockdown() then blizzardSyncAfterCombat=true;return end
    if not C_Timer or not C_Timer.After then return end
    attempt=attempt or 0
    local delay=attempt==0 and .25 or (attempt<=BLIZZARD_SYNC_FAST_RETRIES and .4 or 2)
    blizzardSyncTimer=true
    C_Timer.After(delay,function()
        blizzardSyncTimer=nil
        if not S.BlizzardSyncEnabled() then return end
        if InCombatLockdown() then blizzardSyncAfterCombat=true;return end
        local ready,waitingForStarter=ObserveBlizzardCooldowns()
        local retryLimit=waitingForStarter and BLIZZARD_STARTER_RETRIES or BLIZZARD_SYNC_FAST_RETRIES
        if not ready and attempt<retryLimit then S.QueueBlizzardSync(attempt+1) end
    end)
end

local function WatchBlizzardLayoutChanges()
    local elapsed,wasOpen=0,false
    local watcher=CreateFrame("Frame")
    watcher:SetScript("OnUpdate",function(_,delta)
        elapsed=elapsed+delta
        if elapsed<.5 then return end
        elapsed=0
        if not S.BlizzardSyncEnabled()then wasOpen=false;return end
        local settings=CooldownViewerSettings
        local open=settings and M.Compat.Bool(Safe(settings.IsShown,settings))
        -- Observe from our own frame, never from a Blizzard layout callback.
        if open or wasOpen then S.QueueBlizzardSync()end
        wasOpen=open
    end)
end

local function ObserveBlizzardEvent(event,unit)
    if M.Compat.interface~=16001 then return end
    if event=="PLAYER_ENTERING_WORLD" and not observingBlizzard then
        observingBlizzard=true
        WatchBlizzardLayoutChanges()
        S.QueueBlizzardSync()
    elseif event=="PLAYER_REGEN_ENABLED" then
        if blizzardSyncAfterCombat then blizzardSyncAfterCombat=nil;S.QueueBlizzardSync()end
    elseif event=="SPELLS_CHANGED" or event=="LEARNED_SPELL_IN_TAB" or event=="ACTIVE_TALENT_GROUP_CHANGED"
        or event=="PLAYER_TALENT_UPDATE" or (event=="PLAYER_SPECIALIZATION_CHANGED" and (not unit or unit=="player"))
        or event=="TRAIT_CONFIG_UPDATED" or event=="ACTIVE_COMBAT_CONFIG_CHANGED" or event=="ACTIVE_PLAYER_SPECIALIZATION_CHANGED"
        or event=="COOLDOWN_VIEWER_DATA_LOADED" or event=="COOLDOWN_VIEWER_TABLE_HOTFIXED" or event=="COOLDOWN_VIEWER_SPELL_OVERRIDE_UPDATED" then
        S.QueueBlizzardSync()
    end
end
function S.CleanCharacterSettings(settings)
    if type(settings)~="table"then return end
    local result={}
    for id,raw in pairs(settings)do
        local d=CharacterDefinition(id);if not d or type(raw)~="table"or type(raw.profiles)~="table"then return end
        local count=0;local store={profiles={}}
        for profile,entries in pairs(raw.profiles)do
            count=count+1;if count>64 or not S.ValidTalentKey(profile)or not d.api.ValidEntries(entries)then return end
            store.profiles[profile]=M.Copy(entries)
        end
        if raw.template~=nil then if not d.api.ValidEntries(raw.template)then return end;store.template=M.Copy(raw.template)end
        if raw.useBlizzardCooldownManager~=nil then
            if id=="playerOtherMonitor" or type(raw.useBlizzardCooldownManager)~="boolean" then return end
            store.useBlizzardCooldownManager=raw.useBlizzardCooldownManager
        end
        if raw.blizzardSyncCategories~=nil then
            if id=="playerOtherMonitor" or type(raw.blizzardSyncCategories)~="table"then return end
            for key,enabled in pairs(raw.blizzardSyncCategories)do
                if not validBlizzardCategories[key] or type(enabled)~="boolean" then return end
            end
            store.blizzardSyncCategories=M.Copy(raw.blizzardSyncCategories)
        end
        for key in pairs(raw)do
            if key~="profiles" and key~="template" and key~="useBlizzardCooldownManager" and key~="blizzardSyncCategories" then return end
        end
        if id~="playerOtherMonitor" then result[id]=store end
    end
    return result
end
function S.ExportCharacterSettings()
    local result={}
    for _,id in ipairs(characterModules)do
        S.SaveCharacter(id)
        local store=CharacterStore(id)
        result[id]={profiles=M.Copy(store.profiles),template=store.template and M.Copy(store.template),
            useBlizzardCooldownManager=store.useBlizzardCooldownManager,blizzardSyncCategories=store.blizzardSyncCategories}
    end
    return S.CleanCharacterSettings(result)
end
function S.ImportCharacter(id,config)
    local root=S.InitCharacterStore()
    local stores=M.DisplayModes.CharacterProfile(root).monitors
    local d=CharacterDefinition(id);local group=CharacterGroup(id,M.db.design);if not group then return end
    local store
    if config.characterMonitors and config.characterMonitors[id]then
        store=M.Copy(config.characterMonitors[id])
        local profile=S.TalentContext()
        -- Saved loadout IDs differ between characters. Apply the exported visible
        -- list to an unknown receiving loadout and retain the other saved lists.
        if profile:find(":loadout:",1,true)and not store.profiles[profile]and d.api.ValidEntries(group[d.list])then
            store.profiles[profile]=M.Copy(group[d.list])
        end
    else
        local existing=CharacterStore(id);store={profiles=M.Copy(existing.profiles)}
        LegacyCharacterProfiles(id,config,store,true)
        -- Old exports carry one visible list; bind that list to the receiving talent.
        store.profiles[S.TalentContext()]=M.Copy(group[d.list])
    end
    store.migrated=true;stores[id]=store
    S.profileBindings[id]=nil;S.BindCharacter(id)
end
function S.AccountSnapshot(db)
    local result=M.Copy(db)
    for _,id in ipairs(characterModules)do
        local d=CharacterDefinition(id);local group=CharacterGroup(id,result.design)
        if group then group[d.list]={}end
        if result.inactiveDesign then
            result.inactiveDesign[d.owner]=nil;result.inactiveDesign[d.revision]=nil
        end
        result[d.owner]=nil;result[d.revision]=nil
    end
    M.MonitorSharing.RestoreAccountMonitorGroups(result)
    return result
end
function S.CleanCharacterSharing(config,id)
    local d=CharacterDefinition(id)
    if type(config)~="table"or config.module~=id then return end
    if config.format==2 then
        if not d.api.ValidEntries(config.entries)then return end
        return {format=2,module=id,entries=M.Copy(config.entries)}
    end
    if config.format~=1 or type(config.profiles)~="table"then return end
    for token,entries in pairs(config.profiles)do if not S.ValidClass(token)or not d.api.ValidEntries(entries)then return end end
    if next(config.profiles)==nil then return end
    if config.scope=="class"then
        if not S.ValidClass(config.class)or not config.profiles[config.class]then return end
        for token in pairs(config.profiles)do if token~=config.class then return end end
    elseif config.scope~="all"or config.class~=nil then return end
    return {format=1,module=id,scope=config.scope,class=config.class,profiles=M.Copy(config.profiles)}
end
function S.ExportCharacterSharing(id)
    local d=CharacterDefinition(id);S.SaveCharacter(id);local group=M.db and CharacterGroup(id,M.db.design)
    return group and S.CleanCharacterSharing({format=2,module=id,entries=group[d.list]},id)
end
function S.ApplyCharacterSharing(id,config)
    local d=CharacterDefinition(id);local db=M.db;local group=CharacterGroup(id,db.design)
    if not S.CurrentCharacter()or not group then return false end
    local entries=config.format==2 and config.entries or config.profiles[config.class or CurrentClass()]
    if not entries then return false,"旧版配置中没有当前职业的监控列表，未导入。"end
    S.SaveCharacter(id)
    group[d.list]=M.Copy(entries);NormalizeManualTypes(group[d.list]);S.SaveCharacter(id)
    M[d.ensure](M,db.design);return true
end
function S.RefreshProfileBindings()
    local key=S.CurrentProfile();local db=M.db
    if not key or not db then return false end
    local skillsChanged=not (S.IsProfileBound("playerSkillMonitor")and S.IsProfileBound("playerSkillMonitor2"))
    local H=M.MonitorSharing
    local monitorsChanged=not H.CharacterMonitorsBound()
    if not skillsChanged and not monitorsChanged then return false end
    M.DisplayModes.FlushEditors()
    if monitorsChanged then
        if M.EditorUndo then M.EditorUndo.ClearModules("commonItems","raidBuffs")end
        monitorsChanged=H.BindCharacterMonitors()
    end
    if skillsChanged then M:BindPlayerSkillMonitorClass()end
    if not skillsChanged and not monitorsChanged then return false end
    M:Commit();return true
end
function M:SavePlayerSkillMonitorClass()
    for _,id in ipairs(characterModules)do S.SaveCharacter(id) end
end
function M:BindPlayerSkillMonitorClass()
    for _,id in ipairs(characterModules)do S.BindCharacter(id) end
end
function M:ImportPlayerSkillMonitorClasses(config)
    for _,id in ipairs(characterModules)do S.ImportCharacter(id,config) end
end
function M:EnsurePlayerSkillMonitor(design)
    if not design or not design.nodes then return end
    local legacy
    for index=#design.nodes,1,-1 do
        local node=design.nodes[index]
        if node.id=="playerOtherMonitor" then legacy=node;table.remove(design.nodes,index)
        elseif node.id=="playerOtherMonitorIcons" or node.parent=="playerOtherMonitor" then table.remove(design.nodes,index) end
    end
    local seen={};for _,n in ipairs(design.nodes)do seen[n.id]=n end
    for _,id in ipairs(characterModules)do
        local group=seen[id]
        local created=not group
        if not group and id=="playerSkillMonitor2" then
            group=M.Copy(seen.playerSkillMonitor)
            group.id=id;group.label="职业技能监控2";group.layer=345
            group.monitors={S.NewEntry()}
            if legacy then
                group.x,group.y=legacy.x,legacy.y
            else
                local first=seen.playerSkillMonitor
                group.y=(first.y or -120)-64
            end
            design.nodes[#design.nodes+1]=group
        elseif not group then
            local cd=seen.cooldownMonitor
            group={id="playerSkillMonitor",label="玩家技能监控",kind="group",compound="playerSkillMonitor",scope="player",unit="player",
                x=0,y=-120,width=2,height=2,scale=cd and cd.scale or 1,scaleReference=cd and (cd.scaleReference or cd.scale) or 1,
                point="CENTER",anchor="CENTER",alpha=1,enabled=true,layer=340,monitors={S.NewEntry()},rules={},conditions={}}
            design.nodes[#design.nodes+1]=group
        end
        seen[id]=group
        if not S.ValidEntries(group.monitors) then group.monitors={S.NewEntry()} end
        if group.hideWithoutTarget==nil then group.hideWithoutTarget=false end
        group.growthDirection=S.Direction(group)
        for key,v in pairs(skillNumeric)do group[key]=M.Clamp(tonumber(group[key]) or v[3],v[1],v[2])end
        for _,key in ipairs(skillChecks)do group[key]=group[key]~=false end
        group.skillRangeRed=group.skillRangeRed==true
        for _,entry in ipairs(group.monitors)do
            entry.value=S.Input(entry.value);entry.shortcut=S.Input(entry.shortcut)
            if entry.type=="custom"then M.CustomMonitor.Defaults(entry)end
            if entry.showShortcut==nil then entry.showShortcut=true end
            if entry.shortcutColor==nil then entry.shortcutColor={1,1,1,1} end
        end
        if not seen[id.."Icons"] then
            design.nodes[#design.nodes+1]={id=id.."Icons",label=group.label,kind="skillmonitor",parent=id,
                internal=true,locked=true,scope="player",unit="player",x=0,y=0,width=216,height=66,autoWidth=true,
                scale=1,point="CENTER",anchor="CENTER",alpha=1,enabled=true,layer=group.layer+1}
        end
        if created and id=="playerSkillMonitor" then S.RestorePosition(group)end
    end
end
function M:UpgradePlayerSkillMonitorDefaults(db)
    if db.playerSkillMonitorDefaultsRevision==2 then return end
    local group=MonitorGroup(db.moduleDefaults)
    if group then
        if not (self.recordedDefaults and MonitorGroup(self.recordedDefaults))then
            group.growthDirection="CENTER";S.RestorePosition(group)
        end
        -- Repair the exact 1.0.527 default, which ignored scale and mover pivot.
        local active=MonitorGroup(db.design)
        if active and active.x==0 and active.y==-120 and S.Direction(active)=="CENTER"then S.RestorePosition(active)end
        db.playerSkillMonitorDefaultsRevision=2
    end
end
M.moduleIDs.playerSkillMonitor=true
M.moduleIDs.playerSkillMonitor2=true
function S.Entries(group,draft)
    local result={}
    for _,entry in ipairs(group.monitors or {})do
        if entry==draft or entry.type=="custom" or entry.type=="equipment" or entry.value~="" then result[#result+1]=entry end
    end
    return result
end
function S.MoveBounds(group)
    local count=#S.Entries(group)
    if count==0 then count=#samples end -- Movement mode shows the sample row.
    return S.RowOffset(group,count),20,math.max(180,count*S.IconPitch(group)+20),math.max(112,S.IconSize(group)+72)
end
function S.RestorePosition(group,reference)
    local x,y=0,-120
    if reference then
        local cx,cy=S.MoveBounds(reference);local scale=M:NodeScale(reference)
        x,y=((reference.x or 0)+cx)*scale,((reference.y or 0)+cy)*scale
    end
    local cx,cy=S.MoveBounds(group);local scale=math.max(.001,M:NodeScale(group))
    group.x,group.y=x/scale-cx,y/scale-cy
end
M:EnsurePlayerSkillMonitor(M.defaults);M:EnsurePlayerSkillMonitor(M.recordedDefaults)
function S.EntryIndex(group,entry)
    for i,current in ipairs(group.monitors or {})do if current==entry then return i end end
end
local desaturationCurves,spellOpacityCurves={},{}
local reversedOpacity=.6
local function DisplayCurve(curves,reversed,inactive,active)
    if not curves[reversed] and C_CurveUtil and C_CurveUtil.CreateCurve and Enum and Enum.LuaCurveType then
        local curve=C_CurveUtil.CreateCurve()
        curve:SetType(Enum.LuaCurveType.Step)
        curve:AddPoint(0,reversed and active or inactive)
        curve:AddPoint(.001,reversed and inactive or active)
        curves[reversed]=curve
    end
    return curves[reversed]
end
local function NativeAurasAvailable()
    local interface=M.Compat.interface or 0
    if interface~=16001 and interface<120000 then return false end
    if not C_XMLUtil or not C_XMLUtil.GetTemplateInfo then return false end
    if not C_XMLUtil.GetTemplateInfo("CustomAuraContainerTemplate") and not InCombatLockdown() and C_AddOns and C_AddOns.LoadAddOn then
        Safe(C_AddOns.LoadAddOn,"Blizzard_AuraContainer")
    end
    return C_XMLUtil.GetTemplateInfo("CustomAuraContainerTemplate")~=nil
end
local function ClearCooldown(cooldown)
    if cooldown.Clear then cooldown:Clear() else cooldown:SetCooldown(0,0) end
end
local function ConfigureSwipe(timer)
    if timer.SetReverse then timer:SetReverse(true)end
    if timer.SetSwipeColor then timer:SetSwipeColor(0,0,0,.7)end
end
local countdownFontSize=16 -- Shared by countdowns and count labels.
local function Font(label)
    label:SetFont(M:EffectiveFontPath(M.MYRIAD),countdownFontSize,"OUTLINE");label:SetTextColor(1,1,1,1)
    label:SetJustifyH("CENTER");label:SetShadowColor(0,0,0,1);label:SetShadowOffset(1,-1)
end
local function CountFont(label)
    Font(label);label:SetShadowColor(0,0,0,0);label:SetShadowOffset(0,0)
end
local function CountText(label,value,minimum)
    if not Readable(value)then label.monitorTextValid=nil;label:SetFormattedText("%d",value);return end
    local count=Number(value)
    M.CustomMonitor.SetText(label,count and count>=(minimum or 2) and tostring(count)or "")
end
local echoCountFormatter
local function NativeStackOptions(slot)
    if slot.minimumAuraStacks~=1 then return {} end
    if not echoCountFormatter then
        local formatter=Safe(C_StringUtil and C_StringUtil.CreateNumericRuleFormatter)
        local rounding=Enum and Enum.NumericRuleFormatRounding
        if formatter and rounding and pcall(formatter.SetBreakpoints,formatter,{
            {threshold=0,format="%d",rounding=rounding.Down,step=1},
        })then echoCountFormatter=formatter end
    end
    return {formatter=echoCountFormatter}
end
-- Keep the visual the same size. The aura group's right edge is one unit
-- from its origin while empty and moves off screen on a match. Only the
-- inactive artwork follows that edge; no clip or secret geometry read.
local auraLayoutTemplate="DisableUntrustedLayoutScriptsTemplate"
S.auraBackdropLayoutWidth=16384
function S.CreateAuraBackdrop(parent,container)
    if not C_XMLUtil.GetTemplateInfo(auraLayoutTemplate)then return end
    local backdrop=CreateFrame("Frame",nil,parent,auraLayoutTemplate)
    backdrop:SetSize(40,40);backdrop:EnableMouse(false)
    local ok=pcall(backdrop.SetPoint,backdrop,"TOPLEFT",container,"TOPRIGHT",-1,0)
    if ok then return backdrop end
    backdrop:Hide()
end
local function AuraVisibilityMarker(parent)
    local marker=CreateFrame("Frame",nil,parent)
    marker:SetAllPoints();marker:EnableMouse(false)
    return marker
end
local function NativeShortcut(slot,marker,frame)
    local key=marker:CreateFontString(nil,"OVERLAY")
    key:SetPoint("CENTER",frame,"BOTTOM",2,2)
    key:SetFont(M:EffectiveFontPath(M.MYRIAD),countdownFontSize,"OUTLINE")
    key:SetTextColor(1,1,1,.7)
    key:SetText(slot.shortcut:GetText())
    return key
end
local function PlaySkillFinish(slot,now)
    local entry=slot.entry
    if entry and entry.soundEnabled and entry.soundWhen=="finish" and now-(slot.lastSoundFinishAt or -1)>.75 then
        slot.lastSoundFinishAt=now
        M.PlayerOtherMonitor.Play(entry)
    end
end

local function ListenForCountdownEnd(slot,timer,auraTracker)
    timer:HookScript("OnCooldownDone",function()
        local state,entry=slot.skillSound,slot.entry
        if auraTracker and not slot.resettingSoundTimer and entry and entry.type=="debuff"
            and entry.soundEnabled and entry.soundWhen=="finish" and slot.spellID
            and slot.nativeSpellID==slot.spellID and slot:IsVisible()
            and GetTime()-(slot.targetSoundChangedAt or -1)>.05 then
            for _,current in ipairs(slot.nativeGlows or {})do
                if current==auraTracker then
                    if not state or state.entry~=entry then state={entry=entry};slot.skillSound=state end
                    -- This widget is bound to the filtered aura itself.
                    -- Its completion can arrive without a readable start edge.
                    state.completedTimer=timer
                    slot.debuffFinish=nil
                    PlaySkillFinish(slot,GetTime())
                    return
                end
            end
        end
        if not slot.resettingSoundTimer and state and state.entry==entry and (entry.soundEnabled or entry.onlyWhenTriggered)
            and state.nativeTimer==timer and state.active then
            if timer==slot.soundTimer then state.soundTimerArmed=nil end
            state.completedTimer=timer
        end
    end)
end
local function PaintSkillGlow(glow,enabled,color,now)
    M.CustomMonitor.PaintGlow(glow,enabled,color or whiteGlow,now)
end
local function CreateNativeGlowDisplay(slot,marker)
    -- The marker observes the aura, but the glow belongs to MangUI's slot.
    local glow=M.CustomMonitor.CreateGlow(slot,slot.texture)
    glow:SetFrameLevel(slot:GetFrameLevel()+25)
    return {glow=glow,marker=marker}
end
local function PaintNativeGlow(display,enabled,now,color)
    if not display or not display.glow then return end
    local glow,marker=display.glow,display.marker
    local visible=enabled and marker and Safe(marker.IsVisible,marker)
    if type(visible)=="boolean" then
        if not Readable(visible) then
            if glow.SetAlphaFromBoolean then
                glow:SetAlphaFromBoolean(visible,1,0)
                PaintSkillGlow(glow,true,color,now)
                return
            end
        elseif visible then
            glow:SetAlpha(1)
            PaintSkillGlow(glow,true,color,now)
            return
        end
    end
    glow:Hide()
end
local function BindNativeStackGlow(slot,display)
    local threshold=StackGlowThreshold(slot.entry)
    if display.threshold==threshold then return end
    local frame=display.frame
    if threshold and frame.SetApplicationBar then
        if not display.bar then
            local bar=CreateFrame("StatusBar",nil,frame);bar:SetAllPoints();bar:EnableMouse(false)
            display.bar=bar
            local owned=CreateNativeGlowDisplay(slot,AuraVisibilityMarker(bar))
            display.glow,display.marker=owned.glow,owned.marker
        end
        -- The engine owns bar visibility and applies the threshold even to
        -- aura applications that are unavailable to addon Lua in combat.
        if not pcall(frame.SetApplicationBar,frame,display.bar,{minApplications=threshold,maxApplications=threshold+1}) then return end
    elseif display.bar then
        display.glow:Hide()
        Safe(frame.ClearApplicationBar,frame)
    end
    display.threshold=threshold
end
-- Let the native button and application bar carry the glow visibility.
-- Their children inherit show/hide even if Lua cannot query the aura in combat.
local function BindNativeTriggerGlow(slot,tracker,icon)
    local entry=slot.entry
    local enabled=TriggerGlowEnabled(entry)
    if enabled and not tracker.triggerGlow then
        tracker.triggerGlow=M.CustomMonitor.CreateGlow(tracker.auraFrame,icon)
    end
    if tracker.triggerGlow then
        Safe(PaintSkillGlow,tracker.triggerGlow,enabled,entry.triggerGlowColor,0)
    end
end

local function BindNativeAuraGlow(slot,tracker)
    BindNativeTriggerGlow(slot,tracker,slot.texture)
    local entry=slot.entry
    local threshold=StackGlowThreshold(entry)
    local frame=tracker.auraFrame
    if threshold and (tracker.stackBar or frame.SetApplicationBar) then
        if not tracker.stackBar then
            local bar=CreateFrame("StatusBar",nil,frame)
            bar:SetAllPoints();bar:EnableMouse(false);bar:Hide()
            tracker.stackBar=bar
            tracker.stackGlow=M.CustomMonitor.CreateGlow(bar,slot.texture)
        end
        if tracker.stackThreshold~=threshold and frame.SetApplicationBar
            and pcall(frame.SetApplicationBar,frame,tracker.stackBar,{minApplications=threshold,maxApplications=threshold+1})then
            tracker.stackThreshold=threshold
        end
    end
    if tracker.stackGlow then
        Safe(PaintSkillGlow,tracker.stackGlow,threshold~=nil and tracker.stackThreshold==threshold,entry.maxStackGlowColor,0)
    end
end
local function StyleNativeAura(slot,frame,reversed,nativeGlows)
    frame:SetSize(40,40);frame:EnableMouse(false);frame:EnableMouseMotion(true)
    frame:SetTooltipAnchorPoint("ANCHOR_RIGHT");frame:SetHideTooltipInCombat(false)
    local forever=slot.nativeHost~=nil
    if forever then frame:SetFrameLevel(slot.baseIconFrame:GetFrameLevel()+2)end
    frame.monitorIcon=frame:CreateTexture(nil,"ARTWORK");frame.monitorIcon:SetAllPoints();frame.monitorIcon:SetDesaturated(reversed)
    if reversed and forever and not slot.nativeBackdrop and not slot.entry.onlyWhenTriggered then
        -- The provider owns visibility. An opaque, dimmed icon covers the
        -- colored base even when the client forbids reading aura visibility.
        frame.monitorIcon:SetVertexColor(.5,.5,.5,1)
    elseif reversed then
        frame.monitorIcon:SetAlpha(reversedOpacity)
    end
    frame.monitorTime=frame:CreateFontString(nil,"OVERLAY");Font(frame.monitorTime)
    frame.monitorTime:SetPoint("BOTTOM",frame,"TOP",0,7)
    frame:SetIcon(frame.monitorIcon);frame:SetDurationText(frame.monitorTime,S.DurationTextOptions())
    frame.monitorCount=frame:CreateFontString(nil,"OVERLAY");CountFont(frame.monitorCount)
    frame.monitorCount:SetPoint("BOTTOMRIGHT",frame,"BOTTOMRIGHT",-1,1);frame:SetApplicationCount(frame.monitorCount,NativeStackOptions(slot))
    local presence=AuraVisibilityMarker(frame)
    local tracker={marker=presence,auraFrame=frame}
    if forever and slot.entry.onlyWhenTriggered then
        tracker.shortcut=NativeShortcut(slot,presence,frame)
    end
    nativeGlows[#nativeGlows+1]=tracker
    local swipe
    if frame.SetDurationCooldown then
        local timer=CreateFrame("Cooldown",nil,frame,"CooldownFrameTemplate")
        timer:SetAllPoints();timer:EnableMouse(false)
        timer:SetDrawEdge(false);timer:SetDrawBling(false);timer:SetDrawSwipe(false)
        if slot.masqueGroup=="receivedBuffs" then
            ConfigureSwipe(timer)
            timer:SetDrawSwipe(slot.showCooldownSwipe)
            swipe=timer
        end
        M.CustomMonitor.SetVisual(timer,"SetHideCountdownNumbers",true);timer.noCooldownCount=true
        ListenForCountdownEnd(slot,timer,tracker)
        tracker.timer=timer;frame:SetDurationCooldown(timer)
    end
    M.MasqueIcons.AttachSwipes(frame.monitorIcon,slot.masqueGroup,40,40,swipe)
    BindNativeAuraGlow(slot,tracker)
    if forever then return end
    -- The provider denies direct access to its AuraButtons once auras become
    -- secret. Our own child exposes inherited visibility as a secret boolean;
    -- pass it straight to the alpha setter without querying the AuraButton.
    frame.monitorPresence=presence
    -- Remove the colored backing while a native aura icon is present, so its
    -- half opacity is not composited over another fully opaque icon.
    frame.baseIconGate=CreateFrame("Frame",nil,slot.baseIconGate or slot.baseIconFrame)
    frame.baseIconGate:SetAllPoints();frame.baseIconGate:EnableMouse(false)
    slot.baseIconGate=frame.baseIconGate;M.MasqueIcons.Reparent(slot.texture,frame.baseIconGate)
    slot.nativeFrames[#slot.nativeFrames+1]=frame
end
local function NativeAura(slot,aura,reversed)
    local parent=slot
    if M.Compat.interface==16001 then
        slot.nativeHost=CreateFrame("Frame",nil,slot)
        slot.nativeHost:SetAllPoints()
        parent=slot.nativeHost
    end
    local container=CreateFrame("AuraContainer",nil,parent,"CustomAuraContainerTemplate")
    container:SetEnabled(false);container:SetUnit(aura.unit);container:SetPoint("TOPLEFT",slot,"TOPLEFT",0,0)
    slot.nativeFrames={};slot.nativeGlows={};slot.nativeAuras=container
    local keepBaseIcon=slot.nativeRowLayout and aura.unit=="player"
    if slot.nativeHost and not keepBaseIcon and not slot.entry.onlyWhenTriggered then
        local backdrop=S.CreateAuraBackdrop(slot.nativeHost,container)
        if backdrop then
            slot.nativeBackdrop=backdrop:CreateTexture(nil,"ARTWORK");slot.nativeBackdrop:SetAllPoints()
            slot.nativeBackdrop:SetTexture(M:TextureFile(slot.customFallbackIcon))
            slot.nativeBackdrop:SetDesaturated(not reversed);slot.nativeBackdrop:SetAlpha(reversed and 1 or .5)
            M.MasqueIcons.Attach(slot.nativeBackdrop,slot.masqueGroup,40,40)
        end
    end
    local width=slot.nativeBackdrop and S.auraBackdropLayoutWidth or 40
    local nativeGlows=slot.nativeGlows
    slot.nativeAuraFilter=AuraFilter(aura,slot.entry.onlyMine~=false)
    container:AddAuraGroup("monitor",slot.nativeAuraFilter,{maxFrameCount=0,
        initializeFrame=function(frame)StyleNativeAura(slot,frame,reversed,nativeGlows)end})
    container:SetFlowLayoutAnchorPoint("TOPLEFT")
    container:SetFlowLayoutGrowthDirection(AnchorUtil.FlowDirection.Right,AnchorUtil.FlowDirection.Down)
    container:SetFlowLayoutMaximumLineSize(width+.001)
    container:SetAuraGroupLayout("monitor",{elementSpacing=0,lineSpacing=0,elementWidth=width,elementHeight=40})
end
-- Native AuraButtons can become inaccessible after initialization. Keep one
-- initialized container per style and switch containers without restyling them.
local nativeVariantFields={"nativeAuras","nativeHost","nativeBackdrop","nativeFrames","nativeGlows","nativeAuraType","nativeAuraFilter","baseIconGate"}
local function SelectNativeAura(slot,aura)
    local reversed=slot.entry.reverseDisplay==true
    -- Each Forever variant has fixed artwork. Once combat starts its AuraButton
    -- and all attached regions can become forbidden, including font strings.
    local variant=(reversed and 1 or 0)+(M.Compat.interface==16001 and slot.entry.onlyWhenTriggered and 2 or 0)
        +(slot.minimumAuraStacks==1 and 4 or 0)
        +(slot.nativeRowLayout and aura.unit=="player" and not slot.entry.onlyWhenTriggered and 8 or 0)
    if slot.nativeAuras and slot.nativeVariant==variant then return end
    slot.nativeVariants=slot.nativeVariants or {}
    if slot.nativeAuras then
        slot.nativeAuras:SetEnabled(false)
        if slot.nativeHost then slot.nativeHost:Hide() end
        local saved={}
        for _,key in ipairs(nativeVariantFields)do saved[key]=slot[key] end
        slot.nativeVariants[slot.nativeVariant]=saved
    end
    local saved=slot.nativeVariants[variant]
    for _,key in ipairs(nativeVariantFields)do slot[key]=saved and saved[key] or nil end
    slot.nativeVariant=variant
    M.MasqueIcons.Reparent(slot.texture,slot.baseIconGate or slot.baseIconFrame)
    if not slot.nativeAuras then
        NativeAura(slot,aura,reversed)
        slot.nativeAuraType=slot.entry.type
    end
    if slot.nativeHost then slot.nativeHost:Show() end
    if slot.nativeBackdrop then slot.nativeBackdrop:SetTexture(M:TextureFile(slot.customFallbackIcon))end
end
local function Icon(view,o,i)
    local slot=o.skillIcons[i];if slot then return slot end
    local timerTemplate=M.Compat.interface==16001 and C_XMLUtil and C_XMLUtil.GetTemplateInfo
        and C_XMLUtil.GetTemplateInfo(auraLayoutTemplate) and auraLayoutTemplate or nil
    local rowTemplate=o.usesNativeAuras and o.spec.parent~="receivedBuffs" and timerTemplate or nil
    slot=CreateFrame("Frame",nil,o.frame,rowTemplate);slot:SetSize(40,40);slot:EnableMouse(true)
    slot.nativeRowLayout=rowTemplate~=nil
    slot.masqueGroup=o.spec.parent=="receivedBuffs" and "receivedBuffs" or "playerSkillMonitor"
    slot.baseIconFrame=CreateFrame("Frame",nil,slot);slot.baseIconFrame:SetAllPoints();slot.baseIconFrame:EnableMouse(false)
    slot.texture=slot.baseIconFrame:CreateTexture(nil,"ARTWORK");slot.texture:SetAllPoints()
    slot.timerGate=CreateFrame("Frame",nil,slot,timerTemplate)
    slot.timerGate:SetSize(40,40);slot.timerGate:SetPoint("TOPLEFT",slot,"TOPLEFT")
    slot.timerGateAnchor=slot
    slot.text=slot.timerGate:CreateFontString(nil,"OVERLAY");Font(slot.text);slot.text:SetPoint("BOTTOM",slot.timerGate,"TOP",0,7)
    slot.countGate=CreateFrame("Frame",nil,slot);slot.countGate:SetAllPoints()
    slot.count=slot.countGate:CreateFontString(nil,"OVERLAY");CountFont(slot.count)
    slot.cooldown=CreateFrame("Cooldown",nil,slot.timerGate,"CooldownFrameTemplate");slot.cooldown:SetAllPoints();slot.cooldown:EnableMouse(false)
    ListenForCountdownEnd(slot,slot.cooldown)
    slot.gcd=CreateFrame("Cooldown",nil,slot,"CooldownFrameTemplate")
    slot.gcd:SetAllPoints();slot.gcd:EnableMouse(false)
    slot.gcd:SetDrawEdge(false);slot.gcd:SetDrawBling(false);slot.gcd:SetDrawSwipe(true)
    M.CustomMonitor.SetVisual(slot.gcd,"SetHideCountdownNumbers",true);slot.gcd.noCooldownCount=true
    if slot.gcd.SetSwipeColor then slot.gcd:SetSwipeColor(0,0,0,.45)end
    slot.cooldown:SetDrawEdge(false);slot.cooldown:SetDrawBling(false);slot.cooldown:SetDrawSwipe(false)
    ConfigureSwipe(slot.cooldown)
    M.CustomMonitor.SetVisual(slot.cooldown,"SetHideCountdownNumbers",true);slot.cooldown.noCooldownCount=true
    slot.effectSwipe=CreateFrame("Cooldown",nil,slot,"CooldownFrameTemplate")
    slot.effectSwipe:SetAllPoints();slot.effectSwipe:EnableMouse(false)
    slot.effectSwipe:SetDrawEdge(false);slot.effectSwipe:SetDrawBling(false)
    M.CustomMonitor.SetVisual(slot.effectSwipe,"SetHideCountdownNumbers",true)
    slot.effectSwipe.noCooldownCount=true;ConfigureSwipe(slot.effectSwipe)
    local formatter=S.CountdownFormatter()
    if formatter and slot.cooldown.SetCountdownFormatter then slot.cooldown:SetCountdownFormatter(formatter)
    elseif slot.cooldown.SetCountdownAbbrevThreshold then slot.cooldown:SetCountdownAbbrevThreshold(60)end
    if slot.cooldown.GetCountdownFontString then
        slot.nativeTime=slot.cooldown:GetCountdownFontString()
        if slot.nativeTime then Font(slot.nativeTime);slot.nativeTime:ClearAllPoints();slot.nativeTime:SetPoint("BOTTOM",slot.timerGate,"TOP",0,7)end
    end
    -- Keep the annotation above the native aura overlay and cooldown children.
    slot.shortcutFrame=CreateFrame("Frame",nil,slot);slot.shortcutFrame:SetAllPoints();slot.shortcutFrame:EnableMouse(false)
    slot.shortcutFrame:SetFrameLevel(slot:GetFrameLevel()+30)
    slot.shortcut=slot.shortcutFrame:CreateFontString(nil,"OVERLAY");slot.shortcut:SetPoint("CENTER",slot,"BOTTOM",2,2)
    slot.count:SetPoint("BOTTOMRIGHT",slot,"BOTTOMRIGHT",-1,1)
    slot.countGate:SetFrameLevel(slot.shortcutFrame:GetFrameLevel()+1)
    slot:SetScript("OnEnter",function(self)
        if not self.entry then return end
        if self.nativeRowLayout then
            GameTooltip:SetOwner(UIParent,"ANCHOR_CURSOR")
        else
            GameTooltip:SetOwner(self,"ANCHOR_RIGHT")
        end
        if self.spellID and GameTooltip.SetSpellByID then GameTooltip:SetSpellByID(self.spellID)
        else GameTooltip:AddLine(self.entry.value,1,1,1)end
        GameTooltip:Show()
    end)
    slot:SetScript("OnLeave",function()GameTooltip:Hide()end)
    if not view.preview then
        M.MasqueIcons.AttachSwipes(slot.texture,slot.masqueGroup,40,40,slot.cooldown,slot.effectSwipe,slot.gcd)
    end
    o.skillIcons[i]=slot;return slot
end
local Shortcut
local learnedSpells,spellChoices
function S.LearnedSpell(name)
    if not name then return end
    if not learnedSpells then
        learnedSpells={}
        spellChoices={}
        local function Add(id,lineName,lineKey,subtext)
            id=Number(id)
            if not id or id<=0 then return end
            local spell,_,icon=M.PetBuffs.SpellInfo(id)
            if spell then
                learnedSpells[spell]={id,icon}
                if not subtext then subtext=Safe(C_Spell and C_Spell.GetSpellSubtext or GetSpellSubtext,id)end
                if not subtext and GetSpellInfo then local _,rankText=Safe(GetSpellInfo,id);subtext=rankText end
                subtext=Readable(subtext) and type(subtext)=="string" and subtext or nil
                local rank=subtext and tonumber(subtext:match("(%d+)%s*$"))
                local base=Number(Safe(C_Spell and C_Spell.GetBaseSpell,id))
                local list=spellChoices[spell] or {}
                spellChoices[spell]=list
                list[id]={id=id,icon=icon,source=lineName,line=lineKey,rank=rank,base=base and base>0 and base or id}
            end
        end
        local book=C_SpellBook
        local bank=Enum and Enum.SpellBookSpellBank and Enum.SpellBookSpellBank.Player
        if bank and book and book.GetSpellBookSkillLineInfo and book.GetSpellBookItemType then
            for tab=1,Number(Safe(book.GetNumSpellBookSkillLines)) or 0 do
                local line=Safe(book.GetSpellBookSkillLineInfo,tab)
                if line and (not line.offSpecID or line.offSpecID==0) then
                    for index=line.itemIndexOffset+1,line.itemIndexOffset+line.numSpellBookItems do
                        local kind,action,id=Safe(book.GetSpellBookItemType,index,bank)
                        if Enum.SpellBookItemType and kind==Enum.SpellBookItemType.Spell then
                            local _,subtext=Safe(book.GetSpellBookItemName,index,bank)
                            local lineKey=line.skillLineID or line.name
                            Add(id or action,line.name,lineKey and ("book:"..lineKey),subtext)
                        end
                    end
                end
            end
        elseif GetSpellBookItemInfo then
            for tab=1,Number(Safe(GetNumSpellTabs)) or 0 do
                local tabName,_,offset,count,_,offSpec=Safe(GetSpellTabInfo,tab)
                if offset and count and (not offSpec or offSpec==0)then
                    for index=offset+1,offset+count do
                        local kind,id=Safe(GetSpellBookItemInfo,index,BOOKTYPE_SPELL or "spell")
                        if kind=="SPELL" then
                            local _,subtext=Safe(GetSpellBookItemName,index,BOOKTYPE_SPELL or "spell")
                            Add(id,tabName,tabName and ("tab:"..tabName),subtext)
                        end
                    end
                end
            end
        end
    end
    local spell=learnedSpells[name]
    if spell then return spell[1],spell[2],true end
    local _,id,icon=M.PetBuffs.SpellInfo(name)
    return id,icon
end
function S.CanSelectSpell(entry)
    return entry and (entry.type=="cooldown" or entry.type=="usable" or entry.type=="stance"
        or auraTypes[entry.type]~=nil or effectTypes[entry.type]~=nil)
end

function S.SelectedSpell(entry)
    if entry and ExplicitSealEcho(entry.value) then return end
    local selected=S.CanSelectSpell(entry) and entry.selectedSpellID
    if not selected then return end
    local name,_,icon=M.PetBuffs.SpellInfo(selected)
    if not name then return selected,icon end
    S.LearnedSpell(name)
    local base=Number(Safe(C_Spell and C_Spell.GetBaseSpell,selected)) or selected
    if base<=0 then base=selected end
    local best,family=nil,{[selected]=true,[base]=true}
    for _,candidate in pairs(spellChoices[name] or {})do
        if candidate.base==base or (entry.selectedSpellLine and candidate.rank and candidate.line==entry.selectedSpellLine)then
            family[candidate.id]=true
            if not best or (candidate.rank or 0)>(best.rank or 0)
                or ((candidate.rank or 0)==(best.rank or 0) and candidate.id==selected)then
                best=candidate
            end
        end
    end
    return best and best.id or selected,best and best.icon or icon,family
end

local function MonitorSpellInfo(value)
    local echoID=ExplicitSealEcho(value)
    if echoID then
        local localized,_,icon=M.PetBuffs.SpellInfo(echoID)
        return localized or sealEchoes[echoID][1],echoID,icon
    end
    local name,id,icon=M.PetBuffs.SpellInfo(value)
    if id or M.Compat.interface~=16001 or type(value)~="string" or value=="" or tonumber(value) then return name,id,icon end
    local lower=value:lower()
    local match,matchName,matchIcon
    for echo in pairs(sealEchoes)do
        local localized,_,echoIcon=M.PetBuffs.SpellInfo(echo)
        if localized and localized:lower()==lower then
            -- Ambiguous names must not bind two distinct effects at once.
            if match then return name,id,icon end
            match,matchName,matchIcon=echo,localized,echoIcon
        end
    end
    if match then return matchName,match,matchIcon end
    local learned,learnedIcon=S.LearnedSpell(value)
    if learned then return value,learned,learnedIcon end
    if M.RaidBuffMonitor and M.RaidBuffMonitor.ResolveName then
        return M.RaidBuffMonitor.ResolveName(value)
    end
    return name,id,icon
end

function S.SpellChoices(value)
    local name,id,icon=MonitorSpellInfo(value)
    id=tonumber(value) or id
    name=name or (not tonumber(value) and value)
    if not name or name=="" then return {} end
    if M.Compat.interface==16001 and sealEchoIDs[id] then return {{id=id,icon=icon}},name end
    S.LearnedSpell(name)
    local list=spellChoices[name] or {}
    local groups={}
    for _,candidate in pairs(list)do
        local key=candidate.rank and candidate.line or candidate.base
        local best=groups[key]
        if not best or (candidate.rank or 0)>(best.rank or 0)
            or ((candidate.rank or 0)==(best.rank or 0) and candidate.id<best.id)then groups[key]=candidate end
    end
    local choices={}
    for _,candidate in pairs(groups)do choices[#choices+1]=candidate end
    if id and id>0 and not list[id]then
        local base=Number(Safe(C_Spell and C_Spell.GetBaseSpell,id))
        if not (base and groups[base]) then choices[#choices+1]={id=id,icon=icon} end
    end
    table.sort(choices,function(a,b)return a.id<b.id end)
    return choices,name
end

local function Resolve(slot,entry)
    local name,id,icon
    local received=slot.masqueGroup=="receivedBuffs"
    if received then
        name,id,icon=M.RaidBuffMonitor.ResolveName(entry.value)
        local observed=slot.receivedAura
        if observed and observed.value==entry.value then
            id,icon=id or observed.id,observed.icon or icon
        else slot.receivedAura=nil end
        if entry.value~="" and not id then M.RaidBuffMonitor.RequestBuffName(entry.value)end
    else name,id,icon=MonitorSpellInfo(entry.value) end
    if entry.type=="equipment" and M.PlayerOtherMonitor then
        local _,itemName,itemIcon=M.PlayerOtherMonitor.Item(entry.slot or 13)
        name,icon=itemName,itemIcon
    end
    id=tonumber(entry.value) or id or Safe(C_Spell and C_Spell.GetSpellIDForSpellIdentifier,entry.value)
    if not Readable(id) then id=nil end
    local exactEcho=M.Compat.interface==16001 and auraTypes[entry.type] and sealEchoIDs[id]
    local selected,selectedIcon,family
    if not exactEcho then selected,selectedIcon,family=S.SelectedSpell(entry)end
    if selected then
        id,icon=selected,selectedIcon
        name=M.PetBuffs.SpellInfo(selected) or name
    elseif not exactEcho and name and (entry.type=="cooldown" or entry.type=="usable" or effectTypes[entry.type]~=nil or auraTypes[entry.type])then
        local current,currentIcon=S.LearnedSpell(name)
        if received then icon=icon or currentIcon
        else id,icon=current or id,currentIcon or icon end
    end
    if slot.auraInput~=entry.value or slot.auraEntryType~=entry.type or slot.selectedSpellID~=entry.selectedSpellID
        or (slot.spellID and slot.spellID~=id) then
        slot.observedAuraIDs=nil;slot.debuffObservedDuration=nil;slot.debuffFinish=nil;slot.debuffCast=nil
        slot.selfCastAuraEnd,slot.selfCastAuraInstance=nil,nil
    end
    slot.auraInput,slot.auraEntryType,slot.selectedSpellID=entry.value,entry.type,entry.selectedSpellID
    slot.entry=entry;slot.spellID=id;slot.spellName=name or entry.value
    slot.auraMatchName=not selected and (name or (not tonumber(entry.value) and entry.value)) or nil
    slot.selectedFamily=nil
    if entry.nativeAuraIDs then
        slot.selectedFamily=entry.nativeAuraIDs
        slot.spellID=tonumber(entry.value)
        slot.auraMatchName=nil
        icon=entry.nativeAuraIcon or icon
    elseif exactEcho then
        slot.selectedFamily={[id]=true}
        slot.auraMatchName=nil
    elseif selected then
        family=family or {[selected]=true}
        local override=Number(Safe(C_Spell and C_Spell.GetOverrideSpell or FindSpellOverrideByID,selected))
        if override and override>0 then family[override]=true end
        slot.selectedFamily=M.Copy(family)
        local lookup=C_UnitAuras and C_UnitAuras.GetCooldownAuraBySpellID
        for spell in pairs(family)do
            local aura=Number(Safe(lookup,spell))
            if aura and aura>0 then slot.selectedFamily[aura]=true end
        end
    end
    slot.minimumAuraStacks=M.Compat.interface==16001
        and (entry.nativeAuraIDs==sealEchoIDs or sealEchoIDs[slot.spellID]) and 1 or nil
    slot.selfCastAuraDuration=M.Compat.interface==16001 and (entry.type=="buff" or entry.type=="playerDebuff")
        and selfCastAuraDurations[slot.spellID] or nil
    M.CustomMonitor.SetVisual(slot.texture,"SetTexture",M:TextureFile(icon or 134400));slot.customFallbackIcon=icon or 134400
    if slot.nativeBackdrop then slot.nativeBackdrop:SetTexture(M:TextureFile(slot.customFallbackIcon))end
    slot.needsInfo=entry.type~="custom"and(not id or not icon);slot.nextInfo=GetTime()+1
end
local function BindAura(slot,enabled)
    local aura=auraTypes[slot.entry.type]
    if not aura and slot.nativeRowLayout and slot.entry.type=="stance" and slot.entry.onlyWhenTriggered then
        aura=auraTypes.buff
    end
    if enabled==false or not aura or not slot.spellID then
        slot.nativeSpellID=nil
        if slot.nativeAuras then slot.nativeAuras:SetEnabled(false)end
        return
    end
    slot.resettingSoundTimer=true
    SelectNativeAura(slot,aura)
    for _,watch in ipairs(slot.nativeGlows)do
        if watch.shortcut then Safe(watch.shortcut.SetText,watch.shortcut,slot.shortcut:GetText())end
    end
    if slot.masqueGroup=="receivedBuffs" then
        for _,tracker in ipairs(slot.nativeGlows)do
            if tracker.timer then M.CustomMonitor.SetVisual(tracker.timer,"SetDrawSwipe",slot.showCooldownSwipe)end
        end
    end
    slot.nativeAuras:SetEnabled(false)
    if slot.nativeAuraType~=slot.entry.type then
        slot.nativeAuras:SetUnit(aura.unit)
        slot.nativeAuraType=slot.entry.type
    end
    local filter=AuraFilter(aura,slot.entry.onlyMine~=false)
    if slot.nativeAuraFilter~=filter then
        slot.nativeAuras:SetAuraGroupFilterString("monitor",filter)
        slot.nativeAuraFilter=filter
    end
    local ids=slot.selectedFamily and M.Copy(slot.selectedFamily) or {[slot.spellID]=true}
    local raid=M.RaidBuffMonitor
    if not slot.selectedFamily and raid and raid.ExpandBuffRanks then
        local spell={name=slot.auraMatchName,value=slot.entry.value,id=slot.spellID}
        raid.ExpandBuffRanks(spell)
        for id in pairs(spell.ids or {})do ids[id]=true end
    end
    if not slot.selectedFamily then
        for id in pairs(slot.observedAuraIDs or {})do ids[id]=true end
        local mapped=Number(Safe(C_UnitAuras and C_UnitAuras.GetCooldownAuraBySpellID,slot.spellID))
        if mapped and mapped>0 then ids[mapped]=true end
    end
    slot.boundAuraIDs,slot.nativeAuraDirty=ids,nil
    slot.nativeAuras:SetAuraGroupCandidateFilters("monitor",{includeSpellIDs=ids})
    for _,tracker in ipairs(slot.nativeGlows or {})do Safe(BindNativeAuraGlow,slot,tracker)end
    slot.nativeAuras:SetAuraGroupMaxFrameCount("monitor",1)
    slot.nativeSpellID=slot.spellID
    slot.nativeAuras:SetEnabled(true);slot.nativeAuras:UpdateAllAuras()
    slot.resettingSoundTimer=nil
end
local effectVariantFields={"effectNative","effectNativeSingle","effectNativeIcon","effectPresence",
    "effectNativeGlow","effectNativeStack","effectNativeSwipe","effectTimerAnchor","effectNativeTrackers",
    "effectNativeCompact","effectTimerHeight","effectTimerClip"}
local function BindCDMTimerLayout(slot,native)
    local clip=CreateFrame("Frame",nil,slot,auraLayoutTemplate)
    clip:SetSize(112,84)
    clip:SetPoint("CENTER",slot,"TOP",0,0)
    clip:SetClipsChildren(true)
    clip:EnableMouse(false)
    local anchor=CreateFrame("Frame",nil,slot,auraLayoutTemplate)
    anchor:SetSize(40,40)
    anchor:EnableMouse(false)
    if not pcall(anchor.SetPoint,anchor,"TOPLEFT",native,"BOTTOMLEFT",0,1) then return end
    -- The empty native layout is one unit high. An active aura expands it
    -- downwards, moving the cooldown entirely below the clip. The aura timer
    -- remains on the native button and no protected visibility read is needed.
    slot.effectTimerAnchor,slot.effectTimerClip,slot.effectTimerHeight=anchor,clip,128
end
local function BindEffect(slot)
    if InCombatLockdown() then return end
    local native=slot.effectNative
    local effect=slot.effect
    slot.resettingSoundTimer=true
    if native then native:SetEnabled(false)end
    slot.boundEffect=nil
    if not effect or not next(effect.ids) or not NativeAurasAvailable() then slot.resettingSoundTimer=nil;return end
    local compact=slot.nativeRowLayout and slot.entry.onlyWhenTriggered==true and slot.entry.type~="usable"
    local isCDM=slot.entry.type=="blizzard"
    local useCDMLayout=isCDM and M.Compat.interface==16001
        and C_XMLUtil.GetTemplateInfo(auraLayoutTemplate)~=nil
    local useLayout=not compact and effect.timedOnly==true and M.Compat.interface==16001 and C_XMLUtil.GetTemplateInfo(auraLayoutTemplate)~=nil
    local tracksStacks=TracksStacks(slot.entry) or slot.entry.type=="blizzard"
    local reverse=slot.entry.reverseDisplay==true
    local variant=(useLayout and 1 or 0)+(tracksStacks and 2 or 0)+(compact and 4 or 0)+(reverse and 8 or 0)
        +(isCDM and 16 or 0)+(useCDMLayout and 32 or 0)
    if slot.effectVariant~=variant then
        slot.effectVariants=slot.effectVariants or {}
        if native then
            native:Hide()
            if slot.effectNativeGlow then slot.effectNativeGlow.glow:Hide()end
            local display=slot.effectNativeStack
            if display and display.glow then display.glow:Hide()end
            local previous={}
            for _,field in ipairs(effectVariantFields)do previous[field]=slot[field]end
            slot.effectVariants[slot.effectVariant]=previous
        end
        local saved=slot.effectVariants[variant]
        for _,field in ipairs(effectVariantFields)do slot[field]=saved and saved[field] or nil end
        slot.effectVariant=variant
        native=slot.effectNative
    end
    local filters={includeSpellIDs=effect.ids,maxDuration=(effect.timedOnly or isCDM) and math.huge or nil}
    if not native then
        native=CreateFrame("AuraContainer",nil,slot,"CustomAuraContainerTemplate")
        slot.effectNative=native
        native:SetEnabled(false);native:SetPoint("TOPLEFT",slot,"TOPLEFT",0,0)
        if useCDMLayout then BindCDMTimerLayout(slot,native)
        elseif useLayout then slot.effectTimerAnchor=S.CreateAuraBackdrop(slot,native)end
        local single=not compact and not slot.effectTimerAnchor and type(native.AddAuraSlot)=="function"
        slot.effectNativeSingle=single
        slot.effectNativeCompact=compact
        local trackers={}
        slot.effectNativeTrackers=trackers
        local options={candidateFilters=filters,initializeFrame=function(frame)
            frame:SetSize(40,40);frame:EnableMouse(false)
            frame:SetFrameLevel(slot.baseIconFrame:GetFrameLevel()+2)
            if single then frame:SetPoint("TOPLEFT",slot,"TOPLEFT")end
            local icon=frame:CreateTexture(nil,"ARTWORK")
            icon:SetSize(40,40);icon:SetPoint("TOPLEFT",frame,"TOPLEFT")
            slot.effectNativeIcon=icon
            icon:SetDesaturated(reverse);icon:SetAlpha(reverse and reversedOpacity or 1)
            frame:SetIcon(icon)
            local presence=AuraVisibilityMarker(frame)
            local tracker={marker=presence,auraFrame=frame,icon=icon}
            if compact then tracker.shortcut=NativeShortcut(slot,presence,frame)end
            trackers[#trackers+1]=tracker
            slot.effectPresence=presence
            if not isCDM then slot.effectNativeGlow=CreateNativeGlowDisplay(slot,presence)end
            if tracksStacks then
                slot.effectNativeStack={frame=frame}
                BindNativeStackGlow(slot,slot.effectNativeStack)
            end
            local timer=frame:CreateFontString(nil,"OVERLAY");Font(timer)
            timer:SetPoint("BOTTOM",frame,"TOPLEFT",20,7)
            frame:SetDurationText(timer,S.DurationTextOptions())
            local swipe
            if frame.SetDurationCooldown then
                swipe=CreateFrame("Cooldown",nil,frame,"CooldownFrameTemplate")
                swipe:SetSize(40,40);swipe:SetPoint("TOPLEFT",frame,"TOPLEFT");swipe:EnableMouse(false)
                swipe:SetDrawEdge(false);swipe:SetDrawBling(false)
                M.CustomMonitor.SetVisual(swipe,"SetHideCountdownNumbers",true)
                swipe.noCooldownCount=true;ConfigureSwipe(swipe)
                swipe:SetDrawSwipe(slot.showCooldownSwipe)
                slot.effectNativeSwipe=swipe
                tracker.timer=swipe
                ListenForCountdownEnd(slot,swipe)
                frame:SetDurationCooldown(swipe)
            end
            M.MasqueIcons.AttachSwipes(icon,slot.masqueGroup,40,40,swipe)
            if isCDM then BindNativeTriggerGlow(slot,tracker,icon)end
            if tracksStacks then
                local count=frame:CreateFontString(nil,"OVERLAY");CountFont(count)
                count:SetPoint("BOTTOMRIGHT",frame,"TOPLEFT",39,-39);frame:SetApplicationCount(count,{})
            end
        end}
        if single then
            native:AddAuraSlot("effect",effect.filter,options)
        else
            local width=slot.effectTimerAnchor and not slot.effectTimerClip and S.auraBackdropLayoutWidth or 40
            options.maxFrameCount=1
            native:AddAuraGroup("effect",effect.filter,options)
            native:SetFlowLayoutAnchorPoint("TOPLEFT")
            native:SetFlowLayoutGrowthDirection(AnchorUtil.FlowDirection.Right,AnchorUtil.FlowDirection.Down)
            native:SetFlowLayoutMaximumLineSize(width+.001)
            native:SetAuraGroupLayout("effect",{elementSpacing=0,lineSpacing=0,elementWidth=width,elementHeight=slot.effectTimerHeight or 40})
        end
    end
    native:SetUnit(effect.unit)
    if slot.effectNativeSingle then
        native:SetAuraSlotFilterString("effect",effect.filter)
        native:SetAuraSlotCandidateFilters("effect",filters)
    else
        native:SetAuraGroupFilterString("effect",effect.filter)
        native:SetAuraGroupCandidateFilters("effect",filters)
    end
    if slot.effectNativeStack then BindNativeStackGlow(slot,slot.effectNativeStack)end
    for _,tracker in ipairs(slot.effectNativeTrackers)do
        if tracker.shortcut then Safe(tracker.shortcut.SetText,tracker.shortcut,slot.shortcut:GetText())end
        if slot.entry.type=="blizzard" then Safe(BindNativeTriggerGlow,slot,tracker,tracker.icon)end
    end
    if slot.effectNativeIcon then
        local reversed=slot.entry.reverseDisplay==true
        Safe(M.CustomMonitor.SetVisual,slot.effectNativeIcon,"SetDesaturated",reversed)
        Safe(M.CustomMonitor.SetVisual,slot.effectNativeIcon,"SetAlpha",reversed and reversedOpacity or 1)
    end
    native:Show();native:SetEnabled(true);native:UpdateAllAuras()
    slot.boundEffect=effect
    slot.resettingSoundTimer=nil
end

local function AnchorSkillTimer(slot,anchor)
    if anchor==slot.rejectedTimerAnchor then anchor=slot end
    if slot.timerGateAnchor==anchor then return end
    slot.timerGate:ClearAllPoints()
    if not pcall(slot.timerGate.SetPoint,slot.timerGate,"TOPLEFT",anchor,"TOPLEFT") then
        slot.rejectedTimerAnchor=anchor
        anchor=slot
        slot.timerGate:SetPoint("TOPLEFT",slot,"TOPLEFT")
    end
    local parent=anchor~=slot and slot.effectTimerClip or slot
    if slot.timerGate:GetParent()~=parent then slot.timerGate:SetParent(parent)end
    slot.timerGateAnchor=anchor
end

local function SameEffectBinding(first,second)
    if first==second then return true end
    if not first or not second or first.unit~=second.unit or first.filter~=second.filter
        or first.timedOnly~=second.timedOnly then return false end
    for id in pairs(first.ids)do if not second.ids[id]then return false end end
    for id in pairs(second.ids)do if not first.ids[id]then return false end end
    return true
end
local function TargetDebuffEffect(slot,name,id)
    if slot.selectedFamily then
        if NativeAurasAvailable()then return {unit="target",filter="HARMFUL|PLAYER",timedOnly=true,ids=slot.selectedFamily} end
        return
    end
    if slot.cooldownDebuffName~=name then
        slot.cooldownDebuffName,slot.cooldownDebuffIDs=name,{}
    end
    if not NativeAurasAvailable()then return end
    local ids=M.Copy(slot.cooldownDebuffIDs)
    local function Add(candidate)
        if candidate and candidate>0 and M.PetBuffs.SpellInfo(candidate)==name then ids[candidate]=true end
    end
    Add(id)
    local override=id and Number(Safe(C_Spell and C_Spell.GetOverrideSpell or FindSpellOverrideByID,id))
    Add(override)
    local lookup=C_UnitAuras and C_UnitAuras.GetCooldownAuraBySpellID
    if id then Add(Number(Safe(lookup,id)))end
    if override and override>0 and override~=id then Add(Number(Safe(lookup,override)))end
    local raid=M.RaidBuffMonitor
    if raid and raid.ResolveName then
        local _,_,_,ranks=raid.ResolveName(name)
        for rank in pairs(ranks or {})do Add(Number(rank))end
    end
    return {unit="target",filter="HARMFUL|PLAYER",timedOnly=true,ids=ids}
end
local function ResolveEffect(slot,preview)
    local entry,id=slot.entry,slot.spellID
    local blizzardInfo
    if not preview and entry.type=="blizzard" and M.Compat.interface==16001 then
        blizzardInfo=Safe(S.GetBlizzardCooldownInfo,entry,id)
        if not Readable(blizzardInfo) or type(blizzardInfo)~="table"
            or (canaccesstable and not canaccesstable(blizzardInfo))then blizzardInfo=nil end
        local known=blizzardInfo and blizzardInfo.isKnown
        if (not blizzardInfo or not Readable(known)) and InCombatLockdown()
            and slot.resolvedBlizzardEntry==entry and slot.resolvedBlizzardSpell==id then
            -- Combat can temporarily restrict the CDM metadata. Keep the
            -- engine-owned aura timer for the already resolved spell.
            slot.effectDirty=false
            return
        end
    end
    slot.resolvedBlizzardEntry,slot.resolvedBlizzardSpell=nil,nil
    slot.effect,slot.effectAura,slot.effectSpell,slot.effectGlow,slot.effectRevenge=nil,nil,nil,nil,nil
    slot.auraBeforeCooldownName,slot.effectAuraUnit=nil,nil
    slot.blizzardID,slot.blizzardTimer,slot.blizzardDesaturated,slot.blizzardAuraActive=nil,nil,nil,nil
    slot.blizzardEnd=nil
    slot.effectKnown=true
    if not preview and IsCombined(entry) then
        local kind=effectTypes[entry.type]
        local ids,name={},nil
        if entry.type=="blizzard" and M.Compat.interface==16001 then
            local info=blizzardInfo
            local cdmKnown=info and Readable(info.isKnown) and info.isKnown==true
            local learnedID
            if not cdmKnown then
                -- A saved CDM entry can refer to a different rank from the one in the spellbook.
                local current,_,inSpellbook=S.LearnedSpell(slot.spellName)
                if inSpellbook then
                    learnedID=current
                elseif id and (M.Compat.Bool(Safe(IsPlayerSpell,id))
                    or M.Compat.Bool(Safe(IsSpellKnownOrOverridesKnown,id))
                    or M.Compat.Bool(Safe(IsSpellKnown,id))) then
                    learnedID=id
                end
            end
            slot.effectKnown=cdmKnown==true or learnedID~=nil
            slot.effectSpell=learnedID
            if info then
                slot.resolvedBlizzardEntry,slot.resolvedBlizzardSpell=entry,id
                slot.effectSpell=learnedID or Number(info.overrideSpellID) or Number(info.spellID)
                slot.blizzardID=Number(info.cooldownID) or entry.blizzardCooldownID
                local revengeName=M.PetBuffs.SpellInfo(6572)
                slot.effectRevenge=revengeName~=nil and slot.spellName==revengeName
                local hidden=FlagsUtil and Enum and Enum.CooldownSetSpellFlags and info.flags
                    and Safe(FlagsUtil.IsSet,info.flags,Enum.CooldownSetSpellFlags.HideAura)
                local mapped=Number(Safe(C_UnitAuras and C_UnitAuras.GetCooldownAuraBySpellID,slot.effectSpell or id))
                local lastStand=id==12975 or Number(info.spellID)==12975
                local linked=info.linkedSpellIDs
                if not Readable(linked) or type(linked)~="table"
                    or (canaccesstable and not canaccesstable(linked))then linked={}end
                local tracked=entry.blizzardCategory=="TrackedBuff"
                if not (Readable(hidden) and hidden==true)
                    and (tracked or lastStand or (Readable(info.hasAura) and info.hasAura==true) or #linked>0 or (mapped and mapped>0))then
                    kind=(tracked or lastStand or (Readable(info.selfAura) and info.selfAura==true)) and "buff" or "debuff"
                    for _,linkedID in ipairs(linked)do if Number(linkedID)then ids[linkedID]=true end end
                    if mapped and mapped>0 then ids[mapped]=true end
                    local tooltipID=Number(info.overrideTooltipSpellID)
                    if tooltipID and tooltipID>0 then ids[tooltipID]=true end
                    if id then ids[id]=true end
                    if slot.effectSpell then ids[slot.effectSpell]=true end
                    if lastStand then ids[12976]=true end
                end
            end
        elseif kind and entry.effect and entry.effect~="" then
            local effectName,resolved=M.PetBuffs.SpellInfo(entry.effect)
            local numeric=tonumber(entry.effect)
            local effectID=numeric or Number(resolved)
            if effectID and effectID>0 then ids[effectID]=true end
            name=effectName or (not numeric and entry.effect)
            if slot.selectedFamily then
                if not numeric then ids=M.Copy(slot.selectedFamily)end
                name=nil
            end
            if name then
                local known=S.LearnedSpell(name)
                if known then ids[known]=true end
                local raid=M.RaidBuffMonitor
                if raid and raid.ExpandBuffRanks then
                    local spell={value=entry.effect,name=name,id=effectID}
                    raid.ExpandBuffRanks(spell)
                    for rank in pairs(spell.ids or {})do ids[rank]=true end
                end
            end
        end
        if kind and (next(ids) or name)then
            local aura=auraTypes[kind]
            slot.effect={unit=aura.unit,filter=aura.filter,ids=ids,name=name}
            if entry.type=="blizzard" then
                local other=auraTypes[kind=="buff" and "debuff" or "buff"]
                slot.effect.alternate={unit=other.unit,filter=other.filter,ids=ids}
                if entry.blizzardCategory=="TrackedBuff" then
                    local onlyMine=entry.onlyMine~=false
                    slot.effect.onlyMine=onlyMine
                    slot.effect.filter=AuraFilter(aura,onlyMine)
                    slot.effect.alternate.onlyMine=onlyMine
                    slot.effect.alternate.filter=AuraFilter(other,onlyMine)
                end
            else
                slot.effect.onlyMine=entry.onlyMine~=false
                slot.effect.filter=AuraFilter(aura,slot.effect.onlyMine)
            end
        end
    end
    if not preview and entry.type=="cooldown" and entry.auraBeforeCooldown~=false then
        local name=slot.auraMatchName or (slot.selectedFamily and slot.spellName)
        if name and name~="" then
            slot.auraBeforeCooldownName=name
            slot.effect=TargetDebuffEffect(slot,name,id)
        end
    elseif not preview and id and entry.type=="usable" then
        local override=Number(Safe(C_Spell and C_Spell.GetOverrideSpell or FindSpellOverrideByID,id))
        local lookup=C_UnitAuras and C_UnitAuras.GetCooldownAuraBySpellID
        local mapped=Number(Safe(lookup,override and override>0 and override or id))
        if (not mapped or mapped<=0) and override and override~=id then mapped=Number(Safe(lookup,id))end
        if mapped and mapped>0 then
            local ids={[mapped]=true}
            slot.effect={unit="player",filter="HELPFUL",ids=ids,
                alternate={unit="target",filter="HARMFUL|PLAYER",ids=ids}}
        end
    end
    slot.effectDirty=false
    slot.effectNeedsBind=not SameEffectBinding(slot.boundEffect,slot.effect)
end
-- All callers use the same deadlines, including full renderer refreshes.
-- Events only mark data dirty. An event burst can consume one refresh per lane.
function S.ResetMonitorRefresh(o)
    o.monitorDirty, o.monitorEarliest, o.monitorFallback = {}, {}, {}
end
function S.InvalidateMonitor(o, key, urgent)
    o.monitorDirty[key] = true
    if urgent then o.monitorEarliest[key] = nil end
end
function S.MonitorRefreshDue(o, key, now, fallback)
    if now < (o.monitorEarliest[key] or 0) then return false end
    if not o.monitorDirty[key] and now < (o.monitorFallback[key] or 0) then return false end
    o.monitorDirty[key] = nil
    o.monitorEarliest[key] = now + .05
    o.monitorFallback[key] = now + fallback
    return true
end
-- Only use this for MangUI-owned gates. Forward protected visibility to
-- the client and invalidate the last plain alpha whenever that happens.
local function SetGateAlpha(gate,alpha,present)
    if gate.IsForbidden and gate:IsForbidden() then return end
    if type(present)=="boolean" then
        if Readable(present) then
            alpha=present and 0 or 1
        elseif gate.SetAlphaFromBoolean then
            gate.skillGateAlpha=nil
            gate:SetAlphaFromBoolean(present,0,1)
            return
        end
    end
    if gate.skillGateAlpha~=alpha then
        gate:SetAlpha(alpha)
        gate.skillGateAlpha=alpha
    end
end

function S.Configure(view,o)
    o.skillIcons=o.skillIcons or {};o.nativeTargetGeneration=nil;o.targetDebuffRestricted=nil
    S.ResetMonitorRefresh(o)
    o.skillKinds={}
    local group=view.byID[o.spec.parent]
    o.skillEditorPreview=view.preview and view.previewScope==o.spec.parent
    local draft=o.skillEditorPreview and M.editor and M.editor.skillEntry
    o.entries=S.Entries(group,draft);o.usesNativeAuras=not view.preview and NativeAurasAvailable()
    for i,entry in ipairs(o.entries)do
        local first,ids=M.CustomMonitor.TargetDebuffs(entry)
        local wrath=not view.preview and M.Compat.interface==16001 and entry.type=="blizzard" and tonumber(entry.value)==unsealedWrathID
        if not view.preview and (first or wrath)then
            local runtimeEntry=M.Copy(entry)
            runtimeEntry.type=wrath and "buff" or "debuff"
            runtimeEntry.value=tostring(wrath and unsealedWrathID or first)
            if not wrath then runtimeEntry.onlyMine=false end
            local _,_,fallbackIcon=M.PetBuffs.SpellInfo(entry.value)
            runtimeEntry.nativeAuraIcon=fallbackIcon
            runtimeEntry.selectedSpellID=nil
            runtimeEntry.nativeAuraIDs=wrath and sealEchoIDs or ids
            entry=runtimeEntry
            o.entries[i]=entry
        end
        o.skillKinds[entry.type]=true
        local slot=Icon(view,o,i);Resolve(slot,entry);slot.duration=nil;slot.expires=nil;slot.active=false;slot.stacks=nil
        slot.auraStackRestricted=nil;slot.auraPresenceKnown=nil
        slot.directDebuffSound,slot.directDebuffEnd=nil,nil
        if slot.debuffCast and slot.debuffCast.entry~=entry then slot.debuffCast=nil end
        if slot.debuffFinish and slot.debuffFinish.entry~=entry then slot.debuffFinish=nil end
        SetGateAlpha(slot.baseIconFrame,1)
        slot.texture:SetVertexColor(1,1,1)
        slot.appliedSpellR,slot.appliedSpellG,slot.appliedSpellB=1,1,1
        slot:SetScale(S.IconSize(group)/40)
        slot.rowX=nil;slot.rowVisible=nil;slot.idleSpellVisual=nil;slot.sweepStart=nil;slot.maxCharges=nil;slot.auraDuration=nil;slot.item=nil
        slot.showCooldownSwipe=group.skillCooldownSwipe~=false
        slot.cooldown:SetDrawSwipe(slot.showCooldownSwipe)
        slot.effectSwipe:SetDrawSwipe(slot.showCooldownSwipe);ClearCooldown(slot.effectSwipe);slot.effectSwipe.monitorStart=nil
        if slot.effectNativeSwipe then Safe(slot.effectNativeSwipe.SetDrawSwipe,slot.effectNativeSwipe,slot.showCooldownSwipe)end
        slot.cooldownDesaturates=nil;slot.spellR,slot.spellG,slot.spellB=1,1,1
        ClearCooldown(slot.gcd);SetGateAlpha(slot.gcd,1)
        slot.gcdStart=nil;slot.gcd.monitorStart=nil;slot.cooldown.monitorStart=nil
        ResolveEffect(slot,view.preview)
        if not view.preview and (slot.effect or slot.effectNative) and not InCombatLockdown()then
            BindEffect(slot);slot.effectNeedsBind=false
        end
        AnchorSkillTimer(slot,slot)
        SetGateAlpha(slot.timerGate,1);M.CustomMonitor.SetVisual(slot.cooldown,"SetAlpha",1)
        if slot.effectNative then SetGateAlpha(slot.effectNative,0)end
        slot.itemCooldownEnd=nil;SetGateAlpha(slot.countGate,1)
        CountFont(slot.count);M.CustomMonitor.SetText(slot.count,"")
        slot.resettingSoundTimer=true
        M.CustomMonitor.SetText(slot.text,"");ClearCooldown(slot.cooldown);M.CustomMonitor.SetVisual(slot.texture,"SetDesaturated",false)
        slot.resettingSoundTimer=nil
        Font(slot.text)
        Shortcut(slot,group)
        if slot.nativeTime then Font(slot.nativeTime)end
        for _,frame in ipairs(slot.nativeFrames or {})do Font(frame.monitorTime);CountFont(frame.monitorCount)end
        if o.usesNativeAuras then BindAura(slot,view.byID[o.spec.parent].enabled~=false)end
    end
    for i=#o.entries+1,#o.skillIcons do
        local slot=o.skillIcons[i];slot:Hide();slot.entry=nil
        if slot.nativeAuras then slot.nativeAuras:SetEnabled(false)end
        if slot.effectNative and not InCombatLockdown()then slot.effectNative:SetEnabled(false)end
    end
    if not view.preview then S.PressFeedback.Reindex(o)end
    M.CustomMonitor.Sync(view,o,o.skillIcons,S.Paint)
end
local function Remaining(slot,seconds)
    seconds=Number(seconds)
    M.CustomMonitor.SetText(slot.text,seconds and M.CooldownMonitor.RemainingText(seconds,slot) or "")
end
local function SpellCharges(key)
    if C_Spell and C_Spell.GetSpellCharges then
        local info=Safe(C_Spell.GetSpellCharges,key)
        if info then return info.currentCharges,info.maxCharges,info.cooldownStartTime,info.cooldownDuration,info.chargeModRate end
    else return Safe(GetSpellCharges,key)end
end
local function SpellCooldown(key)
    if C_Spell and C_Spell.GetSpellCooldown then
        local info=Safe(C_Spell.GetSpellCooldown,key)
        if info then return info.startTime,info.duration,info.isEnabled,info.modRate,info.isOnGCD end
    else return Safe(GetSpellCooldown,key)end
end
local function CachedSpellCooldown(cache,key)
    local values=cache[key]
    if not values then values={SpellCooldown(key)};cache[key]=values end
    return values[1],values[2],values[3],values[4],values[5]
end
local function GlobalCooldown(start,duration,cache)
    local gs,gd=CachedSpellCooldown(cache,M.Compat.interface==16001 and 29515 or 61304)
    return Number(gs) and Number(gd) and math.abs(gs-start)<.001 and math.abs(gd-duration)<.001
end
local function SpellIconID(slot)
    local id=slot.spellID
    if slot.effectSpell then return slot.effectSpell end
    if not id then return end
    local override=Number(Safe(C_Spell and C_Spell.GetOverrideSpell or FindSpellOverrideByID,id))
    return override and override>0 and override or id
end
local function Cooldown(entry,slot,cache)
    local key=SpellIconID(slot) or entry.value
    local charges,maximum,chargeStart,chargeDuration,chargeRate=SpellCharges(key)
    slot.maxCharges=Number(maximum)
    slot.cooldownDesaturates=not (slot.maxCharges and slot.maxCharges>1 and Number(charges) and charges>0)
    if C_Spell and C_Spell.GetSpellCooldownDuration then
        local duration=Safe(C_Spell.GetSpellChargeDuration,key) or Safe(C_Spell.GetSpellCooldownDuration,key,true)
        if duration and slot.cooldown.SetCooldownFromDurationObject then
            slot.duration=duration;slot.expires=nil;M.CustomMonitor.SetText(slot.text,"")
            slot.cooldown:SetCooldownFromDurationObject(duration,true);return
        end
    end
    if slot.duration then ClearCooldown(slot.cooldown);slot.cooldown.monitorStart=nil end
    slot.duration=nil;slot.sweepStart=nil
    local start,duration,enabled,rate,onGCD=CachedSpellCooldown(cache,key)
    local recharging=Number(charges) and Number(maximum) and charges<maximum and Number(chargeStart) and Number(chargeDuration)
    if recharging then
        start,duration,rate=chargeStart,chargeDuration,chargeRate
    elseif Readable(onGCD) and onGCD==true then
        slot.active=false;slot.expires=nil;return
    end
    start,duration,rate=Number(start),Number(duration),Number(rate) or 1
    local disabled=Readable(enabled) and (enabled==false or enabled==0)
    if start and duration and rate>0 and not disabled then
        slot.expires=duration>0 and not GlobalCooldown(start,duration,cache) and start+duration/rate or nil
    else slot.expires=nil end
    slot.active=slot.expires~=nil and slot.expires>GetTime()
    if slot.active then slot.sweepStart,slot.sweepDuration,slot.sweepRate=start,duration,rate end
end
local activationEvents={}
local function HasSpellActivation(id)
    local query=C_SpellActivationOverlay and C_SpellActivationOverlay.IsSpellOverlayed or IsSpellOverlayed
    local active=Safe(query,id)
    if Readable(active) and type(active)=="boolean" then return active end
    return activationEvents[id]==true
end
local legacyActionSlots
local function SpellActionSlots(id)
    local find=C_ActionBar and C_ActionBar.FindSpellActionButtons
    if find then
        local slots=Safe(find,id)
        if Readable(slots) and type(slots)=="table" and (not canaccesstable or canaccesstable(slots)) then return slots end
        return
    end
    if not legacyActionSlots then
        legacyActionSlots={}
        for slot=1,180 do
            local kind,spellID=Safe(GetActionInfo,slot)
            if Readable(kind) and kind=="spell" and Number(spellID) then
                local slots=legacyActionSlots[spellID] or {}
                slots[#slots+1]=slot;legacyActionSlots[spellID]=slots
            end
        end
    end
    return legacyActionSlots[id]
end
do
local bindings,bindingRevision
local multiBarSlots={61,49,25,37,145,157,169}
local macroCommands={cast=true,castsequence=true,castrandom=true,use=true,userandom=true}
local function Text(value)
    return Readable(value) and type(value)=="string" and value~="" and value or nil
end
local function BindingKey(command)
    local key=Text(Safe(GetBindingKey,command))
    if key then return Text(Safe(GetBindingText,key,"KEY_",true)) or key end
end
local function RegisterBinding(cache,id,key,rank)
    if id and (not cache[id] or rank<cache[id].rank) then cache[id]={key=key,rank=rank} end
end
local function RegisterSpell(cache,id,key,rank)
    if not id or id<=0 then return end
    RegisterBinding(cache,id,key,rank)
    RegisterBinding(cache,Text(Safe(M.PetBuffs.SpellInfo,id)),key,rank)
    local override=Number(Safe(C_Spell and C_Spell.GetOverrideSpell or FindSpellOverrideByID,id))
    local base=Number(Safe(C_Spell and C_Spell.GetBaseSpell,id))
    if override and override>0 then RegisterBinding(cache,override,key,rank) end
    if base and base>0 then RegisterBinding(cache,base,key,rank) end
end
local function ScanAction(cache,action,key,rank)
    local kind,id,subtype=Safe(GetActionInfo,action)
    kind=Text(kind)
    if kind=="spell" then
        RegisterSpell(cache,Number(id),key,rank)
    elseif kind=="macro" then
        rank=rank+100
        if Text(subtype)=="spell" then RegisterSpell(cache,Number(id),key,rank) end
        local name=Text(Safe(GetActionText,action))
        local index=name and Number(Safe(GetMacroIndexByName,name))
        if not index or index<=0 then return end
        local spell,_,spellID=Safe(GetMacroSpell,index)
        RegisterSpell(cache,Number(spell) or Number(spellID),key,rank)
        RegisterBinding(cache,Text(spell),key,rank)
        local body=Text(Safe(GetMacroBody,index))
        if not body then return end
        for line in body:gmatch("[^\r\n]+")do
            local command,targets=line:match("^%s*/(%a+)%s+(.+)$")
            if command and macroCommands[command:lower()] then
                for part in targets:gsub("%b[]",""):gmatch("[^;,]+")do
                    local target=part:match("^%s*(.-)%s*$"):gsub("^reset=%S+%s*",""):gsub("^!","")
                    if target~="" and not tonumber(target) and not target:find("[%[%]]") then
                        local id=tonumber(target:match("^spell:(%d+)$"))
                            or Number(Safe(C_Spell and C_Spell.GetSpellIDForSpellIdentifier,target))
                        RegisterSpell(cache,id,key,rank)
                        RegisterBinding(cache,target,key,rank)
                    end
                end
            end
        end
    end
end
local function ActionBindings()
    -- Build from binding commands and slot data, regardless of which action
    -- bar frames are visible. Preserve this snapshot while combat restricts reads.
    if InCombatLockdown() then return bindings end
    if bindings and bindingRevision==S.bindingRevision then return bindings end
    local cache={}
    local page=Number(Safe(GetActionBarPage)) or 1
    for i=1,12 do
        local key=BindingKey("ACTIONBUTTON"..i)
        if key then
            ScanAction(cache,i,key,1)
            for bonus=7,11 do ScanAction(cache,i+(bonus-1)*12,key,bonus+4) end
            if page>=2 and page<=6 and not _G.EABBar_MainBar then ScanAction(cache,i+(page-1)*12,key,16) end
        end
        for bar,firstSlot in ipairs(multiBarSlots)do
            local key=BindingKey("MULTIACTIONBAR"..bar.."BUTTON"..i)
            if key then ScanAction(cache,firstSlot+i-1,key,bar+1) end
        end
        for bar=9,10 do
            local key=BindingKey("EUI_BAR"..bar.."_BUTTON"..i)
            if key then
                local action=(bar==9 and 12 or 108)+i
                local button=_G["EABButton"..action]
                local current=button and Number(Safe(button.GetAttribute,button,"action"))
                ScanAction(cache,current and current>0 and current or action,key,bar)
            end
        end
    end
    for i=1,180 do
        local name="BT4Button"..i
        local button=_G[name]
        local key=button and (BindingKey("CLICK "..name..":Keybind")
            or Text(Safe(button.GetHotkey,button)) or BindingKey("CLICK "..name..":LeftButton"))
        if key then
            local rank=M.Compat.Bool(Safe(button.IsVisible,button)) and 0 or 20
            local homeType,home=Safe(button.GetAction,button,0)
            home=Text(homeType)=="action" and Number(home) or nil
            local currentType,current=Safe(button.GetAction,button)
            local action=(Text(currentType)=="action" and Number(current))
                or Number(button.action) or Number(Safe(button.GetAttribute,button,"action"))
                or Number(Safe(ActionButton_GetPagedID,button))
            if home then ScanAction(cache,home,key,rank) end
            if action and action~=home then ScanAction(cache,action,key,rank) end
        end
    end
    bindings,bindingRevision=cache,S.bindingRevision
    return bindings
end
Shortcut=function(slot,group)
    slot.bindingRevision=S.bindingRevision
    slot.shortcutEffectSpell=slot.effectSpell
    local binding
    if group.skillShowShortcut~=false then
        local cache=ActionBindings()
        if cache then binding=cache[slot.spellID] or cache[slot.effectSpell] or (not slot.selectedFamily and cache[slot.spellName]) end
    end
    slot.shortcut:SetFont(M:EffectiveFontPath(M.MYRIAD),countdownFontSize,"OUTLINE")
    slot.shortcut:SetTextColor(1,1,1,.7)
    slot.shortcut:SetText(binding and binding.key:gsub("|","||") or "")
    slot.shortcut:SetShown(binding~=nil)
    if slot.nativeGlows and not InCombatLockdown() then
        for _,watch in ipairs(slot.nativeGlows)do
            if watch.shortcut then Safe(watch.shortcut.SetText,watch.shortcut,slot.shortcut:GetText())end
        end
    end
    if slot.effectNativeCompact and not InCombatLockdown() then
        for _,tracker in ipairs(slot.effectNativeTrackers)do
            if tracker.shortcut then Safe(tracker.shortcut.SetText,tracker.shortcut,slot.shortcut:GetText())end
        end
    end
end
end

local function IsSpellActionUsable(id)
    local slots=SpellActionSlots(id)
    local query=C_ActionBar and C_ActionBar.IsUsableAction or IsUsableAction
    local restricted
    for _,slot in ipairs(slots or {})do
        if Number(slot) then
            local usable=Safe(query,slot)
            if Readable(usable) then
                if usable==true or usable==1 then return true end
            elseif type(usable)=="boolean" then
                restricted=usable
            end
        end
    end
    return false,restricted
end
local function SetSwipe(timer,start,duration,rate)
    if timer.monitorStart==start and timer.monitorDuration==duration and timer.monitorRate==rate then return end
    timer.monitorStart,timer.monitorDuration,timer.monitorRate=start,duration,rate
    if start and duration and duration>0 then timer:SetCooldown(start,duration,rate or 1)
    else ClearCooldown(timer)end
end

function S.UpdateSkillSwipe(slot,group,now,effectVisible)
    local entry=slot.entry
    if not slot.duration then
        local start,duration,rate=slot.sweepStart,slot.sweepDuration,slot.sweepRate
        if slot.expires and slot.expires>now and slot.auraDuration and slot.auraDuration>0 then
            duration,rate=slot.auraDuration,1
            start=slot.expires-duration
        end
        if group.skillCooldownSwipe==false or entry.type=="custom" then start,duration,rate=nil,nil,nil end
        SetSwipe(slot.cooldown,start,duration,rate)
    end
    local expires=effectVisible and slot.effectExpires
    local duration=expires and Number(slot.effectAura.duration)
    if group.skillCooldownSwipe~=false and duration and duration>0 then
        SetSwipe(slot.effectSwipe,expires-duration,duration,1)
    else SetSwipe(slot.effectSwipe)end
    if group.skillShowGCD~=false and slot.gcdStart and not effectVisible then
        SetSwipe(slot.gcd,slot.gcdStart,slot.gcdDuration,slot.gcdRate)
    else SetSwipe(slot.gcd)end
end

local function ReadGCD(slot,cache)
    slot.gcdStart,slot.gcdDuration,slot.gcdRate=nil,nil,nil
    local key=slot.spellID
    if not key or slot.entry.type=="equipment" or slot.entry.type=="custom" then return end
    local start,duration,_,rate,onGCD=CachedSpellCooldown(cache,key)
    start,duration,rate=Number(start),Number(duration),Number(rate)
    if Readable(onGCD) and onGCD==true then
        local gs,gd,_,gr=CachedSpellCooldown(cache,M.Compat.interface==16001 and 29515 or 61304)
        if Number(gs) and Number(gd) then start,duration,rate=gs,gd,Number(gr)end
    elseif not (start and duration and GlobalCooldown(start,duration,cache))then return end
    if start and start>0 and duration and duration>0 then
        slot.gcdStart,slot.gcdDuration,slot.gcdRate=start,duration,rate
    end
end

local function NeedsAuraScan(o,slot)
    if slot.selfCastAuraDuration then return true end
    if slot.entry.soundEnabled or slot.entry.onlyWhenTriggered then return true end
    if slot.auraMatchName then return true end
    if not o.usesNativeAuras or not slot.nativeSpellID then return true end
    return M.Compat.interface==16001 and not slot.nativeBackdrop
end
local emptyAuraSlots={}
local function ApplySkillAura(slot,aura,kind)
    slot.active=true
    local stacks,expires=Number(aura.applications),Number(aura.expirationTime)
    if stacks and (not slot.stacks or stacks>slot.stacks)then slot.stacks=stacks end
    if not Readable(aura.applications)then slot.auraStackRestricted=true end
    if slot.selfCastAuraDuration then slot.selfCastAuraInstance=Number(aura.auraInstanceID) or slot.selfCastAuraInstance end
    if expires and expires>0 and (not slot.expires or expires>slot.expires)then
        slot.expires=expires;slot.auraDuration=Number(aura.duration)
        if kind=="debuff" and slot.auraDuration and slot.auraDuration>0 then
            slot.debuffObservedDuration=slot.auraDuration
        end
    end
    local icon=aura.icon
    if Readable(icon) and icon then M.CustomMonitor.SetVisual(slot.texture,"SetTexture",M:TextureFile(icon))end
end
local function ReadPlayerSkillAura(slot,kind)
    local query=C_UnitAuras and C_UnitAuras.GetPlayerAuraBySpellID
    if not query or not slot.spellID then return end
    for id in pairs(slot.boundAuraIDs or slot.selectedFamily or {[slot.spellID]=true})do
        local aura=Safe(query,id)
        if Readable(aura) and type(aura)=="table" and (not canaccesstable or canaccesstable(aura)) then
            local harmful=kind=="playerDebuff"
            local matches=harmful and aura.isHarmful
            if not harmful then matches=aura.isHelpful end
            -- Death Wish has both a benefit and a drawback. Track the exact
            -- self effect in either of the player's aura categories.
            local selfEffect=slot.selfCastAuraDuration and id==slot.spellID
            if (selfEffect or (Readable(matches) and matches==true))
                and (selfEffect or slot.entry.onlyMine==false or AuraSourceIsPlayer(aura)) then
                ApplySkillAura(slot,aura,kind)
                return true
            end
        end
    end
end
local function ApplySelfCastAura(slot,now)
    local finish=slot.selfCastAuraEnd
    if not finish then return end
    if finish<=now or M.Compat.Bool(Safe(UnitIsDeadOrGhost,"player")) then
        slot.selfCastAuraEnd,slot.selfCastAuraInstance=nil,nil
        return
    end
    slot.active,slot.expires,slot.auraDuration=true,finish,slot.selfCastAuraDuration
end
local function ScanAuras(o,kind)
    local auraType=auraTypes[kind]
    local byID, byName, triggerSlots = {}, {}, {}
    for _,slot in ipairs(o.skillIcons)do
        local entry=slot.entry
        if entry and entry.type==kind then
            slot.active=false;slot.expires=nil;slot.stacks=nil;slot.auraDuration=nil;slot.auraStackRestricted=nil
            slot.auraPresenceKnown=nil
            if entry.onlyWhenTriggered then triggerSlots[#triggerSlots+1]=slot end
            if NeedsAuraScan(o,slot) then
                local index,key=byName,slot.auraMatchName
                if slot.selectedFamily then
                    for id in pairs(slot.selectedFamily)do
                        byID[id]=byID[id] or {}
                        byID[id][#byID[id]+1]=slot
                    end
                else
                    if not key then index,key=byID,slot.spellID or tonumber(entry.value) end
                    if key then
                        index[key]=index[key] or {}
                        index[key][#index[key]+1]=slot
                    end
                end
            end
        end
    end
    if not next(byID) and not next(byName) then return end
    local secrecy=Safe(C_Secrets and C_Secrets.ShouldAurasBeSecret,auraType.unit)
    local restricted=not Readable(secrecy) or secrecy==true
    if kind=="debuff" then o.targetDebuffRestricted=restricted end
    if restricted and (o.usesNativeAuras or M.Compat.interface==16001) then
        if auraType.unit=="player" and M.Compat.interface==16001 then
            local now=GetTime()
            for _,slot in ipairs(o.skillIcons)do
                if slot.entry and slot.entry.type==kind then
                    if not ReadPlayerSkillAura(slot,kind) then ApplySelfCastAura(slot,now)end
                    if slot.active then slot.auraPresenceKnown=true end
                end
            end
        end
        return
    end
    local filter=AuraFilter(auraType,false)
    local snapshot=M.Compat.AuraSnapshot(auraType.unit,filter)
    if kind=="debuff" and snapshot.complete==false then o.targetDebuffRestricted=true end
    local identitiesReadable,castersReadable=snapshot.complete~=false,snapshot.complete~=false
    for _,aura in ipairs(snapshot)do
        local idReadable=Readable(aura.spellId) and Readable(aura.spellID)
        local nameReadable=Readable(aura.name)
        identitiesReadable=identitiesReadable and idReadable and nameReadable
        castersReadable=castersReadable and Readable(aura.sourceUnit)
        if kind=="debuff" and (not Readable(aura.spellId) or not Readable(aura.name) or not Readable(aura.sourceUnit))then
            o.targetDebuffRestricted=true
        end
        local id=Number(aura.spellId) or Number(aura.spellID)
        local named=Readable(aura.name) and byName[aura.name]
        local numbered=id and byID[id]
        if named or numbered then
            local own=AuraSourceIsPlayer(aura)
            for i=1,2 do
                local slots
                if i==1 then slots=named else slots=numbered end
                for _,slot in ipairs(slots or emptyAuraSlots) do
                    if slot.entry.onlyMine==false or own then
                        ApplySkillAura(slot,aura,kind)
                        if id and o.usesNativeAuras and not (slot.boundAuraIDs and slot.boundAuraIDs[id]) then
                            slot.observedAuraIDs=slot.observedAuraIDs or {}
                            slot.observedAuraIDs[id]=true;slot.nativeAuraDirty=true
                        end
                        local icon=Readable(aura.icon) and aura.icon
                        if id and not slot.spellID and Readable(aura.name) and aura.name==slot.auraMatchName
                            and M.RaidBuffMonitor and M.RaidBuffMonitor.RememberBuffAura then
                            M.RaidBuffMonitor.RememberBuffAura(aura)
                            slot.needsInfo=true;slot.nextInfo=0
                        end
                        if slot.masqueGroup=="receivedBuffs" and id then
                            local observed=slot.receivedAura
                            if not observed or observed.id~=id or (icon and observed.icon~=icon)then
                                slot.receivedAura={value=slot.entry.value,id=id,icon=icon or (observed and observed.icon)}
                                M.RaidBuffMonitor.RememberBuffAura(aura)
                                slot.needsInfo=true;slot.nextInfo=0
                            end
                        end
                    end
                end
            end
        end
    end
    if auraType.unit=="player" and M.Compat.interface==16001 then
        local now=GetTime()
        for _,slot in ipairs(o.skillIcons)do
            if slot.entry and slot.entry.type==kind and not slot.active then
                local incomplete=not identitiesReadable or (slot.entry.onlyMine~=false and not castersReadable)
                if incomplete or slot.selfCastAuraDuration then
                    local known=ReadPlayerSkillAura(slot,kind)
                    if not known and slot.selfCastAuraDuration then
                        local spellRestricted=Safe(C_Secrets and C_Secrets.ShouldSpellAuraBeSecret,slot.spellID)
                        if incomplete or not Readable(spellRestricted) or spellRestricted==true then ApplySelfCastAura(slot,now)end
                    end
                end
            end
        end
    end
    for _,slot in ipairs(triggerSlots)do
        slot.auraPresenceKnown=slot.active or (identitiesReadable and (slot.entry.onlyMine==false or castersReadable))
    end
end
local function FindEffectAura(effect,now)
    if effect.unit=="player" and C_UnitAuras and C_UnitAuras.GetPlayerAuraBySpellID then
        for id in pairs(effect.ids)do
            local aura=Safe(C_UnitAuras.GetPlayerAuraBySpellID,id)
            if Readable(aura) and type(aura)=="table" and (not canaccesstable or canaccesstable(aura))then
                local expires=Number(aura.expirationTime)
                if expires and (expires==0 or expires>now)
                    and (effect.onlyMine~=true or AuraSourceIsPlayer(aura)) then return aura end
            end
        end
    end
    local restricted=Safe(C_Secrets and C_Secrets.ShouldAurasBeSecret,effect.unit)
    if not Readable(restricted) or restricted then return end
    local best,latest=nil,0
    for _,aura in ipairs(M.Compat.AuraSnapshot(effect.unit,effect.filter))do
        local id=Number(aura.spellId) or Number(aura.spellID)
        local sameName=effect.name and Readable(aura.name) and effect.name==aura.name
        if (id and effect.ids[id]) or sameName then
            local requireMine=effect.onlyMine==true or (effect.onlyMine==nil and effect.unit=="target")
            local own=not requireMine or AuraSourceIsPlayer(aura)
            local expires=Number(aura.expirationTime)
            if own and expires and ((expires==0 and not best) or (expires>now and expires>latest)) then
                best,latest=aura,expires
            end
        end
    end
    return best
end

local cooldownAuraOrder={"debuff","targetBuff","buff","playerDebuff"}
local function CooldownAuraCandidates(snapshots,kind,name)
    local snapshot=snapshots[kind]
    if not snapshot then
        local category=auraTypes[kind]
        local list=M.Compat.AuraSnapshot(category.unit,AuraFilter(category,true))
        snapshots[kind]={list=list}
        return list
    end
    if not name then return snapshot.list end
    if not snapshot.byName then
        local byName={}
        for _,aura in ipairs(snapshot.list)do
            local auraName=aura.name
            if Readable(auraName) and type(auraName)=="string" then
                local matches=byName[auraName]
                if not matches then matches={};byName[auraName]=matches end
                matches[#matches+1]=aura
            end
        end
        snapshot.byName=byName
    end
    return snapshot.byName[name]
end
local function FindCooldownAura(slot,now,snapshots)
    local name=slot.auraBeforeCooldownName
    local api=C_UnitAuras
    local function TargetExpiration(aura)
        local source=aura.sourceUnit
        if Readable(source) and source~=nil and not AuraSourceIsPlayer(aura)then return end
        -- This query and snapshot both use the client's HARMFUL|PLAYER filter.
        local instance=Number(aura.auraInstanceID)
        local id=Number(aura.spellId) or Number(aura.spellID)
        if id and id>0 and slot.effect and not slot.effect.ids[id]then
            slot.cooldownDebuffIDs[id]=true
            local effect=M.Copy(slot.effect)
            effect.ids[id]=true
            slot.effect,slot.effectNeedsBind=effect,true
        end
        local expires=Number(aura.expirationTime)
        if expires or not instance then return expires end
        local duration=Safe(api and api.GetAuraDuration,"target",instance)
        local remaining=Number(Safe(function()return duration:GetRemainingDuration()end))
        if remaining and remaining>0 then
            return now+remaining,Number(Safe(function()return duration:GetTotalDuration()end))
        end
    end
    local direct=not slot.selectedFamily and Safe(api and api.GetAuraDataBySpellName,"target",name,"HARMFUL|PLAYER")
    if not Readable(direct) or type(direct)~="table"
        or (canaccesstable and not canaccesstable(direct))then direct=nil end
    local lookupName
    if not slot.selectedFamily then lookupName=name end
    -- Prefer the current target when the same spell is active on both units.
    for _,kind in ipairs(cooldownAuraOrder)do
        local category=auraTypes[kind]
        local auras=CooldownAuraCandidates(snapshots,kind,lookupName)
        local best,latest,total
        local function Consider(aura)
            local auraName=aura.name
            if slot.selectedFamily then
                local id=Number(aura.spellId) or Number(aura.spellID)
                if not id or not slot.selectedFamily[id]then return end
            elseif not Readable(auraName) or auraName~=name then return end
            local expires,duration
            if kind=="debuff" then
                expires,duration=TargetExpiration(aura)
            elseif AuraSourceIsPlayer(aura)then
                expires=Number(aura.expirationTime)
            end
            if expires and expires>now and (not latest or expires>latest)then
                best,latest,total=aura,expires,duration
            end
        end
        if kind=="debuff" and direct then Consider(direct)end
        if auras then
            for _,aura in ipairs(auras)do Consider(aura)end
        end
        if best and Number(best.expirationTime)==nil then
            best={expirationTime=latest,duration=total or best.duration,icon=best.icon,
                applications=best.applications,auraInstanceID=best.auraInstanceID}
        end
        if best then return best,category.unit end
    end
end

local function BlizzardHUDIcons()
    local byID,bySpell={},{}
    for _,name in ipairs({"EssentialCooldownViewer","UtilityCooldownViewer","BuffIconCooldownViewer"})do
        local viewer=_G[name]
        if viewer and M.Compat.Bool(Safe(viewer.IsVisible,viewer))then
            for _,frame in ipairs({viewer:GetChildren()})do
                if Readable(frame) and not M.Compat.Bool(Safe(frame.IsForbidden,frame))then
                    local id=Number(Safe(frame.GetCooldownID,frame))
                    local spell=Number(Safe(frame.GetBaseSpellID,frame))
                    if id then byID[id]=frame end
                    if spell and not bySpell[spell]then bySpell[spell]=frame end
                end
            end
        end
    end
    return byID,bySpell
end

function S.BlizzardSpellInRange(spell,base)
    local _,frames=BlizzardHUDIcons()
    local frame=frames and (frames[spell] or frames[base])
    if not frame then return end
    local check=Number(frame.rangeCheckSpellID)
    if not check or (check~=spell and check~=base) then return end
    local within=Safe(C_Spell and C_Spell.IsSpellInRange,check)
    if Readable(within) and type(within)=="boolean" then return within end
    local outside=frame.spellOutOfRange
    if Readable(outside) and outside==true then return false end
end

local function CountdownEnd(timer)
    if not timer then return end
    local start,duration=Safe(timer.GetCooldownTimes,timer)
    start,duration=Number(start),Number(duration)
    if start and duration then return duration>0 and (start+duration)/1000 or 0 end
end

local function ReadBlizzardPresentation(slot,frame)
    slot.blizzardTimer,slot.blizzardDesaturated,slot.blizzardAuraActive=nil,nil,nil
    slot.blizzardEnd=nil
    local usesAura=frame and frame.cooldownUseAuraDisplayTime
    local ownTracked=slot.entry.blizzardCategory=="TrackedBuff" and slot.entry.onlyMine~=false
    -- The unfiltered CDM label cannot verify the caster. Use our filtered
    -- native aura container for these timers, including during combat.
    if ownTracked and (not Readable(usesAura) or usesAura~=false) then return end
    slot.blizzardAuraActive=Readable(usesAura) and usesAura==true
    local texture=frame and Safe(frame.GetIconTexture,frame)
    if Readable(texture) and texture then
        local desaturated=Safe(texture.IsDesaturated,texture)
        if Readable(desaturated) and type(desaturated)=="boolean" then slot.blizzardDesaturated=desaturated end
    end
    local timer=frame and Safe(frame.GetCooldownFrame,frame)
    if not Readable(timer) or not timer then return end
    if slot.entry.soundEnabled or slot.entry.onlyWhenTriggered then
        local actual=Safe(function()return frame.isOnActualCooldown end)
        if slot.blizzardAuraActive or (Readable(actual) and actual==true) then
            slot.blizzardEnd=CountdownEnd(timer)
        end
    end
    local label=Safe(timer.GetCountdownFontString,timer)
    if Readable(label) and label and M.Compat.Bool(Safe(label.IsVisible,label))then
        local text=Safe(label.GetText,label)
        if Readable(text) and type(text)=="string" and text~="" then
            local plain=text:gsub("|c%x%x%x%x%x%x%x%x",""):gsub("|r","")
            local minutes,seconds=plain:match("^(%d+):(%d%d)$")
            local minuteValue=plain:match("^(%d+%.?%d*)%s*[mM]$")
            local remaining=minutes and (tonumber(minutes)*60+tonumber(seconds))
                or (minuteValue and tonumber(minuteValue)*60) or tonumber(plain)
            if minuteValue and remaining==60 then
                slot.blizzardTimer="1"..M.CooldownMonitor.MinuteSuffix()
                return
            end
            slot.blizzardTimer=remaining and S.FormatCountdown(remaining) or text
        end
    end
end

local function UpdateSpellColor(slot,group)
    local spell=SpellIconID(slot)
    local usable,noPower=Safe(C_Spell and C_Spell.IsSpellUsable or IsUsableSpell,spell)
    if slot.entry.type=="usable" then
        local ready=Readable(usable) and (usable==true or usable==1)
        if spell and not ready and not (Readable(noPower) and (noPower==true or noPower==1)) then
            local actionReady,restricted=IsSpellActionUsable(spell)
            if actionReady then usable=true
            elseif type(usable)=="nil" then usable=restricted end
        end
        slot.spellUsable=usable
    end
    local r,g,b=1,1,1
    local outOfRange=false
    if spell and group.skillRangeRed==true and M.Compat.Bool(Safe(UnitExists,"target")) then
        local base=Number(Safe(C_Spell and C_Spell.GetBaseSpell,slot.spellID))
        local rangeSpell=base and base>0 and base or slot.spellID or spell
        local checks=C_Spell and C_Spell.SpellHasRange
        local hasRange=not checks or Safe(checks,rangeSpell)
        if Readable(hasRange) and (hasRange==true or hasRange==1) then
            local within=Safe(C_Spell and C_Spell.IsSpellInRange or IsSpellInRange,rangeSpell,"target")
            outOfRange=Readable(within) and (within==false or within==0)
        end
    end
    if outOfRange then r,g,b=.64,.15,.15
    elseif Readable(usable) and (usable==false or usable==0)then
        if Readable(noPower) and (noPower==true or noPower==1)then r,g,b=.5,.5,1
        elseif Readable(noPower) then r,g,b=.4,.4,.4 end
    end
    slot.spellR,slot.spellG,slot.spellB=r,g,b
end
local function PaintSpellColor(slot,reversed,faded,triggered)
    local r,g,b=slot.spellR,slot.spellG,slot.spellB
    if (triggered and not (r==.64 and g==.15 and b==.15))
        or (reversed and slot.entry.type=="blizzard" and (faded==true or (faded==nil and b>r))) then
        -- Vertex tint is applied after desaturation. Use neutral RGB so the
        -- reversed CDM icon stays gray even when the spell lacks resources.
        r,g,b=1,1,1
    end
    if slot.appliedSpellR~=r or slot.appliedSpellG~=g or slot.appliedSpellB~=b then
        slot.texture:SetVertexColor(r,g,b)
        slot.appliedSpellR,slot.appliedSpellG,slot.appliedSpellB=r,g,b
    end
end

local function PaintEffect(slot,now,reversed)
    local effect,aura=slot.effect,slot.effectAura
    local expires=aura and Number(aura.expirationTime)
    local timed=expires and expires>now
    local active=expires and (expires==0 or timed)
    slot.effectExpires=timed and expires or nil
    slot.effectStackCount=nil
    if TracksStacks(slot.entry) or (active and slot.entry.type=="blizzard") then
        local stacks
        if active then stacks=aura.applications end
        slot.effectStackCount=stacks
        if Readable(stacks)then CountText(slot.count,stacks)
        else
            local id=Number(aura.auraInstanceID)
            local display=id and Safe(C_UnitAuras and C_UnitAuras.GetAuraApplicationDisplayCount,
                slot.effectAuraUnit or effect.unit,id,2)
            M.CustomMonitor.SetText(slot.count,type(display)=="nil" and "" or display)
        end
    end

    local native=slot.effectNative
    local useNative=effect and native and slot.boundEffect and not active and not slot.effectNeedsBind
    if native then SetGateAlpha(native,useNative and 1 or 0)end
    -- Forever reports some visible aura children as inaccessible to Lua.
    -- Let the native group's width move both cooldown labels away on a match.
    AnchorSkillTimer(slot,useNative and slot.effectTimerAnchor or slot)
    local present
    if useNative and slot.timerGateAnchor==slot and slot.effectPresence then
        present=Safe(slot.effectPresence.IsVisible,slot.effectPresence)
    end
    local preferAura=slot.auraBeforeCooldownName~=nil or slot.entry.type=="blizzard"
    local nativeTimed=preferAura and useNative and Readable(present) and present==true
    local protectedTimer=preferAura and useNative and type(present)=="boolean" and not Readable(present)
    local gatePresence
    if useNative and type(present)=="boolean" then gatePresence=present end
    SetGateAlpha(slot.countGate,1,gatePresence)
    SetGateAlpha(slot.timerGate,1,gatePresence)
    if native then
        local basePresence
        if reversed then basePresence=gatePresence end
        SetGateAlpha(slot.baseIconFrame,1,basePresence)
    end
    if slot.auraBeforeCooldownName or (useNative and effect.timedOnly and type(gatePresence)=="boolean") then
        local gcdPresence
        if useNative and effect.timedOnly then gcdPresence=gatePresence end
        SetGateAlpha(slot.gcd,(timed or nativeTimed) and 0 or 1,gcdPresence)
    end
    M.CustomMonitor.SetVisual(slot.cooldown,"SetAlpha",(timed or nativeTimed) and 0 or 1)
    if timed then
        Remaining(slot,expires-now)
    elseif nativeTimed then
        M.CustomMonitor.SetText(slot.text,"")
    elseif slot.blizzardTimer then
        M.CustomMonitor.SetText(slot.text,slot.blizzardTimer)
    end
    if active then
        if slot.entry.type~="usable" then M.CustomMonitor.SetVisual(slot.texture,"SetDesaturated",reversed)end
        return true,timed or slot.blizzardTimer~=nil
    end
    if nativeTimed then return false,true end
    if protectedTimer then return false,false,present end
    if slot.blizzardTimer then return false,true end
end

local stackCurves={}
local function PaintRestrictedStackGlow(slot,count,threshold,now)
    local alpha
    if threshold and not Readable(count) and type(count)=="number" and C_CurveUtil and C_CurveUtil.CreateCurve
        and Enum and Enum.LuaCurveType then
        local curve=stackCurves[threshold]
        if not curve then
            curve=C_CurveUtil.CreateCurve();curve:SetType(Enum.LuaCurveType.Step)
            curve:AddPoint(0,0);curve:AddPoint(threshold,1);stackCurves[threshold]=curve
        end
        alpha=Safe(curve.Evaluate,curve,count)
    end
    local shown=type(alpha)=="number"
    if shown and not slot.restrictedStackGlow then
        slot.restrictedStackGlow=M.CustomMonitor.CreateGlow(slot,slot.texture)
        slot.restrictedStackGlow:SetFrameLevel(slot:GetFrameLevel()+25)
    end
    if slot.restrictedStackGlow then
        if shown then M.CustomMonitor.SetVisual(slot.restrictedStackGlow,"SetAlpha",alpha)end
        PaintSkillGlow(slot.restrictedStackGlow,shown,slot.entry.maxStackGlowColor,now)
    end
end

local function PaintTriggerGlow(slot,shouldGlow,watchCooldown,now,color)
    local alpha=shouldGlow and 1 or 0
    if watchCooldown and not shouldGlow then
        if slot.duration then
            local remaining=Number(Safe(slot.duration.GetRemainingDuration,slot.duration))
            if remaining then
                shouldGlow=remaining>0;alpha=shouldGlow and 1 or 0
            else
                local curve=DisplayCurve(desaturationCurves,false,0,1)
                if curve and slot.duration.EvaluateRemainingDuration then
                    shouldGlow=true;alpha=slot.duration:EvaluateRemainingDuration(curve,0)
                end
            end
        elseif slot.active and slot.expires and slot.expires>now then
            shouldGlow=true;alpha=1
        end
    end
    if shouldGlow and not slot.customGlow then slot.customGlow=M.CustomMonitor.CreateGlow(slot,slot.texture)end
    if slot.customGlow then
        local level=slot:GetFrameLevel()+25
        if slot.customGlow:GetFrameLevel()~=level then slot.customGlow:SetFrameLevel(level)end
        M.CustomMonitor.SetVisual(slot.customGlow,"SetAlpha",alpha)
        PaintSkillGlow(slot.customGlow,shouldGlow,color,now)
    end
end

local function PlayDebuffStart(slot,now)
    -- The cast fallback and the aura path can report the same application.
    if now-(slot.lastDebuffStart or -1)<.6 then return end
    slot.lastDebuffStart=now
    M.PlayerOtherMonitor.Play(slot.entry)
end

local function UpdateSkillSound(slot,now,active,expires,nativeTimer)
    local entry=slot.entry
    if not entry.soundEnabled and not entry.onlyWhenTriggered then slot.skillSound=nil;return end
    local state=slot.skillSound
    if not state or state.entry~=entry then
        state={entry=entry,active=entry.type~="debuff" and active==true}
        slot.skillSound=state
    end
    local completed=state.completedTimer
    state.completedTimer=nil
    local oldEnd=state.expires
    if not state.ended and (completed or (oldEnd and oldEnd<=now)) then
        state.ended=true
        if entry.type~="debuff" then
            if entry.soundEnabled and entry.soundWhen=="finish" and now-(slot.lastSoundFinishAt or -1)>.25 then
                slot.lastSoundFinishAt=now
                M.PlayerOtherMonitor.Play(entry)
            end
        end
    end
    if active==nil then return end
    if active and not state.active then
        state.ended=nil
        if entry.soundEnabled and entry.soundWhen~="finish" then
            if entry.type=="debuff" then
                -- Selecting a unit with an existing debuff is not an application.
                if slot.debuffCast or now-(slot.targetSoundChangedAt or -1)>.18 then PlayDebuffStart(slot,now)end
            else M.PlayerOtherMonitor.Play(entry)end
        end
    end
    if expires and expires>now and (not oldEnd or expires>oldEnd+.25) then state.ended=nil end
    if active then
        -- A live aura may temporarily supply only visibility instead of its
        -- deadline. Keep its clock until it ends or is explicitly replaced.
        if expires then state.expires=expires
        elseif nativeTimer~=state.nativeTimer then state.expires=nil end
        state.nativeTimer=nativeTimer
    elseif not state.castUntil or now>=state.castUntil then
        state.expires,state.nativeTimer,state.ended=nil,nil,nil
    else return end
    state.active=active
end

local function RememberDebuffFinish(slot,expires)
    slot.debuffFinish={entry=slot.entry,at=expires}
end

local function FinishTargetDebuff(slot,now,removed)
    local timer=slot.debuffFinish
    if not timer then return end
    if timer.entry~=slot.entry then slot.debuffFinish=nil;return end
    if now>=timer.at-(removed and .10 or 0) then
        slot.debuffFinish=nil
        if slot.skillSound then slot.skillSound.ended=true end
        PlaySkillFinish(slot,now)
    elseif removed then
        slot.debuffFinish=nil
    end
end

local function DebuffFallbackDuration(slot,spellID)
    if slot.debuffObservedDuration then return slot.debuffObservedDuration end
    -- Rend's tooltip states the duration of the bleed for the cast rank.
    -- Other descriptions may contain durations unrelated to the target aura.
    local rend=Safe(M.PetBuffs.SpellInfo,772)
    if not Readable(rend) or not rend or rend~=slot.auraMatchName then return end
    local description=Safe(C_Spell and C_Spell.GetSpellDescription or GetSpellDescription,spellID)
    if not Readable(description) or type(description)~="string" then return end
    local seconds=tonumber(description:lower():match("over%s+(%d+%.?%d*)%s+sec")
        or description:match("(%d+%.?%d*)%s*秒内") or description:match("(%d+%.?%d*)%s*秒內")
        or description:match("持续%s*(%d+%.?%d*)%s*秒") or description:match("持續%s*(%d+%.?%d*)%s*秒"))
    if seconds and seconds>0 and seconds<=120 then return seconds end
end
local function AuraDurationEnd(duration,now)
    if not Readable(duration) or (type(duration)~="table" and type(duration)~="userdata") then return end
    local remaining=Number(Safe(function()return duration:GetRemainingDuration()end))
    if remaining and remaining>0 then return now+remaining end
end
local function OwnTargetDebuff(aura,instance)
    if AuraSourceIsPlayer(aura) then return true end
    if Readable(aura.sourceUnit) and aura.sourceUnit~=nil then return false end
    if not instance then return false end
    local filtered=Safe(C_UnitAuras and C_UnitAuras.IsAuraFilteredOutByInstanceID,"target",instance,"HARMFUL|PLAYER")
    return Readable(filtered) and filtered==false
end
local function ReadTargetDebuffForSound(slot,now)
    local api=C_UnitAuras
    if not api then return end
    local onlyMine=slot.entry.onlyMine~=false
    local function Match(aura,hasHarmfulFilter,hasPlayerFilter)
        if not Readable(aura) or type(aura)~="table"
            or (canaccesstable and not canaccesstable(aura))then return end
        local harmful=aura.isHarmful
        if not hasHarmfulFilter and (not Readable(harmful) or harmful~=true)then return end
        local instance=Number(aura.auraInstanceID)
        if onlyMine and not hasPlayerFilter and not OwnTargetDebuff(aura,instance)then return end
        local expires=Number(aura.expirationTime)
        if not expires and instance then expires=AuraDurationEnd(Safe(api.GetAuraDuration,"target",instance),now)end
        if expires and expires>0 and expires<=now then return end
        return true,expires and expires>0 and expires or nil
    end
    if slot.auraMatchName and api.GetAuraDataBySpellName then
        local aura=Safe(api.GetAuraDataBySpellName,"target",slot.auraMatchName,
            onlyMine and "HARMFUL|PLAYER" or "HARMFUL")
        local active,expires=Match(aura,true,onlyMine)
        if active then return active,expires end
    end
    if api.GetUnitAuraBySpellID then
        local active,expires=Match(Safe(api.GetUnitAuraBySpellID,"target",slot.spellID))
        if active then return active,expires end
        for id in pairs(slot.selectedFamily or slot.boundAuraIDs or {})do
            if id~=slot.spellID then
                active,expires=Match(Safe(api.GetUnitAuraBySpellID,"target",id))
                if active then return active,expires end
            end
        end
    end
end
local function NativeSoundTimer(marker,timer,now,auraFrame)
    local visible
    if marker then visible=Safe(marker.IsVisible,marker)end
    if Readable(visible) and visible==false then return false end
    local expires=CountdownEnd(timer)
    if not expires and auraFrame and not M.Compat.Bool(Safe(auraFrame.IsForbidden,auraFrame))then
        local duration=Safe(auraFrame.GetAuraDuration,auraFrame)
        expires=AuraDurationEnd(duration,now)
    end
    if expires and expires>now then return true,expires,timer end
    if type(visible)=="boolean" then
        if Readable(visible) then return true,nil,timer end
        return nil,nil,nil,visible
    end
    if expires then return false end
end
local function ProviderActivation(trackers,now)
    if not trackers then return end
    local unknown,presence
    for _,tracker in ipairs(trackers)do
        local active,expires,timer,opaque=NativeSoundTimer(tracker.marker,tracker.timer,now,tracker.auraFrame)
        if active then return active,expires,timer end
        if active==nil then
            unknown=true
            if type(opaque)=="boolean" then presence=opaque end
        end
    end
    if unknown then return nil,nil,nil,presence end
    return false
end

local function TargetDebuffSoundEvent(o,update)
    if not Readable(update) or type(update)~="table"
        or (canaccesstable and not canaccesstable(update))then return end
    local now=GetTime()
    local function Observe(slot,aura)
        if not Readable(aura) or type(aura)~="table"
            or (canaccesstable and not canaccesstable(aura))then return end
        local id=Number(aura.spellId) or Number(aura.spellID)
        if not (id and (id==slot.spellID or (slot.selectedFamily and slot.selectedFamily[id]) or (slot.boundAuraIDs and slot.boundAuraIDs[id])))
            and not (slot.auraMatchName and Readable(aura.name) and aura.name==slot.auraMatchName)then return end
        if not Readable(aura.isHarmful) or aura.isHarmful~=true then return end
        local instance=Number(aura.auraInstanceID)
        if not instance then return end
        if slot.entry.onlyMine~=false and not OwnTargetDebuff(aura,instance)then return end
        local expires=Number(aura.expirationTime)
        if not expires then
            local duration=Safe(C_UnitAuras and C_UnitAuras.GetAuraDuration,"target",instance)
            expires=AuraDurationEnd(duration,now)
        end
        if expires and expires>0 and expires<=now then return end
        local duration=Number(aura.duration)
        if duration and duration>0 then slot.debuffObservedDuration=duration end
        if expires and expires>0 and slot.entry.soundWhen=="finish" then RememberDebuffFinish(slot,expires)end
        local prior=slot.soundAura
        slot.soundAura={entry=slot.entry,id=instance,expires=expires and expires>0 and expires or nil}
        local refreshed=prior and prior.entry==slot.entry and
            (prior.id~=instance or (prior.expires and slot.soundAura.expires and slot.soundAura.expires>prior.expires+.25))
        if refreshed and slot.entry.soundWhen~="finish" then PlayDebuffStart(slot,now)end
        if not slot.skillSound or slot.skillSound.entry~=slot.entry then
            slot.skillSound={entry=slot.entry,active=false}
        end
        UpdateSkillSound(slot,now,true,slot.soundAura.expires)
    end
    local added,updated,removed=update.addedAuras,update.updatedAuraInstanceIDs,update.removedAuraInstanceIDs
    local function List(value)
        return Readable(value) and type(value)=="table" and (not canaccesstable or canaccesstable(value)) and value
    end
    added,updated,removed=List(added),List(updated),List(removed)
    local full=Readable(update.isFullUpdate) and update.isFullUpdate==true
    if not added and not updated and not removed and not full then return end
    for _,slot in ipairs(o.skillIcons)do
        if slot.entry and slot.entry.type=="debuff" and slot.entry.soundEnabled then
            for _,aura in ipairs(added or {})do Observe(slot,aura)end
            local tracked=slot.soundAura
            if tracked and tracked.entry==slot.entry then
                if full and C_UnitAuras and C_UnitAuras.GetAuraDataByAuraInstanceID then
                    local ok,aura=pcall(C_UnitAuras.GetAuraDataByAuraInstanceID,"target",tracked.id)
                    if ok and type(aura)=="nil" then
                        slot.soundAura=nil;FinishTargetDebuff(slot,now,true);UpdateSkillSound(slot,now,false)
                    elseif ok then Observe(slot,aura)end
                end
                for _,id in ipairs(updated or {})do
                    if Number(id)==tracked.id then
                        Observe(slot,Safe(C_UnitAuras and C_UnitAuras.GetAuraDataByAuraInstanceID,"target",id))
                    end
                end
                for _,id in ipairs(removed or {})do
                    if Number(id)==tracked.id and slot.soundAura and slot.soundAura.id==tracked.id then
                        slot.soundAura=nil
                        FinishTargetDebuff(slot,now,true)
                        UpdateSkillSound(slot,now,false)
                    end
                end
            end
        end
    end
end

local function SpellSoundTimer(slot,now)
    if slot.duration then
        local remaining=Number(Safe(slot.duration.GetRemainingDuration,slot.duration))
        if remaining then return remaining>0,remaining>0 and now+remaining or nil,slot.cooldown end
        local expires=CountdownEnd(slot.cooldown)
        if expires then return expires>now,expires>now and expires or nil,slot.cooldown end
        local running=Safe(slot.duration.IsActive,slot.duration)
        if Readable(running) and type(running)=="boolean" then return running,nil,slot.cooldown end
        return nil,nil,slot.cooldown
    end
    return slot.active==true and slot.expires~=nil and slot.expires>now,slot.expires
end

local function ArmOpaqueSpellSound(slot,now,active,nativeTimer)
    local state=slot.skillSound
    if not state or state.entry~=slot.entry or (slot.entry.soundWhen~="finish" and not slot.entry.onlyWhenTriggered) or not slot.duration
        or nativeTimer~=slot.cooldown then return active,nativeTimer end
    local castIsPending=state.castUntil and now<state.castUntil
    if active==false or (active==nil and not castIsPending and not state.soundTimerArmed)then
        return active,nativeTimer
    end
    if state.soundTimerArmed then return true,slot.soundTimer end
    if state.completedTimer or (state.ended and state.armedCast==state.castUntil)then return active,nativeTimer end
    if not slot.soundTimer then
        local timer=CreateFrame("Cooldown",nil,slot,"CooldownFrameTemplate")
        timer:SetSize(1,1);timer:SetPoint("CENTER");timer:EnableMouse(false)
        timer:SetDrawSwipe(false);timer:SetDrawEdge(false);timer:SetDrawBling(false)
        M.CustomMonitor.SetVisual(timer,"SetHideCountdownNumbers",true);timer.noCooldownCount=true
        ListenForCountdownEnd(slot,timer)
        slot.soundTimer=timer
    end
    local timer=slot.soundTimer
    if not timer.SetCooldownFromDurationObject then return active,nativeTimer end
    if pcall(timer.SetCooldownFromDurationObject,timer,slot.duration,true) then
        state.soundTimerArmed,state.armedCast=true,state.castUntil
        return true,timer
    end
    return active,nativeTimer
end

local function MatchesVisibility(rule,active)
    return rule==nil or (rule=="only" and active) or (rule=="hide" and not active)
end

local function LayoutNativeSkillRow(o,entries,group,direction,count,pitch)
    local scale=S.IconSize(group)/40
    local step=pitch/scale
    local spacing=step-40
    local left=direction=="LEFT"
    local near,far,sign="TOPLEFT","TOPRIGHT",1
    if left then near,far,sign="TOPRIGHT","TOPLEFT",-1 end
    local previous,offset=o.frame,(S.IconOffset(group,1,count)/scale)-20*sign
    local point,y="CENTER",20-7/scale
    -- Rebuild from the row origin so switching direction or changing which
    -- provider owns an icon cannot leave an old anchor in the chain.
    for i=1,#entries do o.skillIcons[i]:ClearAllPoints();o.skillIcons[i].rowX=nil end
    for i=1,#entries do
        local slot=o.skillIcons[i]
        if slot.rowVisible then
            slot:SetPoint(near,previous,point,offset,y)
            local aura=slot.rowAura
            if aura then
                if slot.rowLayoutAura~=aura or slot.rowLayoutPoint~=near or slot.rowLayoutPitch~=step then
                    aura:ClearAllPoints()
                    aura:SetPoint(near,slot,near)
                    aura:SetFlowLayoutAnchorPoint(near)
                    aura:SetFlowLayoutGrowthDirection(left and AnchorUtil.FlowDirection.Left or AnchorUtil.FlowDirection.Right,AnchorUtil.FlowDirection.Down)
                    -- The engine gives an empty container a width of one UI
                    -- unit. Subtract that minimum for both states so only a
                    -- displayed AuraButton advances the next icon by a pitch.
                    local width=step+1
                    aura:SetFlowLayoutMaximumLineSize(width+.001)
                    local effect=aura==slot.effectNative
                    aura:SetAuraGroupLayout(effect and "effect" or "monitor",
                        {elementSpacing=0,lineSpacing=0,elementWidth=width,
                            elementHeight=effect and slot.effectTimerHeight or 40})
                    if effect and slot.effectTimerClip then
                        local edge=left and "RIGHT" or "LEFT"
                        slot.effectTimerAnchor:ClearAllPoints()
                        slot.effectTimerAnchor:SetPoint("TOP"..edge,aura,"BOTTOM"..edge,0,1)
                    end
                    slot.rowLayoutAura,slot.rowLayoutPoint,slot.rowLayoutPitch=aura,near,step
                end
                previous,offset=aura,-sign
            else
                previous,offset=slot,spacing*sign
            end
            point,y=far,0
        end
    end
end

local function LayoutSkillRow(o,entries,group,direction,count,nativeLayout,pitch)
    o.rowDirection=direction
    o.rowCount=count
    o.rowPitch=pitch
    local width=count>0 and S.IconSize(group)+(count-1)*pitch or 1
    if o.rowWidth~=width then o.frame:SetSize(width,66);o.rowWidth=width end
    if nativeLayout then
        LayoutNativeSkillRow(o,entries,group,direction,count,pitch)
        return
    end
    local visibleIndex=0
    for i=1,#entries do
        local slot=o.skillIcons[i]
        if slot.rowVisible then
            visibleIndex=visibleIndex+1
            local x=S.IconOffset(group,visibleIndex,count)
            if slot.rowX~=x then
                slot:ClearAllPoints()
                slot:SetPoint("CENTER",o.frame,"CENTER",x/slot:GetScale(),-7/slot:GetScale())
                slot.rowX=x
            end
        end
    end
end

local noNativeFrames={}
local readyAlphaCurves={}
local function TriggeredSpellAlpha(slot,now,proc)
    local ready=slot.spellUsable
    local selectAlpha=C_CurveUtil and C_CurveUtil.EvaluateColorValueFromBoolean
    if type(ready)=="nil" then ready=proc end
    local knownReady=Readable(ready)
    if knownReady and ready~=true and ready~=1 then return 0 end

    local alpha=1
    if slot.cooldownDesaturates then
        if slot.duration then
            local cooling=Safe(slot.duration.IsActive,slot.duration)
            if Readable(cooling) and type(cooling)=="boolean" then
                if cooling then return 0 end
            elseif selectAlpha and type(cooling)=="boolean" then
                alpha=selectAlpha(cooling,0,1)
            else
                local remaining=Number(Safe(slot.duration.GetRemainingDuration,slot.duration))
                if remaining and remaining>0 then return 0 end
                if not remaining and slot.duration.EvaluateRemainingDuration then
                    local curve=DisplayCurve(readyAlphaCurves,false,1,0)
                    if curve then alpha=slot.duration:EvaluateRemainingDuration(curve,1)end
                end
            end
        elseif slot.active and slot.expires and slot.expires>now then return 0 end
    end
    if knownReady then return alpha end
    if selectAlpha and type(ready)=="boolean" then return selectAlpha(ready,alpha,0)end
    return 0
end

local function PaintSkillIcon(view,o,slot,group,now,i)
    slot.triggerPresence,slot.usableAlpha,slot.nativeTriggerVisible=nil,nil,nil
    local previousProvider=slot.effectTriggerProvider
    slot.effectTriggerProvider,slot.providerCooldownPresence=nil,nil
    local nativeEffectShortcut=false
    local textureAlpha=1
    local useCooldownNumbers=false
    local protectedAuraPresence
    local spellFaded
    local entry=slot.entry
    local isSpell=IsSpellIcon(entry)
    local isSpellCooldown=entry.type=="cooldown"
    local isUsable=entry.type=="usable"
    local reversed=entry.reverseDisplay==true
    -- On Forever, a readable match can draw the complete faded icon even
    -- when the native button's inherited visibility is inaccessible.
    local isAura=auraTypes[slot.entry.type]~=nil
    local stanceAura=entry.type=="stance" and slot.nativeRowLayout and entry.onlyWhenTriggered
    local isEquipment=slot.entry.type=="equipment"
    local equipmentCooling=not view.preview and isEquipment and slot.itemCooldownEnd~=nil and slot.itemCooldownEnd>now
    if entry.type~="custom" and not TracksStacks(entry)then M.CustomMonitor.SetText(slot.count,"")end
    local readableAura=not view.preview and slot.nativeHost and (isAura or stanceAura)
        and slot.active and (not slot.expires or slot.expires>now)
        and not slot.auraStackRestricted
    local useNative=not view.preview and o.usesNativeAuras and (isAura or stanceAura) and slot.spellID~=nil
        and slot.nativeSpellID==slot.spellID and not readableAura
    -- Let the native provider draw restricted auras, but exclude slots with
    -- a readable inactive state from the row.
    local nativeOnly=not not (useNative and slot.nativeHost and entry.onlyWhenTriggered)
    slot.nativeTriggerOnly=nativeOnly
    if nativeOnly then
        local active=slot.active and (not slot.expires or slot.expires>now)
        if active then slot.nativeTriggerVisible=true
        else slot.nativeTriggerVisible=ProviderActivation(slot.nativeGlows,now)end
    end
    if slot.nativeHost then
        SetGateAlpha(slot.shortcutFrame,(useNative and entry.onlyWhenTriggered) and 0 or 1)
        if isAura or stanceAura then SetGateAlpha(slot.gcd,nativeOnly and 0 or 1)end
        M.CustomMonitor.SetVisual(slot.nativeHost,"SetAlpha",useNative and 1 or 0)
        if not isSpell then SetGateAlpha(slot.baseIconFrame,(nativeOnly or (useNative and slot.nativeBackdrop)) and 0 or 1)end
    end
    for _,frame in ipairs(slot.nativeFrames or noNativeFrames)do
        if useNative then
            local present=Safe(frame.monitorPresence.IsVisible,frame.monitorPresence)
            SetGateAlpha(frame.baseIconGate,1,present)
        else SetGateAlpha(frame.baseIconGate,1)end
    end
    if slot.entry.type=="custom"then
        if slot.restrictedStackGlow then slot.restrictedStackGlow:Hide()end
        PaintNativeGlow(slot.effectNativeGlow,false,now)
        PaintNativeGlow(slot.effectNativeStack,false,now)
        ClearCooldown(slot.cooldown);slot.duration=nil
        local result=M.CustomMonitor.Apply(o,slot,view.preview)
        if not view.preview then
            local expires=Number(result.expirationTime)
            slot.triggerVisible=result.show and (not expires or expires>now)
            UpdateSkillSound(slot,now,slot.triggerVisible,expires)
        end
        M.CustomMonitor.SetVisual(slot.texture,"SetDesaturated",false);textureAlpha=1
        M.CustomMonitor.SetText(slot.text,result.text or S.FormatCountdown(result.expirationTime and result.expirationTime-now))
        M.CustomMonitor.SetText(slot.count,not view.preview and result.count~=nil and tostring(result.count) or "")
        M.CustomMonitor.Glow(slot,result.show and result.glow)
        M.CustomMonitor.SetVisual(slot.customGlow,"SetAlpha",1)
    elseif view.preview then
        local faded=(not o.skillEditorPreview and i%2==1)~=reversed
        ClearCooldown(slot.cooldown);M.CustomMonitor.SetVisual(slot.texture,"SetDesaturated",faded)
        textureAlpha=faded and (reversed and reversedOpacity or .5) or 1
        M.CustomMonitor.SetText(slot.text,S.FormatCountdown(30-i))
        if TracksStacks(slot.entry)then M.CustomMonitor.SetText(slot.count,"3")end
    elseif isEquipment then
        local active=slot.active and (not slot.expires or slot.expires>now)
        local faded=(not active and not not equipmentCooling)~=reversed
        M.CustomMonitor.SetVisual(slot.texture,"SetDesaturated",faded)
        textureAlpha=faded and (reversed and reversedOpacity or .5) or 1
        local finish=active and slot.expires
        if not active and equipmentCooling then finish=slot.itemCooldownEnd end
        Remaining(slot,finish and finish-now or nil)
    elseif slot.duration then
        useCooldownNumbers=true
        M.CustomMonitor.SetText(slot.text,"")
        local desat=DisplayCurve(desaturationCurves,reversed,0,1)
        if not slot.cooldownDesaturates then
            spellFaded=reversed
            M.CustomMonitor.SetVisual(slot.texture,"SetDesaturated",reversed)
        elseif desat and slot.duration.EvaluateRemainingDuration and slot.texture.SetDesaturation then
            -- The engine consumes this potentially secret number directly.
            M.CustomMonitor.SetVisual(slot.texture,"SetDesaturation",slot.duration:EvaluateRemainingDuration(desat,0))

        else
            local remaining=Number(Safe(slot.duration.GetRemainingDuration,slot.duration))
            if remaining then
                useCooldownNumbers=false
                local faded=(remaining>0)~=reversed
                spellFaded=faded
                M.CustomMonitor.SetVisual(slot.texture,"SetDesaturated",faded);Remaining(slot,remaining)

            end
        end
    elseif useNative then
        M.CustomMonitor.SetVisual(slot.texture,"SetDesaturated",not reversed);M.CustomMonitor.SetText(slot.text,"");M.CustomMonitor.SetText(slot.count,"")
        textureAlpha=reversed and 1 or .5
    else
        local active=slot.active and (not slot.expires or slot.expires>now)
        local faded=(active==true)~=reversed
        if not isSpell then faded=(active~=true)~=reversed end
        if isSpell and not slot.cooldownDesaturates then faded=reversed end
        spellFaded=faded
        M.CustomMonitor.SetVisual(slot.texture,"SetDesaturated",faded);Remaining(slot,active and slot.expires and slot.expires-now or nil)
        if not isSpell then textureAlpha=faded and (reversed and reversedOpacity or .5) or 1 end

        if isAura then CountText(slot.count,active and slot.stacks or nil,slot.minimumAuraStacks)end
    end
    local effectVisible
    if not view.preview and isSpell then
        local hasTextTimer
        effectVisible,hasTextTimer,protectedAuraPresence=PaintEffect(slot,now,reversed)
        if hasTextTimer then useCooldownNumbers=false end
        if effectVisible and not isUsable then textureAlpha=1;spellFaded=reversed
        elseif slot.blizzardDesaturated~=nil then
            spellFaded=slot.blizzardDesaturated~=reversed
            M.CustomMonitor.SetVisual(slot.texture,"SetDesaturated",spellFaded)
            textureAlpha=1
        end
        local triggered=entry.type~="blizzard" and effectVisible
        if isUsable then
            slot.usableAlpha=TriggeredSpellAlpha(slot,now,slot.effectGlow==true or effectVisible)
            triggered=Readable(slot.usableAlpha) and slot.usableAlpha==1
        elseif not isSpellCooldown and entry.type~="blizzard" then
            triggered=triggered or slot.effectGlow==true or (slot.active and slot.expires and slot.expires>now)
                or (slot.duration and spellFaded~=nil and spellFaded~=reversed)
        end
        if triggered and not isUsable then
            spellFaded=reversed
            M.CustomMonitor.SetVisual(slot.texture,"SetDesaturated",spellFaded)
        elseif not isUsable and not isSpellCooldown and entry.type~="blizzard" and slot.duration and not reversed then
            -- The cooldown sweep can run without desaturating a manual icon.
            M.CustomMonitor.SetVisual(slot.texture,"SetDesaturated",false)
        end
        PaintSpellColor(slot,reversed,spellFaded,triggered)
        if reversed or isSpellCooldown or isUsable then
            local fadedOpacity=reversed and reversedOpacity or .5
            if spellFaded~=nil then
                textureAlpha=spellFaded and fadedOpacity or 1
            elseif slot.duration and slot.duration.EvaluateRemainingDuration then
                local curve=DisplayCurve(spellOpacityCurves,reversed,1,fadedOpacity)
                if curve then textureAlpha=slot.duration:EvaluateRemainingDuration(curve,1)end
            end
        end
    end
    if slot.entry.type~="custom" then
        local entry=slot.entry
        local trigger=not view.preview and TriggerGlowEnabled(entry)
        local active=slot.active and (not slot.expires or slot.expires>now)
        local threshold=not view.preview and StackGlowThreshold(entry)
        local count
        if threshold then
            if isAura and active then count=slot.stacks
            elseif effectVisible then count=slot.effectStackCount end
        end
        local numeric=Number(count)
        if Readable(count) and type(count)=="string" then numeric=tonumber(count)end
        local isCDM=entry.type=="blizzard"
        local proc=trigger and effectVisible==true and (not isCDM or slot.effectExpires~=nil)
        if trigger and isCDM then
            -- CDM can supply an aura label when there is no native provider.
            -- Cooldown activity and action-bar procs are separate signals.
            proc=proc or (slot.blizzardAuraActive==true and slot.blizzardTimer~=nil
                and not (slot.boundEffect and slot.effectNative and not slot.effectNeedsBind))
        elseif trigger and not isSpellCooldown then
            proc=proc or slot.effectGlow==true or slot.blizzardAuraActive==true
                or ((isAura or entry.type=="stance" or entry.type=="equipment") and active)
        end
        local usableGlow=isUsable and trigger and (not Readable(slot.usableAlpha) or slot.usableAlpha==1)
        if isUsable then proc=usableGlow end
        local full=threshold and numeric and numeric>=threshold
        local color=full and (entry.maxStackGlowColor or whiteGlow) or entry.triggerGlowColor
        PaintTriggerGlow(slot,not useNative and (proc or full) or false,
            trigger and isSpell and not isSpellCooldown and not isUsable and not isCDM,now,color)
        if usableGlow then M.CustomMonitor.SetVisual(slot.customGlow,"SetAlpha",slot.usableAlpha)end
        PaintRestrictedStackGlow(slot,count,threshold,now)
        local useNativeEffect=isSpell and slot.boundEffect and slot.effect and not slot.effectNeedsBind and not effectVisible
        PaintNativeGlow(slot.effectNativeGlow,trigger and not isUsable and not proc and not full and useNativeEffect,now,entry.triggerGlowColor)
        local display=slot.effectNativeStack
        if display and display.glow then
            PaintNativeGlow(display,threshold and useNativeEffect and display.threshold==threshold,now,entry.maxStackGlowColor)
        end
        if not view.preview and (entry.soundEnabled or (entry.onlyWhenTriggered and not nativeOnly and not isUsable)) then
            local soundActive,expires,nativeTimer=active,active and slot.expires or nil
            local auraUnknown,triggerPresence
            if effectVisible then
                soundActive,expires=true,slot.effectExpires
            elseif useNativeEffect then
                local nativeActive,finish,timer,presence=ProviderActivation(slot.effectNativeTrackers,now)
                triggerPresence=presence
                if nativeActive then
                    soundActive,expires,nativeTimer=true,finish,timer
                    nativeEffectShortcut=slot.effectNativeCompact
                else auraUnknown=nativeActive==nil end
            elseif useNative and not active then
                local nativeActive,finish,timer,presence=ProviderActivation(slot.nativeGlows,now)
                triggerPresence=presence
                auraUnknown=nativeActive==nil
                if nativeActive then soundActive,expires,nativeTimer=true,finish,timer end
            end
            local tracked=slot.soundAura
            if tracked and tracked.entry==entry then
                if not tracked.expires or tracked.expires>now then
                    soundActive,expires=true,expires or tracked.expires
                else slot.soundAura=nil end
            end
            if slot.directDebuffSound and (not slot.directDebuffEnd or slot.directDebuffEnd>now) then
                soundActive,expires=true,expires or slot.directDebuffEnd
            end
            if slot.blizzardEnd and slot.blizzardEnd>now and not expires then
                soundActive,expires=true,slot.blizzardEnd
            elseif isSpell and not expires and not nativeTimer then
                local running,finish,timer=SpellSoundTimer(slot,now)
                if not finish then running,timer=ArmOpaqueSpellSound(slot,now,running,timer)end
                if not soundActive or running then soundActive,expires,nativeTimer=running,finish,timer end
            end
            if not soundActive and auraUnknown then soundActive=nil end
            if slot.effectGlow==true or slot.blizzardAuraActive==true then soundActive=true end
            if entry.onlyWhenTriggered and not isUsable and soundActive~=true and slot.duration then
                local running=Safe(slot.duration.IsActive,slot.duration)
                if type(running)=="boolean" then
                    if Readable(running) then
                        if running then soundActive=true end
                    elseif useNativeEffect and auraUnknown and slot.effectNativeCompact then
                        slot.providerCooldownPresence=running
                    elseif type(triggerPresence)~="boolean" then triggerPresence=running end
                end
            end
            UpdateSkillSound(slot,now,soundActive,expires,nativeTimer)
            local finishDebuff=entry.type=="debuff" and entry.soundEnabled and entry.soundWhen=="finish"
            if finishDebuff and expires and expires>now then RememberDebuffFinish(slot,expires)end
            local pending=slot.debuffCast
            if pending and now>=pending.at+.25 then
                if pending.entry==entry and entry.soundEnabled
                    and (o.targetDebuffRestricted or auraUnknown or (soundActive==true and expires==nil))
                    and M.Compat.Bool(Safe(UnitExists,"target")) then
                    if finishDebuff then
                        local duration=not expires and DebuffFallbackDuration(slot,pending.spellID)
                        if duration then
                            -- Recasts replace estimated deadlines. An observed
                            -- deadline for the new application takes priority.
                            RememberDebuffFinish(slot,pending.at+duration)
                        end
                    else PlayDebuffStart(slot,now)end
                end
                slot.debuffCast=nil
            end
            if finishDebuff and not M.Compat.Bool(Safe(UnitIsDeadOrGhost,"target")) then
                local reliableAbsence=soundActive==false and not o.targetDebuffRestricted and not pending
                FinishTargetDebuff(slot,now,reliableAbsence)
            else slot.debuffFinish=nil end
            local tracking=slot.skillSound
            slot.triggerVisible=soundActive==true or (soundActive==nil and tracking and tracking.active and not tracking.ended)
            if entry.onlyWhenTriggered and not isUsable and soundActive~=true then
                slot.triggerPresence=triggerPresence
                if type(triggerPresence)=="boolean" then slot.triggerVisible=false end
                if useNativeEffect and auraUnknown and slot.effectNativeCompact and not slot.triggerVisible then
                    slot.effectTriggerProvider=slot.effectNative
                end
            end
        elseif not view.preview then slot.skillSound,slot.soundAura=nil,nil end
        if isUsable then slot.triggerVisible=Readable(slot.usableAlpha) and slot.usableAlpha==1 end
        if not view.preview and isAura and entry.onlyWhenTriggered and slot.auraPresenceKnown then
            slot.triggerVisible=active==true
            slot.triggerPresence=nil
        end
    end
    if slot.effectTriggerProvider then
        -- Aura and cooldown may both be active. A protected cooldown can
        -- drive its own artwork without hiding the native aura container.
        local running=slot.providerCooldownPresence
        slot.providerLayers=slot.providerLayers or {slot.baseIconFrame,slot.shortcutFrame,slot.countGate,slot.timerGate,slot.gcd,slot.effectSwipe}
        for _,gate in ipairs(slot.providerLayers)do
            if type(running)=="boolean" and gate.SetAlphaFromBoolean then
                gate.skillGateAlpha=nil
                gate:SetAlphaFromBoolean(running,1,0)
            else SetGateAlpha(gate,0)end
        end
    elseif previousProvider then
        SetGateAlpha(slot.effectSwipe,1)
        if not isAura then SetGateAlpha(slot.shortcutFrame,1);SetGateAlpha(slot.gcd,1)end
    end
    if slot.effectNativeCompact and not slot.effectTriggerProvider then
        SetGateAlpha(slot.shortcutFrame,nativeEffectShortcut and 0 or 1)
    end
    if not view.preview then
        S.UpdateSkillSwipe(slot,group,now,effectVisible)
        if slot.bindingRevision~=S.bindingRevision or slot.shortcutEffectSpell~=slot.effectSpell then Shortcut(slot,group)end
    end
    M.CustomMonitor.SetVisual(slot.cooldown,"SetHideCountdownNumbers",not useCooldownNumbers)
    if slot.nativeTime then
        local presence
        if useCooldownNumbers and slot.nativeTime.SetAlphaFromBoolean then presence=protectedAuraPresence end
        SetGateAlpha(slot.nativeTime,useCooldownNumbers and 1 or 0,presence)
    end
    M.CustomMonitor.SetVisual(slot.texture,"SetAlpha",textureAlpha)
    -- Only static, ordinary spell icons can sleep between data refreshes.
    -- Native auras, timers, scripted entries and sound still run normally.
    slot.idleSpellVisual=not view.preview and (entry.type=="cooldown" or entry.type=="usable")
        and not entry.soundEnabled and not entry.onlyWhenTriggered and not TriggerGlowEnabled(entry)
        and not slot.duration and not slot.active and not slot.effectAura and not slot.effectGlow
        and not slot.effectNative and not slot.nativeHost and not slot.blizzardTimer
    return equipmentCooling
end

function S.Paint(view,o,animateOnly)
    local group=view.byID[o.spec.parent]
    local shown=o.spec.enabled~=false and (view.preview or group.enabled~=false) and not(view.hidden and view.hidden[o.spec.id])
    if shown and not view.preview and group.hideWithoutTarget==true then shown=M.Compat.Bool(Safe(UnitExists,"target"))end
    if shown and not view.preview and group.id=="receivedBuffs" and group.raidOnly then
        shown=M.Compat.Bool(Safe(IsInRaid)) or (Number(Safe(GetNumRaidMembers)) or 0)>0
    end
    if o.frame:IsShown()~=shown then o.frame:SetShown(shown)end
    if not shown then return end
    local now=GetTime();local entries=o.entries or {}
    local refreshVisuals=not animateOnly or view.preview
    if view.preview and not o.skillEditorPreview and #entries==0 and group.id~="receivedBuffs" then entries=samples end
    if not view.preview then
        local kinds=o.skillKinds
        local spells=kinds.cooldown or kinds.usable or kinds.blizzard or kinds.buffCooldown or kinds.debuffCooldown
        local cooldown=spells and S.MonitorRefreshDue(o,"cooldown",now,.2)
        local info=S.MonitorRefreshDue(o,"info",now,1)
        local gcd=group.skillShowGCD~=false and S.MonitorRefreshDue(o,"gcd",now,.15)
        if cooldown or info or gcd then
            refreshVisuals=true
            local cooldowns,auraSnapshots={},{}
            local blizzardByID,blizzardBySpell
            if cooldown and kinds.blizzard and M.Compat.interface==16001 then
                blizzardByID,blizzardBySpell=Safe(BlizzardHUDIcons)
            end
            for i,entry in ipairs(entries)do
                local slot=o.skillIcons[i]
                if info and slot.needsInfo and now>=(slot.nextInfo or 0) then
                    Resolve(slot,entry);Shortcut(slot,group)
                    if IsSpellIcon(entry) then slot.effectDirty=true end
                    if o.usesNativeAuras and not InCombatLockdown() then BindAura(slot,group.enabled~=false)end
                end
                if IsSpellIcon(entry) then
                    if slot.effectDirty then
                        ResolveEffect(slot,false)
                        S.PressFeedback.UpdateSlot(o,slot)
                    end
                    if slot.effectNeedsBind and not InCombatLockdown()then
                        BindEffect(slot);slot.effectNeedsBind=false
                    end
                    if cooldown and slot.auraBeforeCooldownName then
                        slot.effectAura,slot.effectAuraUnit=FindCooldownAura(slot,now,auraSnapshots)
                    elseif cooldown and slot.effect then
                        local effect=slot.effect
                        -- Blizzard prefers active player auras before checking the current target.
                        local first,second=effect,effect.alternate
                        if second and second.unit=="player" then first,second=second,first end
                        slot.effectAura=FindEffectAura(first,now) or (second and FindEffectAura(second,now))
                    end
                    if cooldown then
                        if entry.type=="blizzard" and M.Compat.interface==16001 then
                            local native=blizzardByID and (blizzardByID[slot.blizzardID] or blizzardBySpell[slot.spellID])
                            Safe(ReadBlizzardPresentation,slot,native)
                        end
                        local id=SpellIconID(slot)
                        slot.effectGlow=slot.effectKnown and id and (HasSpellActivation(id)
                            or (id~=slot.spellID and slot.spellID and HasSpellActivation(slot.spellID))
                            or (slot.effectRevenge and IsSpellActionUsable(id)))
                        Cooldown(entry,slot,cooldowns)
                        UpdateSpellColor(slot,group)
                        local auraIcon=slot.effectAura and slot.effectAura.icon
                        local spellIcon=Safe(C_Spell and C_Spell.GetSpellTexture,id)
                        local icon=(Readable(auraIcon) and auraIcon) or (Readable(spellIcon) and spellIcon) or slot.customFallbackIcon
                        M.CustomMonitor.SetVisual(slot.texture,"SetTexture",M:TextureFile(icon))
                    end
                end
                if not IsSpellIcon(entry) and info then S.PressFeedback.UpdateSlot(o,slot)end
                if gcd then ReadGCD(slot,cooldowns)end
            end
        end
        for _,kind in ipairs(auraKinds)do
            if kinds[kind] and S.MonitorRefreshDue(o,kind,now,1) then
                ScanAuras(o,kind)
                if kind=="debuff" then
                    for _,slot in ipairs(o.skillIcons)do
                        if slot.entry and slot.entry.type=="debuff" and slot.entry.soundEnabled then
                            slot.directDebuffSound,slot.directDebuffEnd=ReadTargetDebuffForSound(slot,now)
                        end
                    end
                end
            end
        end
        if (kinds.stance or kinds.equipment) and S.MonitorRefreshDue(o,"special",now,.25) then
            M.PlayerOtherMonitor.RefreshSkillEntries(o,now)
        end
        if o.usesNativeAuras and not InCombatLockdown()then
            for _,slot in ipairs(o.skillIcons)do
                if slot.entry and slot.nativeAuraDirty then BindAura(slot,group.enabled~=false)end
            end
        end
        local version=view.targetRefreshGeneration or 0
        if o.usesNativeAuras and o.nativeTargetGeneration~=version then
            for _,slot in ipairs(o.skillIcons)do
                if slot.nativeAuras and slot.entry and auraTypes[slot.entry.type] and auraTypes[slot.entry.type].unit=="target" then slot.nativeAuras:UpdateAllAuras()end
                if slot.effectNative and slot.boundEffect and slot.boundEffect.timedOnly then
                    Safe(slot.effectNative.UpdateAllAuras,slot.effectNative)
                end
            end
            o.nativeTargetGeneration=version
        end
    elseif not o.skillEditorPreview and #o.entries==0 then
        for i,entry in ipairs(entries)do
            local slot=Icon(view,o,i)
            if slot.entry~=entry then Resolve(slot,entry);Shortcut(slot,group)end
            slot:SetScale(S.IconSize(group)/40)
        end
    end
    local combat=not view.preview and M.Compat.Bool(Safe(InCombatLockdown))
    local boss=view.skillBossEncounter
    if not view.preview and boss==nil then boss=M.Compat.Bool(Safe(IsEncounterInProgress))end
    local direction=S.Direction(group)
    local pitch=S.IconPitch(group)
    local layoutChanged=o.rowDirection~=direction or o.rowPitch~=pitch
    local nativeLayout=false
    local visibleCount=0
    for i=1,#entries do
        local slot=o.skillIcons[i]
        local equipmentCooling
        if refreshVisuals or not slot.idleSpellVisual or slot.bindingRevision~=S.bindingRevision
            or slot.shortcutEffectSpell~=slot.effectSpell then
            equipmentCooling=PaintSkillIcon(view,o,slot,group,now,i)
        end
        local entry=slot.entry
        local allowed=view.preview or ((entry.type~="blizzard" or slot.effectKnown or slot.effectTriggerProvider or slot.triggerVisible)
            and MatchesVisibility(entry.combatVisibility,combat) and MatchesVisibility(entry.bossVisibility,boss))
        local custom=entry.type=="custom"
        local triggerRequired=custom or entry.onlyWhenTriggered==true
        local visible=allowed and (view.preview or not triggerRequired or slot.triggerVisible==true or equipmentCooling)
        if slot.nativeTriggerOnly and slot.nativeTriggerVisible==false then visible=false end
        local providerGate=allowed and ((slot.nativeTriggerOnly and slot.nativeTriggerVisible~=false) or slot.effectTriggerProvider)
        local nativeGate=allowed and not providerGate and not visible and slot.SetAlphaFromBoolean
            and type(slot.triggerPresence)=="boolean" and not Readable(slot.triggerPresence)
        local usableGate=allowed and not view.preview and entry.type=="usable" and entry.onlyWhenTriggered
            and not Readable(slot.usableAlpha)
        local inRow=not not (visible or nativeGate or providerGate or usableGate)
        if inRow then visibleCount=visibleCount+1 end
        local rowAura=providerGate and slot.nativeRowLayout and type(slot.providerCooldownPresence)~="boolean" and
            (slot.effectTriggerProvider or (slot.nativeTriggerVisible==nil and slot.nativeAuras)) or nil
        if rowAura then nativeLayout=true end
        if slot.rowVisible~=inRow or slot.rowAura~=rowAura then
            layoutChanged=true
            slot.rowVisible,slot.rowAura=inRow,rowAura
        end
        -- Native aura children must keep receiving activation on hidden slots.
        local shown=not custom or visible
        if slot:IsShown()~=shown then slot:SetShown(shown)end
        if usableGate then
            M.CustomMonitor.SetVisual(slot,"SetAlpha",slot.usableAlpha)
        elseif nativeGate then
            if slot.monitorVisualValues then slot.monitorVisualValues.SetAlpha=nil end
            slot:SetAlphaFromBoolean(slot.triggerPresence,1,0)
        else M.CustomMonitor.SetVisual(slot,"SetAlpha",(visible or providerGate) and 1 or 0)end
        M.CustomMonitor.SetVisual(slot,"EnableMouse",not view.preview and not providerGate and not not visible)
    end
    if layoutChanged or o.rowCount~=visibleCount then
        LayoutSkillRow(o,entries,group,direction,visibleCount,nativeLayout,pitch)
    end
end
local events={PLAYER_TARGET_CHANGED=true,UNIT_AURA=true,PLAYER_REGEN_DISABLED=true,SPELL_UPDATE_COOLDOWN=true,SPELL_UPDATE_CHARGES=true,SPELL_UPDATE_USES=true,
    SPELL_UPDATE_USABLE=true,ACTIONBAR_UPDATE_USABLE=true,ACTIONBAR_SLOT_CHANGED=true,
    ENCOUNTER_START=true,ENCOUNTER_END=true,
    UPDATE_BINDINGS=true,UPDATE_MACROS=true,ACTIONBAR_PAGE_CHANGED=true,UPDATE_BONUS_ACTIONBAR=true,
    PLAYER_EQUIPMENT_CHANGED=true,UPDATE_SHAPESHIFT_FORM=true,UPDATE_SHAPESHIFT_FORMS=true,
    SPELL_ACTIVATION_OVERLAY_GLOW_SHOW=true,SPELL_ACTIVATION_OVERLAY_GLOW_HIDE=true,
    SPELLS_CHANGED=true,LEARNED_SPELL_IN_TAB=true,PLAYER_ENTERING_WORLD=true,PLAYER_REGEN_ENABLED=true,UNIT_SPELLCAST_SUCCEEDED=true,
    ACTIVE_TALENT_GROUP_CHANGED=true,PLAYER_TALENT_UPDATE=true,PLAYER_SPECIALIZATION_CHANGED=true,TRAIT_CONFIG_UPDATED=true,
    ACTIVE_COMBAT_CONFIG_CHANGED=true,ACTIVE_PLAYER_SPECIALIZATION_CHANGED=true,
    COOLDOWN_VIEWER_DATA_LOADED=true,COOLDOWN_VIEWER_TABLE_HOTFIXED=true,COOLDOWN_VIEWER_SPELL_OVERRIDE_UPDATED=true}
function S.Event(view,event,unit,castGUID,spellID)
    if not events[event] or (event=="UNIT_AURA" and unit~="target"and unit~="player") or (event=="UNIT_SPELLCAST_SUCCEEDED" and unit~="player")then return end
    if event=="ENCOUNTER_START" or event=="ENCOUNTER_END" then
        view.skillBossEncounter=event=="ENCOUNTER_START"
        return
    end
    if event=="PLAYER_ENTERING_WORLD" then view.skillBossEncounter=nil end
    ObserveBlizzardEvent(event,unit)
    local activation=event=="SPELL_ACTIVATION_OVERLAY_GLOW_SHOW" or event=="SPELL_ACTIVATION_OVERLAY_GLOW_HIDE"
    if activation and Number(unit) then
        activationEvents[unit]=event=="SPELL_ACTIVATION_OVERLAY_GLOW_SHOW" or nil
    elseif event=="PLAYER_ENTERING_WORLD" then activationEvents={} end
    if event=="ACTIONBAR_SLOT_CHANGED" or event=="PLAYER_ENTERING_WORLD" then legacyActionSlots=nil end
    if event=="UPDATE_BINDINGS" or event=="UPDATE_MACROS" or event=="ACTIONBAR_SLOT_CHANGED" or event=="ACTIONBAR_PAGE_CHANGED"
        or event=="UPDATE_BONUS_ACTIONBAR" or event=="UPDATE_SHAPESHIFT_FORM" or event=="PLAYER_ENTERING_WORLD"
        or event=="PLAYER_REGEN_ENABLED" or event=="COOLDOWN_VIEWER_SPELL_OVERRIDE_UPDATED"
        or event=="SPELLS_CHANGED" or event=="ACTIVE_TALENT_GROUP_CHANGED" or event=="PLAYER_SPECIALIZATION_CHANGED"
        or event=="TRAIT_CONFIG_UPDATED" or event=="ACTIVE_COMBAT_CONFIG_CHANGED" then
        S.bindingRevision=(S.bindingRevision or 0)+1
    end
    if event=="SPELLS_CHANGED" or event=="LEARNED_SPELL_IN_TAB" or event=="PLAYER_ENTERING_WORLD" then learnedSpells=nil end
    local received=view.nodes.receivedBuffsIcons
    if received and received.monitorDirty and not received.removed then
        S.RefreshEvents(received,event,unit,castGUID,spellID,activation)
    end
    for _,id in ipairs(characterModules)do
        local o=view.nodes[id.."Icons"]
        if o and o.monitorDirty then
            S.RefreshEvents(o,event,unit,castGUID,spellID,activation)
        end
    end
end
function S.RefreshEvents(o,event,unit,castGUID,spellID,activation)
    if event=="UNIT_SPELLCAST_SUCCEEDED" and Number(spellID) then
        local now=GetTime()
        local base=Number(Safe(C_Spell and C_Spell.GetBaseSpell,spellID))
        local shown=o.frame:IsShown()
        for _,slot in ipairs(o.skillIcons)do
            local entry=slot.entry
            if entry and slot.selfCastAuraDuration and (slot.spellID==spellID or slot.spellID==base) then
                slot.selfCastAuraEnd=now+slot.selfCastAuraDuration
                slot.selfCastAuraInstance=nil
                S.InvalidateMonitor(o,entry.type,true)
            end
            if shown and M.Compat.interface==16001 and entry and entry.type=="debuff"
                and entry.soundEnabled
                and M.Compat.Bool(Safe(UnitExists,"target")) then
                local castName=Safe(M.PetBuffs.SpellInfo,spellID)
                local matches=slot.spellID==spellID or (base and base==slot.spellID)
                    or (slot.boundAuraIDs and slot.boundAuraIDs[spellID])
                    or (Readable(castName) and castName and castName==slot.auraMatchName)
                if matches then
                    slot.debuffCast={entry=entry,at=now,spellID=spellID}
                    S.InvalidateMonitor(o,"debuff",true)
                end
            end
            if shown and entry and (entry.type=="cooldown" or (entry.type=="blizzard" and entry.blizzardCategory~="TrackedBuff")
                or (entry.type=="usable" and entry.soundEnabled and entry.onlyWhenTriggered))
                and (entry.onlyWhenTriggered or (entry.soundEnabled and (entry.type=="cooldown" or entry.soundWhen=="finish")))
                and (slot.spellID==spellID or (base and slot.spellID==base) or SpellIconID(slot)==spellID) then
                local state=slot.skillSound
                if not state or state.entry~=entry then state={entry=entry};slot.skillSound=state end
                if not Readable(castGUID) or castGUID==nil or state.castGUID~=castGUID then
                    state.castGUID=Readable(castGUID) and castGUID or nil
                    state.castUntil=now+.75
                    if entry.soundEnabled and entry.type=="cooldown" then state.active=true end
                    state.soundTimerArmed=nil
                    if entry.soundEnabled and entry.type=="cooldown" and entry.soundWhen~="finish" then
                        M.PlayerOtherMonitor.Play(entry)
                    end
                    if slot.duration or (Number(Safe(GetSpellBaseCooldown or (C_Spell and C_Spell.GetSpellBaseCooldown),spellID)) or 0)>0
                        or (slot.maxCharges or 0)>1 then
                        state.nativeTimer=slot.cooldown
                        state.ended=nil
                    elseif not entry.soundEnabled then
                        state.castUntil=nil
                    end
                end
            end
        end
    end
    if event=="ACTIONBAR_PAGE_CHANGED" or event=="UPDATE_BONUS_ACTIONBAR" or event=="UPDATE_BINDINGS" or event=="UPDATE_MACROS" then
        -- Shortcut labels update via bindingRevision. Paging may change
        -- action usability, but it must not tear down a live aura timer.
        S.InvalidateMonitor(o,"cooldown",true)
    elseif event=="PLAYER_REGEN_DISABLED" then
        for _,kind in ipairs(auraKinds)do S.InvalidateMonitor(o,kind,true)end
    elseif event=="UNIT_AURA" then
        if unit=="target" and o.skillKinds and o.skillKinds.debuff and o.frame:IsShown()then
            TargetDebuffSoundEvent(o,castGUID)
        end
        for _,kind in ipairs(auraKinds)do
            if auraTypes[kind].unit==unit then S.InvalidateMonitor(o,kind)end
        end
        if unit=="player" then
            local removed
            if Readable(castGUID) and type(castGUID)=="table" and (not canaccesstable or canaccesstable(castGUID))then
                removed=castGUID.removedAuraInstanceIDs
            end
            if Readable(removed) and type(removed)=="table" and (not canaccesstable or canaccesstable(removed))then
                for _,instance in ipairs(removed)do
                    instance=Number(instance)
                    for _,slot in ipairs(o.skillIcons)do
                        if instance and slot.selfCastAuraInstance==instance then
                            slot.selfCastAuraEnd,slot.selfCastAuraInstance=nil,nil
                        end
                    end
                end
            end
            S.InvalidateMonitor(o,"special")
        end
        S.InvalidateMonitor(o,"cooldown")
    elseif event=="PLAYER_EQUIPMENT_CHANGED" or event=="UPDATE_SHAPESHIFT_FORM" or event=="UPDATE_SHAPESHIFT_FORMS" then
        S.InvalidateMonitor(o,"special",true)
    elseif event=="PLAYER_TARGET_CHANGED" then
        local changedAt
        o.nativeTargetGeneration=nil;o.targetDebuffRestricted=nil
        S.InvalidateMonitor(o,"debuff",true);S.InvalidateMonitor(o,"targetBuff",true)
        for _,slot in ipairs(o.skillIcons)do
            if slot.effectAuraUnit=="target" or (slot.effect and (slot.effect.unit=="target" or slot.effect.alternate))then
                slot.effectAura,slot.effectAuraUnit=nil,nil
            end
            local aura=slot.entry and auraTypes[slot.entry.type]
            if (aura and aura.unit=="target") or (slot.effect and slot.effect.unit=="target")then
                slot.skillSound,slot.soundAura,slot.debuffCast,slot.lastDebuffStart=nil,nil,nil,nil
                slot.debuffFinish=nil
                slot.directDebuffSound,slot.directDebuffEnd=nil,nil
                changedAt=changedAt or GetTime()
                slot.targetSoundChangedAt=changedAt
            end
        end
        S.InvalidateMonitor(o,"cooldown",true)
    elseif activation or event=="SPELL_UPDATE_USABLE" or event=="ACTIONBAR_UPDATE_USABLE" or event=="ACTIONBAR_SLOT_CHANGED" then
        S.InvalidateMonitor(o,"cooldown",activation)
    elseif event=="SPELL_UPDATE_COOLDOWN" or event=="SPELL_UPDATE_CHARGES" or event=="SPELL_UPDATE_USES" or event=="UNIT_SPELLCAST_SUCCEEDED" then
        S.InvalidateMonitor(o,"gcd")
        S.InvalidateMonitor(o,"cooldown",event=="UNIT_SPELLCAST_SUCCEEDED" and o.skillKinds and o.skillKinds.usable)
    else
        learnedSpells,spellChoices=nil,nil
        for _,slot in ipairs(o.skillIcons or {})do slot.needsInfo=true;slot.nextInfo=0;slot.effectDirty=true end
        S.ResetMonitorRefresh(o)
    end
end

function S.EntryBody(e,compound,listKey,flush)
    local shell=e.monitorEntryPanel
    local body=CreateFrame("Frame",nil,shell)
    body:SetPoint("TOPLEFT")
    body:Hide()
    body.listKey=listKey
    body.flush=flush
    shell.bodies[compound]=body
    return body
end

local function BuildEntryPanel(e,parent)
    local W=M.Widgets
    local shell=CreateFrame("Frame",nil,parent)
    shell.bodies={}
    shell:SetSize(470,40)
    shell:SetPoint("TOPLEFT")
    shell:Hide()
    e.monitorEntryPanel=shell
    local back=W.Button(shell,"返回",96,function()
        shell:Flush()
        e.skillEntry=nil
        e.propScroll:SetVerticalScroll(0)
        M:RefreshEditor(true)
    end)
    back:SetPoint("TOPLEFT")
    local icon=back:CreateTexture(nil,"OVERLAY")
    icon:SetSize(16,16);icon:SetPoint("LEFT",6,0)
    icon:SetTexture("Interface\\Buttons\\UI-SpellbookIcon-PrevPage-Up")
    back:SetFrameLevel(shell:GetFrameLevel()+2)

    function shell:Flush()
        if self.active and self.active.flush then self.active.flush()end
    end
    function shell:Refresh(owner)
        local body=owner and self.bodies[owner.compound]
        local entry=body and e.skillEntry
        if entry then
            local found=false
            for _,item in ipairs(owner[body.listKey] or {})do
                if item==entry then found=true;break end
            end
            if not found then entry=nil;e.skillEntry=nil end
        end
        if self.active and (self.active~=body or self.owner~=owner or self.entry~=entry)then
            self:Flush()
            self.active:Hide()
        end
        self.active,self.owner,self.entry=entry and body or nil,entry and owner or nil,entry
        if not entry then self:Hide();return false end
        local width=e.props:GetWidth()
        self:SetWidth(width);body:SetWidth(width)
        local height=body:Refresh(owner,entry,width)
        body:SetHeight(height);body:Show()
        self:SetHeight(height);self:Show()
        return true
    end
end

function S.BuildControls(e,parent,Row)
    BuildEntryPanel(e,parent)
    local W=M.Widgets
    local choices={
        {name="法术冷却",path="cooldown"},
        {name="Buff/Debuff",path="aura"},{name="触发法术",path="usable"},
        {name="姿态/形态/光环",path="stance"},{name="装备触发",path="equipment"},
        {name="自定义代码",path="custom"},
    }
    local function Current()
        local owner=M.byID[M.selection]
        return owner and owner.compound=="playerSkillMonitor" and owner
    end
    local function Editable(owner,entry)
        return owner and owner==M.byID[M.selection] and S.EntryIndex(owner,entry) and M:CanEdit()
    end
    local function Panel(height,key)
        local frame=CreateFrame("Frame",nil,parent);frame:SetSize(470,height)
        Row(height,{{frame,0,0}}, {},key)
        return frame,e.propRows[#e.propRows]
    end
    local imports=Panel(162,"skillMonitorImport")
    local appearance=Panel(24,"skillMonitorAppearance")
    W.SettingsSectionTitle(appearance,"外观与显示",-8)
    local share=Panel(56,"skillMonitorSharing")
    local panel
    local function Flush()
        if panel.edit and panel.edit:HasFocus() then panel.edit:ClearFocus() end
        if panel.soundInput and panel.soundInput:HasFocus() then panel.soundInput:ClearFocus() end
    end
    panel=S.EntryBody(e,"playerSkillMonitor","monitors",Flush)
    e.skillMonitorPanel=panel
    e.monitorEntryPanel.bodies.receivedBuffs=panel
    imports.available=S.AddBlizzardCooldownButton and S.AddBlizzardCooldownButton(imports,Current,Flush)
    e.skillMonitorImport=imports
    W.SettingsSectionTitle(share,"配置分享",10)
    local export=W.Button(share,"导出配置",150,function()Flush();M:ShowConfigStringDialog("export",Current().id)end)
    local import=W.Button(share,"导入配置",150,function()Flush();M:ShowConfigStringDialog("import",Current().id)end)
    export:SetPoint("TOPLEFT",0,-24);import:SetPoint("LEFT",export,"RIGHT",8,0)
    local globals={}
    local iconSizeControls={}
    for index,option in ipairs({
        {"图标缩放","skillIconScale",.05},{"图标间距","skillIconSpacing",1},
    })do
        local label,key,step=option[1],option[2],option[3]
        if step then
            local limits=skillNumeric[key]
            local caption=W.Label(parent,label)
            local slider=W.SpinBox(parent,205,limits[1],limits[2],step)
            slider:SetHoverTooltip(label)
            slider:SetScript("OnValueChanged",function(self,value)
                local owner=Current()
                if not self.updating and owner and M:CanEdit()then owner[key]=value;M:Commit()end
            end)
            local x=(index-1)*250
            table.insert(iconSizeControls,{caption,x,0})
            table.insert(iconSizeControls,{slider,x+12,-22})
            globals[key]=slider
        end
    end
    Row(53,iconSizeControls,{},"skillIconScale")
    local checkOptions={
        {"无目标时隐藏","hideWithoutTarget"},{"显示冷却刷","skillCooldownSwipe"},
        {"显示GCD","skillShowGCD"},{"显示快捷键","skillShowShortcut"},
        {"超出法术距离变红","skillRangeRed"},
    }
    local checkRows={}
    for index,option in ipairs(checkOptions)do
        local label,key=option[1],option[2]
        local check=W.Check(parent,label,function(value)
            local owner=Current()
            if owner and M:CanEdit()then owner[key]=not not value;M:Commit()
            elseif owner then globals[key]:SetChecked(SkillChecked(owner,key))end
        end)
        local column=(index-1)%2
        local row=math.floor((index-1)/2)
        checkRows[row+1]=checkRows[row+1] or {}
        table.insert(checkRows[row+1],{check,column==0 and -4 or 230,0})
        globals[key]=check
    end
    for index,controls in ipairs(checkRows)do
        Row(30,controls,{},"skillMonitorChecks"..index)
    end

    local function Update(change)
        local owner,entry=panel.owner,panel.entry
        Flush()
        if Editable(owner,entry)then change(entry);M:Commit()end
    end
    local function Choice(label,options,width,change,locked)
        local function Choices()return type(options)=="function" and options() or options end
        local button
        button=W.MediaSelect(panel,label,width,"choice",function()
            if button.menu then button.menu:Hide();return end
            local owner,entry=panel.owner,panel.entry
            if locked and locked(entry)then return end
            W.MediaMenu(button,Choices(),"choice",button.value,function(choice)
                if panel.owner==owner and panel.entry==entry and not (locked and locked(entry))then
                    Update(function(item)change(item,choice.path)end)
                end
            end)
        end)
        function button:SetValue(value)
            self.value=value
            for _,choice in ipairs(Choices())do
                if choice.path==value then self:SetMedia(choice.name,value);return end
            end
            self:SetMedia(value,value)
        end
        return button
    end
    local function AuraKind(unit,harmful)
        if unit=="target"then return harmful and "debuff" or "targetBuff"end
        return harmful and "playerDebuff" or "buff"
    end
    local function Harmful(entry)
        return entry.type=="debuff" or entry.type=="playerDebuff"
    end
    local kind=Choice("监控类型",choices,150,function(entry,value)
        if value=="aura" then
            if not auraTypes[entry.type] then entry.type="buff" end
        else
            entry.type=value
            if value=="custom" then M.CustomMonitor.Defaults(entry) end
        end
    end,IsBlizzardImport)
    kind:SetPoint("TOPLEFT",0,-34)
    local importedCaption=W.Label(panel,"监控类型")
    importedCaption:SetPoint("TOPLEFT",0,-34)
    local importedValue=W.Label(panel,"跟随暴雪CDM")
    importedValue:SetPoint("TOPLEFT",0,-56)
    local unit=Choice("单位",{{name="玩家",path="player"},{name="目标",path="target"}},115,function(entry,value)
        entry.type=AuraKind(value,Harmful(entry))
    end)
    unit:SetPoint("TOPLEFT",160,-34)
    local filter=Choice("类型",{{name="Buff",path="buff"},{name="Debuff",path="debuff"}},115,function(entry,value)
        if auraTypes[entry.type] then entry.type=AuraKind(auraTypes[entry.type].unit,value=="debuff")end
    end)
    filter:SetPoint("TOPLEFT",285,-34)
    local equipmentSlots={}
    for slot=1,19 do
        local name=({"HEADSLOT","NECKSLOT","SHOULDERSLOT","SHIRTSLOT","CHESTSLOT","WAISTSLOT","LEGSSLOT","FEETSLOT",
            "WRISTSLOT","HANDSSLOT","FINGER0SLOT","FINGER1SLOT","TRINKET0SLOT","TRINKET1SLOT","BACKSLOT","MAINHANDSLOT",
            "SECONDARYHANDSLOT","RANGEDSLOT","TABARDSLOT"})[slot]
        equipmentSlots[slot]={name=_G[name] or tostring(slot),path=tostring(slot)}
    end
    local equipment=Choice("装备位置",equipmentSlots,190,function(entry,value)entry.slot=tonumber(value)end)
    equipment:SetPoint("TOPLEFT",160,-34)
    local fixedAuraLabels={}
    for _,field in ipairs({{"监控类型","Buff/Debuff",0},{"单位","玩家",160},{"类型","Buff",285}})do
        for i,label in ipairs({field[1],field[2]})do
            local text=W.Label(panel,label)
            text:SetPoint("TOPLEFT",field[3],i==1 and -34 or -56)
            fixedAuraLabels[#fixedAuraLabels+1]=text
        end
    end

    local icon=CreateFrame("Button",nil,panel);icon:SetSize(26,26);icon:SetPoint("TOPLEFT",0,-92)
    icon.texture=icon:CreateTexture(nil,"ARTWORK");icon.texture:SetAllPoints()
    local edit=W.Edit(panel,220);panel.edit=edit
    edit:SetMaxLetters(128);edit:SetTextInsets(6,6,0,0);edit:SetPoint("LEFT",icon,"RIGHT",8,0)
    W.NamedInput(edit,"spell")
    local placeholder=W.Label(edit,"输入监控技能名或ID",11);placeholder:SetPoint("LEFT",6,0);placeholder:SetTextColor(.5,.5,.5)
    local function RefreshIcon()
        local entry=panel.entry
        local value=S.Input(W.InputValue(edit))
        local name,id,texture
        if entry and entry.type=="equipment" then
            id,name,texture=M.PlayerOtherMonitor.Item(entry.slot or 13)
        elseif panel.owner and panel.owner.id=="receivedBuffs" then
            name,id,texture=M.RaidBuffMonitor.ResolveName(value)
            if value~="" and not id then M.RaidBuffMonitor.RequestBuffName(value)end
        else name,id,texture=MonitorSpellInfo(value);id=tonumber(value) or id end
        if entry and value==entry.value then
            local selected,selectedIcon=S.SelectedSpell(entry)
            if selected then name,id,texture=M.PetBuffs.SpellInfo(selected),selected,selectedIcon end
        end
        icon.texture:SetTexture(M:TextureFile(texture or 134400))
        W.SetIconTooltip(icon,not icon.menu and name and {name=name,id=id,icon=texture,slot=entry and entry.slot} or nil,
            entry and entry.type=="equipment" and "item" or "spell")
        placeholder:SetShown(edit:GetText()=="")
    end
    icon:SetScript("OnEnter",function()
        local owner,entry=panel.owner,panel.entry
        if not S.CanSelectSpell(entry) or not M:CanEdit() or icon.menu then return end
        local value=S.Input(W.InputValue(edit))
        local candidates,name=S.SpellChoices(value)
        if #candidates==0 then return end
        if GameTooltip:IsOwned(icon)then GameTooltip:Hide()end
        local items={{name=M:T("默认"),path=0,tooltip="按输入内容自动匹配法术。"}}
        for _,candidate in ipairs(candidates)do
            local source=candidate.source and (" · "..candidate.source) or ""
            items[#items+1]={name=name..source.." · ID "..candidate.id,path=candidate.id,
                icon=candidate.icon,spellLine=candidate.rank and candidate.line or nil,
                tooltip="选择此法术并跟随同一法术的等级。"}
        end
        local activeID=(value==entry.value and S.SelectedSpell(entry)) or 0
        W.MediaMenu(icon,items,"choice",activeID,function(item)
            Flush()
            if Editable(owner,entry) and panel.entry==entry and entry.value==value then
                entry.selectedSpellID=item.path>0 and item.path or nil
                entry.selectedSpellLine=item.spellLine
                M:Commit()
            end
        end,nil,{hover=true,width=325})
    end)
    edit:HookScript("OnTextChanged",function()
        if icon.menu then icon.menu:Hide()end
        RefreshIcon()
    end)
    edit:SetScript("OnEditFocusGained",function(self)self.owner,self.entry=panel.owner,panel.entry end)
    edit:SetScript("OnEditFocusLost",function(self)
        local owner,entry=self.owner,self.entry;self.owner,self.entry=nil,nil
        if Editable(owner,entry) and not IsBlizzardImport(entry)then
            local value=S.Input(W.InputValue(self))
            if value~=entry.value then
                entry.value=value
                entry.blizzardCooldownID,entry.selectedSpellID,entry.selectedSpellLine=nil,nil,nil
                M:Commit()
            end
        end
    end)
    edit:SetScript("OnEnterPressed",function(self)self:ClearFocus()end)
    edit:SetScript("OnEscapePressed",function(self)
        if self.entry then W.SetInputValue(self,self.entry.value)end
        self:ClearFocus()
    end)
    edit:HookScript("OnHide",function(self)self:ClearFocus()end)
    local code=W.Button(panel,"编辑代码",100,function()
        Flush()
        if Editable(panel.owner,panel.entry)then M.CustomMonitor.OpenEditor(panel.owner,panel.entry)end
    end)
    code:SetPoint("LEFT",edit,"RIGHT",10,0)

    local function EntryCheck(label,key,y)
        local check=W.Check(panel,label,function(value)Update(function(entry)entry[key]=not not value end)end)
        check:SetPoint("TOPLEFT",-4,y-34)
        return check
    end
    local onlyWhenTriggered=EntryCheck("仅触发时显示","onlyWhenTriggered",-96)
    local auraFirst=EntryCheck("先显示Buff/Debuff计时，结束后显示冷却计时","auraBeforeCooldown",-129)
    local glow=EntryCheck("触发发光","triggerGlow",-129)
    local maxGlow=W.Check(panel,"最大层数发光",function(value)
        Update(function(entry)
            entry.maxStackGlow=value==true
            if value and TracksStacks(entry) and (entry.maxStacks or 0)<2 then entry.maxStacks=2 end
        end)
    end)
    local reverse=EntryCheck("反转褪色效果","reverseDisplay",-195)
    local onlyMine=EntryCheck("只来源于自己","onlyMine",-228)
    local function GlowColor(check,key)
        local owner,entry
        local swatch=W.ColorSwatch(panel,function(color)
            if Editable(owner,entry)then entry[key]=M.Copy(color);M:Commit()end
        end)
        swatch:SetPoint("LEFT",check.label,"RIGHT",12,0)
        local open=swatch:GetScript("OnClick")
        swatch:SetScript("OnClick",function(button)
            Flush()
            owner,entry=panel.owner,panel.entry
            if Editable(owner,entry)then open(button)end
        end)
        return swatch
    end
    local triggerColor=GlowColor(glow,"triggerGlowColor")
    local stackColor=GlowColor(maxGlow,"maxStackGlowColor")
    local stackLimit=W.SpinBox(panel,112,2,999,1)
    stackLimit:SetPoint("LEFT",stackColor,"RIGHT",16,0)
    stackLimit:SetHoverTooltip("光环层数","最大层数发光")
    stackLimit:SetScript("OnValueChanged",function(self,value)
        if not self.updating then Update(function(entry)entry.maxStacks=value end)end
    end)
    local playSound=EntryCheck("播放声音","soundEnabled",-261)
    local function ShareCustomSkill(mode)
        Flush()
        local owner,entry=panel.owner,panel.entry
        if Editable(owner,entry) and entry.type=="custom" then
            M:ShowConfigStringDialog(mode,nil,{owner=owner,entry=entry})
        end
    end
    local customExport=W.Button(panel,"导出配置",150,function()ShareCustomSkill("export")end)
    local customImport=W.Button(panel,"导入配置",150,function()ShareCustomSkill("import")end)
    W.SetControlTooltip(customExport,"导出配置",function()return M:SettingTooltip("导出自定义图标配置")end)
    W.SetControlTooltip(customImport,"导入配置",function()return M:SettingTooltip("导入自定义图标配置")end)
    customImport:SetPoint("LEFT",customExport,"RIGHT",8,0)
    local function VisibilityCheck(label,key)
        return W.VisibilityCheck(panel,label,function()
            return panel.entry and panel.entry[key]
        end,function(state)
            Update(function(entry)entry[key]=state end)
        end)
    end
    local combatVisibility=VisibilityCheck("仅战斗时显示","combatVisibility")
    local bossVisibility=VisibilityCheck("仅首领战时显示","bossVisibility")
    local when=Choice("播放时机",{{name="触发开始时播放",path="start"},{name="触发结束时播放",path="finish"}},208,
        function(entry,value)entry.soundWhen=value end)
    when:SetPoint("TOPLEFT",0,-325)
    local sound=Choice("音效",M.PlayerOtherMonitor.Sounds,270,function(entry,value)entry.sound=value end)
    sound:SetPoint("TOPLEFT",0,-379)
    local hear=W.Button(panel,"试听",72,function()
        Flush()
        if Editable(panel.owner,panel.entry)then M.PlayerOtherMonitor.Play(panel.entry)end
    end)
    hear:SetPoint("LEFT",sound,"RIGHT",12,-11)
    local soundLabel=W.Label(panel,"声音文件路径",11);soundLabel:SetPoint("TOPLEFT",0,-430)
    local soundInput=W.Edit(panel,340);panel.soundInput=soundInput
    soundInput:SetPoint("TOPLEFT",0,-447);soundInput:SetMaxLetters(512);soundInput:SetTextInsets(6,6,0,0)
    soundInput:SetScript("OnEditFocusGained",function(self)
        self.owner,self.entry=panel.owner,panel.entry
        self.field=self.entry and (self.entry.sound=="id" and "soundID" or "soundPath")
    end)
    soundInput:SetScript("OnEditFocusLost",function(self)
        local owner,entry,key=self.owner,self.entry,self.field
        self.owner,self.entry,self.field=nil,nil,nil
        if key and Editable(owner,entry)then
            local value=S.Input(self:GetText())
            if (entry[key] or "")~=value then entry[key]=value;M:Commit()end
        end
    end)
    soundInput:SetScript("OnEnterPressed",function(self)self:ClearFocus()end)
    soundInput:SetScript("OnEscapePressed",function(self)
        if self.entry then self:SetText(self.entry[self.field] or "")end
        self:ClearFocus()
    end)
    panel:SetScript("OnHide",function()
        Flush()
        for _,button in ipairs({kind,unit,filter,equipment,when,sound,icon})do if button.menu then button.menu:Hide()end end
    end)
    function panel:RefreshSettings(owner)
        local width=e.props:GetWidth()
        share:SetWidth(width);export:SetWidth((width-8)/2);import:SetWidth((width-8)/2)
        imports:SetWidth(width);appearance:SetWidth(width)
        for key,check in pairs(imports.blizzardSyncChecks or {})do check:SetChecked(S.BlizzardSyncEnabled(key,owner.id))end
        for key,control in pairs(globals)do
            control.updating=true
            if skillNumeric[key]then control:SetValue(owner[key] or skillNumeric[key][3])
            else control:SetChecked(SkillChecked(owner,key))end
            control.updating=false
        end
    end
    function panel:Refresh(owner,entry)
        self.owner,self.entry=owner,entry
        local aura=auraTypes[entry.type]
        local combined=effectTypes[entry.type]
        local isEquipment=entry.type=="equipment"
        local fixedAura=owner.id=="receivedBuffs"
        local imported=IsBlizzardImport(entry)
        kind:SetShown(not fixedAura and not imported)
        importedCaption:SetShown(imported)
        importedValue:SetShown(imported)
        if imported then importedValue:SetText(S.SupportsBlizzardCooldowns() and "跟随暴雪CDM" or "法术冷却")end
        for _,label in ipairs(fixedAuraLabels)do label:SetShown(fixedAura)end
        kind:SetValue((aura or combined) and "aura" or entry.type=="blizzard" and "cooldown" or entry.type)
        unit:SetShown(not fixedAura and (aura~=nil or combined~=nil))
        filter:SetShown(not fixedAura and (aura~=nil or combined~=nil))
        if aura or combined then
            local category=aura or auraTypes[combined]
            unit:SetValue(category.unit)
            filter:SetValue((Harmful(entry) or combined=="debuff") and "debuff" or "buff")
        end
        equipment:SetShown(isEquipment);equipment:SetValue(tostring(entry.slot or 13))
        code:SetShown(entry.type=="custom")
        if isEquipment then
            local _,name=M.PlayerOtherMonitor.Item(entry.slot or 13)
            W.SetInputValue(edit,name or M:T("未装备"));edit:Disable()
        elseif imported then
            W.SetInputValue(edit,entry.value);edit:Disable()
        else
            edit:Enable()
            if not edit:HasFocus()then W.SetInputValue(edit,entry.value)end
        end
        RefreshIcon()
        onlyWhenTriggered:SetChecked(entry.onlyWhenTriggered==true)
        local showAuraFirst=entry.type=="cooldown"
        auraFirst:SetShown(showAuraFirst);auraFirst:SetChecked(entry.auraBeforeCooldown~=false)
        local auraRow=showAuraFirst and 33 or 0
        glow:SetPoint("TOPLEFT",-4,-163-auraRow)
        local showStacks=TracksStacks(entry)
        local stackRow=showStacks and 33 or 0
        maxGlow:SetPoint("TOPLEFT",-4,-196-auraRow)
        reverse:SetPoint("TOPLEFT",-4,-196-auraRow-stackRow)
        glow:SetChecked(TriggerGlowEnabled(entry))
        maxGlow:SetShown(showStacks);stackColor:SetShown(showStacks)
        maxGlow:SetChecked(entry.maxStackGlow==true)
        stackLimit:SetShown(showStacks and entry.maxStackGlow==true)
        stackLimit.updating=true
        stackLimit:SetValue(math.max(2,entry.maxStacks or 2))
        stackLimit.updating=false
        triggerColor:SetColor(entry.triggerGlowColor or whiteGlow)
        stackColor:SetColor(entry.maxStackGlowColor or whiteGlow)
        reverse:SetChecked(entry.reverseDisplay==true)
        local showSource=not fixedAura and (aura~=nil or combined~=nil
            or (entry.type=="blizzard" and entry.blizzardCategory=="TrackedBuff"))
        onlyMine:SetShown(showSource)
        onlyMine:SetPoint("TOPLEFT",-4,-229-auraRow-stackRow)
        onlyMine:SetChecked(entry.onlyMine~=false)
        local soundEnabled=entry.soundEnabled==true
        local selectedSound=entry.sound or "kit:8960"
        local extended=soundEnabled and (selectedSound=="id" or selectedSound=="custom")
        playSound:SetChecked(soundEnabled)
        -- Pull the sound row up for entries without the aura-source checkbox.
        local offset=(showSource and 0 or 33)-auraRow+(33-stackRow)
        combatVisibility:SetPoint("TOPLEFT",-4,-295+offset)
        bossVisibility:SetPoint("TOPLEFT",-4,-328+offset)
        playSound:SetPoint("TOPLEFT",-4,-361+offset)
        combatVisibility:SetVisibilityState(entry.combatVisibility)
        bossVisibility:SetVisibilityState(entry.bossVisibility)
        when:SetPoint("TOPLEFT",0,-391+offset);sound:SetPoint("TOPLEFT",0,-445+offset)
        soundLabel:SetPoint("TOPLEFT",0,-496+offset);soundInput:SetPoint("TOPLEFT",0,-513+offset)
        when:SetShown(soundEnabled);sound:SetShown(soundEnabled);hear:SetShown(soundEnabled)
        soundLabel:SetShown(extended);soundInput:SetShown(extended)
        if soundEnabled then when:SetValue(entry.soundWhen or "start");sound:SetValue(selectedSound)end
        if extended then
            soundLabel:SetText(M:T(selectedSound=="id" and "音效ID" or "声音文件路径"))
            if not soundInput:HasFocus()then
                soundInput:SetText(entry[selectedSound=="id" and "soundID" or "soundPath"] or "")
            end
        end
        local height=(extended and 548 or (soundEnabled and 496 or 399))-offset
        local shareCustom=entry.type=="custom" and not fixedAura
        customExport:SetShown(shareCustom);customImport:SetShown(shareCustom)
        if shareCustom then
            customExport:SetPoint("TOPLEFT",0,5-height)
            height=height+34
        end
        return height
    end
end
