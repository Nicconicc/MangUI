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
function D.Threshold(group,token)
    if not token then local _,playerClass=Call(UnitClass,"player");token=playerClass end
    for _,class in ipairs(D.classes) do
        if token==class[1] then return M.Clamp(Number(group["range"..token]) or class[3],1,100) end
    end
end
local function RangeBoolean(value)
    if issecretvalue and issecretvalue(value) then return end
    if value==true or value==1 then return true end
    if value==false or value==0 then return false end
end
function D.SpellInRange(value)
    local text=D.SpellInput(value);if text=="" then return end
    local identifier=text:match("^%d+$") and tonumber(text) or text
    local result=RangeBoolean(Call(C_Spell and C_Spell.IsSpellInRange,identifier,"target"))
    if result~=nil then return result end
    -- The legacy numeric overload is a spellbook slot, not a spell ID.
    -- Resolve IDs to localized names before using that client API.
    local name=type(identifier)=="string" and identifier or Call(C_Spell and C_Spell.GetSpellName,identifier)
    if not name then name=Call(GetSpellInfo,identifier) end
    if not name then
        local info=Call(C_Spell and C_Spell.GetSpellInfo,identifier)
        name=type(info)=="table" and info.name or nil
    end
    if type(name)=="string" and name~="" then return RangeBoolean(Call(IsSpellInRange,name,"target")) end
end
local function ForeverInstanceKind()
    if M.Compat.interface~=16001 then return end
    local _,kind=Call(IsInInstance)
    if M.Compat.Readable(kind) then return kind end
end
local function ForeverEnemyInstance()
    if RangeBoolean(Call(UnitCanAttack,"player","target"))~=true then return end
    local kind=ForeverInstanceKind()
    if kind=="pvp" and RangeBoolean(Call(UnitIsPlayer,"target"))~=true then return end
    return kind
end
local function ForeverBattlegroundEnemy()
    return ForeverEnemyInstance()=="pvp"
end
local actionWatcher
local actionRanges={}
local actionInput,actionSlots,rangeSpell,rangeBase,rangeOverride
local hostileRangedActions
local function ActionSpell(slot)
    local kind,id,subtype=Call(GetActionInfo,slot)
    if not M.Compat.Readable(kind) then return end
    if kind=="spell" then return Number(id) end
    if kind=="macro" and M.Compat.Readable(subtype) then
        if subtype=="spell" then return Number(id) end
        if subtype~="item" then return Number(Call(GetMacroSpell,Number(id))) end
    end
end
local function ActionRangeResult(slot)
    local check=C_ActionBar and C_ActionBar.IsActionInRange or IsActionInRange
    local within=RangeBoolean(Call(check,slot))
    if within==nil then within=RangeBoolean(Call(check,slot,"target")) end
    return within
end
local function HostileRangedActions()
    if hostileRangedActions then return hostileRangedActions end
    local actions={}
    local isHarmful=C_ActionBar and C_ActionBar.IsHarmfulAction or IsHarmfulAction
    local spellInfo=C_Spell and C_Spell.GetSpellInfo
    for slot=1,180 do
        local kind,spell=Call(GetActionInfo,slot)
        spell=Number(spell)
        if M.Compat.Readable(kind) and kind=="spell" and spell and RangeBoolean(Call(isHarmful,slot,false))==true then
            local info=Call(spellInfo,spell)
            if M.Compat.Readable(info) and type(info)=="table" and (not canaccesstable or canaccesstable(info)) then
                local minimum,maximum=Number(info.minRange),Number(info.maxRange)
                if minimum and maximum and minimum>=0 and maximum>minimum then
                    actions[#actions+1]={slot=slot,spell=spell,minimum=minimum,maximum=maximum}
                end
            end
        end
    end
    table.sort(actions,function(a,b)return a.minimum<b.minimum end)
    hostileRangedActions=actions
    return actions
end
local function SameSpellRange(first,second)
    local getInfo=C_Spell and C_Spell.GetSpellInfo
    local a,b=Call(getInfo,first),Call(getInfo,second)
    if not M.Compat.Readable(a) or not M.Compat.Readable(b) or type(a)~="table" or type(b)~="table"
        or (canaccesstable and (not canaccesstable(a) or not canaccesstable(b))) then return false end
    local low,high=Number(a.minRange),Number(a.maxRange)
    return low~=nil and high~=nil and low==Number(b.minRange) and high==Number(b.maxRange)
end
local function FindActionSlots(text)
    local saved=tonumber(text)
    local name,id=M.PetBuffs.SpellInfo(saved or text)
    name=name or (not saved and text or nil)
    local learned=M.PlayerSkillMonitor.LearnedSpell(name)
    -- Ranked spells on Forever can have different IDs from the saved input.
    id=learned and (not saved or learned==saved or SameSpellRange(saved,learned)) and learned or saved or id
    local base=Number(Call(C_Spell and C_Spell.GetBaseSpell,id)) or id
    local override=Number(Call(C_Spell and C_Spell.GetOverrideSpell,id))
    local slots,ranked,seen={},{},{}
    local function Add(slot)
        if not Number(slot) or seen[slot] then return end
        seen[slot]=true
        local spell=ActionSpell(slot)
        if not spell then return end
        if spell==id or spell==override or spell==base then
            slots[#slots+1]=slot
        elseif name and M.PetBuffs.SpellInfo(spell)==name and (not saved or SameSpellRange(saved,spell)) then
            ranked[#ranked+1]=slot
        end
    end
    local find=C_ActionBar and C_ActionBar.FindSpellActionButtons
    local function Find(spell)
        local found=Call(find,spell)
        if M.Compat.Readable(found) and type(found)=="table" and (not canaccesstable or canaccesstable(found)) then
            for _,slot in ipairs(found) do Add(slot) end
        end
    end
    Find(base or id or text)
    if id and base and id~=base then Find(id) end
    if override and override~=id and override~=base then Find(override) end
    if name or #slots==0 then
        for slot=1,180 do Add(slot) end
    end
    for _,slot in ipairs(ranked) do slots[#slots+1]=slot end
    return slots,id,base,override
end
local function CurrentTargetSpellInRange(value)
    local text=D.SpellInput(value)
    if text=="" then return end
    if actionInput~=text then
        actionInput=text
        actionSlots,rangeSpell,rangeBase,rangeOverride=FindActionSlots(text)
    end
    local viewerRange=rangeSpell and M.PlayerSkillMonitor.BlizzardSpellInRange(rangeSpell,rangeBase)
    if viewerRange==false then return false end
    for _,slot in ipairs(actionSlots) do
        local record=actionRanges[slot]
        if record and record.spell==ActionSpell(slot) then return record.within end
    end
    for _,slot in ipairs(actionSlots) do
        local result=ActionRangeResult(slot)
        if result~=nil then return result end
    end
    if viewerRange==true then return true end
    if rangeSpell then
        local spell=rangeOverride or rangeSpell
        local within=RangeBoolean(Call(C_Spell and C_Spell.IsSpellInRange,spell))
        if within==nil then within=D.SpellInRange(tostring(spell)) end
        return within
    end
end
function D.WatchActionRange()
    if actionWatcher or M.Compat.interface~=16001 then return end
    actionWatcher=CreateFrame("Frame")
    for _,event in ipairs({"ACTION_RANGE_CHECK_UPDATE","PLAYER_TARGET_CHANGED","PLAYER_ENTERING_WORLD",
        "ACTIONBAR_SLOT_CHANGED","ACTIONBAR_PAGE_CHANGED","UPDATE_BONUS_ACTIONBAR","UPDATE_OVERRIDE_ACTIONBAR",
        "SPELLS_CHANGED","LEARNED_SPELL_IN_TAB"}) do
        pcall(actionWatcher.RegisterEvent,actionWatcher,event)
    end
    actionWatcher:SetScript("OnEvent",function(_,event,slot,isInRange,checksRange)
        if event=="ACTION_RANGE_CHECK_UPDATE" then
            slot=Number(slot)
            if not slot then return end
            local spell=ActionSpell(slot)
            local within
            if RangeBoolean(checksRange)==true then within=RangeBoolean(isInRange) end
            actionRanges[slot]=spell and within~=nil and {spell=spell,within=within} or nil
        elseif event=="PLAYER_TARGET_CHANGED" or event=="PLAYER_ENTERING_WORLD" then
            actionRanges={}
            if event=="PLAYER_ENTERING_WORLD" then actionInput=nil;hostileRangedActions=nil end
        else
            actionInput=nil;hostileRangedActions=nil
            if event=="ACTIONBAR_SLOT_CHANGED" and Number(slot) and slot>0 then actionRanges[slot]=nil end
        end
        local view=M.live
        if view then
            view.nextDecorationRange=nil;view.distanceRangeDue=nil
            local display=view.nodes and view.nodes.targetDistanceDisplay
            if display then display.nextDistanceUpdate=nil end
        end
    end)
end
local function RangeBounds()
    local lib=LibStub and LibStub("LibRangeCheck-3.0",true)
    if not lib then return end
    local kind=ForeverInstanceKind()
    local battleground=kind=="pvp" and ForeverBattlegroundEnemy()
    local dungeonOrRaid=kind=="party" or kind=="raid"
    local normalMin,normalMax
    if not battleground then
        normalMin,normalMax=Call(lib.GetRange,lib,"target",true,false,0)
        if not dungeonOrRaid then return normalMin,normalMax end
        normalMin,normalMax=Number(normalMin),Number(normalMax)
        if normalMin and (normalMin>=40 or (normalMax and normalMax<=40 and normalMax>=normalMin)) then
            return normalMin,normalMax
        end
    end
    -- If the library cannot query the target, use its learned hostile spell
    -- ranges directly. A restricted or unavailable result supplies no bound.
    local hostile=battleground or RangeBoolean(Call(UnitCanAttack,"player","target"))==true
    local friendly=not hostile and (RangeBoolean(Call(UnitCanAssist,"player","target"))==true
        or RangeBoolean(Call(UnitIsFriend,"player","target"))==true)
    local probes=hostile and lib.harmNoItemsRC or (friendly and lib.friendNoItemsRC)
    local minimum,maximum=normalMin,normalMax
    for _,probe in ipairs(probes or {}) do
        local spell=probe.info and probe.info:match("^spell:(%d+):")
        local range=Number(probe.range)
        if spell and range and range>0 and (dungeonOrRaid or not probe.minRange) then
            local within=D.SpellInRange(spell)
            if within==nil and dungeonOrRaid then
                within=RangeBoolean(Call(C_Spell and C_Spell.IsSpellInRange,tonumber(spell)))
            end
            if within==true then maximum=not maximum and range or math.min(maximum,range)
            elseif within==false and (not probe.minRange or (minimum and minimum>=probe.minRange)) then
                minimum=not minimum and range or math.max(minimum,range)
            end
        end
    end
    if dungeonOrRaid and hostile then
        local itemCheck=C_Item and C_Item.IsItemInRange or IsItemInRange
        for _,probe in ipairs(lib.harmRC or {}) do
            local item=probe.info and tonumber(probe.info:match("^item:(%d+)$"))
            if item then
                local within=RangeBoolean(Call(itemCheck,item,"target"))
                if within==true then maximum=maximum and math.min(maximum,probe.range) or probe.range
                elseif within==false then minimum=math.max(minimum or 0,probe.range) end
            end
        end
        for _,action in ipairs(HostileRangedActions()) do
            local within=ActionRangeResult(action.slot)
            local eventRange=actionRanges[action.slot]
            if within==nil and eventRange and eventRange.spell==action.spell then within=eventRange.within end
            if within==true then
                maximum=maximum and math.min(maximum,action.maximum) or action.maximum
            elseif within==false and (action.minimum==0 or (minimum and minimum>=action.minimum)) then
                -- A minimum-range action can also fail when the target is too close.
                minimum=math.max(minimum or 0,action.maximum)
            end
        end
    end
    if maximum and minimum and maximum<=minimum then return normalMin,normalMax end
    if maximum or minimum then return minimum or 0,maximum end
end
local function ExactDistance()
    local squared,valid=Call(UnitDistanceSquared,"target")
    squared=Number(squared)
    if squared and squared>=0 and RangeBoolean(valid)==true then return math.sqrt(squared) end
end
function D.OutOfRange(group)
    if RangeBoolean(Call(UnitExists,"target"))~=true or RangeBoolean(Call(UnitCanAttack,"player","target"))~=true then return false end
    local kind=ForeverEnemyInstance()
    local battleground=kind=="pvp"
    local pveInstance=kind=="party" or kind=="raid"
    local reaction=Number(Call(UnitReaction,"target","player"))
    if not battleground and reaction and reaction>=5 then return false end
    local _,token=Call(UnitClass,"player");if type(token)~="string" then return false end
    if group["rangeManual"..token]~=true then
        local spell=group["rangeSpell"..token]
        if battleground then
            local within=CurrentTargetSpellInRange(spell)
            if within~=nil then return not within end
        end
        -- Unknown spells/invalid targets are not evidence of being out of range.
        -- Cooldowns, resources and line of sight do not participate in this check.
        local within=D.SpellInRange(spell)
        if within==nil and pveInstance then within=CurrentTargetSpellInRange(spell) end
        return within==false
    end
    local threshold=D.Threshold(group,token);if not threshold then return false end
    if battleground or pveInstance then
        local distance=ExactDistance()
        if distance then return distance>threshold end
    end
    -- The lower bound is exclusive: a failed 35-yard check means distance >35.
    -- Never guess from the upper bound or reuse a cached result after a target change.
    local minimum=Number(RangeBounds())
    return minimum~=nil and minimum>=threshold
end
local function SharedOutOfRange(view,group)
    if not view or not view.raidEncounter then return D.OutOfRange(group) end
    local now=GetTime()
    local generation=view.targetRefreshGeneration
    if view.distanceRangeGeneration~=generation or view.distanceRangeGroup~=group
        or now>=(view.distanceRangeDue or 0) then
        view.distanceRangeGeneration=generation;view.distanceRangeGroup=group
        view.distanceRangeDue=now+.1;view.distanceRangeOutside=D.OutOfRange(group)
    end
    return view.distanceRangeOutside
end
function D.State(group,view)
    if group.enabled==false or group.showOnNameplate==false then return end
    if RangeBoolean(Call(UnitIsPlayer,"target"))==true and not ForeverBattlegroundEnemy() then return end
    local plate=Call(C_NamePlate and C_NamePlate.GetNamePlateForUnit,"target")
    if plate and SharedOutOfRange(view,group) then return plate end
end
function D.DecorationState(view,force)
    local main=view.byID and view.byID.mainComposite
    local decoration=view.byID and view.byID.wa080cd4c4fb
    local group=view.byID and view.byID.targetDistance
    if view.preview or not main or main.enabled==false or not group or group.enabled==false or group.showOnRing==false
        or not decoration or decoration.enabled==false then return false end
    local now=GetTime()
    if not force and view.nextDecorationRange and now<view.nextDecorationRange then return view.decorationOutOfRange end
    view.nextDecorationRange=now+.1
    view.decorationOutOfRange=SharedOutOfRange(view,group)
    return view.decorationOutOfRange
end
function D.Build(view,o)
    o.distanceIcon=o.frame:CreateTexture(nil,"OVERLAY")
    o.distanceIcon:SetSize(20,20);o.distanceIcon:SetBlendMode("BLEND")
    o.distanceIcon:SetVertexColor(.984313786,1,.964705944,1)
    local atlasLoaded=o.distanceIcon.SetAtlas and pcall(o.distanceIcon.SetAtlas,o.distanceIcon,"common-icon-redx",false)
    if not atlasLoaded then o.distanceIcon:SetTexture("Interface\\RaidFrame\\ReadyCheck-NotReady") end
    if view.preview then
        o.previewNameplate=CreateFrame("Frame",nil,o.frame)
        o.previewNameplate:SetSize(240,70)
        o.previewNameplate:SetPoint("CENTER",o.frame,"CENTER",-105,0)
        o.previewNameplate:EnableMouse(false)
        -- Classic client layout: a 128x16 border, with a 103.75x10 channel.
        -- Scale both axes together; the level box is part of the same texture.
        local plateScale=1.4
        o.previewPlate=CreateFrame("StatusBar",nil,o.previewNameplate);o.previewPlate:SetSize(103.75*plateScale,10*plateScale)
        o.previewPlate:SetPoint("CENTER",o.previewNameplate,"CENTER",-8.625*plateScale,.5*plateScale)
        o.previewPlate:SetStatusBarTexture("Interface\\TargetingFrame\\UI-TargetingFrame-BarFill")
        o.previewPlate:SetMinMaxValues(0,1);o.previewPlate:SetValue(1);o.previewPlate:SetStatusBarColor(0,.12,1)
        o.previewPlate:EnableMouse(false)
        o.previewBorder=o.previewPlate:CreateTexture(nil,"OVERLAY",nil,0)
        o.previewBorder:SetTexture("Interface\\Tooltips\\Nameplate-Border")
        o.previewBorder:SetTexCoord(0,1,.5,1)
        o.previewBorder:SetSize(128*plateScale,16*plateScale)
        o.previewBorder:SetPoint("CENTER",o.previewNameplate,"CENTER")
        o.previewBorder:SetDesaturated(true);o.previewBorder:SetVertexColor(1,.82,0,1)
        o.previewLevel=o.previewPlate:CreateFontString(nil,"OVERLAY")
        o.previewLevel:SetFont(M:DefaultFontPath(),12,"OUTLINE")
        o.previewLevel:SetPoint("CENTER",o.previewBorder,"RIGHT",-11*plateScale,0)
        o.previewLevel:SetTextColor(1,.82,0,1);o.previewLevel:SetText("80")
        o.previewName=o.previewPlate:CreateFontString(nil,"OVERLAY");o.previewName:SetFont(M:DefaultFontPath(),12,"OUTLINE")
        o.previewName:SetPoint("BOTTOM",o.previewBorder,"TOP",0,4*plateScale)
        o.previewName:SetJustifyH("CENTER")
        o.previewName:SetTextColor(1,1,1,1)
        o.previewRing=o.frame:CreateTexture(nil,"ARTWORK")
        o.previewRingRed=o.frame:CreateTexture(nil,"OVERLAY")
        for _,ring in ipairs({o.previewRing,o.previewRingRed}) do
            ring:SetSize(100,100);ring:SetPoint("CENTER",o.frame,"CENTER",110,0)
        end
        o.previewRingRed:SetDesaturated(true);o.previewRingRed:SetVertexColor(1,0,0,1)
    end
end
function D.Configure(view,o)
    if o.previewName then
        local font=M:EffectiveFontPath(M:DefaultFontPath())
        for _,label in ipairs({o.previewName,o.previewLevel})do label:SetFont(font,12,"OUTLINE")end
    end
    o.nextDistanceUpdate=nil;o.anchoredPlate=nil
    local group=o.module or {}
    local size=M.Clamp(Number(group.distanceIconSize) or 20,1,256)
    o.distanceX=M.Clamp(Number(group.distanceX) or -5,-150,150)
    o.distanceY=M.Clamp(Number(group.distanceY) or 20,-40,40)
    o.distanceIcon:SetSize(size,size)
    if view.preview then
        o.previewNameplate:SetShown(not view.unlockMode)
        o.previewRing:SetShown(not view.unlockMode);o.previewRingRed:SetShown(not view.unlockMode)
        o.distanceIcon:SetParent(view.unlockMode and o.frame or o.previewNameplate)
        o.distanceIcon:ClearAllPoints()
        if view.unlockMode then o.distanceIcon:SetPoint("CENTER",o.frame,"CENTER")
        else o.distanceIcon:SetPoint("CENTER",o.previewNameplate,"CENTER",o.distanceX,o.distanceY)end
        local ring=view.byID and view.byID.wa080cd4c4fb or {}
        local file=ring.file or "Interface\\AddOns\\MangUI\\Assets\\Library\\CenterLight"
        o.previewRing:SetTexture(M:TextureFile(M:TexturePath(o.spec,file,"previewRing")));o.previewRingRed:SetTexture(M:TextureFile(M:TexturePath(o.spec,file,"previewRingRed")))
        o.previewRing:SetBlendMode(ring.blend or "BLEND");o.previewRingRed:SetBlendMode(ring.blend or "BLEND")
        o.previewRing:SetDesaturated(ring.desaturate or false)
        o.previewRing:SetVertexColor(unpack(ring.color or {1,1,1,1}))
        o.previewRingSpin={texture=o.previewRing,spec={rotation=ring.rotation or 0,
            spinPeriod=(ring.spinPeriod or 20)/.3,castSpinPeriod=(ring.castSpinPeriod or .5)/.3}}
        o.previewRingStarted=GetTime()
        o.previewRing:SetAlpha(1);o.previewRingRed:SetAlpha(0)
    else
        o.frame:SetSize(size,size);o.frame:SetFrameStrata("HIGH")
        o.distanceIcon:ClearAllPoints()
        o.distanceIcon:SetPoint("CENTER",o.frame,"CENTER")
        o.frame:Hide()
    end
end
function D.Paint(view,o,animateOnly)
    if o.spec.enabled==false or (view.hidden and view.hidden[o.spec.id]) or (not view.preview and o.module and o.module.enabled==false) then
        o.anchoredPlate=nil;o.frame:Hide();return
    end
    if view.preview then
        if view.unlockMode then o.distanceIcon:Hide();o.frame:Hide();return end
        local name=M:T("目标名称（姓名板）")
        o.distanceIcon:SetShown(not o.module or o.module.showOnNameplate~=false)
        o.previewName:SetText(name)
        if not M.db.useGlobalFont then M:ApplyLocaleFont(o.previewName,name)end
        local now=GetTime()
        M.Renderer.SpinTexture(view,o.previewRingSpin,now)
        o.previewRingRed:SetRotation(o.previewRingSpin.spinAngle)
        local red=(1-math.cos((now-o.previewRingStarted)*2*math.pi/6))/2
        if o.module and o.module.showOnRing==false then red=0 end
        o.previewRing:SetAlpha(1-red);o.previewRingRed:SetAlpha(red)
        o.frame:Show();return
    end
    if (animateOnly or view.raidEncounter) and o.nextDistanceUpdate and GetTime()<o.nextDistanceUpdate then return end
    o.nextDistanceUpdate=GetTime()+.1
    local plate=D.State(o.module or {},view)
    if not plate then o.anchoredPlate=nil;o.frame:Hide();return end
    if o.anchoredPlate~=plate then
        o.frame:ClearAllPoints();o.frame:SetPoint("CENTER",plate,"CENTER",o.distanceX,o.distanceY)
        o.anchoredPlate=plate
    end
    o.frame:Show()
end
function D.Event(view,event)
    if event=="PLAYER_TARGET_CHANGED" or event=="NAME_PLATE_UNIT_ADDED" or event=="NAME_PLATE_UNIT_REMOVED" then
        local immediate=event=="PLAYER_TARGET_CHANGED" or not (view and view.raidEncounter)
        if view and immediate then view.nextDecorationRange=nil end
        if view and event=="PLAYER_TARGET_CHANGED" then view.distanceRangeDue=nil end
        if M.Renderer and M.Renderer.UpdateDecorationRange then M.Renderer.UpdateDecorationRange(view,immediate) end
        local o=view and view.nodes and view.nodes.targetDistanceDisplay
        if o then
            if immediate then o.nextDistanceUpdate=nil end
            D.Paint(view,o,false)
        end
        local number=view and view.nodes and view.nodes.targetDistanceNumber
        if number then
            if event=="PLAYER_TARGET_CHANGED"then D.ResetNumber(number)end
            if immediate then number.nextNumberUpdate=nil end
            D.PaintNumber(view,number,false)
        end
    end
end

-- A readable coordinate distance is preferred. Spell/item range probes only
-- provide bounds: their upper bound is an estimate, never an exact yard count.
local function FormatDistance(distance)
    if distance>40 then return "＞40" end
    return tostring(math.floor(math.max(0,distance)+.5))
end
function D.NumberState(group)
    if group.enabled==false or group.showDistanceNumber==false then return end
    if RangeBoolean(Call(UnitExists,"target"))~=true then return end
    if RangeBoolean(Call(UnitIsUnit,"player","target"))==true then return end
    if group.hideFriendlyDistanceNumber==true then
        local reaction=Number(Call(UnitReaction,"target","player"))
        if RangeBoolean(Call(UnitIsFriend,"player","target"))==true or (reaction and reaction>=5)then return end
    end
    local exact=ExactDistance()
    if exact then return FormatDistance(exact) end
    local kind=ForeverInstanceKind()
    local unknown=(kind=="party" or kind=="raid") and "—" or nil
    local minimum,maximum=RangeBounds()
    minimum,maximum=Number(minimum),Number(maximum)
    if not minimum or minimum<0 then return unknown end
    -- The lower bound is exclusive. Only a proven >40 result gets this label.
    if minimum>=40 then return "＞40" end
    if maximum and maximum>=minimum and maximum<=40 then return FormatDistance(maximum),true end
    -- In Forever instances, retain a measured lower bound even without a
    -- usable upper bound. Never report >40 unless the lower bound proves it.
    if unknown and minimum>=1 then return "＞"..math.floor(minimum) end
    return unknown
end
-- The settings preview uses a fixed comparison row. Live and unlocked
-- placement continue to use the saved numeric node/module coordinates.
function D.NumberPreviewPosition(geometry)
    local group=geometry.targetDistance
    return group.x+230*group.s,group.y
end
function D.PreviewBounds(geometry)
    local group=geometry.targetDistance;local number=geometry.targetDistanceNumber
    return group.x-225*group.s,group.y-math.max(55,number.h/2)*group.s,
        group.x+(230+number.w/2)*group.s,group.y+math.max(70,number.h/2)*group.s
end
function D.BuildNumber(view,o)
    o.distanceNumber=o.frame:CreateFontString(nil,"OVERLAY")
    o.distanceNumber:SetPoint("RIGHT",o.frame,"RIGHT");o.distanceNumber:SetJustifyH("RIGHT");o.distanceNumber:SetWordWrap(false)
    o.distanceNumber:SetShadowColor(0,0,0,1);o.distanceNumber:SetShadowOffset(1,-1)
end
function D.ResetNumber(o)
    o.nextNumberUpdate=nil;o.numberText=nil;o.numberEstimated=nil
    o.numberValue=nil;o.numberGoal=nil;o.numberNextStep=nil
end
function D.ConfigureNumber(view,o)
    local group=o.module or {};local font=group.fontPath
    if not font or font=="" then font=group.font=="Myriad" and M.MYRIAD or M:DefaultFontPath() end
    font=M:EffectiveFontPath(font)
    local size=math.max(.1,group.fontSize or 20)
    local ok,loaded=pcall(o.distanceNumber.SetFont,o.distanceNumber,font,size,"OUTLINE")
    if not ok or loaded==false then o.distanceNumber:SetFont(M:DefaultFontPath(),size,"OUTLINE") end
    o.distanceNumber:SetTextColor(unpack(group.distanceNumberColor or {1,1,1,1}))
    if view.preview and not view.unlockMode then
        o.frame:ClearAllPoints();o.frame:SetPoint("CENTER",view.nodes.targetDistance.frame,"CENTER",230,0)
    end
    D.ResetNumber(o)
end
function D.PaintNumber(view,o,animateOnly)
    local group=o.module or {}
    if o.spec.enabled==false or group.enabled==false or group.showDistanceNumber==false
        or (view.hidden and view.hidden[o.spec.id]) then
        D.ResetNumber(o);o.distanceNumber:SetText("");o.frame:Hide();return
    end
    local now=GetTime()
    if view.preview then
        o.numberText="25";o.numberEstimated=nil
    elseif (not animateOnly and not view.raidEncounter) or not o.nextNumberUpdate or now>=o.nextNumberUpdate then
        -- Range probes remain at 10 Hz. Animation does not query unit APIs.
        o.nextNumberUpdate=now+.1
        local text,estimated=D.NumberState(group)
        if not text then
            D.ResetNumber(o);o.nextNumberUpdate=now+.1
            o.distanceNumber:SetText("");o.frame:Hide();return
        end
        if estimated and view.raidEncounter then
            o.numberText="≈"..text;o.numberEstimated=nil;o.numberValue=nil;o.numberGoal=nil
        elseif estimated then
            local goal=tonumber(text)
            if not o.numberEstimated or not o.numberValue then
                o.numberValue=goal;o.numberNextStep=now+.025
            end
            o.numberEstimated=true;o.numberGoal=goal;o.numberText=nil
        else
            -- Exact distances and a confirmed >40 result are never delayed.
            o.numberText=text;o.numberEstimated=nil;o.numberValue=nil;o.numberGoal=nil
        end
    end
    local text=o.numberText
    if o.numberEstimated then
        if o.numberValue~=o.numberGoal and now>=(o.numberNextStep or 0)then
            -- At most one yard per rendered step; no invented measurements.
            o.numberValue=o.numberValue+(o.numberGoal>o.numberValue and 1 or -1)
            o.numberNextStep=now+.025
        end
        text="≈"..tostring(o.numberValue)
    end
    if o.distanceNumber:GetText()~=(text or "")then o.distanceNumber:SetText(text or "")end
    o.frame:SetShown(text~=nil)
end
