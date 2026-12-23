local _, M = ...
local W = M.Widgets
local art = M.ART.."UI\\Designer\\"
local UI = {
    accent={.75,.20,.25,1},
    text={.94,.94,.95,1},
    muted={.64,.66,.69,1},
    panel={.135,.137,.15,1},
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
function UI.Rounded(parent,radius,inset,layer,order,color)
    local edges={0,10/32,22/32,1}
    local inner=radius+inset
    local columns={{"LEFT",inset,"LEFT",inner},{"LEFT",inner,"RIGHT",-inner},{"RIGHT",-inner,"RIGHT",-inset}}
    local rows={{"TOP",-inset,"TOP",-inner},{"TOP",-inner,"BOTTOM",inner},{"BOTTOM",inner,"BOTTOM",inset}}
    local textures={}
    for y,row in ipairs(rows) do
        for x,col in ipairs(columns) do
            local texture=parent:CreateTexture(nil,layer,nil,order)
            texture:SetTexture(art.."Round.tga")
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

function UI.Button(parent,text,width,height,fn,icon)
    local button=CreateFrame("Button",nil,parent)
    button:SetSize(width,height)
    local border=UI.Rounded(button,6,0,"BACKGROUND",0,{.34,.35,.38,1})
    local fill=UI.Rounded(button,5,1,"BACKGROUND",1,{.17,.17,.19,1})
    local label=W.Label(button,text,14)
    label:SetPoint("CENTER",icon and 8 or 0,0)
    label:SetJustifyH("CENTER")
    M:FitLocaleText(label,width-(icon and 41 or 20),9)
    if icon then
        local glyph=UI.Icon(button,icon,19)
        glyph:SetPoint("LEFT",14,0)
    end
    button:SetScript("OnClick",fn)
    button:SetScript("OnEnter",function()
        if not button:IsEnabled() then return end
        UI.Tint(border,{.62,.35,.39,1})
        UI.Tint(fill,{.23,.19,.21,1})
    end)
    button:SetScript("OnLeave",function()
        UI.Tint(border,{.34,.35,.38,1})
        UI.Tint(fill,{.17,.17,.19,1})
    end)
    return button
end

function UI.Window(editor)
    local window=editor.window
    UI.Rounded(window,9,0,"BACKGROUND",-4,{.45,.36,.26,1})
    UI.Rounded(window,8,1,"BACKGROUND",-3,{.084,.084,.095,.99})
    local header=window:CreateTexture(nil,"BACKGROUND",nil,-2)
    header:SetTexture(art.."Metal.tga")
    header:SetPoint("TOPLEFT",8,-3)
    header:SetPoint("TOPRIGHT",-8,-3)
    header:SetHeight(27)
    local headerRule=UI.Solid(window,"BACKGROUND",{.42,.33,.23,.70},-1)
    headerRule:SetPoint("TOPLEFT",5,-30)
    headerRule:SetPoint("TOPRIGHT",-5,-30)
    headerRule:SetHeight(1)
    local footer=UI.Solid(window,"BACKGROUND",{.124,.113,.113,1},-2)
    footer:SetPoint("BOTTOMLEFT",6,6)
    footer:SetPoint("BOTTOMRIGHT",-6,6)
    footer:SetHeight(41)
    local rule=UI.Solid(window,"BACKGROUND",{.25,.23,.24,1},-1)
    rule:SetPoint("BOTTOMLEFT",6,47)
    rule:SetPoint("BOTTOMRIGHT",-6,47)
    rule:SetHeight(1)
    local title=W.Label(window,M.optionsTitle,13)
    title:SetPoint("TOP",0,-8)
    title:SetJustifyH("CENTER")
    title:SetTextColor(.96,.78,.39)
    M:FitLocaleText(title,635,9)
    editor.windowTitle=title

    local badge=CreateFrame("Frame",nil,window)
    badge:SetSize(52,52)
    badge:SetPoint("TOPLEFT",4,-2)
    badge:SetFrameLevel(window:GetFrameLevel()+12)
    badge:EnableMouse(false)
    local ring=UI.Rounded(badge,25,0,"BACKGROUND",-1,{.45,.36,.26,1})
    UI.Rounded(badge,24,1,"BACKGROUND",0,{.075,.08,.09,1})
    local face=badge:CreateTexture(nil,"ARTWORK")
    face:SetPoint("TOPLEFT",2,-2)
    face:SetPoint("BOTTOMRIGHT",-2,2)
    face:SetTexture(M:TextureFile(M.ART.."UI\\SettingsMedallion.png"))
    face:SetTexCoord(.22,.78,.215,.775)
    local mask=badge:CreateMaskTexture()
    mask:SetTexture("Interface\\CHARACTERFRAME\\TempPortraitAlphaMask","CLAMPTOBLACKADDITIVE","CLAMPTOBLACKADDITIVE")
    mask:SetAllPoints(face)
    face:AddMaskTexture(mask)
    editor.logo,editor.logoBackground,editor.logoMask=face,ring,mask

    local close=CreateFrame("Button",nil,window)
    close:SetSize(23,23)
    close:SetPoint("TOPRIGHT",-7,-5)
    local closeFill=UI.Rounded(close,5,0,"BACKGROUND",0,{.28,.14,.16,1})
    UI.Icon(close,"close",21,{.96,.77,.73,1}):SetPoint("CENTER")
    close:SetScript("OnEnter",function() UI.Tint(closeFill,UI.accent) end)
    close:SetScript("OnLeave",function() UI.Tint(closeFill,{.28,.14,.16,1}) end)
    close:SetScript("OnClick",function() window:Hide() end)
    W.SetControlTooltip(close,"关闭")
    editor.close=close
end

local function TabArt(tab,file,order)
    local uv={0,24/128,104/128,1}
    local columns={{"LEFT",0,"LEFT",24},{"LEFT",24,"RIGHT",-24},{"RIGHT",-24,"RIGHT",0}}
    local result={}
    for i,col in ipairs(columns) do
        local texture=tab:CreateTexture(nil,"BACKGROUND",nil,order)
        texture:SetTexture(art..file..".tga")
        texture:SetTexCoord(uv[i],uv[i+1],0,1)
        texture:SetPoint("TOPLEFT",tab,"TOP"..col[1],col[2],0)
        texture:SetPoint("BOTTOMRIGHT",tab,"BOTTOM"..col[3],col[4],0)
        result[i]=texture
    end
    return result
end

function UI.Tab(parent,text,key,fn)
    local button=CreateFrame("Button",nil,parent)
    button:SetSize(104,28)
    local idle=TabArt(button,"TabIdle",0)
    local active=TabArt(button,"Tab",1)
    local edge=TabArt(button,"TabEdge",2)
    UI.Tint(active,UI.panel)
    UI.Tint(edge,{.32,.33,.36,1})
    local indicator=UI.Solid(button,"ARTWORK",UI.accent)
    indicator:SetSize(13,2)
    indicator:SetPoint("BOTTOM",0,3)
    local glyph=UI.Icon(button,key,16)
    glyph:SetPoint("LEFT",19,0)
    local label=W.Label(button,text,13)
    label:SetPoint("LEFT",glyph,"RIGHT",5,-.5)
    button.label=label
    local function Update()
        local enabled=button.active
        for _,region in ipairs(idle) do region:SetShown(not enabled) end
        for _,region in ipairs(active) do region:SetShown(enabled) end
        for _,region in ipairs(edge) do region:SetShown(enabled) end
        indicator:SetShown(enabled)
        UI.Tint(idle,button.hover and {.17,.17,.19,1} or {.106,.106,.119,1})
        local color=(enabled or button.hover) and UI.text or UI.muted
        glyph:SetVertexColor(unpack(color))
        label:SetTextColor(unpack(color))
    end
    function button:SetActive(value)
        self.active=value
        Update()
    end
    button:SetScript("OnEnter",function() button.hover=true; Update() end)
    button:SetScript("OnLeave",function() button.hover=false; Update() end)
    button:SetScript("OnClick",fn)
    button:SetActive(false)
    W.SetControlTooltip(button,text)
    return button
end
