local _, M = ...
local W, P = M.Widgets, M.Packages
local Skin = M.EditorInternals.DesignerSkin

local function Heading(panel,text,y)
    local marker=Skin.Solid(panel,"ARTWORK",Skin.accent)
    marker:SetSize(3,16)
    marker:SetPoint("TOPLEFT",24,-y-2)
    local title=W.Label(panel,text,18)
    title:SetPoint("TOPLEFT",36,-y)
    local divider=Skin.Solid(panel,"ARTWORK",{.34,.34,.37,.75})
    divider:SetHeight(1)
    divider:SetPoint("LEFT",title,"RIGHT",14,0)
    divider:SetPoint("RIGHT",panel,"TOPRIGHT",-24,-y-10)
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
    local core=row.key=="Core"
    local active=core or P.active[row.key]==true
    local found=active
    if not core and info then
        local ok,name=pcall(info,row.addon)
        found=found or (ok and name~=nil and name~=false)
    end
    local version=not core and found and metadata and metadata(row.addon,"Version")
    local requiredAPI=not core and found and metadata and metadata(row.addon,"X-MangUI-API")
    local incompatible=not core and found and metadata and requiredAPI~=P.api
    if core then
        row.version:SetText("V"..M.version)
        row.date:SetText(M.optionsTitle:match("%d%d%d%d/%d%d/%d%d"))
    else
        local release
        if found then
            for _,entry in ipairs(M.ReleaseNotes.modules[row.key]) do
                if not version or tostring(entry[1])==tostring(version) then
                    release=entry
                    break
                end
            end
        end
        row.version:SetText(version and "V"..version or release and "V"..release[1] or "—")
        row.date:SetText(release and release[2] or "—")
    end
    M:FitLocaleText(row.version,66,9)
    M:FitLocaleText(row.date,96,9)
    local enabled,character
    if core then enabled=true
    elseif found then enabled,character=EnableState(row.addon) end
    local loaded=api.IsAddOnLoaded or IsAddOnLoaded
    local running=active or (found and loaded and loaded(row.addon)) or false
    local pending=enabled~=nil and running~=enabled and (running or not incompatible)
    local state
    if not found then state="未安装"
    elseif incompatible then state="版本不兼容"
    elseif pending then state="等待重载"
    elseif active then state="已加载"
    elseif enabled==false then state="已禁用"
    else state="未加载" end
    row.state:SetText(state)
    M:FitLocaleText(row.state,110,9)
    local attention=state=="等待重载"
    local stateColor=incompatible and {.96,.45,.48,1}
        or attention and {.96,.77,.42,1} or Skin.muted
    row.state:SetTextColor(unpack(stateColor))
    local indicator=state=="已加载" and {.40,.76,.56,1}
        or (incompatible or attention) and stateColor or {.49,.51,.55,1}
    Skin.Tint(row.light,indicator)
    local change=enabled and (api.DisableAddOn or DisableAddOn) or (api.EnableAddOn or EnableAddOn)
    row.change=nil
    if character and enabled~=nil and (not incompatible or enabled) then row.change=change end
    row.character=character
    row.addonEnabled=enabled
    Skin.Tint(row.switch,enabled and (core or row.change) and Skin.accent or {.28,.29,.32,1})
    row.thumb:ClearAllPoints()
    row.thumb:SetPoint(enabled and "RIGHT" or "LEFT",row.toggle,enabled and "RIGHT" or "LEFT",enabled and -3 or 3,0)
    row.toggle:SetAlpha(row.change and 1 or .55)
    row:SetEnabled(row.change~=nil)
    row:SetAlpha(found and 1 or .62)
    return pending, found and active and not incompatible
end

function M.EditorInternals.BuildOverview(e)
    local panel=e.modePanel
    local hasModules=next(e.tabs)~=nil
    if hasModules then Heading(panel,"界面模式",17) end
    local function Move()
        if not InCombatLockdown() then M:StartUnlockedMoveMode() end
    end
    e.unlockMove=Skin.Button(panel,"解锁移动模式",206,35,Move,"lock")
    e.unlockMove:SetPoint("TOP",0,-224)
    e.unlockMove:SetShown(hasModules)
    local lock=CreateFrame("Button",nil,e.window)
    e.moveShortcut=lock
    lock:SetSize(23,23)
    lock:SetPoint("TOPRIGHT",-34,-5)
    lock:SetFrameLevel(e.window:GetFrameLevel()+15)
    Skin.Icon(lock,"lock",18,{.86,.79,.69,1}):SetPoint("CENTER")
    lock:SetHighlightTexture("Interface\\Buttons\\UI-Listbox-Highlight2","ADD")
    lock:SetScript("OnClick",Move)
    lock:SetShown(hasModules)
    local function MoveTip() return M:T("拖动已启用的模块调整位置，按 Esc 完成。") end
    W.SetControlTooltip(lock,"解锁移动模式",MoveTip)
    W.SetControlTooltip(e.unlockMove,"解锁移动模式",MoveTip)

    local labels={"MangUI 核心","框体模块","监控模块","辅助模块","首领模块","职业语音模块"}
    local rowHeight=39
    local top=hasModules and 284 or 33
    Heading(panel,"功能模块",top)
    local box=CreateFrame("Frame",nil,panel)
    box:SetPoint("TOPLEFT",24,-top-35)
    box:SetPoint("TOPRIGHT",-24,-top-35)
    box:SetHeight(#labels*rowHeight)
    local reloadHint="模块开关将在重载界面后生效"
    local downloadHint="如果以上模块未能正确加载，请前往插件平台手动下载；模块开关将在重载界面后生效"
    local note=W.Label(panel,reloadHint,12)
    note:SetPoint("TOPLEFT",box,"BOTTOMLEFT",0,-17)
    note:SetTextColor(unpack(Skin.muted))
    note:SetJustifyH("LEFT")
    note:SetWordWrap(true)
    local reload=Skin.Button(panel,"重载界面",132,33,function()
        if InCombatLockdown() then return end
        if M.commitRefreshToken then M:FlushCommit() end
        if C_UI and C_UI.Reload then C_UI.Reload() else ReloadUI() end
    end)
    e.reloadModules=reload
    reload:SetPoint("TOPRIGHT",box,"BOTTOMRIGHT",0,-10)
    note:SetPoint("TOPRIGHT",reload,"TOPLEFT",-18,-7)
    W.SetControlTooltip(reload,"重载界面",function()return M:T("模块开关将在重载界面后生效")end)
    local rows={}
    e.packageRows=rows
    local function Refresh()
        local pending, allLoaded=false,true
        for _,row in ipairs(rows) do
            local rowPending, loaded=ReadPackage(row)
            pending=pending or rowPending
            allLoaded=allLoaded and loaded
        end
        note:SetText(allLoaded and reloadHint or downloadHint)
        reload:SetEnabled(pending)
        reload:SetAlpha(pending and 1 or .55)
    end
    local function Toggle(row)
        if InCombatLockdown() or not row.change then return end
        local old=row.addonEnabled
        local ok=pcall(row.change,row.addon,row.character)
        Refresh()
        if not ok or old==row.addonEnabled then M:Print(M:T("请在插件列表中修改启用状态。")) end
    end
    for i,title in ipairs(labels) do
        local group=P.groups[i-1]
        local row=CreateFrame("Button",nil,box)
        rows[i]=row
        row.key=group and group.key or "Core"
        row.title=title
        row.addon=group and "MangUI_"..row.key or M.name
        row:SetHeight(rowHeight)
        row:SetPoint("TOPLEFT",box,"TOPLEFT",0,-(i-1)*rowHeight)
        row:SetPoint("TOPRIGHT",box,"TOPRIGHT",0,-(i-1)*rowHeight)
        local divider=Skin.Solid(row,"ARTWORK",{.30,.31,.33,.8})
        divider:SetHeight(1)
        divider:SetPoint("BOTTOMLEFT")
        divider:SetPoint("BOTTOMRIGHT")
        Skin.Icon(row,row.key,20):SetPoint("LEFT",10,0)
        local name=W.Label(row,title,13)
        name:SetPoint("LEFT",40,0)
        M:FitLocaleText(name,117,10)
        local displayName=row.addon:gsub("_"," ")
        local addonName=W.Label(row,displayName,12)
        addonName:SetPoint("LEFT",170,0)
        addonName:SetJustifyH("LEFT")
        addonName:SetTextColor(unpack(Skin.muted))
        M:FitLocaleText(addonName,124,10)
        row.version=W.Label(row,"",12)
        row.version:SetPoint("RIGHT",-344,0)
        row.version:SetJustifyH("RIGHT")
        row.version:SetTextColor(unpack(Skin.muted))
        row.date=W.Label(row,"",12)
        row.date:SetPoint("RIGHT",-236,0)
        row.date:SetJustifyH("RIGHT")
        row.date:SetTextColor(unpack(Skin.muted))
        row.state=W.Label(row,"",13)
        row.state:SetPoint("RIGHT",-65,0)
        row.state:SetJustifyH("RIGHT")
        local light=CreateFrame("Frame",nil,row)
        light:SetSize(6,6)
        light:SetPoint("RIGHT",-419,0)
        row.light=Skin.Rounded(light,3,0,"BACKGROUND",0,Skin.muted)
        local toggle=CreateFrame("Frame",nil,row)
        toggle:SetSize(35,18)
        toggle:SetPoint("RIGHT",-7,0)
        row.toggle=toggle
        row.switch=Skin.Rounded(toggle,9,0,"BACKGROUND",0,{.28,.29,.32,1})
        row.thumb=CreateFrame("Frame",nil,toggle)
        row.thumb:SetSize(12,12)
        Skin.Rounded(row.thumb,6,0,"BACKGROUND",0,Skin.text)
        if group then row:SetScript("OnClick",Toggle) end
        local hover=Skin.Solid(row,"BACKGROUND",{1,1,1,.037})
        hover:SetAllPoints()
        hover:Hide()
        row:SetScript("OnEnter",function() hover:Show() end)
        row:SetScript("OnLeave",function() hover:Hide() end)
        if group then
            W.SetControlTooltip(row,title,function()
                local lines={M:T("切换当前角色的插件启用状态，重载后生效。")}
                for _,id in ipairs(group.ids) do
                    local node=M.byID[id]
                    if node and node.label then lines[#lines+1]=M:T(node.label) end
                end
                return table.concat(lines,"\n")
            end)
        else
            W.SetControlTooltip(row,title)
        end
    end
    M.ReleaseNotes.Attach(e,hasModules)
    panel:HookScript("OnShow",Refresh)
    panel:RegisterEvent("ADDON_LOADED")
    panel:SetScript("OnEvent",function()
        if panel:IsVisible() then Refresh() end
    end)
    Refresh()
end
