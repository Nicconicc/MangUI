local _,M=...
local C=M.Compat
local V={}
M.AttackVoice=V
local MODULE="attackVoice"
local voicePack="MangUIVoicePack"
local voiceAssets="Interface\\AddOns\\"..voicePack.."\\Assets\\Sounds\\"

function V.HasVoicePack()
    local loaded=(C_AddOns and C_AddOns.IsAddOnLoaded) or IsAddOnLoaded
    return loaded and C.Bool(loaded(voicePack)) or false
end

V.channelChoices={
    {"Master","主音量"},{"SFX","音效"},{"Music","音乐"},{"Ambience","环境音"},{"Dialog","对白"},
}
local validChannels={}
for _,choice in ipairs(V.channelChoices) do validChannels[choice[1]]=true end

function V.Channel(node,stage)
    local channel=node and node["attackVoiceChannel"..stage]
    return validChannels[channel] and channel or (stage=="Attack" and "SFX" or "Dialog")
end

local clientLocale=GetLocale()
local defaultDialogueLanguage=(clientLocale=="zhCN" or clientLocale=="zhTW") and "zhCN" or "enUS"

function V.DialogueLanguage(node)
    local locale=node and node.attackVoiceLanguage
    if locale=="zhCN" or locale=="enUS" then return locale end
    return defaultDialogueLanguage
end

local dialogueStages={"Target","Combat","Cast","After","Death"}
local dialogueDefaults={Target=.2,Combat=.3,Cast=.3,After=.2,Death=1}
local attackDefault=.5

function V.RestoreDefaultChances(node)
    node.attackVoiceChance=attackDefault
    for _,stage in ipairs(dialogueStages) do
        node["attackVoiceDialogue"..stage]=dialogueDefaults[stage]
    end
end

V.chatChannels={
    {"SAY","说话"},{"GUILD","公会聊天"},{"OFFICER","官员聊天"},{"WHISPER","密语"},
    {"BN_WHISPER","战网密语"},{"PARTY","小队聊天"},{"PARTY_LEADER","小队队长"},
    {"RAID","团队聊天"},{"RAID_LEADER","团队领袖"},{"RAID_WARNING","团队警告"},
    {"INSTANCE_CHAT","副本聊天"},{"INSTANCE_CHAT_LEADER","副本队长"},
}

local function ensureChat(node)
    node.chatEnabled=node.chatEnabled~=false
    node.chatRate=math.max(.8,math.min(1.5,tonumber(node.chatRate) or 1))
    if type(node.chatVoice)~="string" then node.chatVoice="current" end
    node.chatFallback=nil
    for _,item in ipairs(V.chatChannels) do
        local key="chatRead"..item[1]
        node[key]=node[key]~=false
    end
end

function M:EnsureAttackVoiceModule(design)
    for _,node in ipairs(design.nodes) do
        if node.id==MODULE then
            ensureChat(node)
            node.label="人声增强"
            if node.attackVoiceEnabled~=nil then
                node.enabled=node.enabled~=false and node.attackVoiceEnabled==true
                node.attackVoiceEnabled=nil
            end
            if node.attackVoiceChance==nil then node.attackVoiceChance=attackDefault end
            node.attackVoiceLanguage=V.DialogueLanguage(node)
            node.attackVoiceChannelAttack=V.Channel(node,"Attack")
            for _,stage in ipairs(dialogueStages) do
                local key="attackVoiceDialogue"..stage
                if node[key]==nil then node[key]=dialogueDefaults[stage] end
                node["attackVoiceChannel"..stage]=V.Channel(node,stage)
            end
            return
        end
    end
    local node={
        id=MODULE,label="人声增强",kind="group",compound=MODULE,scope="player",unit="player",
        x=0,y=0,width=2,height=2,scale=1,point="CENTER",anchor="CENTER",alpha=0,
        enabled=true,attackVoiceChannelAttack="SFX",attackVoiceLanguage=defaultDialogueLanguage,
        layer=500,rules={},conditions={},
    }
    ensureChat(node)
    V.RestoreDefaultChances(node)
    for _,stage in ipairs(dialogueStages) do
        node["attackVoiceChannel"..stage]=V.Channel(node,stage)
    end
    design.nodes[#design.nodes+1]=node
end
M.moduleIDs[MODULE]=true
M:EnsureAttackVoiceModule(M.defaults)
if M.recordedDefaults then M:EnsureAttackVoiceModule(M.recordedDefaults) end

local raceVoices={
    {"Human","人类"},
    {"Dwarf","矮人"},
    {"NightElf","暗夜精灵"},
    {"BloodElf","血精灵"},
    {"Gnome","侏儒"},
    {"Draenei","德莱尼"},
    {"Orc","兽人"},
    {"Tauren","牛头人"},
    {"Troll","巨魔"},
    {"Goblin","地精"},
    {"Vulpera","狐人"},
    {"Pandaren","熊猫人"},
    {"Worgen","狼人"},
    {"Dracthyr","龙希尔"},
    {"Scourge","亡灵"},
}
local voiceOptions={{path="default"},{path="random"}}
local voicesByID={}
for _,race in ipairs(raceVoices) do
    for sex=2,3 do
        local option={path=race[1]..":"..sex,race=race[1],label=race[2],sex=sex}
        voiceOptions[#voiceOptions+1]=option
        voicesByID[option.path]=option
    end
end

function V.ValidVoiceID(value)
    return value=="default" or value=="random" or voicesByID[value]~=nil
end

function V.SelectedVoice(mode)
    local saved=type(MangUICharacterDB)=="table" and M.DisplayModes.CharacterProfile(MangUICharacterDB,mode).attackVoiceID
    return V.ValidVoiceID(saved) and saved or "default"
end

function V.StoreVoice(value,mode)
    if type(MangUICharacterDB)~="table" then MangUICharacterDB={} end
    M.DisplayModes.CharacterProfile(MangUICharacterDB,mode).attackVoiceID=(value=="random" or voicesByID[value]) and value or nil
end


M.Packages.schema["Combat/AttackVoice"]={C=C,V=V,MODULE=MODULE,voiceAssets=voiceAssets,dialogueStages=dialogueStages,dialogueDefaults=dialogueDefaults,attackDefault=attackDefault,voiceOptions=voiceOptions,voicesByID=voicesByID}
