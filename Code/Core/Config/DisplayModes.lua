local _,M=...
local D={}
M.DisplayModes=D
local art="Interface\\AddOns\\MangUI\\Assets\\Player\\Minimal\\"

local healthStart={43/255,94/255,81/255,1}
local healthEnd={139/255,174/255,115/255,1}
local targetBuffScale=1.2
D.defaultBackgroundColor={.10,.12,.16,.9}
function D.UsesPowerColor(n)
    return n.id=="minimalPower" or n.id=="minimalPowerValue" or n.id=="minimalPowerPercent"
        or n.id=="minimalTargetPower"
        or n.id=="minimalThirdResourceFill"
end

function D.StandardPowerBars()
    local profile=M.db
    if D.Minimal() then profile=profile.inactiveDesign end
    local design=profile and profile.design or M.recordedDefaults or M.defaults
    local primary,third
    for _,node in ipairs(design.nodes) do
        if node.id=="wa58141a60dd" then primary=node
        elseif node.id=="playerThirdResourceFill" then third=node end
        if primary and third then break end
    end
    return primary,third
end

function D.IsValueText(n)
    return n and n.modeMinimal and n.kind=="text"
end

function D.CanHideHealthText(n)
    return n and (n.id=="playerHealthPercent" or (D.IsValueText(n)
        and (n.binding=="healthText" or n.binding=="healthPercent")))
end

function D.IsBar(node)
    return node and node.modeMinimal and node.kind=="bar"
end

function D.IsHealthBar(node)
    return D.IsBar(node) and node.binding=="health"
end

function D.IsTargetHealthBar(node)
    return node and (node.id=="wa385c615b2a" or node.id=="minimalTargetHealth")
end

function D.TargetBarReference(id)
    if id=="minimalTargetHealth" then return "minimalHealth" end
    if id=="minimalTargetPower" then return "minimalPower" end
end

function D.IsTargetBuffGroup(node)
    return node and (node.id=="wa88e7259b1c" or node.id=="minimalTargetBuffs")
end

function D.Minimal()
    return M.db and M.db.displayMode=="minimal"
end

function D.RemoveRetiredNodes(nodes)
    for i=#nodes,1,-1 do
        local id=nodes[i].id
        if id=="minimalTargetPowerValue" or id=="minimalTargetPowerPercent" then table.remove(nodes,i) end
    end
end

local function Add(nodes,id,kind,binding,label,x,y,width,height,layer,extra)
    local node={id=id,kind=kind,binding=binding,label=label,x=x,y=y,width=width,height=height,
        parent="root",treeParent="mainComposite",scope="player",unit="player",
        anchor="CENTER",point="CENTER",scale=1,scaleReference=1,layer=layer,
        enabled=true,modeMinimal=true,color={1,1,1,1},rules={},conditions={}}
    for key,value in pairs(extra) do node[key]=value end
    nodes[#nodes+1]=node
end

function D.Ensure(design)
    D.RemoveRetiredNodes(design.nodes)
    local main
    local present={}
    for _,node in ipairs(design.nodes) do present[node.id]=node;if node.id=="mainComposite" then main=node end end
    if not main then return end
    local generated={}
    local function Bar(id,binding,label,width,y)
        local x=-150+width/2
        Add(generated,id.."Frame","texture","static",label,x,y,width,24,19,
            {file=art..id.."Frame.tga",internal=true,parent=id,x=0,y=0})
        Add(generated,id,"bar",binding,label,x,y,width,24,20,
            {file=art..id..".tga",alphaFill=true,smooth=true,smoothDuration=.2})
        Add(generated,id.."Value","text",binding.."Text",label.."数值",x,y,width-20,16,21,
            {text="%p",fontSize=13,justify="LEFT",outline="OUTLINE"})
        Add(generated,id.."Percent","text",binding.."Percent",label.."百分比",x,y,width-20,16,22,
            {text="%c%",fontSize=13,justify="RIGHT",outline="OUTLINE"})
    end
    Bar("minimalHealth","health","生命条",300,-185)
    Bar("minimalPower","power","能量条",200,-205)
    local function TargetBar(id,binding,label,asset,width)
        local extra={unit="target",scope="target",visibleUnit="target",point="LEFT",file=art..asset..".tga",
            alphaFill=true,smooth=true,smoothDuration=.2}
        Add(generated,id,"bar",binding,label,0,0,width,18,20,extra)
        Add(generated,id.."Frame","texture","static",label,0,0,width,18,19,
            {unit="target",scope="target",parent=id,internal=true,file=art..asset.."Frame.tga"})
    end
    TargetBar("minimalTargetHealth","health","目标生命条","minimalHealth",80)
    TargetBar("minimalTargetPower","power","目标能量条","minimalPower",60)
    Add(generated,"minimalTargetHealthValue","text","healthText","目标生命值",26,5,80,16,21,
        {unit="target",scope="target",parent="minimalTargetHealth",point="BOTTOMLEFT",anchor="TOPLEFT",
            text="%p",justify="LEFT",outline="OUTLINE"})
    Add(generated,"minimalTargetHealthPercent","text","healthPercent","目标生命值百分比",-2,1,80,16,22,
        {unit="target",scope="target",parent="minimalTargetHealth",point="BOTTOMRIGHT",anchor="TOPRIGHT",
            text="%c%",justify="RIGHT",outline="OUTLINE"})
    Add(generated,"minimalTargetBuffs","group","static","目标Buff",10,34,2,2,193,
        {unit="target",scope="target",point="LEFT",scale=targetBuffScale,scaleReference=targetBuffScale,
            buffCount=24,buffPerRow=12,hideUntimedBuffs=true})
    Add(generated,"minimalTargetBuffIcons","auras","static","目标Buff",0,0,26,26,195,
        {unit="target",scope="target",parent="minimalTargetBuffs",internal=true,
            visibleUnit="target",filter="HELPFUL",count=24,spacing=4,hideCooldownNumbers=true})
    Add(generated,"minimalTargetBuffStacks","text","auraStacks","目标Buff",0,0,64,21,197,
        {unit="target",scope="target",parent="minimalTargetBuffIcons",owner="minimalTargetBuffIcons",
            internal=true,point="BOTTOM",anchor="BOTTOMRIGHT",text="%s",font="Myriad",
            fontSize=14,justify="CENTER",outline="OUTLINE"})
    local third="minimalThirdResource"
    local thirdLabel="玩家第三资源条"
    Add(generated,third,"group","static",thirdLabel,-50,-229,2,2,18,{internal=true})
    Add(generated,third.."Fill","bar","power",thirdLabel,0,0,200,24,20,
        {parent=third,file=art.."minimalPower.tga",alphaFill=true,powerColor=true,
            smooth=true,smoothDuration=.2,thirdResource=true})
    Add(generated,third.."FillFrame","texture","static",thirdLabel,0,0,200,24,19,
        {parent=third.."Fill",file=art.."minimalPowerFrame.tga",internal=true,thirdResource=true})
    Add(generated,third.."Value","text","thirdResourceValue",thirdLabel,8,0,80,22,22,
        {parent=third.."Fill",point="LEFT",anchor="RIGHT",font="Myriad",fontSize=13,
            outline="OUTLINE",justify="LEFT",thirdResource=true,thirdResourceValue=true})
    for _,node in ipairs(generated) do
        if not present[node.id] then
            if node.parent=="root" then node.mainScaleFactor=(main.scale or .6)/.6 end
            local reference=D.TargetBarReference(node.id)
            if reference then
                D.ApplyDefault(node)
                node.mainScaleFactor=present[reference].mainScaleFactor or node.mainScaleFactor
            elseif D.TargetBarReference(node.parent) and node.kind=="text" then
                D.ApplyDefault(node)
            end
            design.nodes[#design.nodes+1]=node
            present[node.id]=node
        end
    end
    local buffs=present.minimalTargetBuffs
    buffs.scaleReference=targetBuffScale
    buffs.scale=M.Clamp(buffs.scale or targetBuffScale,targetBuffScale*.5,targetBuffScale*1.5)
    local targetHealth,targetValue=present.minimalTargetHealth,present.minimalTargetHealthValue
    targetValue.autoWidth=true
    if targetHealth.healthThresholdEnabled==nil then targetHealth.healthThresholdEnabled=true end
    targetHealth.healthThreshold=M.Clamp(math.floor(tonumber(targetHealth.healthThreshold) or 25),1,100)
    targetHealth.healthThresholdColor=targetHealth.healthThresholdColor or {1,.55686277,.96078438,1}
    if targetHealth.healthThresholdSound==nil then targetHealth.healthThresholdSound=true end
    local standard=present.wa385c615b2a
    if standard and standard.healthThresholdSound==nil then standard.healthThresholdSound=true end
    if main.minimalTargetHidden==nil then
        main.minimalTargetHidden=targetHealth.enabled==false
        if main.minimalTargetHidden then targetHealth.enabled=true end
        main.minimalTargetHoverOnly=targetHealth.minimalTargetHoverOnly==true
        if targetHealth.minimalTargetHoverOnly==nil and targetValue.x==2 and targetValue.y==1 then
            targetValue.x,targetValue.y=26,5
        end
    end
    targetHealth.minimalTargetHoverOnly=nil
    local health,power=present.minimalHealth,present.minimalPower
    if health.healthGradient==nil then health.healthGradient=true end
    health.healthColor=health.healthColor or M.Copy(healthStart)
    health.healthGradientEnd=health.healthGradientEnd or M.Copy(healthEnd)
    power.healthGradient,power.healthColor,power.healthGradientEnd=nil,nil,nil
end

function D.Visible(node,index,minimal)
    if minimal==nil then minimal=D.Minimal() end
    if node.modeMinimal then return minimal end
    if not minimal or M:ModuleID(node,index)~="mainComposite" then return true end
    return node.id=="mainComposite" or node.id=="playerResources" or node.parent=="playerResources"
end

local projections=setmetatable({},{__mode="k"})
function D.RenderDesign(design)
    if design.modeProjection then return design end
    local index={}
    for _,node in ipairs(design.nodes) do index[node.id]=node end
    local projection=projections[design] or {nodes={},modeProjection=true}
    local count=0
    for _,node in ipairs(design.nodes) do
        if D.Visible(node,index) or (node.kind=="group" and not node.modeMinimal) then
            count=count+1;projection.nodes[count]=node
        end
    end
    for i=#projection.nodes,count+1,-1 do projection.nodes[i]=nil end
    projections[design]=projection
    return projection
end

-- The mode picker renders a copy of each profile, without applying it.
function D.MainPreviewDesign(mode)
    local minimal=mode=="minimal"
    local profile=(minimal==D.Minimal()) and M.db or D.InactiveProfile(M.db)
    if not profile or not profile.design then return end
    local index,include={},{}
    for _,n in ipairs(profile.design.nodes) do index[n.id]=n end
    for _,n in ipairs(profile.design.nodes) do
        if n.kind~="hitbox" and M:ModuleID(n,index)=="mainComposite"
            and (n.kind=="group" or D.Visible(n,index,minimal)) then
            local parent=n
            while parent and not include[parent.id] do
                include[parent.id]=true;parent=index[parent.parent]
            end
        end
    end
    local design={nodes={},modeProjection=true}
    for _,n in ipairs(profile.design.nodes) do
        if include[n.id] then design.nodes[#design.nodes+1]=M.Copy(n) end
    end
    return design
end

local profileFields={
    "design","moduleDefaults","otherMonitorEquipmentOverrides","otherMonitorEquipmentEntries","otherMonitorEquipmentTimers",
    "playerSkillMonitorsByCharacter","playerSkillMonitorCharacter","playerSkillMonitorsByClass","playerSkillMonitorClass",
    "playerSkillMonitor2ByCharacter","playerSkillMonitor2Character","playerSkillMonitor2ByClass","playerSkillMonitor2Class",
    "playerOtherMonitorsByCharacter","playerOtherMonitorCharacter","playerOtherMonitorsByClass","playerOtherMonitorClass",
    "commonItemsShared","commonItemsByClass","commonItemsClass","commonItemsUnified",
    "receivedBuffsShared","receivedBuffsByClass","receivedBuffsClass",
    "raidBuffsShared","raidBuffsByClass","raidBuffsClass","raidBuffsUnified",
    "raidVulnerabilityShared","raidVulnerabilityByClass","raidVulnerabilityClass","raidVulnerabilityUnified",
}
function D.Other(mode)
    return mode=="minimal" and "standard" or "minimal"
end

function D.Profile(source)
    local result={}
    for _,key in ipairs(profileFields) do result[key]=source[key] end
    return result
end

local function HasMovePosition(node)
    return M.moduleIDs[node.id] or node.id=="targetDistanceNumber"
end

local function SharedDesign(active,inactive)
    local activeByID,inactiveByID={},{}
    for _,node in ipairs(active.nodes)do activeByID[node.id]=node end
    for _,node in ipairs(inactive.nodes)do inactiveByID[node.id]=node end
    local result=M.Copy(active)
    result.nodes={}
    for _,node in ipairs(active.nodes)do
        local saved=inactiveByID[node.id]
        local module=M:ModuleID(node,activeByID)
        local separate=module=="mainComposite"
        local copy=M.Copy(separate and saved or node)
        if saved and not separate and HasMovePosition(node) then
            -- Preserve positions written by unlock movement, including the
            -- distance label offset changed by its reset button.
            copy.x,copy.y=saved.x,saved.y
            copy.moveX,copy.moveY=saved.moveX,saved.moveY
        end
        result.nodes[#result.nodes+1]=copy
    end
    for _,node in ipairs(inactive.nodes)do
        if not activeByID[node.id] and M:ModuleID(node,inactiveByID)=="mainComposite" then
            result.nodes[#result.nodes+1]=M.Copy(node)
        end
    end
    return result
end

function D.InactiveProfile(db)
    D.InitProfiles(db)
    local incoming=D.Profile(db)
    local saved=db.inactiveDesign
    incoming.design=SharedDesign(db.design,saved.design)
    incoming.moduleDefaults=SharedDesign(db.moduleDefaults,saved.moduleDefaults or db.moduleDefaults)
    D.Ensure(incoming.design)
    D.Ensure(incoming.moduleDefaults)
    return incoming
end

local function LayoutOnly(design)
    local index,layout={}, {nodes={}}
    for _,node in ipairs(design.nodes)do index[node.id]=node end
    for _,node in ipairs(design.nodes)do
        if M:ModuleID(node,index)=="mainComposite" then
            layout.nodes[#layout.nodes+1]=M.Copy(node)
        elseif HasMovePosition(node) or node.id=="playerOtherMonitor" then
            -- The retired monitor's position is used for Monitor 2 in older saves.
            local id=node.id=="playerOtherMonitor" and "playerSkillMonitor2" or node.id
            if id==node.id or not index[id] then
                layout.nodes[#layout.nodes+1]={id=id,x=node.x,y=node.y,moveX=node.moveX,moveY=node.moveY}
            end
        end
    end
    return layout
end

function D.SaveInactiveLayout(db,profile)
    db.inactiveDesign={design=LayoutOnly(profile.design),
        moduleDefaults=LayoutOnly(profile.moduleDefaults or profile.design)}
end

function D.RecoverSkillAppearance(db,recovered)
    local inactive=db.inactiveDesign
    if not next(recovered or {}) or not inactive or not inactive.design then return end
    local alternate,index={},{}
    for _,node in ipairs(inactive.design.nodes)do alternate[node.id]=node end
    for _,node in ipairs(db.design.nodes)do index[node.id]=node end
    for i,node in ipairs(db.design.nodes)do
        local id=M:ModuleID(node,index)
        local saved=alternate[node.id]
        if recovered[id] and saved and saved.kind==node.kind then
            local copy=M.Copy(saved)
            if node.id==id then copy.x,copy.y,copy.moveX,copy.moveY=node.x,node.y,node.moveX,node.moveY end
            db.design.nodes[i]=copy
        end
    end
end

-- Preset from the Forever minimal layout. Other modules only supply layout values.
local monitorScale=0.66000004053116
local fontPath="Interface\\AddOns\\MangUI\\Assets\\Fonts\\Myriad.ttf"
local minimalDefaults={
    mainComposite={moveX=-38.280000829697,moveY=-133.51999673843,shakeEnabled=true,
        minimalTargetHidden=false,minimalTargetHoverOnly=false},
    playerResources={x=73,y=55,mainScaleFactor=1,hideWithoutTarget=false},
    minimalTargetBuffs={x=10,y=34,scale=targetBuffScale,scaleReference=targetBuffScale,
        enabled=true,buffCount=24,buffPerRow=12,hideUntimedBuffs=true},
    minimalHealth={x=29,y=-114,width=240,height=18,scale=2.2000000476837,mainScaleFactor=1,
        materialName="Solid",materialPath="Interface\\Buttons\\WHITE8X8",cropX=0,cropY=0,locked=false,reverse=false,
        healthGradient=true,healthColor={0.8235294222831726,1,0.2784313857555389,1},
        healthGradientEnd={0.30196079611778,0.68235296010971,0.33333334326744,1},
        barBackgroundColor={0.098039217293262,0.10588235408068,0.16078431904316,0.81249928474426}},
    minimalPower={x=-4,y=-147,width=180,height=18,scale=1.8999999761581,mainScaleFactor=1,
        materialName="Wglass",materialPath="Interface\\AddOns\\MangUI\\Assets\\Library\\PartyFrames\\Wglass.tga",
        barBackgroundColor={0.10196078568697,0.12156862765551,0.16078431904316,0.8072909116745}},
    minimalHealthValue={x=-45,y=-220,fontName="Myriad",fontPath=fontPath,fontSize=20,mainScaleFactor=1},
    minimalHealthPercent={x=-348,y=-248,fontName="Myriad",fontPath=fontPath,fontSize=20,mainScaleFactor=1,enabled=true},
    minimalPowerValue={x=-236,y=-285,fontName="Myriad",fontPath=fontPath,fontSize=23.333333333333,mainScaleFactor=1},
    minimalPowerPercent={x=-290,y=-280,fontName="Myriad",fontPath=fontPath,fontSize=20,mainScaleFactor=1},
    minimalTargetHealth={height=16,healthColor={0.8392156958580017,1,0.3294117748737335,1},
        healthThresholdEnabled=true,healthThreshold=25,healthThresholdColor={1,.55686277,.96078438,1},
        healthThresholdSound=true},
    minimalTargetPower={x=12,y=2},
    minimalTargetHealthValue={x=56,y=6},
    minimalTargetHealthPercent={x=85,y=-27},
    wa8d650f8d3a={x=0,y=-820.83333333333},
    petComposite={x=-1098.3428571429,y=-1547.6071428571},
    totComposite={x=1015.2952380952,y=-1538.0571428571},
    focusComposite={x=-1717.3904761905,y=-1540.8571428571},
    partyFrames={x=359.99999441206,y=-382.4999916181},
    playerSkillMonitor={x=-34.242428894761,y=-671.51511150506,scale=monitorScale},
    playerSkillMonitor2={x=-114.36362798943,y=-671.51511150506,scale=monitorScale},
    cooldownMonitor={x=0,y=-833.33328215763,scale=monitorScale},
    receivedBuffs={x=134.30299773667,y=-504.84845507353,scale=monitorScale},
    raidVulnerability={x=-271.69694085248,y=-504.84845507353,scale=monitorScale},
    raidBuffs={x=484.84845507353,y=-929.54539592601,scale=monitorScale},
    commonItems={x=0,y=-929.09085326287,scale=monitorScale},
    targetDistance={x=-230,y=-165},
    targetDistanceNumber={x=0,y=-55},
    bossTimeline={x=480,y=60},
    targetThreat={x=-500,y=-366.66666666667},
    chatButtons={x=400,y=35},
    combatNotices={x=-383.33333333333,y=-233.33333333333},
}

function D.ApplyDefault(node)
    local reference=D.TargetBarReference(node.id)
    local textReference=D.TargetBarReference(node.parent)
    if reference then
        local preset=minimalDefaults[reference]
        node.x,node.y=0,0
        node.width,node.height=node.id=="minimalTargetHealth" and 80 or 60,preset.height
        node.scale,node.mainScaleFactor=preset.scale,preset.mainScaleFactor
        node.enabled=true
        for _,key in ipairs({"materialName","materialPath","barBackgroundColor","healthGradient","healthColor","healthGradientEnd"}) do
            node[key]=M.Copy(preset[key])
        end
    elseif textReference and node.kind=="text" then
        local percent=node.binding=="healthPercent" or node.binding=="powerPercent"
        local preset=minimalDefaults[textReference..(percent and "Percent" or "Value")]
        node.x,node.y=percent and -2 or 26,percent and 1 or 5
        node.fontName,node.fontPath,node.fontSize=preset.fontName,preset.fontPath,preset.fontSize
        node.scale=1/minimalDefaults[textReference].scale
        node.enabled=true
    end
    local preset=minimalDefaults[node.id]
    if preset then
        for key,value in pairs(preset) do node[key]=M.Copy(value) end
    end
    return node
end

function D.ApplyDefaults(design)
    D.Ensure(design)
    for _,node in ipairs(design.nodes) do D.ApplyDefault(node) end
end

function D.ApplyStartingLayout(node)
    if node.id=="mainComposite" then node.moveX,node.moveY=0,0
    elseif node.id=="playerResources" then node.x,node.y=0,-135 end
end

function D.InitProfiles(db)
    local other=D.Other(db.displayMode)
    local inactive=db.inactiveDesign
    if type(inactive)=="table" and type(inactive.design)=="table" and type(inactive.design.nodes)=="table" then
        D.Ensure(inactive.design)
        if inactive.moduleDefaults then D.Ensure(inactive.moduleDefaults) end
        return
    end
    inactive=M.Copy(D.Profile(db))
    local layouts=db.modeLayouts
    local layout=type(layouts)=="table" and layouts[other]
    for _,node in ipairs(inactive.design.nodes) do
        local saved=type(layout)=="table" and layout[node.id]
        if type(saved)=="table" then
            node.x,node.y,node.moveX,node.moveY=saved.x,saved.y,saved.moveX,saved.moveY
            node.mainScaleFactor=saved.mainScaleFactor or node.mainScaleFactor
            if node.id=="mainComposite" then node.scale=saved.scale or node.scale end
        elseif other=="minimal" then
            D.ApplyStartingLayout(node)
        end
    end
    db.inactiveDesign=inactive
    db.modeLayouts=nil
end

function D.CharacterProfile(root)
    if not root.sharedDesign then
        local prior=root.designModes and root.designModes[D.Minimal() and "minimal" or "standard"]
        root.sharedDesign={monitors=M.Copy(prior and prior.monitors or root.monitors or {}),
            attackVoiceID=prior and prior.attackVoiceID}
        if not prior then root.sharedDesign.attackVoiceID=root.attackVoiceID end
    end
    return root.sharedDesign
end

function D.FlushEditors()
    local panel=M.editor and M.editor.skillMonitorPanel
    if panel and panel.edit then panel.edit:ClearFocus() end
    if M.editor then M.editor.skillEntry=nil end
    for _,monitor in ipairs({M.PlayerOtherMonitor,M.CommonItems,M.ReceivedBuffs,M.RaidBuffMonitor,M.RaidVulnerability}) do
        if monitor.FlushEditor then monitor.FlushEditor() end
    end
end

function D.Switch(mode)
    if not M:CanEdit() or M.moveMode or (mode~="standard" and mode~="minimal") then return end
    if (D.Minimal() and "minimal" or "standard")==mode then return end
    D.FlushEditors()
    M:SaveDesignMonitors()
    if M.EditorUndo then M.EditorUndo.Clear() end
    local db=M.db
    local incoming=D.InactiveProfile(db)
    D.SaveInactiveLayout(db,db)
    db.design,db.moduleDefaults=incoming.design,incoming.moduleDefaults
    db.displayMode=mode
    M.PlayerSkillMonitor.profileBindings={}
    M:BindDesignMonitors()
    M.selection="mainComposite";M.multi={mainComposite=true}
    M:Commit()
end
