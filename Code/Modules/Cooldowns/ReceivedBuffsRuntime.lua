local _,M=...
local I,S=M.ReceivedBuffs,M.PlayerSkillMonitor
local Safe,Number,Readable=I.Safe,I.Number,I.Readable
local function Swipe(parent)
    local swipe=CreateFrame("Cooldown",nil,parent,"CooldownFrameTemplate")
    swipe:SetAllPoints();swipe:EnableMouse(false);swipe:SetReverse(true)
    swipe:SetDrawEdge(false);swipe:SetDrawBling(false);Safe(swipe.SetHideCountdownNumbers,swipe,true)
    swipe.noCooldownCount=true
    return swipe
end
local function PaintSwipe(swipe,enabled,expires,duration,now)
    local start=enabled and expires and expires>now and duration and duration>0 and expires-duration or nil
    if swipe.start==start and swipe.duration==duration then return end
    swipe.start,swipe.duration=start,duration
    if start then swipe:SetCooldown(start,duration)
    elseif swipe.Clear then swipe:Clear()
    else swipe:SetCooldown(0,0)end
end
local function Font(text)
    text:SetFont(M:EffectiveFontPath(M.MYRIAD),16,"OUTLINE");text:SetTextColor(1,1,1,1);text:SetJustifyH("CENTER")
    text:SetShadowColor(0,0,0,0);text:SetShadowOffset(0,0)
end
local function NativeAvailable()
    local interface=M.Compat.interface or 0
    if interface~=16001 and interface<120000 then return false end
    if not C_XMLUtil or not C_XMLUtil.GetTemplateInfo then return false end
    if not C_XMLUtil.GetTemplateInfo("CustomAuraContainerTemplate")and not InCombatLockdown()and C_AddOns then Safe(C_AddOns.LoadAddOn,"Blizzard_AuraContainer")end
    return C_XMLUtil.GetTemplateInfo("CustomAuraContainerTemplate")~=nil
end
local function OtherPlayer(source)
    if not Readable(source)or type(source)~="string"then return false end
    for _,own in ipairs({"player","pet","vehicle"})do
        if source==own or M.Compat.Bool(Safe(UnitIsUnit,source,own))then return false end
    end
    local player=Safe(UnitIsPlayer,source);local controlled=Safe(UnitPlayerControlled,source)
    if M.Compat.Bool(player)or M.Compat.Bool(controlled)then return true end
    -- Old clients may not expose UnitPlayerControlled for pet unit tokens.
    return type(player)=="nil"and type(controlled)=="nil"and (source:match("^party%d+$")~=nil or source:match("^raid%d+$")~=nil)
end
local function Resolve(slot,entry)
    local spell=M.RaidBuffMonitor.ResolveValue(entry.value)
    if entry.value~="" and not spell.id then M.RaidBuffMonitor.RequestBuffName(entry.value)end
    local key=entry.value..":"..tostring(spell.id)..":"..tostring(spell.revision)
    local changed=slot.lookupKey~=key;slot.lookupKey=key;slot.spell=spell
    slot.texture:SetTexture(M:TextureFile(spell.icon or 134400))
    return changed
end
local function Bind(slot)
    slot.pending=nil;slot.bound=false
    if slot.container then slot.container:SetEnabled(false)end
    if not slot.spell.id then return end
    if not slot.container then
        local container=CreateFrame("AuraContainer",nil,slot,"CustomAuraContainerTemplate")
        container:SetEnabled(false);container:SetPoint("TOPLEFT",slot,"TOPLEFT",0,0);slot.container=container
        container:AddAuraGroup("received","HELPFUL|!PLAYER",{maxFrameCount=0,initializeFrame=function(frame)
            frame:SetSize(40,40);frame:EnableMouse(false);frame:EnableMouseMotion(true)
            frame:SetTooltipAnchorPoint("ANCHOR_RIGHT");frame:SetHideTooltipInCombat(false)
            slot.nativeFrame=frame
            frame.icon=frame:CreateTexture(nil,"ARTWORK");frame.icon:SetAllPoints();M.MasqueIcons.Attach(frame.icon,"receivedBuffs",40,40);frame:SetIcon(frame.icon)
            frame.time=frame:CreateFontString(nil,"OVERLAY");Font(frame.time);frame.time:SetPoint("BOTTOM",frame,"TOP",0,7)
            frame.count=frame:CreateFontString(nil,"OVERLAY");Font(frame.count);frame.count:SetPoint("BOTTOM",frame,"TOP",0,29)
            frame:SetDurationText(frame.time,S.DurationTextOptions());frame:SetApplicationCount(frame.count,{})
            if frame.SetDurationCooldown then
                slot.nativeSwipe=Swipe(frame);slot.nativeSwipe:SetDrawSwipe(slot.showSwipe)
                frame:SetDurationCooldown(slot.nativeSwipe)
            end
        end})
        container:SetFlowLayoutAnchorPoint("TOPLEFT");container:SetFlowLayoutGrowthDirection(AnchorUtil.FlowDirection.Right,AnchorUtil.FlowDirection.Down)
        container:SetFlowLayoutMaximumLineSize(40.001)
        container:SetAuraGroupLayout("received",{elementSpacing=0,lineSpacing=0,elementWidth=40,elementHeight=40})
    end
    slot.container:SetUnit("player")
    slot.container:SetAuraGroupCandidateFilters("received",{includeSpellIDs=slot.spell.ids or {[slot.spell.id]=true},isFromPlayerOrPlayerPet=false})
    slot.container:SetAuraGroupMaxFrameCount("received",1);slot.container:SetEnabled(true);slot.container:UpdateAllAuras();slot.bound=true
end
local function Icon(view,o,index)
    local slot=o.buffIcons[index];if slot then return slot end
    slot=CreateFrame("Frame",nil,o.frame);slot:SetSize(40,40);slot:EnableMouse(false);slot:EnableMouseMotion(true)
    slot.base=CreateFrame("Frame",nil,slot);slot.base:SetAllPoints();slot.base:EnableMouse(false)
    slot.texture=slot.base:CreateTexture(nil,"ARTWORK");slot.texture:SetAllPoints()
    slot.swipe=Swipe(slot.base)
    slot.time=slot.base:CreateFontString(nil,"OVERLAY");Font(slot.time);slot.time:SetPoint("BOTTOM",slot,"TOP",0,7)
    slot.count=slot.base:CreateFontString(nil,"OVERLAY");Font(slot.count);slot.count:SetPoint("BOTTOM",slot,"TOP",0,29)
    slot:SetScript("OnEnter",function(self)
        GameTooltip:SetOwner(self,"ANCHOR_RIGHT")
        if self.auraIndex and GameTooltip.SetUnitAura then GameTooltip:SetUnitAura("player",self.auraIndex,"HELPFUL")
        elseif self.spell.id and GameTooltip.SetSpellByID then GameTooltip:SetSpellByID(self.spell.id)
        else GameTooltip:SetText(self.spell.name or "",1,1,1,1,true)end
        GameTooltip:Show()
    end)
    slot:SetScript("OnLeave",function()GameTooltip:Hide()end)
    if not view.preview then M.MasqueIcons.Attach(slot.texture,"receivedBuffs",40,40) end
    o.buffIcons[index]=slot;return slot
end
function I.Configure(view,o)
    local group=view.byID[o.spec.parent]
    local editing=view.preview and view.previewScope=="receivedBuffs"
    o.buffIcons=o.buffIcons or {};o.entries=I.Entries(group,editing and M.editor and M.editor.skillEntry)
    o.native=not view.preview and NativeAvailable()
    if view.preview and not editing and #o.entries==0 then o.entries={{value="10060"},{value="29166"},{value="33206"}}end
    for index,entry in ipairs(o.entries)do
        local slot=Icon(view,o,index)
        if slot.value~=entry.value then slot.seen=nil;slot.initialized=false;slot.value=entry.value end
        slot.entry=entry;Resolve(slot,entry);Font(slot.time);Font(slot.count)
        slot:SetScale(S.IconSize(group)/40);slot.rowX=nil
        slot.showSwipe=false
        if slot.nativeSwipe then Safe(slot.nativeSwipe.SetDrawSwipe,slot.nativeSwipe,slot.showSwipe)end
        if not view.preview then
            if InCombatLockdown()then slot.pending=true
            elseif o.native then Bind(slot)
            elseif slot.container then slot.container:SetEnabled(false);slot.bound=false end
        end
    end
    for index=#o.entries+1,#o.buffIcons do local slot=o.buffIcons[index];slot:Hide();slot.entry=nil;if slot.container then slot.container:SetEnabled(false)end end
    o.nextScan=0;o.nextInfo=0
end
local function Auras(view,animateOnly)
    if C_Secrets and C_Secrets.ShouldAurasBeSecret then
        local secret=Safe(C_Secrets.ShouldAurasBeSecret,"player")
        if not Readable(secret)or secret==true then return end
    end
    local index=M.RaidBuffMonitor.MonitorAuraIndex(view,"player","HELPFUL",animateOnly)
    if index.received then return index.received end
    local result={}
    for index,raw in ipairs(index.snapshot)do
        if OtherPlayer(raw.sourceUnit)then
            local id=raw.spellId;if type(id)=="nil"then id=raw.spellID end
            -- Own each record because some compatibility implementations reuse it.
            result[#result+1]={name=raw.name,spellId=id,icon=raw.icon,source=raw.sourceUnit,
                expires=raw.expirationTime,duration=raw.duration,count=raw.applications,instance=raw.auraInstanceID,index=index}
        end
    end
    index.received=result
    return result
end
local function Scan(slot,auras,play)
    if not auras then return end
    local matched,seen,new=nil,{},false
    for _,aura in ipairs(auras)do
        local id=Number(aura.spellId)
        local name=slot.spell.matchName
        local match=name and Readable(aura.name)and aura.name==name
            or (not name and id~=nil and id==slot.spell.id)
        if match then
            local instance=Number(aura.instance)
            local key=instance and "instance:"..instance or tostring(id)..":"..aura.source
            seen[key]=true
            if slot.initialized and not(slot.seen and slot.seen[key])then new=true end
            if not matched or (Number(aura.expires)or 0)>(Number(matched.expires)or 0)then matched=aura end
        end
    end
    if new and play then I.Play(slot.entry)end
    slot.seen,slot.initialized,slot.aura=seen,true,matched
    slot.auraIndex=matched and matched.index
end
function I.Paint(view,o,animateOnly)
    local group=view.byID[o.spec.parent]
    local raid=M.Compat.Bool(Safe(IsInRaid)) or (Number(Safe(GetNumRaidMembers)) or 0)>0
    local shown=not(view.hidden and view.hidden[o.spec.id])and (view.preview or
        (group.enabled~=false and o.spec.enabled~=false and (not group.raidOnly or raid) and (not group.hideWithoutTarget or M.Compat.Bool(Safe(UnitExists,"target")))))
    o.frame:SetShown(shown)
    if not o.entries or #o.entries==0 or (not view.preview and (group.enabled==false or o.spec.enabled==false))then
        o.rowCount=0
        if o.rowWidth~=1 then o.rowWidth=1;o.frame:SetSize(1,66)end
        return
    end
    local now=GetTime();if animateOnly and now<(o.nextScan or 0)then return end;o.nextScan=now+.1
    local auras=not view.preview and Auras(view,animateOnly)or nil
    local play=shown and o.frame:IsVisible()and not view.preview and not(M.editor and M.editor.window:IsShown())
    local displayed=o.displayedIcons or {};o.displayedIcons=displayed
    for index=#displayed,1,-1 do displayed[index]=nil end
    for index,slot in ipairs(o.buffIcons or {})do
        if slot.entry then
            if now>=(o.nextInfo or 0)then
                local changed=Resolve(slot,slot.entry);if o.native and (changed or not slot.bound)then slot.pending=true end
            end
            if slot.pending and o.native and not InCombatLockdown()then Bind(slot)end
            local entry=slot.entry
            local allowed=M.PlayerOtherMonitor.AuraAllowed(view,entry)
            if not view.preview then Scan(slot,auras,play and allowed)end
            local native=not view.preview and o.native and slot.bound
            local active=slot.aura~=nil and auras~=nil
            local nativeShown=native and slot.nativeFrame and Safe(slot.nativeFrame.IsShown,slot.nativeFrame)
            local nativeActive=Readable(nativeShown) and nativeShown==true
            local nativeUnknown=native and not Readable(nativeShown)
            local visible=allowed and (view.preview or not entry.onlyWhenTriggered or active or nativeActive or nativeUnknown)
            if slot.container then
                slot.container:SetAlpha(visible and not active and 1 or 0)
            end
            M.PlayerOtherMonitor.PaintAuraOptions(view,slot,entry,active or nativeActive,
                slot.aura and Number(slot.aura.count),now,false)
            slot:SetShown(visible);slot.base:SetAlpha((native and not active and (nativeActive or entry.onlyWhenTriggered)) and 0 or 1)
            if nativeActive and not active then
                slot.nativeFrame.icon:SetDesaturated(entry.reverseDisplay==true)
            end
            if visible then displayed[#displayed+1]=slot end
            if view.preview then
                M.CustomMonitor.SetText(slot.time,S.FormatCountdown(30-index));M.CustomMonitor.SetText(slot.count,"")
                slot.previewStart=slot.previewStart or now
                PaintSwipe(slot.swipe,slot.showSwipe,slot.previewStart+45-index,45,now)
            else
                local aura=slot.aura;local expires=aura and Number(aura.expires)
                PaintSwipe(slot.swipe,slot.showSwipe and not native,expires,aura and Number(aura.duration),now)
                M.CustomMonitor.SetText(slot.time,S.FormatCountdown(expires and expires>0 and expires-now or nil))
                local count=aura and Number(aura.count);M.CustomMonitor.SetText(slot.count,count and count>=2 and tostring(count)or "")
                if aura and Readable(aura.icon)and aura.icon then M.CustomMonitor.SetVisual(slot.texture,"SetTexture",M:TextureFile(aura.icon)) end
            end
        end
    end
    if now>=(o.nextInfo or 0)then o.nextInfo=now+1 end
    o.rowCount=#displayed
    local width=o.rowCount>0 and S.IconSize(group)+(o.rowCount-1)*S.IconPitch(group) or 1
    if o.rowWidth~=width then o.rowWidth=width;o.frame:SetSize(width,66)end
    for index,slot in ipairs(displayed)do
        local x=S.IconOffset(group,index,#displayed)
        if slot.rowX~=x then
            local scale=slot:GetScale()
            slot.rowX=x;slot:ClearAllPoints();slot:SetPoint("CENTER",o.frame,"CENTER",x/scale,-7/scale)
        end
    end
end
function I.Event(view,event,unit,deferAura)
    if event=="UNIT_AURA"and unit~="player"then return end
    if event~="UNIT_AURA"and event~="PLAYER_ENTERING_WORLD"and event~="PLAYER_TARGET_CHANGED"and event~="PLAYER_REGEN_ENABLED"and event~="SPELLS_CHANGED"and event~="GROUP_ROSTER_UPDATE"then return end
    local o=view.nodes.receivedBuffsIcons;if not o then return end
    if event=="UNIT_AURA"and deferAura then o.nextScan=0;return end
    o.nextScan=0;if event~="UNIT_AURA"then o.nextInfo=0 end;I.Paint(view,o,false)
end
function I.Remove(view,o)
    for _,slot in ipairs(o.buffIcons or {})do if slot.container then slot.container:SetEnabled(false)end end
end
