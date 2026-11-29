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
    local panel
    local raidOnly=W.Check(parent,"仅团队时显示",function(value)
        local owner=Current()
        if owner and M:CanEdit()then owner.raidOnly=value==true;M:Commit()end
    end)
    e.propRows[#e.propRows+1]={height=32,controls={{raidOnly,235,0}},kinds={},key="receivedBuffRaidOnly"}
    W.SettingsSectionTitle(sharing,"配置分享",10)
    function O.FlushEditor()
        for _,edit in ipairs(panel.inputs or {})do edit:ClearFocus()end
    end
    panel=S.EntryBody(e,"receivedBuffs","monitors",O.FlushEditor)
    e.receivedBuffPanel=panel
    local export=W.Button(sharing,"导出配置",150,function()
        O.FlushEditor();M:ShowConfigStringDialog("export","received")
    end)
    local import=W.Button(sharing,"导入配置",150,function()
        O.FlushEditor();M:ShowConfigStringDialog("import","received")
    end)
    export:SetPoint("TOPLEFT",0,-24)
    import:SetPoint("LEFT",export,"RIGHT",8,0)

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
    local refreshOptions=M.PlayerOtherMonitor.BuildAuraOptions(panel,true,function()return panel.entry end,
        function()return Editable(panel.owner,panel.entry)end,O.FlushEditor)
    panel:HookScript("OnHide",O.FlushEditor)

    function panel:RefreshSettings(group)
        local width=e.props:GetWidth()
        sharing:SetWidth(width)
        raidOnly:SetChecked(group.raidOnly==true)
        export:SetWidth((width-8)/2);import:SetWidth((width-8)/2)
    end

    function panel:Refresh(group,entry,width)
        self.owner,self.entry=group,entry
        edit:SetWidth(math.min(width-36,width*.55))
        if not edit:HasFocus()then W.SetInputValue(edit,entry.value)end
        RefreshIcon()
        return refreshOptions(entry,85)+8
    end
end
