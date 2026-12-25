local _,M=...
local C,B,R=M.Compat,M.MainBarLayout,M.Renderer
local unpack=unpack or table.unpack
local private=M.RendererInternals
local FocusPortraitOnlyHidden=private.FocusPortraitOnlyHidden
local independentKinds=private.independentKinds
local ResetParticle=private.ResetParticle
local Paint=private.Paint

local focusPoints={CENTER={0,0},LEFT={-1,0},RIGHT={1,0},TOP={0,1},BOTTOM={0,-1},TOPLEFT={-1,1},TOPRIGHT={1,1},BOTTOMLEFT={-1,-1},BOTTOMRIGHT={1,-1}}
local menuBodies={bar=true,portrait=true,texture=true,sprite=true,border=true}
function R.UpdateUnitMenuBounds(view)
    if view.preview or InCombatLockdown() or view.menuBoundsGeneration==view.applyGeneration then return end
    local byID=view.byID;local regions,owners={},{}
    local function Add(button,anchorID,roots)
        if not button or not byID[anchorID] then return end
        local region={button=button,anchorID=anchorID};regions[#regions+1]=region
        for _,id in ipairs(roots) do owners[id]=region end
    end
    local function Button(id)return view.nodes[id] and view.nodes[id].frame end
    Add(Button("wab9dab4b3b1"),"mainComposite",{"wa70b7aa5607","waf0a666c0b7"})
    Add(Button("wa24502fe64f"),"mainComposite",{"waf465575a72","wae608adf3d8"})
    local function AddMinimalMenu(button,health,power)
        if not button or not button.manguiVisibility then return end
        local region={button=button,root=true,healthWidthID=health}
        regions[#regions+1]=region
        owners[health],owners[power]=region,region
    end
    AddMinimalMenu(view.minimalPlayerMenu,"minimalHealth","minimalPower")
    AddMinimalMenu(view.minimalTargetMenu,"minimalTargetHealth","minimalTargetPower")
    Add(Button("petHitbox"),"petComposite",{"petComposite"})
    Add(Button("totHitbox"),"totComposite",{"totComposite"})
    Add(view.focusMenu,"focusComposite",{"focusComposite"})
    for i=0,4 do local id="party"..i;Add(Button(id.."Hitbox"),id.."Frame",{id.."Frame"}) end
    local geometry=M:Geometry(byID)
    for _,o in ipairs(view.ordered or {}) do
        local n=o.spec
        if menuBodies[n.kind] and n.enabled~=false and not o.focusPortraitOnlyHidden
            and n.binding~="cast" and n.binding~="castIcon" and not n.castFill then
            local current=n;local region;local enabled=true
            for _=1,100 do
                if not current then break end
                if current.enabled==false then enabled=false;break end
                region=region or owners[current.id]
                current=byID[current.parent]
            end
            local g=enabled and region and geometry[n.id]
            if g then
                -- Full layout dimensions, never the depleted or animated fill.
                local left,right=g.x-g.w*g.s/2,g.x+g.w*g.s/2
                local bottom,top=g.y-g.h*g.s/2,g.y+g.h*g.s/2
                region.left=region.left and math.min(region.left,left) or left
                region.right=region.right and math.max(region.right,right) or right
                region.bottom=region.bottom and math.min(region.bottom,bottom) or bottom
                region.top=region.top and math.max(region.top,top) or top
            end
        end
    end
    for _,region in ipairs(regions) do
        local anchor=region.root and {frame=view.root} or view.nodes[region.anchorID]
        local g=region.root and {x=0,y=0,s=1} or geometry[region.anchorID]
        local health=geometry[region.healthWidthID]
        if health and not region.top then
            region.bottom,region.top=health.y-health.h*health.s/2,health.y+health.h*health.s/2
        end
        if (health or region.left) and anchor and g then
            local button=region.button;local scale=math.max(.001,g.s)
            local centerX=health and health.x or (region.left+region.right)/2
            local x=(centerX-g.x)/scale
            local y=((region.bottom+region.top)/2-g.y)/scale
            local width=health and health.w*health.s/scale or (region.right-region.left)/scale+8
            local height=(region.top-region.bottom)/scale+8
            if button:GetParent()~=anchor.frame then button:SetParent(anchor.frame) end
            button:SetScale(1);button:ClearAllPoints();button:SetPoint("CENTER",anchor.frame,"CENTER",x,y)
            button:SetSize(math.max(1,width),math.max(1,height))
        end
    end
    if view.bossPing and geometry.bossFrames then
        local l,b,r,t=M.BossFrames.VisibleBounds(geometry,byID)
        if l then
            local g=geometry.bossFrames
            local ping=view.bossPing
            ping:ClearAllPoints()
            ping:SetPoint("CENTER",ping:GetParent(),"CENTER",((l+r)/2-g.x)/g.s,((b+t)/2-g.y)/g.s)
            ping:SetSize((r-l)/g.s,(t-b)/g.s)
        end
    end
    local target=view.minimalTargetMenu
    if R.SyncMinimalTargetHover then R.SyncMinimalTargetHover(view,target and target:IsVisible() and C.MouseOver(target)) end
    view.menuBoundsGeneration=view.applyGeneration
end
local function UpdateFocusMenuBounds(view)R.UpdateUnitMenuBounds(view)end
local targetUnits={target=true,targettarget=true}
local gateModules={mainComposite={mainComposite=true},petComposite={petComposite=true},focusComposite={focusComposite=true}}
function R.InvalidateAuras(view,unit,delta)
    view.auraVersions=view.auraVersions or {}
    local versions=view.auraVersions
    if unit then
        versions[unit]=(versions[unit] or 0)+1
        if C.Readable(delta) and delta~=nil and M.RaidBuffMonitor and M.RaidBuffMonitor.ApplyAuraDelta then
            M.RaidBuffMonitor.ApplyAuraDelta(view,unit,delta,versions[unit])
        end
    else
        for _,name in ipairs({"player","target","targettarget","focus","pet","party1","party2","party3","party4"}) do
            versions[name]=(versions[name] or 0)+1
        end
        view.auraRosterVersion=(view.auraRosterVersion or 0)+1
    end
end
function R.RefreshTarget(view,moduleID)
    if view.applying or view.targetRefreshing then return end
    view.nextDecorationRange=nil
    view.distanceRangeDue=nil
    local threat=view.nodes.targetThreatDisplay
    if threat then threat.nextThreatUpdate=nil end
    view.targetRefreshing=true
    view.targetRefreshGeneration=(view.targetRefreshGeneration or 0)+1
    if M.Portraits then M.Portraits.SwitchCenterSource(view) end
    R.InvalidateAuras(view,"target");R.InvalidateAuras(view,"targettarget")
    for _,o in ipairs(view.targetRefreshNodes or view.ordered or {}) do
        local n=o.spec
        if n.unit=="target" or n.unit=="targettarget" or n.unit=="shared" then
            o.displayRatio=nil;o.smoothTarget=nil;o.smoothStart=nil;o.smoothFrom=nil;o.nativeReady=nil
            if n.kind=="portrait" then o.portraitRefresh=true end
        end
    end
    local modules=gateModules[moduleID]
    if R.SyncMinimalTargetReveal(view,true) and M.DisplayModes.Minimal() then
        if modules and not modules.mainComposite then
            modules=M.Copy(modules);modules.mainComposite=true
        else modules=gateModules.mainComposite end
    end
    local ok,err=pcall(R.Update,view,targetUnits,modules)
    view.targetRefreshing=nil
    if not ok then error(err) end
end
local healthState={health=true};local powerState={power=true};local healthPowerState={health=true,power=true}
local appearanceState={}
local function InvalidateState(view,unit,fields)
    view.cache[unit]=nil
    local previous=view.stateFields[unit]
    if previous==false or not fields then view.stateFields[unit]=false
    elseif previous and previous~=fields then view.stateFields[unit]=healthPowerState
    else view.stateFields[unit]=fields end
end
local function Invalidate(view,unit,fields)
    InvalidateState(view,unit,fields)
    if unit=="player" or unit=="vehicle" or unit=="shared" then
        InvalidateState(view,"player",fields);InvalidateState(view,"vehicle",fields);InvalidateState(view,"shared",fields)
        view.cache.playerThirdResource=nil
    end
    if unit=="target" or unit=="shared" then
        InvalidateState(view,"target",fields);InvalidateState(view,"shared",fields)
    end
end
local function UpdateOrder(a,b) return a.updateOrder<b.updateOrder end
local function ProfilePaint(view,o,animateOnly,visibleHint)
    local started=debugprofilestop()
    Paint(view,o,animateOnly,visibleHint)
    M.ModuleProfiler.Record(o.module and o.module.id,o.spec.kind,debugprofilestop()-started,animateOnly and "animate" or "update")
end
local function RuntimePaint(view,o,animateOnly,visibleHint)
    o.runtimeKey=o.runtimeKey or "update:"..o.spec.id
    local group=o.module or o.spec
    local paint=M.ModuleProfiler and M.ModuleProfiler.active and ProfilePaint or Paint
    M:RuntimeCall(view,o.runtimeKey,group.label or group.id,paint,view,o,animateOnly,visibleHint)
end
local emptyUpdates={}
local function QueueBucket(list,bucket,generation)
    if not bucket then return 0 end
    for _,o in ipairs(bucket) do
        if o.updateGeneration~=generation then o.updateGeneration=generation;list[#list+1]=o end
    end
    return 1
end
local function Update(view,units,modules,fields,objects)
    -- Unit events can reach the editor preview before its first Apply.
    if not view.design then return end
    view.nativeThirdSelectionGeneration=(view.nativeThirdSelectionGeneration or 0)+1
    for unit in pairs(view.stateFields) do view.stateFields[unit]=nil end
    local list=view.ordered;local focus=not units and not modules and not objects
    local firstUnit=units and next(units)
    local targetHealthOnly=fields and firstUnit=="target" and not next(units,firstUnit)
        and fields.health.target and not fields.power.target and not fields.all.target
        and not (fields.aura and fields.aura.target) and not (fields.portrait and fields.portrait.target)
        and (not modules or not next(modules)) and not objects
    if not targetHealthOnly then M:RuntimeCall(view,"decorationRange","装饰范围刷新",R.UpdateDecorationRange,view) end
    if objects then
        list=objects
        for _,o in ipairs(objects) do for unit in pairs(o.unitDeps or emptyUpdates) do Invalidate(view,unit) end end
    elseif units or modules then
        list=view.updateQueue
        for i=#list,1,-1 do list[i]=nil end
        view.updateGeneration=(view.updateGeneration or 0)+1
        local generation=view.updateGeneration;local buckets=0
        for unit in pairs(units or emptyUpdates) do
            local key=unit=="vehicle" and "player" or unit
            local aura=fields and fields.aura and fields.aura[key]
            local portrait=fields and fields.portrait and fields.portrait[key]
            local mask
            if fields and not fields.all[key] then
                if fields.health[key] and fields.power[key] then mask=healthPowerState
                elseif fields.health[key] then mask=healthState
                elseif fields.power[key] then mask=powerState
                elseif aura or portrait then mask=appearanceState end
            end
            Invalidate(view,key,mask)
            if not fields or fields.all[key] or not (fields.health[key] or fields.power[key] or aura or portrait) then
                buckets=buckets+QueueBucket(list,view.unitBuckets[key],generation)
            else
                if fields.health[key] then buckets=buckets+QueueBucket(list,view.fieldBuckets.health[key],generation) end
                if fields.power[key] then buckets=buckets+QueueBucket(list,view.fieldBuckets.power[key],generation) end
                if aura then buckets=buckets+QueueBucket(list,view.fieldBuckets.aura[key],generation) end
                if portrait then buckets=buckets+QueueBucket(list,view.fieldBuckets.portrait[key],generation) end
            end
        end
        for id in pairs(modules or emptyUpdates) do
            for unit in pairs(view.moduleUnits[id] or emptyUpdates) do Invalidate(view,unit) end
            buckets=buckets+QueueBucket(list,view.moduleBuckets[id],generation)
        end
        if buckets>1 then table.sort(list,UpdateOrder) end
    else for unit in pairs(view.cache) do view.cache[unit]=nil end end
    view.lastUpdateCount=#list
    private.SampleMinimalTargetHealth(view)
    local paint=view.preview and Paint or RuntimePaint
    for _,o in ipairs(list) do
        paint(view,o,false)
        if not targetHealthOnly and o.module and o.module.id=="focusComposite" then focus=true end
    end
    if not view.preview and R.UpdateTargetHealthSound and (focus or (units and units.target) or view.cache.target) then
        R.UpdateTargetHealthSound(view)
    end
    if targetHealthOnly then return end
    if not view.preview and focus then M:RuntimeCall(view,"menuBounds","点击区域刷新",UpdateFocusMenuBounds,view)end
    M:RuntimeCall(view,"entryAnimations","入场动画",R.UpdateEntryAnimations,view)
    if M.ThirdResource and M.ThirdResource.Native then M:RuntimeCall(view,"thirdResourceNative","玩家第三资源条",M.ThirdResource.Native.Animate,view)end
    if M.BossFrames then M:RuntimeCall(view,"bossAnimation","首领框体",M.BossFrames.Animate,view)end
    if M.PartyFrames then M:RuntimeCall(view,"partyHighlight","队伍框体",M.PartyFrames.RefreshHighlight,view)end
    if M.ModuleGuides then M:RuntimeCall(view,"guides:update","辅助线",M.ModuleGuides.Refresh,view,true)end
end
function R.Update(...)
    local ok,err=C.RunWithAuraSnapshots(Update,...)
    if not ok then error(err) end
end
local pollDeadlines={
    targetdistance="nextDistanceUpdate",targetthreat="nextThreatUpdate",
    raidvulnerability="nextScan",commonitems="nextScan",
}
local function NeedsAnimation(view,o)
    if view.preview then return true end
    local n=o.spec
    if view.raidEncounter and (n.kind=="sprite" or n.spinPeriod) then return false end
    local now=view.animationNow or GetTime()
    local deadline=pollDeadlines[n.kind]
    -- Raid Buff connectors are hidden in encounters. After that first paint,
    -- there is no animation work between scans unless an aura event wakes it.
    if n.kind=="raidbuffs" and view.raidEncounter and o.raidBuffPaintedInEncounter then deadline="nextScan" end
    if deadline and o[deadline] and now<o[deadline] then return false end
    if n.kind=="targetdistancenumber" and o.nextNumberUpdate and now<o.nextNumberUpdate then
        return o.numberEstimated and o.numberValue~=o.numberGoal and now>=(o.numberNextStep or 0)
    end
    if n.centerLogo then return o.logoAnimating~=false end
    if o.bar and (n.binding=="health" or n.binding=="power") then return o.minimalLowFlash or o.minimalLowFlashRestricted or o.healthChangeActive or o.smoothStart~=nil or o.animatedEdge or o.fillEdgeMoving or B.Moving(view,n) end
    if n.kind=="spark" and n.followDisplay then
        local owner=view.nodes[n.owner]
        if owner then
            return owner.spec.binding=="cast" or owner.fillEdgeMoving or B.Moving(view,owner.spec)
                or owner.barSmoothing and (owner.animatedEdge or owner.displayRatio~=o.sparkRatio or owner.fillStart~=o.sparkStart)
        end
    end
    if n.kind=="resources" and o.resourceAnimating==false then return false end
    return true
end
local function AnimateObject(view,o)
    local n=o.spec
    local paint=not view.preview and M.ModuleProfiler and M.ModuleProfiler.active and ProfilePaint or Paint
    if independentKinds[n.kind]or n.attackKind or n.centerLogo or (n.kind=="spark"and n.edgeOnly)then paint(view,o,true)
    elseif o.frame:IsVisible()then paint(view,o,true,true)
    elseif n.particleFlow then ResetParticle(o)end
end
local function AnimationCategory(n,group)
    if n.kind=="skillmonitor" then
        if group.id=="receivedBuffs" then return "获取队友 Buff" end
        return group.id=="playerSkillMonitor2" and "技能监控 2" or "技能监控 1"
    end
    if n.kind=="raidbuffs" then return "Buff 缺失监控" end
    if n.kind=="receivedbuffs" then return "获取队友 Buff" end
    if n.kind=="raidvulnerability" then return "团队易伤监控" end
    if n.binding=="cast" or n.binding=="castTime" then return "施法条" end
    if group.id=="mainComposite" and n.kind=="bar" and n.binding=="health" then return "主血条" end
    return group.label or group.id or n.kind
end
function R.Animate(view)
    if view.applying or not view.root:IsVisible() then return end
    local animated = view.raidEncounter and view.raidAnimated or view.animated
    if not animated then return end
    M:RuntimeCall(view,"decorationRange","装饰范围刷新",R.UpdateDecorationRange,view)
    if not view.preview then view.animationNow=GetTime();view.animationCasting=nil end
    local sample=M.ModuleProfiler and M.ModuleProfiler.targetSampling
    local details=not view.preview and sample and sample.animationDetails
    local count=0
    for _,o in ipairs(animated) do
        local n=o.spec
        local active=(view.preview and not (view.hidden and view.hidden[n.id])) or not view.preview and
            (independentKinds[n.kind] or n.attackKind or n.centerLogo
            or (n.kind=="spark" and n.edgeOnly) or o.frame:IsVisible())
        if active and NeedsAnimation(view,o) then
            if view.preview then AnimateObject(view,o)
            else
                count=count+1
                o.animateRuntimeKey=o.animateRuntimeKey or "animate:"..o.spec.id
                local group=o.module or o.spec
                local started=details and debugprofilestop()
                M:RuntimeCall(view,o.animateRuntimeKey,group.label or group.id,AnimateObject,view,o)
                if started then
                    local elapsed=math.max(0,debugprofilestop()-started)
                    local label=AnimationCategory(n,group)
                    local row=details[label]
                    if not row then row={calls=0,ms=0,peak=0};details[label]=row end
                    row.calls=row.calls+1;row.ms=row.ms+elapsed;row.peak=math.max(row.peak,elapsed)
                end
            end
        elseif not active and n.particleFlow and o.started then ResetParticle(o) end
    end
    if sample and sample.macro and not view.preview then
        sample.animationObjects=(sample.animationObjects or 0)+count
        sample.animationFrames=(sample.animationFrames or 0)+1
    end
    if M.ModuleGuides then M:RuntimeCall(view,"guides:animate","辅助线",M.ModuleGuides.Refresh,view)end
    M:RuntimeCall(view,"entryAnimations","入场动画",R.UpdateEntryAnimations,view,true)
    if M.ThirdResource and M.ThirdResource.Native then M:RuntimeCall(view,"thirdResourceNative","玩家第三资源条",M.ThirdResource.Native.Animate,view)end
    if M.BossFrames and view.bossAnimating then M:RuntimeCall(view,"bossAnimation","首领框体",M.BossFrames.Animate,view)end
    if M.MainSweep and not view.raidEncounter then
        local profile=not view.preview and M.ModuleProfiler
        local started=profile and profile.active and debugprofilestop()
        M:RuntimeCall(view,"mainSweep","主框体扫光",M.MainSweep.Animate,view)
        if started then profile.Record("mainComposite","shine",debugprofilestop()-started,"animate") end
    end
end

M.RendererInternals.focusPoints=focusPoints
M.RendererInternals.UpdateFocusMenuBounds=UpdateFocusMenuBounds
M.RendererInternals.targetUnits=targetUnits
M.RendererInternals.gateModules=gateModules
M.RendererInternals.healthState=healthState
M.RendererInternals.InvalidateState=InvalidateState
M.RendererInternals.Invalidate=Invalidate
M.RendererInternals.UpdateOrder=UpdateOrder
M.RendererInternals.ProfilePaint=ProfilePaint
M.RendererInternals.emptyUpdates=emptyUpdates
M.RendererInternals.QueueBucket=QueueBucket
M.RendererInternals.NeedsAnimation=NeedsAnimation
