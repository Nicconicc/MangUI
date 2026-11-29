local _,M=...
local I,S,Wep=M.RaidBuffMonitor,M.PlayerSkillMonitor,M.WeaponEnhancements
local function Index(entries,entry)for index,item in ipairs(entries or {})do if item==entry then return index end end end
function I.BuildControls(e,parent)
    local W=M.Widgets;local panels={};local guide
    local function Flush()
        for _,panel in ipairs(panels)do for _,row in ipairs(panel.rows)do for _,edit in ipairs(row.inputs)do edit:ClearFocus()end end end
        if guide and guide.text then guide.text:ClearFocus()end
    end
    function I.FlushEditor()
        Flush()
    end
    M.MonitorSharing.BuildControls(e,parent,"raidBuffs",Flush)
    guide=M.ModuleGuides.BuildControls(e,parent,Flush,"raidBuffsGuideSettings")
    local function Editable(row)return row.owner and M.byID[row.owner.id]==row.owner and Index(row.owner[row.listKey],row.entry)and M:CanEdit()end
    local function PreviewIcon(row)
        local alternative=row.alternative and W.InputValue(row.alternative)or ""
        local kind=row.entry and I.Kind(row.entry)or "buff"
        local item=kind=="buff"and I.ResolveValue(W.InputValue(row.item))or I.Resolve({type=kind,value=kind=="classWeapon"and row.entry.value or W.InputValue(row.item),alternative=alternative})
        local other=I.ResolveValue(alternative)
        if kind=="buff"and row.entry and row.entry.value==W.InputValue(row.item)and (row.entry.alternative or "")==alternative then
            for _,spell in ipairs(I.Options(row.entry))do if not spell.id then I.RequestBuffName(spell.value)end end
        end
        row.icon.texture:SetTexture(M:TextureFile(item.icon or 134400))
        row.alternativeIcon.texture:SetTexture(M:TextureFile(other.icon or 134400))
        W.SetIconTooltip(row.icon,item)
        W.SetIconTooltip(row.alternativeIcon,other)
        if row.status then
            local message=""
            if kind=="consumable"and W.InputValue(row.item)~=""then
                message=item.supported and item.name or M:T("暂不支持此物品，请从列表选择")
            end
            row.status:SetText(message);row.status:SetTextColor(item.supported and .65 or 1,item.supported and .85 or .65,.5)
        end
    end
    local function Drop(row,label,choices,selected,apply)
        local drop
        drop=M.Widgets.MediaSelect(row,label,215,"choice",function()
            if drop.menu then drop.menu:Hide();return end
            M.Widgets.MediaMenu(drop,type(choices)=="function"and choices()or choices,"choice",selected(),function(choice)
                Flush();if Editable(row)then apply(choice.path);M:Commit()end
            end)
        end)
        function drop:SetValue(value)
            for _,choice in ipairs(type(choices)=="function"and choices()or choices)do if choice.path==value then self:SetMedia(choice.name,value);return end end
        end
        return drop
    end
    for _,definition in ipairs({{"raidBuffs","监控设置","raidBuffsSharedRows"}})do
        local key,title,property=unpack(definition)
        local panel=CreateFrame("Frame",nil,parent);panel:SetSize(470,32);panel.rows={};panel.key=key;panels[#panels+1]=panel
        local back=W.Button(panel,"返回",96,function()
            Flush();e.skillEntry=nil;e.propScroll:SetVerticalScroll(0);M:RefreshEditor()
        end)
        back:SetPoint("TOPLEFT",0,-4)
        local propertyRow={height=32,controls={{panel,0,0}},kinds={},key=property};panel.propertyRow=propertyRow;e.propRows[#e.propRows+1]=propertyRow
        e.raidBuffsSharedPanel=panel
        panel:SetScript("OnHide",Flush)
        function panel:Refresh(group)
            local width=e.props:GetWidth();local entries=Index(group[self.key],e.skillEntry) and {e.skillEntry} or {};self:SetWidth(width)
            if #entries==0 then e.skillEntry=nil end
            for index,entry in ipairs(entries)do
                local row=self.rows[index]
                if not row then
                    row=CreateFrame("Frame",nil,self);self.rows[index]=row;row.inputs={};row.listKey=self.key
                    row.type=Drop(row,"监控类型",Wep.Types,function()return I.Kind(row.entry)end,function(value)
                        row.entry.type=value;row.entry.value=value=="classWeapon"and "auto"or "";row.entry.alternative="";row.entry.slot="main"
                    end)
                    row.slot=Drop(row,"检查位置",Wep.slots,function()return row.entry.slot or "main"end,function(value)row.entry.slot=value end)
                    row.enhancement=Drop(row,"",function()return Wep.ClassChoices(true)end,function()return row.entry.value end,function(value)row.entry.value=value end)
                    row.enhancement.caption:Hide()
                    row.icon=CreateFrame("Button",nil,row);row.icon:SetSize(26,26);row.icon:SetPoint("TOPLEFT",0,-62)
                    row.icon.texture=row.icon:CreateTexture(nil,"ARTWORK");row.icon.texture:SetAllPoints()
                    row.alternativeIcon=CreateFrame("Button",nil,row);row.alternativeIcon:SetSize(26,26)
                    row.alternativeIcon.texture=row.alternativeIcon:CreateTexture(nil,"ARTWORK");row.alternativeIcon.texture:SetAllPoints()
                    row.orLabel=W.Label(row,"或",12);row.orLabel:SetWidth(24);row.orLabel:SetJustifyH("CENTER")
                    for _,field in ipairs({"value","alternative"})do
                        local edit=W.Edit(row,170);edit:SetMaxLetters(128);edit:SetAutoFocus(false);edit:SetTextInsets(6,6,0,0)
                        row.inputs[#row.inputs+1]=edit
                        if field=="value"then row.item=edit else row.alternative=edit end
                        edit.placeholder=W.Label(edit,"输入Buff名称或ID",11)
                        edit.placeholder:SetTextColor(.5,.5,.5);edit.placeholder:SetPoint("LEFT",6,0);edit.placeholder:SetPoint("RIGHT",-6,0);edit.placeholder:SetWordWrap(false)
                        local function Save(self)
                            local current=self.editEntry
                            if current and I.Kind(current)~="classWeapon"and self.editOwner==row.owner and current==row.entry and Editable(row)then
                                local value=S.Input(W.InputValue(self))
                                if I.Kind(current)=="consumable"then
                                    local d,id=Wep.FindItem(value,true);if d then value=tostring(id)end
                                end
                                if current[field]~=value then current[field]=value;M:Commit()end
                            end
                        end
                        edit:SetScript("OnEditFocusGained",function(self)self.editOwner,self.editEntry=row.owner,row.entry end)
                        edit:SetScript("OnEditFocusLost",function(self)Save(self);self.editOwner,self.editEntry=nil,nil end)
                        edit:SetScript("OnEnterPressed",function(self)Save(self);self:ClearFocus()end)
                        edit:SetScript("OnEscapePressed",function(self)if self.editEntry then W.SetInputValue(self,self.editEntry[field]or "")end;self:ClearFocus()end)
                        edit:SetScript("OnTextChanged",function(self)self.placeholder:SetShown(self:GetText()=="");PreviewIcon(row)end)
                        W.NamedInput(edit,"spell")
                        edit:HookScript("OnHide",function(self)self:ClearFocus()end)
                    end
                    row.status=W.Label(row,"",10);row.status:SetPoint("TOPLEFT",34,-90);row.status:SetPoint("TOPRIGHT",-108,-90);row.status:SetWordWrap(false)
                    row.pick=W.Button(row,"选择",52,function()
                        if row.item.menu then row.item.menu:Hide();return end
                        local kind=I.Kind(row.entry);local choices=kind=="classWeapon"and Wep.ClassChoices(true)or Wep.ItemChoices(W.InputValue(row.item))
                        if #choices==0 then choices=Wep.ItemChoices()end
                        if #choices==0 then return end
                        W.MediaMenu(row.item,choices,"choice",row.entry.value,function(choice)
                            Flush();if Editable(row)then row.entry.value=choice.path;M:Commit()end
                        end)
                    end)
                    row.pick:SetScript("OnHide",function()if row.item.menu then row.item.menu:Hide()end end)
                    local function ReceiveItem()
                        if not Editable(row)or I.Kind(row.entry)~="consumable"then return end
                        local kind,id,link=GetCursorInfo();if kind~="item"then return end
                        Flush();row.entry.value=tostring(id or link or "");ClearCursor();M:Commit()
                    end
                    row.item:SetScript("OnReceiveDrag",ReceiveItem);row.icon:SetScript("OnReceiveDrag",ReceiveItem)
                    row.early=W.Check(row,"少于该时间提前显示",function(value)
                        Flush();if Editable(row)then row.entry.earlyWarning=value==true;M:Commit()end
                    end)
                    row.early:SetPoint("TOPLEFT",-4,-117)
                    row.minutes=W.Edit(row,72);row.minutes:SetMaxLetters(8);row.minutes:SetAutoFocus(false)
                    row.inputs[#row.inputs+1]=row.minutes
                    W.SetControlTooltip(row.minutes,"分钟","少于该时间提前显示")
                    row.minutes:SetScript("OnEditFocusGained",function(self)self.editEntry=row.entry end)
                    row.minutes:SetScript("OnEditFocusLost",function(self)
                        local entry=self.editEntry;self.editEntry=nil
                        local value=tonumber(self:GetText())
                        if entry==row.entry and Editable(row) and value and value==value then
                            value=M.Clamp(value,0,1440)
                            if value~=entry.earlyMinutes then entry.earlyMinutes=value;M:Commit()end
                        end
                        if row.entry then self:SetText(tostring(row.entry.earlyMinutes or 3))end
                    end)
                    row.minutes:SetScript("OnEnterPressed",function(self)self:ClearFocus()end)
                    row.minutes:SetScript("OnEscapePressed",function(self)
                        self.editEntry=nil;self:ClearFocus()
                    end)
                    row.minutesLabel=W.Label(row,"分钟");row.minutesLabel:SetPoint("LEFT",row.minutes,"RIGHT",6,0)
                    row.glow=W.Check(row,"触发发光",function(value)
                        Flush();if Editable(row)then row.entry.triggerGlow=value==true;M:Commit()end
                    end)
                    row.glow:SetPoint("TOPLEFT",-4,-151)
                    M.MonitorSharing.BuildClassControls(row,Flush,function()return Editable(row)end)
                end
                row.owner,row.entry=group,entry;row.offset=(index-1)*140;row:SetSize(width,218);row:ClearAllPoints();row:SetPoint("TOPLEFT",0,-row.offset-40)
                local kind=I.Kind(entry);local weapon=kind~="buff";local dw=(width-16)/2
                row.type:ClearAllPoints();row.type:SetPoint("TOPLEFT",0,-10);row.type:SetWidth(dw);row.type:SetValue(kind)
                row.slot:ClearAllPoints();row.slot:SetPoint("TOPRIGHT",0,-10);row.slot:SetWidth(dw);row.slot:SetValue(entry.slot or "main")
                local d=kind=="classWeapon"and Wep.classes[entry.value]
                row.slot:SetShown(weapon and not(kind=="classWeapon"and entry.value=="auto")and not(d and d.class=="ROGUE"and Wep.Family()>=5))
                row.item.inputNameKind=not weapon and "spell"or nil
                local inputWidth=(width-194)/2
                row.item:ClearAllPoints();row.item:SetPoint("LEFT",row.icon,"RIGHT",8,0);row.item:SetWidth(weapon and width-194 or inputWidth)
                row.orLabel:ClearAllPoints();row.orLabel:SetPoint("LEFT",row.item,"RIGHT",4,0)
                row.alternativeIcon:ClearAllPoints();row.alternativeIcon:SetPoint("LEFT",row.orLabel,"RIGHT",4,0)
                row.alternative:ClearAllPoints();row.alternative:SetPoint("LEFT",row.alternativeIcon,"RIGHT",8,0);row.alternative:SetWidth(inputWidth)
                row.orLabel:SetShown(not weapon);row.alternativeIcon:SetShown(not weapon);row.alternative:SetShown(not weapon);row.pick:SetShown(kind=="consumable")
                row.pick:ClearAllPoints();row.pick:SetPoint("LEFT",row.item,"RIGHT",4,0)
                row.enhancement:ClearAllPoints();row.enhancement:SetPoint("BOTTOMLEFT",row.item,"BOTTOMLEFT",0,0);row.enhancement:SetWidth(width-138)
                row.enhancement:SetShown(kind=="classWeapon");row.item:SetShown(kind~="classWeapon")
                row.item.placeholder:SetText(weapon and "搜索武器强化名称或输入物品ID"or "输入Buff名称或ID")
                if kind=="classWeapon"then
                    row.item:Disable();row.item:EnableMouse(false)
                    row.item:SetText(entry.value=="auto"and M:T("自动（按当前职业推荐）")or Wep.Resolve(entry).name)
                    row.enhancement:SetValue(entry.value)
                else
                    row.item:Enable();row.item:EnableMouse(true)
                    if not row.item:HasFocus()then W.SetInputValue(row.item,entry.value)end
                end
                if not row.alternative:HasFocus()then W.SetInputValue(row.alternative,entry.alternative or "")end
                row.item.placeholder:SetShown(W.InputValue(row.item)=="")
                row.alternative.placeholder:SetShown(W.InputValue(row.alternative)=="")
                row.early:SetChecked(entry.earlyWarning==true)
                row.minutes:ClearAllPoints();row.minutes:SetPoint("TOPLEFT",width*.57,-116)
                row.minutes:SetShown(entry.earlyWarning==true);row.minutesLabel:SetShown(entry.earlyWarning==true)
                if not row.minutes:HasFocus()then row.minutes:SetText(tostring(entry.earlyMinutes or 3))end
                row.glow:SetChecked(entry.triggerGlow==true)
                M.MonitorSharing.RefreshClassControls(row,entry,width,-185)
                PreviewIcon(row);row:Show()
            end
            for index=#entries+1,#self.rows do self.rows[index]:Hide()end
            local height=self.rows[1] and self.rows[1]:GetHeight()+44 or 44
            if self:GetHeight()~=height then e.propertyLayoutSignature=nil end
            self:SetHeight(height);self.propertyRow.height=height
        end
    end
end
