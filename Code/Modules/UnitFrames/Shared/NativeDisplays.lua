local _,M=...
if not M.Packages.bundled then return end
local N={};M.NativeDisplays=N
local P=M.RendererInternals
local unpack=unpack or table.unpack
local fontSerial=0
local function RestrictedClient()
    return M.Compat.interface==16001 or (C_Secrets and C_Secrets.HasSecretRestrictions and C_Secrets.HasSecretRestrictions())
end
local function AuraSupport()
    if not RestrictedClient() or not C_XMLUtil or not C_XMLUtil.GetTemplateInfo then return false end
    if not C_XMLUtil.GetTemplateInfo("CustomAuraContainerTemplate") and C_AddOns and C_AddOns.LoadAddOn and not InCombatLockdown() then
        pcall(C_AddOns.LoadAddOn,"Blizzard_AuraContainer")
    end
    return C_XMLUtil.GetTemplateInfo("CustomAuraContainerTemplate")~=nil
end
local function CanStyleAuras()
    return not InCombatLockdown() and not (C_Secrets and C_Secrets.ShouldAurasBeSecret and C_Secrets.ShouldAurasBeSecret())
end
function N.RefreshAuraFonts(view,o,force)
    o.nativeAuraFonts=o.nativeAuraFonts or {}
    local failed=false
    for _,spec in ipairs(view.auraTemplates[o.spec.id] or {}) do
        local object=o.nativeAuraFonts[spec.id]
        if not object then
            fontSerial=fontSerial+1;object=CreateFont("MangUINativeAuraFont"..fontSerial);o.nativeAuraFonts[spec.id]=object
        end
        if not M:ApplyRegionFont(object,P.Font(spec),spec.fontSize or 12,"OUTLINE",force)then failed=true end
    end
    o.fontFailed=failed;o.fontNeedsSettle=not force
    if failed then view.fontsPending=true end
end
function N.PartyAuraStackLayer(icon,cooldown)
    local layer=icon.manguiStackLayer
    if not layer then
        layer=CreateFrame("Frame",nil,icon)
        layer:SetAllPoints(icon)
        layer:EnableMouse(false)
        icon.manguiStackLayer=layer
    end
    local level=math.max(icon:GetFrameLevel(),cooldown:GetFrameLevel())+8
    P.CachedValue(icon,"stackLayerLevel",layer,"SetFrameLevel",level)
    return layer
end
local function StyleAura(view,o,frame)
    local n=o.spec
    if n.partyIndex~=nil then
        local hitbox=view.nodes["party"..n.partyIndex.."Hitbox"]
        frame:SetFrameLevel(math.max(o.frame:GetFrameLevel()+1,hitbox and hitbox.frame:GetFrameLevel()+1 or 1))
    end
    frame:SetSize(n.width,n.height)
    frame:EnableMouse(false)
    frame:EnableMouseMotion(true)
    frame:SetTooltipAnchorPoint("ANCHOR_RIGHT")
    frame:SetHideTooltipInCombat(false)
    if not frame.manguiIcon then
        frame.manguiIcon=frame:CreateTexture(nil,"ARTWORK");frame.manguiIcon:SetAllPoints()
        frame.manguiCooldown=CreateFrame("Cooldown",nil,frame,"CooldownFrameTemplate");frame.manguiCooldown:SetAllPoints()
        frame.manguiCooldown:EnableMouse(false)
        frame.manguiCooldown:SetDrawEdge(false);frame.manguiCooldown:SetDrawBling(false)
        frame.manguiLabels={}
        frame:SetIcon(frame.manguiIcon)
        frame:SetDurationCooldown(frame.manguiCooldown)
    end
    M.MasqueIcons.Attach(frame.manguiIcon,M.MasqueIcons.AuraKey(n),n.width,n.height,frame.manguiCooldown)
    frame.manguiCooldown:SetReverse(n.cooldownReverse~=false)
    frame.manguiCooldown:SetHideCountdownNumbers(n.hideCooldownNumbers==true)
    frame.manguiCooldown.noCooldownCount=n.hideCooldownNumbers==true
    frame:ClearApplicationCount();frame:ClearDurationText()
    for _,label in pairs(frame.manguiLabels) do label:Hide() end
    for _,spec in ipairs(view.auraTemplates[n.id] or {}) do
        if spec.enabled~=false then
            local label=frame.manguiLabels[spec.id]
            local partyStack=n.partyIndex~=nil and spec.binding=="auraStacks"
            local labelParent=partyStack and N.PartyAuraStackLayer(frame,frame.manguiCooldown) or frame
            if not label then
                label=labelParent:CreateFontString(nil,"OVERLAY",nil,partyStack and 7 or 0)
                frame.manguiLabels[spec.id]=label
            end
            label:SetFontObject(o.nativeAuraFonts[spec.id])
            label:SetTextColor(unpack(spec.color or {1,1,1,1}))
            if spec.binding=="auraStacks" then
                label:SetShadowColor(0,0,0,0);label:SetShadowOffset(0,0)
            else
                label:SetShadowColor(0,0,0,(spec.color and spec.color[4]) or 1);label:SetShadowOffset(2,-2)
            end
            label:ClearAllPoints();label:SetPoint(spec.point or "CENTER",frame,spec.anchor or "CENTER",spec.x or 0,spec.y or 0)
            if spec.binding=="auraStacks" then frame:SetApplicationCount(label,{})
            elseif spec.binding=="auraTime" then frame:SetDurationText(label,{}) end
        end
    end
end
function N.ConfigureAuras(view,o)
    local n=o.spec
    local pet=M.PetBuffs and n.id==M.PetBuffs.nodeID
    local party=n.partyIndex~=nil and view.byID.partyFrames
    if view.preview or (n.unit~="target" and not pet and not party) then return end
    o.partyAura=n.partyIndex~=nil and party~=nil
    -- The native PLAYER filter includes the player's pet and vehicle. Keep
    -- exact character-only filtering when caster tokens can be read in Lua.
    o.partyAuraPlayerOnly=party and n.partyBuffs and party.partyBuffsOnlyPlayer==true
    local sourceException=party and n.partyBuffs and M.Compat.PartyBuffSourceException()
    if not AuraSupport() then return end
    local parent=view.nodes[n.parent] and view.nodes[n.parent].spec
    local debuff=parent and parent.id=="wa026b04c50e"
    local buff=M.DisplayModes.IsTargetBuffGroup(parent)
    local minimalBuff=buff and parent.modeMinimal
    if not debuff and not buff and not pet and not party then return end
    N.RefreshAuraFonts(view,o,false)
    local count=pet and 5 or math.max(1,(debuff and parent.debuffCount or parent.buffCount) or n.count or 8)
    local perRow=math.max(1,(debuff and parent.debuffPerRow or parent.buffPerRow) or (party and n.perRow) or count)
    local gap=n.spacing or 4
    local container=o.nativeAuras
    if not container then
        o.partyAuraSortMethod=party and AuraContainerSortMethod and AuraContainerSortMethod.AuraInstanceIDOnly or nil
        container=CreateFrame("AuraContainer",nil,o.frame,"CustomAuraContainerTemplate")
        o.nativeAuras=container;o.nativeAuraFrames={}
        container:SetEnabled(false)
        container:SetUnit(n.unit)
        if sourceException then
            container:AddAuraGroup("prayerOfMending","HELPFUL",{maxFrameCount=0,
                initializeFrame=function(frame)StyleAura(view,o,frame)end})
        end
        container:AddAuraGroup("main",n.filter or "HARMFUL",{maxFrameCount=0,sortMethod=o.partyAuraSortMethod,initializeFrame=function(frame)
            if not party then o.nativeAuraFrames[#o.nativeAuraFrames+1]=frame end
            StyleAura(view,o,frame)
        end})
    end
    container:SetEnabled(false)
    container:ClearAllPoints()
    if parent.auraOriginRevision==1 then
        local columns,rows=math.min(count,perRow),math.ceil(count/perRow)
        container:SetPoint("TOPLEFT",o.frame,"CENTER",-(columns-1)*(n.width+gap)/2-n.width/2,(rows-1)*(n.height+gap)/2+n.height/2)
    elseif minimalBuff then container:SetPoint("BOTTOMLEFT",o.frame,"LEFT",0,-n.height/2)
    else container:SetPoint("TOPLEFT",o.frame,"LEFT",0,n.height/2) end
    container:SetFlowLayoutAnchorPoint(minimalBuff and "BOTTOMLEFT" or "TOPLEFT")
    local direction=AnchorUtil.FlowDirection
    container:SetFlowLayoutGrowthDirection(direction.Right,minimalBuff and direction.Up or direction.Down)
    container:SetFlowLayoutMaximumLineSize(perRow*n.width+(perRow-1)*gap+.001)
    local layout={elementSpacing=gap,lineSpacing=gap,elementWidth=n.width,elementHeight=n.height}
    container:SetAuraGroupLayout("main",layout)
    local playerOnly=o.partyAuraPlayerOnly or (debuff and parent.onlyPlayerDebuffs==true)
    container:SetAuraGroupFilterString("main",(n.filter or "HARMFUL")..(playerOnly and "|PLAYER" or ""))
    local timedOnly=(buff and parent.hideUntimedBuffs==true) or (party and n.partyBuffs and party.partyBuffsTimedOnly==true)
    local candidates=timedOnly and {maxDuration=math.huge} or {}
    if sourceException then
        local spellIDs={[sourceException]=true}
        container:SetAuraGroupLayout("prayerOfMending",layout)
        container:SetAuraGroupCandidateFilters("prayerOfMending",{
            includeSpellIDs=spellIDs,maxDuration=candidates.maxDuration,
        })
        container:SetAuraGroupMaxFrameCount("prayerOfMending",o.partyAuraPlayerOnly and 1 or 0)
        if o.partyAuraPlayerOnly then candidates.excludeSpellIDs=spellIDs end
    end
    if pet then
        candidates,o.nativePetFilterKey=M.PetBuffs.NativeFilters(parent,CanStyleAuras())
        o.nativePetFilterAt=GetTime()+1
    end
    container:SetAuraGroupCandidateFilters("main",candidates)
    container:SetAuraGroupMaxFrameCount("main",count)
    o.nativeAuraStylePending=not party
    if not party and CanStyleAuras() then
        for _,frame in ipairs(o.nativeAuraFrames) do StyleAura(view,o,frame) end
        o.nativeAuraStylePending=nil
    end
    for _,icon in ipairs(o.icons or {}) do P.CachedValue(icon,"auraShown",icon,"SetShown",false) end
    if party then container:Show() end
    local enabled=n.enabled~=false and parent.enabled~=false and (not o.module or o.module.enabled~=false)
    if party then
        enabled=enabled and not o.partyAuraPlayerOnly and o.frame:IsVisible()
        o.nativePartyAuraActive=enabled
    end
    container:SetEnabled(enabled)
    o.nativeAuraVersion=nil
end
function N.SetPartyAuraActive(o,active)
    if not o.partyAura or not o.nativeAuras or o.nativePartyAuraActive==active then return end
    if active then
        for _,icon in ipairs(o.icons or {}) do P.CachedValue(icon,"auraShown",icon,"SetShown",false) end
    else o.nextAuraScan=0 end
    o.nativeAuras:SetEnabled(active)
    o.nativePartyAuraActive=active
    o.nativeAuraVersion=nil
end
local function PartyAuraRestricted(unit)
    local check=C_Secrets and C_Secrets.ShouldAurasBeSecret
    if check then
        local ok,restricted=pcall(check,unit)
        if ok and M.Compat.Readable(restricted) and type(restricted)=="boolean" then return restricted end
    end
    return InCombatLockdown()
end
function N.Auras(view,o,s)
    local container=o.nativeAuras
    if view.preview or not container then return false end
    if o.partyAura then
        local useNative=not o.partyAuraPlayerOnly or PartyAuraRestricted(o.spec.unit)
        N.SetPartyAuraActive(o,useNative)
        if not useNative then return false end
    end
    if o.nativeAuraStylePending and CanStyleAuras() then
        for _,frame in ipairs(o.nativeAuraFrames) do StyleAura(view,o,frame) end
        o.nativeAuraStylePending=nil
    end
    if M.PetBuffs and o.spec.id==M.PetBuffs.nodeID and CanStyleAuras() and GetTime()>=(o.nativePetFilterAt or 0) then
        -- Resolve a newly seen rank/name outside restricted execution. The
        -- configured native ID whitelist continues updating throughout combat.
        o.nativePetFilterAt=GetTime()+1
        local group=view.nodes[o.spec.parent].spec
        local filters,key=M.PetBuffs.NativeFilters(group,true)
        if key~=o.nativePetFilterKey then
            container:SetAuraGroupCandidateFilters("main",filters);o.nativePetFilterKey=key;o.nativeAuraVersion=nil
        end
    end
    -- UNIT_AURA is consumed by the native container. Only a target-token change
    -- needs an explicit refresh; no full native rescan on the regular .2s poll.
    local pet=M.PetBuffs and o.spec.id==M.PetBuffs.nodeID
    local version
    if pet then version=view.auraVersions and view.auraVersions.pet or 0
    elseif o.partyAura then version=view.auraRosterVersion or 0
    else version=view.targetRefreshGeneration or 0 end
    if o.nativeAuraVersion~=version then
        local profiler=M.ModuleProfiler
        local started=not view.preview and profiler and profiler.targetSampling and debugprofilestop()
        container:UpdateAllAuras()
        if started then profiler.RecordTarget(3,debugprofilestop()-started) end
        o.nativeAuraVersion=version
    end
    return true
end
function N.ConfigureCast(view,o)
    if view.preview or not o.spec.castFill or not RestrictedClient() or not UnitCastingDuration
        or not Enum or not Enum.StatusBarTimerDirection then return end
    local n=o.spec;local native=o.nativeCast
    if not native then
        native={};o.nativeCast=native
        native.timer=CreateFrame("StatusBar",nil,o.frame);native.timer:EnableMouse(false)
        if not native.timer.SetTimerDuration then o.nativeCast=nil;native.timer:Hide();return end
        native.timer:SetStatusBarTexture("Interface\\Buttons\\WHITE8X8")
        native.timer:SetStatusBarColor(1,1,1,0);native.timer:GetStatusBarTexture():SetAlpha(0)
        native.clip=CreateFrame("Frame",nil,native.timer,"DisableUntrustedLayoutScriptsTemplate")
        native.clip:EnableMouse(false);native.clip:SetClipsChildren(true);native.clip:SetAllPoints(native.timer:GetStatusBarTexture())
        native.art=CreateFrame("Frame",nil,native.clip,"DisableUntrustedLayoutScriptsTemplate");native.art:SetAllPoints(o.frame);native.art:EnableMouse(false)
        native.texture=native.art:CreateTexture(nil,"ARTWORK");native.texture:SetAllPoints()
    end
    native.texture:SetTexture(M:TextureFile(n.file));native.texture:SetBlendMode(n.blend or "BLEND");P.TextureCoords(native.texture,n)
    local left,span=M.PlayerCastArt.ProgressBounds(n)
    native.timer:ClearAllPoints();native.timer:SetPoint("LEFT",o.frame,"LEFT",left,0)
    native.timer:SetSize(span,n.height or 128)
    native.timer:Hide()
end
function N.Cast(view,o,s,col,animateOnly)
    local native=o.nativeCast
    local duration=s.cast.duration
    if view.preview or not native or duration==nil or not s.cast.active or P.CastRatio(s)~=nil then
        if native then native.timer:Hide();native.bound=nil end
        return false
    end
    M.PlayerCastArt.Hide(o.texture)
    P.CachedValue(o,"castShown",o.texture,"SetShown",false)
    P.CachedColor(native,"artColor",native.texture,"SetVertexColor",col)
    M.PlayerCastArt.Draw(native.texture,native.art,o.spec,1,col)
    if not native.timer:IsShown() then native.timer:Show() end
    if not animateOnly or not native.bound then
        local direction=s.cast.channel and Enum.StatusBarTimerDirection.RemainingTime or Enum.StatusBarTimerDirection.ElapsedTime
        native.timer:SetTimerDuration(duration,nil,direction)
        native.bound=true
    end
    return true
end
