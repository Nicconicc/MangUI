local _,M=...
local O=M.ReceivedBuffs

function O.BuildControls(e,parent)
    local W=M.Widgets
    local function Current()
        local group=M.byID[M.selection]
        return group and group.id=="receivedBuffs" and group
    end
    local function Panel(key,height)
        local frame=CreateFrame("Frame",nil,parent)
        frame:SetSize(470,height)
        frame.propertyRow={height=height,controls={{frame,0,0}},kinds={},key=key}
        e.propRows[#e.propRows+1]=frame.propertyRow
        return frame
    end
    local sharing=Panel("receivedBuffSharing",56)
    local raidOnly=W.Check(parent,"仅团队时显示",function(value)
        local owner=Current()
        if owner and M:CanEdit()then owner.raidOnly=value==true;M:Commit()end
    end)
    e.propRows[#e.propRows+1]={height=32,controls={{raidOnly,235,0}},kinds={},key="receivedBuffRaidOnly"}
    W.SettingsSectionTitle(sharing,"配置分享",10)
    function O.FlushEditor()
        e.monitorEntryPanel:Flush()
    end
    local export=W.Button(sharing,"导出配置",150,function()
        O.FlushEditor();M:ShowConfigStringDialog("export","received")
    end)
    local import=W.Button(sharing,"导入配置",150,function()
        O.FlushEditor();M:ShowConfigStringDialog("import","received")
    end)
    export:SetPoint("TOPLEFT",0,-24)
    import:SetPoint("LEFT",export,"RIGHT",8,0)

    local panel={};e.receivedBuffPanel=panel
    function panel:RefreshSettings(group)
        local width=e.props:GetWidth()
        sharing:SetWidth(width)
        raidOnly:SetChecked(group.raidOnly==true)
        export:SetWidth((width-8)/2);import:SetWidth((width-8)/2)
    end

end
