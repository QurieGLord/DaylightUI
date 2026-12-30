local _,QUI=...
local Map={art={},fonts={},originals={},members={},labels={},hooks={},targets={},iconState={}}
QUI.Map=Map
local place
local function save(frame)
    if not frame or Map.originals[frame] then return end
    local points={};for i=1,frame:GetNumPoints() do points[i]={frame:GetPoint(i)} end
    Map.originals[frame]={parent=frame:GetParent(),points=points,width=frame:GetWidth(),height=frame:GetHeight(),
        level=frame:GetFrameLevel(),scale=frame:GetScale(),strata=frame:GetFrameStrata(),backdrop=frame:GetBackdrop(),
        mouse=frame.IsMouseEnabled and frame:IsMouseEnabled()}
end
local function restore(frame)
    local saved=Map.originals[frame];if not saved then return end
    frame.quiEnabled=false;QUI.Style.HideRound(frame)
    frame:SetParent(saved.parent);frame:ClearAllPoints()
    for _,point in ipairs(saved.points) do frame:SetPoint(unpack(point)) end
    frame:SetSize(saved.width,saved.height);frame:SetScale(saved.scale)
    frame:SetFrameStrata(saved.strata);frame:SetFrameLevel(saved.level);frame:SetBackdrop(saved.backdrop)
    if saved.mouse~=nil then frame:EnableMouse(saved.mouse) end
    if Map.labels[frame] then Map.labels[frame]:Hide() end
    local iconState=Map.iconState[frame]
    if iconState then
        iconState.icon:ClearAllPoints()
        for _,point in ipairs(iconState.points) do iconState.icon:SetPoint(unpack(point)) end
        iconState.icon:SetSize(iconState.width,iconState.height)
        iconState.icon:SetTexCoord(unpack(iconState.coords))
    end
end
local function isMinimapChrome(tex)
    if type(tex)~="string" then return false end
    local low=tex:lower()
    return low:find("trackingborder",1,true)
        or low:find("minimap-border",1,true)
        or low:find("minimap-background",1,true)
        or low:find("zoombutton-highlight",1,true)
        or low:find("minimap-ring",1,true)
        or low:find("minimapmask",1,true)
        or low:find("ui-minimap",1,true)
end
local function findButtonIcon(button)
    local name=button.GetName and button:GetName()
    local direct=button.icon or button.Icon or (name and _G[name.."Icon"])
    if direct and direct.GetObjectType and direct:GetObjectType()=="Texture" then return direct end
    local best,bestScore=nil,-1
    for _,region in ipairs({button:GetRegions()}) do
        if region and not region.quiOwned and not region.quiKeepOverlay and region.GetObjectType and region:GetObjectType()=="Texture" then
            local tex=region.GetTexture and region:GetTexture()
            local layer=region.GetDrawLayer and region:GetDrawLayer() or ""
            local w,h=region:GetWidth() or 0,region:GetHeight() or 0
            if tex and not isMinimapChrome(tex) and layer~="HIGHLIGHT" then
                local score=1
                if layer=="ARTWORK" then score=score+3 elseif layer=="BACKGROUND" then score=score+2 end
                if w>0 and w<=36 and h>0 and h<=36 then score=score+2 end
                if type(tex)=="string" and tex:lower():find("icons\\",1,true) then score=score+4 end
                if score>bestScore then best,bestScore=region,score end
            end
        end
    end
    return best
end
local function managedPlace(button,parent,point,relative,x,y)
    Map.targets[button]={parent=parent,point=point,relative=relative,x=x,y=y}
    place(button,parent,point,relative,x,y,24,24)
    if not Map.iconState[button] then
        local icon=findButtonIcon(button)
        if icon then
            local points={};for i=1,icon:GetNumPoints() do points[i]={icon:GetPoint(i)} end
            Map.iconState[button]={icon=icon,width=icon:GetWidth(),height=icon:GetHeight(),points=points,coords={icon:GetTexCoord()}}
        end
    end
    local state=Map.iconState[button]
    if state then
        for _,region in ipairs({button:GetRegions()}) do
            if region~=state.icon and not region.quiOwned and not region.quiKeepOverlay then
                if Map.art[region]==nil then Map.art[region]={alpha=region:GetAlpha(),shown=region:IsShown()} end
                region:SetAlpha(0)
            end
        end
        local b=QUI.db.minimap.border
        state.icon:ClearAllPoints();state.icon:SetPoint("TOPLEFT",button,"TOPLEFT",b,-b)
        state.icon:SetPoint("BOTTOMRIGHT",button,"BOTTOMRIGHT",-b,b)
        state.icon:SetTexCoord(0.08,0.92,0.08,0.92)
    else
        for _,region in ipairs({button:GetRegions()}) do
            if region and not region.quiOwned and not region.quiKeepOverlay and region.GetTexture and isMinimapChrome(region:GetTexture()) then
                if Map.art[region]==nil then Map.art[region]={alpha=region:GetAlpha(),shown=region:IsShown()} end
                region:SetAlpha(0)
            end
        end
    end
    if button.SetHighlightTexture then
        local hl=button:GetHighlightTexture()
        if hl and not hl.quiOwned and isMinimapChrome(hl:GetTexture()) then
            if Map.art[hl]==nil then Map.art[hl]={alpha=hl:GetAlpha(),shown=hl:IsShown()} end
            hl:SetAlpha(0)
        end
    end
    button:SetFrameLevel(math.max(button:GetFrameLevel(),parent:GetFrameLevel()+4))
    button.quiEnabled=true;QUI.Style.Shell(button,function() return QUI.db.minimap.border end,5)
end
place=function(frame,parent,point,relative,x,y,width,height)
    if not frame then return end
    save(frame);frame:SetParent(parent);frame:SetScale(1);frame:ClearAllPoints()
    frame:SetPoint(point,parent,relative,x,y);frame:SetSize(width,height)
    frame:SetFrameStrata("MEDIUM");QUI.Style.LiftContent(frame)
end
local function hideArt(object)
    if not object then return end
    if Map.art[object]==nil then Map.art[object]={alpha=object:GetAlpha(),shown=object:IsShown()} end
    object:SetAlpha(0)
end
local function skin(button,label,file)
    if not button then return end
    save(button);button.quiEnabled=true
    QUI.Style.LiftContent(button)
    for _,region in ipairs({button:GetRegions()}) do
        if not region.quiOwned then hideArt(region) end
    end
    if button.eye then hideArt(button.eye) end
    if button.Eye then hideArt(button.Eye) end
    QUI.Style.Shell(button,function() return QUI.db.minimap.border end,5)
    if not Map.labels[button] then
        if file then
            local icon=button:CreateTexture(nil,"ARTWORK");icon.quiOwned=true
            icon:SetSize(13,13);icon:SetPoint("CENTER",button,"CENTER");Map.labels[button]=icon
        else
            local text=QUI.Style.Text(button,11,"CENTER");text.quiOwned=true
            text:SetPoint("CENTER",button,"CENTER");Map.labels[button]=text
        end
    end
    local content=Map.labels[button]
    if file then content:SetTexture(QUI.media..file) else content:SetText(label) end
    content:Show()
    if not Map.hooks[button] then
        button:HookScript("OnShow",function() Map.Request() end)
        Map.hooks[button]=true
    end
end
local function addonButton(button)
    if not button or not button.GetObjectType then return false end
    local kind,name=button:GetObjectType(),button:GetName()
    local clickable=kind=="Button" or kind=="CheckButton" or
        (kind=="Frame" and (button:GetScript("OnMouseUp") or button:GetScript("OnMouseDown")))
    if not clickable or not name then return false end
    if name:match("^QurieUI") or name:match("^MiniMap") or name:match("^Minimap$") or name:match("^MinimapZoom") or name:match("^MinimapZone") or name:match("^QueueStatus") then return false end
    if name=="MinimapButtonFrame" or name=="MinimapButtonFrameDragButton" or name=="MBFRestoreButtonFrame" then return false end
    return name~="GameTimeFrame" and name~="TimeManagerClockButton"
end
function Map.SkinMBF()
    local cfg=QUI.db.minimap
    local mbf=_G.MinimapButtonFrame
    local restoreBtn=_G.MBFRestoreButtonFrame
    if not mbf then return end
    if not Map.mbfPanel then
        Map.mbfPanel=QUI.Style.LightPanel(mbf,function() return {border=QUI.db.minimap.border,opacity=QUI.db.general.opacity} end)
        Map.mbfPanel.quiOwned=true
        mbf:HookScript("OnShow",function() Map.Request() end)
    end
    if cfg.enabled and cfg.mbf then
        if mbf.GetBackdrop then
            if not Map.mbfBackdropSaved then
                Map.mbfBackdropSaved=true
                Map.mbfBackdrop=mbf:GetBackdrop()
                Map.mbfBg={mbf:GetBackdropColor()}
                Map.mbfEdge={mbf:GetBackdropBorderColor()}
            end
            mbf:SetBackdrop(nil)
        end
        Map.mbfPanel.quiEnabled=true;Map.mbfPanel:Show()
        QUI.Style.PaintPanel(Map.mbfPanel,{border=cfg.border,opacity=QUI.db.general.opacity})
    else
        Map.mbfPanel.quiEnabled=false;Map.mbfPanel:Hide()
        if Map.mbfBackdropSaved and mbf.SetBackdrop then
            mbf:SetBackdrop(Map.mbfBackdrop)
            mbf:SetBackdropColor(unpack(Map.mbfBg))
            mbf:SetBackdropBorderColor(unpack(Map.mbfEdge))
        end
    end
    if restoreBtn then
        if not Map.mbfRestorePanel then
            Map.mbfRestorePanel=QUI.Style.LightPanel(restoreBtn,function() return {border=QUI.db.minimap.border,opacity=QUI.db.general.opacity} end)
            Map.mbfRestorePanel.quiOwned=true
        end
        if cfg.enabled and cfg.mbf then
            if restoreBtn.GetBackdrop and not Map.mbfRestoreBackdropSaved then
                Map.mbfRestoreBackdropSaved=true
                Map.mbfRestoreBackdrop=restoreBtn:GetBackdrop()
                Map.mbfRestoreBg={restoreBtn:GetBackdropColor()}
                Map.mbfRestoreEdge={restoreBtn:GetBackdropBorderColor()}
            end
            if restoreBtn.SetBackdrop then restoreBtn:SetBackdrop(nil) end
            Map.mbfRestorePanel.quiEnabled=true;Map.mbfRestorePanel:Show()
            QUI.Style.PaintPanel(Map.mbfRestorePanel,{border=cfg.border,opacity=QUI.db.general.opacity})
        else
            Map.mbfRestorePanel.quiEnabled=false;Map.mbfRestorePanel:Hide()
            if Map.mbfRestoreBackdropSaved and restoreBtn.SetBackdrop then
                restoreBtn:SetBackdrop(Map.mbfRestoreBackdrop)
                if Map.mbfRestoreBackdrop and #Map.mbfRestoreBg>=3 then restoreBtn:SetBackdropColor(unpack(Map.mbfRestoreBg)) end
                if Map.mbfRestoreBackdrop and #Map.mbfRestoreEdge>=3 then restoreBtn:SetBackdropBorderColor(unpack(Map.mbfRestoreEdge)) end
            end
        end
    end
end
local function hookAnchor(child)
    if not Map.hooks[child] then child:HookScript("OnShow",function() Map.Request() end);Map.hooks[child]=true end
    if not child.quiMapAnchorHook then
        hooksecurefunc(child,"SetPoint",function(self)
            local target=Map.targets[self]
            if not target or not QUI.db.minimap.enabled or Map.updating or Map.enforcing then return end
            if InCombatLockdown() and self:IsProtected() then Map.Request();return end
            Map.enforcing=true
            local ok,err=pcall(function()
                self:SetParent(target.parent);self:ClearAllPoints()
                self:SetPoint(target.point,target.parent,target.relative,target.x,target.y)
                self:SetSize(24,24)
            end)
            Map.enforcing=false
            if not ok then QUI.Call(error,err) end
        end)
        child.quiMapAnchorHook=true
    end
end
function Map.Discover()
    local cfg=QUI.db.minimap
    local parents={Minimap,MinimapBackdrop,MinimapCluster}
    if _G.MinimapButtonFrame then
        if cfg.mbf and not cfg.collectAddons then
            if Map.hidMBF then _G.MinimapButtonFrame:Show();Map.hidMBF=nil end
            Map.SkinMBF()
            return
        elseif cfg.collectAddons and cfg.enabled then
            table.insert(parents,_G.MinimapButtonFrame)
            if _G.MinimapButtonFrame:IsShown() then Map.hidMBF=true;_G.MinimapButtonFrame:Hide() end
            if _G.MBFRestoreButtonFrame then _G.MBFRestoreButtonFrame:Hide() end
        end
    end
    for _,parent in ipairs(parents) do
        if parent then
            for _,child in ipairs({parent:GetChildren()}) do
                if addonButton(child) then
                    save(child);Map.members[child]=true
                    hookAnchor(child)
                end
            end
        end
    end
    -- Also catch late-registered LibDBIcon buttons directly via global LibStub
    if LibStub then
        local ok,dbi=pcall(LibStub,"LibDBIcon-1.0",true)
        if ok and dbi and dbi.objects then
            for _,button in pairs(dbi.objects) do
                if addonButton(button) and not Map.members[button] then
                    save(button);Map.members[button]=true
                    hookAnchor(button)
                end
            end
        end
    end
end
function Map.LayoutAddons()
    local list={}
    for button in pairs(Map.members) do
        if button:IsShown() then list[#list+1]=button end
    end
    table.sort(list,function(a,b) return a:GetName()<b:GetName() end)
    local size=QUI.db.minimap.size
    local columns=math.max(1,math.min(5,math.floor((size-16)/30)))
    local rows=math.max(1,math.ceil(#list/columns))
    local width=math.max(100,columns*30+16)
    Map.drawer:SetSize(width,40+rows*30)
    local capacity=math.max(1,math.floor(size/28))
    local outerColumns=math.ceil(math.ceil(#list/2)/capacity)
    Map.gutter=(QUI.db.minimap.collectAddons or #list==0) and 4 or 32+math.max(0,outerColumns-1)*28
    for i,button in ipairs(list) do
        if QUI.db.minimap.collectAddons then
            local row=math.floor((i-1)/columns)
            local count=math.min(columns,#list-row*columns)
            local start=(width-(count*24+(count-1)*6))/2
            managedPlace(button,Map.drawer,"TOPLEFT","TOPLEFT",start+((i-1)%columns)*30,-34-row*30)
        else
            local left=i%2==0
            local sideCount=math.floor((#list+(left and 0 or 1))/2)
            local sideIndex=math.floor((i-1)/2)
            local column=math.floor(sideIndex/capacity)
            local row=sideIndex%capacity
            local count=math.min(capacity,sideCount-column*capacity)
            local y=count==1 and -size/2 or -12-row*(size-24)/(count-1)
            local x=left and -18-column*28 or size+18+column*28
            managedPlace(button,Minimap,"CENTER","TOPLEFT",x,y)
        end
    end
    Map.drawerTitle:SetText(#list>0 and "Аддоны" or "Нет кнопок")
    if not QUI.db.minimap.collectAddons then Map.drawer:Hide() end
end
local function apply()
    if not Minimap or not Map.saved then return end
    local cfg=QUI.db.minimap
    if not cfg.enabled then
        Map.targets={}
        for frame in pairs(Map.originals) do restore(frame) end
        Minimap:SetMaskTexture("Textures\\MinimapMask")
        for object,state in pairs(Map.art) do object:SetAlpha(state.alpha) end
        for text,font in pairs(Map.fonts) do text:SetFont(unpack(font)) end
        if MinimapZoneText and Map.zonePoints then
            MinimapZoneText:ClearAllPoints()
            for _,point in ipairs(Map.zonePoints) do MinimapZoneText:SetPoint(unpack(point)) end
            MinimapZoneText:SetWidth(Map.zoneWidth)
        end
        Map.panel:Hide();Map.toolbar:Hide();Map.queuebar:Hide();Map.drawer:Hide()
        Map.clock:Hide()
        if Map.hidMBF and _G.MinimapButtonFrame then _G.MinimapButtonFrame:Show();Map.hidMBF=nil end
        Map.SkinMBF()
        if QUI.Buffs then QUI.Buffs.Layout() end
        return
    end
    QUI.Style.LiftContent(Minimap)
    Minimap:SetSize(cfg.size,cfg.size);Minimap:SetMaskTexture(QUI.media.."minimap-mask.tga")
    Map.panel:Show();Map.toolbar:Show();Map.queuebar:Show()
    Map.panel:SetFrameLevel(Minimap:GetFrameLevel()-1);QUI.Style.Paint(Map.panel)
    for _,name in ipairs({"MinimapBorder","MinimapBorderTop","MinimapCompassTexture","MinimapNorthTag"}) do hideArt(_G[name]) end
    for text in pairs(Map.fonts) do text:SetFont(QUI.Style.font,11,"") end
    if MinimapZoneTextButton then
        place(MinimapZoneTextButton,Minimap,"BOTTOMLEFT","TOPLEFT",0,4,cfg.size-56,20)
        MinimapZoneTextButton.quiEnabled=true;QUI.Style.Shell(MinimapZoneTextButton,function() return QUI.db.minimap.border end,5)
        if MinimapZoneText then MinimapZoneText:ClearAllPoints();MinimapZoneText:SetPoint("CENTER",MinimapZoneTextButton,"CENTER");MinimapZoneText:SetWidth(cfg.size-64) end
    end
    if MiniMapMailFrame then place(MiniMapMailFrame,Minimap,"BOTTOMRIGHT","TOPRIGHT",-28,4,24,20);skin(MiniMapMailFrame,"@") end
    if GameTimeFrame then place(GameTimeFrame,Minimap,"BOTTOMRIGHT","TOPRIGHT",0,4,24,20);skin(GameTimeFrame,date("%d")) end
    Map.toolbar:SetSize(cfg.size,24);Map.queuebar:SetSize(cfg.size,24)
    local tools={{root=MiniMapTracking,button=MiniMapTrackingButton,file="ui-search.tga"},
        {root=MinimapZoomOut,button=MinimapZoomOut,label="−"},
        {root=MinimapZoomIn,button=MinimapZoomIn,label="+"},
        {root=MiniMapWorldMapButton,button=MiniMapWorldMapButton,file="ui-section-home.tga"}}
    local x=0
    for _,tool in ipairs(tools) do
        if tool.root and tool.button then
            place(tool.root,Map.toolbar,"TOPLEFT","TOPLEFT",x,0,24,24)
            if tool.button~=tool.root then
                save(tool.button);tool.button:SetSize(24,24)
                for _,region in ipairs({tool.root:GetRegions()}) do if not region.quiOwned then hideArt(region) end end
            end
            skin(tool.button,tool.label,tool.file);x=x+28
        end
    end
    Map.toggle:ClearAllPoints();Map.toggle:SetPoint("TOPRIGHT",Map.toolbar,"TOPRIGHT",0,0)
    Map.toggle:SetSize(24,24)
    local queues=0
    local cell=(cfg.size-8)/3
    for _,tool in ipairs({{button=QueueStatusMinimapButton,label="Очередь"},{button=MiniMapLFGFrame,label="Группа"},{button=MiniMapBattlefieldFrame,label="PvP"}}) do
        if tool.button then
            place(tool.button,Map.queuebar,"TOPLEFT","TOPLEFT",queues*(cell+4),0,cell,24)
            skin(tool.button,tool.label)
            if tool.button:IsShown() then queues=queues+1 end
        end
    end
    if TimeManagerClockButton then
        place(TimeManagerClockButton,Map.queuebar,"TOPRIGHT","TOPRIGHT",0,0,cell,24)
        skin(TimeManagerClockButton,TimeManagerClockTicker and TimeManagerClockTicker:GetText() or date("%H:%M"))
        Map.clock:Show()
        if TimeManagerClockButton:IsShown() then queues=queues+1 end
    end
    for _,name in ipairs({"MiniMapInstanceDifficulty","GuildInstanceDifficulty","MiniMapChallengeMode"}) do
        local badge=_G[name]
        if badge then
            save(badge);badge:ClearAllPoints();badge:SetPoint("TOPRIGHT",Minimap,"TOPRIGHT",-4,-4)
        end
    end
    if queues>0 then Map.queuebar:Show() else Map.queuebar:Hide() end
    Map.drawer:ClearAllPoints();Map.drawer:SetPoint("TOPRIGHT",queues>0 and Map.queuebar or Map.toolbar,"BOTTOMRIGHT",0,-4)
    Map.Discover();Map.LayoutAddons()
    local margin=cfg.margin or 16
    local cluster=MinimapCluster or UIParent
    if MinimapCluster then
        save(MinimapCluster)
        MinimapCluster:ClearAllPoints();MinimapCluster:SetPoint("TOPRIGHT",UIParent,"TOPRIGHT",-margin,-margin)
        MinimapCluster:SetSize(cfg.size+Map.gutter*2,cfg.size+82)
        MinimapCluster:EnableMouse(false)
        QUI.Movers.Position("minimap",MinimapCluster)
    end
    Minimap:ClearAllPoints()
    Minimap:SetPoint("TOPRIGHT",cluster,"TOPRIGHT",-Map.gutter-(MinimapCluster and 0 or margin),-26-(MinimapCluster and 0 or margin))
    if QUI.Buffs then QUI.Buffs.Layout() end
end
function Map.Refresh()
    if Map.updating then return end
    Map.updating=true
    local ok,err=pcall(apply)
    Map.updating=false
    if not ok then error(err) end
    QUI.Movers.Refresh()
end
function Map.Request()
    if not Map.saved or Map.updating then return end
    Map.runner:SetScript("OnUpdate",function(self)
        self:SetScript("OnUpdate",nil)
        QUI.AfterCombat("minimap-layout",Map.Refresh)
    end)
end
function Map.Build()
    if not Minimap then return end
    save(Minimap);Map.saved=Map.originals[Minimap]
    for _,name in ipairs({"GameTimeFrame","MiniMapTracking","MiniMapTrackingButton","MinimapZoomOut","MinimapZoomIn", "MiniMapWorldMapButton", "QueueStatusMinimapButton", "MiniMapLFGFrame", "MiniMapBattlefieldFrame", "MinimapZoneTextButton", "TimeManagerClockButton","MiniMapMailFrame","MinimapCluster","ConsolidatedBuffs"}) do save(_G[name]) end
    if MinimapCluster then QUI.Movers.Register("minimap",MinimapCluster,function() return QUI.db.minimap end,{label="Миникарта",position=true}) end
    QUI.Style.RegisterHoverFade("minimap", {
        hit = function()
            return { MinimapCluster or Minimap, Minimap, Map.panel, Map.toolbar, Map.queuebar, _G.MinimapButtonFrame }
        end,
        targets = function()
            local list = { MinimapCluster or Minimap }
            if _G.MinimapButtonFrame and QUI.db and QUI.db.minimap and QUI.db.minimap.mbf then
                list[#list + 1] = _G.MinimapButtonFrame
            end
            return list
        end,
        keep = function() return Map.drawer and Map.drawer:IsShown() end,
        enabled = function() return QUI.db and QUI.db.minimap and QUI.db.minimap.enabled and QUI.db.minimap.fadeOnHover end,
        showInCombat = function() return QUI.db and QUI.db.minimap and QUI.db.minimap.fadeInCombat end,
    })
    Map.Discover()
    QUI.Style.LiftContent(Minimap)
    Map.runner=CreateFrame("Frame")
    local panel=CreateFrame("Frame",nil,Minimap);panel:SetFrameLevel(Minimap:GetFrameLevel()-1)
    panel:SetPoint("TOPLEFT",Minimap,"TOPLEFT",-2,2);panel:SetPoint("BOTTOMRIGHT",Minimap,"BOTTOMRIGHT",2,-2)
    panel:EnableMouse(false);QUI.Style.Shell(panel,function() return QUI.db.minimap.border end,8);Map.panel=panel
    for _,name in ipairs({"MinimapZoneText","GameTimeFrameText"}) do
        local text=_G[name];if text then Map.fonts[text]={text:GetFont()} end
    end
    if MinimapZoneText then
        Map.zoneWidth=MinimapZoneText:GetWidth();Map.zonePoints={}
        for i=1,MinimapZoneText:GetNumPoints() do Map.zonePoints[i]={MinimapZoneText:GetPoint(i)} end
    end
    Map.clock=CreateFrame("Frame",nil,Minimap)
    local elapsed=0
    Map.clock:SetScript("OnUpdate",function(_,dt)
        elapsed=elapsed+dt;if elapsed<1 then return end;elapsed=0
        local text=TimeManagerClockButton and Map.labels[TimeManagerClockButton]
        if text then text:SetText(TimeManagerClockTicker and TimeManagerClockTicker:GetText() or date("%H:%M")) end
        if GameTimeFrame and Map.labels[GameTimeFrame] then Map.labels[GameTimeFrame]:SetText(date("%d")) end
    end)
    Map.clock:Hide()
    Map.toolbar=CreateFrame("Frame",nil,Minimap);Map.toolbar:SetFrameStrata("MEDIUM")
    Map.toolbar:SetPoint("TOPLEFT",Minimap,"BOTTOMLEFT",0,-4)
    Map.queuebar=CreateFrame("Frame",nil,Minimap);Map.queuebar:SetFrameStrata("MEDIUM")
    Map.queuebar:SetPoint("TOPLEFT",Map.toolbar,"BOTTOMLEFT",0,-4)
    Map.drawer=CreateFrame("Frame","QurieUI548MinimapDrawer",Minimap);Map.drawer:SetFrameStrata("MEDIUM")
    table.insert(UISpecialFrames,Map.drawer:GetName())
    Map.drawer:SetClampedToScreen(true);Map.drawer:EnableMouse(true)
    QUI.Style.Shell(Map.drawer,function() return QUI.db.minimap.border end,7)
    QUI.Style.BindSmoothShow(Map.drawer)
    Map.drawerTitle=QUI.Style.Text(Map.drawer,12);Map.drawerTitle:SetPoint("TOPLEFT",Map.drawer,"TOPLEFT",10,-10)
    Map.drawer:Hide()
    Map.toggle=QUI.Style.Button(Map.toolbar,"...",24,function()
        if Map.drawer:IsShown() then Map.drawer:Hide() else Map.drawer:Show();Map.Request() end
    end)
    Map.toggle.quiBorder=function() return QUI.db.minimap.border end
    Minimap:EnableMouseWheel(true)
    Minimap:SetScript("OnMouseWheel",function(self,delta)
        if delta>0 then if _G.Minimap_ZoomIn then Minimap_ZoomIn() end
        else if _G.Minimap_ZoomOut then Minimap_ZoomOut() end end
    end)
    Map.lateScanner=CreateFrame("Frame")
    QUI.On("ADDON_LOADED",Map.Request)
    QUI.On("PLAYER_ENTERING_WORLD",function()
        local ticks=0
        Map.lateScanner:SetScript("OnUpdate",function(self,dt)
            ticks=ticks+dt
            if ticks>=1.5 then
                self:SetScript("OnUpdate",nil)
                Map.Request()
            end
        end)
    end)
end
QUI.RegisterModule("Minimap",Map)
