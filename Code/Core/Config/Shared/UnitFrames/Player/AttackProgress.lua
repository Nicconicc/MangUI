local _,M=...
local C=M.Compat
local A={};M.AttackProgress=A
local GROUP="wa8d650f8d3a"
local FILL="waba76314011"
local definitions={{"playerRangedProgress","ranged","远程攻击进度","rangedProgressColor"},{"playerMeleeProgress","melee","近战攻击进度","meleeProgressColor"}}
local geometry={"parent","x","y","width","height","scale","point","anchor","alpha","layer","file","blend","color","cropX","cropY","mirror","mirrorY","rotation"}
function M:EnsureAttackProgress(design)
    if not design or not design.nodes then return end
    local index={};for _,n in ipairs(design.nodes) do index[n.id]=n end
    local group,fill=index[GROUP],index[FILL]
    if not group or not fill then return end
    if group.showRangedProgress==nil then group.showRangedProgress=false end
    if group.showMeleeProgress==nil then group.showMeleeProgress=false end
    for _,entry in ipairs(definitions) do
        if group[entry[4]]==nil then group[entry[4]]=self.Copy(fill.color or {1,1,1,1}) end
        local n=index[entry[1]]
        if not n then n={id=entry[1]};design.nodes[#design.nodes+1]=n end
        for _,key in ipairs(geometry) do n[key]=self.Copy(fill[key]) end
        n.kind="texture";n.binding="static";n.attackKind=entry[2];n.label=entry[3]
        n.parent=GROUP;n.unit="player";n.scope="player";n.internal=true;n.locked=true
        n.enabled=entry[2]=="ranged" and group.showRangedProgress==true or entry[2]=="melee" and group.showMeleeProgress==true
        n.color=self.Copy(group[entry[4]])
        n.rules={};n.conditions={}
        local original=index.wa1537213e27
        if original then
            local id=entry[1].."Frame"
            local border=index[id]
            if not border then border={id=id};design.nodes[#design.nodes+1]=border end
            for _,key in ipairs(geometry) do border[key]=self.Copy(original[key]) end
            border.kind="texture";border.binding="static";border.attackKind=entry[2];border.attackFrame=true
            border.label=entry[3].."框体";border.parent=GROUP;border.unit="player";border.scope="player"
            border.internal=true;border.locked=true;border.enabled=n.enabled;border.rules={};border.conditions={}
        end
    end
end
M:EnsureAttackProgress(M.defaults)
M:EnsureAttackProgress(M.recordedDefaults)

M.Packages.schema["UnitFrames/Player/AttackProgress"]={C=C,A=A,GROUP=GROUP}
