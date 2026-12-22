local _,M=...
local W,R=M.Widgets,M.Renderer
local unpack=unpack or table.unpack
local private=M.EditorInternals
local moduleGroupColors=private.moduleGroupColors
local RoundOffset=private.RoundOffset
local Selected=private.Selected
local InMainPreview=private.InMainPreview
local PreviewModuleID=private.PreviewModuleID
local UpdatePreviewGrid=private.UpdatePreviewGrid
local HitCandidates=private.HitCandidates
local OverlapMenu=private.OverlapMenu
local UpdateModuleColors=private.UpdateModuleColors
local BuildProperties=private.BuildProperties

local function BindPreviewWheel(input,canvas,preview,onZoom)
    input:EnableMouseWheel(true)
    input:SetScript("OnMouseWheel",function(_,delta)
        if not canvas:IsVisible() or not M.Compat.MouseOver(canvas)
            or preview.drag or preview.monitorDrag or preview.pendingOverlap then return end
        local old=preview.previewZoom or 1
        local zoom=M.Clamp(old*1.15^delta,.5,2)
        if zoom==old then return end
        preview.previewZoom=zoom
        onZoom()
    end)
end

function M:OpenDesigner()
    if self.moveMode then self:StopFrameMoveMode(true);return end
    if self.editor then
        local f=self.editor.window
        if f:IsShown() then f:Hide() else f:Show();self:RefreshEditor() end
        return
    end
    local e={rows={},scope="all",panX=0,panY=0};self.editor=e
    e.groupColors={}
    for index,color in ipairs(moduleGroupColors) do e.groupColors[index]={index=index,color={unpack(color)}} end
    local f=CreateFrame("Frame","MangUIUFOptions",UIParent,"PortraitFrameTemplate");e.window=f
    f:Hide()
    f:SetSize(820,760);f:SetScale(math.min(1,(UIParent:GetWidth()-40)/820,(UIParent:GetHeight()-40)/760));f:SetPoint("CENTER")
    f:SetFrameStrata("DIALOG");f:SetFrameLevel(100);f:EnableMouse(true);f:SetMovable(true);f:RegisterForDrag("LeftButton");f:SetClampedToScreen(false)
    f:SetToplevel(true)
    f:HookScript("OnShow",function(self)
        local stack=_G.MangUIOptionsWindowStack
        if stack then stack:Register(self) end
    end)
    f:SetScript("OnDragStart",function(self)self:StartMoving()end);f:SetScript("OnDragStop",function(self)self:StopMovingOrSizing()end)
    if f.Bg then f.Bg:SetColorTexture(.12,.12,.13,.8) end
    local frameName=f.GetName and f:GetName() or "MangUIUFOptions"
    local nativeTitle=f.TitleText or (f.TitleContainer and f.TitleContainer.TitleText) or _G[frameName.."TitleText"]
    if not nativeTitle then
        nativeTitle=f:CreateFontString(nil,"OVERLAY","GameFontNormalLarge")
        nativeTitle:SetPoint("TOP",0,-5)
    end
    nativeTitle:SetText(self.optionsTitle);nativeTitle:SetTextColor(1,.82,0)
    local portrait=f.Portrait or _G[frameName.."Portrait"] or (f.PortraitContainer and f.PortraitContainer.portrait) or f.portrait
    if portrait then
        -- Keep each native template's opening. Titan's legacy ring uses the
        -- existing alignment confirmed in that client.
        if M.Compat.interface==38001 and not f.PortraitContainer then
            portrait:ClearAllPoints()
            portrait:SetPoint("TOPLEFT",f,"TOPLEFT",-10,11)
        end
        local parent=portrait:GetParent()
        local opening=(f.PortraitContainer and f.PortraitContainer.CircleMask) or f.CircleMask or portrait
        local background=parent:CreateTexture(nil,"OVERLAY",nil,-2)
        background:SetAllPoints(opening);background:SetColorTexture(27/255,25/255,26/255,1)
        local logo=parent:CreateTexture(nil,"OVERLAY",nil,-1)
        -- Show only the central medallion in the native portrait opening.
        logo:SetTexture(M:TextureFile("Interface\\AddOns\\MangUI\\Assets\\UI\\SettingsMedallion.png"));logo:SetTexCoord(.22,.78,.215,.775)
        logo:SetAllPoints(background)
        local mask=parent:CreateMaskTexture()
        mask:SetTexture("Interface\\CHARACTERFRAME\\TempPortraitAlphaMask","CLAMPTOBLACKADDITIVE","CLAMPTOBLACKADDITIVE")
        mask:SetAllPoints(background);background:AddMaskTexture(mask);logo:AddMaskTexture(mask)
        portrait:Hide()
        e.logo,e.logoBackground,e.logoMask=logo,background,mask
    end
    local nativeClose=f.CloseButton or _G[frameName.."CloseButton"]
    if nativeClose then nativeClose:SetScript("OnClick",function()f:Hide()end) end
    UISpecialFrames=UISpecialFrames or {};table.insert(UISpecialFrames,"MangUIUFOptions")
    M.FooterLinks.Attach(e)
    M.ReleaseNotes.Attach(f)
    e.status=W.Label(f,"",11);e.status:SetPoint("BOTTOMLEFT",18,18);e.status:SetWidth(680);e.status:SetTextColor(.7,.75,.8)
    M.CPUUsage.Attach(e)
    local P=M.Packages
    e.tabs={};e.lastSelection={}
    local function Activate(key)
        for id,tab in pairs(e.tabs) do tab:SetActive(key==id) end
        e.modeTab:SetActive(key=="overview");e.generalTab:SetActive(key=="general")
    end
    e.activate=Activate
    local function ShowSection(group,index)
        if M.general then M.general:Hide() end
        e.modePanel:Hide()
        if e.overlap then e.overlap:Hide() end
        local id=e.lastSelection[group.key]
        if not id or not M.byID[id] or not private.ModuleAvailable(id) then
            for _,candidate in ipairs(group.ids) do
                if M.byID[candidate] and private.ModuleAvailable(candidate) then id=candidate;break end
            end
        end
        if not id then return end
        e.section=group.key;e.sectionIndex=index
        Activate(group.key)
        e.left:Show();e.canvas:Show();e.right:Show()
        e.tree:SetVerticalScroll(0);e.propScroll:SetVerticalScroll(0);e.refit=true
        private.SetSelection(id)
    end
    local function RefreshMode()
        local minimal=M.DisplayModes.Minimal()
        e.standardMode:SetCurrent(not minimal)
        e.minimalMode:SetCurrent(minimal)
        e.standardMode.previewDirty=true;e.minimalMode.previewDirty=true
    end
    local function Overview()
        if M.general then M.general:Hide() end
        if e.overlap then e.overlap:Hide() end
        if M.commitRefreshToken then M:FlushCommit() end
        Activate("overview")
        e.left:Hide();e.canvas:Hide();e.right:Hide()
        e.modePanel:Show();RefreshMode()
    end
    e.modeTab=W.Tab(f,"总览",Overview)
    e.modeTab:SetPoint("TOPLEFT",72,-36);e.modeTab:SetActive(false)
    local previous,tabCount=e.modeTab,2
    local function AddTab(group,index)
        local tab=W.Tab(f,group.label,function()ShowSection(group,index)end)
        tab:SetPoint("LEFT",previous,"RIGHT",3,0)
        tabCount=tabCount+1;previous=tab;e.tabs[group.key]=tab
    end
    for index,group in ipairs(P.groups) do
        if P.active[group.key] then AddTab(group,index) end
    end
    e.modePanel=W.Panel(f)
    e.modePanel:SetPoint("TOPLEFT",14,-61);e.modePanel:SetPoint("BOTTOMRIGHT",-14,49)
    local function ModeCard(mode,label,description)
        if not P.active.Frames then
            label=mode=="standard" and "标准布局" or "极简布局"
            description=M:SettingTooltip(label)
        end
        local card=CreateFrame("Button",nil,e.modePanel)
        card:SetSize(365,285);card:SetShown(next(e.tabs)~=nil)
        card:RegisterForClicks("LeftButtonUp")
        W.SetControlTooltip(card,label,description)
        local border=card:CreateTexture(nil,"BACKGROUND")
        border:SetAllPoints(card)
        local content=card:CreateTexture(nil,"BACKGROUND",nil,1)
        content:SetPoint("TOPLEFT",card,"TOPLEFT",2,-2)
        content:SetPoint("BOTTOMRIGHT",card,"BOTTOMRIGHT",-2,2)
        content:SetColorTexture(.095,.105,.125,1)
        local canvas=W.Panel(card);card.previewCanvas=canvas
        canvas:SetPoint("TOPLEFT",card,"TOPLEFT",8,-8)
        canvas:SetPoint("TOPRIGHT",card,"TOPRIGHT",-8,-8)
        canvas:SetHeight(172)
        canvas:SetBackdropColor(.035,.04,.05,.6)
        canvas:SetBackdropBorderColor(.34,.34,.36,.9)
        canvas:EnableMouse(false)
        local grid=CreateFrame("Frame",nil,canvas)
        grid:SetPoint("TOPLEFT",canvas,"TOPLEFT",5,-5)
        grid:SetPoint("BOTTOMRIGHT",canvas,"BOTTOMRIGHT",-5,5)
        grid:SetClipsChildren(true);grid:EnableMouse(false)
        local gridView={canvas=grid,gridFrame=grid,gridLines={}}
        card.previewGrid=gridView
        grid:SetScript("OnSizeChanged",function(_,width,height)UpdatePreviewGrid(gridView,width,height)end)
        grid:SetScript("OnShow",function()UpdatePreviewGrid(gridView)end)
        local art=CreateFrame("Frame",nil,canvas)
        art:SetAllPoints(canvas);art:SetFrameLevel(grid:GetFrameLevel()+1)
        art:EnableMouse(false)
        local stage=CreateFrame("Frame",nil,canvas)
        stage:SetPoint("CENTER",canvas,"CENTER")
        stage:SetFrameLevel(grid:GetFrameLevel()+1)
        stage:EnableMouse(false);canvas:SetClipsChildren(true)
        BindPreviewWheel(canvas,canvas,gridView,function()
            UpdatePreviewGrid(gridView)
            if card.previewFit then stage:SetScale(card.previewFit*gridView.previewZoom) end
        end)
        -- The two cards use the same scene, viewport and renderer as Design.
        -- Wait for the card's measured width before setting its viewport.
        canvas:SetScript("OnUpdate",function(_,elapsed)
            if not P.active.Frames then return end
            if card.previewDirty then
                local width=canvas:GetWidth()
                if not width or width<20 or not e.canvas then return end
                card.previewDirty=nil
                local reference=math.max(1,e.canvas:GetWidth())
                local fit=math.min((width-10)/reference,(canvas:GetHeight()-10)/200)
                card.previewFit=fit
                stage:SetSize(reference,200);stage:SetScale(fit*(gridView.previewZoom or 1))
                local design=M.DisplayModes.MainPreviewDesign(mode)
                if not design then return end
                local view=card.previewView
                if not view then
                    view=R.New(stage,true)
                    view.hidden={};view.previewScope="mainComposite";view.selected="mainComposite"
                    card.previewView=view
                    art:SetFrameLevel(view.root:GetFrameLevel()+500)
                end
                view.root:SetScale(UIParent:GetEffectiveScale()/math.max(.001,e.canvas:GetEffectiveScale()))
                R.Apply(view,design)
                local geo=M:Geometry(view.byID)
                local center=geo[mode=="minimal" and "minimalHealth" or "wabc757f81ee"]
                view.root:ClearAllPoints()
                view.root:SetPoint("CENTER",stage,"CENTER",center and -center.x or 0,center and -center.y or 0)
            end
            if card.previewView then R.Animate(card.previewView) end
        end)
        art:SetShown(P.active.Frames==true)
        local axes=art:CreateTexture(nil,"OVERLAY")
        axes:SetTexture(M:TextureFile("Interface\\AddOns\\MangUI\\Assets\\UI\\PreviewXY.tga"))
        axes:SetSize(27,27);axes:SetPoint("TOPLEFT",art,"TOPLEFT",10,-10)
        local hint=W.Label(art,"点击预览图切换模式",11)
        hint:SetTextColor(.7,.75,.8);hint:SetPoint("BOTTOMLEFT",art,"BOTTOMLEFT",10,10)
        M:FitLocaleText(hint,321,9)
        local mouse=art:CreateTexture(nil,"OVERLAY")
        mouse:SetAtlas("newplayertutorial-icon-mouse-leftbutton",true)
        local mw,mh=math.max(1,mouse:GetWidth()),math.max(1,mouse:GetHeight())
        local ratio=math.min(56/mw,36/mh)
        mouse:SetSize(mw*ratio,mh*ratio)
        mouse:SetPoint("BOTTOMLEFT",hint,"TOPLEFT",0,6)
        if not P.active.Frames then
            local text=W.Label(canvas,mode=="standard" and "01" or "02",42)
            text:SetPoint("CENTER");text:SetTextColor(.88,.7,.36)
        end
        local caption=W.Label(card,label,18)
        caption:SetPoint("TOP",canvas,"BOTTOM",0,-12);caption:SetJustifyH("CENTER")
        M:FitLocaleText(caption,270,12)
        local details=W.Label(card,description,12)
        details:SetPoint("TOPLEFT",card,"TOPLEFT",18,-223)
        details:SetPoint("TOPRIGHT",card,"TOPRIGHT",-18,-223)
        details:SetJustifyH("LEFT");details:SetJustifyV("TOP");details:SetWordWrap(true)
        details:SetTextColor(.72,.77,.84)
        local check=card:CreateTexture(nil,"OVERLAY")
        check:SetTexture("Interface\\Buttons\\UI-CheckBox-Check")
        check:SetSize(28,28);check:SetPoint("RIGHT",card,"TOPRIGHT",-12,-201)
        check:SetVertexColor(1,.86,.42)
        local function Update(self)
            if self.current then
                border:SetColorTexture(.86,.64,.24,1)
                caption:SetTextColor(1,.83,.45)
            elseif self.hovering then
                border:SetColorTexture(.66,.72,.79,1)
                caption:SetTextColor(1,1,1)
            else
                border:SetColorTexture(.28,.32,.38,1)
                caption:SetTextColor(.84,.87,.92)
            end
            check:SetShown(self.current==true)
        end
        function card:SetCurrent(current) self.current=current;Update(self) end
        card:SetScript("OnEnter",function(self) self.hovering=true;Update(self) end)
        card:SetScript("OnLeave",function(self) self.hovering=false;Update(self) end)
        card:SetScript("OnClick",function()
            M.DisplayModes.Switch(mode);RefreshMode()
        end)
        return card
    end
    e.standardMode=ModeCard("standard","标准模式",
        "同时查看玩家和目标的详细信息，适合地下城、团队副本或需要密切关注目标的战斗。")
    e.minimalMode=ModeCard("minimal","极简模式",
        "只保留玩家生命、能量和职业资源，目标信息看姓名板，适合野外任务、练级和探索。")
    e.standardMode:SetPoint("TOPRIGHT",e.modePanel,"TOP",-8,-16)
    e.minimalMode:SetPoint("TOPLEFT",e.modePanel,"TOP",8,-16)
    e.modePanel:Hide()
    e.generalTab=W.Tab(f,"其他",function()M:OpenGeneral()end);e.generalTab:SetPoint("LEFT",previous,"RIGHT",3,0)
    local width=math.min(102,math.floor(492/tabCount)-3)
    local function Fit(tab) tab:SetWidth(width);M:FitLocaleText(tab.label,width-12,9) end
    Fit(e.modeTab);Fit(e.generalTab)
    for _,tab in pairs(e.tabs) do Fit(tab) end
    local function Shortcut(group,index)
        local button=W.Button(e.modePanel,group.label,365,function()ShowSection(group,index)end)
        button:SetPoint("TOPLEFT",23+((index-1)%2)*381,(next(e.tabs) and -326 or -26)-math.floor((index-1)/2)*96)
        button:SetHeight(76)
        if not P.active[group.key] then
            button:Disable()
            local state=W.Label(button,"未加载",10)
            state:SetPoint("BOTTOM",0,9);state:SetTextColor(.6,.6,.6)
        end
    end
    for index,group in ipairs(P.groups) do Shortcut(group,index) end
    e.left=W.Panel(f);e.left:SetPoint("TOPLEFT",14,-61);e.left:SetPoint("BOTTOMLEFT",14,49);e.left:SetWidth(245)
    e.left:SetBackdropColor(.12,.12,.13,.6)
    e.canvas=W.Panel(f);e.canvas:SetPoint("TOPLEFT",e.left,"TOPRIGHT",8,0);e.canvas:SetPoint("TOPRIGHT",f,"TOPRIGHT",-14,-61);e.canvas:SetHeight(200);e.previewHeight=200
    e.canvas:SetBackdropColor(.035,.04,.05,.6);e.canvas:SetClipsChildren(true)
    e.gridFrame=CreateFrame("Frame",nil,e.canvas)
    e.gridFrame:SetAllPoints(e.canvas);e.gridFrame:SetFrameLevel(e.canvas:GetFrameLevel()+1)
    e.gridFrame:EnableMouse(false)
    e.gridLines={}
    e.canvas:SetScript("OnSizeChanged",function(_,width,height)UpdatePreviewGrid(e,width,height)end)
    e.canvas:SetScript("OnShow",function()UpdatePreviewGrid(e)end)
    UpdatePreviewGrid(e)
    e.right=W.Panel(f);e.right:SetPoint("TOPLEFT",e.canvas,"BOTTOMLEFT",0,-8);e.right:SetPoint("BOTTOMRIGHT",f,"BOTTOMRIGHT",-14,49)
    e.right:SetBackdropColor(.12,.12,.13,.6)
    e.view=R.New(e.canvas,true)
    e.unlockMove=CreateFrame("Button",nil,f);e.unlockMove:SetSize(190,27);e.unlockMove:SetPoint("TOPRIGHT",-61,-33);e.unlockMove:SetShown(next(e.tabs)~=nil)
    e.unlockMove.base=e.unlockMove:CreateTexture(nil,"BACKGROUND");e.unlockMove.base:SetAllPoints()
    e.unlockMove.base:SetTexture("Interface\\BUTTONS\\UI-Listbox-Highlight2.blp")
    e.unlockMove.base:SetBlendMode("ADD");e.unlockMove.base:SetVertexColor(.7,.7,.7,.18)
    e.unlockMove.icon=e.unlockMove:CreateTexture(nil,"OVERLAY");e.unlockMove.icon:SetSize(28.8,28.8)
    e.unlockMove.icon:SetAtlas("GM-icon-visible-hover",false)
    e.unlockMove.label=W.Label(e.unlockMove,"解锁移动模式",13);e.unlockMove.label:SetPoint("CENTER",e.unlockMove,"CENTER",(e.unlockMove.icon:GetWidth()+6)/2,0)
    M:FitLocaleText(e.unlockMove.label,155,9)
    e.unlockMove.icon:SetPoint("RIGHT",e.unlockMove.label,"LEFT",-6,0)
    e.unlockMove:SetScript("OnClick",function()M:StartUnlockedMoveMode()end)
    e.unlockMove:SetScript("OnEnter",function(self)self.base:SetVertexColor(.85,.85,.85,.28)end)
    e.unlockMove:SetScript("OnLeave",function(self)self.base:SetVertexColor(.7,.7,.7,.18)end)
    private.BindMoveTooltip(e)
    e.unlockMove.bottomEdge=e.unlockMove:CreateTexture(nil,"BORDER")
    e.unlockMove.bottomEdge:SetColorTexture(.45,.45,.45,.075);e.unlockMove.bottomEdge:SetHeight(1)
    e.unlockMove.bottomEdge:SetPoint("BOTTOMLEFT");e.unlockMove.bottomEdge:SetPoint("BOTTOMRIGHT")
    e.unlockMove.topEdge=e.unlockMove:CreateTexture(nil,"BORDER")
    e.unlockMove.topEdge:SetColorTexture(.45,.45,.45,.075);e.unlockMove.topEdge:SetHeight(1)
    e.unlockMove.topEdge:SetPoint("TOPLEFT");e.unlockMove.topEdge:SetPoint("TOPRIGHT")
    e.tree,e.treeContent=W.Scroll(e.left);e.tree:SetPoint("TOPLEFT",9,-12);e.tree:SetPoint("BOTTOMRIGHT",-29,12);e.treeContent:SetWidth(211)
    e.treeContent:SetScript("OnUpdate",function(_,elapsed)UpdateModuleColors(e,elapsed)end)
    BuildProperties(e)
    -- The main player/target composite supports local preview dragging.
    e.input=CreateFrame("Frame",nil,e.canvas);e.input:SetAllPoints();e.input:SetFrameLevel(5000);e.input:EnableMouse(true)
    BindPreviewWheel(e.input,e.canvas,e,function()M:RefreshPreviewZoom()end)
    e.input:RegisterEvent("GLOBAL_MOUSE_DOWN")
    e.input:RegisterEvent("GLOBAL_MOUSE_UP")
    e.input:SetScript("OnEvent",function(_,event,button)
        private.MonitorCanvasMouseEvent(e,event,button)
        private.ChatDragMouseEvent(e,event,button)
    end)
    e.previewXYIcon=e.gridFrame:CreateTexture(nil,"OVERLAY")
    e.previewXYIcon:SetTexture(M:TextureFile("Interface\\AddOns\\MangUI\\Assets\\UI\\PreviewXY.tga"))
    e.previewXYIcon:SetSize(27,27);e.previewXYIcon:Hide()
    e.previewDragHint=W.Label(e.input,"预览视窗中各元素可拖动",11)
    e.previewDragHint:SetPoint("BOTTOMLEFT",10,10)
    e.previewDragHint:SetTextColor(.7,.75,.8);e.previewDragHint:Hide()
    e.previewMonitorHint=W.Label(e.input,"鼠标拖动图标排序",11)
    e.previewMonitorHint:SetPoint("TOPLEFT",10,-10)
    e.previewMonitorHint:SetTextColor(.7,.75,.8);e.previewMonitorHint:Hide()
    e.monitorGlow=CreateFrame("Frame",nil,e.input,"BackdropTemplate")
    e.monitorGlow:SetBackdrop({bgFile="Interface\\Buttons\\WHITE8X8",edgeFile="Interface\\Tooltips\\UI-Tooltip-Border",edgeSize=10})
    e.monitorGlow:SetBackdropColor(1,1,1,.16);e.monitorGlow:SetBackdropBorderColor(1,1,1,1)
    e.monitorGlow:EnableMouse(false);e.monitorGlow:Hide()
    local insert=CreateFrame("Frame",nil,e.input);e.monitorInsert=insert
    insert:SetWidth(2);insert:EnableMouse(false);insert:Hide()
    local function FadeLineHalf(top)
        local beam=insert:CreateTexture(nil,"ARTWORK")
        beam:SetPoint("TOPLEFT",insert,top and "TOPLEFT" or "LEFT")
        beam:SetPoint("BOTTOMRIGHT",insert,top and "RIGHT" or "BOTTOMRIGHT")
        beam:SetColorTexture(1,1,1,1)
        local bottomAlpha,topAlpha=top and 1 or 0,top and 0 or 1
        if beam.SetGradient and CreateColor then
            beam:SetGradient("VERTICAL",CreateColor(1,1,1,bottomAlpha),CreateColor(1,1,1,topAlpha))
        elseif beam.SetGradientAlpha then
            beam:SetGradientAlpha("VERTICAL",1,1,1,bottomAlpha,1,1,1,topAlpha)
        end
    end
    FadeLineHalf(true);FadeLineHalf(false)
    e.monitorGhost=CreateFrame("Frame",nil,e.input)
    e.monitorGhost:SetFrameStrata("TOOLTIP");e.monitorGhost:EnableMouse(false);e.monitorGhost:Hide()
    e.monitorGhost.texture=e.monitorGhost:CreateTexture(nil,"ARTWORK");e.monitorGhost.texture:SetAllPoints()
    e.input:HookScript("OnHide",function()
        private.CancelMonitorDrag(e);e.monitorGlow:Hide()
        if e.worldMarkerPreview then e.worldMarkerPreview:Hide()end
    end)
    e.previewDistanceHint=W.Label(e.input,"超出设定距离：姓名板显示红叉，头像旋转内环变红。",11)
    e.previewDistanceHint:SetPoint("BOTTOMLEFT",10,10)
    e.previewDistanceHint:SetPoint("BOTTOMRIGHT",-10,10)
    e.previewDistanceHint:SetJustifyH("LEFT");e.previewDistanceHint:SetWordWrap(true)
    e.previewDistanceHint:SetTextColor(.7,.75,.8);e.previewDistanceHint:Hide()
    e.previewThreatHint=W.Label(e.input,"目标仇恨：T=100%，近战110%/远程130% OT，随仇恨变色。",11)
    e.previewThreatHint:SetPoint("BOTTOMLEFT",10,10)
    e.previewThreatHint:SetPoint("BOTTOMRIGHT",-140,10)
    e.previewThreatHint:SetJustifyH("LEFT");e.previewThreatHint:SetWordWrap(false)
    e.previewThreatHint:SetTextColor(.7,.75,.8);e.previewThreatHint:Hide()
    e.previewChatHint=W.Label(e.input,"鼠标拖动图标排序",11)
    e.previewChatHint:SetPoint("BOTTOMLEFT",10,10)
    e.previewChatHint:SetPoint("BOTTOMRIGHT",-140,10)
    e.previewChatHint:SetJustifyH("LEFT");e.previewChatHint:SetWordWrap(false)
    e.previewChatHint:SetTextColor(.7,.75,.8);e.previewChatHint:Hide()
    e.previewSystemHint=W.Label(e.input,"鼠标移至屏幕顶端，显示功能菜单。",11)
    e.previewSystemHint:SetPoint("BOTTOMLEFT",10,10)
    e.previewSystemHint:SetPoint("BOTTOMRIGHT",-140,10)
    e.previewSystemHint:SetJustifyH("LEFT");e.previewSystemHint:SetWordWrap(false)
    e.previewSystemHint:SetTextColor(.7,.75,.8);e.previewSystemHint:Hide()
    e.previewDragIcon=e.input:CreateTexture(nil,"OVERLAY")
    e.previewDragIcon:SetAtlas("newplayertutorial-icon-mouse-turn",true)
    local ulx,uly,llx,lly,urx,ury,lrx,lry=e.previewDragIcon:GetTexCoord()
    e.previewDragIcon:SetTexCoord(urx,ury,lrx,lry,ulx,uly,llx,lly)
    local mouseWidth,mouseHeight=math.max(1,e.previewDragIcon:GetWidth()),math.max(1,e.previewDragIcon:GetHeight())
    local mouseScale=math.min(56/mouseWidth,40/mouseHeight)
    e.previewDragIcon:SetSize(mouseWidth*mouseScale,mouseHeight*mouseScale)
    e.previewDragIcon:SetPoint("BOTTOMLEFT",e.previewDragHint,"TOPLEFT",0,6);e.previewDragIcon:Hide()
    e.previewClickIcon=e.input:CreateTexture(nil,"OVERLAY")
    e.previewClickIcon:SetAtlas("newplayertutorial-icon-mouse-leftbutton",true)
    local clickWidth,clickHeight=math.max(1,e.previewClickIcon:GetWidth()),math.max(1,e.previewClickIcon:GetHeight())
    local clickScale=math.min(56/clickWidth,40/clickHeight)
    e.previewClickIcon:SetSize(clickWidth*clickScale,clickHeight*clickScale)
    e.previewClickIcon:SetPoint("BOTTOMLEFT",e.previewDragHint,"TOPLEFT",0,6);e.previewClickIcon:Hide()
    e.previewMouseMode="drag"
    e.restoreGroup=W.Button(e.input,"恢复默认",112,function()
        local id=PreviewModuleID(Selected())
        local group=id and M.byID[id]
        if not group or not M:CanEdit() then return end
        local message
        if M:PreviewResetKeepsPosition(id) then
            message=M:T("恢复“%s”的默认设置并保留当前位置？"):format(M:T(group.label))
        else
            message="恢复“"..group.label.."”的默认布局？只会重置当前框体。"
        end
        W.Confirm(f,message,function()M:ResetPreviewModule(id)end)
    end)
    e.restoreGroup:SetHoverTextColor(1,.82,0)
    e.restoreGroup:SetTextCenterOffset(0,-2)
    e.restoreGroup:SetPoint("BOTTOMRIGHT",-10,12)
    e.restoreGroup:SetFrameLevel(e.input:GetFrameLevel()+10)
    M.EditorUndo.Attach(e)
    local function SelectForPreview(n,startX,startY)
        if IsShiftKeyDown() then M.multi=M.multi or {};M.multi[n.id]=not M.multi[n.id];M.selection=n.id
        else M.multi={[n.id]=true};M.selection=n.id end
        M:RefreshEditor()
        if e.mainPreview and InMainPreview(n) and n.id~="wabc757f81ee" and n.id~="minimalHealth" and M:CanEdit() then
            local parent=e.view.nodes[n.parent] and e.view.nodes[n.parent].frame
            local object=e.view.nodes[n.id]
            local scale=(n.id=="centerFire" or n.id=="waf24f8d43e3" or n.id=="centerClassification" or n.valueTextOriginRevision==1 or n.resourceOriginRevision==1 or n.auraOriginRevision==1 or n.castOriginRevision==1) and parent and parent:GetEffectiveScale()
                or object and object.frame:GetEffectiveScale()
            if scale and scale>0 then
                local x,y=GetCursorPosition()
                e.drag={id=n.id,startX=startX or x,startY=startY or y,x=n.x or 0,y=n.y or 0,scale=scale}
            end
        end
    end
    e.input:SetScript("OnMouseDown",function(_,button)
        if e.bossPreview or e.partyPreview then return end
        if button~="LeftButton" and button~="RightButton" then return end
        if button=="LeftButton" then
            if private.UsesMonitorCanvasInput()then return end
            if e.monitorDrag then return end
            local monitor=private.MonitorTarget(e)
            if monitor then
                if M:CanEdit()then private.BeginMonitorDrag(e,monitor)end
                return
            end
        end
        local candidates=HitCandidates(e)
        if button=="RightButton" then if #candidates>0 then OverlapMenu(e,candidates) end;return end
        e.pendingOverlap=nil
        if #candidates==0 then return end
        if #candidates>1 then
            local x,y=GetCursorPosition()
            e.pendingOverlap={candidates=candidates,x=x,y=y}
            return
        end
        SelectForPreview(candidates[1])
    end)
    e.input:SetScript("OnMouseUp",function(_,button)
        if button~="LeftButton" then return end
        if e.monitorDrag then private.EndMonitorDrag(e);return end
        if e.pendingOverlap then
            local pending=e.pendingOverlap;e.pendingOverlap=nil
            OverlapMenu(e,pending.candidates)
        elseif e.drag then e.drag=nil;M:Commit() end
    end)
    local outline=CreateFrame("Frame",nil,e.input,"BackdropTemplate");e.outline=outline
    outline:SetBackdrop({edgeFile="Interface\\Tooltips\\UI-Tooltip-Border",edgeSize=16});outline:SetBackdropBorderColor(1,1,1,1);outline:EnableMouse(false)
    local cpu=M.CPUUsage
    e.input:SetScript("OnUpdate",function()
        local cpuSample,cpuStarted=cpu.Begin()
        if e.monitorDrag and IsMouseButtonDown and not IsMouseButtonDown("LeftButton")then
            private.EndMonitorDrag(e)
        end
        local pending=e.pendingOverlap
        if pending and IsMouseButtonDown and not IsMouseButtonDown("LeftButton") then
            e.pendingOverlap=nil
        elseif pending then
            local x,y=GetCursorPosition()
            if (x-pending.x)^2+(y-pending.y)^2>25 then
                local chosen=pending.candidates[1]
                for _,candidate in ipairs(pending.candidates) do
                    if candidate.id==M.selection then chosen=candidate;break end
                end
                e.pendingOverlap=nil
                SelectForPreview(chosen,pending.x,pending.y)
            end
        end
        local drag=e.drag
        if drag then
            if IsMouseButtonDown and not IsMouseButtonDown("LeftButton") then
                e.drag=nil;M:Commit()
            else
                local n=M.byID[drag.id];local o=n and e.view.nodes[n.id]
                if n and o then
                    local x,y=GetCursorPosition()
                    local nx=RoundOffset(drag.x+(x-drag.startX)/drag.scale)
                    local ny=M.MainBarLayout.parts[n.id] and drag.y
                        or RoundOffset(drag.y+(y-drag.startY)/drag.scale)
                    nx=M.SettingRanges.Clamp(n,"x",nx);ny=M.SettingRanges.Clamp(n,"y",ny)
                    if nx~=n.x or ny~=n.y then
                        n.x=nx;n.y=ny
                        R.Position(e.view,o.frame,n,o.geometryParent)
                        M:UpdateSelectionOutline()
                    end
                end
            end
        end
        R.Animate(e.view)
        private.UpdateMonitorHighlight(e)
        cpu.Finish(cpuSample,cpuStarted)
    end)
    f:SetScript("OnHide",function()
        private.CancelMonitorDrag(e);e.monitorGlow:Hide()
        e.pendingOverlap=nil
        if e.drag then e.drag=nil;M:Commit() end
        if e.overlap then e.overlap:Hide() end
        if M.mediaWindow then M.mediaWindow:Hide() end
        if M.materialWindow then M.materialWindow:Hide() end
        if M.fontWindow then M.fontWindow:Hide() end
        if M.general then M.general:Hide() end
        if M.configDialog then M.configDialog:Hide() end
        e.previewZoom=nil;e.refit=true
        for _,card in ipairs({e.standardMode,e.minimalMode})do
            card.previewGrid.previewZoom=nil;card.previewDirty=true
        end
        M.EditorUndo.Clear()
    end)
    self.selection=self.selection or "mainComposite";Overview();f:Show()
end
