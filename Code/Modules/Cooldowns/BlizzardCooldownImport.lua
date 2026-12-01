local _, M = ...
local S = M.PlayerSkillMonitor
local categories = {
    {key="Essential",label="重要技能冷却"},
    {key="Utility",label="效能技能冷却"},
    {key="TrackedBuff",label="追踪的增益效果"},
}
S.BlizzardCategories=categories

function S.SupportsBlizzardCooldowns()
    local api=C_CooldownViewer
    return M.Compat.interface==16001 and api and api.GetCooldownViewerCategorySet
        and api.GetCooldownViewerCooldownInfo and Enum and Enum.CooldownViewerCategory~=nil
end

local function SpellID(value)
    if M.Compat.Readable(value) and type(value) == "number" and value > 0 and value % 1 == 0 then
        return value
    end
end

local function BaseSpell(id)
    local getBase = C_Spell and C_Spell.GetBaseSpell
    if getBase then return SpellID(getBase(id)) or id end
    return id
end

local function ExistingCooldowns(group)
    local existing = {}
    for _, entry in ipairs(group.monitors) do
        if (entry.type == "cooldown" or entry.type == "blizzard") and entry.value ~= "" then
            local id = tonumber(entry.value)
            if not id then
                local _, resolved = M.PetBuffs.SpellInfo(entry.value)
                id = SpellID(resolved)
            end
            if SpellID(id) then existing[BaseSpell(id)] = true end
        end
    end
    return existing
end

local function ReadDisplayData()
    local settings = CooldownViewerSettings
    local provider = settings and settings.GetDataProvider and settings:GetDataProvider()
    if not provider or not provider.GetDisplayData
        or (provider.IsDirty and provider:IsDirty())
        or (provider.IsLayoutUpdateQueued and provider:IsLayoutUpdateQueued()) then return end
    -- Read only. The provider's ordered-list methods can rebuild the layout and notify the protected HUD.
    return provider:GetDisplayData()
end

local function CategoryEntries(key, order, readInfo, overrides, defaultLayout)
    local categoryID = Enum.CooldownViewerCategory[key]
    local existing = {}
    local entries, total = {}, 0
    for _, cooldownID in ipairs(order) do
        local info = readInfo(cooldownID)
        local override=overrides and overrides[cooldownID]
        local category=override and tonumber(override.category)
        local hiddenByDefault = defaultLayout and not category and info and info.flags and FlagsUtil and Enum.CooldownSetSpellFlags
            and FlagsUtil.IsSet(info.flags, Enum.CooldownSetSpellFlags.HideByDefault)
        if info and (category or info.category) == categoryID and info.isKnown == true
            and not hiddenByDefault and not (CDM_HIDE_INVISIBLE_ITEMS and info.isInvisible) then
            local base = SpellID(info.spellID)
            local id = SpellID(info.overrideSpellID) or base
            if id then
                total = total + 1
                local baseID, resolvedID = BaseSpell(base or id), BaseSpell(id)
                if not existing[baseID] and not existing[resolvedID] then
                    existing[baseID], existing[resolvedID] = true, true
                    local entry = S.NewEntry()
                    entry.type, entry.value, entry.blizzardCooldownID = "blizzard", tostring(base or id), cooldownID
                    entry.blizzardCategory=key
                    if key=="TrackedBuff" then entry.onlyMine=true end
                    entries[#entries + 1] = entry
                end
            end
        end
    end
    return entries, total
end

local function ReadCategoryCooldowns(key)
    key=key or "Essential"
    local category=Enum and Enum.CooldownViewerCategory
    if not category or category[key]==nil then return end
    local display = ReadDisplayData()
    if display and display.orderedCooldownIDs and #display.orderedCooldownIDs>0
        and type(display.cooldownInfoByID)=="table" and next(display.cooldownInfoByID)then
        return CategoryEntries(key, display.orderedCooldownIDs, function(id) return display.cooldownInfoByID[id] end)
    end
    local api = C_CooldownViewer
    if not api or not api.GetCooldownViewerCategorySet or not api.GetCooldownViewerCooldownInfo then return end
    local settings=CooldownViewerSettings
    local manager=settings and settings.GetLayoutManager and settings:GetLayoutManager()
    local provider=settings and settings.GetDataProvider and settings:GetDataProvider()
    if not manager or not manager:IsLoaded() or (provider and provider.IsLayoutUpdateQueued and provider:IsLayoutUpdateQueued())then return end
    local layout=manager:GetActiveLayout(false)
    local overrides, savedOrder
    if layout then
        if CooldownManagerLayout_GetClassAndSpecTag(layout)~=CooldownViewerUtil.GetCurrentClassAndSpecTag()then return end
        overrides=CooldownManagerLayout_GetCooldownInfo(layout,false)
        savedOrder=CooldownManagerLayout_GetOrderedCooldownIDs(layout)
    end
    local order,added={},{}
    local function Add(ids)
        for _,id in ipairs(ids or {})do
            if not added[id]then order[#order+1]=id;added[id]=true end
        end
    end
    local selected=api.GetCooldownViewerCategorySet(category[key],true)
    if not selected then return end
    Add(savedOrder)
    Add(selected)
    for _,key in ipairs({"Essential","Utility","TrackedBuff","TrackedBar","EquipSlotEssential","EquipSlotTracked","SpecAgnosticEssential","SpecAgnosticTracked"})do
        if category[key]~=nil then Add(api.GetCooldownViewerCategorySet(category[key],true))end
    end
    local infoByID={}
    for _,id in ipairs(order)do infoByID[id]=api.GetCooldownViewerCooldownInfo(id)end
    if #order>0 and not next(infoByID)then return end
    return CategoryEntries(key,order,function(id)return infoByID[id]end,overrides,true)
end

S.ReadBlizzardCooldowns=ReadCategoryCooldowns

function S.SyncBlizzardCooldowns(group,desired,key)
    key=key or "Essential"
    desired=desired or ReadCategoryCooldowns(key)
    if not desired then return end
    local current=group.monitors
    local manual,byCooldown={},{}
    local function Managed(entry)
        if entry.type=="blizzard" and (entry.blizzardCategory or "Essential")==key then return entry.blizzardCooldownID end
    end
    for _,entry in ipairs(current)do
        local id=Managed(entry)
        if id then byCooldown[id]=entry
        elseif entry.type~="blizzard" or not entry.blizzardCooldownID then manual[#manual+1]=entry end
    end
    local existing=ExistingCooldowns({monitors=manual})
    local ordered={}
    for _,entry in ipairs(desired)do
        local saved=byCooldown[entry.blizzardCooldownID]
        if saved or not existing[BaseSpell(tonumber(entry.value))]then
            ordered[#ordered+1]=saved or entry
        end
    end
    local kept,index={},1
    local placeholder=current[1]
    local replacePlaceholder=#current==1 and placeholder.type=="cooldown" and placeholder.value==""
        and (placeholder.shortcut or "")=="" and not placeholder.reverseDisplay and #ordered>0
    for _,entry in ipairs(current)do
        if Managed(entry) then
            if ordered[index] then kept[#kept+1]=ordered[index];index=index+1 end
        elseif not replacePlaceholder then kept[#kept+1]=entry end
    end
    for i=index,#ordered do kept[#kept+1]=ordered[i]end
    local changed=#kept~=#current
    for i,entry in ipairs(kept)do if entry~=current[i]then changed=true;break end end
    if changed then group.monitors=kept;M:Commit()end
    return true,changed
end

function S.GetBlizzardCooldownInfo(entry, id)
    if M.Compat.interface ~= 16001 or not id then return end
    local base = BaseSpell(id)
    if entry.blizzardCooldownID and C_CooldownViewer and C_CooldownViewer.GetCooldownViewerCooldownInfo then
        local info = C_CooldownViewer.GetCooldownViewerCooldownInfo(entry.blizzardCooldownID)
        if info and (info.spellID == id or info.spellID == base or info.overrideSpellID == id) then return info end
    end
    local display = ReadDisplayData()
    local byID = display and display.cooldownInfoByID
    for _, cooldownID in ipairs(display and display.orderedCooldownIDs or {}) do
        local info = byID and byID[cooldownID]
        if info and (info.spellID == id or info.spellID == base or info.overrideSpellID == id) then
            if C_CooldownViewer and C_CooldownViewer.GetCooldownViewerCooldownInfo then
                return C_CooldownViewer.GetCooldownViewerCooldownInfo(cooldownID) or info
            end
            return info
        end
    end
    -- A manually configured entry has no cooldown ID until it can be matched.
    -- The client API also works when the official layout has not been built.
    local api = C_CooldownViewer
    if api and api.GetCooldownViewerCategorySet and api.GetCooldownViewerCooldownInfo then
        for _, category in ipairs({Enum.CooldownViewerCategory.Essential, Enum.CooldownViewerCategory.Utility, Enum.CooldownViewerCategory.TrackedBuff}) do
            for _, cooldownID in ipairs(api.GetCooldownViewerCategorySet(category, false) or {}) do
                local info = api.GetCooldownViewerCooldownInfo(cooldownID)
                if info and (info.spellID == id or info.spellID == base or info.overrideSpellID == id) then return info end
            end
        end
    end
end

local function OpenBlizzardCooldownManager()
    if InCombatLockdown() then
        M:Print("战斗中暂不能修改布局，脱战后即可编辑。")
        return
    end

    local settings = CooldownViewerSettings
    if settings and settings.IsVisible then
        local ok, visible = pcall(function()
            if not settings:IsVisible() then
                if settings.ShowUIPanel then
                    settings:ShowUIPanel()
                elseif settings.TogglePanel then
                    settings:TogglePanel()
                end
            end
            return settings:IsVisible()
        end)
        if ok and M.Compat.Bool(visible) then
            if settings.Raise then pcall(settings.Raise,settings)end
            return
        end
    end

    local openChat = (ChatFrameUtil and ChatFrameUtil.OpenChat) or ChatFrame_OpenChat
    if openChat then openChat("/cdm") end
end

function S.AddBlizzardCooldownButton(panel, current, flush)
    if not S.SupportsBlizzardCooldowns() then return end
    local W=M.Widgets
    local buttonWidth=192
    local open=W.Button(panel,"打开冷却管理器",buttonWidth,OpenBlizzardCooldownManager)
    open:SetPoint("TOPLEFT",0,0)
    open:SetHoverTextColor(1,.82,0)
    W.SettingsSectionTitle(panel,"法术冷却导入",-44)
    panel.blizzardSyncChecks={}
    for index,category in ipairs(categories)do
        local key,label=category.key,category.label
        local button=W.Button(panel,category.label,buttonWidth,function()
            local group=current()
            if not group or not M:CanEdit() or not S.IsProfileBound(group.id) then return end
            flush()
            if current()~=group or not S.IsProfileBound(group.id) then return end
            local ok,ready=pcall(S.SyncBlizzardCooldowns,group,nil,key)
            if not ok or not ready then
                M:Print("暂时无法读取暴雪冷却设置，请打开暴雪冷却管理器后重试。")
                return
            end
            M:Print("暴雪冷却监控已同步。")
        end)
        W.SetControlTooltip(button,label,function()
            return M:SettingTooltip("blizzardGroupImport"):format(M:T(label))
        end)
        button:SetPoint("TOPLEFT",0,-58-(index-1)*34)
        button:SetHoverTextColor(1,.82,0)
        local check=W.Check(panel,"自动同步",function(enabled)
            local group=current()
            if not group then return end
            S.SetBlizzardSyncEnabled(enabled,key,group.id)
            panel.blizzardSyncChecks[key]:SetChecked(S.BlizzardSyncEnabled(key,group.id))
        end)
        W.SetControlTooltip(check,"自动同步",function()
            return M:SettingTooltip("blizzardGroupAutoSync"):format(M:T(label))
        end)
        check:SetPoint("LEFT",button,"RIGHT",12,0)
        panel.blizzardSyncChecks[key]=check
    end
    return open
end
