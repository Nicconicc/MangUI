local _,M=...
local O={};M.PlayerOtherMonitor=O
local S=M.PlayerSkillMonitor
O.types={{name="玩家Buff已找到",path="buffFound"},{name="玩家Buff未找到",path="buffMissing"},
    {name="玩家姿态",path="stance"},
    {name="目标Debuff已找到",path="debuffFound"},{name="目标Debuff未找到",path="debuffMissing"},{name="装备触发",path="equipment"},{name="自定义代码",path="custom"}}
O.slots={{name="头部",path="1"},{name="颈部",path="2"},{name="肩部",path="3"},{name="衬衣",path="4"},
    {name="胸部",path="5"},{name="腰部",path="6"},{name="腿部",path="7"},{name="脚部",path="8"},{name="手腕",path="9"},
    {name="手套",path="10"},{name="戒指1",path="11"},{name="戒指2",path="12"},{name="饰品1",path="13"},{name="饰品2",path="14"},
    {name="背部",path="15"},{name="主手",path="16"},{name="副手",path="17"},{name="远程／圣物",path="18"},{name="战袍",path="19"}}
function O.Readable(v)return not issecretvalue or not issecretvalue(v)end
function O.Number(v)return O.Readable(v)and type(v)=="number"and v or nil end
function O.Safe(fn,...)
    if not fn then return end
    local ok,a,b,c,d,e,f,g,h,i,j=pcall(fn,...);if ok then return a,b,c,d,e,f,g,h,i,j end
end
function O.NewEntry()
    return {type="buffFound",value="",slot=13,glow=false,glowColor={1,.82,0,1},soundEnabled=false,sound="kit:8960",soundPath="",soundID=""}
end
function O.NewEquipmentEntry()local e=O.NewEntry();e.type="equipment";return e end
local function Color(c)
    if type(c)~="table"then return false end
    for i=1,4 do if type(c[i])~="number"or c[i]~=c[i]or c[i]<0 or c[i]>1 then return false end end
    for k in pairs(c)do if type(k)~="number"or k%1~=0 or k<1 or k>4 then return false end end
    return true
end
local validTypes={buffFound=true,buffMissing=true,debuffFound=true,debuffMissing=true,equipment=true,custom=true,stance=true}
function O.ValidEntries(entries)
    if type(entries)~="table"or #entries>512 then return false end
    for k,e in pairs(entries)do
        if type(k)~="number"or k%1~=0 or k<1 or k>#entries or type(e)~="table"or not validTypes[e.type]then return false end
        if type(e.value)~="string"or #e.value>384 or not M.CustomMonitor.Valid(e)then return false end
        if e.slot~=nil and (type(e.slot)~="number"or e.slot%1~=0 or e.slot<1 or e.slot>19)then return false end
        if e.displayWhen~=nil and e.displayWhen~="combat"and e.displayWhen~="boss"and e.displayWhen~="never"then return false end
        for _,field in ipairs({"glow","soundEnabled"})do if e[field]~=nil and type(e[field])~="boolean"then return false end end
        if e.glowColor~=nil and not Color(e.glowColor)then return false end
        for _,field in ipairs({"sound","soundPath","soundID"})do if e[field]~=nil and (type(e[field])~="string"or #e[field]>1024)then return false end end
        for field in pairs(e)do
            if field~="type"and field~="value"and field~="slot"and field~="glow"and field~="glowColor"and field~="soundEnabled"
                and field~="sound"and field~="soundPath"and field~="soundID"and field~="displayWhen"and not M.CustomMonitor.fields[field]then return false end
        end
    end
    return true
end
function O.ValidProfiles(profiles)
    if type(profiles)~="table"then return false end
    for class,entries in pairs(profiles)do if not S.ValidClass(class)or not O.ValidEntries(entries)then return false end end
    return true
end
function O.ValidEquipmentEntries(entries)
    if not O.ValidEntries(entries)then return false end
    for _,entry in ipairs(entries)do if entry.type~="equipment"then return false end end
    return true
end
-- Upgrade the former account-wide equipment list into the owning class once.
-- Other classes retain their own lists and never inherit these rows on login.
function O.MigrateEquipment(db)
    local equipment=db.otherMonitorEquipmentEntries
    if equipment==nil then return end
    if not O.ValidEquipmentEntries(equipment)then db.otherMonitorEquipmentEntries=nil;return end
    local group=O.Group(db.design);if not group then return end
    local entries=group.otherMonitors or {};local slots={}
    for _,entry in ipairs(entries)do if entry.type=="equipment"then slots[entry.slot or 13]=true end end
    for _,entry in ipairs(equipment)do
        if not slots[entry.slot or 13]then entries[#entries+1]=M.Copy(entry);slots[entry.slot or 13]=true end
    end
    group.otherMonitors=entries
    local _,current=O.Safe(UnitClass,"player")
    local owner=S.ValidClass(db.playerOtherMonitorClass)and db.playerOtherMonitorClass or current
    if S.IsProfileBound("playerOtherMonitor")then
        S.SaveCharacter("playerOtherMonitor")
    elseif S.ValidCharacter(db.playerOtherMonitorCharacter)then
        db.playerOtherMonitorsByCharacter=db.playerOtherMonitorsByCharacter or {}
        db.playerOtherMonitorsByCharacter[db.playerOtherMonitorCharacter]=M.Copy(entries)
    elseif S.ValidClass(owner)then
        db.playerOtherMonitorsByClass=db.playerOtherMonitorsByClass or {}
        db.playerOtherMonitorsByClass[owner]=M.Copy(entries)
    end
    db.otherMonitorEquipmentEntries=nil
end
function O.NewOverride()return {itemID="",spellID="",cooldown=""}end
function O.ValidOverrides(rows)
    if type(rows)~="table"or #rows>512 then return false end
    for k,row in pairs(rows)do
        if type(k)~="number"or k%1~=0 or k<1 or k>#rows or type(row)~="table"then return false end
        for _,field in ipairs({"itemID","spellID","cooldown"})do if type(row[field])~="string"or #row[field]>256 then return false end end
        for field in pairs(row)do if field~="itemID"and field~="spellID"and field~="cooldown"then return false end end
    end
    return true
end
function O.Group(design)
    for _,n in ipairs(design and design.nodes or {})do if n.id=="playerOtherMonitor"then return n end end
end
function M:SavePlayerOtherMonitorClass()S.SaveCharacter("playerOtherMonitor")end
function M:BindPlayerOtherMonitorClass()
    local db=self.db
    O.MigrateEquipment(db);S.BindCharacter("playerOtherMonitor")
    if not O.ValidOverrides(db.otherMonitorEquipmentOverrides)then db.otherMonitorEquipmentOverrides={O.NewOverride()}end
    if type(db.otherMonitorEquipmentTimers)~="table"then db.otherMonitorEquipmentTimers={}end
    local clock=O.Safe(time)
    if clock then for key,stamp in pairs(db.otherMonitorEquipmentTimers)do if type(key)~="string"or not O.Number(stamp)or stamp<=clock then db.otherMonitorEquipmentTimers[key]=nil end end end
end
function M:ImportPlayerOtherMonitorClasses(config)
    S.ImportCharacter("playerOtherMonitor",config)
    if config.otherMonitorEquipmentOverrides then self.db.otherMonitorEquipmentOverrides=M.Copy(config.otherMonitorEquipmentOverrides)end
    if config.otherMonitorEquipmentEntries then self.db.otherMonitorEquipmentEntries=M.Copy(config.otherMonitorEquipmentEntries)end
    O.MigrateEquipment(self.db);self:SavePlayerOtherMonitorClass()
end
function O.Entries(group)
    local entries={}
    for _,entry in ipairs(group.otherMonitors or {})do
        if entry.type=="equipment"then
            local item=O.Effects(entry.slot or 13)
            if item.id and next(item.effects)then entries[#entries+1]=entry end
        elseif entry.type=="custom"or entry.value~=""then entries[#entries+1]=entry end
    end
    return entries
end
function O.MoveBounds(group)
    local count=#O.Entries(group);if count==0 then count=3 end
    return S.RowOffset(group,count),20,math.max(180,count*44+20),112
end
function O.RestorePosition(group,reference)
    local x,y=-310,-190
    if reference then local cx,cy=O.MoveBounds(reference);local scale=M:NodeScale(reference);x,y=((reference.x or 0)+cx)*scale,((reference.y or 0)+cy)*scale end
    local cx,cy=O.MoveBounds(group);local scale=math.max(.001,M:NodeScale(group));group.x,group.y=x/scale-cx,y/scale-cy
end
function M:UpgradePlayerOtherMonitorDefaults(db)
    if db.playerOtherMonitorPositionRevision~=1 then
        local defaults=O.Group(db.moduleDefaults)
        if defaults and not (self.recordedDefaults and O.Group(self.recordedDefaults))then O.RestorePosition(defaults)end
        db.playerOtherMonitorPositionRevision=1
    end
    if db.playerOtherMonitorSizeRevision==1 then return end
    local skill
    for _,n in ipairs(db.design.nodes)do if n.id=="playerSkillMonitor"then skill=n;break end end
    local baseline=O.Group(self.defaults)
    if skill and baseline then
        -- Correct the untouched 1.0.529 size; keep a user's custom size intact.
        for _,design in ipairs({db.design,db.moduleDefaults})do
            local group=O.Group(design)
            if group and group.scale==baseline.scale and group.scaleReference==baseline.scaleReference then
                local cx,cy=O.MoveBounds(group);local previous=self:NodeScale(group)
                local x,y=((group.x or 0)+cx)*previous,((group.y or 0)+cy)*previous
                group.scale=skill.scale;group.scaleReference=skill.scale
                local scale=math.max(.001,self:NodeScale(group));group.x,group.y=x/scale-cx,y/scale-cy
            end
        end
    end
    db.playerOtherMonitorSizeRevision=1
end
function O.Item(slot)
    local id=O.Number(O.Safe(GetInventoryItemID,"player",slot));local link=O.Safe(GetInventoryItemLink,"player",slot)
    local name,_,_,_,_,_,_,_,_,icon
    if id then
        name,_,_,_,_,_,_,_,_,icon=O.Safe(C_Item and C_Item.GetItemInfo or GetItemInfo,id)
        icon=icon or O.Safe(GetInventoryItemTexture,"player",slot)
    end
    local enchant,gem
    if O.Readable(link)and type(link)=="string"then
        -- Empty fields are valid in item links. An unsocketed weapon can have
        -- an enchant followed by blank gem fields; parse each independently.
        enchant,gem=link:match("item:%d+:([^:|]*):?([^:|]*)")
        enchant,gem=tonumber(enchant),tonumber(gem)
    end
    return id,name,icon,enchant,gem
end
function O.Effects(slot)
    local id,name,icon,enchant,gem=O.Item(slot);local result={id=id,name=name,icon=icon,slot=slot,enchant=enchant,gem=gem,effects={}}
    if not id then return result end
    local function Cooldown(value,listed)
        -- Only listed trinkets with unspecified ICDs default to 45s.
        -- Unlisted items and explicit zero keep their existing behavior.
        if value==nil and listed and (slot==13 or slot==14)then return 45 end
        return value
    end
    for i=#(M.db.otherMonitorEquipmentOverrides or {}),1,-1 do
        local row=M.db.otherMonitorEquipmentOverrides[i]
        if tonumber(row.itemID)==id then
            result.overridden=true
            for value in row.spellID:gmatch("%d+")do
                local spell=tonumber(value);if spell>0 and spell%1==0 then result.effects[spell]={cooldown=Cooldown((tonumber(row.cooldown)and tonumber(row.cooldown)>=0 and tonumber(row.cooldown)<=604800)and tonumber(row.cooldown)or nil,true)}end
            end
            return result
        end
    end
    local data=M.EquipmentEffectData
    local itemEffect=data.Item(id,M.Compat.interface)
    local listed=itemEffect~=nil or data.extra[id]~=nil
    local function Add(value)
        if type(value)=="table"then for _,spell in ipairs(value)do Add(spell)end
        elseif type(value)=="number"and value>0 and value%1==0 and value<=1000000000 then
            result.effects[value]={cooldown=Cooldown(data.noCooldown[value]and 0 or data.cooldowns[value],listed)}
        end
    end
    Add(itemEffect);Add(data.enchants[enchant]);Add(data.gems[gem]);Add(data.extra[id])
    if next(result.effects)==nil then
        local _,spell=O.Safe(C_Item and C_Item.GetItemSpell or GetItemSpell,id)
        if O.Number(spell)then Add(spell)end
    end
    return result
end
function O.Sounds()
    local choices={{name="根据ID选择音效",path="id"},{name="自定义",path="custom"},
        {name="就位确认",path="kit:8960"},{name="团队警告",path="kit:8959"},{name="首领警告",path="kit:12197"},{name="闹钟提示1",path="kit:12867"},{name="闹钟提示2",path="kit:12889"},
        {name="进入战场队列",path="kit:8458"},{name="任务提示",path="kit:7355"},{name="装备修理",path="kit:7994"},{name="成就提示",path="kit:13832"}}
    local lsm=LibStub and LibStub("LibSharedMedia-3.0",true)
    if lsm then for _,name in ipairs(lsm:List("sound")or {})do choices[#choices+1]={name=name,path="media:"..name}end end
    return choices
end
function O.Play(entry)
    if not entry or not entry.soundEnabled then return end
    local sound=entry.sound or "kit:8960"
    if sound=="custom"then
        if entry.soundPath and entry.soundPath~=""then O.Safe(PlaySoundFile,entry.soundPath,"Master")end
    elseif sound=="id"then local id=tonumber(entry.soundID);if id and id>0 then O.Safe(PlaySound,id,"Master")end
    elseif sound:sub(1,4)=="kit:"then O.Safe(PlaySound,tonumber(sound:sub(5)),"Master")
    elseif sound:sub(1,6)=="media:"then
        local lsm=LibStub and LibStub("LibSharedMedia-3.0",true);local path=lsm and lsm:Fetch("sound",sound:sub(7),true)
        if path then O.Safe(PlaySoundFile,path,"Master")end
    end
end


local auraOptions={
    onlyWhenTriggered="boolean", triggerGlow="boolean", maxStackGlow="boolean",
    reverseDisplay="boolean", soundEnabled="boolean", sound="string", soundID="string", soundPath="string",
    combatVisibility="visibility", bossVisibility="visibility", triggerGlowColor="color", maxStackGlowColor="color",
    maxStacks="count",
}
function O.AuraOption(key,value)
    local kind=auraOptions[key]
    if kind=="visibility" then return value=="only" or value=="hide" end
    if kind=="string" then return type(value)=="string" and #value<=1024 end
    if kind=="count" then return type(value)=="number" and value>=0 and value<=999 and value%1==0 end
    if kind=="color" then
        if type(value)~="table" or #value~=4 then return false end
        for index,part in pairs(value)do
            if type(index)~="number" or index%1~=0 or index<1 or index>4
                or type(part)~="number" or not (part>=0 and part<=1) then return false end
        end
        return true
    end
    return kind=="boolean" and type(value)=="boolean"
end

function O.AuraAllowed(view,entry)
    if view.preview then return true end
    local function Match(rule,active)
        return rule==nil or (rule=="only" and active) or (rule=="hide" and not active)
    end
    local boss=view.skillBossEncounter
    if boss==nil then boss=M.Compat.Bool(O.Safe(IsEncounterInProgress))end
    return Match(entry.combatVisibility,InCombatLockdown()) and Match(entry.bossVisibility,boss)
end

function O.PaintAuraOptions(view,slot,entry,triggered,count,now,play)
    local full=triggered and entry.maxStackGlow and count and count>=math.max(2,entry.maxStacks or 2)
    local glow=triggered and (full or entry.triggerGlow==true)
    local color=full and (entry.maxStackGlowColor or {1,1,1,1}) or entry.triggerGlowColor
    if glow and not slot.optionGlow then slot.optionGlow=M.CustomMonitor.CreateGlow(slot.optionGlowParent or slot.base,slot.texture)end
    if slot.optionGlow then M.CustomMonitor.PaintGlow(slot.optionGlow,glow,color,now)end
    slot.texture:SetDesaturated(entry.reverseDisplay==true and triggered or not triggered and entry.reverseDisplay~=true)
    if slot.optionEntry~=entry then slot.optionEntry,slot.optionActive=entry,nil end
    if play~=false then
        if triggered and slot.optionActive==false and not view.preview and not (M.editor and M.editor.window:IsShown()) then O.Play(entry)end
        slot.optionActive=triggered==true
    end
end

function O.BuildAuraOptions(parent,hasStacks,current,editable,flush)
    local W=M.Widgets
    local controls={}
    local white={1,1,1,1}
    local function Change(key,value)
        local entry=current()
        flush()
        if entry and current()==entry and editable()then entry[key]=value;M:Commit()end
    end
    local function Add(label,key,color)
        local check=W.Check(parent,label,function(value)Change(key,value==true)end)
        local swatch
        if color then
            local selected
            swatch=W.ColorSwatch(parent,function(value)
                if current()==selected then Change(color,M.Copy(value))end
            end)
            local open=swatch:GetScript("OnClick")
            swatch:SetScript("OnClick",function(self)
                selected=current()
                if selected and editable() then open(self)end
            end)
            W.SetControlTooltip(swatch,label)
            swatch:SetPoint("LEFT",check.label,"RIGHT",12,0)
        end
        controls[#controls+1]={check=check,key=key,swatch=swatch,color=color}
    end
    if hasStacks then Add("仅触发时显示","onlyWhenTriggered")end
    Add("触发发光","triggerGlow","triggerGlowColor")
    if hasStacks then Add("最大层数发光","maxStackGlow","maxStackGlowColor")end
    local limit
    if hasStacks then
        limit=W.SpinBox(parent,190,2,999,1)
        limit:SetHoverTooltip("光环层数")
        limit:SetScript("OnValueChanged",function(self,value)
            if not self.updating then Change("maxStacks",value)end
        end)
    end
    Add("反转褪色效果","reverseDisplay")
    local combat=W.Check(parent,"仅战斗时显示",function(checked)Change("combatVisibility",checked and "only" or nil)end)
    W.SetControlTooltip(combat,"仅战斗时显示",function()return M:SettingTooltip("Buff缺失战斗显示条件")end)
    controls[#controls+1]={check=combat,key="combatVisibility",checkedValue="only"}
    local boss=W.VisibilityCheck(parent,"仅首领战时显示",function()return current() and current().bossVisibility end,
        function(value)Change("bossVisibility",value)end)
    controls[#controls+1]={check=boss,key="bossVisibility",visibility=true}
    Add("播放声音","soundEnabled")
    local menu
    menu=W.MediaSelect(parent,"音效",230,"choice",function()
        if menu.menu then menu.menu:Hide();return end
        local entry=current()
        W.MediaMenu(menu,O.Sounds(),"choice",entry.sound or "kit:8960",function(choice)
            if current()==entry then Change("sound",choice.path)end
        end)
    end)
    local hear=W.Button(parent,"试听",72,function()O.Play(current())end)
    hear:SetPoint("LEFT",menu,"RIGHT",10,-11)
    local label=W.Label(parent,"声音文件路径",11)
    local input=W.Edit(parent,230);input:SetMaxLetters(512)
    W.SetControlTooltip(input,"音效")
    if parent.inputs then parent.inputs[#parent.inputs+1]=input end
    local owner,field
    input:SetScript("OnEditFocusGained",function()
        owner=current();field=owner and (owner.sound=="id" and "soundID" or "soundPath")
    end)
    input:SetScript("OnEditFocusLost",function(self)
        if owner and current()==owner and field and editable() and owner[field]~=self:GetText() then
            owner[field]=self:GetText();M:Commit()
        end
        owner,field=nil,nil
    end)
    input:SetScript("OnEnterPressed",function(self)self:ClearFocus()end)
    input:SetScript("OnEscapePressed",function(self)
        owner=nil
        self:ClearFocus()
    end)
    parent:HookScript("OnHide",function()
        input:ClearFocus()
        if menu.menu then menu.menu:Hide()end
    end)
    return function(entry,y)
        for _,control in ipairs(controls)do
            control.check:SetPoint("TOPLEFT",-4,-y)
            if control.visibility then control.check:SetVisibilityState(entry[control.key])
            else control.check:SetChecked(entry[control.key]==(control.checkedValue or true))end
            if control.swatch then control.swatch:SetColor(entry[control.color] or white)end
            y=y+33
            if control.key=="maxStackGlow" and limit then
                limit:SetShown(entry.maxStackGlow==true)
                if entry.maxStackGlow then
                    limit:SetPoint("TOPLEFT",4,-y)
                    limit.updating=true;limit:SetValue(math.max(2,entry.maxStacks or 2));limit.updating=false
                    y=y+32
                end
            end
        end
        local enabled=entry.soundEnabled==true
        local selection=entry.sound or "kit:8960"
        menu:SetShown(enabled);hear:SetShown(enabled)
        menu:SetPoint("TOPLEFT",0,-y)
        if enabled then
            for _,choice in ipairs(O.Sounds())do
                if choice.path==selection then menu:SetMedia(choice.name,selection);break end
            end
            y=y+54
        end
        local custom=enabled and (selection=="id" or selection=="custom")
        label:SetShown(custom);input:SetShown(custom)
        if custom then
            label:SetText(selection=="id" and "音效ID" or "声音文件路径")
            label:SetPoint("TOPLEFT",0,-y)
            input:SetPoint("TOPLEFT",0,-y-18)
            if not input:HasFocus()then input:SetText(entry[selection=="id" and "soundID" or "soundPath"] or "")end
            y=y+46
        end
        return y
    end
end
