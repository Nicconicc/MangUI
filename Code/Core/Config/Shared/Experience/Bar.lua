local _,M=...
local E={dirty=true};M.ExperienceBar=E
local WHITE="Interface\\Buttons\\WHITE8X8"
local function Templates()
    return {
        {id="experienceBar",label="经验条",kind="group",compound="experienceBar",scope="player",unit="player",
            x=0,y=-100,width=510,height=2,experienceHeight=2,experienceHoverTop=false,font="游戏默认",scale=1,point="CENTER",anchor="CENTER",screenAnchor="TOP",alpha=1,enabled=true,layer=800,rules={},conditions={}},
        {id="experienceBarDisplay",label="经验条",kind="experiencebar",parent="experienceBar",internal=true,locked=true,
            scope="player",unit="player",x=0,y=0,width=510,height=2,scale=1,point="CENTER",anchor="CENTER",alpha=1,enabled=true,layer=801},
    }
end
function M:EnsureExperienceBarModule(design)
    local seen={};for _,n in ipairs(design.nodes) do
        seen[n.id]=true
        if n.id=="experienceBar" then
            n.experienceHeight=n.experienceHeight or n.height or 2
            n.font=n.font or "游戏默认"
            if n.experienceHoverTop==nil then n.experienceHoverTop=false end
        end
    end
    for _,n in ipairs(Templates()) do if not seen[n.id] then design.nodes[#design.nodes+1]=n end end
end
function E.SyncNodes(design)
    local root,row
    for _,n in ipairs(design.nodes) do
        if n.id=="experienceBar" then root=n elseif n.id=="experienceBarDisplay" then row=n end
    end
    if root then root.height=M.Clamp(root.experienceHeight or root.height or 2,1,100) end
    if root and row then row.height=root.height end
end
M.moduleIDs.experienceBar=true
M:EnsureExperienceBarModule(M.defaults)
if M.recordedDefaults then M:EnsureExperienceBarModule(M.recordedDefaults) end

M.Packages.schema["Experience/Bar"]={E=E,WHITE=WHITE}
