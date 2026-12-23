local _, M = ...
local W = M.Widgets
local art = M.ART.."UI\\Designer\\"
local UI = {
    accent={.75,.20,.25,1},
    text={.94,.94,.95,1},
    muted={.64,.66,.69,1},
    panel={.135,.137,.15,1},
    tabTop=42,
    pageTop=69,
    cardTop=77,
    pageBottom=59,
    cardBottom=67,
}
M.EditorInternals.DesignerSkin=UI

function UI.Solid(parent,layer,color,order)
    local texture=parent:CreateTexture(nil,layer,nil,order)
    texture:SetColorTexture(unpack(color))
    return texture
end

function UI.Tint(textures,color)
    for _,texture in ipairs(textures) do texture:SetVertexColor(unpack(color)) end
end

-- Slice a rounded rectangle so its corners stay round at every control size.
function UI.Rounded(parent,radius,inset,layer,order,color,file)
    local edges={0,10/32,22/32,1}
    local inner=radius+inset
    local columns={{"LEFT",inset,"LEFT",inner},{"LEFT",inner,"RIGHT",-inner},{"RIGHT",-inner,"RIGHT",-inset}}
    local rows={{"TOP",-inset,"TOP",-inner},{"TOP",-inner,"BOTTOM",inner},{"BOTTOM",inner,"BOTTOM",inset}}
    local textures={}
    for y,row in ipairs(rows) do
        for x,col in ipairs(columns) do
            local texture=parent:CreateTexture(nil,layer,nil,order)
            texture:SetTexture(art..(file or "Round.tga"))
            texture:SetTexCoord(edges[x],edges[x+1],edges[y],edges[y+1])
            texture:SetPoint("TOPLEFT",parent,row[1]..col[1],col[2],row[2])
            texture:SetPoint("BOTTOMRIGHT",parent,row[3]..col[3],col[4],row[4])
            texture:SetVertexColor(unpack(color))
            textures[#textures+1]=texture
        end
    end
    return textures
end

local symbols={overview=0,Frames=1,Monitors=2,Utilities=3,Boss=4,general=5,ClassVoice=6,lock=7,close=8}
function UI.Icon(parent,key,size,color)
    local index=symbols[key]
    local x,y=index%4,math.floor(index/4)
    local texture=parent:CreateTexture(nil,"ARTWORK")
    texture:SetTexture(art.."Symbols.tga")
    texture:SetTexCoord(x/4,(x+1)/4,y/4,(y+1)/4)
    texture:SetSize(size,size)
    texture:SetVertexColor(unpack(color or UI.text))
    return texture
end

function UI.Circle(parent, size, layer, order, color)
    local texture=parent:CreateTexture(nil,layer,nil,order)
    texture:SetTexture(art.."Circle.tga")
    texture:SetSize(size,size)
    texture:SetPoint("CENTER")
    texture:SetVertexColor(unpack(color))
    return texture
end

function UI.Card(parent,preview)
    local frame=CreateFrame("Frame",nil,parent)
    UI.Rounded(frame,7,0,"BACKGROUND",-2,{.29,.29,.32,1})
    UI.Rounded(frame,6,1,"BACKGROUND",-1,preview and {.061,.064,.075,1} or {.108,.108,.121,1})
    return frame
end

function UI.NavigationRow(row)
    row.bg=UI.Solid(row,"BACKGROUND",{.24,.16,.19,1})
    row.bg:SetAllPoints()
    row.selectionMark=UI.Solid(row,"ARTWORK",UI.accent)
    row.selectionMark:SetSize(2,16)
    row.selectionMark:SetPoint("LEFT",1,0)
    row.divider=UI.Solid(row,"BORDER",{.31,.31,.34,.42})
    row.divider:SetHeight(1)
    row.divider:SetPoint("BOTTOMLEFT",4,0)
    row.divider:SetPoint("BOTTOMRIGHT",-4,0)
    function row:SetNavigationHighlight(selected,hovered)
        self.bg:SetShown(selected or hovered)
        self.selectionMark:SetShown(selected)
        if selected then self.bg:SetColorTexture(.24,.16,.19,1)
        else self.bg:SetColorTexture(.18,.18,.21,1) end
    end
    row:SetNavigationHighlight(false,false)
end

function UI.ActionButtonSurface(button)
    local fill=UI.Rounded(button,5,0,"BACKGROUND",0,{.13,.13,.14,1})
    local accent=UI.Solid(button,"ARTWORK",UI.accent)
    accent:SetWidth(3)
    accent:SetPoint("TOPLEFT",0,-3)
    accent:SetPoint("BOTTOMLEFT",0,3)
    return function(enabled,hover)
        UI.Tint(fill,enabled and (hover and {.24,.15,.18,1} or {.13,.13,.14,1}) or {.12,.12,.13,1})
        accent:SetColorTexture(unpack(enabled and (hover and {1,.19,.25,1} or UI.accent) or {.32,.32,.34,1}))
    end
end

function UI.Button(parent,text,width,height,fn,icon)
    local button=CreateFrame("Button",nil,parent)
    button:SetSize(width,height)
    local paintSurface=UI.ActionButtonSurface(button)
    local label=W.Label(button,text,14)
    label:SetPoint("CENTER",icon and 8 or 0,0)
    label:SetJustifyH("CENTER")
    M:FitLocaleText(label,width-(icon and 41 or 20),9)
    function button:SetText(value) label:SetText(value) end
    if icon then
        local glyph=UI.Icon(button,icon,19)
        glyph:SetPoint("LEFT",14,0)
    end
    button:SetScript("OnClick",fn)
    local function Paint(self)
        local enabled=self:IsEnabled()
        paintSurface(enabled,enabled and self.actionHover)
        label:SetTextColor(unpack(enabled and UI.text or UI.muted))
    end
    button:HookScript("OnEnter",function(self)self.actionHover=true;Paint(self)end)
    button:HookScript("OnLeave",function(self)self.actionHover=false;Paint(self)end)
    button:HookScript("OnShow",function(self)self.actionHover=self:IsMouseOver();Paint(self)end)
    button:HookScript("OnEnable",Paint)
    button:HookScript("OnDisable",Paint)
    Paint(button)
    return button
end

function UI.Window(editor)
    local window=editor.window
    UI.Rounded(window,9,0,"BACKGROUND",-5,{1,1,1,1},"FrameRim.tga")

    local header=window:CreateTexture(nil,"BACKGROUND",nil,-3)
    header:SetTexture(art.."Metal.tga")
    header:SetPoint("TOPLEFT",7,-4)
    header:SetPoint("TOPRIGHT",-7,-4)
    header:SetHeight(26)
    local headerRule=UI.Solid(window,"BACKGROUND",{.36,.29,.23,.8},-2)
    headerRule:SetPoint("TOPLEFT",6,-30)
    headerRule:SetPoint("TOPRIGHT",-6,-30)
    headerRule:SetHeight(1)

    local page=CreateFrame("Frame",nil,window)
    page:SetFrameLevel(window:GetFrameLevel())
    page:EnableMouse(false)
    page:SetPoint("TOPLEFT",14,-UI.pageTop)
    page:SetPoint("BOTTOMRIGHT",-14,UI.pageBottom)
    UI.Rounded(page,7,0,"BACKGROUND",-4,{.31,.30,.32,1})
    UI.Rounded(page,6,1,"BACKGROUND",-3,UI.panel)
    local shade=page:CreateTexture(nil,"BACKGROUND",nil,-2)
    shade:SetTexture(art.."PageShade.tga")
    shade:SetPoint("TOPLEFT",1,-7)
    shade:SetPoint("BOTTOMRIGHT",-1,7)
    editor.pageSkin=page

    local footer=UI.Solid(window,"BACKGROUND",{.126,.113,.114,1},-3)
    footer:SetPoint("BOTTOMLEFT",8,7)
    footer:SetPoint("BOTTOMRIGHT",-8,7)
    footer:SetHeight(40)
    local rule=UI.Solid(window,"BACKGROUND",{.27,.24,.25,1},-2)
    rule:SetPoint("BOTTOMLEFT",8,47)
    rule:SetPoint("BOTTOMRIGHT",-8,47)
    rule:SetHeight(1)
    local title=W.Label(window,M.optionsTitle,13)
    title:SetPoint("CENTER",header,"CENTER",0,0)
    title:SetJustifyH("CENTER")
    title:SetTextColor(.96,.78,.39)
    M:FitLocaleText(title,635,9)
    editor.windowTitle=title

    local badge=CreateFrame("Frame",nil,window)
    badge:SetSize(64,64)
    badge:SetPoint("TOPLEFT",-8,9)
    badge:SetFrameLevel(window:GetFrameLevel()+12)
    badge:EnableMouse(false)
    local ring=badge:CreateTexture(nil,"BACKGROUND")
    ring:SetTexture(art.."BadgeRing.tga")
    ring:SetAllPoints()
    local face=badge:CreateTexture(nil,"ARTWORK")
    face:SetPoint("TOPLEFT",6,-6)
    face:SetPoint("BOTTOMRIGHT",-6,6)
    face:SetTexture(M:TextureFile(M.ART.."UI\\SettingsMedallion.png"))
    face:SetTexCoord(.25,.75,.245,.745)
    local mask=badge:CreateMaskTexture()
    mask:SetTexture("Interface\\CHARACTERFRAME\\TempPortraitAlphaMask","CLAMPTOBLACKADDITIVE","CLAMPTOBLACKADDITIVE")
    mask:SetAllPoints(face)
    face:AddMaskTexture(mask)
    editor.logo,editor.logoBackground,editor.logoMask=face,ring,mask

    local close=CreateFrame("Button",nil,window)
    close:SetSize(25,25)
    close:SetPoint("TOPRIGHT",-6,-5)
    UI.Rounded(close,5,0,"BACKGROUND",0,{.59,.46,.31,1})
    UI.Rounded(close,4,1,"BACKGROUND",1,{.14,.105,.09,1})
    local closeFill=UI.Rounded(close,3,3,"BACKGROUND",2,{.33,.085,.08,1})
    UI.Icon(close,"close",23,{1,.71,.27,1}):SetPoint("CENTER")
    close:SetScript("OnEnter",function() UI.Tint(closeFill,{.59,.16,.13,1}) end)
    close:SetScript("OnLeave",function() UI.Tint(closeFill,{.33,.085,.08,1}) end)
    close:SetScript("OnClick",function() window:Hide() end)
    W.SetControlTooltip(close,"关闭")
    editor.close=close
end

local function TabArt(tab,file,order,bottomInset)
    local uv={0,24/128,104/128,1}
    local columns={{"LEFT",0,"LEFT",24},{"LEFT",24,"RIGHT",-24},{"RIGHT",-24,"RIGHT",0}}
    local result={}
    for i,col in ipairs(columns) do
        local texture=tab:CreateTexture(nil,"BACKGROUND",nil,order)
        texture:SetTexture(art..file..".tga")
        texture:SetTexCoord(uv[i],uv[i+1],0,1)
        texture:SetPoint("TOPLEFT",tab,"TOP"..col[1],col[2],0)
        texture:SetPoint("BOTTOMRIGHT",tab,"BOTTOM"..col[3],col[4],bottomInset or 0)
        result[i]=texture
    end
    return result
end

function UI.Tab(parent,text,key,fn)
    local button=CreateFrame("Button",nil,parent)
    button:SetSize(104,28)
    local idle=TabArt(button,"TabIdle",0,3)
    local active=TabArt(button,"Tab",1)
    local edge=TabArt(button,"TabEdge",2)
    UI.Tint(active,UI.panel)
    UI.Tint(edge,{.32,.33,.36,1})
    local iconSize,gap=16,6
    local glyph=UI.Icon(button,key,iconSize)
    local label=W.Label(button,text,13)
    label:SetJustifyH("CENTER")
    button.label,button.glyph=label,glyph

    function button:LayoutCaption()
        local available=math.max(1,self:GetWidth()-iconSize-gap-24)
        M:FitLocaleText(label,available,9)
        local measure=label.GetUnboundedStringWidth or label.GetStringWidth
        local textWidth=math.min(available,math.max(0,measure(label) or 0))
        glyph:ClearAllPoints()
        glyph:SetPoint("CENTER",self,"CENTER",-(textWidth+gap)/2,0)
        label:ClearAllPoints()
        label:SetPoint("CENTER",self,"CENTER",(iconSize+gap)/2,0)
    end
    local setText=label.SetText
    function label:SetText(value)
        setText(self,value)
        button:LayoutCaption()
    end
    button:SetScript("OnSizeChanged",button.LayoutCaption)
    button:LayoutCaption()
    local function Update()
        local enabled=button.active
        for _,region in ipairs(idle) do region:SetShown(not enabled) end
        for _,region in ipairs(active) do region:SetShown(enabled) end
        for _,region in ipairs(edge) do region:SetShown(enabled) end
        UI.Tint(idle,button.hover and {.17,.17,.19,1} or {.106,.106,.119,1})
        local color=(enabled or button.hover) and UI.text or UI.muted
        glyph:SetVertexColor(unpack(color))
        label:SetTextColor(unpack(color))
    end
    function button:SetActive(value)
        self.active=value
        self:LayoutCaption()
        Update()
    end
    button:SetScript("OnEnter",function() button.hover=true; Update() end)
    button:SetScript("OnLeave",function() button.hover=false; Update() end)
    button:SetScript("OnClick",fn)
    button:SetActive(false)
    W.SetControlTooltip(button,text)
    return button
end
