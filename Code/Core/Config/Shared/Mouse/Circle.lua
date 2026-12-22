local _,M=...
local S={};M.MouseCircle=S
local ART="Interface\\AddOns\\MangUI\\Assets\\MouseCircle\\"
local RING=ART.."circle_border5.tga"
local outerDefault={1,1,1,1}
local innerDefault={1,.6118,.9255,1}
local gcdDefault={1,1,1,1}
local pollInterval=.1
local moduleLabel="鼠标功能及提示"
local shortcutFields={"mouseUnitMenu","mouseUnitMarks","mouseAltInvite","mouseShiftFocus"}
local function Reset(o)
    o.clickAt=nil;o.clickHeld=nil;o.gcdStart=nil;o.gcdDuration=nil;o.gcdRate=nil
    o.mouseX=nil;o.mouseY=nil;o.outerSize=nil;o.innerSize=nil;o.innerAlpha=nil
    o.mouseCooldownAt=nil;o.mouseCastAt=nil;o.mouseCooldownRevision=nil;o.mouseCastRevision=nil
    o.mouseCooldownStart=nil;o.mouseCooldownDuration=nil;o.mouseCooldownRate=nil;o.mouseCasting=nil
    o.mouseCooldownObject=nil;o.mouseCooldownSerial=0;o.gcdNativeSerial=nil;o.gcdFinishedSerial=nil
end
local function Shown(region,shown)
    if region:IsShown()~=shown then region:SetShown(shown) end
end
local function Color(o,key,region,method,color)
    local cache=o.mouseColors
    local previous=cache[key]
    local r,g,b,a=color[1],color[2],color[3],color[4] or 1
    if previous and previous[1]==r and previous[2]==g and previous[3]==b and previous[4]==a then return end
    region[method](region,r,g,b,a)
    previous=previous or {};previous[1],previous[2],previous[3],previous[4]=r,g,b,a;cache[key]=previous
end
local function Templates()
    return {
        {id="mouseCircle",label=moduleLabel,kind="group",compound="mouseCircle",scope="player",unit="player",
            x=0,y=0,width=50,height=50,scale=1,point="CENTER",anchor="CENTER",alpha=1,enabled=true,locked=true,layer=700,
            outerColor={1,1,1,1},innerColor={1,.61176472902298,.92549026012421,1},gcdColor={.93725496530533,1,.98823535442352,1},rules={},conditions={}},
        {id="mouseCircleRings",label="鼠标光圈提示",kind="mousecircle",parent="mouseCircle",internal=true,locked=true,
            scope="player",unit="player",x=0,y=0,width=50,height=50,scale=1,point="CENTER",anchor="CENTER",alpha=1,enabled=true,layer=701},
    }
end
function M:EnsureMouseCircleModule(design)
    local circle,rings,legacy
    for i=#design.nodes,1,-1 do
        local n=design.nodes[i]
        if n.id=="mouseCircle" then circle=n
        elseif n.id=="mouseCircleRings" then rings=n
        elseif n.id=="mouseShortcuts" then
            legacy=table.remove(design.nodes,i)
        end
    end
    local defaults=Templates()
    if not circle then
        circle=defaults[1]
        design.nodes[#design.nodes+1]=circle
    end
    if not rings then design.nodes[#design.nodes+1]=defaults[2] end
    circle.label=moduleLabel
    if circle.showMouseCircle==nil then circle.showMouseCircle=true end
    for _,key in ipairs({"outerColor","innerColor","gcdColor"}) do
        if type(circle[key])~="table" then circle[key]=defaults[1][key] end
    end
    local shortcutsWereDisabled=circle.mouseShortcutsEnabled==false
        or (circle.mouseShortcutsEnabled==nil and legacy and legacy.enabled==false)
    for _,key in ipairs(shortcutFields) do
        if shortcutsWereDisabled then circle[key]=false
        elseif circle[key]==nil then circle[key]=not legacy or legacy[key]~=false end
    end
    circle.mouseShortcutsEnabled=nil
end
M.moduleIDs.mouseCircle=true
M:EnsureMouseCircleModule(M.defaults)
if M.recordedDefaults then M:EnsureMouseCircleModule(M.recordedDefaults) end

M.Packages.schema["Mouse/Circle"]={S=S,ART=ART,RING=RING,outerDefault=outerDefault,innerDefault=innerDefault,gcdDefault=gcdDefault,pollInterval=pollInterval,Reset=Reset,Shown=Shown,Color=Color}
