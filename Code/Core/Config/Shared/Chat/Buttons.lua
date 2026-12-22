local _,M=...
local B={};M.ChatButtons=B
-- Bindings.xml belongs to the core, even when the launcher is not installed.
function B.ToggleAddonLauncher() end
local ART="Interface\\AddOns\\MangUI\\Assets\\ChatButtons\\"
local bagIconScale=.84
local launcherIconScale=.80
local anvilIconScale=.72
function B.ChannelInput(value)
    if type(value)~="string" then return "" end
    return (value:gsub("[\r\n]",""):gsub("^%s+",""):gsub("%s+$",""))
end
function B.Countdown(group)
    return M.Clamp(math.floor((tonumber(group and group.pullSeconds) or 10)+.5),3,60)
end
-- Reviewed actions and appearance from the supplied WA; no imported code runs.
B.definitions={
    {key="say",text="/S",tip="说话",prefix="/s",texture="cardFront_rarity_1",color={1,1,1}},
    {key="yell",text="/Y",tip="大喊",prefix="/y",texture="cardFront_rarity_4",color={1,.18431373,.16862746}},
    {key="guild",text="/G",tip="公会",prefix="/g",texture="cardFront_rarity_2",color={.23137257,1,.33333334}},
    {key="party",text="/P",tip="队伍",prefix="/p",texture="cardFront_rarity_3",color={.24313727,.52941179,1}},
    {key="raid",text="/Ra",tip="团队",prefix="/ra",texture="cardFront_rarity_6",color={1,.62352943,.07058824}},
    {key="battle",text="/Bg",tip="战场",prefix="/bg",texture="cardFront_rarity_5",color={1,.69019610,.12941177}},
    {key="instance",text="/I",tip="副本",prefix="/i",texture="cardFront_rarity_5",color={1,.73333335,.16862746}},
    {key="lfg",text="/LFG",tip="寻求组队：右键加入／离开频道",channel="lfg",texture="cardFront_rarity_7",color={1,.84705889,.83137262}},
    {key="duty",text="Duty",tip="职责确认",texture="cardBack_hover_A",color={.71764708,1,.43921572},hover=1.15,rotation=15},
    {key="ready",text="Ready",tip="就位确认",texture="cardBack_hover_C",color={.42745101,.79607850,1},hover=1.15,rotation=15},
    {key="pull",text="Pull",tip="开怪倒计时",texture="cardBack_hover_B",color={1,.40784317,.37647063},hover=1.15,rotation=15},
    {key="roll",text="/Roll",tip="骰子：Shift 点击固定掷出 100",texture="RollDice.tga",color={1,.90588242,.34117648},hover=1.15,iconScale=.75},
    {key="durability",text="—",texture="DurabilityAnvil.tga",color={1,1,1},hover=1.15,iconScale=anvilIconScale},
    {key="bags",text="—",tip="背包（B）",atlas="bag-main",fallback="Interface\\Buttons\\Button-Backpack-Up",
        color={1,.90588242,.34117648},hover=1.15,iconScale=bagIconScale},
    {key="addons",text="AddOns",tip="插件入口",texture="AddonWrench.tga",color={1,.83,.44},hover=1.15,iconScale=launcherIconScale},
    {key="community",text="",tip="加入社区与作者互动",color={1,.83,.44},hover=1.15,iconScale=anvilIconScale},
    {key="worldMarkers",text="WM",tip="地标",texture="WorldMarker.blp",color={1,.83,.44},hover=1.15,iconScale=anvilIconScale},
}
local _,_,_,interface=GetBuildInfo()
local supportsWorldMarkers=interface==16001 or (WOW_PROJECT_MAINLINE~=nil and WOW_PROJECT_ID==WOW_PROJECT_MAINLINE)
local availableDefinitions={}
for _,def in ipairs(B.definitions)do
    if def.key~="worldMarkers" or supportsWorldMarkers then
        availableDefinitions[#availableDefinitions+1]=def
    end
end
local textLabels={say="说",yell="大喊",guild="公会",party="队伍",raid="团队",battle="战场",
    instance="副本",lfg="世界",roll="骰子",duty="职责",ready="就位",pull="倒计时",addons="插件入口",worldMarkers="地标"}
function B.LabelText(def,group)
    local label=textLabels[def.key]
    return label and group and group.textLabels==true and M:T(label) or def.text
end
local function Templates()
    return {
        {id="chatButtons",label="聊天与功能按钮",kind="group",compound="chatButtons",scope="player",unit="player",
            x=300,y=30,width=2,height=2,scale=1,iconSize=64,font="Myriad",fontSize=11,fontYOffset=0,buttonSpacing=-20,
            pullSeconds=10,customChannelName="",textLabels=false,
            point="CENTER",anchor="BOTTOMLEFT",screenAnchor="BOTTOMLEFT",alpha=1,enabled=true,layer=450,rules={},conditions={}},
        {id="chatButtonsRow",label="聊天与功能按钮",kind="chatbuttons",parent="chatButtons",internal=true,locked=true,
            scope="player",unit="player",x=0,y=15,width=592,height=94,scale=1,point="CENTER",anchor="CENTER",alpha=1,enabled=true,layer=451},
    }
end
function B.SyncNodes(design)
    local group,row
    for _,n in ipairs(design.nodes) do
        if n.id=="chatButtons" then group=n elseif n.id=="chatButtonsRow" then row=n end
    end
    if not group or not row then return end
    group.pullSeconds=B.Countdown(group)
    group.customChannelName=B.ChannelInput(group.customChannelName)
    group.textLabels=group.textLabels==true
    local known,seen,order={},{},{}
    for _,def in ipairs(B.definitions) do known[def.key]=true end
    if type(group.buttonOrder)=="table" then
        for _,key in ipairs(group.buttonOrder) do
            if type(key)=="string" and known[key] and not seen[key] then
                order[#order+1]=key;seen[key]=true
            end
        end
    end
    for _,def in ipairs(B.definitions) do
        if not seen[def.key] then order[#order+1]=def.key end
    end
    local previous=group.buttonOrder
    local same=type(previous)=="table" and #previous==#order
    if same then
        for i,key in ipairs(order) do
            if previous[i]~=key then same=false;break end
        end
    end
    if not same then group.buttonOrder=order end
    if type(group.disabledButtons)~="table" then group.disabledButtons={} end
    if group.showCommunity==false then group.disabledButtons.community=true end
    group.showCommunity=nil
    local scale=group.scale or 1
    group.iconSize=M.Clamp((group.iconSize or 64)*scale,1,256)
    group.fontSize=math.max(.1,(group.fontSize or 11)*scale)
    group.buttonSpacing=M.Clamp((group.buttonSpacing or -20)*scale,M.SettingRanges.ChatGap(group.iconSize))
    group.font=group.font or "Myriad"
    group.fontYOffset=M.Clamp(group.fontYOffset or 0,-40,group.iconSize/2)
    if scale~=1 then group.x=(group.x or 0)*scale;group.y=(group.y or 0)*scale;group.scale=1 end
    row.width=group.iconSize+(#availableDefinitions-1)*(group.iconSize+group.buttonSpacing)
    row.height=group.iconSize+group.fontSize*2+8+math.abs(group.fontYOffset)*2
    row.y=group.fontSize+4
end
function M:EnsureChatButtonsModule(design)
    local seen={};for _,n in ipairs(design.nodes) do seen[n.id]=true end
    for _,n in ipairs(Templates()) do if not seen[n.id] then design.nodes[#design.nodes+1]=n end end
    B.SyncNodes(design)
end
M.moduleIDs.chatButtons=true
M:EnsureChatButtonsModule(M.defaults)
if M.recordedDefaults then M:EnsureChatButtonsModule(M.recordedDefaults) end

M.Packages.schema["Chat/Buttons"]={B=B,ART=ART,supportsWorldMarkers=supportsWorldMarkers,availableDefinitions=availableDefinitions,textLabels=textLabels}
