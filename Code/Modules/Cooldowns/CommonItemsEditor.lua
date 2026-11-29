local _,M=...
local I,S=M.CommonItems,M.PlayerSkillMonitor
local function Index(entries,entry)for index,item in ipairs(entries or {})do if item==entry then return index end end end
function I.BuildControls(e,parent)
    local W=M.Widgets;local panels={}
    local function Flush()
        for _,panel in ipairs(panels)do for _,row in ipairs(panel.rows)do for _,edit in ipairs(row.inputs)do edit:ClearFocus()end end end
    end
    function I.FlushEditor()
        Flush()
    end
    M.MonitorSharing.BuildControls(e,parent,"commonItems",Flush)
    local function Editable(row)return row.owner and M.byID[row.owner.id]==row.owner and Index(row.owner[row.listKey],row.entry)and M:CanEdit()end
    local function PreviewIcon(row)
        local item=I.Resolve(row.entry and I.Kind(row.entry)=="equipment"and row.entry or {value=W.InputValue(row.item),createSpell=row.create and W.InputValue(row.create)or ""})
        row.icon.texture:SetTexture(M:TextureFile(item.icon or 134400))
        W.SetIconTooltip(row.icon,item,"item")
        local recipe=M.RaidBuffMonitor.ResolveValue(W.InputValue(row.create))
        row.createIcon.texture:SetTexture(M:TextureFile(recipe.icon or 134400))
        W.SetIconTooltip(row.createIcon,recipe)
    end
    local function Drop(row,label,choices,selected,apply)
        local drop
        drop=W.MediaSelect(row,label,215,"choice",function()
            if drop.menu then drop.menu:Hide();return end
            W.MediaMenu(drop,choices,"choice",selected(),function(choice)Flush();if Editable(row)then apply(choice.path);M:Commit()end end)
        end)
        function drop:SetValue(value)
            for _,choice in ipairs(choices)do if choice.path==value then self:SetMedia(choice.name,value);self.value=value;return end end
        end
        return drop
    end
    for _,definition in ipairs({{"commonItems","监控设置","commonItemsSharedRows"}})do
        local key,title,property=unpack(definition)
        local panel=CreateFrame("Frame",nil,parent);panel:SetSize(470,32);panel.rows={};panel.key=key;panels[#panels+1]=panel
        local back=W.Button(panel,"返回",96,function()
            Flush();e.skillEntry=nil;e.propScroll:SetVerticalScroll(0);M:RefreshEditor()
        end)
        back:SetPoint("TOPLEFT",0,-4)
        local propertyRow={height=32,controls={{panel,0,0}},kinds={},key=property};panel.propertyRow=propertyRow;e.propRows[#e.propRows+1]=propertyRow
        e.commonItemsSharedPanel=panel
        panel:SetScript("OnHide",Flush)
        function panel:Refresh(group)
            local width=e.props:GetWidth();local entries=Index(group[self.key],e.skillEntry) and {e.skillEntry} or {};self:SetWidth(width)
            if #entries==0 then e.skillEntry=nil end
            for index,entry in ipairs(entries)do
                local row=self.rows[index]
                if not row then
                    row=CreateFrame("Frame",nil,self);self.rows[index]=row;row.inputs={};row.listKey=self.key
                    row.type=Drop(row,"监控类型",I.types,function()return I.Kind(row.entry)end,function(value)
                        if value=="equipment"and I.Kind(row.entry)=="item"then
                            local item=I.Resolve(row.entry);if item.slot then row.entry.slot=item.slot end
                        end
                        row.entry.type=value;row.entry.slot=row.entry.slot or 13
                    end)
                    row.slot=Drop(row,"装备位置",M.PlayerOtherMonitor.slots,function()return tostring(row.entry.slot or 13)end,function(value)row.entry.slot=tonumber(value)end)
                    row.icon=CreateFrame("Button",nil,row);row.icon:SetSize(26,26);row.icon:SetPoint("TOPLEFT",0,-62)
                    row.icon.texture=row.icon:CreateTexture(nil,"ARTWORK");row.icon.texture:SetAllPoints()
                    row.createIcon=CreateFrame("Button",nil,row);row.createIcon:SetSize(26,26)
                    row.createIcon.texture=row.createIcon:CreateTexture(nil,"ARTWORK");row.createIcon.texture:SetAllPoints()
                    for _,field in ipairs({"value","createSpell"})do
                        local edit=W.Edit(row,170);edit:SetMaxLetters(128);edit:SetAutoFocus(false);edit:SetTextInsets(6,6,0,0)
                        row.inputs[#row.inputs+1]=edit
                        if field=="value"then row.item=edit else row.create=edit end
                        edit.placeholder=W.Label(edit,field=="value"and "左键丨输入物品名或ID"or "右键丨输入制造物品的法术名或ID",11)
                        edit.placeholder:SetTextColor(.5,.5,.5);edit.placeholder:SetPoint("LEFT",6,0);edit.placeholder:SetPoint("RIGHT",-6,0);edit.placeholder:SetWordWrap(false)
                        W.SetControlTooltip(edit,field=="value"and "左键丨输入物品名或ID"or "右键丨输入制造物品的法术名或ID")
                        local function Save(self)
                            local current=self.editEntry
                            if current and I.Kind(current)=="item"and self.editOwner==row.owner and current==row.entry and Editable(row)then
                                local value=S.Input(W.InputValue(self));if current[field]~=value then current[field]=value;M:Commit()end
                            end
                        end
                        edit:SetScript("OnEditFocusGained",function(self)self.editOwner,self.editEntry=row.owner,row.entry end)
                        edit:SetScript("OnEditFocusLost",function(self)Save(self);self.editOwner,self.editEntry=nil,nil end)
                        edit:SetScript("OnEnterPressed",function(self)Save(self);self:ClearFocus()end)
                        edit:SetScript("OnEscapePressed",function(self)if self.editEntry then W.SetInputValue(self,self.editEntry[field])end;self:ClearFocus()end)
                        edit:SetScript("OnTextChanged",function(self)self.placeholder:SetShown(self:GetText()=="");PreviewIcon(row)end)
                        W.NamedInput(edit,field=="createSpell"and "spell"or "item")
                        edit:HookScript("OnHide",function(self)self:ClearFocus()end)
                    end
                    row:SetScript("OnShow",function(self)self:RegisterEvent("GET_ITEM_INFO_RECEIVED")end)
                    row:SetScript("OnHide",function(self)self:UnregisterEvent("GET_ITEM_INFO_RECEIVED")end)
                    row:SetScript("OnEvent",function(self,_,id,success)
                        local entry=self.entry
                        if success and entry and I.Kind(entry)=="item" and not self.item:HasFocus()
                            and (tonumber(entry.value) or tonumber(entry.value:match("item:(%d+)")))==id then
                            W.SetInputValue(self.item,entry.value)
                            PreviewIcon(self)
                        end
                    end)
                    M.MonitorSharing.BuildClassControls(row,Flush,function()return Editable(row)end)
                    local function Visibility(label,key,y)
                        local check=W.VisibilityCheck(row,label,function()
                            return row.entry and row.entry[key]
                        end,function(state)
                            Flush()
                            if Editable(row)then row.entry[key]=state;M:Commit()end
                        end)
                        check:SetPoint("TOPLEFT",-4,y)
                        return check
                    end
                    row.combatVisibility=Visibility("仅战斗时显示","combatVisibility",-137)
                    row.bossVisibility=Visibility("仅首领战时显示","bossVisibility",-172)
                end
                row.owner,row.entry=group,entry;row:SetSize(width,200);row:ClearAllPoints();row:SetPoint("TOPLEFT",0,-40)
                local equipment=I.Kind(entry)=="equipment";local dropWidth=(width-16)/2
                row.type:ClearAllPoints();row.type:SetPoint("TOPLEFT",0,-10);row.type:SetWidth(dropWidth);row.type:SetValue(I.Kind(entry))
                row.slot:ClearAllPoints();row.slot:SetPoint("TOPRIGHT",0,-10);row.slot:SetWidth(dropWidth);row.slot:SetValue(tostring(entry.slot or 13));row.slot:SetShown(equipment)
                local inputWidth=(width-128)/2
                row.item:ClearAllPoints();row.item:SetPoint("LEFT",row.icon,"RIGHT",8,0);row.item:SetWidth(equipment and width-128 or inputWidth)
                row.createIcon:ClearAllPoints();row.createIcon:SetPoint("LEFT",row.item,"RIGHT",8,0)
                row.createIcon:SetShown(not equipment)
                row.create:ClearAllPoints();row.create:SetPoint("LEFT",row.createIcon,"RIGHT",8,0);row.create:SetWidth(inputWidth)
                row.create:SetShown(not equipment)
                if equipment then
                    row.item:ClearFocus();row.item:Disable();row.item:EnableMouse(false);row.item:SetText(I.Resolve(entry).name)
                else
                    row.item:Enable();row.item:EnableMouse(true)
                    if not row.item:HasFocus()then W.SetInputValue(row.item,entry.value)end
                    if not row.create:HasFocus()then W.SetInputValue(row.create,entry.createSpell)end
                end
                row.item.placeholder:SetShown(not equipment and row.item:GetText()=="")
                M.MonitorSharing.RefreshClassControls(row,entry,width)
                row.combatVisibility:SetVisibilityState(entry.combatVisibility)
                row.bossVisibility:SetVisibilityState(entry.bossVisibility)
                PreviewIcon(row);row:Show()
            end
            for index=#entries+1,#self.rows do self.rows[index]:Hide()end
            local height=self.rows[1] and self.rows[1]:GetHeight()+44 or 44
            if self:GetHeight()~=height then e.propertyLayoutSignature=nil end
            self:SetHeight(height);self.propertyRow.height=height
        end
    end
end
