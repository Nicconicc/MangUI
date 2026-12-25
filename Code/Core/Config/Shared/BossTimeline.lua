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
local forever=select(4,GetBuildInfo())==16001
if forever then M.moduleIDs.raidAlerts=true end
local function ensureRaidAlerts(design)
    local timeline,raid
    for _,n in ipairs(design.nodes) do
        if n.id=="bossTimeline" then timeline=n elseif n.id=="raidAlerts" then raid=n end
    end
    if not timeline then return end
    if not raid then
        raid={id="raidAlerts",compound="raidAlerts",kind="group",label="首领预警语音和文本提示",
            point="CENTER",anchor="CENTER",scope="player",unit="player",x=0,y=0,
            width=660,height=100,scale=1,alpha=1,locked=true,layer=904,rules={},conditions={},
            enabled=timeline.enabled~=false}
        design.nodes[#design.nodes+1]=raid
    end
    raid.label="首领预警语音和文本提示"
    -- Existing independent settings take priority over legacy values.
    for _,key in ipairs({"raidVoice","raidText","raidMuted"}) do
        if raid[key]==nil then raid[key]=timeline[key] end
        timeline[key]=nil
    end
    if raid.raidPositionRevision~=1 then
        if (raid.x or 0)==0 and (raid.y or 0)==0 then raid.y=174 end
        raid.raidPositionRevision=1
    end
    raid.width,raid.height=660,100
    raid.raidVoice=raid.raidVoice~=false
    raid.raidBloodElf=raid.raidBloodElf==true
    raid.raidTone=M.Packages.AlertTone(raid.raidTone,raid.raidBloodElf)
    raid.raidText=raid.raidText~=false
    raid.raidRoleFilter=raid.raidRoleFilter==true
    if type(raid.raidMuted)~="table" then raid.raidMuted={} end
end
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
            n.label="首领预警计时条"
            n.point,n.anchor,n.scope,n.unit="CENTER","CENTER","player","player"
            n.scale,n.alpha,n.locked=1,1,true
            design.nodes[#design.nodes+1]=n
        end
    end
    if forever then ensureRaidAlerts(design) end
    T.SyncNodes(design)
end
M:EnsureBossTimeline(M.defaults)
if M.recordedDefaults then M:EnsureBossTimeline(M.recordedDefaults) end

