local _,DUI=...
local Chat={frames={},fonts={},textures={},points={},sizes={},controls={},colors={}}
DUI.Chat=Chat
local function font(object,size,enabled)
    if not object or not object.GetFont then return end
    if not Chat.fonts[object] then Chat.fonts[object]={object:GetFont()} end
    if enabled then object:SetFont(DUI.Style.font,size,"") else object:SetFont(unpack(Chat.fonts[object])) end
end
local function decoration(frame,enabled)
    if not frame then return end
    for _,texture in ipairs({frame:GetRegions()}) do
        if texture:GetObjectType()=="Texture" and not texture.duiOwned then
            if Chat.textures[texture]==nil then Chat.textures[texture]={alpha=texture:GetAlpha(),shown=texture:IsShown()} end
            local saved=Chat.textures[texture]
            if enabled then texture:SetAlpha(0);texture:Hide()
            else
                texture:SetAlpha(saved.alpha)
                if saved.shown then texture:Show() else texture:Hide() end
            end
        end
    end
end
local function savePoints(object)
    if Chat.points[object] then return end
    local points={};for i=1,object:GetNumPoints() do points[i]={object:GetPoint(i)} end;Chat.points[object]=points
end
local function restorePoints(object)
    if not Chat.points[object] then return end
    object:ClearAllPoints();for _,point in ipairs(Chat.points[object]) do object:SetPoint(unpack(point)) end
end
local function place(object,width,height,...)
    if not object then return end
    savePoints(object)
    if not Chat.sizes[object] then Chat.sizes[object]={object:GetWidth(),object:GetHeight()} end
    object:ClearAllPoints();object:SetPoint(...)
    if width then object:SetSize(width,height) end
end
local function selectedFrame()
    return (GENERAL_CHAT_DOCK and FCFDock_GetSelectedWindow and FCFDock_GetSelectedWindow(GENERAL_CHAT_DOCK)) or SELECTED_DOCK_FRAME or SELECTED_CHAT_FRAME or ChatFrame1
end
local function headerExtra(frame)
    local quick=_G.CombatLogQuickButtonFrame_Custom
    return frame==_G.ChatFrame2 and quick and quick:IsVisible() and quick:GetHeight() or 0
end
function Chat.Tab(tab,selected)
    if not tab then return end
    local cfg=DUI.db.chat
    DUI.Style.LiftContent(tab)
    local text=tab:GetFontString() or _G[tab:GetName().."Text"]
    font(text,cfg.fontSize,cfg.enabled);decoration(tab,cfg.enabled)
    if not tab.duiPanel then
        local panel=CreateFrame("Frame",nil,tab)
        panel:SetFrameLevel(math.max(0,tab:GetFrameLevel()-1))
        panel:SetAllPoints(tab);panel:EnableMouse(false);tab.duiPanel=panel
        local line=panel:CreateTexture(nil,"ARTWORK");line.duiOwned=true;line:SetTexture(DUI.Style.white)
        line:SetPoint("BOTTOMLEFT",tab,"BOTTOMLEFT",8,4);line:SetPoint("BOTTOMRIGHT",tab,"BOTTOMRIGHT",-8,4);tab.duiLine=line
    end
    if not cfg.enabled then
        tab.duiPanel:Hide()
        if text then restorePoints(text);if Chat.colors[text] then text:SetTextColor(unpack(Chat.colors[text])) end end
        return
    end
    tab.duiPanel:Show()
    local c=DUI.db.general.accent
    tab.duiLine:SetHeight(DUI.Style.Snap(cfg.tabBorder,tab))
    tab.duiLine:SetVertexColor(c[1],c[2],c[3],selected and .7 or 0)
    if text then
        savePoints(text);if not Chat.colors[text] then Chat.colors[text]={text:GetTextColor()} end
        text:ClearAllPoints();text:SetPoint("CENTER",tab.duiPanel,"CENTER",0,2)
        text:SetTextColor(selected and 0.94 or 0.70,selected and 0.94 or 0.70,selected and 0.98 or 0.78)
    end
end
local function control(button,kind)
    if not button then return end
    local cfg=DUI.db.chat
    decoration(button,cfg.enabled)
    if not Chat.controls[button] then
        local icon=button:CreateTexture(nil,"ARTWORK");icon.duiOwned=true
        icon:SetSize(12,12);icon:SetPoint("CENTER",button,"CENTER")
        icon:SetTexture(DUI.media..(kind=="menu" and "ui-chat.tga" or kind=="friends" and "ui-section-frames.tga" or "ui-chevron.tga"))
        if kind=="up" then icon:SetRotation(math.pi) end
        Chat.controls[button]={icon=icon}
        local hover=button:CreateTexture(nil,"BACKGROUND");hover.duiOwned=true;hover:SetTexture(DUI.Style.white);hover:SetAllPoints(button);hover:Hide()
        Chat.controls[button].hover=hover
        button:HookScript("OnEnter",function(self)
            if DUI.db.chat.enabled then
                local c=DUI.db.general.accent;local rec=Chat.controls[self]
                rec.icon:SetVertexColor(.97,.96,1,1);rec.hover:SetVertexColor(c[1],c[2],c[3],.16);rec.hover:Show()
            end
        end)
        button:HookScript("OnLeave",function(self) local rec=Chat.controls[self];rec.hover:Hide();rec.icon:SetVertexColor(.76,.75,.84,1) end)
    end
    -- One outer shell owns the whole chat; controls carry glyphs and hover only.
    button.duiEnabled=false;DUI.Style.HideRound(button)
    local icon=Chat.controls[button].icon
    if cfg.enabled then icon:Show();icon:SetVertexColor(.76,.75,.84,1) else icon:Hide();Chat.controls[button].hover:Hide() end
end
function Chat.Layout()
    local cfg=DUI.db.chat
    if not cfg.enabled then
        for object,size in pairs(Chat.sizes) do restorePoints(object);object:SetSize(unpack(size)) end
        return
    end
    local main=selectedFrame()
    for cf,info in pairs(Chat.frames) do
        local edit=info.edit
        local anchor=cf.isDocked and main or cf
        if edit then
            place(edit,anchor:GetWidth(),26,"TOPLEFT",anchor,"BOTTOMLEFT",0,-8)
            edit:SetPoint("TOPRIGHT",anchor,"BOTTOMRIGHT",0,-8)
        end
        local typing=edit and edit:IsVisible()
        if cf.isDocked or cf==main then
            for other,record in pairs(Chat.frames) do
                if (other.isDocked or other==main) and record.edit and record.edit:IsVisible() then typing=true end
            end
        end
        info.panel:ClearAllPoints()
        info.panel:SetPoint("TOPLEFT",cf,"TOPLEFT",-36,32+headerExtra(cf))
        info.panel:SetPoint("BOTTOMRIGHT",cf,"BOTTOMRIGHT",10,typing and -42 or -10)
        local ec=DUI.Style.EdgeColor()
        info.panel.duiBorderTint={ec[1],ec[2],ec[3],.45}
        info.panel.duiBackground=DUI.Style.SurfaceColor(cfg.background,"chat");DUI.Style.Paint(info.panel)
        DUI.Style.FinishPanel(info.panel,{enabled=cfg.embellish,intensity=.45,headerHeight=28,glint=false})
        info.header:SetHeight(DUI.Style.Pixel(cf));info.rail:SetWidth(DUI.Style.Pixel(cf))
        info.header:SetVertexColor(.72,.7,.82,.08);info.rail:SetVertexColor(.72,.7,.82,.08)
        if info.input then
            info.input.duiResolvedBorder=cfg.inputBorder
            info.input.line:SetHeight(DUI.Style.Snap(cfg.inputBorder,edit))
            local c=DUI.db.general.accent
            info.input.line:SetVertexColor(c[1],c[2],c[3],info.focused and .5 or .16)
        end
        local step=math.min(24,math.max(12,(cf:GetHeight()-24)/3))
        local buttons=_G[cf:GetName().."ButtonFrame"]
        -- Preserve the native button-frame parent and its fade/visibility logic.
        place(buttons,22,cf:GetHeight(),"TOPRIGHT",cf,"TOPLEFT",-10,0)
        for index,suffix in ipairs({"UpButton","DownButton","BottomButton"}) do
            local button=_G[cf:GetName().."ButtonFrame"..suffix]
            place(button,20,20,"CENTER",cf,"TOPLEFT",-23,-12-index*step)
        end
    end
    place(_G.ChatFrameMenuButton,20,20,"CENTER",main,"TOPLEFT",-23,-12)
    place(_G.FriendsMicroButton,22,22,"CENTER",main,"TOPLEFT",-23,16+headerExtra(main))
    place(_G.FriendsMicroButtonCount,20,20,"CENTER",_G.FriendsMicroButton or main,"CENTER",0,0)
end
function Chat.Request()
    if not Chat.runner then return end
    Chat.runner:SetScript("OnUpdate",function(self) self:SetScript("OnUpdate",nil);DUI.Call(Chat.Refresh) end)
end
function Chat.Refresh()
    local cfg=DUI.db.chat
    for i=1,NUM_CHAT_WINDOWS or 10 do
        local cf=_G["ChatFrame"..i]
        if cf then
            DUI.Style.LiftContent(cf)
            decoration(cf,cfg.enabled)
            local info=Chat.frames[cf]
            if not info then
                local panel=CreateFrame("Frame",nil,cf)
                panel:SetFrameLevel(math.max(0,cf:GetFrameLevel()-1))
                panel:SetPoint("TOPLEFT",cf,"TOPLEFT",-36,32);panel:SetPoint("BOTTOMRIGHT",cf,"BOTTOMRIGHT",10,-10)
                panel:EnableMouse(false);DUI.Style.Shell(panel,function() return DUI.db.chat.border end,6)
                info={panel=panel};Chat.frames[cf]=info
                local header=panel:CreateTexture(nil,"OVERLAY");header.duiOwned=true;header:SetTexture(DUI.Style.white)
                header:SetPoint("TOPLEFT",cf,"TOPLEFT",-2,5);header:SetPoint("TOPRIGHT",cf,"TOPRIGHT",0,5);info.header=header
                local rail=panel:CreateTexture(nil,"OVERLAY");rail.duiOwned=true;rail:SetTexture(DUI.Style.white)
                rail:SetPoint("TOPLEFT",cf,"TOPLEFT",-8,25);rail:SetPoint("BOTTOMLEFT",cf,"BOTTOMLEFT",-8,-3);info.rail=rail
                cf:HookScript("OnSizeChanged",Chat.Request);cf:HookScript("OnShow",Chat.Request);cf:HookScript("OnHide",Chat.Request)
                cf:EnableMouseWheel(true)
                cf:SetScript("OnMouseWheel",function(self,delta)
                    if not DUI.db or not DUI.db.chat.enabled then
                        if type(FloatingChatFrame_OnMouseScroll)=="function" then FloatingChatFrame_OnMouseScroll(self,delta) end
                        return
                    end
                    if IsShiftKeyDown() then
                        if delta>0 then self:ScrollToTop() else self:ScrollToBottom() end
                    else
                        local lines=IsControlKeyDown() and 1 or 3
                        for _=1,lines do if delta>0 then self:ScrollUp() else self:ScrollDown() end end
                    end
                end)
            end
            info.panel.duiBackground=DUI.Style.SurfaceColor(cfg.background,"chat")
            if cfg.enabled then info.panel:Show();DUI.Style.Paint(info.panel) else info.panel:Hide() end
            local key="chat"..i
            if not DUI.Movers.entries[key] then
                local id=i
                DUI.Movers.Register(key,cf,function() return DUI.db.chat end,{label="Чат "..id,position=true,restore=true,
                    active=function() return id==1 and selectedFrame():IsShown() or not cf.isDocked and cf:IsShown() end,
                    related=function() return {_G["ChatFrame"..id.."EditBox"],_G["ChatFrame"..id.."Tab"],_G["ChatFrame"..id.."ButtonFrame"]} end})
            end
            DUI.Movers.Position(key,cf)
            font(cf,cfg.fontSize,cfg.enabled)
            local edit=_G["ChatFrame"..i.."EditBox"]
            info.edit=edit
            if edit then DUI.Style.LiftContent(edit) end
            font(edit,cfg.fontSize,cfg.enabled);decoration(edit,cfg.enabled)
            font(edit and edit.header or _G["ChatFrame"..i.."EditBoxHeader"],cfg.fontSize,cfg.enabled)
            font(edit and edit.headerSuffix or _G["ChatFrame"..i.."EditBoxHeaderSuffix"],cfg.fontSize,cfg.enabled)
            font(_G["ChatFrame"..i.."EditBoxLanguage"],cfg.fontSize,cfg.enabled)
            if edit then
                if not info.input then
                    local panel=CreateFrame("Frame",nil,edit)
                    panel:SetFrameLevel(math.max(0,edit:GetFrameLevel()-1))
                    panel:SetAllPoints(edit);panel:EnableMouse(false);info.input=panel
                    local line=panel:CreateTexture(nil,"ARTWORK");line.duiOwned=true;line:SetTexture(DUI.Style.white)
                    line:SetPoint("TOPLEFT",edit,"TOPLEFT",0,3);line:SetPoint("TOPRIGHT",edit,"TOPRIGHT",0,3);panel.line=line
                    edit:HookScript("OnShow",Chat.Request);edit:HookScript("OnHide",Chat.Request)
                    edit:HookScript("OnEditFocusGained",function() info.focused=true;Chat.Request() end)
                    edit:HookScript("OnEditFocusLost",function() info.focused=false;Chat.Request() end)
                end
                if cfg.enabled then info.input:Show() else info.input:Hide() end
            end
            Chat.Tab(_G["ChatFrame"..i.."Tab"],not cf.isDocked or selectedFrame()==cf)
            local buttons=_G["ChatFrame"..i.."ButtonFrame"]
            decoration(buttons,cfg.enabled)
            for _,suffix in ipairs({"UpButton","DownButton","BottomButton"}) do
                control(_G["ChatFrame"..i.."ButtonFrame"..suffix],suffix=="UpButton" and "up" or "down")
            end
            control(_G["ChatFrame"..i.."ButtonFrameMinimizeButton"],"down")
        end
    end
    control(ChatFrameMenuButton,"menu");control(FriendsMicroButton,"friends")
    if cfg.enabled and _G.FriendsMicroButtonCount and _G.FriendsMicroButton and Chat.controls[FriendsMicroButton] then
        local online=tonumber(_G.FriendsMicroButtonCount:GetText() or "") or 0
        if online>0 then Chat.controls[FriendsMicroButton].icon:Hide();_G.FriendsMicroButtonCount:SetAlpha(1)
        else Chat.controls[FriendsMicroButton].icon:Show();_G.FriendsMicroButtonCount:SetAlpha(0) end
    end
    font(_G.FriendsMicroButtonCount,math.min(12,cfg.fontSize),cfg.enabled)
    Chat.Layout()
end
function Chat.Build()
    Chat.runner=CreateFrame("Frame")
    hooksecurefunc("FCF_OpenNewWindow",function() DUI.Call(Chat.Refresh) end)
    hooksecurefunc("FCFTab_UpdateColors",function(tab,selected) DUI.Call(Chat.Tab,tab,selected) end)
    hooksecurefunc("ChatEdit_UpdateHeader",function(edit)
        if DUI.db.chat.enabled then font(edit.header or _G[edit:GetName().."Header"],DUI.db.chat.fontSize,true) end
    end)
    for _,name in ipairs({"FCF_DockUpdate","FCFDock_SelectWindow","FCF_UnDockFrame","FCF_SetTabPosition","FCF_UpdateButtonSide","FCF_RestorePositionAndDimensions"}) do
        if type(_G[name])=="function" then hooksecurefunc(name,Chat.Request) end
    end
end
DUI.RegisterModule("Chat",Chat)
