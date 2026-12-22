local _,M=...
local P={};M.PartyConfig=P
local ART="Interface\\AddOns\\MangUI\\Assets\\"
local MEDIA=ART.."PartyFrames\\"
local classes={DEATHKNIGHT="DKnight",DEMONHUNTER="DHunter",DRUID="Druid",EVOKER="Evoker",
    HUNTER="Hunter",MAGE="Mage",MONK="Monk",PALADIN="Paladin",PRIEST="Priest",ROGUE="Rogue",
    SHAMAN="Shaman",WARLOCK="Warlock",WARRIOR="Warrior"}
local roles={TANK="UI-LFG-RoleIcon-Tank",HEALER="UI-LFG-RoleIcon-Healer",DAMAGER="UI-LFG-RoleIcon-DPS"}
local previewClasses={"DRUID","WARRIOR","PRIEST","MAGE","ROGUE"}
local previewRoles={"DAMAGER","TANK","HEALER","DAMAGER","DAMAGER"}
local previewNames={"Aldric","Thorne","Elowen","Kael","Sylas"}
local previewPowers={{0,"MANA",0,0,1},{1,"RAGE",1,0,0},{0,"MANA",0,0,1},
    {0,"MANA",0,0,1},{3,"ENERGY",1,1,0}}
local numberColors={Curse={.61960786581,0,1,1},Disease={.90196084976,1,.30588236451,1},
    Magic={.30196079611,.67058825493,1,1},Poison={0,1,.14509804547,1}}
local portraitColors={Curse={.49019610882,0,1,1},Disease={.76470595598,1,0,1},
    Magic={0,.70588237047,1,1},Poison={0,1,.10980392992,1}}
-- WA TextureBase samples a sqrt(2)-wide UV square when full rotation is
-- enabled, including at zero degrees. Keep the screenshot's region dimensions.
local rotationCrop=1/math.sqrt(2)-1
local party1Geometry={
    Number={-90,5,1,48},Name={20,-22,1,22},Background={0,0,300,150},
    Power={14,0,84,6},Health={18,10,98,10},Metal={0,0,300,150},Glass={0,0,300,150},
    Portrait={-58,-2,40,40},Dead={-58,-2,60,60},AvatarBlack={-58,-9,105,105},
    AvatarGlass={-58,-9,105,105},Offline={-56,-3,40,40},AFK={-52,-5,45,45},
    LevelBackground={-40,-30,60,60},Level={-38,-28,1,18},Leader={-40,30,50,50},
    Class={-78,-15,30,30},Role={-120,0,32,32},Hitbox={0,0,150,50}}
local fullRotation={Background=true,Metal=true,Glass=true,Dead=true,AvatarBlack=true,
    AvatarGlass=true,LevelBackground=true,Leader=true}
local function EnsureParty1Auras(design)
    local index={};for _,n in ipairs(design.nodes or {})do index[n.id]=n end
    local member=index.party1Frame
    if not member or member.partyAuraRevision==1 then return end
    local auras=index.party1Debuffs
    if auras then auras.hideCooldownNumbers=true;auras.cooldownReverse=true end
    local label=index.party1DebuffLabel1
    if label then label.enabled=false end
    member.partyAuraRevision=1
end
local function EnsureParty1Range(design)
    local index={};for _,n in ipairs(design.nodes or {})do index[n.id]=n end
    local member=index.party1Frame
    if not member or member.partyRangeRevision==1 then return end
    local changes={Number={field="color",value={.27843138576,.27843138576,.27843138576,.49706971645}},
        Metal={field="color",value={.19607844949,.19607844949,.19607844949,1}},
        Power={field="alpha",value=.3},Health={field="alpha",value=.3}}
    for suffix,change in pairs(changes)do
        local n=index["party1"..suffix]
        if n then
            n.conditions=n.conditions or {}
            local condition={field="partyOutOfRange",unit="party1",op="==",value=1,changes={change}}
            -- Original WA lets the dispel color override the gray member number.
            if suffix=="Number"then table.insert(n.conditions,1,condition)
            else n.conditions[#n.conditions+1]=condition end
        end
    end
    member.partyRangeRevision=1
end
local function CorrectParty1(design)
    local index={};for _,n in ipairs(design.nodes or {}) do index[n.id]=n end
    local member=index.party1Frame
    if not member or member.partyLayoutRevision==1 then return end
    for suffix,geometry in pairs(party1Geometry) do
        local n=index["party1"..suffix]
        if n then
            n.x,n.y,n.width,n.height=unpack(geometry)
            n.point="CENTER";n.anchor="CENTER";n.scale=1
            n.rotation=0;n.mirror=false;n.mirrorY=false
            n.cropX=fullRotation[suffix] and rotationCrop or 0;n.cropY=n.cropX
            if n.kind=="texture" then
                n.textureWrapMode=(suffix=="Dead" or suffix=="Leader" or suffix=="Class" or suffix=="Role")
                    and "CLAMPTOBLACKADDITIVE" or "CLAMP"
            end
            if n.kind=="text" then n.fontPath=M.MYRIAD;n.autoWidth=true end
        end
    end
    member.partyLayoutRevision=1
end
local function DispelConditions(unit,colors)
    local result={}
    for _,kind in ipairs({"Curse","Disease","Magic","Poison"}) do
        result[#result+1]={field="partyDispel",unit=unit,op="==",value=kind,
            changes={{field="color",value=M.Copy(colors[kind])}}}
    end
    return result
end
local function Templates()
    local nodes={}
    local function Node(id,label,kind,parent,x,y,w,h,layer,unit,extra)
        local n={id=id,label=label,kind=kind,parent=parent,scope="party",unit=unit or "player",
            x=x,y=y,width=w,height=h,scale=1,point="CENTER",anchor="CENTER",alpha=1,
            enabled=true,color={1,1,1,1},binding="static",layer=layer,rules={},conditions={}}
        for key,value in pairs(extra or {}) do n[key]=value end
        nodes[#nodes+1]=n;return n
    end
    -- Rebase the five WA centers around their combined bounding box. The player
    -- remains 60 units left of the other rows, with a 90-unit vertical spacing.
    Node("partyFrames","队伍框体","group",nil,284.11764705882,-462.35294117647,360,510,1200,"player",
        {compound="partyFrames",screenAnchor="TOPLEFT",scale=.85})
    for i=0,4 do
        local unit=i==0 and "player" or "party"..i
        local id="party"..i;local layer=1210+i*40
        Node(id.."Frame",i==0 and "玩家框体" or "队友"..i.."框体","group","partyFrames",
            i==0 and -30 or 30,180-i*90,300,150,layer,unit,{compound="partyMember",partyRow=true,partyIndex=i})
        local function Part(suffix,label,kind,x,y,w,h,order,extra)
            extra=extra or {};extra.internal=true;extra.partyIndex=i;extra.visibleUnit=unit
            return Node(id..suffix,label,kind,id.."Frame",x,y,w,h,layer+order,unit,extra)
        end
        Part("Number","成员编号","text",-90,5,40,48,2,
            {text=i==0 and "P" or tostring(i),font="Myriad",fontSize=40,justify="LEFT",outline="OUTLINE",
                shadowX=5,shadowY=-5,conditions=DispelConditions(unit,numberColors)})
        Part("Name","成员姓名","text",20,-22,1,22,3,
            {binding="name",partyName=true,nameColor=true,font="Myriad",fontSize=14,justify="LEFT",
                outline="OUTLINE",shadowX=3,shadowY=-3,autoWidth=true})
        Part("Background","框体背景","texture",0,0,300,150,4,{file=ART.."PartyFrameBG",desaturate=true})
        Part("Power","资源进度","bar",14,0,84,6,5,
            {binding="power",file=MEDIA.."Wglass.tga",powerColor=true,smooth=true,
                color={1,.94901960784,.00392156863,1},background={0,0,0,.43939334154},
                conditions={{field="powertype",unit=unit,op="==",value=0,changes={{field="color",value={0,.5647059083,1,1}}}},
                    {field="powertype",unit=unit,op="==",value=1,changes={{field="color",value={1,.00392156886,0,1}}}},
                    {field="powertype",unit=unit,op="==",value=2,changes={{field="color",value={1,.501960814,.011764707,1}}}},
                    {field="powertype",unit=unit,op="==",value=3,changes={{field="color",value={1,.835294187,.298039228,1}}}},
                    {field="powertype",unit=unit,op="==",value=6,changes={{field="color",value={.396078467,1,.94901967,1}}}}}})
        Part("Health","生命进度","bar",18,10,98,10,6,
            {binding="health",file=MEDIA.."MangUI_GlassB.tga",color={0,1,.42745098039,1},background={0,0,0,0}})
        Part("Metal","框体金属","texture",0,0,300,150,7,{file=ART.."PartyFrame",desaturate=true})
        Part("Glass","框体玻璃","texture",0,0,300,150,8,{file=ART.."PartyFrameGlass",desaturate=true,blend="ADD",alpha=.6})
        Part("Portrait","成员头像","portrait",-58,-2,40,40,9,
            {rules={{test="partyDead",unit=unit,invert=true}},conditions=DispelConditions(unit,portraitColors)})
        Part("Dead","死亡提示","texture",-58,-2,60,60,10,{file=ART.."PartyDead",rules={{test="partyDead",unit=unit}}})
        Part("AvatarBlack","头像黑色渐变","texture",-58,-9,105,105,11,
            {file=ART.."PartyAvatarBlack",color={0,0,0,1},alpha=.5})
        Part("AvatarGlass","头像玻璃","texture",-58,-9,105,105,12,{file=ART.."PartyAvatarGlass",blend="ADD",alpha=.5})
        Part("Offline","离线提示","texture",-56,-3,40,40,13,
            {file=ART.."PartyOffline",rules={{test="connected",unit=unit,invert=true}}})
        Part("AFK","暂离提示","texture",-52,-5,45,45,14,
            {file=ART.."PartyAFK",color={.98823535442,1,1,1},rules={{test="partyAFK",unit=unit}}})
        Part("LevelBackground","等级背景","texture",-40,-30,60,60,15,{file=ART.."PartyLevel"})
        Part("Level","成员等级","text",-38,-28,30,18,16,
            {binding="level",font="Myriad",fontSize=12,outline="OUTLINE",justify="CENTER",shadowX=3,shadowY=-3})
        Part("HealthValue","生命数值","text",-132,8,1,18,26,
            {binding="healthText",font="Myriad",fontSize=13,outline="OUTLINE",justify="RIGHT",
                point="RIGHT",shadowX=3,shadowY=-3})
        Part("HealthPercent","生命百分比","text",-132,-8,1,18,27,
            {binding="healthPercent",font="Myriad",fontSize=13,outline="OUTLINE",justify="RIGHT",
                point="RIGHT",shadowX=3,shadowY=-3})
        Part("Leader","队长标识","texture",-40,30,50,50,17,{file=ART.."PartyLeader",rules={{test="leader",unit=unit}}})
        Part("Class","职业图标","texture",-78,-15,30,30,18,{binding="partyClass",file=MEDIA.."Class\\Druid icon.blp"})
        Part("Role","职责图标","texture",-120,0,32,32,19,{binding="partyRole",rules={{test="partyRole",unit=unit}}})
        local auras=Part("Debuffs","减益效果","auras",100,5,20,20,20,
            {filter="HARMFUL",count=40,perRow=10,spacing=2,point="LEFT",anchor="CENTER"})
        local buffs=Part("Buffs","增益效果","auras",-31,35,20,20,22,
            {partyBuffs=true,hideCooldownNumbers=true,filter="HELPFUL",count=7,perRow=7,spacing=2,point="LEFT",anchor="CENTER"})
        Part("Hitbox","成员点击区域","hitbox",0,0,150,50,25)
        Node(id.."PowerBorder","资源描边","border",id.."Power",0,0,86,8,layer+5,unit,
            {internal=true,partyIndex=i,visibleUnit=unit,color={0,0,0,1}})
        Node(id.."DebuffLabel1","减益文字","text",auras.id,2,2,64,20,layer+21,unit,
            {internal=true,partyIndex=i,binding="auraTime",enabled=false,font="Myriad",fontSize=14,
                point="BOTTOMRIGHT",anchor="BOTTOMRIGHT"})
        for _,aura in ipairs({{auras,"DebuffLabel2","减益文字"},{buffs,"BuffStacks","光环层数"}}) do
            Node(id..aura[2],aura[3],"text",aura[1].id,2,-2,64,20,aura[1].layer+1,unit,
                {internal=true,partyIndex=i,binding="auraStacks",enabled=true,font="Myriad",fontSize=12,
                    point="BOTTOMRIGHT",anchor="BOTTOMRIGHT"})
        end
    end
    return nodes
end
local function ApplyParty1Standard(design)
    local index,sources={},{}
    for _,n in ipairs(design.nodes or {})do
        index[n.id]=n
        if n.partyIndex==1 then sources[#sources+1]=n end
    end
    local root,standard=index.partyFrames,index.party1Frame
    if not root or not standard or root.partyStyleRevision==1 then return end
    for _,i in ipairs({0,2,3,4})do
        local prefix="party"..i;local unit=i==0 and "player" or prefix
        local row=index[prefix.."Frame"]
        if row then
            local ids={party1=unit}
            for _,source in ipairs(sources)do ids[source.id]=prefix..source.id:sub(7) end
            local function Remap(value)
                if type(value)=="string"then return ids[value]or value end
                if type(value)~="table"then return value end
                local result={};for key,child in pairs(value)do result[key]=Remap(child)end
                return result
            end
            local layerOffset=row.layer-standard.layer
            for _,source in ipairs(sources)do
                local target=index[ids[source.id]]
                if target then
                    local copy=Remap(source)
                    copy.partyIndex=i;copy.layer=source.layer+layerOffset;copy.label=target.label
                    if source==standard then
                        -- Preserve each member's placement while copying its appearance.
                        copy.x,copy.y=target.x,target.y
                        copy.point,copy.anchor,copy.screenAnchor=target.point,target.anchor,target.screenAnchor
                    elseif source.id=="party1Number"then copy.text=i==0 and "P" or tostring(i) end
                    for key in pairs(target)do target[key]=nil end
                    for key,value in pairs(copy)do target[key]=value end
                end
            end
        end
    end
    root.partyStyleRevision=1
end
local function InitializeSettings(design)
    local index={};for _,n in ipairs(design.nodes)do index[n.id]=n end
    local root,player,first=index.partyFrames,index.party0Frame,index.party1Frame
    if not root or root.partySettingsRevision==1 then return end
    local sx,sy=(player.x or 0)*(player.scale or 1),(player.y or 0)*(player.scale or 1)
    root.x=(root.x or 0)+sx;root.y=(root.y or 0)+sy
    for i=0,4 do
        local row=index["party"..i.."Frame"]
        row.x=((row.x or 0)*(row.scale or 1)-sx)/(row.scale or 1)
        row.y=((row.y or 0)*(row.scale or 1)-sy)/(row.scale or 1)
    end
    root.partySpacing=math.abs(first.y or -90);root.partyMemberX=first.x or 60
    root.partyPlayerX=0;root.hidePartyNumbers=false;root.hidePartyPlayer=false
    local hp,name=index.party1Health,index.party1Name
    root.partyMaterialPath="";root.partyMaterialName="默认"
    root.partyHealthColor=M.Copy(hp.healthColor or hp.color)
    root.partyHealthEndColor=M.Copy(hp.healthGradientEnd or root.partyHealthColor)
    root.partyFontPath=name.fontPath or M.MYRIAD;root.partyFontName=name.fontName or "Myriad"
    root.partyNameSize=name.fontSize or 14;root.partySettingsRevision=1
end
function P.SyncNodes(design)
    local index={};for _,n in ipairs(design.nodes)do index[n.id]=n end
    local root=index.partyFrames;if not root or root.partySettingsRevision~=1 then return end
    if root.hidePartyInRaid==nil then root.hidePartyInRaid=false end
    if root.partyShowHealth==nil then root.partyShowHealth=true end
    if root.partyShowHealthPercent==nil then root.partyShowHealthPercent=true end
    if root.partyHealthGradient==nil then root.partyHealthGradient=false end
    if root.partyBuffsTimedOnly==nil then root.partyBuffsTimedOnly=false end
    if root.partyBuffsOnlyPlayer==nil then root.partyBuffsOnlyPlayer=false end
    root.partyPlayerX=M.Clamp(root.partyPlayerX or 0,-150,150)
    root.partySpacing=M.Clamp(root.partySpacing or 90,45,150)
    root.partyBuffScale=M.Clamp(tonumber(root.partyBuffScale) or 1,.5,1.5)
    root.partyDebuffScale=M.Clamp(tonumber(root.partyDebuffScale) or 1,.5,1.5)
    for i=0,4 do
        local id="party"..i;local row=index[id.."Frame"]
        if row then
            row.x=i==0 and root.partyPlayerX or (root.partyMemberX or 60)
            row.y=-i*root.partySpacing
            row.enabled=i~=0 or root.hidePartyPlayer~=true
            index[id.."Number"].enabled=root.hidePartyNumbers~=true
            for _,suffix in ipairs({"Health","Power"})do
                local bar=index[id..suffix]
                bar.partyOriginalFile=bar.partyOriginalFile or bar.file
                bar.file=root.partyMaterialPath~="" and root.partyMaterialPath or bar.partyOriginalFile
            end
            local hp=index[id.."Health"]
            local buffs,debuffs=index[id.."Buffs"],index[id.."Debuffs"]
            if buffs and debuffs then
                buffs.width,buffs.height=debuffs.width,debuffs.height
                buffs.scale,debuffs.scale=root.partyBuffScale,root.partyDebuffScale
                buffs.x=hp.x-hp.width*(hp.scale or 1)/2
                buffs.y=hp.y+25
                buffs.hideCooldownNumbers=true
            end
            hp.healthColor=M.Copy(root.partyHealthColor);hp.healthGradientEnd=M.Copy(root.partyHealthEndColor)
            hp.healthGradient=root.partyHealthGradient==true
            for _,suffix in ipairs({"Name","Level","HealthValue","HealthPercent"})do
                local text=index[id..suffix]
                text.fontPath=root.partyFontPath;text.fontName=root.partyFontName
                if suffix=="Name"then text.fontSize=math.max(.1,root.partyNameSize or 14)end
            end
            local level=index[id.."Level"]
            local value,percent=index[id.."HealthValue"],index[id.."HealthPercent"]
            local number,role=index[id.."Number"],index[id.."Role"]
            role.x,role.y=number.x,number.y+30
            value.x,percent.x=number.x-18,number.x-18
            local healthFontSize=(level.fontSize or 12)+1
            value.fontSize,value.scale=healthFontSize,level.scale
            percent.fontSize,percent.scale=healthFontSize,level.scale
            value.enabled=root.partyShowHealth
            percent.enabled=root.partyShowHealthPercent
        end
    end
end
function M:EnsurePartyFramesModule(design)
    local seen={};for _,n in ipairs(design.nodes or {}) do seen[n.id]=true end
    for _,n in ipairs(Templates()) do if not seen[n.id] then design.nodes[#design.nodes+1]=n end end
    for _,n in ipairs(design.nodes) do
        if n.id:match("^party[0-4]DebuffLabel2$") and n.point=="CENTER" and n.anchor=="CENTER" then
            n.enabled=true;n.point="BOTTOMRIGHT";n.anchor="BOTTOMRIGHT";n.x=2;n.y=-2
        end
    end
    CorrectParty1(design)
    EnsureParty1Range(design)
    EnsureParty1Auras(design)
    ApplyParty1Standard(design)
    for _,n in ipairs(design.nodes)do if n.id=="partyFrames"then n.label="队伍框体";break end end
    InitializeSettings(design)
    P.SyncNodes(design)
end
M.moduleIDs.partyFrames=true
M:EnsurePartyFramesModule(M.defaults)
if M.recordedDefaults then M:EnsurePartyFramesModule(M.recordedDefaults) end

M.Packages.schema["UnitFrames/Party/Frames"]={P=P,MEDIA=MEDIA,classes=classes,roles=roles,previewClasses=previewClasses,previewRoles=previewRoles,previewNames=previewNames,previewPowers=previewPowers,numberColors=numberColors}
