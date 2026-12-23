local _,DUI=...
local M={saved={},windows={},buttons={},hooks={}}
DUI.Meters=M
function M.Enabled(kind) local c=DUI.db.meters;return c.enabled and c[kind] end
local function record(object,kind)
    if not object then return end
    local r=M.saved[object]
    if not r then r={kind=kind};M.saved[object]=r end
    if not r.active then
        for _,key in ipairs({"alpha","texture","font","shadow","offset","backdropSaved","backdrop","bg","edge","vertex","size","points"}) do r[key]=nil end
    end
    r.active=true
    return r
end
local function remember(object,kind,key,getter)
    local r=record(object,kind)
    if not r[key] then r[key]={getter(object)} end
    r.active=true;return r
end
local function alpha(object,kind,value)
    if not object then return end
    local r=remember(object,kind,"alpha",object.GetAlpha);r.a=true;r.hidden=value==0
    -- Details animates its chrome on mouseover. Keep only those textures hidden;
    -- the meter still owns all frame visibility and button fades.
    if r.hidden and not r.alphaHook then
        r.alphaHook=true
        hooksecurefunc(object,"SetAlpha",function(self,n)
            if r.active and r.hidden and M.Enabled(r.kind) and n~=0 then self:SetAlpha(0) end
        end)
    end
    object:SetAlpha(value)
end
local function texture(object,kind,file)
    if object then local r=remember(object,kind,"texture",object.GetTexture);r.t=true;object:SetTexture(file) end
end
local function backdrop(frame,kind)
    if not frame or not frame.GetBackdrop then return end
    local r=record(frame,kind)
    if not r.backdropSaved then
        r.backdropSaved=true;r.backdrop=frame:GetBackdrop();r.bg={frame:GetBackdropColor()};r.edge={frame:GetBackdropBorderColor()}
    end
    r.active=true;r.b=true;frame:SetBackdrop(nil)
end
local function size(object,kind,w,h)
    local r=record(object,kind);r.active=true
    if not r.size then r.size={object:GetWidth(),object:GetHeight()} end
    r.z=true;object:SetSize(w,h)
end
local function place(object,kind,w,h,...)
    if not object then return end
    local r=record(object,kind);r.active=true
    if not r.points then r.points={};for i=1,object:GetNumPoints() do r.points[i]={object:GetPoint(i)} end end
    r.p=true;object:ClearAllPoints();object:SetPoint(...)
    if w then size(object,kind,w,h) end
end
local function vertex(object,kind,...)
    if object then local r=remember(object,kind,"vertex",object.GetVertexColor);r.v=true;object:SetVertexColor(...) end
end
local function font(text,kind,height,number)
    if not text then return end
    local r=remember(text,kind,"font",text.GetFont);r.f=true
    text:SetFont(DUI.Style.Font(number and "number" or nil),height,"")
    if text.GetShadowColor and text.GetShadowOffset then
        remember(text,kind,"shadow",text.GetShadowColor);remember(text,kind,"offset",text.GetShadowOffset);r.s=true
        text:SetShadowColor(0,0,0,.8);text:SetShadowOffset(1,-1)
    end
end
local function textSize(row)
    return math.min(DUI.db.meters.fontSize,math.max(8,row:GetHeight()-2))
end
function M.Reset(kind)
    for object,r in pairs(M.saved) do
        if r.kind==kind and r.active then
            r.active=false;r.hidden=false
            if r.a then object:SetAlpha(unpack(r.alpha));r.a=nil end
            if r.t then object:SetTexture(unpack(r.texture));r.t=nil end
            if r.f then object:SetFont(unpack(r.font));r.f=nil end
            if r.s then object:SetShadowColor(unpack(r.shadow));object:SetShadowOffset(unpack(r.offset));r.s=nil end
            if r.b then object:SetBackdrop(r.backdrop);object:SetBackdropColor(unpack(r.bg));object:SetBackdropBorderColor(unpack(r.edge));r.b=nil end
            if r.v then object:SetVertexColor(unpack(r.vertex));r.v=nil end
            if r.z then object:SetSize(unpack(r.size));r.z=nil end
            if r.p then object:ClearAllPoints();for _,point in ipairs(r.points) do object:SetPoint(unpack(point)) end;r.p=nil end
        end
    end
    for _,r in pairs(M.windows) do if r.kind==kind then r.panel.duiEnabled=false;r.panel:Hide() end end
    for _,r in pairs(M.buttons) do if r.kind==kind then r.icon:Hide();r.hover:Hide() end end
end
function M.Thumb(thumb,kind)
    if not thumb then return end
    texture(thumb,kind,DUI.Style.white);vertex(thumb,kind,.65,.62,.74,.65)
    size(thumb,kind,5,thumb:GetHeight())
end
function M.Paint(panel)
    DUI.Style.FinishPanel(panel,{enabled=DUI.db.meters.embellish,intensity=.4,headerHeight=24,glint=false})
    DUI.Style.PaintPanel(panel,DUI.db.meters)
end
function M.Control(button,kind,file,rotation)
    if button and button.widget then button=button.widget end -- DetailsFramework wrapper
    if not button or not button.GetRegions then return end
    local r=M.buttons[button]
    if not r then
        r={kind=kind};M.buttons[button]=r
        r.icon=button:CreateTexture(nil,"OVERLAY");r.icon.duiMeterOwned=true;r.icon:SetPoint("CENTER",button,"CENTER")
        r.hover=button:CreateTexture(nil,"BACKGROUND");r.hover.duiMeterOwned=true;r.hover:SetTexture(DUI.Style.white);r.hover:SetAllPoints(button);r.hover:Hide()
        button:HookScript("OnEnter",function()
            if M.Enabled(r.kind) then local c=DUI.db.general.accent;r.hover:SetVertexColor(c[1],c[2],c[3],.16);r.hover:Show();r.icon:SetVertexColor(.97,.96,1,1) end
        end)
        button:HookScript("OnLeave",function() r.hover:Hide();r.icon:SetVertexColor(.81,.8,.88,1) end)
        if button.IsEnabled then
            local function state() if M.Enabled(r.kind) then local value=button:IsEnabled();r.icon:SetAlpha(value and value~=0 and 1 or .35) end end
            hooksecurefunc(button,"Enable",state);hooksecurefunc(button,"Disable",state)
        end
    end
    for _,region in ipairs({button:GetRegions()}) do
        if region:GetObjectType()=="Texture" and not region.duiMeterOwned then alpha(region,kind,0) end
    end
    r.icon:SetTexture(DUI.media..file);r.icon:SetRotation(rotation or 0)
    local size=math.max(7,math.min(13,button:GetWidth()-2,button:GetHeight()-2));r.icon:SetSize(size,size)
    r.icon:SetVertexColor(.81,.8,.88,1);r.icon:Show()
    if button.IsEnabled then local value=button:IsEnabled();r.icon:SetAlpha(value and value~=0 and 1 or .35) end
end
function M.Window(frame,kind,key,label)
    if not frame then return end
    local r=M.windows[frame]
    if not r then
        r={kind=kind};M.windows[frame]=r
        r.panel=DUI.Style.LightPanel(frame,function() return DUI.db.meters end);r.panel.duiMeterOwned=true
        frame:HookScript("OnShow",function() if M.Enabled(kind) then M.Request() end end)
        if key then
            DUI.Movers.Register(key,frame,function() return DUI.db.meters end,{label=label,position=true,restore=true,
                active=function() return M.Enabled(kind) and frame:IsShown() end})
            DUI.Movers.Position(key,frame)
        end
    end
    r.panel.duiEnabled=true;r.panel:Show();M.Paint(r.panel)
    if M.refreshing and key then DUI.Movers.Position(key,frame) end
    return r.panel
end
function M.DetailsRow(row)
    if not row or not M.Enabled("details") then return end
    -- Preserve the native StatusBar texture object: Details uses its anchors and
    -- a second texture to implement mirrored bars and its own animation.
    texture(row.textura,"details",DUI.media.."bar-center.tga")
    texture(row.right_to_left_texture,"details",DUI.media.."bar-center.tga")
    texture(row.background,"details",DUI.media.."action-well.tga")
    backdrop(row.border,"details")
    alpha(row.modelbox_low,"details",0);alpha(row.modelbox_high,"details",0)
    local size=textSize(row)
    font(row.texto_esquerdo,"details",size);font(row.texto_direita,"details",size,true)
end
function M.DetailsWindow(instance)
    if not M.Enabled("details") or not instance or not instance.baseframe then return end
    local frame=instance.baseframe
    if frame:GetWidth()<40 or frame:GetHeight()<1 then M.Request();return end
    local panel=M.Window(frame,"details","meter-details-"..tostring(instance.meu_id or 1),"Details "..tostring(instance.meu_id or 1))
    backdrop(frame,"details");backdrop(instance.bgdisplay,"details");backdrop(instance.windowBackgroundDisplay,"details")
    alpha(frame.wallpaper,"details",0)
    for _,key in ipairs({"barra_esquerda","barra_direita","barra_fundo","scroll_up","scroll_down","scroll_middle"}) do alpha(frame[key],"details",0) end
    local header=frame.cabecalho or {}
    for _,key in ipairs({"ball_point","ball","emenda","ball_r","top_bg","atributo_icon"}) do alpha(header[key],"details",0) end
    for _,region in pairs(frame.rodape or {}) do if region.GetObjectType and region:GetObjectType()=="Texture" then alpha(region,"details",0) end end
    for _,key in ipairs({"h_cima","h_baixo","h_esquerda","h_direita"}) do alpha(instance[key],"details",0) end
    local controls={fechar="ui-close.tga",modo_selecao="ui-options.tga",segmento="ui-section-news.tga",atributo="ui-section-bars.tga",report="ui-copy.tga",reset="ui-reset.tga"}
    local visible={}
    for _,key in ipairs({"fechar","reset","report","atributo","segmento","modo_selecao"}) do
        local button=header[key];button=button and (button.widget or button)
        if button and button:IsShown() then visible[#visible+1]=button end
    end
    local step=math.min(19,(frame:GetWidth()-8)/math.max(1,#visible));local y=instance.toolbar_side==2 and -12 or 12
    for i,button in ipairs(visible) do place(button,"details",step-2,16,"CENTER",frame,instance.toolbar_side==2 and "BOTTOMRIGHT" or "TOPRIGHT",-6-(i-.5)*step,y) end
    for key,file in pairs(controls) do M.Control(header[key],"details",file) end
    font(instance.menu_attribute_string,"details",DUI.db.meters.fontSize)
    if instance.menu_attribute_string then
        local available=frame:GetWidth()-#visible*step-16
        place(instance.menu_attribute_string,"details",math.max(10,available),18,"LEFT",frame,instance.toolbar_side==2 and "BOTTOMLEFT" or "TOPLEFT",5,y)
        alpha(instance.menu_attribute_string,"details",available>=45 and 1 or 0)
    end
    font(instance.freeze_texto,"details",DUI.db.meters.fontSize)
    if frame.statusbar then backdrop(frame.statusbar,"details");font(frame.statusbar.text,"details",DUI.db.meters.fontSize) end
    local scroll=instance.scroll or instance.scrollbar
    M.Thumb(scroll and scroll.thumb,"details")
    M.Control(frame.button_up,"details","ui-chevron.tga",math.pi);M.Control(frame.button_down,"details","ui-chevron.tga")
    local toolbarBottom=instance.toolbar_side==2
    panel:ClearAllPoints();panel:SetPoint("TOPLEFT",frame,"TOPLEFT",-3,toolbarBottom and 4 or 24)
    panel:SetPoint("BOTTOMRIGHT",frame,"BOTTOMRIGHT",3,-(toolbarBottom and 24 or frame.statusbar and frame.statusbar:IsShown() and 20 or 5))
    M.Paint(panel)
    for _,row in pairs(instance.barras or {}) do M.DetailsRow(row) end
end
function M.SkadaWindow(win)
    if not M.Enabled("skada") or not win or not win.bargroup then return end
    local g=win.bargroup
    local name=win.db and win.db.name or tostring(g)
    local panel=M.Window(g,"skada","meter-skada-"..name,"Skada: "..name)
    backdrop(g,"skada");backdrop(g.button,"skada");backdrop(g.bgframe,"skada")
    local body=g.bgframe and g.bgframe:IsShown() and g.bgframe or g
    local title=g.button and g.button:IsShown() and g.button or body
    panel:ClearAllPoints()
    if win.db and win.db.reversegrowth then
        panel:SetPoint("TOPLEFT",body,"TOPLEFT",-4,4);panel:SetPoint("BOTTOMRIGHT",title,"BOTTOMRIGHT",4,-4)
    else
        panel:SetPoint("TOPLEFT",title,"TOPLEFT",-4,4);panel:SetPoint("BOTTOMRIGHT",body,"BOTTOMRIGHT",4,-4)
    end
    M.Paint(panel)
    font(g.button and g.button:GetFontString(),"skada",DUI.db.meters.fontSize)
    M.Control(g.optbutton,"skada","ui-options.tga")
    if type(g.buttons)=="table" then
        for _,btn in ipairs(g.buttons) do M.Control(btn,"skada","ui-options.tga") end
    end
    for _,bar in pairs(g:GetBars() or {}) do
        texture(bar.fg or bar.texture,"skada",DUI.media.."bar-center.tga")
        texture(bar.bg or bar.bgtexture,"skada",DUI.media.."action-well.tga")
        alpha(bar.spark,"skada",0)
        local size=textSize(bar);font(bar.label,"skada",size);font(bar.timerLabel,"skada",size,true)
    end
end
function M.RecountWindow()
    local recount=_G.Recount;local frame=recount and recount.MainWindow
    if not M.Enabled("recount") or not frame then return end
    M.Window(frame,"recount","meter-recount","Recount");backdrop(frame,"recount")
    font(frame.Title,"recount",DUI.db.meters.fontSize)
    for key,file in pairs({CloseButton="ui-close.tga",ResetButton="ui-reset.tga",FileButton="ui-section-news.tga",ConfigButton="ui-options.tga",ReportButton="ui-copy.tga",DragBottomLeft="ui-grip.tga",DragBottomRight="ui-grip.tga"}) do M.Control(frame[key],"recount",file) end
    M.Control(frame.LeftButton,"recount","ui-chevron.tga",math.pi/2);M.Control(frame.RightButton,"recount","ui-chevron.tga",-math.pi/2)
    if frame.ScrollBar and frame.ScrollBar:GetName() then
        local name=frame.ScrollBar:GetName().."ScrollBar"
        M.Thumb(_G[name.."ThumbTexture"],"recount")
        M.Control(_G[name.."ScrollUpButton"],"recount","ui-chevron.tga",math.pi)
        M.Control(_G[name.."ScrollDownButton"],"recount","ui-chevron.tga")
    end
    for _,row in pairs(frame.Rows or {}) do
        if row.StatusBar then texture(row.StatusBar:GetStatusBarTexture(),"recount",DUI.media.."bar-center.tga") end
        local size=textSize(row);font(row.LeftText,"recount",size);font(row.RightText,"recount",size,true)
    end
end
local function hook(object,name,callback)
    if not object or type(object[name])~="function" then return end
    local done=M.hooks[object];if not done then done={};M.hooks[object]=done end
    if done[name] then return end
    done[name]=true;hooksecurefunc(object,name,function(...) DUI.Call(callback,...) end)
end
function M.Hook()
    local d=_G.Details or _G._detalhes
    if d then
        hook(d,"InstanceRefreshRows",function(self,instance) M.DetailsWindow(instance or self) end)
        for _,name in ipairs({"ChangeSkin","ApplySavedSkin","SetBackdropTexture","SetBackgroundAlpha","SetWindowColor","AttributeMenu","MenuAnchor","SetToolbarSide"}) do hook(d,name,M.Request) end
        hook(d,"CreateInstance",M.Request)
        if d.gump then hook(d.gump,"CriaNovaBarra",function(_,instance,index) M.DetailsRow(instance.barras and instance.barras[index]) end) end
    end
    local s=_G.Skada
    if s then
        local display=s.displays and s.displays.bar
        for _,name in ipairs({"Create","ApplySettings","Update","AdjustBackgroundHeight"}) do hook(display,name,function(_,win) M.SkadaWindow(win) end) end
        hook(s,"CreateWindow",M.Request);hook(s,"ReloadSettings",M.Request)
    end
    local r=_G.Recount
    for _,name in ipairs({"CreateMainWindow","RefreshMainWindow","ResizeMainWindow","UpdateBarTextures","SetBarTextures","SetFont","SetupMainWindowButtons"}) do hook(r,name,M.RecountWindow) end
end
function M.Refresh()
    M.Hook();M.refreshing=true
    local d=_G.Details or _G._detalhes
    if M.Enabled("details") then for _,instance in pairs(d and d.tabela_instancias or {}) do M.DetailsWindow(instance) end else M.Reset("details") end
    local s=_G.Skada
    if M.Enabled("skada") then for _,win in pairs(s and s.GetWindows and s:GetWindows() or {}) do M.SkadaWindow(win) end else M.Reset("skada") end
    if M.Enabled("recount") then M.RecountWindow() else M.Reset("recount") end
    M.refreshing=false
end
function M.Request()
    if M.runner then M.runner:SetScript("OnUpdate",function(self) self:SetScript("OnUpdate",nil);DUI.AfterCombat("meters-refresh",M.Refresh) end) end
end
function M.Build() M.runner=CreateFrame("Frame");M.Hook() end
DUI.On("ADDON_LOADED",function(_,name)
    if DUI.ready and (name=="Details" or name=="Skada" or name=="Recount") then M.Hook();M.Request() end
end)
DUI.RegisterModule("Meters",M)
