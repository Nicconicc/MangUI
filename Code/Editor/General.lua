local _,M=...
local W=M.Widgets
local archiveCVar="overrideArchive"
local function ArchiveSetting()
    local get=C_CVar and C_CVar.GetCVar or GetCVar
    if not get then return end
    local ok,value=pcall(get,archiveCVar)
    if ok then return value end
end
local function SetArchiveSetting(check)
    local value=check:GetChecked() and "0" or "1"
    local set=C_CVar and C_CVar.SetCVar or SetCVar
    if set then pcall(set,archiveCVar,value) end
    local current=ArchiveSetting()
    check:SetChecked(current=="0")
    if current==value then
        M:Print("反和谐设置已更新，请退出并重新启动游戏。")
    else
        M:Print('客户端未接受此设置。退出游戏后，可在 WTF\\Config.wtf 中设置 SET overrideArchive "'..value..'"。')
    end
end
local groundDensityCVar="groundEffectDensity"
local maximumGroundDensity="256"
local function GroundDensity()
    local get=C_CVar and C_CVar.GetCVar or GetCVar
    if not get then return end
    local ok,value=pcall(get,groundDensityCVar)
    if ok then return value end
end
local function SetGroundDensity(value)
    local set=C_CVar and C_CVar.SetCVar or SetCVar
    if not set then return false end
    local ok=pcall(set,groundDensityCVar,value)
    return ok and tonumber(GroundDensity())==tonumber(value)
end
function M:ApplyGroundDensity()
    if self.db and self.db.maxGroundDensity then
        SetGroundDensity(maximumGroundDensity)
    end
end
local function ToggleGroundDensity(check)
    local db=M.db
    local current=GroundDensity()
    if check:GetChecked() then
        if tonumber(current) and SetGroundDensity(maximumGroundDensity) then
            db.previousGroundDensity=current
            db.maxGroundDensity=true
        end
    elseif tonumber(current)~=tonumber(maximumGroundDensity)
        or not db.previousGroundDensity or SetGroundDensity(db.previousGroundDensity) then
        db.maxGroundDensity=false
        db.previousGroundDensity=nil
    end
    check:SetChecked(db.maxGroundDensity)
end
local backdrop={bgFile="Interface\\ChatFrame\\ChatFrameBackground",edgeFile="Interface\\Tooltips\\UI-Tooltip-Border",
    tile=true,tileSize=16,edgeSize=16,insets={left=3,right=3,top=5,bottom=3}}
local function Label(parent,text,template)
    local label=parent:CreateFontString(nil,"OVERLAY",template or "GameFontHighlight")
    M:BindText(label);label:SetText(text);return label
end
local function Button(parent,text,width,height,callback)
    local button=W.Button(parent,text,width,callback);button:SetHeight(height)
    button:SetHoverTextColor(1,.82,0);return button
end
local function Section(parent,text,y,height)
    local area=CreateFrame("Frame",nil,parent,"BackdropTemplate")
    area:SetPoint("TOPLEFT",4,y-18);area:SetPoint("TOPRIGHT",-4,y-18);area:SetHeight(height)
    area:SetFrameLevel(math.max(0,parent:GetFrameLevel()-1));area:SetBackdrop(backdrop)
    area:SetBackdropColor(.12,.12,.13,.75);area:SetBackdropBorderColor(.34,.34,.36,.9)
    local title=Label(parent,text);title:SetTextColor(1,.82,0);title:SetPoint("BOTTOMLEFT",area,"TOPLEFT",3,2)
    return area
end
function M:RefreshOtherSettings()
    local panel=self.general
    if not panel then return end
    local selected=self:EffectiveLanguage()
    local caption="English"
    for _,option in ipairs(self.languageOptions)do if option.code==selected then caption=option.label;break end end
    UIDropDownMenu_SetSelectedValue(panel.language,selected)
    UIDropDownMenu_SetText(panel.language,caption)
    local dropdownText=panel.language.Text or _G[panel.language:GetName().."Text"]
    if dropdownText then self:SetLocaleLineHeight(dropdownText,18);self:ApplyLocaleFont(dropdownText,caption,true);self:FitLocaleText(dropdownText,330,9) end
    panel.minimapCheck:SetChecked(not self.db.minimap.hide)
    panel.cpuProfilerCheck:SetChecked(self.db.disableAddOnProfiler)
    panel.groundDensityCheck:SetChecked(self.db.maxGroundDensity)
    if panel.archiveCheck then panel.archiveCheck:SetChecked(ArchiveSetting()=="0") end
    panel.targetVisibilityCheck:SetChecked(self.db.hideWithoutTarget==true)
    panel.portrait3DCheck:SetChecked(self.db.portrait3D==true)
    panel.healthClassColorCheck:SetChecked(self.db.healthClassColor==true)
    panel.targetTooltipCheck:SetChecked(self.db.hideCombatTargetTooltip~=false)
    panel.uiScaleCheck:SetChecked(self.db.adapt4KUIScale==true)
    panel.globalFontCheck:SetChecked(self.db.useGlobalFont==true)
    panel.globalFontSelect:SetMedia(self.db.globalFontName,self.db.globalFontPath)
    panel.clientFontScale.updating=true
    panel.clientFontScale:SetValue(self.db.clientFontScale)
    panel.clientFontScale.updating=false
    panel.exportButton:SetText("导出配置");panel.importButton:SetText("导入配置")
end
function M:OpenGlobalFontPicker()
    if not self:CanEdit() then return end
    local anchor=self.general.globalFontSelect
    if anchor.menu then anchor.menu:Hide();anchor.menu=nil;return end
    local items=self:BundledFontChoices()
    local menu=W.MediaMenu(anchor,items,"font",self:ResolveFontPath(self.db.globalFontPath),function(item)
        M:SetGlobalFont(nil,item.path,item.name)
    end,self.db.globalFontName)
    anchor.menu=menu
    menu:HookScript("OnHide",function()if anchor.menu==menu then anchor.menu=nil end end)
end
function M:OpenGeneral()
    M.EditorUndo.Suspend()
    local editor=self.editor
    if not self.general then
        local panel=W.Panel(editor.window);self.general=panel;panel.controlPanelTextSize=12
        panel:SetBackdropColor(.12,.12,.13,.6)
        panel:SetPoint("TOPLEFT",14,-61);panel:SetPoint("BOTTOMRIGHT",-14,49)
        panel:SetFrameStrata("DIALOG");panel:SetFrameLevel(7000);panel:EnableMouse(true)
        local scroll,content=W.Scroll(panel)
        scroll:SetPoint("TOPLEFT",35,-16);scroll:SetPoint("BOTTOMRIGHT",-35,12)
        content:SetPoint("TOPLEFT")
        content:SetFrameLevel(panel:GetFrameLevel()+2)
        scroll:HookScript("OnSizeChanged",function(_,width)
            content:SetWidth(math.max(1,width))
        end)
        content:SetWidth(math.max(1,scroll:GetWidth()))
        scroll:EnableMouseWheel(true)
        scroll:SetScript("OnMouseWheel",function(frame,delta)
            local offset=frame:GetVerticalScroll()-delta*48
            frame:SetVerticalScroll(M.Clamp(offset,0,frame:GetVerticalScrollRange()))
        end)
        scroll:HookScript("OnVerticalScroll",function()
            CloseDropDownMenus()
            if panel.globalFontSelect and panel.globalFontSelect.menu then panel.globalFontSelect.menu:Hide() end
        end)
        Section(content,"系统",0,172)
        local row=CreateFrame("Frame",nil,content);row:SetSize(560,62);row:SetPoint("TOPLEFT",16,-30)
        local caption=Label(row,"语言版本");caption:SetTextColor(1,.82,0);caption:SetPoint("TOPLEFT",0,0)
        local dropdown=CreateFrame("Frame","MangUIUFLanguageDropdown",row,"UIDropDownMenuTemplate")
        dropdown:SetPoint("TOPLEFT",-15,-24);dropdown:SetSize(390,32)
        if dropdown.Button then W.SetControlTooltip(dropdown.Button,"语言版本","打开菜单选择选项。")end
        UIDropDownMenu_SetWidth(dropdown,360);UIDropDownMenu_JustifyText(dropdown,"RIGHT")
        UIDropDownMenu_Initialize(dropdown,function()
            for _,option in ipairs(M.languageOptions) do
                local code=option.code
                local info=UIDropDownMenu_CreateInfo();info.text=option.label
                info.value=code;info.checked=M.db.language==code
                info.tooltipTitle=option.label;info.tooltipText=M:T("选择此选项。")
                info.tooltipOnButton=true;info.tooltipWhileEnabled=true
                local fontName="MangUILanguageFont"..code
                local optionFont=_G[fontName]or CreateFont(fontName)
                optionFont:SetFont(M:LanguageFontPath(code),M:ClientInterfaceFontSize(12),"")
                info.fontObject=optionFont
                info.func=function()M:SetLanguage(code);CloseDropDownMenus()end
                UIDropDownMenu_AddButton(info)
            end
        end)
        panel.language=dropdown
        local check=CreateFrame("CheckButton",nil,content,"UICheckButtonTemplate")
        check:SetSize(28,28);check:SetPoint("TOPLEFT",12,-92)
        local text=Label(check,"显示小地图图标");text:SetPoint("LEFT",check,"RIGHT",5,0);text:SetTextColor(1,1,1)
        W.SetControlTooltip(check,text.localeSource,"勾选以启用此设置。")
        check:SetScript("OnClick",function(self)M.db.minimap.hide=not self:GetChecked();M:CreateMinimap()end)
        panel.minimapCheck=check
        local profilerCheck=CreateFrame("CheckButton",nil,content,"UICheckButtonTemplate")
        profilerCheck:SetSize(28,28);profilerCheck:SetPoint("TOPLEFT",12,-126)
        local profilerText=Label(profilerCheck,"关闭系统中CPU使用记录（降低性能）")
        W.SetControlTooltip(profilerCheck,profilerText.localeSource,"勾选以启用此设置。")
        profilerText:SetPoint("LEFT",profilerCheck,"RIGHT",5,0);profilerText:SetTextColor(1,1,1)
        profilerCheck:SetScript("OnClick",function(self)
            M.db.disableAddOnProfiler=not not self:GetChecked()
            M.CPUUsage.Restart(M.editor)
        end)
        panel.cpuProfilerCheck=profilerCheck
        local groundDensityCheck=CreateFrame("CheckButton",nil,content,"UICheckButtonTemplate")
        groundDensityCheck:SetSize(28,28)
        groundDensityCheck:SetPoint("TOPLEFT",12,-160)
        local groundDensityText=Label(groundDensityCheck,"最大化地面植被显示")
        W.SetControlTooltip(groundDensityCheck,groundDensityText.localeSource,"勾选以启用此设置。")
        groundDensityText:SetPoint("LEFT",groundDensityCheck,"RIGHT",5,0)
        groundDensityText:SetTextColor(1,1,1)
        groundDensityCheck:SetScript("OnClick",ToggleGroundDensity)
        panel.groundDensityCheck=groundDensityCheck
        local systemOffset=68
        local archiveRow=self:ClientLanguage()=="zhCN" and 34 or 0
        local displayOffset=systemOffset+archiveRow
        -- Include the full sharing section and leave room below its border.
        content:SetHeight(581+displayOffset)
        Section(content,"显示",-145-systemOffset,306+archiveRow)
        if archiveRow>0 then
            local archiveCheck=CreateFrame("CheckButton",nil,content,"UICheckButtonTemplate")
            archiveCheck:SetSize(28,28);archiveCheck:SetPoint("TOPLEFT",12,-175-systemOffset)
            local archiveText=Label(archiveCheck,"反和谐（重启游戏生效）")
        W.SetControlTooltip(archiveCheck,archiveText.localeSource,"勾选以启用此设置。")
            archiveText:SetPoint("LEFT",archiveCheck,"RIGHT",5,0);archiveText:SetTextColor(1,1,1)
            archiveCheck:SetScript("OnClick",SetArchiveSetting)
            panel.archiveCheck=archiveCheck
        end
        local visibility=CreateFrame("CheckButton",nil,content,"UICheckButtonTemplate")
        visibility:SetSize(28,28);visibility:SetPoint("TOPLEFT",12,-175-displayOffset)
        local visibilityText=Label(visibility,"无目标时隐藏框体")
        W.SetControlTooltip(visibility,visibilityText.localeSource,"勾选以启用此设置。")
        visibilityText:SetPoint("LEFT",visibility,"RIGHT",5,0);visibilityText:SetTextColor(1,1,1)
        visibility:SetScript("OnClick",function(self)
            M:SetHideWithoutTarget(self:GetChecked());M:RefreshOtherSettings()
        end)
        panel.targetVisibilityCheck=visibility
        local portrait=CreateFrame("CheckButton",nil,content,"UICheckButtonTemplate")
        portrait:SetSize(28,28);portrait:SetPoint("TOPLEFT",12,-203-displayOffset)
        local portraitText=Label(portrait,"3D头像")
        W.SetControlTooltip(portrait,portraitText.localeSource,"勾选以启用此设置。")
        portraitText:SetPoint("LEFT",portrait,"RIGHT",5,0);portraitText:SetTextColor(1,1,1)
        portrait:SetScript("OnClick",function(self)
            M:SetPortrait3D(self:GetChecked());M:RefreshOtherSettings()
        end)
        panel.portrait3DCheck=portrait
        local healthColor=CreateFrame("CheckButton",nil,content,"UICheckButtonTemplate")
        healthColor:SetSize(28,28);healthColor:SetPoint("TOPLEFT",12,-231-displayOffset)
        local healthColorText=Label(healthColor,"按职业显示生命条颜色")
        W.SetControlTooltip(healthColor,healthColorText.localeSource,"勾选以启用此设置。")
        healthColorText:SetPoint("LEFT",healthColor,"RIGHT",5,0);healthColorText:SetTextColor(1,1,1)
        healthColor:SetScript("OnClick",function(self)
            M:SetHealthClassColor(self:GetChecked());M:RefreshOtherSettings()
        end)
        panel.healthClassColorCheck=healthColor
        local targetTooltip=CreateFrame("CheckButton",nil,content,"UICheckButtonTemplate")
        targetTooltip:SetSize(28,28);targetTooltip:SetPoint("TOPLEFT",12,-259-displayOffset)
        local targetTooltipText=Label(targetTooltip,"战斗中隐藏当前目标的鼠标悬浮提示")
        W.SetControlTooltip(targetTooltip,targetTooltipText.localeSource,"勾选以启用此设置。")
        targetTooltipText:SetPoint("LEFT",targetTooltip,"RIGHT",5,0);targetTooltipText:SetTextColor(1,1,1)
        targetTooltip:SetScript("OnClick",function(self)
            M.db.hideCombatTargetTooltip=self:GetChecked()==true
            M:RefreshCombatTargetTooltip()
        end)
        panel.targetTooltipCheck=targetTooltip
        local uiScale=CreateFrame("CheckButton",nil,content,"UICheckButtonTemplate")
        uiScale:SetSize(28,28);uiScale:SetPoint("TOPLEFT",12,-287-displayOffset)
        local uiScaleText=Label(uiScale,"适配4K分辨率的UI缩放")
        W.SetControlTooltip(uiScale,uiScaleText.localeSource,"勾选以启用此设置。")
        uiScaleText:SetPoint("LEFT",uiScale,"RIGHT",5,0);uiScaleText:SetTextColor(1,1,1)
        uiScale:SetScript("OnClick",function(self)
            M:SetAdapt4KUIScale(self:GetChecked());M:RefreshOtherSettings()
        end)
        panel.uiScaleCheck=uiScale
        local globalFont=CreateFrame("CheckButton",nil,content,"UICheckButtonTemplate")
        globalFont:SetSize(28,28);globalFont:SetPoint("TOPLEFT",12,-315-displayOffset)
        local globalFontText=Label(globalFont,"使用全局字体")
        W.SetControlTooltip(globalFont,globalFontText.localeSource,"勾选以启用此设置。")
        globalFontText:SetPoint("LEFT",globalFont,"RIGHT",5,0);globalFontText:SetTextColor(1,1,1)
        globalFont:SetScript("OnClick",function(self)
            M:SetGlobalFont(self:GetChecked());M:RefreshOtherSettings()
        end)
        panel.globalFontCheck=globalFont
        panel.globalFontSelect=W.MediaSelect(content,"字体",200,"font",function()M:OpenGlobalFontPicker()end)
        panel.globalFontSelect:SetPoint("TOPLEFT",16,-345-displayOffset)
        panel.globalFontSelect.caption:SetTextColor(1,1,1)
        local clientFontLabel=Label(content,"客户端字体大小")
        clientFontLabel:SetPoint("TOPLEFT",16,-401-displayOffset);clientFontLabel:SetTextColor(1,1,1)
        panel.clientFontScale=W.SpinBox(content,200,.5,1.5,.05)
        panel.clientFontScale:SetHoverTooltip("客户端字体大小")
        panel.clientFontScale:SetPoint("TOPLEFT",16,-425-displayOffset)
        panel.clientFontScale:SetScript("OnValueChanged",function(self,value)
            if self.updating then return end
            M:SetClientFontScale(value)
        end)
        Section(content,"配置分享",-486-displayOffset,59)
        local export=Button(content,"导出配置",190,32,function()M:ShowConfigStringDialog("export")end)
        panel.exportButton=export
        export:SetPoint("TOPLEFT",16,-516-displayOffset)
        local import=Button(content,"导入配置",190,32,function()M:ShowConfigStringDialog("import")end)
        panel.importButton=import
        import:SetPoint("TOPLEFT",216,-516-displayOffset)
        panel:SetScript("OnHide",function()
            if panel.globalFontSelect.menu then panel.globalFontSelect.menu:Hide()end
            if M.configDialog then M.configDialog:Hide() end
            editor.designTab:SetActive(true);editor.generalTab:SetActive(false)
            editor.canvas:Show();editor.left:Show();editor.right:Show();editor.status:Show()
            M:RefreshEditor()
        end)
    end
    if editor.overlap then editor.overlap:Hide() end
    for _,key in ipairs({"mediaWindow","materialWindow","fontWindow"}) do if self[key] then self[key]:Hide() end end
    editor.modePanel:Hide();editor.modeTab:SetActive(false)
    editor.designTab:SetActive(false);editor.generalTab:SetActive(true)
    editor.canvas:Hide();editor.left:Hide();editor.right:Hide();editor.status:Show()
    self.general:Show();self:RefreshOtherSettings()
end
local function WrapString(value,edit,measure)
    local rows={};local width=math.max(100,edit:GetWidth()-16)
    local font,size,flags=edit:GetFont()
    measure:SetFont(font,size,flags or "")
    local signature=tostring(font)..":"..tostring(size)..":"..tostring(flags)
    if measure.exportFontSignature~=signature then
        measure.exportFontSignature=signature;measure.exportGlyphs={}
    end
    -- Cache actual ASCII advances, then fill each line to the edit box width.
    -- Measuring whole prefixes repeatedly is expensive for large configurations.
    local first,lineWidth=1,0
    for index=1,#value do
        local char=value:sub(index,index)
        local advance=measure.exportGlyphs[char]
        if not advance then
            measure:SetText(char);advance=measure:GetStringWidth()
            measure.exportGlyphs[char]=advance
        end
        if lineWidth+advance>width and index>first then
            rows[#rows+1]=value:sub(first,index-1);first=index;lineWidth=0
        end
        lineWidth=lineWidth+advance
    end
    if first<=#value then rows[#rows+1]=value:sub(first) end
    return table.concat(rows,"\n")
end
function M:ShowConfigStringDialog(mode,scope)
    local dialog=self.configDialog
    if not dialog then
        dialog=CreateFrame("Frame","MangUIUFConfigStringDialog",self.editor.window,"BackdropTemplate");self.configDialog=dialog;dialog.controlPanelTextSize=12
        dialog:SetSize(720,430);dialog:SetPoint("CENTER",self.editor.window,"CENTER");dialog:SetFrameStrata("FULLSCREEN_DIALOG")
        dialog:SetAlpha(1)
        dialog:SetBackdrop(backdrop);dialog:SetBackdropColor(.08,.08,.09,1);dialog:SetBackdropBorderColor(.34,.34,.36,1)
        dialog:EnableMouse(true)
        dialog.title=Label(dialog,"","GameFontNormalLarge");dialog.title:SetPoint("TOP",0,-18)
        dialog.hint=Label(dialog,"");dialog.hint:SetPoint("TOP",0,-48);dialog.hint:SetWidth(670);dialog.hint:SetJustifyH("CENTER")
        local input=CreateFrame("Frame",nil,dialog,"BackdropTemplate");dialog.input=input
        input:SetPoint("TOPLEFT",28,-78);input:SetPoint("BOTTOMRIGHT",-28,70)
        local scroll=CreateFrame("ScrollFrame",nil,input,"UIPanelScrollFrameTemplate")
        scroll:SetPoint("TOPLEFT",6,-6);scroll:SetPoint("BOTTOMRIGHT",-28,6)
        local edit=CreateFrame("EditBox",nil,scroll,"BackdropTemplate")
        edit:SetPoint("TOPLEFT",0,0);edit:SetSize(630,560);edit:SetMultiLine(true);edit:SetAutoFocus(false)
        edit:SetMaxLetters(400000);edit:SetFontObject(GameFontHighlightSmall);edit:SetTextInsets(6,6,6,6)
        input:SetBackdrop({bgFile="Interface\\ChatFrame\\ChatFrameBackground",edgeFile="Interface\\Tooltips\\UI-Tooltip-Border",
            tile=true,tileSize=16,edgeSize=12,insets={left=3,right=3,top=3,bottom=3}})
        input:SetBackdropColor(.03,.03,.04,1);input:SetBackdropBorderColor(.34,.34,.36,1)
        scroll:SetScrollChild(edit);dialog.edit=edit;dialog.scroll=scroll
        scroll:SetScript("OnSizeChanged",function(self,width)edit:SetWidth(math.max(100,width))end)
        edit:SetScript("OnEscapePressed",function()dialog:Hide()end)
        edit:SetScript("OnTextChanged",function(self)
            local rows=0;local charsPerLine=math.max(1,math.floor((self:GetWidth()-12)/7))
            for line in (self:GetText().."\n"):gmatch("(.-)\n") do rows=rows+math.max(1,math.ceil(#line/charsPerLine)) end
            self:SetHeight(math.max(560,rows*16+12));scroll:UpdateScrollChildRect()
            if dialog.status then dialog.status:SetText("") end
        end)
        dialog.measure=dialog:CreateFontString(nil,"OVERLAY","GameFontHighlightSmall");dialog.measure:Hide()
        dialog.status=Label(dialog,"");dialog.status:SetPoint("TOP",input,"BOTTOM",0,-4)
        dialog.status:SetWidth(670);dialog.status:SetJustifyH("CENTER");dialog.status:SetTextColor(1,.3,.3)
        dialog.action=Button(dialog,"",120,26,function()
            if dialog.mode=="export" then edit:SetFocus();edit:HighlightText();return end
            local ok,errorText
            local monitor=M.MonitorSharing.Scope(dialog.scope)
            if monitor then ok,errorText=M:ApplyMonitorString(edit:GetText(),monitor)
            elseif dialog.scope and dialog.scope:sub(1,8)=="received"then ok,errorText=M:ApplyReceivedBuffsString(edit:GetText())
            elseif dialog.scope and dialog.scope:sub(1,5)=="other"then ok,errorText=M:ApplyPlayerOtherMonitorString(edit:GetText())
            elseif dialog.scope then ok,errorText=M:ApplyPlayerSkillMonitorString(edit:GetText(),dialog.scope=="playerSkillMonitor2" and dialog.scope or "playerSkillMonitor")
            else ok,errorText=M:ApplyConfigString(edit:GetText())end
            if not ok then dialog.status:SetText(errorText);return end
            dialog:Hide();M:Print("配置导入成功。")
        end)
        dialog.action:SetPoint("BOTTOM",-70,14)
        dialog.cancel=Button(dialog,"取消",120,26,function()dialog:Hide()end);dialog.cancel:SetPoint("BOTTOM",70,14)
        local close=CreateFrame("Button",nil,dialog,"UIPanelCloseButton");close:SetPoint("TOPRIGHT",2,2);W.StyleButton(close)
        close:SetScript("OnClick",function()dialog:Hide()end)
        dialog:SetScript("OnHide",function()edit:ClearFocus()end)
    end
    local monitor,all=M.MonitorSharing.Scope(scope)
    dialog.mode,dialog.scope=mode,scope;dialog.status:SetText("");dialog:Show()
    if mode=="export" then
        dialog.title:SetText("导出配置")
        dialog.hint:SetText("按 Ctrl+C 复制下方字符串，分享给其他用户。")
        dialog.action:SetText("全选")
        local value
        if monitor then value=self:ExportMonitorString(monitor,all)
        elseif scope and scope:sub(1,8)=="received"then value=self:ExportReceivedBuffsString()
        elseif scope and scope:sub(1,5)=="other"then value=self:ExportPlayerOtherMonitorString(scope=="otherAll")
        elseif scope then value=self:ExportPlayerSkillMonitorString(scope=="skillsAll",scope=="playerSkillMonitor2" and scope or nil)else value=self:ExportConfigString()end
        dialog.edit:SetText(value and WrapString(value,dialog.edit,dialog.measure) or "")
        if not value then dialog.status:SetText("当前配置无法导出，请检查配置数据。") end
    else
        dialog.title:SetText("导入配置")
        dialog.hint:SetText(scope and (scope:sub(1,5)=="other"and "粘贴其他监控配置字符串；仅更新当前角色的监控设置。"or "粘贴技能监控配置字符串；仅更新当前角色的监控设置。")or "粘贴配置字符串；模块配置更新当前监控设置，整体配置更新全部设置。")
        if scope and scope:sub(1,8)=="received"then dialog.hint:SetText("粘贴队友Buff监控配置字符串；所有职业共用。")end
        if monitor then dialog.hint:SetText("粘贴此模块配置字符串；单职业仅更新对应职业，全职业包含通用设置。")end
        dialog.action:SetText("确认导入");dialog.edit:SetText("")
    end
    dialog.scroll:SetVerticalScroll(0);dialog.edit:SetFocus();dialog.edit:HighlightText()
end
