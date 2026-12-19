local _,M=...
local T={}
M.BossTimeline=T
M.moduleIDs.bossTimeline=true
T.options={
    {"scale","缩放",1,.5,1.5,.05},
    {"timelineLength","轨道长度",400,180,800},
    {"timelineWidth","轨道粗细",3,1,10},
    {"timelineWindow","预警范围（秒）",30,10,120},
    {"timelineSize","预警图标大小",36,20,72},
    {"timelineFont","预警文字大小",14,10,24},
    {"timelineAlert","高亮阈值（秒）",5,0,10},
    {"timelineGlowColor","高亮颜色",{1,1,1,1}},
    {"timelineTicks","显示轨道刻度",true},
    {"timelineNames","显示预警名称",true},
    {"timelineTime","显示剩余秒数",true},
    {"timelineCount","显示施放次数",true},
    {"timelineReverse","反向位置",false},
}
local function normalize(g)
    for _,v in ipairs(T.options) do
        local key=v[1]
        if type(g[key])~=type(v[3]) then g[key]=M.Copy(v[3]) end
        if v[4] then
            local step=v[6] or 1
            local value=g[key]
            if value~=value then value=v[3]end
            g[key]=M.Clamp(math.floor(value/step+.5)*step,v[4],v[5])
        elseif type(v[3])=="table" then
            local color=g[key]
            for i=1,4 do
                if type(color[i])~="number" or not (color[i]>=0 and color[i]<=1)then
                    g[key]=M.Copy(v[3]);break
                end
            end
        end
    end
    g.height=g.timelineLength+g.timelineSize*1.3+6
    g.width=268+g.timelineSize*1.2
end
function T.SyncNodes(design)
    local g,d
    for _,n in ipairs(design.nodes) do
        if n.id=="bossTimeline" then g=n elseif n.id=="bossTimelineDisplay" then d=n end
    end
    if g and d then
        normalize(g)
        d.width,d.height=g.width,g.height
    end
end
function M:EnsureBossTimeline(design)
    local seen={}
    for _,n in ipairs(design.nodes) do seen[n.id]=true end
    for _,n in ipairs({
        {id="bossTimeline",compound="bossTimeline",kind="group",x=480,y=60,enabled=true,layer=902,rules={},conditions={}},
        {id="bossTimelineDisplay",parent="bossTimeline",kind="bosstimeline",internal=true,x=0,y=0,enabled=true,layer=903},
    }) do
        if not seen[n.id] then
            n.label="首领预警监控"
            n.point,n.anchor,n.scope,n.unit="CENTER","CENTER","player","player"
            n.scale,n.alpha,n.locked=1,1,true
            design.nodes[#design.nodes+1]=n
        end
    end
    T.SyncNodes(design)
end
M:EnsureBossTimeline(M.defaults)
if M.recordedDefaults then M:EnsureBossTimeline(M.recordedDefaults) end

-- Keep DBT's timer, audio and update loop alive. DBT reapplies alpha on
-- enlargement and pools frames, so release ownership before frame reuse.
local hidden,hooks={},{}
local function release(f)
    local owner=hidden[f]
    if not owner then return end
    hidden[f]=nil
    f:SetAlpha(owner.alpha)
    f:EnableMouse(owner.mouse)
end
local function mask(t)
    local bar=DBT and DBT.GetBar and DBT:GetBar(t.id)
    local f=bar and bar.frame
    if not f or bar.isSecret or not hooksecurefunc then return end
    if not hooks[f] then
        hooksecurefunc(f,"SetAlpha",function(frame,a)
            local owner=hidden[frame]
            if owner and not owner.writing then
                owner.alpha=a
                owner.writing=true
                frame:SetAlpha(0)
                owner.writing=false
            end
        end)
        f:HookScript("OnHide",function(frame) if not frame:IsShown() then release(frame) end end)
        hooks[f]=true
    end
    release(f)
    local owner={alpha=f:GetAlpha(),mouse=f:IsMouseEnabled(),writing=true,timer=t}
    hidden[f]=owner
    f:SetAlpha(0)
    f:EnableMouse(false)
    owner.writing=false
    t.barFrame=f
end
local timers,live={},nil
local function unmask(t)
    local owner=hidden[t.barFrame]
    if owner and owner.timer==t then release(t.barFrame) end
    t.barFrame=nil
end
local function remove(t)
    unmask(t)
    timers[t.id]=nil
end

local function label(f)
    local l=f:CreateFontString(nil,"OVERLAY","GameFontNormal")
    l:SetWordWrap(false)
    l:SetJustifyH("LEFT")
    return l
end
local function block(f,layer,r,g,b,a)
    local t=f:CreateTexture(nil,layer)
    t:SetColorTexture(r,g,b,a)
    return t
end
local function place(obj,parent,x,y)
    obj:ClearAllPoints()
    obj:SetPoint("CENTER",parent,"CENTER",x,y)
end
local function slot(o,i)
    local s=o.slots[i]
    if s then return s end
    s=CreateFrame("Frame",nil,o.track)
    s.icon=s:CreateTexture(nil,"ARTWORK")
    s.icon:SetAllPoints()
    s.icon:SetTexCoord(.07,.93,.07,.93)
    local countdown=CreateFrame("Frame",nil,s)
    countdown:SetAllPoints()
    countdown:SetFrameLevel(s:GetFrameLevel()+26)
    s.time=label(countdown)
    s.time:SetPoint("CENTER")
    s.time:SetTextColor(1,1,1,1)
    s.time:SetShadowColor(0,0,0,1)
    s.time:SetShadowOffset(0,-1)
    s.nameText=label(s)
    s.nameText:SetPoint("LEFT",s,"RIGHT",7,0)
    s.nameText:SetWidth(174)
    s.nameText:SetTextColor(1,1,1)
    o.slots[i]=s
    return s
end
local function earlier(a,b)
    if a.left==b.left then return a.order<b.order end
    return a.left<b.left
end
local function draw(o,now)
    local g,list=o.group,o.list
    local window,size=g.timelineWindow,g.timelineSize
    local count=0
    for _,t in pairs(o.source) do
        local left=o.demo and (t.offset*window-(now-o.demoStarted))%window or t.paused or t.ends-now
        if left<=0 and not o.demo and not t.keep and not (t.latest and now<t.latest) then
            remove(t)
        elseif left<=window then
            count=count+1
            t.left=math.max(0,left)
            list[count]=t
        elseif not o.demo then
            unmask(t)
        end
    end
    for i=#list,count+1,-1 do list[i]=nil end
    if count>1 then table.sort(list,earlier) end
    o.rail:SetShown(count>0)
    local previous=-10000
    for i,t in ipairs(list) do
        local s=slot(o,i)
        local left=t.left
        local urgent=g.timelineAlert>0 and left<=g.timelineAlert
        local y=(left/window-.5)*g.timelineLength
        local extent=size
        -- Stack close events upward, leaving the earliest on the exact time mark.
        y=math.max(y,previous+extent/2+3)
        previous=y+extent/2
        if y>g.timelineLength/2+1 then
            s:Hide()
            if not o.demo then unmask(t)end
        else
            if not o.demo and not t.barFrame then mask(t)end
            if s.item~=t or s.revision~=t.revision or s.format~=o.format then
                s.item,s.revision,s.format=t,t.revision,o.format
                s.icon:SetTexture(t.icon or 134400)
                s.nameText:SetText((t.name or "")..(g.timelineCount and t.count and (" ("..t.count..")") or ""))
                s.nameText:SetShown(g.timelineNames)
                s.nameText:ClearAllPoints()
                local side=g.timelineReverse and "RIGHT" or "LEFT"
                s.nameText:SetJustifyH(side)
                s.nameText:SetPoint(side,s,g.timelineReverse and "LEFT" or "RIGHT",
                    (g.timelineReverse and -1 or 1)*8,0)
                s.nameText:SetFont(o.font,g.timelineFont,"OUTLINE")
                s.time:SetFont(o.font,math.min(size*.56,g.timelineFont+2),"OUTLINE")
                s.time:SetTextColor(1,1,1,1)
                s.time:SetShown(g.timelineTime)
                s.icon:SetAlpha(t.fade and .55 or 1)
                s.nameText:SetAlpha(t.fade and .55 or 1)
                s.second=nil
            end
            if s.second~=math.ceil(left) then
                s.second=math.ceil(left)
                s.time:SetText(s.second)
            end
            if s.iconSize~=size then
                s:SetSize(size,size)
                M.MasqueIcons.Attach(s.icon,"bossTimeline",size,size)
                s.iconSize=size
            end
            if urgent and not s.glow then s.glow=M.CustomMonitor.CreateGlow(s,s.icon)end
            if s.glow then M.CustomMonitor.PaintGlow(s.glow,urgent,g.timelineGlowColor,now)end
            place(s,o.track,o.x,y)
            s:Show()
        end
    end
    for i=count+1,o.used do o.slots[i]:Hide() end
    o.used=count
    if not next(o.source) then o.track:Hide() end
end
local function wake(o)
    if not o or not o.active then return end
    o.track:Show()
    draw(o,GetTime())
end
function T.Build(view,o)
    o.track=CreateFrame("Frame",nil,o.frame)
    o.track:SetAllPoints()
    o.rail=CreateFrame("Frame",nil,o.track)
    o.rail:SetAllPoints()
    o.line=block(o.rail,"BACKGROUND",.78,.76,.68,.78)
    o.lineCore=block(o.rail,"ARTWORK",1,.97,.86,.54)
    local atlas=C_Texture and C_Texture.GetAtlasInfo or GetAtlasInfo
    if atlas and atlas("combattimeline-line-left") and atlas("combattimeline-line-right") then
        o.nativeRail={}
        for i,name in ipairs({"combattimeline-line-left","combattimeline-line-right"})do
            local texture=o.rail:CreateTexture(nil,"ARTWORK")
            texture:SetAtlas(name)
            texture:SetRotation(math.pi*.5)
            o.nativeRail[i]=texture
        end
        o.line:Hide();o.lineCore:Hide()
    end
    o.ticks={}
    for i=0,6 do
        local l=label(o.rail)
        l:SetTextColor(1,1,1)
        local mark=CreateFrame("Frame",nil,o.rail)
        local function half(side,a,b)
            local t=o.rail:CreateTexture(nil,"OVERLAY")
            t:SetTexture("Interface\\Buttons\\WHITE8X8")
            t:SetPoint(side=="LEFT" and "TOPLEFT" or "BOTTOMRIGHT",mark)
            t:SetPoint(side=="LEFT" and "BOTTOMRIGHT" or "TOPLEFT",mark,side=="LEFT" and "BOTTOM" or "TOP")
            if t.SetGradient and CreateColor then
                t:SetGradient("HORIZONTAL",CreateColor(.93,.91,.85,a),CreateColor(.93,.91,.85,b))
            elseif t.SetGradientAlpha then
                t:SetGradientAlpha("HORIZONTAL",.93,.91,.85,a,.93,.91,.85,b)
            end
            return t
        end
        o.ticks[i]={mark=mark,left=half("LEFT",0,.86),right=half("RIGHT",.86,0),text=l}
    end
    o.demo=view.preview
    o.list,o.slots,o.used={},{},0
    o.source=timers
    if o.demo then
        o.demoStarted=GetTime()
        o.source={}
        local ids={133,116,122,118}
        for i,id in ipairs(ids) do
            local info=C_Spell and C_Spell.GetSpellInfo and C_Spell.GetSpellInfo(id)
            o.source[i]={offset=(i-1)*.25+.09,icon=info and info.iconID or ({135812,135846,135848,136071})[i],
                name=info and info.name or ("DBM "..i),count=i,order=i}
        end
    end
    o.track:SetScript("OnUpdate",function(_,dt)
        o.elapsed=(o.elapsed or 0)+dt
        if o.elapsed>=1/60 then o.elapsed=o.elapsed%(1/60);draw(o,GetTime()) end
    end)
    o.track:Hide()
end
function T.Configure(view,o)
    local g=o.module
    if not g then return end
    o.group=g
    o.format=(o.format or 0)+1
    o.font=M:EffectiveFontPath(M:DefaultFontPath())
    local direction=g.timelineReverse and -1 or 1
    o.x=g.timelineNames and -direction*86 or 0
    o.line:SetSize(g.timelineWidth,g.timelineLength)
    place(o.line,o.rail,o.x,0)
    o.lineCore:SetSize(1,g.timelineLength)
    place(o.lineCore,o.rail,o.x,0)
    for i,texture in ipairs(o.nativeRail or {})do
        texture:SetSize(g.timelineLength*.5,g.timelineWidth)
        place(texture,o.rail,o.x,(2*i-3)*g.timelineLength*.25)
    end
    local divisions=g.timelineWindow%6==0 and 6 or 5
    for i,v in pairs(o.ticks) do
        local show=g.timelineTicks and i<=divisions
        v.mark:SetShown(show)
        v.left:SetShown(show);v.right:SetShown(show)
        v.text:SetShown(show)
        if show then
            local y=(i/divisions-.5)*g.timelineLength
            local endpoint=i==0 or i==divisions
            v.mark:SetSize(endpoint and 32 or 24,1.5)
            place(v.mark,o.rail,o.x,y)
            place(v.text,o.rail,o.x-direction*(g.timelineSize*.5+18),y)
            v.text:SetFont(o.font,12,"OUTLINE")
            v.text:SetText(math.floor(i*g.timelineWindow/divisions+.5))
        end
    end
    if not view.preview then
        live=o
        o.active=g.enabled~=false
        if not o.active then for _,t in pairs(timers) do unmask(t)end end
        if o.active then wake(o) else o.track:Hide() end
    end
end
function T.Paint(view,o)
    if not o.group then return end
    local visible=not (view.hidden and view.hidden[o.spec.id]) and (view.preview or o.group.enabled~=false)
    o.frame:SetShown(visible)
    if view.preview and visible and not o.active then o.demoStarted=GetTime();o.active=true;wake(o)
    elseif view.preview and not visible then o.active=false;o.track:Hide() end
end

local serial=0
local accepted={cd=true,next=true,stage=true,cast=true,target=true,berserk=true,warmup=true}
local function restricted(value)
    return issecretvalue and issecretvalue(value)
end
local function begin(_,id,msg,duration,icon,kind,spell,color,modID,keep,fade,name,guid,count,priority,full,variance,peak,enabled,textOnly)
    if restricted(enabled) or restricted(textOnly) or restricted(keep) or restricted(fade)
        or restricted(id) or restricted(duration) or restricted(kind) or restricted(modID)
        or not id or not accepted[kind] or not modID or type(duration)~="number" or duration<=0
        or (enabled==false and not textOnly) then return end
    if enabled==nil and not textOnly and not (DBT and DBT.GetBar and DBT:GetBar(id)) then return end
    local mod=DBM.GetModByName and DBM:GetModByName(modID)
    if mod and mod.isTrashMod then return end
    if timers[id] then remove(timers[id]) end
    serial=serial+1
    if restricted(peak) then peak=nil end
    if restricted(name) then name=nil end
    if restricted(msg) then msg=nil end
    if restricted(count) then count=nil end
    if restricted(icon) then icon=nil end
    local t={id=id,order=serial,ends=GetTime()+duration,icon=icon,mod=modID,keep=keep,fade=fade,
        latest=type(peak)=="number" and peak>duration and GetTime()+peak or nil,
        name=name or msg,count=name and count}
    timers[id]=t
    if live and live.active then wake(live)
    elseif C_Timer and C_Timer.After then
        C_Timer.After(duration+1,function()
            if timers[id]==t and not t.paused and not t.keep and (t.latest or t.ends)<=GetTime() then remove(t) end
        end)
    end
end
local function changed(event,id,a,b,c)
    if restricted(id) then return end
    local t=timers[id]
    if not t then return end
    if event=="DBM_TimerStop" then remove(t)
    elseif restricted(a) or restricted(b) then return
    elseif event=="DBM_TimerUpdate" and type(a)=="number" and type(b)=="number" then
        if t.latest then t.latest=GetTime()+b-a+(t.latest-t.ends) end
        t.ends=GetTime()+b-a
        if t.paused then t.paused=b-a end
    elseif event=="DBM_TimerPause" then t.paused=t.paused or math.max(0,t.ends-GetTime())
    elseif event=="DBM_TimerResume" and t.paused then
        if t.latest then t.latest=GetTime()+t.paused+(t.latest-t.ends) end
        t.ends=GetTime()+t.paused;t.paused=nil
    elseif event=="DBM_TimerUpdateIcon" then t.icon=a
    elseif event=="DBM_TimerUpdateName" then t.name=a;t.count=nil
    elseif event=="DBM_TimerFadeUpdate" then t.fade=c end
    t.revision=(t.revision or 0)+1
    wake(live)
end
local function finish(_,mod)
    for _,t in pairs(timers) do if mod and t.mod==mod.id then remove(t) end end
    wake(live)
end
local listener=CreateFrame("Frame")
local function connect()
    if not DBM or not DBM.RegisterCallback then return end
    listener:UnregisterAllEvents()
    DBM:RegisterCallback("DBM_TimerBegin",begin)
    for _,event in ipairs({"Stop","Pause","Resume","Update","UpdateIcon","UpdateName","FadeUpdate"}) do
        DBM:RegisterCallback("DBM_Timer"..event,changed)
    end
    DBM:RegisterCallback("DBM_Kill",finish)
    DBM:RegisterCallback("DBM_Wipe",finish)
end
listener:RegisterEvent("ADDON_LOADED")
listener:RegisterEvent("PLAYER_LOGIN")
listener:SetScript("OnEvent",connect)
connect()
