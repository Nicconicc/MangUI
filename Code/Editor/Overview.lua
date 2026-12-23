local _, M = ...
local W, P = M.Widgets, M.Packages
local atlas = M.ART.."UI\\Overview.tga"

local function Region(texture,x,y,w,h)
    texture:SetTexCoord((x+.5)/512,(x+w-.5)/512,(y+.5)/256,(y+h-.5)/256)
end

local function Art(parent,x,y,w,h,width,height)
    local texture=parent:CreateTexture(nil,"ARTWORK")
    texture:SetTexture(atlas)
    texture:SetSize(width,height)
    Region(texture,x,y,w,h)
    return texture
end

local function Heading(panel,text,y)
    local title=W.Label(panel,text,18)
    title:SetTextColor(1,.81,.35)
    title:SetPoint("TOP",0,-y)
    M:FitLocaleText(title,260,11)
    local left=Art(panel,0,194,509,24,300,14)
    left:SetPoint("LEFT",panel,"TOPLEFT",18,-y-10)
    left:SetPoint("RIGHT",title,"LEFT",-14,0)
    local right=Art(panel,0,194,509,24,300,14)
    right:SetTexCoord(508/512,1/512,195/256,217/256)
    right:SetPoint("LEFT",title,"RIGHT",14,0)
    right:SetPoint("RIGHT",panel,"TOPRIGHT",-18,-y-10)
end

local function DecoratedButton(panel,text,width,height,red,click)
    local button=CreateFrame("Button",nil,panel)
    button:SetSize(width,height)
    local x1,x2,edge,h=0,94,86,70
    if red then x1,x2,edge,h=190,240,43,62 end
    local cap=math.floor(height*edge/h)
    local left=Art(button,x1,120,edge,h,cap,height)
    local right=Art(button,x2+3,120,edge,h,cap,height)
    left:SetPoint("LEFT")
    right:SetPoint("RIGHT")
    local mid=Art(button,x1+edge-5,120,5,h,width-2*cap,height)
    mid:SetPoint("LEFT",left,"RIGHT")
    local label=W.Label(button,text,18)
    label:SetPoint("CENTER",red and 0 or 14,0)
    M:FitLocaleText(label,width-(red and 60 or 96),11)
    if not red then
        label:SetTextColor(1,.89,.62)
        local lock=Art(button,386,0,43,42,26,26)
        lock:SetPoint("RIGHT",label,"LEFT",-10,0)
    end
    button:SetHighlightTexture("Interface\\Buttons\\UI-Listbox-Highlight2","ADD")
    button:SetScript("OnClick",click)
    return button
end

local function EnableState(name)
    if C_AddOns and C_AddOns.GetAddOnEnableState then
        local character=UnitGUID("player") or UnitName("player")
        local ok,value=pcall(C_AddOns.GetAddOnEnableState,name,character)
        if ok and type(value)=="number" then return value>0,character end
        character=UnitName("player")
        return C_AddOns.GetAddOnEnableState(name,character)>0,character
    end
    if GetAddOnEnableState then
        local character=UnitName("player")
        return GetAddOnEnableState(character,name)>0,character
    end
end

local function ReadPackage(row)
    local api=C_AddOns or {}
    local info=api.GetAddOnInfo or GetAddOnInfo
    local metadata=api.GetAddOnMetadata or GetAddOnMetadata
    local active=P.active[row.key]==true
    local found=active
    if info then
        local ok,name=pcall(info,row.addon)
        found=found or (ok and name~=nil and name~=false)
    end
    local version=found and metadata and metadata(row.addon,"Version")
    row.version:SetText(version and "V"..version or active and "V"..M.version or "—")
    M:FitLocaleText(row.version,126,9)
    local enabled,character
    if found then enabled,character=EnableState(row.addon) end
    local loaded=api.IsAddOnLoaded or IsAddOnLoaded
    local running=active or (found and loaded and loaded(row.addon)) or false
    local incompatible=found and version and tostring(version)~=M.version
    local pending=enabled~=nil and running~=enabled and (running or not incompatible)
    local state
    if not found then state="未安装"
    elseif incompatible then state="版本不兼容"
    elseif pending then state="等待重载"
    elseif active then state="已加载"
    elseif enabled==false then state="已禁用"
    else state="未加载" end
    row.state:SetText(state)
    M:FitLocaleText(row.state,168,9)
    local gold=state=="等待重载"
    row.state:SetTextColor(1,incompatible and .34 or gold and .8 or 1,incompatible and .28 or gold and .36 or 1)
    Region(row.light,state=="已加载" and 372 or gold and 410 or 448,66,34,34)
    row.light:SetVertexColor(1,incompatible and .2 or 1,incompatible and .2 or 1)
    local change=enabled and (api.DisableAddOn or DisableAddOn) or (api.EnableAddOn or EnableAddOn)
    row.change=nil
    if character and enabled~=nil and (not incompatible or enabled) then row.change=change end
    row.character=character
    row.enabled=enabled
    Region(row.switch,not row.change and 208 or enabled and 0 or 104,66,101,50)
    row:SetEnabled(row.change~=nil)
    row:SetAlpha(found and 1 or .62)
    return pending
end

function M.EditorInternals.BuildOverview(e)
    local panel=e.modePanel
    panel:SetBackdropColor(.068,.065,.08,.96)
    local hasModules=next(e.tabs)~=nil
    if hasModules then Heading(panel,"界面模式",9) end
    local function Move()
        if not InCombatLockdown() then M:StartUnlockedMoveMode() end
    end
    e.unlockMove=DecoratedButton(panel,"解锁移动模式",296,44,false,Move)
    e.unlockMove:SetPoint("TOP",0,-220)
    e.unlockMove:SetShown(hasModules)
    local lock=CreateFrame("Button",nil,e.window)
    e.moveShortcut=lock
    lock:SetSize(27,27)
    lock:SetPoint("TOPRIGHT",-34,-1)
    lock:SetFrameLevel(e.window:GetFrameLevel()+15)
    Art(lock,332,0,50,51,27,27):SetPoint("CENTER")
    lock:SetHighlightTexture("Interface\\Buttons\\UI-Listbox-Highlight2","ADD")
    lock:SetScript("OnClick",Move)
    lock:SetShown(hasModules)
    local function MoveTip() return M:T("拖动已启用的模块调整位置，按 Esc 完成。") end
    W.SetControlTooltip(lock,"解锁移动模式",MoveTip)
    W.SetControlTooltip(e.unlockMove,"解锁移动模式",MoveTip)

    local top=hasModules and 278 or 107
    Heading(panel,"功能模块",top)
    local box=W.Panel(panel)
    box:SetPoint("TOPLEFT",14,-top-30)
    box:SetSize(764,324)
    box:SetBackdropColor(.065,.064,.075,.9)
    local note=W.Label(box,"模块开关将在重载界面后生效",14)
    note:SetPoint("BOTTOMLEFT",18,32)
    note:SetTextColor(1,.8,.44)
    M:FitLocaleText(note,516,10)
    local reload=DecoratedButton(box,"重载界面",178,40,true,function()
        if InCombatLockdown() then return end
        if M.commitRefreshToken then M:FlushCommit() end
        if C_UI and C_UI.Reload then C_UI.Reload() else ReloadUI() end
    end)
    e.reloadModules=reload
    reload:SetPoint("BOTTOMRIGHT",-16,20)
    W.SetControlTooltip(reload,"重载界面",function()return M:T("模块开关将在重载界面后生效")end)
    local rows={}
    e.packageRows=rows
    local function Refresh()
        local pending=false
        for _,row in ipairs(rows) do
            if ReadPackage(row) then pending=true end
        end
        reload:SetEnabled(pending)
        reload:SetAlpha(pending and 1 or .55)
    end
    local function Toggle(row)
        if InCombatLockdown() or not row.change then return end
        local old=row.enabled
        local ok=pcall(row.change,row.addon,row.character)
        Refresh()
        if not ok or old==row.enabled then M:Print(M:T("请在插件列表中修改启用状态。")) end
    end
    local labels={"框体模块","监控模块","辅助模块","首领模块","职业语音模块"}
    for i,title in ipairs(labels) do
        local group=P.groups[i]
        local row=CreateFrame("Button",nil,box)
        rows[i]=row
        row.key=group and group.key or "ClassVoice"
        row.addon="MangUI_"..row.key
        row:SetSize(748,47)
        row:SetPoint("TOPLEFT",8,-8-(i-1)*47)
        local fill=row:CreateTexture(nil,"BACKGROUND")
        fill:SetAllPoints()
        fill:SetColorTexture(.23,.23,.26,i%2==1 and .62 or .28)
        Art(row,(i-1)*66,0,64,64,39,39):SetPoint("LEFT",15,0)
        local name=W.Label(row,title,16)
        name:SetPoint("LEFT",76,0)
        M:FitLocaleText(name,238,10)
        row.version=W.Label(row,"",15)
        row.version:SetPoint("LEFT",330,0)
        row.light=Art(row,448,66,34,34,22,22)
        row.light:SetPoint("LEFT",466,0)
        row.state=W.Label(row,"",15)
        row.state:SetPoint("LEFT",494,0)
        row.switch=Art(row,208,66,101,50,66,33)
        row.switch:SetPoint("RIGHT",-18,0)
        row:SetScript("OnClick",Toggle)
        row:SetHighlightTexture("Interface\\Buttons\\UI-Listbox-Highlight2","ADD")
        W.SetControlTooltip(row,title,function()
            local lines={M:T("切换当前角色的插件启用状态，重载后生效。")}
            if group then
                for _,id in ipairs(group.ids) do
                    local node=M.byID[id]
                    if node and node.label then lines[#lines+1]=M:T(node.label) end
                end
            end
            return table.concat(lines,"\n")
        end)
    end
    panel:HookScript("OnShow",Refresh)
    panel:RegisterEvent("ADDON_LOADED")
    panel:SetScript("OnEvent",function()
        if panel:IsVisible() then Refresh() end
    end)
    Refresh()
end
