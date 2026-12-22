local _,M=...
local N={};M.CombatNotices=N
local ART="Interface\\AddOns\\MangUI\\Assets\\CombatNotices\\"
-- The stock enter atlas fades to transparent over its last three cells.
local function Templates()
    local nodes={
        {id="combatNotices",label="进入和离开战斗提示",kind="group",compound="combatNotices",scope="player",unit="player",
            x=-310,y=-100,width=2,height=2,scale=.6,point="CENTER",anchor="CENTER",alpha=1,enabled=true,layer=500,
            soundEnabled=true,showDuringCombat=false,rules={},conditions={}},
    }
    for _,entry in ipairs({{"Enter","进入战斗提示","PLAYER_REGEN_DISABLED","Incombat",0},
        {"Leave","离开战斗提示","PLAYER_REGEN_ENABLED","Outcombat",.25}}) do
        nodes[#nodes+1]={id="combatNotice"..entry[1],label=entry[2],kind="combatnotice",parent="combatNotices",
            internal=true,locked=true,scope="player",unit="player",x=0,y=0,width=350,height=350,scale=1,
            point="CENTER",anchor="CENTER",alpha=1,enabled=true,layer=501,file=ART..entry[4],blend="BLEND",
            rows=6,columns=6,frames=36,fps=24,combatEvent=entry[3],noticeDuration=2,noticeFade=entry[5]}
    end
    return nodes
end
function M:EnsureCombatNoticesModule(design)
    local seen={};for _,node in ipairs(design.nodes) do
        seen[node.id]=true
        if node.id=="combatNotices" and node.soundEnabled==nil then node.soundEnabled=true end
    end
    for _,node in ipairs(Templates()) do if not seen[node.id] then design.nodes[#design.nodes+1]=node end end
end
M.moduleIDs.combatNotices=true
M:EnsureCombatNoticesModule(M.defaults)
if M.recordedDefaults then M:EnsureCombatNoticesModule(M.recordedDefaults) end

