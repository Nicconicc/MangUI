local _,M=...
local C={};M.CustomMonitor=C
C.MAX_CODE=16384
C.fields={customCode=true,customEvents=true,customInterval=true}
C.status=setmetatable({},{__mode="k"})
C.defaultCode=[[function(state, event, ...)
    -- state 保存本条监控的数据；返回 false 隐藏图标。
    return {show = true, icon = 136219, count = 1, glow = false}
end]]
local function Public(v)return not issecretvalue or not issecretvalue(v)end
-- Use only for ordinary monitor-owned regions; native-managed regions keep
-- their original setters. Secret alpha/desaturation values bypass comparison.
function C.SetVisual(region,method,value)
    local cache=region.monitorVisualValues
    if not cache then cache={};region.monitorVisualValues=cache end
    if method=="SetDesaturated"then cache.SetDesaturation=nil
    elseif method=="SetDesaturation"then cache.SetDesaturated=nil end
    if not Public(value)then cache[method]=nil;region[method](region,value);return end
    if cache[method]~=nil and cache[method]==value then return end
    region[method](region,value);cache[method]=value
end
-- Native-managed labels remain untouched; opaque text always reaches the sink.
function C.SetText(label,value)
    if not Public(value)then
        label.monitorTextValid=nil;label:SetText(value);return
    end
    if label.monitorTextValid and label.monitorText==value then return end
    label:SetText(value);label.monitorText=value;label.monitorTextValid=true
end
local function Number(v)return Public(v)and type(v)=="number"and v==v and math.abs(v)<1000000000000 and v or nil end
function C.Valid(entry)
    if entry.customCode~=nil and (type(entry.customCode)~="string"or #entry.customCode>C.MAX_CODE)then return false end
    if entry.customEvents~=nil and (type(entry.customEvents)~="string"or #entry.customEvents>1024)then return false end
    local n=entry.customInterval
    if n~=nil and (type(n)~="number"or n~=n or (n~=0 and (n<.1 or n>60)))then return false end
    return true
end
function C.Defaults(entry)
    if entry.customCode==nil then entry.customCode=C.defaultCode end
    if entry.customEvents==nil then entry.customEvents="PLAYER_TARGET_CHANGED UNIT_HEALTH:target SPELL_UPDATE_COOLDOWN"end
    if entry.customInterval==nil then entry.customInterval=.1 end
end
function C.CreateGlow(parent,icon)
    local frame=CreateFrame("Frame",nil,parent);frame:SetAllPoints();frame:EnableMouse(false)
    frame:SetFrameLevel(parent:GetFrameLevel()+25)
    frame.glowIcon=icon
    local band=frame:CreateTexture(nil,"OVERLAY");frame.glowBand=band
    band:SetTexture(M.ART.."UI\\MonitorActivationGlow.blp");band:SetBlendMode("ADD")
    frame:Hide();return frame
end
local function SetGlowBounds(band,anchor)
    local width,height=anchor:GetSize()
    -- The silhouette occupies the central 70% of each atlas cell.
    local x=(Public(width) and width and width>0 and width or 40)*3/14
    local y=(Public(height) and height and height>0 and height or 40)*3/14
    band:ClearAllPoints()
    band:SetPoint("TOPLEFT",anchor,"TOPLEFT",-x,y)
    band:SetPoint("BOTTOMRIGHT",anchor,"BOTTOMRIGHT",x,-y)
end
local function AnchorGlow(frame)
    local icon=frame.glowIcon
    local cell,anchor
    if icon then cell,anchor=M.MasqueIcons.GlowGeometry(icon)end
    cell,anchor=cell or 0,anchor or icon or frame
    if frame.glowCell==cell and frame.glowAnchor==anchor then return end
    local band=frame.glowBand
    local x,y=(cell%4)*128,math.floor(cell/4)*128
    band:SetTexCoord((x+4)/512,(x+124)/512,(y+4)/512,(y+124)/512)
    if not pcall(SetGlowBounds,band,anchor)then SetGlowBounds(band,frame)end
    frame.glowCell,frame.glowAnchor=cell,anchor
end
function C.PaintGlow(frame,enabled,color,now)
    frame:SetShown(enabled==true)
    if not enabled then return end
    local level=frame:GetParent():GetFrameLevel()+25
    if frame:GetFrameLevel()~=level then frame:SetFrameLevel(level)end
    AnchorGlow(frame)
    local c=color or {1,.82,0,1};local pulse=math.sin((now or GetTime())*6)
    local prior=frame.monitorGlowColor
    if not prior or prior[1]~=c[1]or prior[2]~=c[2]or prior[3]~=c[3]or prior[4]~=c[4]then
        frame.glowBand:SetVertexColor(c[1],c[2],c[3],c[4])
        prior=prior or {};frame.monitorGlowColor=prior
        prior[1],prior[2],prior[3],prior[4]=c[1],c[2],c[3],c[4]
    end
    frame.glowBand:SetAlpha(.95+.05*pulse)
end
function C.Glow(slot,enabled)
    if not slot.customGlow then slot.customGlow=C.CreateGlow(slot,slot.texture)end
    C.PaintGlow(slot.customGlow,enabled)
end

M.Packages.schema["Cooldowns/CustomCode"]={C=C,Public=Public,Number=Number}
