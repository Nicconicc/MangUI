local _,M=...
local O,S=M.ReceivedBuffs,M.PlayerSkillMonitor

function O.BuildControls(e,parent)
    local W=M.Widgets
    local function Current()
        local group=M.byID[M.selection]
        return group and group.id=="receivedBuffs" and group
    end
    local function Editable(owner,entry)
        return owner and Current()==owner and S.EntryIndex(owner,entry) and M:CanEdit()
    end
    local function Panel(key,height)
        local frame=CreateFrame("Frame",nil,parent)
        frame:SetSize(470,height)
        frame.propertyRow={height=height,controls={{frame,0,0}},kinds={},key=key}
        e.propRows[#e.propRows+1]=frame.propertyRow
        return frame
    end
    local sharing=Panel("receivedBuffSharing",56)
    local panel=Panel("receivedBuffEntry",104)
    e.receivedBuffPanel=panel
    local swipe=W.Check(parent,"显示冷却刷",function(value)
        local owner=Current()
        if owner and M:CanEdit()then owner.skillCooldownSwipe=value==true;M:Commit()end
    end)
    e.propRows[#e.propRows+1]={height=32,controls={{swipe,235,0}},kinds={},key="receivedBuffSwipe"}
    W.SettingsSectionTitle(sharing,"配置分享",10)
    function O.FlushEditor()
        for _,edit in ipairs(panel.inputs or {})do edit:ClearFocus()end
    end
    local export=W.Button(sharing,"导出配置",150,function()
        O.FlushEditor();M:ShowConfigStringDialog("export","received")
    end)
    local import=W.Button(sharing,"导入配置",150,function()
        O.FlushEditor();M:ShowConfigStringDialog("import","received")
    end)
    export:SetPoint("TOPLEFT",0,-24)
    import:SetPoint("LEFT",export,"RIGHT",8,0)

    local function Drop(owner,label,width,choices,apply)
        local drop
        local function Choices()
            return type(choices)=="function" and choices() or choices
        end
        drop=W.MediaSelect(owner,label,width,"choice",function()
            if drop.menu then drop.menu:Hide();return end
            W.MediaMenu(drop,Choices(),"choice",drop.value,function(choice)apply(choice.path)end)
        end)
        function drop:SetValue(value)
            self.value=value
            for _,choice in ipairs(Choices())do
                if choice.path==value then self:SetMedia(choice.name,value);return end
            end
        end
        return drop
    end
    local back=W.Button(panel,"返回",96,function()
        O.FlushEditor();e.skillEntry=nil;e.propScroll:SetVerticalScroll(0);M:RefreshEditor(true)
    end)
    back:SetPoint("TOPLEFT",0,-4)
    local backIcon=back:CreateTexture(nil,"OVERLAY")
    backIcon:SetSize(16,16);backIcon:SetPoint("LEFT",6,0)
    backIcon:SetTexture("Interface\\Buttons\\UI-SpellbookIcon-PrevPage-Up")
    local icon=CreateFrame("Button",nil,panel)
    icon:SetSize(26,26);icon:SetPoint("TOPLEFT",0,-46)
    icon.texture=icon:CreateTexture(nil,"ARTWORK");icon.texture:SetAllPoints()

    panel.inputs={}
    local function Input(width,key,maximum)
        local edit=W.Edit(panel,width)
        edit:SetAutoFocus(false);edit:SetMaxLetters(maximum);edit:SetTextInsets(6,6,0,0)
        panel.inputs[#panel.inputs+1]=edit
        local function Save(self)
            local owner,entry=self.editOwner,self.editEntry
            self.editOwner,self.editEntry=nil,nil
            if Editable(owner,entry)then
                local value=S.Input(W.InputValue(self))
                if entry[key]~=value then entry[key]=value;M:Commit()end
            end
        end
        edit:SetScript("OnEditFocusGained",function(self)
            self.editOwner,self.editEntry=panel.owner,panel.entry
        end)
        edit:SetScript("OnEditFocusLost",Save)
        edit:SetScript("OnEnterPressed",function(self)self:ClearFocus()end)
        edit:SetScript("OnEscapePressed",function(self)
            if self.editEntry then W.SetInputValue(self,self.editEntry[key] or "")end
            self:ClearFocus()
        end)
        W.NamedInput(edit,key=="value" and "spell" or nil)
        return edit
    end
    local edit=Input(220,"value",128);edit:SetPoint("LEFT",icon,"RIGHT",8,0)
    local placeholder=W.Label(edit,"输入队友给你的技能名或ID",11)
    placeholder:SetTextColor(.5,.5,.5);placeholder:SetPoint("LEFT",6,0)
    placeholder:SetPoint("RIGHT",-6,0);placeholder:SetWordWrap(false)
    local function RefreshIcon()
        local value=W.InputValue(edit)
        placeholder:SetShown(value=="")
        local spell=M.RaidBuffMonitor.ResolveValue(value)
        icon.texture:SetTexture(M:TextureFile(spell.icon or 134400));W.SetIconTooltip(icon,spell)
        if panel.entry and panel.entry.value==value and value~="" and not spell.id then M.RaidBuffMonitor.RequestBuffName(value)end
    end
    edit:HookScript("OnTextChanged",RefreshIcon)
    local play=W.Check(panel,"播放声音",function(value)
        O.FlushEditor()
        if Editable(panel.owner,panel.entry)then panel.entry.soundEnabled=value==true;M:Commit()end
    end)
    play:SetPoint("TOPLEFT",-4,-85)
    local sound=Drop(panel,"音效",270,O.Sounds,function(value)
        O.FlushEditor()
        if Editable(panel.owner,panel.entry)then panel.entry.sound=value;M:Commit()end
    end)
    sound:SetPoint("TOPLEFT",0,-120)
    local preview=W.Button(panel,"试听",72,function()if panel.entry then O.Play(panel.entry)end end)
    preview:SetPoint("LEFT",sound,"RIGHT",12,-11)
    local pathLabel=W.Label(panel,"声音文件路径",11);pathLabel:SetPoint("TOPLEFT",0,-178)
    local path=Input(400,"soundPath",512);path:SetPoint("TOPLEFT",0,-199)
    local soundID=Input(180,"soundID",12);soundID:SetPoint("TOPLEFT",0,-199)
    panel:SetScript("OnHide",O.FlushEditor)

    function panel:Refresh(group)
        local width=e.props:GetWidth()
        sharing:SetWidth(width);self:SetWidth(width)
        swipe:SetChecked(group.skillCooldownSwipe~=false)
        export:SetWidth((width-8)/2);import:SetWidth((width-8)/2)
        if e.skillEntry and not S.EntryIndex(group,e.skillEntry)then e.skillEntry=nil end
        local entry=e.skillEntry
        self.owner,self.entry=group,entry
        if not entry then return end
        edit:SetWidth(math.min(width-36,width*.55))
        if not edit:HasFocus()then W.SetInputValue(edit,entry.value)end
        RefreshIcon()
        play:SetChecked(entry.soundEnabled)
        sound:SetShown(entry.soundEnabled);sound:SetWidth(width*.58);sound:SetValue(entry.sound or "kit:8960")
        preview:SetShown(entry.soundEnabled)
        local custom,id=entry.soundEnabled and entry.sound=="custom",entry.soundEnabled and entry.sound=="id"
        pathLabel:SetText(M:T(id and "音效ID" or "声音文件路径"));pathLabel:SetShown(custom or id)
        path:SetWidth(width-4);path:SetShown(custom);soundID:SetShown(id)
        if not path:HasFocus()then path:SetText(entry.soundPath or "")end
        if not soundID:HasFocus()then soundID:SetText(entry.soundID or "")end
        local height=entry.soundEnabled and ((custom or id) and 237 or 177) or 116
        if self.propertyRow.height~=height then e.propertyLayoutSignature=nil end
        self.propertyRow.height=height;self:SetHeight(height)
    end
end
