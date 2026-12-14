local _,M=...
local I,S,W=M.RaidBuffMonitor,M.PlayerSkillMonitor,M.WeaponEnhancements
local Safe,Number,Readable=I.Safe,I.Number,I.Readable
local function HideConnector(connector)
    if connector.hidden then return end
    connector.row:Hide();connector.link:Hide()
    if connector.joint then connector.joint:Hide()end
    connector.hidden=true
end
local function ExpiryCurve(slot,threshold)
    if threshold<=0 then return end
    if slot.expiryThreshold~=threshold and C_CurveUtil and C_CurveUtil.CreateCurve and Enum and Enum.LuaCurveType then
        local curve=C_CurveUtil.CreateCurve();curve:SetType(Enum.LuaCurveType.Step)
        local first=math.min(.001,threshold/2)
        curve:AddPoint(0,0);curve:AddPoint(first,1);curve:AddPoint(threshold,0)
        slot.expiryThreshold,slot.expiryCurve=threshold,curve
    end
    return slot.expiryCurve
end
local function NativeAvailable()
    local interface=M.Compat.interface or 0
    if interface~=16001 and interface<120000 then return false end
    if not C_XMLUtil or not C_XMLUtil.GetTemplateInfo then return false end
    if not C_XMLUtil.GetTemplateInfo("CustomAuraContainerTemplate")and not InCombatLockdown()and C_AddOns then Safe(C_AddOns.LoadAddOn,"Blizzard_AuraContainer")end
    return C_XMLUtil.GetTemplateInfo("CustomAuraContainerTemplate")~=nil
end
local function ResolveSlot(slot,entry)
    slot.matchIndex=nil
    local kind=I.Kind(entry)
    local identity=kind.."\0"..entry.value.."\0"..(entry.alternative or "")
    if slot.identity~=identity then
        slot.observedPresence=nil
        slot.identity=identity
    end
    local ids,keys={},{}
    slot.spells=I.Options(entry);slot.spell=I.Resolve(entry);slot.unresolvedSpell=nil
    slot.weapon=I.Kind(entry)~="buff"and entry.type~="weaponAura"
    for _,spell in ipairs(slot.spells)do
        if I.Kind(entry)=="buff"then I.ExpandBuffRanks(spell)end
        if spell.id then ids[spell.id]=true end
        if spell.ids then for id in pairs(spell.ids)do ids[id]=true end
        elseif spell.id then ids[spell.id]=true end
        keys[#keys+1]=spell.value..":"..tostring(spell.id)..":"..tostring(spell.revision)
        if not spell.id then slot.unresolvedSpell=true;I.RequestBuffName(spell.value)end
    end
    local key=table.concat(keys,"|")..identity
    slot.ids,slot.lookupKey=ids,key
    local icon=M:TextureFile(slot.spell.icon or 134400)
    slot.texture:SetTexture(icon)
    if slot.nativeArtwork then slot.nativeArtwork.texture:SetTexture(icon)end
end
local function Bind(slot)
    if slot.container then slot.container:SetEnabled(false)end
    slot.bound=false
    for _,native in ipairs(slot.nativeFrames or {})do native.gate:SetAlpha(1)end
    if not next(slot.ids)then return end
    if not slot.container then
        -- Hiding the reminder must not unregister its native aura sensor.
        local container=CreateFrame("AuraContainer",nil,slot:GetParent(),"CustomAuraContainerTemplate")
        container:SetEnabled(false);container:SetPoint("TOPLEFT",slot,"TOPLEFT")
        slot.container=container;slot.nativeFrames={}
        slot.nativeBackdrop=S.CreateAuraBackdrop(slot,container)
        if slot.nativeBackdrop then
            local texture=slot.nativeBackdrop:CreateTexture(nil,"ARTWORK")
            texture:SetAllPoints()
            texture:SetTexture(M:TextureFile(slot.spell.icon or 134400))
            M.MasqueIcons.Attach(texture,"raidBuffs",40,40)
            slot.nativeArtwork={base=slot.nativeBackdrop,texture=texture}
            slot.nativeBackdrop:EnableMouseMotion(true)
            for _,script in ipairs({"OnEnter","OnLeave"})do
                slot.nativeBackdrop:SetScript(script,function()slot:GetScript(script)(slot)end)
            end
        else
            container:SetAlpha(0)
        end
        local width=slot.nativeBackdrop and S.auraBackdropLayoutWidth or 40
        container:AddAuraGroup("missing","HELPFUL",{maxFrameCount=0,initializeFrame=function(frame)
            frame:SetSize(40,40);frame:EnableMouse(false)
            if slot.nativeBackdrop then frame:EnableMouseMotion(false);return end
            -- Chain native gates so either healthy alternative suppresses the
            -- reminder without comparing protected presence or duration values.
            local gate=CreateFrame("Frame",nil,slot.lastGate or slot.base);gate:SetAllPoints();gate:EnableMouse(false)
            local presence=CreateFrame("Frame",nil,frame);presence:SetAllPoints();presence:EnableMouse(false)
            local native={frame=frame,gate=gate,presence=presence}
            slot.lastGate=gate;M.MasqueIcons.Reparent(slot.texture,gate)
            slot.timerGate:SetParent(gate)
            if slot.optionGlow then slot.optionGlow:SetParent(gate)end
            if #slot.nativeFrames==0 and frame.SetDurationText then
                native.time=frame:CreateFontString(nil,"OVERLAY","GameFontHighlightSmall")
                native.time:SetAlpha(0);frame:SetDurationText(native.time,S.DurationTextOptions())
            end
            slot.nativeFrames[#slot.nativeFrames+1]=native
        end})
        container:SetFlowLayoutAnchorPoint("TOPLEFT");container:SetFlowLayoutGrowthDirection(AnchorUtil.FlowDirection.Right,AnchorUtil.FlowDirection.Down)
        container:SetFlowLayoutMaximumLineSize(width+.001)
        container:SetAuraGroupLayout("missing",{elementSpacing=0,lineSpacing=0,elementWidth=width,elementHeight=40})
    end
    slot.container:SetUnit("player")
    slot.container:SetAuraGroupCandidateFilters("missing",{includeSpellIDs=slot.ids})
    local count=0;for _ in pairs(slot.ids)do count=count+1 end
    slot.container:SetAuraGroupMaxFrameCount("missing",slot.nativeBackdrop and 1 or count)
    if slot.container.SetAuraGroupSortMethod and AuraContainerSortMethod and AuraContainerSortDirection then
        slot.container:SetAuraGroupSortMethod("missing",AuraContainerSortMethod.ExpirationOnly,AuraContainerSortDirection.Reverse)
    end
    slot.container:SetEnabled(true);slot.container:UpdateAllAuras()
    slot.bound,slot.boundIdentity,slot.boundKey=true,slot.identity,slot.lookupKey
end
local function Icon(view,o,index)
    local slot=o.buffIcons[index];if slot then return slot end
    slot=CreateFrame("Frame",nil,o.frame);slot:SetSize(40,40);slot:EnableMouse(false);slot:EnableMouseMotion(true)
    slot.base=CreateFrame("Frame",nil,slot);slot.base:SetAllPoints();slot.base:EnableMouse(false)
    slot.texture=slot.base:CreateTexture(nil,"ARTWORK");slot.texture:SetAllPoints()
    slot.timerGate=CreateFrame("Frame",nil,slot.base);slot.timerGate:SetAllPoints();slot.timerGate:EnableMouse(false)
    -- Numeric/native countdowns must not use the interface-label font wrapper.
    slot.time=slot.timerGate:CreateFontString(nil,"OVERLAY")
    slot.time:SetFont(M:EffectiveFontPath(M.MYRIAD),16,"OUTLINE");slot.time:SetPoint("BOTTOM",slot,"TOP",0,7);slot.time:SetTextColor(1,1,1)
    slot.time:SetJustifyH("CENTER");slot.time:SetShadowColor(0,0,0,1);slot.time:SetShadowOffset(1,-1)
    slot:SetScript("OnEnter",function(self)
        GameTooltip:SetOwner(self,"ANCHOR_RIGHT")
        W.Tooltip(self.spell)
        if self.weapon then GameTooltip:AddLine(M:T(self.remaining and self.remaining>0 and "武器强化即将到期："or "缺少武器强化：")..W.SlotName(self.entry),1,.82,0,true)end
        GameTooltip:Show()
    end)
    slot:SetScript("OnLeave",function()GameTooltip:Hide()end)
    if not view.preview then M.MasqueIcons.Attach(slot.texture,"raidBuffs",40,40) end
    o.buffIcons[index]=slot;return slot
end
local function Decoration(o)
    if o.decoration then return o.decoration end
    local frame=CreateFrame("Frame",nil,o.frame);frame:EnableMouse(false)
    frame:SetFrameLevel(o.frame:GetFrameLevel())
    if frame.CreateLine then
        -- Keep the connector behind every addon panel while the caption stays
        -- on the guide frame's regular layer.
        local canvas=CreateFrame("Frame",nil,frame);canvas:SetAllPoints(frame);canvas:EnableMouse(false)
        canvas:SetFrameStrata("BACKGROUND")
        frame.connector={canvas=canvas}
        for _,name in ipairs({"row","link"})do
            local line=canvas:CreateLine(nil,"OVERLAY")
            if name=="link"then
                line:SetTexture(M:TextureFile(M.ART.."UI\\RaidBuffSoftLine.tga"),"CLAMP","CLAMP","LINEAR")
                line:SetVertexColor(1,1,1,.6);line:SetBlendMode("BLEND")
                if line.SetSnapToPixelGrid then line:SetSnapToPixelGrid(false)end
                if line.SetTexelSnappingBias then line:SetTexelSnappingBias(0)end
            else line:SetColorTexture(1,1,1,.6)end
            line:Hide();frame.connector[name]=line
        end
        if frame.CreateMaskTexture then
            local dot=canvas:CreateTexture(nil,"OVERLAY");dot:SetTexture("Interface\\Buttons\\WHITE8X8")
            dot:SetVertexColor(1,1,1,.6)
            local mask=canvas:CreateMaskTexture(nil,"OVERLAY")
            mask:SetTexture("Interface\\CHARACTERFRAME\\TempPortraitAlphaMask","CLAMPTOBLACKADDITIVE","CLAMPTOBLACKADDITIVE")
            dot:AddMaskTexture(mask);frame.connector.joint=dot;frame.connector.jointMask=mask
        end
    end
    local shadow=frame:CreateFontString(nil,"ARTWORK");frame.titleShadow=shadow
    shadow:SetFont(M:EffectiveFontPath(M:DefaultFontPath()),19.2,"")
    shadow:SetTextColor(0,0,0,.3);shadow:SetJustifyH("CENTER");shadow:SetWordWrap(false);shadow:SetShadowColor(0,0,0,0)
    local title=frame:CreateFontString(nil,"OVERLAY");frame.title=title
    title:SetFont(M:EffectiveFontPath(M:DefaultFontPath()),19.2,"")
    title:SetHeight(24)
    title:SetText(I.DefaultGuideText());title:SetTextColor(1,1,1,1);title:SetJustifyH("CENTER");title:SetWordWrap(false)
    title:SetShadowColor(0,0,0,0);title:SetShadowOffset(0,0)
    frame:Hide();o.decoration=frame;return frame
end
local function LayoutDecoration(o,group,count)
    local frame=Decoration(o)
    if count==0 then frame:Hide();return end
    local text=I.GuideText(group)
    if frame.title:GetText()~=text then frame.title:SetText(text)end
    if frame.titleShadow:GetText()~=text then frame.titleShadow:SetText(text)end
    frame.title:SetShown(group.showGuideText~=false);frame.titleShadow:SetShown(group.showGuideText~=false)
    local bounds=o.guideBounds
    local textOffset=o.guideTextOffsetX or 0
    local rowWidth=bounds and bounds.width or S.IconRowWidth(group,count)
    local scale=math.max(.001,frame:GetEffectiveScale())
    local _,screenHeight=Safe(GetPhysicalScreenSize)
    local pixel=(PixelUtil and PixelUtil.GetPixelToUIUnitFactor and PixelUtil.GetPixelToUIUnitFactor()
        or 768/math.max(1,Number(screenHeight)or 768))/scale
    local uiScale=math.max(.001,UIParent.GetEffectiveScale and UIParent:GetEffectiveScale()or 1)
    local effectiveScale=frame.title.GetEffectiveScale and frame.title:GetEffectiveScale()or frame:GetEffectiveScale()
    local fontScale=math.max(.001,effectiveScale/uiScale)
    local fontSize=I.GuideFontSize(group)/fontScale
    local fontPath=M:EffectiveFontPath(I.GuideFontPath(group))
    if not frame.layoutFontSize or math.abs(frame.layoutFontSize-fontSize)>.01 or frame.layoutFontPath~=fontPath then
        frame.title:SetFont(fontPath,fontSize,"")
        frame.titleShadow:SetFont(fontPath,fontSize,"")
        frame.title:SetHeight(math.max(24,fontSize*1.5))
        frame.titleShadow:ClearAllPoints()
        frame.titleShadow:SetPoint("TOPLEFT",frame.title,"TOPLEFT",1/fontScale,-1/fontScale)
        frame.titleShadow:SetPoint("BOTTOMRIGHT",frame.title,"BOTTOMRIGHT",1/fontScale,-1/fontScale)
        frame.layoutFontSize,frame.layoutFontPath=fontSize,fontPath
    end
    local textWidth=(frame.title.GetUnboundedStringWidth and frame.title:GetUnboundedStringWidth()or frame.title:GetStringWidth())+2
    local width=math.ceil(math.max(rowWidth+144,textWidth+40)/pixel)*pixel
    local center=bounds and bounds.x or S.RowOffset(group,count)
    local centerY=bounds and bounds.y or -7
    local bodyHeight=bounds and bounds.height or S.IconSize(group)
    if frame.layoutWidth~=width or frame.layoutRowWidth~=rowWidth or frame.layoutCenter~=center
        or frame.layoutPixel~=pixel or frame.layoutTextWidth~=textWidth
        or frame.layoutCenterY~=centerY or frame.layoutBodyHeight~=bodyHeight or frame.layoutTextOffsetX~=textOffset then
        local thickness,height=pixel,math.ceil((bodyHeight/2+16)/pixel)*pixel
        frame:ClearAllPoints();frame:SetPoint("TOP",o.frame,"CENTER",center,centerY);frame:SetSize(width,height)
        frame.title:ClearAllPoints();frame.title:SetPoint("CENTER",frame,"BOTTOM",textOffset,thickness/2)
        frame.title:SetWidth(textWidth)
        frame.layoutWidth,frame.layoutRowWidth,frame.layoutCenter=width,rowWidth,center
        frame.layoutPixel,frame.layoutTextWidth=pixel,textWidth
        frame.layoutCenterY,frame.layoutBodyHeight=centerY,bodyHeight;frame.layoutTextOffsetX=textOffset
    end
    frame:Show()
end
local function UpdateConnector(view,o)
    local frame=o.decoration;local connector=frame and frame.connector
    if not connector then return end
    if view.raidEncounter and not view.preview then
        HideConnector(connector);return
    end
    local group=o.guideGroup or view.byID[o.spec.parent]
    local mouse=group and group.id=="mouseCircle"
    if mouse and IsMouseButtonDown and (IsMouseButtonDown("LeftButton")or IsMouseButtonDown("RightButton"))then
        HideConnector(connector);return
    end
    local target,rect=M.ModuleGuides.MainAnchor(view)
    local anchorVisible=target and (target.frame:IsVisible() or (rect and view.preview))
    if not I.GuideLinesShown(group)or not frame:IsVisible()
        or not target or target.removed or target.spec.enabled==false or not anchorVisible
        or (rect and not view.preview and view.minimalRevealValue==0) then
        HideConnector(connector);return
    end
    -- Read only our own artwork frames. The external secure portrait anchor and
    -- Blizzard aura frames must never become layout dependencies of these lines.
    local cx,cy=frame:GetCenter();local tx,ty=target.frame:GetCenter()
    if not cx or not cy or not tx or not ty then HideConnector(connector);return end
    local ratio=target.frame:GetEffectiveScale()/frame:GetEffectiveScale()
    tx,ty=tx*ratio-cx,ty*ratio-cy
    local rx,ry=target.frame:GetWidth()*ratio/2,target.frame:GetHeight()*ratio/2
    local width,height,pixel,rowWidth=frame:GetWidth(),frame:GetHeight(),frame.layoutPixel,frame.layoutRowWidth
    local length=I.GuideLength(group)
    local opacity=I.GuideOpacity(group)
    if connector.opacity~=opacity then
        connector.row:SetColorTexture(1,1,1,opacity)
        connector.link:SetVertexColor(1,1,1,opacity)
        if connector.joint then connector.joint:SetVertexColor(1,1,1,opacity)end
        connector.opacity=opacity
    end
    -- The distance caption may move upward to match threat's screen gap.
    -- Keep its connector anchored to the numeric center independently.
    local rowOffset=group and group.id=="targetDistance"and -(frame.layoutCenterY or 0)or 0
    local horizontalLength=mouse and 0 or I.GuideHorizontalLength(group)
    if rx<=0 or ry<=0 or not pixel then HideConnector(connector);return end
    if connector.tx~=tx or connector.ty~=ty or connector.rx~=rx or connector.ry~=ry
        or connector.rect~=rect or connector.width~=width or connector.height~=height or connector.pixel~=pixel
        or connector.rowWidth~=rowWidth or connector.length~=length or connector.horizontalLength~=horizontalLength or connector.mouse~=mouse or connector.rowOffset~=rowOffset then
        local side=tx<0 and -1 or 1
        local innerX,y=side*width/2,height/2+rowOffset
        local iconEdge=side*(rowWidth/2+8)
        innerX=iconEdge+(innerX-iconEdge)*horizontalLength
        local vx,vy=innerX-tx,y-ty
        local function EdgeDistance(x,y)
            if rect then return math.max(math.abs(x)/rx,math.abs(y)/ry) end
            return math.sqrt(x*x/(rx*rx)+y*y/(ry*ry))
        end
        local distance=EdgeDistance(vx,vy)
        local edgeX,edgeY
        if mouse then
            -- Both endpoints follow the ray between the artwork centers. The
            -- mouse endpoint lies on the pulsing halo, with no horizontal arm.
            local mx,my=0,height/2
            vx,vy=mx-tx,my-ty
            local targetDistance=EdgeDistance(vx,vy)
            local haloRX,haloRY=rowWidth/2,frame.layoutBodyHeight/2
            local haloDistance=math.sqrt(vx*vx/(haloRX*haloRX)+vy*vy/(haloRY*haloRY))
            connector.outside=targetDistance>0 and haloDistance>0 and 1/targetDistance+1/haloDistance<1
            if connector.outside then
                innerX,y=mx-vx/haloDistance,my-vy/haloDistance
                edgeX,edgeY=tx+vx/targetDistance,ty+vy/targetDistance
            end
        else
            connector.outside=distance>1
            if connector.outside then edgeX,edgeY=tx+vx/distance,ty+vy/distance end
        end
        if connector.outside then
            -- The texture's 4px footprint has a 2px solid core and a 1px alpha
            -- shoulder on each side, so the quad boundary stays transparent.
            connector.row:SetThickness(2*pixel);connector.link:SetThickness(4*pixel)
            if horizontalLength>0 then
                connector.row:SetStartPoint("CENTER",connector.canvas,innerX,y)
                connector.row:SetEndPoint("CENTER",connector.canvas,iconEdge,y)
            end
            local startX,startY=innerX+(edgeX-innerX)*length,y+(edgeY-y)*length
            if length>0 then
                connector.link:SetStartPoint("CENTER",connector.canvas,startX,startY)
                connector.link:SetEndPoint("CENTER",connector.canvas,innerX,y)
            end
            if connector.joint then
                connector.joint:SetSize(8*pixel,8*pixel)
                connector.joint:ClearAllPoints();connector.joint:SetPoint("CENTER",connector.canvas,startX,startY)
                connector.jointMask:SetAllPoints(connector.joint)
            end
        end
        connector.tx,connector.ty,connector.rx,connector.ry,connector.rect=tx,ty,rx,ry,rect
        connector.width,connector.height,connector.pixel,connector.rowWidth=width,height,pixel,rowWidth
        connector.length=length
        connector.horizontalLength=horizontalLength;connector.mouse=mouse;connector.rowOffset=rowOffset
    end
    connector.row:SetShown(connector.outside and horizontalLength>0);connector.link:SetShown(connector.outside and length>0)
    if connector.joint then connector.joint:SetShown(connector.outside)end
    connector.hidden=not connector.outside
end
I.CreateGuideDecoration=Decoration
I.LayoutGuideDecoration=LayoutDecoration
I.UpdateGuideConnector=UpdateConnector
function I.Configure(view,o)
    local group=view.byID[o.spec.parent]
    local editing=view.preview and view.previewScope=="raidBuffs"
    o.buffIcons=o.buffIcons or {};o.entries=editing and S.PreviewEntries(group.raidBuffs,M.editor and M.editor.skillEntry,
        function(entry)return I.Kind(entry)~="buff" or entry.value~="" or (entry.alternative or "")~="" end) or I.Entries(group)
    o.native=not view.preview and NativeAvailable()
    if not view.preview then
        local decoration=Decoration(o)
        decoration.title:SetFont(M:EffectiveFontPath(M:DefaultFontPath()),12,"");decoration.layoutFontSize=nil
        decoration.layoutWidth=nil
    elseif o.decoration then o.decoration:Hide()end
    for index,entry in ipairs(o.entries)do
        local slot=Icon(view,o,index);slot.entry=entry;ResolveSlot(slot,entry)
        slot:SetScale(S.IconSize(group)/40);slot.rowX=nil
        slot.time:SetFont(M:EffectiveFontPath(M.MYRIAD),16,"OUTLINE")
        M.CustomMonitor.SetText(slot.time,"");slot.timerGate:SetAlpha(1)
        if not view.preview and not InCombatLockdown()then
            if o.native and not slot.weapon then
                if not slot.bound or slot.boundKey~=slot.lookupKey then Bind(slot)end
            elseif slot.container then slot.container:SetEnabled(false);slot.bound=false end
        end
        if slot.weapon then
            M.MasqueIcons.Reparent(slot.texture,slot.base)
            slot.timerGate:SetParent(slot.base)
            if slot.optionGlow then slot.optionGlow:SetParent(slot.base)end
            for _,native in ipairs(slot.nativeFrames or {})do native.gate:SetAlpha(1)end
        end
    end
    for index=#o.entries+1,#o.buffIcons do
        local slot=o.buffIcons[index];slot:Hide();slot.entry=nil;slot.observedPresence=nil
        if slot.container then slot.container:SetEnabled(false);slot.bound=false end
    end
    o.nextScan=0;o.nextInfo=0;o.raidBuffPaintedInEncounter=nil
end
local function Auras(view,animateOnly)
    if C_Secrets and C_Secrets.ShouldAurasBeSecret then
        local secret=Safe(C_Secrets.ShouldAurasBeSecret,"player")
        if not Readable(secret)or secret==true then return end
    end
    local index=I.MonitorAuraIndex(view,"player","HELPFUL",animateOnly)
    return index.byID,index.allNames,index.snapshot.complete and index.identitiesReadable
end
local function ReadableTable(value)
    return Readable(value) and type(value)=="table" and (not canaccesstable or canaccesstable(value))
end
local function PlayerAuraChanges(records,update)
    if not ReadableTable(update) or not Readable(update.isFullUpdate) or update.isFullUpdate~=false then return end
    local removed,updated,added=update.removedAuraInstanceIDs,update.updatedAuraInstanceIDs,update.addedAuras
    for _,list in ipairs({"removedAuraInstanceIDs","updatedAuraInstanceIDs","addedAuras"})do
        local value=update[list]
        if not Readable(value) or (value~=nil and not ReadableTable(value))then return end
    end
    records=records or {}
    local function Include(aura)
        if not ReadableTable(aura) then return end
        local helpful,id=aura.isHelpful,Number(aura.auraInstanceID)
        if not id or not Readable(helpful) or helpful~=true then return end
        local spellID=Number(aura.spellId) or Number(aura.spellID)
        local name=Readable(aura.name) and aura.name or nil
        if spellID or type(name)=="string"then
            records[id]={name=name,spellId=spellID,expirationTime=Number(aura.expirationTime)}
        end
    end
    for _,id in ipairs(removed or {})do
        id=Number(id);if not id then return end
        records[id]=nil
    end
    local query=C_UnitAuras and C_UnitAuras.GetAuraDataByAuraInstanceID
    for _,id in ipairs(updated or {})do
        id=Number(id);if not id then return end
        if records[id]then
            records[id]=nil
            Include(Safe(query,"player",id))
        end
    end
    for _,aura in ipairs(added or {})do Include(aura)end
    return records
end
local function PlayerAuraChangeIndex(view)
    local index=view.raidBuffChangeIndex
    if not index and view.raidBuffAuraChanges and next(view.raidBuffAuraChanges)then
        local snapshot={}
        for _,aura in pairs(view.raidBuffAuraChanges)do snapshot[#snapshot+1]=aura end
        index=I.BuildAuraIndex(snapshot)
        view.raidBuffChangeIndex=index
    end
    return index
end
local function BuffRemaining(slot,byID,byName,now)
    if not byID then return false end
    if slot.matchIndex==byID then
        if slot.permanentMatch then return true end
        if slot.matchExpires and slot.matchExpires>now then return true,slot.matchExpires-now end
        return false
    end
    local longest,permanent
    local function Include(aura)
        if not aura then return end
        local expires=Number(aura.expirationTime)
        if not expires or expires==0 then permanent=true
        elseif expires>now then longest=math.max(longest or 0,expires)end
    end
    for _,spell in ipairs(slot.spells)do
        local name=spell.matchName or (not tonumber(spell.value)and spell.value)
        if name then
            for _,aura in ipairs(byName[name]or {})do Include(aura)end
        end
        Include(spell.id and byID[spell.id])
        for id in pairs(spell.ids or {})do Include(byID[id])end
        if permanent then break end
    end
    slot.matchIndex,slot.matchExpires,slot.permanentMatch=byID,longest,permanent
    if permanent then return true end
    if longest then return true,longest-now end
    return false
end
local function TargetedBuffs(slot,now)
    local api=C_UnitAuras
    if not api then return false,nil,false end
    local query,byName=api.GetPlayerAuraBySpellID,api.GetAuraDataBySpellName
    local secrecy=C_Secrets and C_Secrets.ShouldSpellAuraBeSecret
    local neverSecret=Enum and Enum.SecrecyLevel and Enum.SecrecyLevel.NeverSecret
    local certain=query and next(slot.ids)~=nil and not slot.unresolvedSpell
    local longest
    local function Include(aura)
        local expires=Number(aura.expirationTime)
        if not expires or expires==0 then return true end
        if expires>now then longest=math.max(longest or 0,expires-now)end
    end
    for _,spell in ipairs(slot.spells)do
        local aura=spell.matchName and Safe(byName,"player",spell.matchName,"HELPFUL")
        if ReadableTable(aura) then
            if Include(aura) then return true,nil,true end
        end
    end
    for id in pairs(slot.ids)do
        local ok,aura
        if query then ok,aura=pcall(query,id)end
        if not ok or not Readable(aura)then
            certain=false
        elseif aura==nil then
            -- A restricted spell can return nil even while it is active.
            local restricted=Safe(secrecy,id)
            if not Readable(restricted) or restricted~=false then
                local level=neverSecret and Safe(C_Secrets and C_Secrets.GetSpellAuraSecrecy,id)
                if not neverSecret or Number(level)~=neverSecret then certain=false end
            end
        elseif ReadableTable(aura) then
            local helpful=aura.isHelpful
            if not Readable(helpful) or type(helpful)~="boolean" then
                certain=false
            elseif helpful then
                if Include(aura) then return true,nil,true end
            end
        else
            certain=false
        end
    end
    return longest~=nil,longest,certain
end
local function PaintNative(slot,threshold)
    if not slot.nativeFrames[1] then return false end
    local curve=Safe(ExpiryCurve,slot,threshold)
    local active,unknown,visible=false,false,true
    for _,native in ipairs(slot.nativeFrames)do
        local frame=native.frame
        local present=Safe(native.presence.IsVisible,native.presence)
        if type(present)~="boolean" then return false end
        local alpha=0
        local duration=curve and not M.Compat.Bool(Safe(frame.IsForbidden,frame)) and Safe(frame.GetAuraDuration,frame)
        if duration then
            local evaluated=Safe(duration.EvaluateRemainingDuration,duration,curve,0)
            if type(evaluated)=="number" then alpha=evaluated end
        end
        if not Readable(present) then unknown=true
        elseif present then
            active=true
            if not Readable(alpha) then
                if visible~=false then visible=nil end
            elseif alpha==0 then visible=false end
        end
        if native.gate.SetAlphaFromBoolean then native.gate:SetAlphaFromBoolean(present,alpha,1)
        elseif Readable(present)then native.gate:SetAlpha(present and alpha or 1)
        else return false end
        if native.time then
            local time=Safe(native.time.GetText,native.time)
            M.CustomMonitor.SetText(slot.time,type(time)=="nil" and "" or time)
            if slot.timerGate.SetAlphaFromBoolean then slot.timerGate:SetAlphaFromBoolean(present,1,0)
            elseif Readable(present)then slot.timerGate:SetAlpha(present and 1 or 0)end
        end
    end
    local knownPresence
    if active or not unknown then knownPresence=active end
    if unknown and visible~=false then visible=nil end
    return true,knownPresence,visible
end
local function PlaceArtwork(slot,parent)
    if slot.artworkParent==parent then return end
    M.MasqueIcons.Reparent(slot.texture,parent)
    slot.texture:ClearAllPoints();slot.texture:SetAllPoints(parent)
    slot.artworkParent=parent
end
function I.Paint(view,o,animateOnly)
    local group=view.byID[o.spec.parent]
    local shown=not(view.hidden and view.hidden[o.spec.id])and (view.preview or
        (group.enabled~=false and o.spec.enabled~=false
        and (not group.raidOnly or M.Compat.Bool(Safe(IsInRaid))or (Number(Safe(GetNumRaidMembers))or 0)>0)
        and (not group.hideWithoutTarget or M.Compat.Bool(Safe(UnitExists,"target")))))
    if o.frame:IsShown()~=shown then o.frame:SetShown(shown)end
    o.raidBuffPaintedInEncounter=not view.preview and view.raidEncounter
    if not shown then return end
    if not o.entries or #o.entries==0 then
        o.rowCount=0
        if o.rowWidth~=1 then o.rowWidth=1;o.frame:SetSize(1,66)end
        if not view.preview then LayoutDecoration(o,group,0);UpdateConnector(view,o)end
        return
    end
    local now=GetTime()
    if animateOnly and now<(o.nextScan or 0)then
        if not view.preview then UpdateConnector(view,o)end
        return
    end
    o.nextScan=now+.1
    local byID,byName,complete;if not view.preview then byID,byName,complete=Auras(view,animateOnly)end
    local delta=not view.preview and not complete and PlayerAuraChangeIndex(view)
    local displayed=o.displayedIcons or {};o.displayedIcons=displayed
    for index=#displayed,1,-1 do displayed[index]=nil end
    local snapshot,lines
    for _,slot in ipairs(o.buffIcons or {})do
        if slot.entry then
            if now>=(o.nextInfo or 0)then
                ResolveSlot(slot,slot.entry)
            end
            local completeFilter=slot.bound and slot.boundKey==slot.lookupKey and not slot.unresolvedSpell
            if not view.preview and o.native and not slot.weapon and not InCombatLockdown()
                and (not slot.bound or slot.boundKey~=slot.lookupKey)then
                Bind(slot)
                completeFilter=slot.bound and not slot.unresolvedSpell
            end
            local active,remaining=BuffRemaining(slot,byID,byName,now)
            if delta and not active and not slot.weapon then
                active,remaining=BuffRemaining(slot,delta.byID,delta.allNames,now)
            end
            local threshold=I.ReminderSeconds(slot.entry)
            local known=complete
            if not view.preview and not slot.weapon and not known and (not active or (remaining and remaining<threshold)) then
                local found,time,certain=TargetedBuffs(slot,now)
                if found then
                    if not time or not active then remaining=time
                    elseif remaining then remaining=math.max(remaining,time)end
                    active=true
                end
                known=certain
            end
            local shouldRemind=not active or (remaining and remaining<threshold)
            if not view.preview and not slot.weapon and (active or known) then slot.observedPresence=active end
            local observedMissing=slot.observedPresence==false
            -- A filter that is waiting for new IDs can still confirm a Buff
            -- it already tracks. Only a complete filter can confirm absence.
            local useNative=not view.preview and not known and shouldRemind and o.native and slot.bound
                and not slot.weapon and slot.boundIdentity==slot.identity
                and (completeFilter or observedMissing or active)
            slot.timerGate:SetAlpha(1)
            local layout=useNative and slot.nativeBackdrop
            local nativeOK,nativePresence,nativeVisible
            if useNative and not layout then nativeOK,nativePresence,nativeVisible=Safe(PaintNative,slot,threshold)end
            if nativeOK and (nativePresence==true or (nativePresence==false and completeFilter and not active))then
                slot.observedPresence=nativePresence
            end
            if slot.nativeFrames and not nativeOK then
                for _,native in ipairs(slot.nativeFrames)do native.gate:SetAlpha(1)end
                slot.timerGate:SetAlpha(1)
            end
            local visible
            if slot.weapon then
                if not snapshot then snapshot,lines=W.Snapshot(),{} end
                visible,remaining=W.Missing(slot.entry,slot.spell,snapshot,lines,threshold);visible=view.preview or visible
            else
                if view.preview then visible=true
                elseif known or not shouldRemind then visible=shouldRemind
                elseif layout then visible=true
                elseif nativeOK then visible=nativeVisible~=false
                -- Restricted reads do not turn unverified or previously active
                -- buffs into missing ones.
                elseif active then visible=true
                else visible=slot.observedPresence==false end
                if slot.entry.type=="weaponAura"and not view.preview then
                    local d=slot.spell.definition
                    visible=visible and d and (W.Applicable(16,d)==true or W.Applicable(17,d)==true)
                end
            end
            local entry=slot.entry.source or slot.entry
            local allowed=M.PlayerOtherMonitor.AuraAllowed(view,entry)
            local triggered=visible
            -- The native backdrop follows the aura group's right edge. A match
            -- moves the reminder out of view without reading the button state.
            slot.optionGlowParent=(nativeOK and slot.lastGate) or slot.base
            if not slot.nativeBackdrop then PlaceArtwork(slot,slot.optionGlowParent)end
            if slot.nativeBackdrop then
                slot.nativeBackdrop:SetShown(not not layout)
                M.CustomMonitor.SetVisual(slot.base,"SetAlpha",layout and 0 or 1)
                slot:EnableMouseMotion(not layout)
            end
            if slot.optionGlow and slot.optionGlow:GetParent()~=slot.optionGlowParent then
                slot.optionGlow:SetParent(slot.optionGlowParent)
            end
            visible=not not (visible and allowed)
            if slot:IsShown()~=visible then slot:SetShown(visible)end
            M.PlayerOtherMonitor.PaintAuraOptions(view,layout and slot.nativeArtwork or slot,entry,triggered and allowed,nil,now,
                allowed and not nativeOK and not layout and (slot.weapon or known))
            slot.remaining=remaining
            if not nativeOK or not (slot.nativeFrames[1] and slot.nativeFrames[1].time)then
                M.CustomMonitor.SetText(slot.time,S.FormatCountdown(view.preview and 80 or not layout and visible and remaining or nil))
            end
            if visible then displayed[#displayed+1]=slot end
            M.CustomMonitor.SetVisual(slot.texture,"SetAlpha",1)
        end
    end
    if now>=(o.nextInfo or 0)then o.nextInfo=now+1 end
    o.rowCount=#displayed;local width=S.IconRowWidth(group,#displayed)
    if o.rowWidth~=width then o.rowWidth=width;o.frame:SetSize(width,66)end
    for index,slot in ipairs(displayed)do
        local x=S.IconOffset(group,index,#displayed)
        if slot.rowX~=x then
            local scale=slot:GetScale()
            slot.rowX=x;slot:ClearAllPoints();slot:SetPoint("CENTER",o.frame,"CENTER",x/scale,-7/scale)
        end
    end
    if not view.preview then LayoutDecoration(o,group,#displayed);UpdateConnector(view,o)end
end
function I.Event(view,event,unit,deferAura,update)
    if (event=="UNIT_AURA"or event=="UNIT_INVENTORY_CHANGED")and unit~="player"then return end
    if event~="UNIT_AURA"and event~="GROUP_ROSTER_UPDATE"and event~="PLAYER_ENTERING_WORLD"and event~="PLAYER_TARGET_CHANGED"
        and event~="PLAYER_REGEN_DISABLED"and event~="PLAYER_REGEN_ENABLED"and event~="SPELLS_CHANGED"and event~="UNIT_INVENTORY_CHANGED"
        and event~="PLAYER_EQUIPMENT_CHANGED"and event~="GET_ITEM_INFO_RECEIVED"and event~="BAG_UPDATE_DELAYED"then return end
    local o=view.nodes.raidBuffsIcons;if not o then return end
    if event=="UNIT_AURA" then
        view.raidBuffAuraChanges=Safe(PlayerAuraChanges,view.raidBuffAuraChanges,update)
        view.raidBuffChangeIndex=nil
    elseif event=="PLAYER_ENTERING_WORLD" then
        view.raidBuffAuraChanges,view.raidBuffChangeIndex=nil,nil
    end
    if event=="UNIT_AURA"and deferAura then o.nextScan=0;return end
    if event=="SPELLS_CHANGED"or event=="PLAYER_REGEN_ENABLED"or event=="PLAYER_ENTERING_WORLD"then I.Configure(view,o)end
    o.nextScan=0;if event~="UNIT_AURA"then o.nextInfo=0 end
    I.Paint(view,o,false)
end
function I.Remove(view,o)
    for _,slot in ipairs(o.buffIcons or {})do if slot.container then slot.container:SetEnabled(false)end end
end
