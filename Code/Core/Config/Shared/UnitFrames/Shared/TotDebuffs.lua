local _,M=...

local groupID="totDebuffs"
local iconID="totDebuffIcons"
local stackID="totDebuffStacks"
local label="目标的目标Debuff"
local templates={
    {id=groupID,label=label,kind="group",parent="totComposite",
        scope="targettarget",unit="targettarget",binding="static",internal=true,locked=true,
        point="TOPLEFT",anchor="CENTER",x=-52,y=-125,width=2,height=2,
        scale=1,scaleReference=1,alpha=1,enabled=true,layer=370,
        debuffCount=8,debuffPerRow=8,onlyPlayerDebuffs=false},
    {id=iconID,label=label,kind="auras",parent=groupID,internal=true,locked=true,
        scope="targettarget",unit="targettarget",visibleUnit="targettarget",binding="static",
        x=0,y=0,point="TOPLEFT",anchor="TOPLEFT",width=62.5,height=62.5,
        scale=1,scaleReference=1,alpha=1,enabled=true,layer=372,
        filter="HARMFUL",count=8,spacing=5,cooldownReverse=true,hideCooldownNumbers=true,
        rules={{test="exists",unit="targettarget"}},conditions={}},
    {id=stackID,label=label,kind="text",parent=iconID,owner=iconID,internal=true,
        scope="targettarget",unit="targettarget",binding="auraStacks",point="CENTER",anchor="CENTER",
        x=6.25,y=-6.25,width=64,height=56,scale=1,scaleReference=1,alpha=1,enabled=true,
        layer=376,font="Myriad",fontSize=37.5,justify="CENTER",outline="OUTLINE",
        text="%s",color={1,1,1,1}},
}
function M:EnsureTotDebuffs(design)
    if not design or type(design.nodes)~="table" then return end
    local index={}
    for _,node in ipairs(design.nodes) do index[node.id]=node end
    if not index.totComposite then return end
    for _,template in ipairs(templates) do
        local node=index[template.id]
        if not node then
            node=self.Copy(template)
            design.nodes[#design.nodes+1]=node
            index[node.id]=node
        end
        -- Keep the row attached to the unit frame and preserve its own offsets.
        node.parent,node.point,node.anchor=template.parent,template.point,template.anchor
        if node.id==groupID then
            node.x=self.Clamp(tonumber(node.x) or template.x,-1000,1000)
            node.y=self.Clamp(tonumber(node.y) or template.y,-1000,1000)
        else
            node.x,node.y=template.x,template.y
        end
    end
    -- Use the target's stack style at the target-of-target icon size.
    local stack=index[stackID]
    local target=index.wadde9035c6asub3
    local targetIcons=index.wadde9035c6a
    local width=targetIcons and tonumber(targetIcons.width) or 20
    local ratio=templates[2].width/(width>0 and width or 20)
    stack.enabled=true
    stack.binding,stack.owner="auraStacks",iconID
    if target then
        stack.font,stack.fontPath=target.font,target.fontPath
        stack.fontSize=(target.fontSize or 12)*ratio
        stack.x,stack.y=(target.x or 2)*ratio,(target.y or -2)*ratio
        stack.color=self.Copy(target.color or templates[3].color)
        stack.justify,stack.outline=target.justify,target.outline
    end
    local group=index[groupID]
    group.scale=self.Clamp(tonumber(group.scale) or 1,.5,2)
    group.scaleReference=1
    group.debuffCount=self.Clamp(math.floor((tonumber(group.debuffCount) or 8)+.5),1,40)
    group.debuffPerRow=self.Clamp(math.floor((tonumber(group.debuffPerRow) or 8)+.5),1,40)
    group.enabled=group.enabled~=false
    group.onlyPlayerDebuffs=false
end

M:EnsureTotDebuffs(M.defaults)
M:EnsureTotDebuffs(M.recordedDefaults)
