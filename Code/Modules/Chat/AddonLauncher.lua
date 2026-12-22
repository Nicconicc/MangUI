local _,M=...
if not M.Packages.bundled then return end
local B=M.ChatButtons
local icons=[[Interface\Icons\]]
local categories={
    {key="ui",label="界面与布局",color={.51,.90,.85},metadata="ui overhaul;user interface;interface enhancements;ui;界面增强",
        names="manguitools hidingbar hidingbar_options moveany dynamiccam lueur ls_toasts 163ui_info"},
    {key="frames",label="单位框体",color={.42,.82,.99},metadata="unit frames;unitframes;nameplates;单位框体;单位框架;姓名板",
        names="mangui platynator cell"},
    {key="bars",label="动作条与皮肤",color={.84,.57,.95},metadata="action bars;actionbars;masque;动作条",
        names="bartender4moderngloweffects"},
    {key="combat",label="战斗与技能",color={.99,.49,.49},metadata="combat;combat improvement;buffs & debuffs;class;class addons;pvp;paladin;战斗",
        names="nicedamage classicfct spellactivationoverlay decursive pallypower"},
    {key="raids",label="副本与团队",color={.95,.61,.41},metadata="dbm;boss encounters;dungeons & raids;raid;raid frames;副本;团队",
        names="details meetinghorn"},
    {key="items",label="背包与物品",color={.99,.70,.45},metadata="bags;bags & inventory;inventory;bags & bank;背包;物品",
        names="baganator syndicator tdinspect idtip tacotip"},
    {key="trade",label="交易与邮件",color={.99,.80,.49},metadata="auction/economy;auctions & economy;auction & economy;mail;拍卖行;邮件",
        names="auctionator easyauction mailwright biaoge"},
    {key="chat",label="聊天与社交",color={.99,.55,.66},metadata="chat;chat & communication;social;聊天;社交",
        names="glass whispermessenger heyboxplayerinfo"},
    {key="explore",label="任务与探索",color={.61,.88,.61},metadata="quests;quests & leveling;map;maps;map & minimap;achievements;collections;任务;地图",
        names="atlas questie questiedb questietrace leatrix_maps dfminimap waypointui cardmaster cardmastercollection"},
    {key="tools",label="工具与组件",color={.72,.74,.95},metadata="development tools;libraries;library;sharedmedia;开发工具;函数库",
        names="sharedmedia sharedmedia_mangui bugsack !buggrabber leatrix_plus !pig df_cnlocale"},
    {key="other",label="其他插件",color={.66,.76,.88},metadata="",
        names=""},
}
local categoryByKey,categoryByMetadata,categoryByName={},{},{}
for order,category in ipairs(categories) do
    category.order=order
    categoryByKey[category.key]=category
    for label in category.metadata:gmatch("[^;]+") do categoryByMetadata[label]=category end
    for name in category.names:gmatch("%S+") do categoryByName[name]=category end
end
local addonFamilies={
    {"^dbm%-","raids"},{"^details_","raids"},{"^dungeonsforever","explore"},{"^cardmaster_","explore"},{"^lib","tools"},
}
local known={
    baganator={command="/baganator",handler="Baganator",icon=icons.."INV_Misc_Bag_10"},
    bartender4={command="/bt4",handler="ACECONSOLE_BT4",icon=icons.."INV_Drink_05"},
    platynator={command="/platy",handler="Platynator",icon=icons.."Ability_Warrior_Challenge"},
    nicedamage={command="/nd",handler="ACECONSOLE_ND",icon=icons.."INV_Knife_1H_Rogue_C_01"},
    dynamiccam={command="/dc",handler="ACECONSOLE_DC",icon=icons.."INV_Misc_Spyglass_03"},
    hidingbar={command="/hidingbar",handler="HIDDINGBAR"},
    idtip={command="/idtip",handler="IDTIP"},
    mangui={command="/mui",handler="MANGUIUF"},
    cardmaster={command="/cm",handler="CARDMASTER"},
    glass={command="/glass",handler="ACECONSOLE_GLASS"},
    leatrix_maps={command="/ltm",handler="Leatrix_Maps"},
    leatrix_plus={command="/ltp",handler="Leatrix_Plus"},
    masque={command="/masque",handler="MASQUE"},
    spellactivationoverlay={command="/sao",handler="SAO"},
    tacotip={command="/tacotip",handler="TACOTIP"},
    ls_toasts={command="/lst",handler="LSTOASTS"},
    syndicator={command="/syndicator",handler="Syndicator"},
    cell={command="/cell",handler="CELL",args="opt"},
}
local function AddOnAPI(name)
    return (C_AddOns and C_AddOns[name]) or _G[name]
end
local function PlainText(value)
    if type(value)~="string" then return "" end
    return (value:gsub("|c%x%x%x%x%x%x%x%x",""):gsub("|r","")
        :gsub("|[TA].-|[ta]",""):gsub("%s+"," "):gsub("^%s+",""):gsub("%s+$",""))
end
local function Category(name,key,metadata)
    for _,family in ipairs(addonFamilies) do
        if key:match(family[1]) then return categoryByKey[family[2]] end
    end
    if metadata then
        for _,field in ipairs({"Category","X-Category"}) do
            local category=categoryByMetadata[PlainText(metadata(name,field)):lower()]
            if category then return category end
        end
    end
    return categoryByName[key] or categoryByKey.other
end

local hiddenAddOns={
    ["!buggrabber"]=true,buggrabber=true,sharedmedia_mangui=true,sharedmedia=true,
    ["libsharedmedia-3.0"]=true,["lib:sharedmedia-3.0"]=true,manguitools=true,dbm=true,
}
local catalog,toolsName
local function ScanAddOns()
    if catalog then return catalog end
    local count,info,metadata=AddOnAPI("GetNumAddOns"),AddOnAPI("GetAddOnInfo"),AddOnAPI("GetAddOnMetadata")
    local result={}
    if not count or not info then return result end
    local installed={}
    for i=1,count() do
        local name,title,notes=info(i)
        if type(name)=="string" and name~="" then
            local key=name:lower()
            if key=="manguitools" then toolsName=name end
            local entry=known[key]
            title=PlainText(title)
            if title=="" then title=name end
            notes=PlainText(notes)
            if notes=="" and metadata then notes=PlainText(metadata(name,"Notes")) end
            local icon=metadata and PlainText(metadata(name,"IconTexture")) or ""
            icon=icon:gsub("%s*%[AllowLoadGameType[^%]]*%]%s*$","")
            local atlas=metadata and PlainText(metadata(name,"IconAtlas")) or ""
            installed[name]=true
            result[#result+1]={
                name=name,key=key,title=title,sortTitle=title:lower(),notes=notes,known=entry,
                group=metadata and PlainText(metadata(i,"Group")) or "",
                icon=icon~="" and (tonumber(icon) or icon) or (entry and entry.icon) or icons.."INV_Misc_Gear_01",
                atlas=icon=="" and atlas~="" and atlas or nil,
                category=Category(name,key,metadata),
            }
        end
    end
    local mainAddOns={}
    for _,addon in ipairs(result) do
        local parent=addon.group
        if parent=="" or parent==addon.name then
            -- CardMaster's bundled data modules may ship without Group metadata.
            if addon.key=="cardmastercollection" or addon.key:match("^cardmaster_.+series$") then
                parent="CardMaster"
            end
        end
        local isDBMCore=addon.key=="dbm-core"
        local hidden=hiddenAddOns[addon.key] or (not isDBMCore and addon.key:match("^dbm[-_]"))
        if not hidden and (isDBMCore or parent==addon.name or not installed[parent]) then
            mainAddOns[#mainAddOns+1]=addon
        end
    end
    result=mainAddOns
    table.sort(result,function(a,b)
        if a.category.order~=b.category.order then return a.category.order<b.category.order end
        if a.sortTitle~=b.sortTitle then return a.sortTitle<b.sortTitle end
        return a.key<b.key
    end)
    catalog=result
    return catalog
end

local function LoadedAddOns()
    local result={}
    local isLoaded=AddOnAPI("IsAddOnLoaded")
    if isLoaded then
        for _,addon in ipairs(ScanAddOns()) do
            if isLoaded(addon.name) then result[#result+1]=addon end
        end
    end
    return result
end

local login=CreateFrame("Frame")
login:RegisterEvent("PLAYER_LOGIN")
login:SetScript("OnEvent",function(self)
    self:UnregisterEvent("PLAYER_LOGIN")
    ScanAddOns()
end)

local function IndexSettings()
    local routes={}
    local categorySet=Settings and Settings.CategorySet and Settings.CategorySet.AddOns
    if categorySet and Settings.OpenToCategory and SettingsPanel and SettingsPanel.GetAllCategories then
        for _,category in ipairs(SettingsPanel:GetAllCategories() or {}) do
            if category.categorySet==categorySet and category.GetName and category.GetID then
                local id=category:GetID()
                local key=PlainText(category:GetName()):lower()
                if key~="" and id~=nil then routes[key]={open=Settings.OpenToCategory,arg=id} end
            end
        end
    end
    if InterfaceOptionsFrame_OpenToCategory then
        for _,frame in ipairs(INTERFACEOPTIONS_ADDONCATEGORIES or {}) do
            local key=PlainText(frame.name):lower()
            if key~="" and not routes[key] then routes[key]={open=InterfaceOptionsFrame_OpenToCategory,arg=frame} end
        end
    end
    return routes
end

local function OpenMoveAny(button)
    button:GetScript("OnClick")(button,"LeftButton")
end

local function BundleRoute(addon)
    local metadata=AddOnAPI("GetAddOnMetadata")
    if not toolsName or not metadata then return end
    local value=PlainText(metadata(toolsName,"X-MangUI-Open-"..addon.name))
    if addon.key=="meetinghorn" and value=="system-meeting" and M.SystemMenu and M.SystemMenu.Click then
        return M.SystemMenu.Click,"meeting"
    end
    local command,args=value:match("^(/[%w_%-]+)%s*(.*)$")
    if not command then return end
    -- D4Lib handles /move in chat edit box hooks instead of SlashCmdList.
    if addon.key=="moveany" and command:lower()=="/move" then
        local button=_G.MinimapButton_D4Lib_LibDBIcon_MoveAny
        if button and type(button:GetScript("OnClick"))=="function" then
            return OpenMoveAny,button,value
        end
    end
    local upper=command:upper()
    local handler=hash_SlashCmdList and hash_SlashCmdList[upper]
    if type(handler)=="function" then return handler,args,value end
    for key,callback in pairs(SlashCmdList or {}) do
        local index=1
        local alias=_G["SLASH_"..key..index]
        while type(alias)=="string" do
            if alias:upper()==upper and type(callback)=="function" then return callback,args,value end
            index=index+1
            alias=_G["SLASH_"..key..index]
        end
    end
end

local function State(addon,routes)
    if addon.key=="dungeonsforever" then
        -- The client can register /df for its own slash command.
        local open=DF_NS and DF_NS.Open
        if type(open)=="function" then return "打开设置",open,nil,"/df" end
        local handler=SlashCmdList and SlashCmdList.DUNGEONSFOREVER
        if type(handler)=="function" then return "打开设置",handler,"","/df" end
    else
        local open,arg,label=BundleRoute(addon)
        if open then return "打开设置",open,arg,label end
    end
    local entry=addon.known
    if entry and entry.command then
        local handler=SlashCmdList and SlashCmdList[entry.handler]
        if type(handler)~="function" and hash_SlashCmdList then handler=hash_SlashCmdList[entry.command:upper()] end
        if type(handler)=="function" then
            local arg=entry.args or ""
            local command=arg~="" and entry.command.." "..arg or entry.command
            return "打开设置",handler,arg,command
        end
    end
    local route=routes[addon.key] or routes[addon.sortTitle]
    if route then return "打开设置",route.open,route.arg end
    return "无设置入口"
end

local function Description(addon)
    local language=M:EffectiveLanguage()
    local metadata=AddOnAPI("GetAddOnMetadata")
    local localized=metadata and PlainText(metadata(addon.name,"Notes-"..language)) or ""
    if localized=="" and metadata and language=="esMX" then
        localized=PlainText(metadata(addon.name,"Notes-esES"))
    end
    if localized~="" then return localized end
    local bundled=M:BundledAddonDescription(addon.key,language)
    if bundled then return bundled end
    return addon.notes~="" and addon.notes or M:T("插件未提供介绍。")
end
local authorTooltip
local function ShowAddonTip(owner,addon)
    local metadata=AddOnAPI("GetAddOnMetadata")
    if not toolsName or not metadata then return end
    -- Keep the locale within the key so the game does not treat it as a TOC locale suffix.
    local prefix="X-MangUI-Tip-"..M:EffectiveLanguage().."-"
    local note=PlainText(metadata(toolsName,prefix..addon.name))
    local title=PlainText(metadata(toolsName,prefix.."Title"))
    if note=="" then
        note=PlainText(metadata(toolsName,"X-MangUI-Tip-"..addon.name))
        title=PlainText(metadata(toolsName,"X-MangUI-Tip-Title"))
    end
    if note=="" then return end

    if not authorTooltip then
        authorTooltip=CreateFrame("GameTooltip","MangUIAddonAuthorTooltip",UIParent,"GameTooltipTemplate")
    end
    authorTooltip:SetOwner(owner,"ANCHOR_RIGHT")
    authorTooltip:SetText(title~="" and title or addon.title,1,.82,.38)
    authorTooltip:AddLine("by Nc",.7,.76,.82,true)
    authorTooltip:AddLine(note,.9,.93,.97,true)
    local font=M:InterfaceFontPath()
    local lines=authorTooltip:NumLines()
    for i=1,lines do
        local label=_G["MangUIAddonAuthorTooltipTextLeft"..i]
        if label then
            local _,size,flags=label:GetFont()
            label:SetFont(font,size,flags or "")
            if i==lines then label:SetSpacing(3) end
        end
    end
    authorTooltip:Show()
end
local function HideAddonTip(owner)
    if authorTooltip and authorTooltip:GetOwner()==owner then authorTooltip:Hide() end
end

local function CreateRow(panel,index)
    local W=M.Widgets
    local row=CreateFrame("Frame",nil,panel)
    local y=46+(index-1)*53
    row:SetPoint("TOPLEFT",153,-y);row:SetPoint("TOPRIGHT",-30,-y);row:SetHeight(48)
    local backdrop=row:CreateTexture(nil,"BACKGROUND")
    backdrop:SetAllPoints()
    row.logo=row:CreateTexture(nil,"ARTWORK")
    row.logo:SetSize(34,34);row.logo:SetPoint("LEFT",8,0)
    row.nameLabel=W.Label(row,"",14)
    row.nameLabel:SetPoint("TOPLEFT",50,-6)
    row.nameLabel:SetWordWrap(false);row.nameLabel:SetTextColor(.96,.88,.68)
    row.command=W.Label(row,"",11)
    row.command:SetPoint("LEFT",row.nameLabel,"RIGHT",7,0)
    row.command:SetTextColor(.63,.64,.66)
    row.command:SetWordWrap(false)
    row.description=W.Label(row,"",11)
    row.description:SetPoint("BOTTOMLEFT",50,7)
    row.description:SetPoint("RIGHT",row,"RIGHT",-103,0)
    row.description:SetWordWrap(false);row.description:SetTextColor(.77,.82,.87)
    row.action=W.Button(row,"打开设置",92,function()
        if InCombatLockdown() then M:Print("脱战后才能打开插件设置。");return end
        if not row.addon then return end
        local _,open,arg=State(row.addon,IndexSettings())
        if open and M:Safe("打开设置",open,arg) then panel:Hide() end
    end)
    row.action:SetPoint("RIGHT",-5,0)
    local function OnEnter(owner)
        if not row.addon then return end
        backdrop:SetColorTexture(.34,.47,.61,.35)
        ShowAddonTip(owner,row.addon)
    end
    local function OnLeave(owner)
        backdrop:SetColorTexture(.25,.33,.43,index%2==0 and .23 or .13)
        HideAddonTip(owner)
    end
    row.ResetHighlight=OnLeave
    row:EnableMouse(true)
    for _,region in ipairs({row,row.action}) do
        region:HookScript("OnEnter",OnEnter);region:HookScript("OnLeave",OnLeave);region:HookScript("OnHide",OnLeave)
        region:EnableMouseWheel(true)
        region:SetScript("OnMouseWheel",function(_,delta)
            panel.slider:SetValue(panel.slider:GetValue()-delta*3)
        end)
    end
    return row
end

local function RefreshRows(panel,index)
    index=math.floor(index+.5)
    for i,row in ipairs(panel.rows) do
        HideAddonTip(row);HideAddonTip(row.action)
        local addon=i<=panel.visibleRows and panel.addons[index+i]
        row.addon=addon
        if addon then
            if addon.atlas and C_Texture and C_Texture.GetAtlasInfo and C_Texture.GetAtlasInfo(addon.atlas) then
                row.logo:SetAtlas(addon.atlas)
            else row.logo:SetTexture(M:TextureFile(addon.icon)) end
            row.nameLabel:SetText(addon.title)
            row.description:SetText(Description(addon))
            local status,open,_,command=State(addon,panel.routes)
            row.command:SetText(command or "")
            row.command:SetShown(command~=nil)
            local nameWidth=row.nameLabel.GetUnboundedStringWidth and row.nameLabel:GetUnboundedStringWidth()
                or row.nameLabel:GetStringWidth()
            local reserved=command and row.command:GetStringWidth()+7 or 0
            local available=panel:GetWidth()-336
            row.nameLabel:SetWidth(math.max(1,math.min(math.ceil(nameWidth),available-reserved)))
            row.action:SetText(status)
            if open then row.action:Enable() else row.action:Disable() end
            row.ResetHighlight(row)
            row:Show()
        else
            row:Hide()
        end
    end
end

local allCategory={label="全部",color={1,.82,.38}}

local function SelectCategory(panel,category)
    panel.selectedCategory=category
    local addons=panel.byCategory[category]
    local query=panel.search:GetText():match("^%s*(.-)%s*$"):lower()
    if query~="" then
        local matches={}
        for _,addon in ipairs(addons) do
            if addon.sortTitle:sub(1,#query)==query then
                matches[#matches+1]=addon
            end
        end
        addons=matches
    end
    panel.addons=addons
    for _,button in ipairs(panel.categories) do
        button.selected:SetShown(button.category==category)
    end
    local maxScroll=math.max(0,#addons-panel.visibleRows)
    panel.count:SetText(tostring(#addons))
    panel.empty:SetShown(#addons==0)
    panel.slider:SetMinMaxValues(0,maxScroll)
    panel.slider:SetValue(0)
    panel.slider:SetShown(maxScroll>0)
    RefreshRows(panel,0)
end

local function CreateCategoryButton(panel,category)
    local button=CreateFrame("Button",nil,panel)
    button:SetWidth(132)
    local selected=button:CreateTexture(nil,"BACKGROUND")
    selected:SetAllPoints()
    selected:SetColorTexture(.45,.30,.12,.80)
    button.selected=selected
    button.category=category
    local hover=button:CreateTexture(nil,"HIGHLIGHT")
    hover:SetAllPoints()
    hover:SetColorTexture(.65,.57,.40,.16)
    local label=M.Widgets.Label(button,category.label,13)
    label:SetPoint("LEFT",9,0);label:SetPoint("RIGHT",-4,0)
    label:SetWordWrap(false)
    label:SetTextColor(unpack(category.color))
    button:SetScript("OnClick",function() SelectCategory(panel,category) end)
    return button
end

local function LayoutCategories(panel,addons)
    local groups={[allCategory]=addons}
    for _,addon in ipairs(addons) do
        local category=addon.category
        if not groups[category] then groups[category]={} end
        local group=groups[category]
        group[#group+1]=addon
    end
    panel.byCategory=groups
    local count=0
    for _,button in ipairs(panel.categories) do
        if groups[button.category] then count=count+1 end
    end
    local available=math.floor(UIParent:GetHeight()*.65)
    local visibleRows=math.min(#panel.rows,math.max(1,math.floor((available-52)/53)),math.max(1,#addons))
    panel.visibleRows=visibleRows
    local height=math.max(52+visibleRows*53,math.min(available,52+count*25))
    panel:SetHeight(height)
    panel.slider:SetHeight(visibleRows*53-10)
    local step=math.min(25,math.floor((height-52)/count))
    local offset=46
    for _,button in ipairs(panel.categories) do
        local visible=groups[button.category]~=nil
        button:SetShown(visible)
        if visible then
            button:ClearAllPoints()
            button:SetPoint("TOPLEFT",13,-offset)
            button:SetHeight(step-2)
            offset=offset+step
        end
    end
    SelectCategory(panel,allCategory)
end

local function OpenKeybindings(panel)
    if InCombatLockdown() then return end
    if Settings and Settings.OpenToCategory and Settings.KEYBINDINGS_CATEGORY_ID then
        panel:Hide()
        Settings.OpenToCategory(Settings.KEYBINDINGS_CATEGORY_ID)
    elseif KeyBindingFrame_LoadUI or KeyBindingFrame then
        if KeyBindingFrame_LoadUI then KeyBindingFrame_LoadUI() end
        if KeyBindingFrame then
            panel:Hide()
            ShowUIPanel(KeyBindingFrame)
        end
    end
end

local function CreatePanel(anchor)
    local W=M.Widgets
    local panel=W.Panel(anchor)
    panel:SetWidth(615);panel:SetFrameStrata("DIALOG")
    panel:SetClampedToScreen(true);panel:EnableMouse(true);panel:Hide()
    local title=W.Label(panel,"插件入口",16)
    title:SetPoint("TOPLEFT",17,-14);title:SetTextColor(1,.82,.38)
    M:FitLocaleText(title,132,10)
    local line=panel:CreateTexture(nil,"ARTWORK")
    line:SetPoint("TOPLEFT",14,-40);line:SetPoint("TOPRIGHT",-14,-40)
    line:SetHeight(1);line:SetColorTexture(.72,.56,.25,.5)
    panel.count=W.Label(panel,"",11);panel.count:SetPoint("TOPRIGHT",-16,-17)
    panel.count:SetTextColor(.73,.78,.85)
    local bindings=W.Button(panel,"快捷键绑定",125,function() OpenKeybindings(panel) end)
    bindings:SetPoint("TOPRIGHT",-60,-7)
    M:FitLocaleText(bindings:GetFontString(),115,9)
    local search=W.Edit(panel,240)
    search:SetPoint("TOPLEFT",157,-9)
    panel.search=search
    local placeholder=W.Label(search,"搜索",11)
    placeholder:SetPoint("LEFT",6,0)
    placeholder:SetTextColor(.55,.60,.67)
    search:SetScript("OnTextChanged",function(self,userInput)
        placeholder:SetShown(self:GetText()=="")
        if userInput and panel.selectedCategory then SelectCategory(panel,panel.selectedCategory) end
    end)
    search:SetScript("OnEnterPressed",function(self) self:ClearFocus() end)
    panel.empty=W.Label(panel,"当前没有可显示的插件。",13)
    panel.empty:SetPoint("TOPLEFT",157,-57)
    local divider=panel:CreateTexture(nil,"ARTWORK")
    divider:SetPoint("TOPLEFT",147,-46);divider:SetPoint("BOTTOMLEFT",147,9)
    divider:SetWidth(1);divider:SetColorTexture(.72,.56,.25,.25)
    panel.categories={CreateCategoryButton(panel,allCategory)}
    for _,category in ipairs(categories) do
        panel.categories[#panel.categories+1]=CreateCategoryButton(panel,category)
    end
    panel.rows={}
    for i=1,8 do panel.rows[i]=CreateRow(panel,i) end
    local slider=CreateFrame("Slider",nil,panel)
    slider:SetPoint("TOPRIGHT",-11,-48);slider:SetWidth(12)
    slider:SetOrientation("VERTICAL");slider:SetValueStep(1)
    if slider.SetObeyStepOnDrag then slider:SetObeyStepOnDrag(true) end
    slider:SetThumbTexture([[Interface\Buttons\UI-ScrollBar-Knob]])
    local thumb=slider:GetThumbTexture();if thumb then thumb:SetSize(16,22) end
    local track=slider:CreateTexture(nil,"BACKGROUND")
    track:SetAllPoints();track:SetColorTexture(.12,.15,.21,.8)
    panel.slider=slider
    slider:SetScript("OnValueChanged",function(_,value)RefreshRows(panel,value)end)
    panel:EnableMouseWheel(true)
    panel:SetScript("OnMouseWheel",function(_,delta) slider:SetValue(slider:GetValue()-delta*3) end)
    panel:SetScript("OnEvent",function(self)
        if not M.Compat.MouseOver(self) and (anchor==UIParent or not M.Compat.MouseOver(anchor)) then
            self:Hide()
        end
    end)
    panel:HookScript("OnShow",function(self) self:RegisterEvent("GLOBAL_MOUSE_DOWN") end)
    panel:HookScript("OnHide",function(self)
        self:UnregisterEvent("GLOBAL_MOUSE_DOWN")
        self.search:ClearFocus()
    end)
    if anchor~=UIParent then anchor:HookScript("OnHide",function()panel:Hide()end) end
    return panel
end

function B.ShowAddonLauncher(anchor)
    local panel=anchor.addonLauncher
    if panel and panel:IsShown() then return end
    if B.activeAddonLauncher and B.activeAddonLauncher~=panel then B.activeAddonLauncher:Hide() end
    local addons=LoadedAddOns()
    if not panel then panel=CreatePanel(anchor);anchor.addonLauncher=panel end
    GameTooltip:Hide()
    panel.routes=IndexSettings()
    panel.search:SetText("")
    LayoutCategories(panel,addons)
    panel:ClearAllPoints()
    if anchor==UIParent then panel:SetPoint("CENTER",UIParent,"CENTER")
    else panel:SetPoint("BOTTOMLEFT",anchor,"TOPLEFT",-9,14) end
    B.activeAddonLauncher=panel
    panel:Show()
end

function B.ToggleAddonLauncher()
    local panel=B.activeAddonLauncher
    if panel and panel:IsShown() then panel:Hide();return end
    local anchor=B.addonLauncherAnchor
    B.ShowAddonLauncher(anchor and anchor:IsVisible() and anchor or UIParent)
end

