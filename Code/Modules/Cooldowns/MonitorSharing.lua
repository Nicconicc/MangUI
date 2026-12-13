local _,M=...
local H={};M.MonitorSharing=H
local S=M.PlayerSkillMonitor
local definitions={
    raidVulnerability={api=M.RaidVulnerability,shared="raidVulnerabilityShared",profiles="raidVulnerabilityByClass",class="raidVulnerabilityClass",list="raidVulnerability",own="classVulnerabilities",save="SaveRaidVulnerabilityClass",ensure="EnsureRaidVulnerability"},
    raidBuffs={api=M.RaidBuffMonitor,shared="raidBuffsShared",profiles="raidBuffsByClass",class="raidBuffsClass",list="raidBuffs",own="classBuffs",ensure="EnsureRaidBuffMonitor"},
    commonItems={api=M.CommonItems,shared="commonItemsShared",profiles="commonItemsByClass",class="commonItemsClass",list="commonItems",own="classItems",ensure="EnsureCommonItems"},
}
local characterIDs={"commonItems","raidBuffs"}
function H.IsCharacterMonitor(id)return id=="commonItems"or id=="raidBuffs"end
local function CurrentClass()
    local _,class=M.RaidBuffMonitor.Safe(UnitClass,"player")
    return S.ValidClass(class)and class
end
local function Configured(d,entry)
    if d.list=="raidVulnerability"then return d.api.HasSpell(entry)end
    local kind=d.api.Kind(entry)
    return kind=="equipment"or (d.list=="raidBuffs"and kind~="buff")
        or entry.value~=""or (entry.alternative or "")~=""or (entry.createSpell or "")~=""
end
local function EntryKey(d,entry)
    local parts={}
    local defaultSlot=d.list=="raidBuffs"and "main"or 13
    for _,value in ipairs({d.api.Kind(entry),d.api.Unit and d.api.Unit(entry) or "",entry.value,entry.createSpell or "",tostring(entry.slot or defaultSlot)})do parts[#parts+1]=#value..":"..value end
    if d.list=="raidVulnerability"then
        for _,value in ipairs(d.api.Alternatives(entry))do
            if value~=""then parts[#parts+1]=#value..":"..value end
        end
    else
        local value=entry.alternative or "";parts[#parts+1]=#value..":"..value
    end
    return table.concat(parts,"|")
end
function H.AddClassEntries(d,result,entries,class)
    local index={};for _,entry in ipairs(result)do index[EntryKey(d,entry)]=entry end
    for _,entry in ipairs(entries or {})do if Configured(d,entry)then
        local key=EntryKey(d,entry);local prior=index[key]
        if prior then prior.classes=M.RaidBuffMonitor.ClassMask(prior);prior.classes[class]=true
        else local copy=M.Copy(entry);copy.classes={[class]=true};result[#result+1]=copy;index[key]=copy end
    end end
end
function H.Unify(d,shared,profiles)
    local entries=M.Copy(shared or {})
    for _,entry in ipairs(entries)do entry.classes=M.RaidBuffMonitor.ClassMask(entry)end
    for _,info in ipairs(M.RaidBuffMonitor.classes)do H.AddClassEntries(d,entries,profiles and profiles[info[1]],info[1])end
    return entries
end
function H.SaveUnified(id)
    local d=definitions[id];local db=M.db;local group=db and d.api.Group(db.design);if not group then return end
    if d.api.ValidEntries(group[d.list])then db[d.shared]=M.Copy(group[d.list])end
    group[d.own]={};db[id.."Unified"]=true;db[d.profiles]={};db[d.class]=CurrentClass()or db[d.class]
end
function H.BindUnified(id)
    local d=definitions[id];local db=M.db;local group=d.api.Group(db.design);if not group then return end
    if not db[id.."Unified"]then
        local shared=d.api.ValidEntries(db[d.shared])and db[d.shared]or group[d.list]
        local profiles=d.api.ValidProfiles(db[d.profiles])and M.Copy(db[d.profiles])or {}
        local previous=S.ValidClass(db[d.class])and db[d.class]or CurrentClass()
        if previous and d.api.ValidEntries(group[d.own])then
            local configured=false;for _,entry in ipairs(group[d.own])do if Configured(d,entry)then configured=true;break end end
            if configured or not profiles[previous]then profiles[previous]=M.Copy(group[d.own])end
        end
        db[id.."LegacyBackup"]=db[id.."LegacyBackup"]or {shared=M.Copy(shared),profiles=M.Copy(profiles)}
        db[d.shared]=H.Unify(d,shared,profiles);db[id.."Unified"]=true
    end
    group[d.list]=M.Copy(d.api.ValidEntries(db[d.shared])and db[d.shared]or group[d.list]);group[d.own]={}
    H.SaveUnified(id)
end
function H.ImportUnified(id,config)
    local d=definitions[id];local db=M.db;local group=d.api.Group(db.design)
    db[d.shared]=M.Copy(config[d.shared]or group[d.list]);db[d.profiles]=M.Copy(config[d.profiles]or {})
    db[d.class]=config[d.class]or CurrentClass();db[id.."Unified"]=config[id.."Unified"]==true
    H.BindUnified(id)
end
local characterSettings={
    enabled="boolean",alpha="number",scale="number",scaleReference="number",hideWithoutTarget="boolean",raidOnly="boolean",
    growthDirection="string",skillIconScale="number",skillIconSpacing="number",showGuideLines="boolean",showGuideText="boolean",
    guideLineLength="number",guideHorizontalLength="number",guideOpacity="number",guideFontSize="number",
    guideFontPath="string",guideText="string",
}
local function CopySettings(from,to)
    for key in pairs(characterSettings)do to[key]=from[key] end
    return to
end
local function EntriesForCharacter(entries)
    local class=CurrentClass()
    local result={}
    for _,entry in ipairs(entries or {})do
        if M.RaidBuffMonitor.ForClass(entry,class)then
            local copy=M.Copy(entry);copy.classes=nil;result[#result+1]=copy
        end
    end
    return result
end
local function LegacyEntries(id,d,config,group)
    local shared=d.api.ValidEntries(config[d.shared])and config[d.shared]or group[d.list]
    if config[id.."Unified"] then return shared end
    local profiles=d.api.ValidProfiles(config[d.profiles])and M.Copy(config[d.profiles])or {}
    local previous=S.ValidClass(config[d.class])and config[d.class]or CurrentClass()
    if previous and d.api.ValidEntries(group[d.own]) then
        local configured=false
        for _,entry in ipairs(group[d.own])do if Configured(d,entry)then configured=true;break end end
        if configured then profiles[previous]=group[d.own] end
    end
    return next(profiles) and H.Unify(d,shared,profiles) or shared
end
local function CharacterMonitorData(d,group,entries)
    return {entries=EntriesForCharacter(entries or group[d.list]),settings=CopySettings(group,{})}
end
local function LoadCharacterMonitor(d,group,data)
    if type(data.settings)=="table"then CopySettings(data.settings,group) end
    group[d.list]=EntriesForCharacter(data.entries)
    group[d.own]=nil
end
local function RemoveLegacyFields(d,group)
    for _,entry in ipairs(group[d.list])do
        if entry.classes~=nil then
            group[d.list]=EntriesForCharacter(group[d.list])
            break
        end
    end
    group[d.own]=nil
end
local accountDB,accountGroups,boundProfile,boundTalent
local function SameCharacterStore()
    return boundProfile~=nil and accountDB==M.db and M.characterDB==MangUICharacterDB
        and M.characterDB and M.characterDB.sharedDesign==boundProfile
end
function H.CharacterMonitorsBound()
    return SameCharacterStore() and boundTalent==S.TalentContext()
end
local function TalentData(store,talent)
    local spec=talent:match("^(spec:%d+):loadout:%d+$")
    return store.profiles[talent] or (spec and store.profiles[spec])
end
function H.BindCharacterMonitors(imported)
    if not CurrentClass() or not S.CurrentCharacter()then return end
    local db=M.db
    local profile=M.DisplayModes.CharacterProfile(S.InitCharacterStore())
    local talent=S.TalentContext()
    if not imported and boundTalent~=talent then H.SaveCharacterMonitors() end
    if accountDB~=db then
        accountDB=db;accountGroups={}
        -- Freeze the account defaults so each character can migrate on first login.
        for _,id in ipairs(characterIDs)do
            local d=definitions[id]
            accountGroups[id]={design=M.Copy(d.api.Group(db.design)),moduleDefaults=M.Copy(d.api.Group(db.moduleDefaults))}
        end
    end
    profile.talentMonitors=type(profile.talentMonitors)=="table"and profile.talentMonitors or {}
    for _,id in ipairs(characterIDs)do
        local d=definitions[id]
        M[d.ensure](M,db.design);M[d.ensure](M,db.moduleDefaults)
        local group,defaults=d.api.Group(db.design),d.api.Group(db.moduleDefaults)
        local store=profile.talentMonitors[id]
        if type(store)~="table" or type(store.profiles)~="table" then
            -- Keep the old character list as the seed for every new talent.
            local template=M.Copy(profile.monitors[id])
            if type(template)~="table" or not d.api.ValidEntries(template.entries) then
                local source=accountGroups[id].design or group
                template=CharacterMonitorData(d,source,LegacyEntries(id,d,db,source))
            end
            if type(template.defaults)~="table" or not d.api.ValidEntries(template.defaults.entries) then
                template.defaults=CharacterMonitorData(d,accountGroups[id].moduleDefaults or defaults)
            end
            store={template=template,profiles={}}
            profile.talentMonitors[id]=store
        end
        local incoming=imported and imported.talentMonitorSettings and imported.talentMonitorSettings[id]
        if incoming then
            store.template=M.Copy(incoming.template)
            for key,data in pairs(incoming.profiles)do store.profiles[key]=M.Copy(data)end
        end
        local data=TalentData(incoming or store,talent)
        if imported and (not incoming or not data) then
            -- Older strings and unmatched receiving loadout IDs use the exported visible list.
            data=CharacterMonitorData(d,group,LegacyEntries(id,d,imported,group))
            data.defaults=CharacterMonitorData(d,defaults)
        end
        data=data or store.template
        LoadCharacterMonitor(d,group,data)
        LoadCharacterMonitor(d,defaults,data.defaults)
        M[d.ensure](M,db.design);M[d.ensure](M,db.moduleDefaults)
    end
    boundProfile,boundTalent=profile,talent
    H.SaveCharacterMonitors()
    return true
end
function H.SaveCharacterMonitors()
    -- UI edits made before the talent event is handled belong to the still-loaded profile.
    if not SameCharacterStore() then return end
    local db=M.db
    for _,id in ipairs(characterIDs)do
        local d=definitions[id]
        local group,defaults=d.api.Group(db.design),d.api.Group(db.moduleDefaults)
        if group and d.api.ValidEntries(group[d.list]) and defaults and d.api.ValidEntries(defaults[d.list])then
            RemoveLegacyFields(d,group);RemoveLegacyFields(d,defaults)
            boundProfile.talentMonitors[id].profiles[boundTalent]={
                entries=M.Copy(group[d.list]),settings=CopySettings(group,{}),
                defaults={entries=M.Copy(defaults[d.list]),settings=CopySettings(defaults,{})},
            }
        end
    end
end
local function ValidMonitorData(d,data)
    if type(data)~="table" or not d.api.ValidEntries(data.entries) or type(data.settings)~="table" then return false end
    for key,value in pairs(data.settings)do
        if type(value)~=characterSettings[key] then return false end
    end
    local s=data.settings
    return (s.scale==nil or s.scale>0 and s.scale<=10)
        and (s.scaleReference==nil or s.scaleReference>0 and s.scaleReference<=100)
        and (s.alpha==nil or s.alpha>=0 and s.alpha<=1)
end
local function ValidTalentData(d,data)
    return ValidMonitorData(d,data) and ValidMonitorData(d,data.defaults)
end
local function CopyTalentData(data)
    return {entries=M.Copy(data.entries),settings=CopySettings(data.settings,{}),
        defaults={entries=M.Copy(data.defaults.entries),settings=CopySettings(data.defaults.settings,{})}}
end
function H.CleanTalentSettings(settings)
    if type(settings)~="table"then return end
    local result={}
    for id,store in pairs(settings)do
        if not H.IsCharacterMonitor(id) or type(store)~="table" or type(store.profiles)~="table" then return end
        local d=definitions[id]
        if not ValidTalentData(d,store.template)then return end
        local clean={profiles={},template=CopyTalentData(store.template)}
        for talent,data in pairs(store.profiles)do
            if not S.ValidTalentKey(talent) or not ValidTalentData(d,data)then return end
            clean.profiles[talent]=CopyTalentData(data)
        end
        result[id]=clean
    end
    return result
end
function H.ExportTalentSettings()
    if SameCharacterStore() then return boundProfile.talentMonitors end
end
function H.RestoreAccountMonitorGroups(snapshot)
    if accountDB~=M.db then return end
    for _,id in ipairs(characterIDs)do
        local d=definitions[id]
        for _,key in ipairs({"design","moduleDefaults"})do
            local group=d.api.Group(snapshot[key]);local legacy=accountGroups[id][key]
            if group and legacy then
                CopySettings(legacy,group)
                group[d.list],group[d.own]=M.Copy(legacy[d.list]),M.Copy(legacy[d.own])
            end
        end
    end
end
function H.BuildClassControls(row,flush,editable)
    local W=M.Widgets;local I=M.RaidBuffMonitor
    row.classLabel=W.Label(row,"职业加载",12);row.classLabel:SetPoint("TOPLEFT",0,-105)
    row.classLabel:SetWidth(92);row.classLabel:SetHeight(18);row.classLabel:SetWordWrap(false)
    row.classButtons={}
    for _,info in ipairs(I.AvailableClasses())do
        local button=CreateFrame("Button",nil,row);button:SetSize(24,24)
        button.classToken=info[1];button.classInfo=info;row.classButtons[#row.classButtons+1]=button
        button.icon=button:CreateTexture(nil,"ARTWORK");button.icon:SetSize(23.04,23.04);button.icon:SetPoint("CENTER")
        button.icon:SetAtlas("UI-HUD-MicroMenu-Communities-Icon-Notification",false);button.icon:SetDesaturated(true)
        button:SetHighlightTexture("Interface\\Buttons\\UI-Common-MouseHilight","ADD")
        button:SetScript("OnClick",function(self)
            flush();if editable()then
                local enabled=I.ForClass(row.entry,self.classToken)
                row.entry.classes=I.ClassMask(row.entry);row.entry.classes[self.classToken]=not enabled;M:Commit()
            end
        end)
        button:SetScript("OnEnter",function(self)
            GameTooltip:SetOwner(self,"ANCHOR_RIGHT");GameTooltip:SetText(M:EffectiveLanguage()=="zhCN"and self.classInfo[2]or self.classInfo[3],1,1,1);GameTooltip:Show()
        end)
        button:SetScript("OnLeave",function()GameTooltip:Hide()end)
    end
end
function H.RefreshClassControls(row,entry,width,y)
    y=y or -102
    row.classLabel:ClearAllPoints();row.classLabel:SetPoint("TOPLEFT",0,y-3)
    local I=M.RaidBuffMonitor;local step=math.min(28,math.max(18,(width-96)/#row.classButtons))
    for index,button in ipairs(row.classButtons)do
        button:ClearAllPoints();button:SetPoint("TOPLEFT",96+(index-1)*step,y);button:SetWidth(math.min(24,step))
        local info=button.classInfo;local color=RAID_CLASS_COLORS and RAID_CLASS_COLORS[button.classToken];local enabled=I.ForClass(entry,button.classToken)
        if enabled then
            local r,g,b=color and color.r or info[4],color and color.g or info[5],color and color.b or info[6]
            button.icon:SetVertexColor(math.min(1,r*1.08),math.min(1,g*1.08),math.min(1,b*1.08),1)
        else button.icon:SetVertexColor(.78,.78,.78,.1)end
        button.selected=enabled
    end
end

function H.BuildAppearance(e,parent,Row)
    local W,S=M.Widgets,M.PlayerSkillMonitor
    local heading=CreateFrame("Frame",nil,parent)
    heading:SetSize(470,29);heading.propertyLayoutWidth=470
    W.SettingsSectionTitle(heading,"外观与显示",-8)
    Row(29,{{heading,0,0}},{},"monitorAppearance")
    e.monitorAppearanceHeading=heading
    local controls={}
    e.monitorIconSliders={}
    for index,option in ipairs({{"图标缩放","skillIconScale",.05},{"图标间距","skillIconSpacing",1}})do
        local label,key,step=option[1],option[2],option[3]
        local limits=S.IconLimits[key]
        local caption=W.Label(parent,label)
        local slider=W.SpinBox(parent,205,limits[1],limits[2],step)
        slider:SetHoverTooltip(label)
        slider:SetScript("OnValueChanged",function(self,value)
            local group=M.byID[M.selection]
            if not self.updating and group and group.skillIconScale and M:CanEdit() then
                group[key]=value;M:Commit()
            end
        end)
        local x=(index-1)*250
        controls[#controls+1]={caption,x,0}
        controls[#controls+1]={slider,x+12,-22}
        e.monitorIconSliders[key]=slider
    end
    Row(53,controls,{},"monitorIconAppearance")
end

function H.RefreshAppearance(e,group)
    e.monitorAppearanceHeading:SetWidth(e.props:GetWidth())
    if not group.skillIconScale then return end
    for key,slider in pairs(e.monitorIconSliders)do
        slider.updating=true
        slider:SetValue(group[key] or M.PlayerSkillMonitor.IconLimits[key][3])
        slider.updating=nil
    end
end
function H.Scope(scope)
    if type(scope)~="string"then return end
    for id in pairs(definitions)do
        if scope==id or scope==id.."All"or scope==id.."Class"then return id,scope==id.."All"end
    end
end
function H.Encode(prefix,config)
    local ok,result=pcall(function()
        local serializer,deflate=LibStub("LibSerialize"),LibStub("LibDeflate")
        local payload=serializer:Serialize(config);if #payload>2000000 then return end
        local text=prefix..string.format("%08X",deflate:Adler32(payload))..":"..deflate:EncodeForPrint(deflate:CompressDeflate(payload,{level=1}))
        if #text<=200000 then return text end
    end)
    return ok and result or nil
end
function H.Decode(prefix,input)
    if type(input)~="string"or #input>400000 then return end
    local text=input:gsub("%s+","");if #text>200000 or text:sub(1,#prefix)~=prefix then return end
    local sum,encoded=text:sub(#prefix+1):match("^([0-9A-Fa-f]+):(.+)$");if not sum or #sum~=8 then return end
    local ok,result=pcall(function()
        local serializer,deflate=LibStub("LibSerialize"),LibStub("LibDeflate");local packed=deflate:DecodeForPrint(encoded)
        if not packed then return end
        local payload,remaining=deflate:DecompressDeflate(packed)
        if not payload or remaining~=0 or #payload>2000000 or string.format("%08X",deflate:Adler32(payload))~=sum:upper()then return end
        local valid,config=serializer:Deserialize(payload);if valid then return config end
    end)
    return ok and result or nil
end
local customSkillPrefix="!MUCS1:"
local invalidConfig="配置字符串无效或已损坏，请检查是否完整复制。"
local function CustomSkillIndex(context)
    local owner,entry=context.owner,context.entry
    if not owner or (owner.id~="playerSkillMonitor" and owner.id~="playerSkillMonitor2")
        or M.byID[owner.id]~=owner or not entry or entry.type~="custom" then return end
    return S.EntryIndex(owner,entry)
end
local function CleanCustomSkill(entry)
    if type(entry)~="table" or entry.type~="custom" or not S.ValidEntries({entry}) then return end
    local clean={}
    for key,value in pairs(entry)do
        if type(value)=="table" then clean[key]={value[1],value[2],value[3],value[4]}
        else clean[key]=value end
    end
    M.CustomMonitor.Defaults(clean)
    if M.CustomMonitor.Syntax(clean) then return clean end
end
function H.ExportCustomSkill(context)
    if not CustomSkillIndex(context) then return end
    local entry=CleanCustomSkill(context.entry)
    if entry then return H.Encode(customSkillPrefix,{format=1,entry=entry}) end
end
function H.ApplyCustomSkill(input,context)
    if not M:CanEdit() then return false,"战斗中暂不能修改布局，脱战后即可编辑。" end
    local index=CustomSkillIndex(context)
    local owner,previous=context.owner,context.entry
    if not index or M.selection~=owner.id or M.editor.skillEntry~=previous then
        return false,M:SettingTooltip("自定义图标已切换")
    end
    local config=H.Decode(customSkillPrefix,input)
    local entry=type(config)=="table" and config.format==1 and CleanCustomSkill(config.entry)
    if not entry then return false,invalidConfig end
    owner.monitors[index]=entry
    M.editor.skillEntry=entry
    local ok,err=pcall(M.Commit,M)
    if not ok then
        owner.monitors[index]=previous
        M.editor.skillEntry=previous
        M:SavePlayerSkillMonitorClass()
        M:Report("Import custom skill",err)
        return false,M:SettingTooltip("自定义图标导入失败")
    end
    return true
end
local function Clean(config)
    if type(config)~="table"then return end
    local d=definitions[config.module];if not d then return end
    if config.format==3 and H.IsCharacterMonitor(config.module)then
        if not d.api.ValidEntries(config.entries) or config.scope~=nil or config.class~=nil then return end
        local entries=M.Copy(config.entries)
        for _,entry in ipairs(entries)do if entry.classes~=nil then return end end
        return {format=3,module=config.module,entries=entries}
    end
    if config.format==2 then
        if not d.api.ValidEntries(config.entries)then return end
        if config.scope=="class"then if not S.ValidClass(config.class)then return end
        elseif config.scope~="all"or config.class~=nil then return end
        local entries=M.Copy(config.entries)
        for _,entry in ipairs(entries)do entry.classes=config.scope=="class"and {[config.class]=true}or M.RaidBuffMonitor.ClassMask(entry)end
        return {format=2,module=config.module,scope=config.scope,class=config.class,entries=entries}
    end
    if config.format~=1 or not d.api.ValidProfiles(config.profiles)then return end
    if config.scope=="class"then
        if not S.ValidClass(config.class)or config.profiles[config.class]==nil or config.shared~=nil then return end
        for class in pairs(config.profiles)do if class~=config.class then return end end
        local entries={};H.AddClassEntries(d,entries,config.profiles[config.class],config.class)
        return {format=2,module=config.module,scope="class",class=config.class,entries=entries,legacy=true}
    elseif config.scope~="all"or config.class~=nil or not d.api.ValidEntries(config.shared)then return end
    local entries=H.Unify(d,config.shared,config.profiles);if not d.api.ValidEntries(entries)then return end
    return {format=2,module=config.module,scope="all",entries=entries}
end
function M:ExportMonitorString(id,all)
    local d=definitions[id];if not d then return end
    if H.IsCharacterMonitor(id)then
        local group=d.api.Group(self.db.design)
        local config=group and Clean({format=3,module=id,entries=EntriesForCharacter(group[d.list])})
        return config and H.Encode("!MUM1:",config)
    end
    self[d.save](self)
    local config=Clean({format=2,module=id,scope="all",entries=self.db[d.shared]or {}})
    if config then return H.Encode("!MUM1:",config)end
end
function M:ImportMonitorString(input,id)
    local config=Clean(H.Decode("!MUM1:",input))
    if config and (not id or config.module==id)then return config end
end
function M:ApplyMonitorString(input,id)
    if not self:CanEdit()then return false,"战斗中暂不能修改布局，脱战后即可编辑。"end
    local config=self:ImportMonitorString(input,id)
    if not config then return false,"配置字符串无效或已损坏，请检查是否完整复制。"end
    local d=definitions[config.module];if d.api.FlushEditor then d.api.FlushEditor()end
    if H.IsCharacterMonitor(config.module)then
        local entries=EntriesForCharacter(config.entries)
        if config.format~=3 and (config.class and config.class~=CurrentClass() or #entries==0 and #config.entries>0)then
            return false,"旧版配置中没有当前职业的监控列表，未导入。"
        end
        local group=self.byID[config.module]
        group[d.list]=entries
        if self.editor then self.editor.skillEntry=nil end
        self[d.ensure](self,self.db.design);self:Commit();return true
    end
    self[d.save](self)
    local group=self.byID[config.module];local entries
    if config.scope=="all"then entries=M.Copy(config.entries)
    else
        entries={}
        for _,entry in ipairs(group[d.list])do
            local copy=M.Copy(entry);local was=M.RaidBuffMonitor.ForClass(copy,config.class);copy.classes=M.RaidBuffMonitor.ClassMask(copy)
            local universal=true;for _,info in ipairs(M.RaidBuffMonitor.classes)do if not copy.classes[info[1]]then universal=false;break end end
            if not(config.legacy and universal)then copy.classes[config.class]=nil end
            local enabled=false;for _,state in pairs(copy.classes)do if state then enabled=true;break end end
            if not was or enabled then entries[#entries+1]=copy end
        end
        H.AddClassEntries(d,entries,config.entries,config.class)
    end
    if not d.api.ValidEntries(entries)then return false,"配置字符串无效或已损坏，请检查是否完整复制。"end
    group[d.list]=entries;group[d.own]={}
    self[d.ensure](self,self.db.design);self:Commit();return true
end
function H.BuildControls(e,parent,id,flush)
    local W=M.Widgets;local frame=CreateFrame("Frame",nil,parent);frame:SetSize(470,56)
    frame.title=W.Label(frame,"配置分享",12);frame.title:SetPoint("CENTER",frame,"TOP",0,12);frame.title:SetTextColor(1,.82,0)
    M:SetLocaleLineHeight(frame.title,18);frame.title:SetJustifyH("CENTER")
    local left=frame:CreateTexture(nil,"ARTWORK");left:SetHeight(1);left:SetColorTexture(.5,.5,.5,.45)
    left:SetPoint("LEFT",frame,"TOPLEFT",0,12);left:SetPoint("RIGHT",frame.title,"LEFT",-8,0)
    local right=frame:CreateTexture(nil,"ARTWORK");right:SetHeight(1);right:SetColorTexture(.5,.5,.5,.45)
    right:SetPoint("LEFT",frame.title,"RIGHT",8,0);right:SetPoint("RIGHT",frame,"TOPRIGHT",0,12)
    frame.exportAll=W.Button(frame,"导出配置",150,function()flush();M:ShowConfigStringDialog("export",id.."All")end)
    frame.import=W.Button(frame,"导入配置",150,function()flush();M:ShowConfigStringDialog("import",id)end)
    if H.IsCharacterMonitor(id)then
        W.SetControlTooltip(frame.exportAll,"导出配置",function()return M:SettingTooltip("导出当前角色监控")end)
        W.SetControlTooltip(frame.import,"导入配置",function()return M:SettingTooltip("导入当前角色监控")end)
    end
    frame.buttons={frame.exportAll,frame.import}
    for _,button in ipairs(frame.buttons)do button:SetHoverTextColor(1,.82,0)end
    e[id.."Sharing"]=frame
    e.propRows[#e.propRows+1]={height=56,controls={{frame,0,0}},kinds={},key=id.."Sharing"}
end
function H.RefreshControls(e,group)
    if not definitions[group.compound]then return end
    local frame=e[group.compound.."Sharing"];if not frame then return end
    local width=e.props:GetWidth();frame:SetWidth(width)
    for index,button in ipairs(frame.buttons)do
        local w=(width-(#frame.buttons-1)*8)/#frame.buttons;button:SetWidth(w);button:ClearAllPoints();button:SetPoint("TOPLEFT",(index-1)*(w+8),-24)
    end
end
