local _,M=...
local C,D=M.Compat,M.SpecialBarData.empower
local A=M.PlayerCastArt
local E={};M.EmpowerCast=E
local function Query(fn,...)
    if type(fn)~="function"then return end
    local ok,value=pcall(fn,...);if ok then return value end
end
-- Seed each family from client spell data so rank names use the game locale.
local channelFamilies={
    {1120,5}, {689,5}, {15407,3}, {10797,6},
    {5145,5}, {10,8}, {5740,4}, {1949,15}, {1510,6}, {16914,10},
}
local clientChannelFamilies={
    [16001]={{1316697,6},{1316995,3,true}},
    [38001]={{47540,3,true},{53005,3,true},{53006,3,true},{53007,3,true},{48045,5}},
}
local channelRanks={[5143]=3,[5144]=4}
local function MatchChannel(families,id,name)
    if not families then return end
    for _,family in ipairs(families)do
        if id==family[1]then return family[2],family[3]end
        local localized=Query(C_Spell and C_Spell.GetSpellName or GetSpellInfo,family[1])
        if C.Readable(name) and localized and name==localized then return family[2],family[3]end
    end
end
function E.ChannelTicks(id,name)
    local ticks=channelRanks[id]
    if ticks then return ticks end
    local count,first=MatchChannel(clientChannelFamilies[C.interface],id,name)
    if count then return count,first end
    return MatchChannel(channelFamilies,id,name)
end
function E.Decorate(c,unit,count)
    c.empowered=true;c.channel=false
    count=C.Number(count)
    if not count or count<1 or count>5 then return end
    local stages,total={},0
    for i=1,count do
        local ms=C.Number(Query(GetUnitEmpowerStageDuration,unit,i-1))
        if not ms or ms<=0 then return end
        stages[i]={start=total,finish=total+ms/1000};total=stages[i].finish
    end
    local hold=C.Number(Query(GetUnitEmpowerHoldAtMaxTime,unit))
    if not hold or hold<0 then return end
    c.empowerStages,c.empowerHold,c.empowerTotal=stages,hold,total+hold/1000
    if c.start then c.finish=c.start+c.empowerTotal end
    -- Native duration objects can carry a restricted start time without Lua
    -- inspecting or doing arithmetic on it. Stage lengths must be public.
    if C_DurationUtil and C_DurationUtil.CreateDuration then
        local start=c.start
        if not start and c.duration then start=Query(c.duration.GetStartTime,c.duration)end
        if not C.Readable(start)or type(start)=="number"then
            local full=C_DurationUtil.CreateDuration()
            if full and full.SetTimeFromStart then
                full:SetTimeFromStart(start,c.empowerTotal);c.duration=full;c.empowerNative=true
            end
        end
    end
end
function E.Preview(c)
    if not c.active then return end
    if C.interface==16001 or C.interface==38001 then
        c.channel=true;c.channelTicks=5
        return
    end
    if not C.retail then return end
    local _,class=UnitClass("player");if class~="EVOKER"then return end
    c.empowered=true;c.channel=false;c.empowerHold=1;c.empowerTotal=4
    c.empowerStages={{start=0,finish=1},{start=1,finish=2},{start=2,finish=3}}
    c.start=GetTime()-1.5;c.finish=c.start+4
end
local function Frame(parent,level)
    -- Classic clients need an ordinary frame: this retail layout template may
    -- not exist at all. Query before inheriting; never fail by probing CreateFrame.
    local name="DisableUntrustedLayoutScriptsTemplate"
    local supported=C_XMLUtil and Query(C_XMLUtil.GetTemplateInfo,name)
    local f=CreateFrame("Frame",nil,parent,supported and name or nil)
    f:EnableMouse(false);f:SetFrameLevel(level);return f
end
local function Art(parent,owner,n,color)
    local f=Frame(parent,parent:GetFrameLevel()+1);f:SetAllPoints(owner)
    local t=f:CreateTexture(nil,"ARTWORK");t:SetAllPoints();t:SetTexture(M:TextureFile(n.file))
    t:SetBlendMode(n.blend or "BLEND");t:SetVertexColor(unpack(color))
    f.art=t;return f
end
local function Boundary(parent,color)
    local boundary=Frame(parent,parent:GetFrameLevel()+6)
    boundary:SetSize(1,12)
    local marker=boundary:CreateTexture(nil,"ARTWORK");marker:SetAllPoints();marker:SetColorTexture(1,1,1,.25)
    local flash=Frame(boundary,boundary:GetFrameLevel()+1);flash:SetSize(1,12);flash:SetPoint("CENTER",boundary,"CENTER",0,0)
    local glow=flash:CreateTexture(nil,"OVERLAY");glow:SetPoint("CENTER");glow:SetSize(124,76)
    glow:SetTexture("Interface\\CastingBar\\UI-CastingBar-Spark");glow:SetBlendMode("ADD");glow:SetVertexColor(unpack(color))
    local core=flash:CreateTexture(nil,"OVERLAY");core:SetPoint("CENTER");core:SetSize(48,92)
    core:SetTexture("Interface\\CastingBar\\UI-CastingBar-Spark");core:SetBlendMode("ADD");core:SetVertexColor(1,1,.9,1)
    flash:SetAlpha(0);boundary.flash=flash;return boundary
end
local function Ready(o,key)
    local a=o[key]
    if a and not a.ready then
        if a.root then a.root:Hide()end
        o[key]=nil;a=nil
    end
    return a
end
local function AddSegment(a,f,n)
    local i=#a.backgrounds+1
    local color=D.colors[(i-1)%#D.colors+1]
    local clip=Frame(a.root,a.root:GetFrameLevel()+1);clip:SetClipsChildren(true)
    a.dimmed[i]=Art(clip,f,n,{color[1]*.24,color[2]*.24,color[3]*.24,1})
    local bright=Art(clip,f,n,color);bright:SetFrameLevel(clip:GetFrameLevel()+2)
    bright:SetAlpha(0);a.backgrounds[i]=clip;a.colors[i]=bright
end
local function TintSegment(a,i,n,color)
    local dimColor={color[1]*.24,color[2]*.24,color[3]*.24,1}
    local bright,dim=a.colors[i],a.dimmed[i]
    bright.art:SetVertexColor(unpack(color));dim.art:SetVertexColor(unpack(dimColor))
    A.Draw(bright.art,bright,n,1,color);A.Draw(dim.art,dim,n,1,dimColor)
end
local function Ensure(o)
    local existing=Ready(o,"empower");if existing then return existing end
    local f,n=o.frame,o.spec
    local a={}
    a.root=Frame(f,f:GetFrameLevel()+1);a.root:Hide();a.root:SetAllPoints(f)
    a.backgrounds={};a.dimmed={};a.colors={};a.boundaries={}
    for i=1,6 do
        -- Both layers use the same stage color and crop of the full artwork.
        -- A whole segment becomes bright only when its finish time is reached.
        AddSegment(a,f,n)
    end
    a.driver=CreateFrame("StatusBar",nil,a.root);a.driver:EnableMouse(false)
    a.driver:SetStatusBarTexture("Interface\\Buttons\\WHITE8X8")
    a.driver:SetStatusBarColor(1,1,1,0);a.driver:GetStatusBarTexture():SetAlpha(0)
    a.foreground=Frame(a.root,a.root:GetFrameLevel()+8);a.foreground:SetAllPoints(f)
    a.halo=a.foreground:CreateTexture(nil,"OVERLAY")
    a.halo:SetTexture("Interface\\CastingBar\\UI-CastingBar-Spark");a.halo:SetBlendMode("ADD")
    a.halo:SetVertexColor(unpack(D.sparkColor));a.halo:SetSize(84,48);a.halo:SetAlpha(.6)
    a.spark=a.foreground:CreateTexture(nil,"OVERLAY")
    a.spark:SetTexture("Interface\\CastingBar\\UI-CastingBar-Spark");a.spark:SetBlendMode("ADD")
    a.spark:SetVertexColor(1,1,.9,1);a.spark:SetSize(52,36)
    a.sparkCore=a.foreground:CreateTexture(nil,"OVERLAY")
    a.sparkCore:SetColorTexture(1,1,.9,1);a.sparkCore:SetBlendMode("ADD");a.sparkCore:SetSize(2,12)
    for i=1,5 do a.boundaries[i]=Boundary(a.root,D.colors[i])end
    a.label=a.foreground:CreateFontString(nil,"OVERLAY")
    a.label:SetFont(M.MYRIAD,D.stageFontSize,"OUTLINE")
    a.label:SetTextColor(1,1,1,1);a.label:SetShadowColor(0,0,0,1);a.label:SetShadowOffset(2,-2)
    a.label:SetPoint("CENTER",f,"CENTER",0,30)
    -- Publish only a complete tree. A failed child allocation remains hidden
    -- and cannot poison the next retry with a partial object.
    a.ready=true;o.empower=a
    return a
end
local function Step(points)
    if not(C_CurveUtil and C_CurveUtil.CreateCurve and Enum and Enum.LuaCurveType)then return end
    local curve=C_CurveUtil.CreateCurve();curve:SetType(Enum.LuaCurveType.Step)
    for _,p in ipairs(points)do curve:AddPoint(p[1],p[2])end
    return curve
end
local function Layout(a,o,c)
    local width,height=o.spec.width or 512,o.spec.height or 128
    local signature=width..":"..height..":"..c.empowerTotal
    for _,stage in ipairs(c.empowerStages)do signature=signature..":"..stage.finish end
    if a.signature==signature then return end
    a.signature=signature;a.stageCurves={};a.flashCurves={};local points={{0,0}}
    local left,span=A.ProgressBounds(o.spec)
    a.driver:ClearAllPoints();a.driver:SetPoint("LEFT",o.frame,"LEFT",left,0)
    a.driver:SetSize(span,height)
    for i,stage in ipairs(c.empowerStages)do points[#points+1]={stage.finish,i}end
    a.stageCurve=Step(points)
    local count=#c.empowerStages
    -- The hold interval belongs to the last real stage, regardless of whether
    -- this spell has three, four or five stages.
    for i,clip in ipairs(a.backgrounds)do
        if i<=6 then TintSegment(a,i,o.spec,D.colors[math.min(i,count)])end
        local stage=c.empowerStages[i]
        local lo,hi
        if stage then lo,hi=stage.start,stage.finish
        elseif i==6 then lo,hi=c.empowerStages[count].finish,c.empowerTotal end
        if lo and hi>lo then
            clip:ClearAllPoints();clip:SetPoint("LEFT",o.frame,"LEFT",left+span*lo/c.empowerTotal,0)
            clip:SetSize(span*(hi-lo)/c.empowerTotal,height);clip:SetAlpha(1);clip:Show()
            -- The hold area shares the final stage's bright state; it never
            -- creates another completed-stage count.
            local finish=stage and stage.finish or c.empowerStages[count].finish
            a.stageCurves[i]=Step({{0,0},{finish,1}})
        else clip:Hide()end
    end
    for i,boundary in ipairs(a.boundaries)do
        local stage=c.empowerStages[i]
        if stage then
            boundary:ClearAllPoints();boundary:SetPoint("CENTER",o.frame,"LEFT",left+span*stage.finish/c.empowerTotal,0);boundary:Show()
            a.flashCurves[i]=Step({{0,0},{stage.finish,1},{stage.finish+.08,.65},{stage.finish+.18,.25},{stage.finish+.32,0}})
        else boundary:Hide();boundary.flash:SetAlpha(0)end
    end
end
local function LayoutChannel(a,o,ticks,first,total)
    local n=o.spec
    local width,height=n.width or 512,n.height or 128
    local signature=table.concat({"channel",width,height,ticks,first and 1 or 0,total or 0},":")
    if a.signature==signature then return end
    a.signature=signature
    a.stageCurves,a.flashCurves={},{}
    local intervals=ticks-(first and 1 or 0)
    local left,span=A.ProgressBounds(n)
    a.driver:ClearAllPoints();a.driver:SetPoint("LEFT",o.frame,"LEFT",left,0);a.driver:SetSize(span,height)
    while #a.backgrounds<intervals do AddSegment(a,o.frame,n)end
    for i,clip in ipairs(a.backgrounds)do
        clip:SetShown(i<=intervals)
        if i<=intervals then
            TintSegment(a,i,n,D.colors[(i-1)%#D.colors+1])
            clip:ClearAllPoints();clip:SetPoint("LEFT",o.frame,"LEFT",left+span*(1-i/intervals),0)
            clip:SetSize(span/intervals,height)
            a.stageCurves[i]=Step({{0,1},{i/intervals,0}})
        end
    end
    while #a.boundaries<ticks do
        a.boundaries[#a.boundaries+1]=Boundary(a.root,D.colors[#a.boundaries%#D.colors+1])
    end
    local flashDuration=total or intervals
    for i,boundary in ipairs(a.boundaries)do
        boundary:SetShown(i<=ticks)
        if i<=ticks then
            local crossing=(i-(first and 1 or 0))/intervals
            boundary:ClearAllPoints();boundary:SetPoint("CENTER",o.frame,"LEFT",left+span*(1-crossing),0)
            local flash={{crossing,1},{crossing+.08/flashDuration,.65},
                {crossing+.18/flashDuration,.25},{crossing+.32/flashDuration,0}}
            if crossing>0 then table.insert(flash,1,{0,0})end
            a.flashCurves[i]=Step(flash)
        else boundary.flash:SetAlpha(0)end
    end
end
local function FlashAt(age)
    return age>=0 and(age<.08 and 1 or age<.18 and .65 or age<.32 and .25 or 0)or 0
end
local function Evaluate(c,elapsed,curve,fallback)
    if not curve then return fallback end
    local value
    if elapsed then value=Query(curve.Evaluate,curve,elapsed)
    elseif c.duration then value=Query(c.duration.EvaluateElapsedDuration,c.duration,curve)end
    if C.Readable(value)and value==nil then return fallback end
    return value
end
local function PlayBoundarySound(point,c,alpha,enabled)
    if not enabled or not PlaySoundFile or not C.Readable(alpha) or not c.start then return end
    if alpha>0 and (point.soundStart~=c.start or point.soundChannel~=c.channel) then
        point.soundStart,point.soundChannel=c.start,c.channel
        PlaySoundFile(M.ART.."Player\\CastStage.ogg","SFX")
    end
end
-- Ordinary casts retain their original fill, tint and text. Only the three
-- boundary flashes are shared with empowerment; there are no stage overlays.
local function RegularPoints(o,c,elapsedOverride,playSound,fillEdge)
    local a=Ready(o,"castPoints")
    if not c.active or c.empowered then
        if a then a.root:Hide()end
        return
    end
    local total=c.start and c.finish and c.finish-c.start
    if total and total<=0 then total=nil end
    local elapsed=total and(elapsedOverride or math.max(0,GetTime()-c.start))
    local duration=c.duration
    if not elapsed and not(duration and duration.EvaluateElapsedPercent)then
        if a then a.root:Hide()end
        return
    end
    if not a then
        a={points={}}
        a.root=Frame(o.frame,o.frame:GetFrameLevel()+1);a.root:Hide();a.root:SetAllPoints(o.frame)
        a.ready=true;o.castPoints=a
    end
    local width=o.spec.width or 512
    if a.width~=width or a.total~=total or a.channel~=c.channel then
        a.width,a.total,a.channel=width,total,c.channel
        local left,span=A.ProgressBounds(o.spec)
        for i=1,3 do
            local point=a.points[i] or Boundary(a.root,D.colors[i])
            a.points[i]=point
            local fraction=i/4
            point:ClearAllPoints();point:SetPoint("CENTER",o.frame,"LEFT",left+span*fraction,0)
            point:Show()
            point.crossing=c.channel and 1-fraction or fraction
            -- Public timings use the exact .32s empower flash envelope. If a
            -- native timer keeps total time secret, evaluate a normalized curve
            -- in the engine instead of reading/comparing a restricted value.
            local span=total or 4;local crossing=point.crossing
            point.curve=Step({{0,0},{crossing,1},{crossing+.08/span,.65},
                {crossing+.18/span,.25},{crossing+.32/span,0}})
        end
    end
    if not a.root:IsShown()then a.root:Show()end
    for _,point in ipairs(a.points)do
        if fillEdge then
            -- The stage marker stays at the crossing; the flash follows the
            -- same clipped texture that the player sees during its fade.
            M.RendererInternals.CachedPoint(point,"flashPoint",point.flash,"CENTER",fillEdge,"RIGHT",0,0)
        end
        local alpha=0
        if elapsed then
            local age=elapsed-total*point.crossing
            alpha=FlashAt(age)
        elseif point.curve then
            local value=Query(duration.EvaluateElapsedPercent,duration,point.curve)
            if not C.Readable(value)or value~=nil then alpha=value end
        end
        -- The only sink for an opaque curve result is the native alpha setter.
        PlayBoundarySound(point,c,alpha,playSound)
        M.RendererInternals.CachedValue(point,"flashAlpha",point.flash,"SetAlpha",alpha)
    end
end
function E.AttackPoints(o,active,elapsed,total)
    if not active then
        local a=Ready(o,"castPoints");if a then a.root:Hide()end
        return
    end
    -- Attack timers already expose validated public elapsed/total values.
    -- Reuse the ordinary cast's exact three-point art and flash envelope,
    -- including pause/resume timing, without changing the attack fill.
    local c=o.attackPointTiming
    if not c then c={active=true,start=0,channel=false};o.attackPointTiming=c end
    c.finish=total
    RegularPoints(o,c,math.max(0,elapsed))
end
local playerCastFill="waba76314011"
local interruptColor={1,.13,.12,1}
local function ChannelTiming(view,c)
    local timing=view.channelTiming
    -- CHANNEL_START owns the clock. Pushback can revise both timestamps
    -- while the same cast is still running. Also handle joining mid-cast.
    if not timing or timing.ticks~=c.channelTicks or c.start>=timing.finish then
        timing={start=c.start,finish=c.finish,ticks=c.channelTicks,channel=true}
        view.channelTiming=timing
    end
    return timing
end
local function RememberPlayerCast(view,o,c,s)
    if view.preview or o.spec.id~=playerCastFill or not c.active then return end
    local cast=view.interruptCast or {}
    view.interruptCast=cast
    cast.seenAt=GetTime();cast.unit=s.unit;cast.start=c.start;cast.finish=c.finish
    cast.channel,cast.empowered,cast.icon=c.channel,c.empowered,c.icon
end
local function InterruptVisual(view,cast,now)
    local o=view.nodes[playerCastFill]
    if not o or o.removed or o.spec.enabled==false or (o.module and o.module.enabled==false) then return end
    local frame=o.frame
    local a=o.interruptVisual
    if not a then
        local root=Frame(frame:GetParent(),frame:GetFrameLevel()+10);root:Hide()
        a={root=root,background=root:CreateTexture(nil,"BACKGROUND"),
            fill=root:CreateTexture(nil,"ARTWORK"),
            icon=root:CreateTexture(nil,"OVERLAY")}
        o.interruptVisual=a;view.interruptVisual=a
        root:SetScript("OnUpdate",function(self)
            local age=GetTime()-a.started
            if age>=.45 then self:Hide();return end
            local shake=math.max(0,1-age/.22)
            local x=math.sin(age*math.pi*32)*7*shake
            self:ClearAllPoints();self:SetPoint("CENTER",frame,"CENTER",x,0)
            self:SetAlpha(1-M.Clamp((age-.16)/.29,0,1))
        end)
    end
    local root=a.root
    local width,height=o.spec.width or 512,o.spec.height or 128
    local ratio=1
    if cast.start and cast.finish and cast.finish>cast.start then
        ratio=M.Clamp((now-cast.start)/(cast.finish-cast.start),0,1)
        if cast.channel then ratio=1-ratio end
    end
    root:SetScale(frame:GetScale());root:SetSize(width,height)
    root:SetFrameLevel(frame:GetFrameLevel()+10)
    root:ClearAllPoints();root:SetPoint("CENTER",frame,"CENTER",0,0)
    local background=view.nodes.wa1537213e27
    if background and not background.removed and background.spec.enabled~=false then
        a.background:SetAllPoints(root);a.background:SetTexture(M:TextureFile(background.spec.file))
        M.RendererInternals.TextureCoords(a.background,background.spec)
        A.Draw(a.background,root,background.spec,1,{1,1,1,1})
        a.background:Show()
    else a.background:Hide() end
    a.fill:SetTexture(M:TextureFile(o.spec.file));a.fill:SetBlendMode(o.spec.blend or "BLEND")
    a.fill:SetVertexColor(unpack(interruptColor))
    A.PaintProgress(a,a.fill,root,o.spec,ratio,interruptColor)
    local icon=view.nodes.wa8fa968f2a9
    local fx,fy=frame:GetCenter()
    local ix,iy
    if icon and not icon.removed and icon.spec.enabled~=false then ix,iy=icon.frame:GetCenter() end
    fx,fy,ix,iy=C.Number(fx),C.Number(fy),C.Number(ix),C.Number(iy)
    if fx and fy and ix and iy then
        local scale=frame:GetEffectiveScale()
        local iconScale=icon.frame:GetEffectiveScale()
        local texture=cast.icon
        if C.Readable(texture) and texture==nil then texture=134400 end
        a.icon:SetTexture(M:TextureFile(texture))
        a.icon:SetSize(icon.spec.width*iconScale/scale,icon.spec.height*iconScale/scale)
        a.icon:SetPoint("CENTER",root,"CENTER",ix*iconScale/scale-fx,iy*iconScale/scale-fy)
        a.icon:Show()
    else a.icon:Hide() end
    a.started=now;root:SetAlpha(1);root:Show()
end
function E.InterruptEvent(view,event,unit,castID)
    if unit~="player" and unit~="vehicle" and event~="PLAYER_ENTERING_WORLD" then return end
    if event=="UNIT_SPELLCAST_START" or event=="UNIT_SPELLCAST_CHANNEL_START" or event=="UNIT_SPELLCAST_EMPOWER_START"
        or event=="PLAYER_ENTERING_WORLD" then
        view.interruptCast=nil;view.interruptCastID=C.Readable(castID) and castID or nil
        if view.interruptVisual then view.interruptVisual.root:Hide() end
        if C.interface==16001 and unit~="vehicle" then
            view.channelTiming=nil
            if event=="UNIT_SPELLCAST_CHANNEL_START" then
                -- Capture before a damage update can shorten the first rendered frame.
                local c=C.GetCast("player")
                if c.channelTicks and c.start and c.finish and c.finish>c.start then
                    ChannelTiming(view,c)
                end
            end
        end
        return
    end
    if view.interruptCastID and C.Readable(castID) and castID and castID~=view.interruptCastID then return end
    if unit=="player" and event=="UNIT_SPELLCAST_CHANNEL_STOP" then view.channelTiming=nil end
    local cast=view.interruptCast
    if not cast or (cast.unit and cast.unit~=unit) then return end
    if event=="UNIT_SPELLCAST_SUCCEEDED" and not cast.channel and not cast.empowered then
        view.interruptCast=nil
        return
    end
    local now=GetTime()
    local earlyChannel=event=="UNIT_SPELLCAST_CHANNEL_STOP" and cast.channel and cast.finish and now<cast.finish-.15
    if event=="UNIT_SPELLCAST_INTERRUPTED" or event=="UNIT_SPELLCAST_FAILED" or earlyChannel then
        view.interruptCast=nil
        if now-cast.seenAt<=.3 then InterruptVisual(view,cast,now) end
    end
end
function E.Paint(view,o,s,animateOnly)
    local c=s.cast
    RememberPlayerCast(view,o,c,s)
    local group=M.byID and M.byID[o.spec.parent]
    local playSound=not view.preview and o.spec.unit=="player" and (not group or group.castStageSound~=false)
    local old=Ready(o,"empower")
    local total=c.start and c.finish and c.finish-c.start
    local elapsed=total and total>0 and math.max(0,GetTime()-c.start)
    local directions=Enum and Enum.StatusBarTimerDirection
    local channel=c.active and c.channel and c.channelTicks and o.spec.unit=="player"
        and (elapsed or (c.duration and c.duration.EvaluateElapsedPercent and directions and directions.RemainingTime))
    local empowered=c.active and c.empowered and c.empowerStages
    if channel then
        local points=Ready(o,"castPoints")
        if points then points.root:Hide()end
    elseif o.spec.unit=="player"or o.spec.unit=="vehicle"then
        local edge=o.texture
        if not view.preview and o.nativeCast and c.duration and M.RendererInternals.CastRatio(s)==nil then
            edge=o.nativeCast.timer:GetStatusBarTexture()
        end
        RegularPoints(o,c,nil,playSound,edge)
    end
    if not channel and not empowered then
        if old then old.root:Hide();old.bound=nil end
        return false
    end
    local a=Ensure(o)
    local native,channelEnd,timing
    if channel then
        if elapsed and C.interface==16001 and not view.preview then
            timing=ChannelTiming(view,c)
            total=timing.finish-timing.start
            elapsed=math.max(0,GetTime()-timing.start)
            channelEnd=c.finish-timing.start
        end
        LayoutChannel(a,o,c.channelTicks,c.channelFirstTick,elapsed and total)
        if not elapsed and a.driver.SetTimerDuration then native=directions.RemainingTime end
    else
        Layout(a,o,c)
        elapsed=c.start and math.max(0,GetTime()-c.start)
        total=c.empowerTotal
        if not view.preview and c.empowerNative and c.duration and a.driver.SetTimerDuration and directions then
            native=directions.ElapsedTime
        end
    end
    if not elapsed and native==nil then a.root:Hide();a.bound=nil;return false end
    a.root:Show()
    local P=M.RendererInternals
    A.Hide(o.texture)
    P.CachedValue(o,"castShown",o.texture,"SetShown",false)
    if o.nativeCast then o.nativeCast.timer:Hide();o.nativeCast.bound=nil end
    a.spark:ClearAllPoints()
    if native~=nil then
        a.driver:Show()
        if not animateOnly or a.bound~=native then a.driver:SetTimerDuration(c.duration,nil,native)end
        a.bound=native;a.spark:SetPoint("CENTER",a.driver:GetStatusBarTexture(),"RIGHT",0,0)
    else
        a.driver:Hide();a.bound=nil
        local left,span=A.ProgressBounds(o.spec)
        local fraction=M.Clamp(elapsed/total,0,1)
        a.spark:SetPoint("CENTER",o.frame,"LEFT",left+span*(channel and 1-fraction or fraction),0)
    end
    a.halo:ClearAllPoints();a.halo:SetPoint("CENTER",a.spark,"CENTER",0,0)
    a.sparkCore:ClearAllPoints();a.sparkCore:SetPoint("CENTER",a.spark,"CENTER",0,0)
    if channel then
        local ticks=c.channelTicks
        local offset=c.channelFirstTick and 1 or 0
        local intervals=ticks-offset
        -- The client reports the shortened end time in milliseconds. Keep
        -- the original intervals and leave any unreachable ticks empty.
        local last=channelEnd and math.floor((channelEnd+.0005)*intervals/total) or intervals
        local function At(curve,fallback)
            if elapsed or not curve then return fallback end
            local value=Query(c.duration.EvaluateElapsedPercent,c.duration,curve)
            if C.Readable(value) and value==nil then return fallback end
            return value
        end
        for i=1,intervals do
            a.backgrounds[i]:SetAlpha(i<=last and 1 or 0)
            local bright=elapsed and elapsed>=total*i/intervals and 0 or 1
            a.colors[i]:SetAlpha(At(a.stageCurves[i],bright))
        end
        for i=1,ticks do
            local boundary=a.boundaries[i]
            local alpha=0
            if i-offset<=last then
                alpha=elapsed and FlashAt(elapsed-total*(i-offset)/intervals) or 0
                alpha=At(a.flashCurves[i],alpha)
            end
            PlayBoundarySound(boundary,timing or c,alpha,playSound and i>offset and i<ticks)
            boundary.flash:SetAlpha(alpha)
        end
        a.label:Hide()
        return true
    end
    for i,f in ipairs(a.colors)do
        local stage=c.empowerStages[i]or i==6 and c.empowerStages[#c.empowerStages]
        local complete=elapsed and stage and elapsed>=stage.finish and 1 or 0
        f:SetAlpha(Evaluate(c,elapsed,a.stageCurves[i],complete))
    end
    for i,boundary in ipairs(a.boundaries)do
        local stage=c.empowerStages[i];local alpha=0
        if elapsed and stage then
            alpha=FlashAt(elapsed-stage.finish)
        end
        alpha=Evaluate(c,elapsed,a.flashCurves[i],alpha)
        PlayBoundarySound(boundary,c,alpha,playSound)
        boundary.flash:SetAlpha(alpha)
    end
    local stage=0
    if elapsed then for i,v in ipairs(c.empowerStages)do if elapsed>=v.finish then stage=i end end end
    a.label:SetText(Evaluate(c,elapsed,a.stageCurve,stage))
    local name=M.byID and M.byID.waba76314011sub3
    a.label:SetShown(not name or name.enabled~=false)
    return true
end
