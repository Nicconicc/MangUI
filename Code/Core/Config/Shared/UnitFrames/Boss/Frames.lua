local _,M=...
local B={};M.BossConfig=B
local ART="Interface\\AddOns\\MangUI\\Assets\\"
-- Visible alpha bounds of MangBossFrameGlass (2048 x 256), excluding its padding.
B.glassUV={50/2048,1998/2048,113/256,139/256}
-- Inner horizontal channel of MangTargetFrameCastBar (1024 x 128).
-- Exclude the end caps and compensate its half-pixel center displacement.
B.castChannelUV={103/1024,922/1024}
B.castWidths={background=940,glass=799}
B.castFillSpan=.94 -- Keep a 3% inset at each end of the existing frame channel.
-- The title's metal inner edge fits a circle centered at (246.5,126.3).
-- Its measured diameter is 115.2 pixels; inset the content slightly from the rim.
B.avatarMetal={centerX=246.5/512,centerY=126.3/256,diameter=114}
B.avatarGlass={centerX=253.5/512,centerY=220.5/512,outer=289/512}
-- Alpha bounds in the original assets (left, top, right, bottom). Movement
-- bounds must exclude transparent canvas padding, especially the title art.
local visibleUV={
    bossHPBackground={52/2048,114/256,1996/2048,138/256},
    bossHPMetal={25/2048,94/256,2023/2048,162/256},
    bossHPGlass=B.glassUV,
    bossCastBackground={88/1024,47/128,937/1024,82/128},
    bossCastGlass=B.glassUV,
    bossAvatarMetal={182/512,45/256,313/512,251/256},
    bossAvatarBackground={65/256,65/256,192/256,192/256},
    bossAvatarGlass={109/512,76/512,398/512,365/512},
}
local visibleParts={"bossHPBackground","bossHPFill","bossHPMetal","bossHPGlass",
    "bossHPPercent","bossCastBackground","bossCastFill","bossCastGlass","bossCastName",
    "bossAvatarMetal","bossAvatarBackground","bossAvatarGlass","bossPortrait"}
function B.VisibleBounds(geometry,index)
    index=index or M.byID
    local left,bottom,right,top
    for _,id in ipairs(visibleParts) do
        local n,g=index[id],geometry[id]
        local enabled=n~=nil
        local parent=n
        while parent and enabled do
            if parent.enabled==false or (parent.id=="bossAvatar" and index.bossFrames and index.bossFrames.hideAvatar) then enabled=false end
            parent=parent.parent and index[parent.parent]
        end
        if enabled and g then
            local uv=visibleUV[id] or {0,0,1,1}
            local l=g.x+(uv[1]-.5)*g.w*g.s
            local r=g.x+(uv[3]-.5)*g.w*g.s
            local b=g.y+(.5-uv[4])*g.h*g.s
            local t=g.y+(.5-uv[2])*g.h*g.s
            left=left and math.min(left,l) or l;right=right and math.max(right,r) or r
            bottom=bottom and math.min(bottom,b) or b;top=top and math.max(top,t) or t
        end
    end
    local group,icons,g=index.bossDebuffs,index.bossDebuffIcons,geometry.bossDebuffIcons
    if group and group.enabled~=false and icons and g then
        local count,perRow=group.debuffCount,group.debuffPerRow
        local columns,rows=math.min(count,perRow),math.ceil(count/perRow)
        local halfWidth=(columns*(g.w+icons.spacing)-icons.spacing)*g.s/2
        local halfHeight=(rows*(g.h+icons.spacing)-icons.spacing)*g.s/2
        left=math.min(left or g.x,g.x-halfWidth);right=math.max(right or g.x,g.x+halfWidth)
        bottom=math.min(bottom or g.y,g.y-halfHeight);top=math.max(top or g.y,g.y+halfHeight)
    end
    return left,bottom,right,top
end
function B.SyncNodes(design)
    local index={};for _,node in ipairs(design.nodes) do index[node.id]=node end
    if index.bossFrames and index.bossAvatar then index.bossAvatar.enabled=index.bossFrames.hideAvatar~=true end
    local glass,fill=index.bossHPGlass,index.bossHPFill
    if glass and fill then
        local uv=B.glassUV
        fill.width=glass.width*(uv[2]-uv[1]);fill.height=glass.height*(uv[4]-uv[3])
        fill.x=(glass.x or 0)+glass.width*((uv[1]+uv[2])/2-.5)
        fill.y=(glass.y or 0)+glass.height*(.5-(uv[3]+uv[4])/2)
        fill.scale=glass.scale or 1
    end
    -- Internal cast widths are linked on every render, including retained test
    -- views and saved designs whose layout revision has already been recorded.
    local castGroup,castBackground,castGlass=index.bossCast,index.bossCastBackground,index.bossCastGlass
    if castGroup then castGroup.width=B.castWidths.background end
    if castBackground then castBackground.width=B.castWidths.background end
    if castGlass then castGlass.width=B.castWidths.glass end
    local castFill=index.bossCastFill
    if castBackground and castFill then
        local uv=B.castChannelUV
        castFill.width=castBackground.width*(uv[2]-uv[1])*B.castFillSpan
        castFill.x=(castBackground.x or 0)+castBackground.width*((uv[1]+uv[2])/2-.5)
        castFill.scale=castBackground.scale or 1
    end
    local metal,lens,portrait,black=index.bossAvatarMetal,index.bossAvatarGlass,index.bossPortrait,index.bossAvatarBackground
    if metal and lens and portrait and black then
        local rim,shape=B.avatarMetal,B.avatarGlass
        local centerX=(metal.x or 0)+metal.width*(rim.centerX-.5)
        local centerY=(metal.y or 0)+metal.height*(.5-rim.centerY)
        local diameter=math.min(metal.width/512,metal.height/256)*rim.diameter
        -- Fit the glass's visible circle, not its transparent square canvas.
        lens.parent=metal.parent;lens.point="CENTER";lens.anchor="CENTER"
        lens.width=diameter/shape.outer;lens.height=lens.width;lens.scale=metal.scale or 1
        lens.x=centerX-lens.width*(shape.centerX-.5)
        lens.y=centerY-lens.height*(.5-shape.centerY)
        -- A native 3D model has a rectangular viewport; keep it inside the lens.
        local size=M.db and M.db.portrait3D and diameter/math.sqrt(2) or diameter
        portrait.parent=lens.parent;portrait.point="CENTER";portrait.anchor="CENTER"
        portrait.x=centerX;portrait.y=centerY;portrait.width=size;portrait.height=size;portrait.scale=lens.scale or 1
        black.parent=lens.parent;black.point="CENTER";black.anchor="CENTER"
        black.width=diameter*256/127;black.height=black.width;black.scale=lens.scale or 1
        -- Compensate the half-pixel displacement in CenterBlack's own alpha bounds.
        black.x=centerX-black.width*.5/256;black.y=centerY+black.height*.5/256
    end
end
local function Templates()
    local nodes={}
    local function Node(id,label,kind,parent,x,y,w,h,layer,extra)
        local n={id=id,label=label,kind=kind,parent=parent,scope="target",unit="target",
            x=x,y=y,width=w,height=h,scale=1,point="CENTER",anchor="CENTER",alpha=1,
            enabled=true,color={1,1,1,1},binding="static",layer=layer,rules={},conditions={}}
        for key,value in pairs(extra or {}) do n[key]=value end
        nodes[#nodes+1]=n;return n
    end
    -- Rebase the WA's 470.6-y health strip to the module origin. Coupled portrait
    -- and health-fill geometry is fitted to the glass after building the nodes.
    Node("bossFrames","首领框体","group",nil,0,-179.4,1200,200,1000,
        {compound="bossFrames",scale=.8,screenAnchor="TOP",triggerAny="bossTarget",soundEnabled=true,hideAvatar=false,bossLayoutRevision=1,bossCastLayoutRevision=2})
    Node("bossHP","首领生命条","group","bossFrames",0,0,1200,150,1001)
    Node("bossHPBackground","生命条背景","texture","bossHP",0,-.00441894531,1200,150,1002,
        {internal=true,file=ART.."MangBossFrameBG"})
    Node("bossHPFill","生命进度","bar","bossHP",0,1.16745605469,1141.40625,15.234375,1003,
        {internal=true,binding="health",file=ART.."BossHPChannel.tga",alphaFill=true,materialPath=ART.."BossHPFill.tga",
            color={.98823529411765,.058823529411765,0,1},
            conditions={{field="percenthealth",unit="target",op="<=",value=25,
                changes={{field="color",value={1,.46666666666667,.86666666666667,1}}}}}})
    Node("bossHPBorder","生命条描边","border","bossHP",0,0,806,14,1004,
        {internal=true,color={0,0,0,1},borderSize=1,enabled=false})
    Node("bossHPMetal","生命条金属框","texture","bossHP",0,-.00441894531,1200,150,1005,
        {internal=true,file=ART.."MangBossFrameMetal"})
    Node("bossHPGlass","生命条玻璃","texture","bossHP",0,-.00441894531,1200,150,1006,
        {internal=true,file=ART.."MangBossFrameGlass",blend="ADD"})
    Node("bossCast","首领施法条","group","bossFrames",0,-70.6,940,120,1007,{triggerAny="bossCast"})
    local casting={{test="casting",unit="target"}}
    Node("bossCastBackground","施法条背景","texture","bossCast",0,0,940,100,1008,
        {internal=true,file=ART.."MangTargetFrameCastBar",desaturate=true,blend="BLEND",rules=M.Copy(casting),bossEntry="fade"})
    Node("bossCastFill","施法进度","bar","bossCast",.458984375,0,706.707421875,3,1009,
        {internal=true,binding="cast",file=ART.."BossCastFill.tga",color={0,1,.5686274766922,1},
            background={0,0,0,.5},rules=M.Copy(casting),bossEntry="fade"})
    Node("bossCastGlass","施法条玻璃","texture","bossCast",0,0,799,120,1010,
        {internal=true,file=ART.."MangBossFrameGlass",blend="ADD",alpha=.75,rules=M.Copy(casting)})
    Node("bossCastName","施法名称","text","bossCast",0,-30,720,32,1011,
        {internal=true,binding="castName",fontSize=24,outline="OUTLINE",justify="CENTER",
            shadowX=2,shadowY=-2,rules=M.Copy(casting)})
    Node("bossDebuffs","首领Debuff","group","bossFrames",270,48,2,2,1018,
        {internal=true,scaleReference=1,debuffCount=8,debuffPerRow=8,onlyPlayerDebuffs=true})
    Node("bossDebuffIcons","首领Debuff","auras","bossDebuffs",0,0,34,34,1019,
        {internal=true,visibleUnit="target",filter="HARMFUL",count=8,spacing=5,rules={{test="exists",unit="target"}}})
    Node("bossDebuffStacks","首领Debuff","text","bossDebuffIcons",4,-4,64,26,1020,
        {internal=true,owner="bossDebuffIcons",binding="auraStacks",font="Myriad",fontSize=20,
            justify="CENTER",outline="OUTLINE",text="%s"})
    Node("bossAvatar","首领头像框体","group","bossFrames",-483,19.4,205,205,1012,{bossEntry="bounce"})
    Node("bossAvatarBackground","头像背景","texture","bossAvatar",0,0,205,205,1015,
        {internal=true,file=ART.."CenterBlack",color={0,0,0,1},alpha=.9})
    Node("bossPortrait","首领头像","portrait","bossAvatar",-1,8.98,81,81,1014,
        {internal=true,color={1,.99607843137255,.99607843137255,1}})
    Node("bossAvatarGlass","头像玻璃","texture","bossAvatar",0,0,205,205,1016,
        {internal=true,file=ART.."CenterGlassa",blend="ADD",alpha=.5})
    Node("bossAvatarMetal","头像金属框","texture","bossAvatar",6.04821777344,7.71441650391,512,256,1013,
        {internal=true,file=ART.."MangBossFrameTitle"})
    local low={{field="percenthealth",unit="target",op="<",value=20,
        changes={{field="color",value={1,.39,.79,1}}}}}
    Node("bossHPPercent","首领生命百分比","text","bossHPMetal",0,29.40441894531,240,30,1017,
        {binding="healthPercent",font="Myriad",fontSize=20,outline="OUTLINE",justify="CENTER",
            shadowX=3,shadowY=-3,autoWidth=true,conditions=M.Copy(low),bossEntry="fade"})
    return nodes
end
function M:EnsureBossFramesModule(design)
    -- Remove retired labels from saved designs and shared configs.
    for i=#design.nodes,1,-1 do
        if design.nodes[i].id=="bossHPValue" then table.remove(design.nodes,i) end
    end
    local seen={};for _,n in ipairs(design.nodes) do seen[n.id]=n end
    local templates=Templates()
    for _,n in ipairs(templates) do
        if not seen[n.id] then design.nodes[#design.nodes+1]=n;seen[n.id]=n end
    end
    local debuffs=seen.bossDebuffs
    debuffs.scale=M.Clamp(tonumber(debuffs.scale) or 1,.5,2)
    debuffs.x=M.Clamp(tonumber(debuffs.x) or 270,-1000,1000)
    debuffs.y=M.Clamp(tonumber(debuffs.y) or 48,-1000,1000)
    for _,field in ipairs({"debuffCount","debuffPerRow"}) do
        debuffs[field]=M.Clamp(math.floor((tonumber(debuffs[field]) or 8)+.5),1,40)
    end
    debuffs.onlyPlayerDebuffs=debuffs.onlyPlayerDebuffs~=false
    local root=seen.bossFrames
    if root.hideAvatar==nil then root.hideAvatar=false end
    if root.bossLayoutRevision~=1 then
        local layers={bossAvatarMetal=1013,bossPortrait=1014,bossAvatarBackground=1015,bossAvatarGlass=1016}
        for id,layer in pairs(layers) do seen[id].layer=layer end
        local fill=seen.bossHPFill
        fill.file=ART.."BossHPChannel.tga";fill.alphaFill=true;fill.materialPath=ART.."BossHPFill.tga"
        fill.fillInset=nil;fill.fillExtent=nil;fill.startAt=nil
        seen.bossHPBorder.enabled=false
        seen.bossHPGlass.layer=seen.bossHPMetal.layer+1
        for _,template in ipairs(templates) do
            if template.id=="bossHPPercent" then
                local n=seen[template.id]
                n.parent=template.parent;n.x=0;n.y=template.y;n.justify="CENTER"
                n.point="CENTER";n.anchor="CENTER"
            end
        end
        root.bossLayoutRevision=1
    end
    if root.bossCastLayoutRevision~=2 then
        for _,template in ipairs(templates) do
            if template.id=="bossCast" or template.id=="bossCastBackground"
                or template.id=="bossCastFill" or template.id=="bossCastGlass" then
                local n=seen[template.id]
                for _,key in ipairs({"parent","x","y","width","height","scale","point","anchor",
                    "layer","file","blend","desaturate","alpha","color","background"}) do
                    n[key]=M.Copy(template[key])
                end
                n.reverse=nil;n.vertical=nil;n.fillInset=nil;n.fillExtent=nil;n.startAt=nil
            end
        end
        root.bossCastLayoutRevision=2
    end
    B.SyncNodes(design)
end
M.moduleIDs.bossFrames=true
M:EnsureBossFramesModule(M.defaults)
if M.recordedDefaults then M:EnsureBossFramesModule(M.recordedDefaults) end

M.Packages.schema["UnitFrames/Boss/Frames"]={B=B,ART=ART}
