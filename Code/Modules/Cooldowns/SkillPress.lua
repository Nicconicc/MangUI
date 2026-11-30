local _,M=...
local P={}
M.PlayerSkillMonitor.PressFeedback=P
local groups={"playerSkillMonitor","playerSkillMonitor2"}
local actionCache,macroCache,hooked={},{},{}
local pendingMacro,installPending,primePending

local function Public(value)
    return not issecretvalue or not issecretvalue(value)
end
local function PositiveID(value)
    return Public(value) and type(value)=="number" and value>0 and value or nil
end
local function Safe(fn,...)
    if not fn then return end
    local ok,a,b=pcall(fn,...)
    if ok then return a,b end
end
local function MonitorGroup(id)
    return id=="playerSkillMonitor" or id=="playerSkillMonitor2"
end
local function Unindex(index,slot,id)
    local matches=id and index[id]
    if not matches then return end
    matches[slot]=nil
    if not next(matches)then index[id]=nil end
end
local function Index(index,slot,id)
    if not id then return end
    local matches=index[id]
    if not matches then matches={};index[id]=matches end
    matches[slot]=true
end
function P.UpdateSlot(object,slot)
    local index=object.pressSpells
    if not index then return end
    local entry=slot.entry
    local eligible=entry and entry.type~="equipment" and entry.type~="custom"
    local spell=eligible and PositiveID(slot.spellID) or nil
    local effect=eligible and PositiveID(slot.effectSpell) or nil
    if slot.pressSpell==spell and slot.pressEffect==effect then return end
    Unindex(index,slot,slot.pressSpell);Unindex(index,slot,slot.pressEffect)
    slot.pressSpell,slot.pressEffect=spell,effect
    Index(index,slot,spell);Index(index,slot,effect)
end
function P.Reindex(object)
    if not MonitorGroup(object.spec.parent)then return end
    object.pressSpells={}
    for _,slot in ipairs(object.skillIcons)do
        if slot.pressFlare then slot.pressFade:Stop();slot.pressFlare:Hide()end
        slot.pressSpell,slot.pressEffect=nil,nil
        P.UpdateSlot(object,slot)
    end
end

local function Flash(slot)
    local layer=slot.pressFlare
    if not layer then
        layer=CreateFrame("Frame",nil,slot)
        layer:SetAllPoints(slot.texture);layer:EnableMouse(false)
        local art=layer:CreateTexture(nil,"OVERLAY")
        art:SetAllPoints(layer);art:SetColorTexture(1,.97,.89,1);art:SetBlendMode("ADD")
        local fade=layer:CreateAnimationGroup()
        local alpha=fade:CreateAnimation("Alpha")
        alpha:SetFromAlpha(.44);alpha:SetToAlpha(0);alpha:SetDuration(.12)
        fade:SetScript("OnFinished",function()layer:Hide()end)
        slot.pressFlare,slot.pressFade,slot.pressArt=layer,fade,art
    end
    local level=slot:GetFrameLevel()+27
    if layer:GetFrameLevel()~=level then layer:SetFrameLevel(level)end
    local icon=slot.texture
    local mask=icon.GetNumMaskTextures and icon:GetNumMaskTextures()>0 and Safe(icon.GetMaskTexture,icon,1)
    if mask~=slot.pressMask then
        local art=slot.pressArt
        if slot.pressMask then Safe(art.RemoveMaskTexture,art,slot.pressMask)end
        if mask then Safe(art.AddMaskTexture,art,mask)end
        slot.pressMask=mask
    end
    slot.pressFade:Stop()
    layer:Show()
    slot.pressFade:Play()
end
local function LiveGroup(id)
    local view=M.live
    local group=view and view.byID and view.byID[id]
    local object=group and group.enabled~=false and view.nodes[id.."Icons"]
    if object and not object.removed and object.pressSpells and next(object.pressSpells)
        and object.frame:IsVisible()then return object end
end
local function PaintMatches(matches,skip,alsoSkip)
    if not matches then return end
    for slot in pairs(matches)do
        if slot.rowVisible and not (skip and skip[slot] or alsoSkip and alsoSkip[slot])then Flash(slot)end
    end
end
local function ShowSpell(id)
    if not id then return end
    local base=PositiveID(Safe(C_Spell and C_Spell.GetBaseSpell,id))
    local override=PositiveID(Safe(C_Spell and C_Spell.GetOverrideSpell or FindSpellOverrideByID,id))
    for _,group in ipairs(groups)do
        local object=LiveGroup(group)
        if object then
            local index=object.pressSpells
            local exact=index[id]
            local baseMatches=base~=id and index[base] or nil
            local overrideMatches=override~=id and override~=base and index[override] or nil
            PaintMatches(exact)
            PaintMatches(baseMatches,exact)
            PaintMatches(overrideMatches,exact,baseMatches)
        end
    end
end
local function ReadAction(action)
    local ok,kind,id=pcall(GetActionInfo,action)
    if ok and Public(kind) and Public(id)then
        local previous=actionCache[action]
        if not previous or previous.kind~=kind or previous.id~=id then
            actionCache[action]={kind=kind,id=id}
        end
    end
    local cached=actionCache[action]
    if cached then return cached.kind,cached.id end
end
local function MacroIndex(action)
    -- Some clients return a spell ID as the second value for macros.
    local name=Safe(GetActionText,action)
    local cached=actionCache[action]
    if Public(name) and type(name)=="string" then
        local index=PositiveID(Safe(GetMacroIndexByName,name))
        if cached and index then cached.macroIndex=index end
        return index
    end
    return cached and cached.macroIndex
end
local function SimpleMacroSpell(index)
    if not index then return end
    if macroCache[index]~=nil then return macroCache[index] or nil end
    if InCombatLockdown()then return end
    local body=Safe(GetMacroBody,index)
    if not Public(body) or type(body)~="string"then return end
    local spell
    for line in body:gmatch("[^\r\n]+")do
        line=line:match("^%s*(.-)%s*$")
        if line~="" and line:sub(1,1)~="#" then
            local name=line:match("^/[cC][aA][sS][tT]%s+([^%[%];,]+)$")
            if spell or not name then macroCache[index]=false;return end
            local _,resolved=M.PetBuffs.SpellInfo(name)
            spell=PositiveID(resolved)
            if not spell then macroCache[index]=false;return end
        end
    end
    macroCache[index]=spell or false
    return spell
end
local function Press(button,withButtonAction)
    if not button or not (LiveGroup(groups[1]) or LiveGroup(groups[2]))then return end
    pendingMacro=nil
    local kind,id
    if withButtonAction then kind,id=Safe(button.GetAction,button)end
    if not Public(kind)then kind=nil end
    if kind==nil or kind=="action" then
        local action=PositiveID(id) or PositiveID(button.action)
            or PositiveID(Safe(button.GetAttribute,button,"action"))
            or PositiveID(Safe(ActionButton_GetPagedID,button))
        if not action then return end
        local actionKind,actionID=ReadAction(action)
        kind,id=actionKind,actionID
        if kind=="macro" then id=MacroIndex(action)end
    end
    if kind=="spell" then ShowSpell(PositiveID(id))
    elseif kind=="macro" then
        local spell=SimpleMacroSpell(PositiveID(id))
        if spell then ShowSpell(spell)
        else pendingMacro=GetTime()+.85 end
    end
end
local function Install()
    if InCombatLockdown()then installPending=true;return end
    installPending=nil
    if not hooked.native and hooksecurefunc then
        if type(TryUseActionButton)=="function"then
            hooksecurefunc("TryUseActionButton",function(button,down)
                if down==true then Press(button)end
            end)
            hooked.native=true
        elseif type(ActionButtonDown)=="function"then
            hooksecurefunc("ActionButtonDown",function(id)
                if not PositiveID(id) or Safe(C_PetBattles and C_PetBattles.IsInBattle)==true then return end
                Press(Safe(GetActionButtonForID,id) or _G["ActionButton"..id])
            end)
            if type(MultiActionButtonDown)=="function"then
                hooksecurefunc("MultiActionButtonDown",function(name,id)
                    if not Public(name) or type(name)~="string" or not PositiveID(id)then return end
                    local bar=_G[name]
                    Press(bar and bar.actionButtons and bar.actionButtons[id] or _G[name.."Button"..id])
                end)
            end
            hooked.native=true
        end
    end
    for i=1,180 do
        local button=_G["BT4Button"..i]
        if button and not hooked[button] then
            button:HookScript("PreClick",function(self,mouseButton,down)
                if mouseButton=="Keybind" and down~=false then Press(self,true)end
            end)
            hooked[button]=true
        end
    end
end
local function Prime(action)
    if InCombatLockdown()then actionCache[action]=nil;primePending=true;return end
    local kind=ReadAction(action)
    if kind=="macro" then SimpleMacroSpell(MacroIndex(action))end
end
local function PrimeAll()
    if InCombatLockdown()then primePending=true;return end
    primePending=nil
    for action=1,180 do Prime(action)end
end
local watcher=CreateFrame("Frame")
for _,event in ipairs({"PLAYER_ENTERING_WORLD","ADDON_LOADED","ACTIONBAR_SLOT_CHANGED","UPDATE_MACROS","PLAYER_REGEN_ENABLED"})do
    watcher:RegisterEvent(event)
end
watcher:RegisterUnitEvent("UNIT_SPELLCAST_START","player")
watcher:RegisterUnitEvent("UNIT_SPELLCAST_CHANNEL_START","player")
watcher:RegisterUnitEvent("UNIT_SPELLCAST_SUCCEEDED","player")
watcher:SetScript("OnEvent",function(_,event,arg,_,spellID)
    if event=="ADDON_LOADED" then
        if arg=="Bartender4" or arg=="Blizzard_ActionBar"then Install()end
    elseif event=="PLAYER_ENTERING_WORLD" then
        Install();PrimeAll()
    elseif event=="PLAYER_REGEN_ENABLED" then
        if installPending then Install()end
        if primePending then PrimeAll()end
    elseif event=="UPDATE_MACROS" then
        macroCache={}
        PrimeAll()
    elseif event=="ACTIONBAR_SLOT_CHANGED" then
        if PositiveID(arg)then Prime(arg)
        elseif not InCombatLockdown()then PrimeAll()
        else actionCache={};primePending=true end
    elseif pendingMacro and arg=="player" then
        local untilTime=pendingMacro
        pendingMacro=nil
        if GetTime()<=untilTime then ShowSpell(PositiveID(spellID))end
    end
end)
