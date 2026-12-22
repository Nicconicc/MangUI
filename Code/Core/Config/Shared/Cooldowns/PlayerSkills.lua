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

M.Packages.schema["Cooldowns/PlayerSkills"]={S=S,samples=samples,auraTypes=auraTypes,auraKinds=auraKinds,skillNumeric=skillNumeric,SkillChecked=SkillChecked,whiteGlow=whiteGlow,effectTypes=effectTypes,unsealedWrathID=unsealedWrathID,selfCastAuraDurations=selfCastAuraDurations,sealEchoes=sealEchoes,sealEchoIDs=sealEchoIDs,ExplicitSealEcho=ExplicitSealEcho,IsCombined=IsCombined,AuraFilter=AuraFilter,IsSpellIcon=IsSpellIcon,TriggerGlowEnabled=TriggerGlowEnabled,TracksStacks=TracksStacks,StackGlowThreshold=StackGlowThreshold,Readable=Readable,Number=Number,Safe=Safe,IsBlizzardImport=IsBlizzardImport,CharacterGroup=CharacterGroup,characterModules=characterModules,CharacterStore=CharacterStore,IsStarterList=IsStarterList,observed=observed,requestedSync=requestedSync}
