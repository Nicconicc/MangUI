local _,M=...
if not M.Packages.bundled then return end
local O,S=M.PlayerOtherMonitor,M.PlayerSkillMonitor
local Safe,Number,Readable=O.Safe,O.Number,O.Readable
local samples={{type="buffFound",value="139",glow=true,glowColor={1,.82,0,1}},
    {type="buffMissing",value="21562"},{type="debuffFound",value="172"}}
local function Font(text,count)
    text:SetFont(M:EffectiveFontPath(M.MYRIAD),16,"OUTLINE");text:SetTextColor(1,1,1,1);text:SetJustifyH("CENTER")
    text:SetShadowColor(0,0,0,count and 0 or 1);text:SetShadowOffset(count and 0 or 1,count and 0 or -1)
end
local function Glow(parent,icon)
    return M.CustomMonitor.CreateGlow(parent,icon)
end
local function SetGlow(frame,enabled,color,now)
    M.CustomMonitor.PaintGlow(frame,enabled,color,now)
end
local function NativeAvailable()
    local interface=M.Compat.interface or 0
    if interface~=16001 and interface<120000 then return false end
    if not C_XMLUtil or not C_XMLUtil.GetTemplateInfo then return false end
    if not C_XMLUtil.GetTemplateInfo("CustomAuraContainerTemplate")and not InCombatLockdown()and C_AddOns then Safe(C_AddOns.LoadAddOn,"Blizzard_AuraContainer")end
    return C_XMLUtil.GetTemplateInfo("CustomAuraContainerTemplate")~=nil
end
local function CanRead(unit)
    if C_Secrets and C_Secrets.ShouldAurasBeSecret then
        local restricted=Safe(C_Secrets.ShouldAurasBeSecret,unit)
        if not Readable(restricted)or restricted==true then return false end
    end
    return true
end
local repeatedAuraIDs={player={},target={}}
local function Auras(unit,filter,weaponIDs)
    if not CanRead(unit)then return nil end
    local snapshot=M.Compat.AuraSnapshot(unit,filter)
    local result={byID={},byName={},indices={},instancesByID={},complete=snapshot.complete~=false}
    for index,aura in ipairs(snapshot)do
        local id=aura.spellId;if type(id)=="nil"then id=aura.spellID end
        if not Readable(aura.name)or not Readable(id)or (unit=="target" and not Readable(aura.sourceUnit))then
            result.complete=false
        elseif unit~="target"or aura.sourceUnit=="player"or
            (aura.sourceUnit and M.Compat.Bool(Safe(UnitIsUnit,aura.sourceUnit,"player")))then
            local key=Number(id)
            result.indices[aura]=index
            if key then
                result.byID[key]=aura
                if weaponIDs and weaponIDs[key] then
                    local instances=result.instancesByID[key]or {};result.instancesByID[key]=instances
                    -- Only dual-weapon matching needs its own mutable records.
                    instances[#instances+1]={auraInstanceID=aura.auraInstanceID,
                        duration=aura.duration,expirationTime=aura.expirationTime,applications=aura.applications}
                end
            end
            if type(aura.name)=="string"then result.byName[aura.name]=aura end
        end
    end
    for _,instances in pairs(result.instancesByID)do
        local ids,ordinals={},{}
        for _,aura in ipairs(instances)do local id=Number(aura.auraInstanceID);if id and id>0 then ids[id]=(ids[id]or 0)+1 end end
        local rejected=repeatedAuraIDs[unit]or {}
        for id,count in pairs(ids)do if count>1 then rejected[id]=true end end
        for _,aura in ipairs(instances)do
            local id=Number(aura.auraInstanceID);local unique=id and id>0 and ids[id]==1 and not rejected[id]
            local identity="time:"..tostring(Number(aura.expirationTime))..":"..tostring(Number(aura.duration))
            ordinals[identity]=(ordinals[identity]or 0)+1
            aura.monitorTimeKey=identity..":"..ordinals[identity]
            aura.monitorKey=unique and "id:"..id or aura.monitorTimeKey;aura.monitorLegacy=not unique
        end
    end
    return result
end
local battleShoutRanks={6673,5242,6192,11549,11550,11551,25289,2048,47436}
local function IsBattleShout(id)
    if M.Compat.interface~=16001 then return false end
    for _,rank in ipairs(battleShoutRanks)do if rank==id then return true end end
    return false
end
local function Find(auras,entry,spellID,spellName)
    if not auras then return end
    if spellName and auras.byName[spellName] then return auras.byName[spellName] end
    if IsBattleShout(spellID) and (entry.type=="buffFound"or entry.type=="buffMissing")then
        for _,rank in ipairs(battleShoutRanks)do if auras.byID[rank]then return auras.byID[rank]end end
    end
    return auras.byID[spellID]
end
local function Time(text,expires,now)
    local remaining=expires and expires-now
    M.CustomMonitor.SetText(text,S.FormatCountdown(remaining))
end
local function Count(text,value)
    local count=Number(value);M.CustomMonitor.SetText(text,count and count>1 and tostring(count)or "")
end
local function IsMissing(entry)return entry.type=="buffMissing"or entry.type=="debuffMissing"end
local function IsTarget(entry)return entry.type=="debuffFound"or entry.type=="debuffMissing"end
local function ActiveStance()
    local count=Number(Safe(GetNumShapeshiftForms)) or 0
    for index=1,count do
        local texture,active,_,id=Safe(GetShapeshiftFormInfo,index)
        if Readable(active) and active==true then
            id=Number(id)
            if id then
                local name=M.PetBuffs.SpellInfo(tostring(id))
                return id,name,texture
            end
        end
    end
end
local function CombatActive(o)
    if o.combatActive~=nil then return o.combatActive end
    return M.Compat.Bool(Safe(InCombatLockdown))or M.Compat.Bool(Safe(UnitAffectingCombat,"player"))
end
local function LoadAllowed(entry,combat,boss)
    return entry.displayWhen~="never" and (entry.displayWhen~="combat" or combat)
        and (entry.displayWhen~="boss" or boss==true)
end
local function BossActive(o,combat)
    local boss=o.encounterActive
    if boss==nil then
        boss=M.Compat.Bool(Safe(IsEncounterInProgress))
        if not boss and combat then
            for i=1,5 do if M.Compat.Bool(Safe(UnitExists,"boss"..i))then boss=true;break end end
            if not boss then
                local classification=Safe(UnitClassification,"target")
                boss=Readable(classification)and classification=="worldboss"
            end
        end
    end
    return boss==true
end
function O.SoundAllowed(o,entry,combat,boss)
    if combat==nil then combat=CombatActive(o)end
    if boss==nil and entry.displayWhen=="boss" then boss=BossActive(o,combat)end
    return LoadAllowed(entry,combat,boss)
end
local function NativeFrame(slot,frame)
    if slot.missingBackdrop then
        frame:SetSize(40,40);frame:EnableMouse(false);frame:EnableMouseMotion(false)
        return
    end
    frame:SetSize(40,40);frame:EnableMouse(false);frame:EnableMouseMotion(true)
    frame:SetTooltipAnchorPoint("ANCHOR_RIGHT");frame:SetHideTooltipInCombat(false)
    frame.icon=frame:CreateTexture(nil,"ARTWORK");frame.icon:SetAllPoints()
    M.MasqueIcons.Attach(frame.icon,"playerOtherMonitor",40,40)
    frame.time=frame:CreateFontString(nil,"OVERLAY");Font(frame.time);frame.time:SetPoint("BOTTOM",frame,"TOP",0,7)
    frame.count=frame:CreateFontString(nil,"OVERLAY");Font(frame.count,true);frame.count:SetPoint("BOTTOM",frame,"TOP",0,29)
    frame.glow=Glow(frame,frame.icon)
    frame.baseGate=CreateFrame("Frame",nil,slot.lastGate or slot.base);frame.baseGate:SetAllPoints();frame.baseGate:EnableMouse(false)
    slot.lastGate=frame.baseGate;M.MasqueIcons.Reparent(slot.texture,frame.baseGate);slot.glow:SetParent(frame.baseGate)
    frame.timeGate=CreateFrame("Frame",nil,slot.lastTimeGate or slot.annotations);frame.timeGate:SetAllPoints();frame.timeGate:EnableMouse(false)
    slot.lastTimeGate=frame.timeGate;slot.time:SetParent(frame.timeGate);slot.count:SetParent(frame.timeGate)
    slot.nativeGates[#slot.nativeGates+1]={base=frame.baseGate,time=frame.timeGate}
    local entry=slot.entry
    frame.icon:SetDesaturated(false);frame.icon:SetAlpha(1)
    SetGlow(frame.glow,not IsMissing(entry)and entry.glow,entry.glowColor,GetTime())
    frame.icon:SetShown(not IsMissing(entry));frame.time:SetShown(not IsMissing(entry));frame.count:SetShown(not IsMissing(entry))
    if not IsMissing(entry)then
        if entry.type=="equipment"then frame.icon:SetTexture(M:TextureFile(slot.item.icon or 134400))else frame:SetIcon(frame.icon)end
        frame:SetDurationText(frame.time,S.DurationTextOptions());frame:SetApplicationCount(frame.count,{})
    end
end
local function BindNative(slot)
    slot.nativeDirty=nil
    local ids={};local entry=slot.entry
    slot.nativeAuraIDs=nil
    if entry.type=="custom" or entry.type=="stance"then
        if slot.container then slot.container:SetEnabled(false)end
        slot.nativeBound=false
        return
    end
    if entry.type=="equipment"then for id in pairs(slot.item.effects)do ids[id]=true end
    else
        if slot.spellID then ids[slot.spellID]=true end
        for id in pairs(slot.spellRanks or {})do ids[id]=true end
        if not IsTarget(entry) and IsBattleShout(slot.spellID)then
            for _,id in ipairs(battleShoutRanks)do ids[id]=true end
        end
        if slot.observedAuraID then ids[slot.observedAuraID]=true end
    end
    if not next(ids)then if slot.container then slot.container:SetEnabled(false)end;slot.nativeBound=false;return end
    local style={entry.type,tostring(slot.item and slot.item.icon or ""),tostring(entry.glow)}
    for _,v in ipairs(entry.glowColor or {})do style[#style+1]=tostring(v)end
    local styleKey=table.concat(style,":")
    if slot.container and slot.nativeStyle~=styleKey then
        slot.container:SetEnabled(false);slot.container:Hide();slot.container=nil
        if slot.missingHost then
            slot.missingHost:Hide()
            slot.missingHost,slot.missingBackdrop,slot.missingIcon,slot.missingGlow=nil,nil,nil,nil
        end
        M.MasqueIcons.Reparent(slot.texture,slot.base);slot.glow:SetParent(slot.base);slot.time:SetParent(slot.annotations);slot.count:SetParent(slot.annotations)
        slot.lastGate,slot.lastTimeGate=nil,nil
    end
    if not slot.container then
        local container=CreateFrame("AuraContainer",nil,slot,"CustomAuraContainerTemplate")
        container:SetEnabled(false);container:SetPoint("TOPLEFT",slot,"TOPLEFT",0,0);slot.container=container;slot.nativeGates={};slot.nativeStyle=styleKey
        if IsMissing(entry) and M.Compat.interface==16001 then
            local host=CreateFrame("Frame",nil,slot);host:SetAllPoints()
            local backdrop=S.CreateAuraBackdrop(host,container)
            if backdrop then
                slot.missingHost=host;slot.missingBackdrop=backdrop
                slot.missingIcon=backdrop:CreateTexture(nil,"ARTWORK");slot.missingIcon:SetAllPoints();slot.missingIcon:SetTexture(M:TextureFile(slot.customFallbackIcon))
                M.MasqueIcons.Attach(slot.missingIcon,"playerOtherMonitor",40,40)
                slot.missingGlow=Glow(backdrop,slot.missingIcon)
                backdrop:EnableMouse(true)
                backdrop:SetScript("OnEnter",slot:GetScript("OnEnter"));backdrop:SetScript("OnLeave",slot:GetScript("OnLeave"))
            end
        end
        local width=slot.missingBackdrop and S.auraBackdropLayoutWidth or 40
        container:AddAuraGroup("monitor",IsTarget(entry)and "HARMFUL|PLAYER"or "HELPFUL",{maxFrameCount=0,initializeFrame=function(frame)NativeFrame(slot,frame)end})
        container:SetFlowLayoutAnchorPoint("TOPLEFT");container:SetFlowLayoutGrowthDirection(AnchorUtil.FlowDirection.Right,AnchorUtil.FlowDirection.Down)
        container:SetFlowLayoutMaximumLineSize(width+.001)
        container:SetAuraGroupLayout("monitor",{elementSpacing=0,lineSpacing=0,elementWidth=width,elementHeight=40})
    end
    slot.container:SetEnabled(false);slot.container:SetUnit(IsTarget(entry)and "target"or "player")
    slot.boundType=entry.type
    slot.container:SetAuraGroupCandidateFilters("monitor",{includeSpellIDs=ids})
    slot.nativeAuraIDs=ids
    slot.container:SetAuraGroupMaxFrameCount("monitor",1)
    slot.container:SetEnabled(true);slot.container:UpdateAllAuras();slot.nativeBound=true

end
local function ResetNative(slot)
    if slot.container then slot.container:SetEnabled(false)end
    slot.nativeBound=false
    for _,gate in ipairs(slot.nativeGates or {})do gate.base:SetAlpha(1);gate.time:SetAlpha(1)end
end
local function Resolve(slot,entry)
    local name,id,icon=M.PetBuffs.SpellInfo(entry.value)
    if slot.auraInput~=entry.value or slot.auraType~=entry.type then slot.observedAuraID=nil end
    slot.auraInput,slot.auraType=entry.value,entry.type
    slot.entry=entry;slot.spellID=tonumber(entry.value)or id;slot.spellName=name or entry.value
    slot.spellMatchName=name or (not tonumber(entry.value) and entry.value)
    if entry.type~="custom" and entry.type~="equipment" and entry.type~="stance" then
        local spell={value=entry.value,name=slot.spellMatchName,id=slot.spellID,icon=icon}
        M.RaidBuffMonitor.ExpandBuffRanks(spell)
        if slot.spellRankRevision~=spell.revision then slot.nativeDirty=true end
        slot.spellRanks,slot.spellRankRevision=spell.ids,spell.revision
    else slot.spellRanks,slot.spellRankRevision=nil,nil end
    slot.item=entry.type=="equipment"and O.Effects(entry.slot or 13)or nil
    M.CustomMonitor.SetVisual(slot.texture,"SetTexture",M:TextureFile(slot.item and slot.item.icon or icon or 134400))
    slot.customFallbackIcon=icon or 134400
    if slot.missingBackdrop then slot.missingIcon:SetTexture(M:TextureFile(slot.customFallbackIcon))end
    slot.needsInfo=entry.type~="custom"and entry.type~="equipment"and (not icon or not slot.spellID)
    slot.nextInfo=GetTime()+1
end
local layoutTemplate="DisableUntrustedLayoutScriptsTemplate"
local function CompactSupported(o)
    return o.native and M.Compat.interface==16001 and C_XMLUtil.GetTemplateInfo(layoutTemplate)~=nil
end
local function Icon(view,o,index)
    local slot=o.otherIcons[index];if slot then return slot end
    slot=CreateFrame("Frame",nil,o.frame,o.nativeCompact and layoutTemplate or nil);slot:SetSize(40,40);slot:EnableMouse(true)
    slot.base=CreateFrame("Frame",nil,slot);slot.base:SetAllPoints();slot.base:EnableMouse(false)
    slot.texture=slot.base:CreateTexture(nil,"ARTWORK");slot.texture:SetAllPoints();slot.glow=Glow(slot.base,slot.texture)
    slot.annotations=CreateFrame("Frame",nil,slot);slot.annotations:SetAllPoints();slot.annotations:EnableMouse(false)
    slot.annotations:SetFrameLevel(slot:GetFrameLevel()+20)
    slot.time=slot.annotations:CreateFontString(nil,"OVERLAY");Font(slot.time);slot.time:SetPoint("BOTTOM",slot,"TOP",0,7)
    slot.count=slot.annotations:CreateFontString(nil,"OVERLAY");Font(slot.count,true);slot.count:SetPoint("BOTTOM",slot,"TOP",0,29)
    slot:SetScript("OnEnter",function(anchor)
        local self=slot
        if o.nativeCompact or anchor~=slot then GameTooltip:SetOwner(UIParent,"ANCHOR_CURSOR")
        else GameTooltip:SetOwner(anchor,"ANCHOR_RIGHT")end
        if self.item and self.item.id and GameTooltip.SetInventoryItem then GameTooltip:SetInventoryItem("player",self.entry.slot)
        elseif self.auraIndex and GameTooltip.SetUnitAura then GameTooltip:SetUnitAura(IsTarget(self.entry)and "target"or "player",self.auraIndex,IsTarget(self.entry)and "HARMFUL|PLAYER"or "HELPFUL")
        elseif self.spellID and GameTooltip.SetSpellByID then GameTooltip:SetSpellByID(self.spellID)else GameTooltip:AddLine(self.spellName or "",1,1,1)end
        if self.sharedWeapon then GameTooltip:AddLine(M:T("相同效果按Buff实例显示，不代表实际主副手。"),1,.82,0,true)end
        GameTooltip:Show()
    end)
    slot:SetScript("OnLeave",function()GameTooltip:Hide()end)
    if not view.preview then M.MasqueIcons.Attach(slot.texture,"playerOtherMonitor",40,40) end
    o.otherIcons[index]=slot;return slot
end
local function LayoutKind(entry)
    local kind=entry.type
    if kind=="buffFound"or kind=="debuffFound"or kind=="buffMissing"or kind=="debuffMissing"or kind=="equipment"then return kind end
    return "fixed"
end
-- A native link contributes one icon step or zero. Its empty width is one
-- unit, which the anchors subtract. For missing-buff links the game grows
-- back toward the start, consuming the step when the buff is found.
local function AnchorLinks(o,links,entries,previous,edge,direction,step,placeIcons)
    for i,entry in ipairs(entries)do
        local kind=LayoutKind(entry);local inverse=IsMissing(entry)
        local link=links[i]
        if not link then
            local frame=CreateFrame("AuraContainer",nil,o.frame,"CustomAuraContainerTemplate,"..layoutTemplate)
            link={frame=frame};links[i]=link
        end
        local frame=link.frame
        frame:SetShown(true)
        if placeIcons then
            local slot=o.otherIcons[i]
            slot:ClearAllPoints();slot:SetPoint(direction==1 and "TOPLEFT"or "TOPRIGHT",previous,edge)
            slot.rowX=nil
        end
        local grow=inverse and -direction or direction
        local startEdge=grow==1 and "TOPLEFT"or "TOPRIGHT"
        frame:ClearAllPoints()
        frame:SetPoint(startEdge,previous,edge,direction*(inverse and step+1 or -1),0)
        frame:SetFlowLayoutAnchorPoint(startEdge)
        frame:SetFlowLayoutGrowthDirection(grow==1 and AnchorUtil.FlowDirection.Right or AnchorUtil.FlowDirection.Left,AnchorUtil.FlowDirection.Down)
        frame:SetFlowLayoutMaximumLineSize(step+1.001)
        if kind~="fixed"then
            local target=IsTarget(entry)
            local filter=target and "HARMFUL|PLAYER"or "HELPFUL"
            if not link.filter then
                frame:AddAuraGroup("spacing",filter,{maxFrameCount=1,layout={elementWidth=step,elementHeight=1},
                    initializeFrame=function(button)button:SetSize(1,1);button:EnableMouse(false);button:EnableMouseMotion(false)end})
            elseif link.filter~=filter then frame:SetAuraGroupFilterString("spacing",filter)end
            if link.kind~=kind then link.spellIDs=nil end
            link.filter=filter
            frame:SetUnit(target and "target"or "player")
        end
        link.kind=kind;link.inverse=inverse;link.step=step;link.padding=nil;link.measuring=nil
        previous=frame;edge=grow==1 and "TOPRIGHT"or "TOPLEFT"
    end
    for i=#entries+1,#links do
        local link=links[i]
        if link.filter then link.frame:SetEnabled(false)end
        link.frame:Hide()
    end
    return previous,edge
end
local function CompactRow(o,entries,direction)
    if not o.nativeCompact then return end
    local row=o.compactRow
    if row and row.direction==direction and row.count==#entries then
        local same=true
        for i,entry in ipairs(entries)do if row.full[i].kind~=LayoutKind(entry)then same=false;break end end
        if same then return row end
    end
    if not row then
        row={full={},half={},origin=CreateFrame("Frame",nil,o.frame,layoutTemplate)};o.compactRow=row
        row.origin:SetSize(1,1)
    end
    local centered=direction=="CENTER";local left=direction=="LEFT"
    row.origin:ClearAllPoints();row.origin:SetPoint("TOPLEFT",o.frame,"CENTER",centered and 2 or (left and 20 or -20),13)
    local anchor,edge=AnchorLinks(o,row.half,centered and entries or {},row.origin,"TOPLEFT",-1,22,false)
    AnchorLinks(o,row.full,entries,anchor,edge,left and -1 or 1,44,true)
    row.direction=direction;row.count=#entries;row.centered=centered
    return row
end
local function SizeLink(link,spellIDs,visible)
    local frame=link.frame
    local measuring=spellIDs~=nil and link.kind~="fixed"
    if measuring and link.spellIDs~=spellIDs then
        frame:SetAuraGroupCandidateFilters("spacing",{includeSpellIDs=spellIDs})
        link.spellIDs=spellIDs
    end
    if link.filter and link.measuring~=measuring then
        frame:SetEnabled(measuring);link.measuring=measuring
    end
    local padding=not measuring and (not not visible)~=link.inverse and link.step+1 or 1
    if link.padding~=padding then frame:SetFlowLayoutPadding(padding,0,0,0);link.padding=padding end
end
local function ItemFingerprint(item)
    local ids={};for id in pairs(item.effects)do ids[#ids+1]=id end;table.sort(ids)
    local text={tostring(item.id),tostring(item.icon),tostring(item.enchant),tostring(item.gem)}
    for _,id in ipairs(ids)do text[#text+1]=tostring(id)..":"..tostring(item.effects[id].cooldown)end
    return table.concat(text,":")
end
local function WeaponAuras(o,auras)
    local groups={}
    for _,slot in ipairs(o.otherIcons)do
        slot.sharedWeapon=false
        if slot.entry and slot.item and (slot.entry.slot==16 or slot.entry.slot==17)then
            for spell in pairs(slot.item.effects)do
                local group=groups[spell]or {};groups[spell]=group
                group[slot.entry.slot]=slot.fingerprint
            end
        end
    end
    o.weaponAuraBindings=o.weaponAuraBindings or {}
    local assignments={};local retained={}
    for spell,hands in pairs(groups)do
        if hands[16]and hands[17]then
            for _,slot in ipairs(o.otherIcons)do
                if slot.entry and slot.item and hands[slot.entry.slot]and slot.item.effects[spell]then slot.sharedWeapon=true end
            end
            if auras then
                local prior=o.weaponAuraBindings[spell]or {hands={},bindings={}}
                local current=auras.instancesByID[spell]or {};local available,times={},{};local used={};local selected={}
                for _,aura in ipairs(current)do available[aura.monitorKey]=aura;times[aura.monitorTimeKey]=aura end
                -- Match existing instance IDs before assigning newly seen ones.
                -- Never move the remaining buff into the other empty position.
                for _,hand in ipairs({16,17})do
                    local key=prior.hands[hand]==hands[hand]and prior.bindings[hand]
                    local match=key and available[key]
                    if not match and prior.hands[hand]==hands[hand]and prior.times then match=times[prior.times[hand]]end
                    if match and not used[match.monitorKey]then selected[hand]=match;used[match.monitorKey]=true end
                end
                for _,aura in ipairs(current)do
                    if not used[aura.monitorKey]then
                        if aura.monitorLegacy then
                            for _,hand in ipairs({16,17})do
                                if not selected[hand]and prior.bindings[hand]and prior.hands[hand]==hands[hand]then
                                    selected[hand]=aura;used[aura.monitorKey]=true;break
                                end
                            end
                        end
                    end
                    if not used[aura.monitorKey]then
                        for _,hand in ipairs({16,17})do
                            if not selected[hand]then selected[hand]=aura;used[aura.monitorKey]=true;break end
                        end
                    end
                end
                local bindings,previousTimes={},{}
                for hand,aura in pairs(selected)do bindings[hand]=aura.monitorKey;previousTimes[hand]=aura.monitorTimeKey end
                retained[spell]={hands=hands,bindings=bindings,times=previousTimes};assignments[spell]=selected
            else retained[spell]=o.weaponAuraBindings[spell]end
        end
    end
    o.weaponAuraBindings=retained
    return assignments
end
local TrackEquipment
function O.Configure(view,o)
    o.otherIcons=o.otherIcons or {};o.entries=O.Entries(view.byID[o.spec.parent]);o.native=not view.preview and NativeAvailable()
    o.nativeCompact=CompactSupported(o)
    S.ResetMonitorRefresh(o)
    o.otherKinds={}
    o.otherVisualDirty=true
    o.playerAuras,o.targetAuras,o.weaponAuras,o.weaponIDs=nil,nil,nil,nil
    o.nextEquipmentExpiry=nil
    o.nextDiscovery=GetTime()+1
    for _,entry in ipairs(o.entries) do
        local kind=entry.type
        o.otherKinds[kind]=true
        if entry.displayWhen=="boss" then o.otherKinds.boss=true end
        if IsTarget(entry) then o.otherKinds.target=true
        elseif kind=="buffFound" or kind=="buffMissing" or kind=="equipment" then o.otherKinds.player=true end
    end
    if o.otherKinds.equipment and not view.preview then TrackEquipment(false) end
    for i,entry in ipairs(o.entries)do
        local slot=Icon(view,o,i)
        if slot.entry~=entry then slot.wasCondition=nil end
        ResetNative(slot);Resolve(slot,entry);M.CustomMonitor.SetText(slot.time,"");M.CustomMonitor.SetText(slot.count,"");Font(slot.time);Font(slot.count,true)
        if slot.item then slot.fingerprint=ItemFingerprint(slot.item)end
        if o.native then if not InCombatLockdown()then BindNative(slot)else slot.nativeDirty=true end end
    end
    for i=#o.entries+1,#o.otherIcons do local slot=o.otherIcons[i];M.CustomMonitor.SetVisual(slot,"SetShown",false);slot.entry=nil;ResetNative(slot)end
    M.CustomMonitor.Sync(view,o,o.otherIcons,O.Paint)
end
O.timers={}
local function SaveTimer(key,record,now)
    local clock=Number(Safe(time))
    if clock then
        M.db.otherMonitorEquipmentTimers=M.db.otherMonitorEquipmentTimers or {}
        M.db.otherMonitorEquipmentTimers[key]=clock+math.max(0,record.expires-now)
    end
end
local function TimerRecord(item,spell,cooldown,now)
    local guid=Safe(UnitGUID,"player");if not Readable(guid)or not guid then return end
    -- Trinkets keep their ICD when moved between the two slots or into a bag.
    local trinket=item.slot==13 or item.slot==14
    local key=guid..":"..(trinket and "trinket"or tostring(item.slot))..":"..tostring(item.id)..":"..tostring(item.enchant)..":"..spell
    local record=O.timers[key]
    if not record then
        local saved=M.db.otherMonitorEquipmentTimers or {};local stamp=Number(saved[key]);local clock=Number(Safe(time))
        if trinket then
            for _,position in ipairs({13,14})do
                local legacy=guid..":"..position..":"..tostring(item.id)..":"..tostring(item.enchant)..":"..spell
                local old=O.timers[legacy];local prior=Number(saved[legacy])
                if old and old.expires>now and clock then prior=math.max(prior or 0,clock+old.expires-now)end
                if prior then stamp=math.max(stamp or 0,prior)end
                saved[legacy]=nil;O.timers[legacy]=nil
            end
        end
        record={expires=stamp and clock and stamp>clock and now+math.min(cooldown,stamp-clock)or 0};O.timers[key]=record
        if record.expires>now then SaveTimer(key,record,now)end
    end
    return record,key
end
local function Timer(slot,spell,cooldown,aura,now)
    if not cooldown or cooldown<=0 then return end
    local record,key=TimerRecord(slot.item,spell,cooldown,now);if not record then return end
    if aura then
        local expires,duration=Number(aura.expirationTime),Number(aura.duration)
        if expires and duration and expires>0 and duration>0 then
            local start=expires-duration
            if not record.start and record.expires>now then
                -- A reload or aura refresh must preserve an already saved ICD.
                record.start=start
            elseif not record.start or (start>record.start+.1 and record.expires<=now)then
                record.start=start;record.expires=start+cooldown
                SaveTimer(key,record,now)
            end
        end
    end
    return record.expires
end
local function PublicCooldown(item,now)
    local finish
    local function Include(start,duration)
        start,duration=Number(start),Number(duration)
        if start and duration and start>0 and duration>1.5 and start+duration>now then
            finish=math.max(finish or 0,start+duration)
        end
    end
    local enabled
    if Number(Safe(GetInventoryItemID,"player",item.slot))==item.id then
        local start,duration;start,duration,enabled=Safe(GetInventoryItemCooldown,"player",item.slot)
        Include(start,duration)
    end
    if item.id then
        Include(Safe(GetItemCooldown,item.id))
        if C_Item and C_Item.GetItemCooldown~=GetItemCooldown then Include(Safe(C_Item.GetItemCooldown,item.id))end
    end
    return finish,Number(enabled)
end
local function EquipCooldown(item,now)
    if not item or not item.id then return end
    local public,enabled=PublicCooldown(item,now)
    if next(item.effects)==nil then return end
    local cooldown
    for _,effect in pairs(item.effects)do
        if effect.cooldown and effect.cooldown>0 then cooldown=math.max(cooldown or 0,effect.cooldown)end
    end
    local _,useSpell=Safe(C_Item and C_Item.GetItemSpell or GetItemSpell,item.id)
    if enabled==nil then enabled=item.cooldownEnabled end
    local usable=enabled~=0 and ((Number(useSpell)and useSpell>0)or
        ((item.slot==13 or item.slot==14)and enabled==1))
    -- Known passive effects restart their own ICD; active equipment uses the
    -- equip lock instead of its full use cooldown. Prefer a public timer.
    -- Keep this separate from proc timers so a later buff can start its ICD.
    if usable then cooldown=30 end
    if not cooldown and not public then return end
    local record,key=TimerRecord(item,"equip",604800,now)
    if record then
        record.expires=math.max(record.expires,public or now+cooldown)
        SaveTimer(key,record,now)
    end
end
TrackEquipment=function(changed)
    local current={}
    for position=1,19 do
        local item=O.Effects(position);current[position]=item
        local _,enabled=PublicCooldown(item,GetTime());item.cooldownEnabled=enabled
    end
    if not O.equipped then O.equipped=current;return end
    if not changed then return end
    local now=GetTime();local pending={}
    for position=1,19 do
        local before,after=O.equipped[position],current[position]
        -- Effect metadata may arrive later; it does not mean a new equip.
        if before.id~=after.id or before.enchant~=after.enchant or before.gem~=after.gem then
            if before.id then pending[position..":old"]=before end
            if after.id then pending[position..":new"]=after end
        end
    end
    O.equipped=current
    for _,item in pairs(pending)do
        -- Prefer the new slot when the same item moved: its public API now
        -- describes the correct item. Unequipped items retain their own ICD.
        if item.slot==13 or item.slot==14 then
            for _,position in ipairs({13,14})do if current[position].id==item.id then item=current[position];break end end
        end
        EquipCooldown(item,now)
    end
end
local function Equipment(slot,auras,now,weaponAuras,trackStacks)
    local active,expires,hasFixed=false,nil,false
    local duration,stacks
    local cdExpires
    cdExpires=PublicCooldown(slot.item,now)
    local swap=TimerRecord(slot.item,"equip",604800,now)
    if swap and swap.expires>now then cdExpires=math.max(cdExpires or 0,swap.expires)end
    if cdExpires then hasFixed=true end
    for spell,effect in pairs(slot.item.effects)do
        local aura=auras and auras.byID[spell]
        if (slot.item.slot==16 or slot.item.slot==17)and weaponAuras[spell]then aura=weaponAuras[spell][slot.item.slot]end
        if aura then
            local finish=Number(aura.expirationTime)
            if not finish or finish==0 or finish>now then
                if not expires or (finish and finish>expires)then
                    expires,duration=finish,Number(aura.duration)
                    if trackStacks then stacks=aura.applications end
                end
                active=true
            else aura=nil end
        end
        if effect.cooldown and effect.cooldown>0 then hasFixed=true end
        local finish=Timer(slot,spell,effect.cooldown,aura,now)
        if finish and (not cdExpires or finish>cdExpires)then cdExpires=finish end
    end
    slot.active=active;slot.itemCooldownEnd=cdExpires
    if active then slot.expires=expires and expires>0 and expires or nil;slot.auraDuration=duration
    else slot.expires=cdExpires;slot.auraDuration=nil end
    slot.stacks=stacks
    slot.faded=not active and hasFixed and cdExpires~=nil and cdExpires>now or false
    slot.fixedCooldown=hasFixed;slot.condition=active;slot.show=active or slot.faded;slot.rawKnown=auras~=nil
end
-- Reuse the equipment timer and stance readers in the class skill row.
function O.RefreshSkillEntries(o,now)
    local stanceID,stanceName,stanceIcon
    local playerAuras,weaponAuras
    if o.skillKinds.stance then stanceID,stanceName,stanceIcon=ActiveStance()end
    if o.skillKinds.equipment or o.skillKinds.stance then
        if o.skillKinds.equipment and S.MonitorRefreshDue(o,"skillEquipment",now,1) then
            TrackEquipment(not not O.equipped)
        end
        local context={weaponIDs={},otherIcons=o.skillIcons,weaponAuraBindings=o.skillWeaponBindings}
        for _,slot in ipairs(o.skillIcons)do
            local entry=slot.entry
            if entry and entry.type=="equipment" then
                slot.item=O.Effects(entry.slot or 13)
                slot.fingerprint=ItemFingerprint(slot.item)
                if slot.item.slot==16 or slot.item.slot==17 then
                    for id in pairs(slot.item.effects)do context.weaponIDs[id]=true end
                end
            end
        end
        local snapshot=Auras("player","HELPFUL",context.weaponIDs)
        playerAuras=snapshot and snapshot.complete and snapshot or nil
        if o.skillKinds.equipment then weaponAuras=WeaponAuras(context,playerAuras)end
        o.skillWeaponBindings=context.weaponAuraBindings
    end
    for _,slot in ipairs(o.skillIcons)do
        local entry=slot.entry
        if entry and entry.type=="equipment" then
            Equipment(slot,playerAuras,now,weaponAuras or {})
            M.CustomMonitor.SetVisual(slot.texture,"SetTexture",M:TextureFile(slot.item.icon or 134400))
        elseif entry and entry.type=="stance" then
            local form=stanceID~=nil and (slot.spellID==stanceID or (slot.selectedFamily and slot.selectedFamily[stanceID])
                or (stanceName and stanceName==slot.auraMatchName))
            local aura=playerAuras and (playerAuras.byID[slot.spellID] or playerAuras.byName[slot.auraMatchName])
            if playerAuras and slot.selectedFamily and not aura then
                for id in pairs(slot.selectedFamily)do
                    aura=playerAuras.byID[id]
                    if aura then break end
                end
            end
            slot.active=not not (form or aura)
            local icon=form and stanceIcon or aura and aura.icon
            if Readable(icon) and icon then M.CustomMonitor.SetVisual(slot.texture,"SetTexture",M:TextureFile(icon))end
        end
    end
end

local function Refresh(view,o,now,combat)
    local kinds=o.otherKinds
    local equipment=kinds.equipment and S.MonitorRefreshDue(o,"equipment",now,1)
    local itemCooldown=kinds.equipment and S.MonitorRefreshDue(o,"itemCooldown",now,.5)
    local player=kinds.player and S.MonitorRefreshDue(o,"player",now,1)
    local target=kinds.target and S.MonitorRefreshDue(o,"target",now,1)
    local stance=kinds.stance and S.MonitorRefreshDue(o,"stance",now,1)
    local info=S.MonitorRefreshDue(o,"info",now,1)
    local boss=o.loadBossActive
    if kinds.boss and (o.otherLoadDirty or o.lastCombat~=combat or o.otherVisualDirty
        or S.MonitorRefreshDue(o,"boss",now,.2)) then
        boss=BossActive(o,combat)
    end
    if not kinds.boss then boss=false end
    local loadChanged=o.lastCombat~=combat or o.loadBossActive~=boss or o.otherLoadDirty
    o.lastCombat,o.loadBossActive,o.otherLoadDirty=combat,boss,nil
    local expires=kinds.equipment and o.nextEquipmentExpiry and now>=o.nextEquipmentExpiry
    if not (equipment or itemCooldown or player or target or stance or info or loadChanged or expires) then return false end
    if equipment then TrackEquipment(true) end
    local equipmentChanged=false
    for _,slot in ipairs(o.otherIcons)do
        local entry=slot.entry
        if entry then
            if info and slot.needsInfo and now>=(slot.nextInfo or 0)then
                local old=slot.spellID;Resolve(slot,entry)
                if o.native and old~=slot.spellID then
                    if not InCombatLockdown()then BindNative(slot)else slot.nativeDirty=true end
                end
            end
            if entry.type=="equipment"then
                if equipment then
                    local item=O.Effects(entry.slot or 13);local fingerprint=ItemFingerprint(item)
                    if slot.fingerprint~=fingerprint then
                        slot.item=item;slot.fingerprint=fingerprint;M.CustomMonitor.SetVisual(slot.texture,"SetTexture",M:TextureFile(item.icon or 134400));slot.wasCondition=false
                        equipmentChanged=true
                        if o.native then if not InCombatLockdown()then BindNative(slot)else slot.nativeDirty=true end end
                    else slot.item=item end
                end
            end
        end
    end
    if equipmentChanged or (equipment and not o.weaponIDs) then
        local main,off
        for _,slot in ipairs(o.otherIcons) do
            if slot.entry and slot.item then
                if slot.entry.slot==16 then main=slot.item.effects end
                if slot.entry.slot==17 then off=slot.item.effects end
            end
        end
        o.weaponIDs={}
        if main and off then
            for id in pairs(main) do if off[id] then o.weaponIDs[id]=true end end
        end
    end
    if player or equipmentChanged then
        o.playerAuras=Auras("player","HELPFUL",o.weaponIDs)
        if kinds.equipment then
            local snapshot=o.playerAuras
            o.weaponAuras=WeaponAuras(o,snapshot and snapshot.complete and snapshot or nil)
        end
    end
    if target then
        o.targetAuras=M.Compat.Bool(Safe(UnitExists,"target")) and Auras("target","HARMFUL|PLAYER") or nil
    end
    local playerAuras,targetAuras=o.playerAuras,o.targetAuras
    local equipmentAuras=playerAuras and playerAuras.complete and playerAuras or nil
    local refreshEquipment=equipmentChanged or itemCooldown or player or expires
    if refreshEquipment then o.nextEquipmentExpiry=nil end
    local stanceRead,stanceID,stanceName,stanceIcon
    for _,slot in ipairs(o.otherIcons)do
        local entry=slot.entry
        if entry then
            local kind=entry.type
            local changed
            if kind=="equipment"then
                if refreshEquipment then
                    Equipment(slot,equipmentAuras,now,o.weaponAuras or {},true)
                    if slot.faded and (not o.nextEquipmentExpiry or slot.expires<o.nextEquipmentExpiry) then
                        o.nextEquipmentExpiry=slot.expires
                    end
                    changed=true
                end
            elseif kind=="stance"then
                if stance or info then
                    if not stanceRead then stanceID,stanceName,stanceIcon=ActiveStance();stanceRead=true end
                    local active=stanceID~=nil and (slot.spellID==stanceID
                        or (stanceName~=nil and stanceName==slot.spellMatchName))
                    slot.active,slot.condition,slot.show,slot.rawKnown=active,active,active,true
                    slot.faded,slot.expires,slot.stacks,slot.auraIndex=false,nil,nil,nil
                    if active and Readable(stanceIcon) and stanceIcon~=nil then
                        M.CustomMonitor.SetVisual(slot.texture,"SetTexture",M:TextureFile(stanceIcon))
                    end
                    changed=true
                end
            elseif kind~="custom" and (info or (IsTarget(entry) and target) or (not IsTarget(entry) and player))then
                local auras=playerAuras
                if IsTarget(entry) then auras=targetAuras end
                local aura=Find(auras,entry,slot.spellID,slot.spellMatchName);local present=aura~=nil
                if aura and o.native and slot.spellMatchName then
                    local id=Number(aura.spellId) or Number(aura.spellID)
                    if id and not (slot.nativeAuraIDs and slot.nativeAuraIDs[id])then
                        slot.observedAuraID=id;slot.nativeDirty=true
                    end
                end
                slot.active=present;slot.condition=IsMissing(entry)and not present or (not IsMissing(entry)and present)
                if IsTarget(entry)and not auras then slot.condition=false end
                slot.rawKnown=present or (auras and auras.complete)or false
                slot.show=slot.condition and slot.rawKnown;slot.faded=false;slot.expires=not IsMissing(entry)and aura and Number(aura.expirationTime)or nil
                slot.stacks=not IsMissing(entry)and aura and aura.applications or nil;slot.auraIndex=aura and auras.indices[aura]
                changed=true
            end
            if o.native and slot.nativeDirty and not InCombatLockdown()then BindNative(slot)end
            -- Protected aura existence never drives Lua sounds or hidden timers.
            local known=slot.rawKnown
            if kind~="custom" and (changed or loadChanged) then
                local soundAllowed=O.SoundAllowed(o,entry,combat,boss)
                if not soundAllowed then slot.wasCondition=false
                elseif known then
                    local condition=slot.condition
                    if condition and not slot.wasCondition and o.frame:IsVisible()and not(view.preview or(M.editor and M.editor.window:IsShown()))then O.Play(entry)end
                    slot.wasCondition=condition
                end
            end
        end
    end
    return true
end
function O.Paint(view,o,animateOnly)
    local group=view.byID[o.spec.parent];local enabled=group.enabled~=false and o.spec.enabled~=false
    local shown=(view.preview or enabled)and not(view.hidden and view.hidden[o.spec.id])
    if not view.preview and group.hideWithoutTarget and not M.Compat.Bool(Safe(UnitExists,"target"))then shown=false end
    if o.frame:IsShown()~=shown then o.frame:SetShown(shown)end
    if not enabled and not view.preview then return end
    local now=GetTime()
    if now>=(o.nextDiscovery or 0)then
        local current=O.Entries(group);local changed=#current~=#(o.entries or {})
        if not changed then for i,entry in ipairs(current)do if entry~=o.entries[i]then changed=true;break end end end
        if changed then O.Configure(view,o)end
        o.nextDiscovery=now+1
    end
    local entries=o.entries or {}
    if view.preview and #entries==0 then
        local equipment=false
        for _,entry in ipairs(group.otherMonitors or {})do if entry.type=="equipment"then equipment=true;break end end
        if not equipment then entries=samples end
    end
    local displayed=o.displayedIcons or {};o.displayedIcons=displayed
    local combat=not view.preview and CombatActive(o)
    local direction=S.Direction(group)
    local refreshed=not view.preview and #entries>0 and Refresh(view,o,now,combat)
    if not view.preview and not o.native and not o.otherKinds.custom and not refreshed
        and not o.otherVisualDirty and direction==o.otherDirection then
        for _,slot in ipairs(displayed) do
            Time(slot.time,slot.expires,now)
            if slot.entry.glow and slot.condition then SetGlow(slot.glow,true,slot.entry.glowColor,now)end
        end
        return
    end
    o.otherVisualDirty=nil
    o.otherDirection=direction
    for index=#displayed,1,-1 do displayed[index]=nil end
    local row=not view.preview and CompactRow(o,entries,direction)
    for i,entry in ipairs(entries)do
        local slot=Icon(view,o,i);if slot.entry~=entry then Resolve(slot,entry)end
        local allowed=LoadAllowed(entry,combat,o.loadBossActive)
        local custom=entry.type=="custom"and M.CustomMonitor.Apply(o,slot,view.preview,allowed)
        local raw=slot.rawKnown
        local native=not view.preview and allowed and o.native and slot.nativeBound and not raw
        if slot.container then
            slot.container:SetAlpha(allowed and not raw and 1 or 0)
            if raw then
                for _,gate in ipairs(slot.nativeGates or {})do gate.base:SetAlpha(1);gate.time:SetAlpha(1)end
            end
        end
        local eligible=not IsTarget(entry)or M.Compat.Bool(Safe(UnitExists,"target"))
        local nativeMissing=native and eligible and IsMissing(entry) and slot.missingBackdrop~=nil
        local nativeFound=native and eligible and not IsMissing(entry) and not slot.rawKnown
        local visible=view.preview or (allowed and eligible and (slot.show==true or nativeFound or nativeMissing))
        if row then
            local spellIDs=visible and (nativeMissing or (nativeFound and not slot.show)) and slot.nativeAuraIDs or nil
            SizeLink(row.full[i],spellIDs,visible)
            if row.centered then SizeLink(row.half[i],spellIDs,visible)end
        end
        M.CustomMonitor.SetVisual(slot,"SetShown",visible)
        local baseAlpha=native and not IsMissing(entry)and (entry.type~="equipment"or not slot.show)and 0 or 1
        M.CustomMonitor.SetVisual(slot,"EnableMouse",not view.preview and not (nativeMissing or (nativeFound and not slot.show)))
        if slot.missingHost then
            M.CustomMonitor.SetVisual(slot.missingHost,"SetShown",nativeMissing)
            if nativeMissing then SetGlow(slot.missingGlow,entry.glow,entry.glowColor,now);baseAlpha=0 end
        end
        M.CustomMonitor.SetVisual(slot.base,"SetAlpha",baseAlpha);M.CustomMonitor.SetVisual(slot.annotations,"SetAlpha",baseAlpha)
        if visible then displayed[#displayed+1]=slot end
        if view.preview then
            M.CustomMonitor.SetVisual(slot.texture,"SetDesaturated",false);M.CustomMonitor.SetVisual(slot.texture,"SetAlpha",1)
            local noTimer=IsMissing(entry) or entry.type=="stance"
            M.CustomMonitor.SetText(slot.time,custom and (custom.text or "")or(noTimer and ""or S.FormatCountdown(30-i)));M.CustomMonitor.SetText(slot.count,custom and tostring(custom.count or "")or(noTimer and ""or "2"))
            SetGlow(slot.glow,custom and custom.glow or entry.glow,entry.glowColor,now)
        else
            M.CustomMonitor.SetVisual(slot.texture,"SetDesaturated",slot.faded==true);M.CustomMonitor.SetVisual(slot.texture,"SetAlpha",slot.faded and .5 or 1)
            if custom and custom.text then M.CustomMonitor.SetText(slot.time,custom.text)else Time(slot.time,slot.expires,now)end
            if custom then M.CustomMonitor.SetText(slot.count,tostring(custom.count or ""))else Count(slot.count,slot.stacks)end
            local glow=entry.glow;if custom and custom.glow~=nil then glow=custom.glow end
            SetGlow(slot.glow,glow and slot.condition,entry.glowColor,now)
            if native then
                -- Gates are ordinary siblings outside the native tree. Use
                -- only readable aura conditions; never query native buttons.
                local present=slot.rawKnown and slot.active
                for _,gate in ipairs(slot.nativeGates or {})do
                    gate.base:SetAlpha(present and 0 or 1);gate.time:SetAlpha(present and 0 or 1)
                end
            end
        end
    end
    -- Keep configured slots/buff bindings stable; only visible icons occupy
    -- positions in the live row. Preview still includes every configured icon.
    o.rowCount=#displayed;local width=math.max(1,#displayed*44-4)
    if width~=o.rowWidth then o.frame:SetSize(width,66);o.rowWidth=width end
    if row then return end
    for index,slot in ipairs(displayed)do
        local x=S.IconOffset(group,index,#displayed)
        if slot.rowX~=x then slot:ClearAllPoints();slot:SetPoint("CENTER",o.frame,"CENTER",x,-7);slot.rowX=x end
    end
end
local events={UNIT_AURA=true,PLAYER_TARGET_CHANGED=true,PLAYER_ENTERING_WORLD=true,PLAYER_EQUIPMENT_CHANGED=true,
    UPDATE_SHAPESHIFT_FORM=true,UPDATE_SHAPESHIFT_FORMS=true,
    UNIT_INVENTORY_CHANGED=true,BAG_UPDATE_COOLDOWN=true,BAG_UPDATE_DELAYED=true,SPELL_UPDATE_COOLDOWN=true,
    GET_ITEM_INFO_RECEIVED=true,PLAYER_REGEN_ENABLED=true,PLAYER_REGEN_DISABLED=true,SPELLS_CHANGED=true,
    ENCOUNTER_START=true,ENCOUNTER_END=true,INSTANCE_ENCOUNTER_ENGAGE_UNIT=true}
function O.Event(view,event,unit)
    if not events[event]or (event=="UNIT_AURA"and unit~="player"and unit~="target")then return end
    if event=="UNIT_INVENTORY_CHANGED"and unit~="player"then return end
    local o=view.nodes.playerOtherMonitorIcons;if not o or not o.monitorDirty then return end
    if event=="PLAYER_REGEN_DISABLED" then o.combatActive=true
    elseif event=="PLAYER_REGEN_ENABLED" then o.combatActive=false
    elseif event=="PLAYER_ENTERING_WORLD" then o.combatActive=nil end
    if event=="ENCOUNTER_START"then o.encounterActive=true
    elseif event=="ENCOUNTER_END"then o.encounterActive=false
    elseif event=="PLAYER_ENTERING_WORLD"or event=="PLAYER_REGEN_ENABLED"then o.encounterActive=nil end
    if event=="UNIT_AURA" then
        S.InvalidateMonitor(o,unit=="player" and "player" or "target")
    elseif event=="SPELL_UPDATE_COOLDOWN" or event=="BAG_UPDATE_COOLDOWN" then
        S.InvalidateMonitor(o,"itemCooldown")
    elseif event=="PLAYER_EQUIPMENT_CHANGED" or event=="UNIT_INVENTORY_CHANGED"
        or event=="BAG_UPDATE_DELAYED" or event=="GET_ITEM_INFO_RECEIVED" then
        S.InvalidateMonitor(o,"equipment",true)
        S.InvalidateMonitor(o,"itemCooldown",true)
        o.nextDiscovery=0
    elseif event=="UPDATE_SHAPESHIFT_FORM" or event=="UPDATE_SHAPESHIFT_FORMS" then
        S.InvalidateMonitor(o,"stance")
    elseif event=="PLAYER_TARGET_CHANGED" then
        S.InvalidateMonitor(o,"target",true)
        o.otherVisualDirty=true
    elseif event=="PLAYER_ENTERING_WORLD" then
        S.ResetMonitorRefresh(o)
    else
        o.otherLoadDirty=true
        if event=="SPELLS_CHANGED" or event=="PLAYER_REGEN_ENABLED" then
            S.InvalidateMonitor(o,"info",true)
        end
    end
    if event=="PLAYER_TARGET_CHANGED"then
        for _,slot in ipairs(o.otherIcons or {})do if slot.entry and slot.container and IsTarget(slot.entry)then slot.container:UpdateAllAuras()end end
        local row=o.compactRow
        if row then
            for i=1,row.count do
                if row.full[i].kind=="debuffFound"or row.full[i].kind=="debuffMissing"then
                    row.full[i].frame:UpdateAllAuras()
                    if row.centered then row.half[i].frame:UpdateAllAuras()end
                end
            end
        end
    end
    if event=="SPELLS_CHANGED"or event=="PLAYER_REGEN_ENABLED"or event=="PLAYER_ENTERING_WORLD"then
        for _,slot in ipairs(o.otherIcons or {})do
            if slot.entry and slot.entry.type~="equipment"then
                local old=slot.spellID;Resolve(slot,slot.entry)
                if o.native and (old~=slot.spellID or slot.nativeDirty)then
                    if not InCombatLockdown()then BindNative(slot)else slot.nativeDirty=true end
                end
            end
        end
    end
    if (event=="PLAYER_EQUIPMENT_CHANGED"or event=="UNIT_INVENTORY_CHANGED"or event=="GET_ITEM_INFO_RECEIVED")
        and M.editor and M.editor.window:IsShown()and M.selection=="playerOtherMonitor"then M:RefreshProperties()end
end
