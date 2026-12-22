local _,M=...
local I,S,W=M.RaidBuffMonitor,M.PlayerSkillMonitor,M.WeaponEnhancements
local Safe,Number,Readable=I.Safe,I.Number,I.Readable
local function HideConnector(connector)
    if connector.hidden then return end
    connector.row:Hide();connector.link:Hide()
    if connector.joint then connector.joint:Hide()end
    connector.hidden=true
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
