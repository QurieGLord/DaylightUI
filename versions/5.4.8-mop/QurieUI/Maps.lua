local _,QUI=...
local Maps={hooks={},watched={},headerObjects={},headerBits={},choices={},extraMenus={}}
QUI.Maps=Maps
local function config() return QUI.db.maps end
local world=QUI.NativeSkin.New(config,function() Maps.Request() end)
local zone=QUI.NativeSkin.New(function()
    local c=config();return {enabled=c.battlefield,border=c.border,opacity=c.opacity,fontSize=c.fontSize}
end,function() Maps.Request() end)
Maps.world,Maps.zone=world,zone
local function watch(frame,callback)
    if frame and not Maps.watched[frame] then
        Maps.watched[frame]=true
        frame:HookScript("OnShow",function() QUI.Call(callback) end)
        frame:HookScript("OnSizeChanged",function() Maps.Request() end)
    end
end
local function hideChrome(skin,o,nativeAlpha)
    if not o then return end
    local r=skin.saved[o]
    if r and r.active and r.a then
        if nativeAlpha~=nil then r.alpha=nativeAlpha elseif o:GetAlpha()~=0 then r.alpha=o:GetAlpha() end
    end
    skin:Alpha(o,0)
end
-- Native mode switches and dropdown refreshes may write fresh layout values.
local function capture(o,r)
    if not r or not r.active then return end
    if r.mapPoints then
        local current={};for i=1,o:GetNumPoints() do current[i]={o:GetPoint(i)} end
        local same=#current==#r.mapPoints
        for i,p in ipairs(current) do for j,v in ipairs(p) do if not r.mapPoints[i] or r.mapPoints[i][j]~=v then same=false end end end
        if not same then r.points=current end
    end
    if r.mapSize then
        if o:GetWidth()~=r.mapSize[1] then r.width=o:GetWidth() end
        if o:GetHeight()~=r.mapSize[2] then r.height=o:GetHeight() end
    end
end
local function place(skin,o,w,h,...)
    if not o then return end
    capture(o,skin.saved[o]);skin:Place(o,w,h,...)
    local r=skin.saved[o];r.mapPoints={};for i=1,o:GetNumPoints() do r.mapPoints[i]={o:GetPoint(i)} end
    if w then r.mapSize={w,h} end
end
local function chromePlace(...) place(world,...) end
-- Pure 1px vector rim for map frames (no legacy action-edge bevels).
function Maps.Rim(panel)
    if not panel or not panel.quiMapRim or not panel.edges then return end
    local ec=QUI.Style.EdgeColor()
    local ea=QUI.Style.IsGlass() and 0.60 or 0.86
    for _,t in ipairs(panel.edges) do
        t:SetVertexColor(ec[1],ec[2],ec[3],ea)
        t:Show()
    end
end
local function rim(panel,on)
    if not panel then return end
    panel.quiMapRim=on
    if not panel.quiMapRimHook then panel.quiMapRimHook=true;panel:HookScript("OnSizeChanged",function(self) Maps.Rim(self) end) end
    if on then Maps.Rim(panel) else QUI.Style.PaintPanel(panel) end
end
local function readable(skin,frame,nativeSize)
    if not frame then return end
    for _,r in ipairs({frame:GetRegions()}) do
        if r:GetObjectType()=="FontString" then
            skin.shared[r]=true
            local state=skin.saved[r]
            local size=nativeSize and ((state and state.active and state.font and state.font[2]) or select(2,r:GetFont()))
            skin:Font(r,size or nil)
            local red,green,blue=skin:NativeColor(r)
            if math.max(red or 0,green or 0,blue or 0)<.35 then skin:Color(r,.87,.86,.94,1) end
        end
    end
end
local function finish(panel,intensity,compact)
    QUI.Style.FinishPanel(panel,{enabled=config().embellish,intensity=intensity,headerHeight=compact and 28 or 64,glint=not compact})
end
local function dropdown(name)
    local f=_G[name];if not f then return end
    world:Decor(f);readable(world,f)
    world:Font(_G[name.."Text"]);world:Button(_G[name.."Button"],"ui-chevron.tga")
    local control=world.controls[_G[name.."Button"]]
    if control and control.icon then control.icon:ClearAllPoints();control.icon:SetPoint("CENTER",_G[name.."Button"],"CENTER") end
    -- Match the visible label/arrow inside the native atlas end padding.
    local p=world:Panel(f,.22);p:ClearAllPoints()
    p:SetPoint("TOPLEFT",f,"TOPLEFT",16,-2);p:SetPoint("BOTTOMRIGHT",f,"BOTTOMRIGHT",-16,3)
    QUI.Style.PaintPanel(p);rim(p,false)
end
local function headerObject(o) if o then Maps.headerObjects[o]=true end;return o end
local function fullDropdown(name,x,width,panel)
    local f=_G[name];if not f then return end
    headerObject(f)
    local state=world.saved[f];local original=state and state.points[1];local anchor=original and original[1] or f:GetPoint()
    local right=anchor=="TOPRIGHT"
    chromePlace(f,width,22,right and "TOPRIGHT" or "TOPLEFT",panel,"TOPLEFT",x+(right and width or 0),-42)
    local selected=_G[name.."Text"];local arrow=_G[name.."Button"];headerObject(selected);headerObject(arrow)
    local caption
    for _,r in ipairs({f:GetRegions()}) do
        if r:GetObjectType()=="FontString" and r~=selected and not world.owned[r] then
            caption=caption or r:GetText();headerObject(r);world:Alpha(r,0)
        end
    end
    world:Alpha(selected,0)
    local choice=Maps.choices[f]
    if not choice then
        choice={text=f:CreateFontString(nil,"OVERLAY"),label=f:CreateFontString(nil,"OVERLAY")};Maps.choices[f]=choice
        for _,t in pairs(choice) do world.owned[t]=true;Maps.headerBits[t]=true end
        choice.text:SetJustifyH("LEFT");choice.label:SetJustifyH("LEFT")
    end
    local th=QUI.Style.Theme()
    choice.text:SetFont(QUI.Style.Font(),math.min(12,config().fontSize),"");choice.text:SetText(selected and selected:GetText() or "")
    choice.text:SetTextColor(th.text[1],th.text[2],th.text[3],1);choice.text:ClearAllPoints();choice.text:SetPoint("LEFT",f,"LEFT",10,0);choice.text:SetSize(width-36,18);choice.text:Show()
    choice.label:SetFont(QUI.Style.Font(),10,"");choice.label:SetText(caption or "");choice.label:SetTextColor(th.muted[1],th.muted[2],th.muted[3],1)
    choice.label:ClearAllPoints();choice.label:SetPoint("BOTTOMLEFT",f,"TOPLEFT",10,3);choice.label:SetSize(width-12,12);choice.label:Show()
    local p=world:Panel(f,.30);p:ClearAllPoints();p:SetAllPoints(f);QUI.Style.PaintPanel(p);rim(p,true)
    choice.width=width
    chromePlace(arrow,width,22,"TOPLEFT",f,"TOPLEFT",0,0)
    if arrow then
        world:Save(arrow).i=true;arrow:SetHitRectInsets(0,0,0,0)
        -- Keep the real button/callback, but clear its small native state art.
        -- C-side hover/press can show these regions without Lua SetAlpha calls.
        for _,method in ipairs({"GetNormalTexture","GetPushedTexture","GetHighlightTexture","GetDisabledTexture"}) do
            local t=arrow[method] and arrow[method](arrow)
            if t then headerObject(t);world:Texture(t,nil) end
        end
        if not arrow.quiMapChoiceHover then
            arrow.quiMapChoiceHover=true
            arrow:HookScript("OnEnter",function()
                if config().enabled and Maps.fullLayout then
                    local hover=world.controls[arrow].hover;hover:SetVertexColor(.65,.69,.79,.055)
                end
            end)
        end
        if world.panels[arrow] then world.panels[arrow]:Hide() end
        local icon=world.controls[arrow] and world.controls[arrow].icon
        if icon then icon:ClearAllPoints();icon:SetPoint("RIGHT",arrow,"RIGHT",-10,0);icon:SetSize(13,13);icon:SetVertexColor(.96,.96,1,1) end
    end
end
local function restoreHeader()
    for o in pairs(Maps.headerObjects) do capture(o,world.saved[o]);world:Restore(o) end
    for t in pairs(Maps.headerBits) do t:Hide() end
    Maps.fullLayout=false
end
local function fullHeader(panel)
    Maps.fullLayout=true
    for _,entry in ipairs({{"WorldMapZoneMinimapDropDown",16,218},{"WorldMapContinentDropDown",248,162},{"WorldMapZoneDropDown",424,252},{"WorldMapLevelDropDown",806,150}}) do fullDropdown(entry[1],entry[2],entry[3],panel) end
    local zoom=headerObject(_G.WorldMapZoomOutButton);chromePlace(zoom,102,22,"TOPLEFT",panel,"TOPLEFT",690,-42)
    for i,name in ipairs({"WorldMapLevelUpButton","WorldMapLevelDownButton"}) do
        local b=headerObject(_G[name]);chromePlace(b,18,18,"TOPLEFT",panel,"TOPLEFT",960,-(i==1 and 27 or 47))
    end
end
function Maps.World()
    local f=_G.WorldMapFrame;local detail=_G.WorldMapDetailFrame;local guide=_G.WorldMapPositioningGuide
    if not f or not detail or not guide then return end
    watch(f,Maps.World)
    if InCombatLockdown() and f:IsProtected() then QUI.AfterCombat("maps-world",Maps.World);return end
    for o,r in pairs(world.saved) do capture(o,r) end
    if not config().enabled then restoreHeader();world:Reset();if QUI.Quests then QUI.Quests.Shared() end;return end
    -- Only the named border atlases are replaced. Tile textures, overlays,
    -- map hit rectangles, unit arrows and the QuestPOI engine stay untouched.
    for i=1,20 do world:Alpha(_G["WorldMapFrameTexture"..i],0) end
    hideChrome(world,_G.WorldMapFrameMiniBorderLeft);hideChrome(world,_G.WorldMapFrameMiniBorderRight)
    for _,key in ipairs({"BorderFrame","PortraitFrame","TopTileStreaks","TitleBg"}) do
        local o=f[key] or _G["WorldMapFrame"..key]
        if type(o)=="table" then if o.GetRegions then world:Decor(o);world:Backdrop(o) else world:Alpha(o,0) end end
    end
    world:Alpha(_G.BlackoutWorld,.35)
    local th=QUI.Style.Theme()
    local small=WORLDMAP_SETTINGS and WORLDMAP_SETTINGS.size==(WORLDMAP_WINDOWED_SIZE or .573)
    if small and Maps.fullLayout then restoreHeader() end
    local p=world:Panel(f);p:ClearAllPoints()
    if small then
        p:SetPoint("TOPLEFT",detail,"TOPLEFT",-10,32);p:SetPoint("BOTTOMRIGHT",detail,"BOTTOMRIGHT",10,-30)
    else
        p:SetPoint("TOPLEFT",guide,"TOPLEFT",4,-4);p:SetPoint("BOTTOMRIGHT",guide,"BOTTOMRIGHT",-4,4)
    end
    -- Follow native map transparency without writing its saved opacity/CVars.
    p:SetAlpha(small and (.5+.5*(1-(WORLDMAP_SETTINGS.opacity or 0))) or 1)
    QUI.Style.PaintPanel(p);finish(p,.6,small);rim(p,not small)
    chromePlace(_G.WorldMapFrameTitle,nil,nil,"TOP",p,"TOP",0,small and -10 or -9)
    chromePlace(_G.WorldMapFrameCloseButton,20,20,"TOPRIGHT",p,"TOPRIGHT",-8,-6)
    chromePlace(_G.WorldMapFrameSizeDownButton,20,20,"TOPRIGHT",p,"TOPRIGHT",-32,-6)
    chromePlace(_G.WorldMapFrameSizeUpButton,20,20,"TOPRIGHT",p,"TOPRIGHT",-32,-6)
    local titleButton=_G.WorldMapTitleButton
    if titleButton then
        chromePlace(titleButton,nil,nil,"TOPLEFT",p,"TOPLEFT",8,-2)
        titleButton:SetPoint("TOPRIGHT",p,"TOPRIGHT",-60,-2)
        local r=world.saved[titleButton];r.mapPoints={};for i=1,titleButton:GetNumPoints() do r.mapPoints[i]={titleButton:GetPoint(i)} end
    end
    world:Font(_G.WorldMapFrameTitle,small and config().fontSize+2 or math.min(14,config().fontSize+2));world:Color(_G.WorldMapFrameTitle,th.text[1],th.text[2],th.text[3],1)
    for _,entry in ipairs({{"WorldMapFrameCloseButton","ui-close.tga"},{"WorldMapFrameSizeDownButton","ui-chevron.tga"},
        {"WorldMapFrameSizeUpButton","ui-chevron.tga",math.pi},{"WorldMapLevelUpButton","ui-chevron.tga",math.pi},
        {"WorldMapLevelDownButton","ui-chevron.tga"},{"WorldMapZoomOutButton"}}) do world:Button(_G[entry[1]],entry[2],entry[3]) end
    for _,name in ipairs({"WorldMapContinentDropDown","WorldMapZoneDropDown","WorldMapLevelDropDown","WorldMapZoneMinimapDropDown"}) do dropdown(name) end
    if not small then fullHeader(p) end
    local showDD=_G.WorldMapShowDropDown
    if showDD then
        chromePlace(showDD,148,22,"BOTTOMRIGHT",p,"BOTTOMRIGHT",-10,5)
        world:DropDown(showDD,148,22)
    end
    for _,name in ipairs({"WorldMapTrackQuest","WorldMapQuestShowObjectives","WorldMapShowDigSites"}) do
        local b=_G[name]
        if b then world:CheckBox(b,16) end
        world:Font(_G[name.."Text"]);world:Color(_G[name.."Text"],th.text[1],th.text[2],th.text[3],1)
    end
    for _,name in ipairs({"WorldMapQuestScrollFrame","WorldMapQuestDetailScrollFrame","WorldMapQuestRewardScrollFrame"}) do
        local scroll=_G[name]
        if scroll then
            if not small then world:Panel(scroll,.14) end
            world:Scrollbar(scroll,3);readable(world,scroll)
        end
    end
    -- Quest rows are pooled by Blizzard. Never change their IDs, dimensions,
    -- difficulty colors, cached line metrics, POI buttons or selection callbacks.
    local child=_G.WorldMapQuestScrollChildFrame
    if child then for _,row in ipairs({child:GetChildren()}) do if not world.owned[row] and not row.quiLightPanel then readable(world,row,true) end end end
    world:Highlight(_G.WorldMapQuestSelectBar);world:Highlight(_G.WorldMapQuestHighlightBar)
    if QUI.Quests then QUI.Quests.Shared() end
end
function Maps.Zone()
    local f=_G.BattlefieldMinimap;local tab=_G.BattlefieldMinimapTab
    if not f or not tab then return end
    watch(f,Maps.Zone);watch(tab,Maps.Zone)
    if InCombatLockdown() and f:IsProtected() then QUI.AfterCombat("maps-zone",Maps.Zone);return end
    if not config().battlefield then
        if Maps.zoneNativeFont then
            tab:SetText(Maps.zoneNativeText or "")
            if Maps.zoneNativeShown then Maps.zoneNativeFont:Show() else Maps.zoneNativeFont:Hide() end
        end
        zone:Reset();if Maps.zoneNativeFont then Maps.zoneNativeFont:SetWidth(0) end
        Maps.zoneNativeFont=nil;Maps.zoneNativeText=nil;Maps.zoneTextWidth=nil
        if Maps.zoneTitle then Maps.zoneTitle:Hide();Maps.zoneSettings:Hide() end;return
    end
    local alpha=1-((BattlefieldMinimapOptions and BattlefieldMinimapOptions.opacity) or .7)
    hideChrome(zone,_G.BattlefieldMinimapBackground,alpha);hideChrome(zone,_G.BattlefieldMinimapCorner,alpha)
    -- A transparent rim keeps the original Shift-M opacity useful: an opaque
    -- addon background would otherwise make its transparent tiles dark.
    local p=zone:Panel(f,0);p:ClearAllPoints()
    local tile=_G.BattlefieldMinimap1
    -- The native 225x150 frame contains a 4x3 texture atlas with transparent
    -- padding. Border the 1002x668 map image, not the full atlas/frame extent.
    local width=(tile and tile:GetWidth() or f:GetWidth()/4)*1002/256
    local height=(tile and tile:GetHeight() or f:GetWidth()/4)*668/256
    local stroke=math.max(QUI.Style.Pixel(p),config().border)
    p:SetPoint("TOPLEFT",tile or f,"TOPLEFT",-stroke,stroke);p:SetSize(width+2*stroke,height+2*stroke)
    p:SetAlpha(math.max(.55,alpha));QUI.Style.PaintPanel(p);rim(p,true)
    zone:Decor(tab)
    if not Maps.zoneNativeFont then
        Maps.zoneNativeFont=tab:GetFontString();Maps.zoneNativeText=Maps.zoneNativeFont and Maps.zoneNativeFont:GetText()
        Maps.zoneNativeShown=Maps.zoneNativeFont and Maps.zoneNativeFont:IsShown()
        Maps.zoneTextWidth=Maps.zoneNativeFont and math.max(1,Maps.zoneNativeFont:GetStringWidth())
    end
    -- Keep the native FontString attached to its button: old clients can
    -- invalidate its Lua wrapper when SetFontString replaces it. Empty the
    -- button caption instead and retain the width needed by native TabResize.
    tab:SetText("")
    if Maps.zoneNativeFont then
        Maps.zoneNativeFont:SetText("");zone:Width(Maps.zoneNativeFont,Maps.zoneTextWidth)
        zone:Alpha(Maps.zoneNativeFont,0);Maps.zoneNativeFont:Hide()
    end
    local bar=zone:Panel(tab,1);bar:ClearAllPoints()
    bar:SetPoint("BOTTOMLEFT",p,"TOPLEFT",0,2);bar:SetPoint("TOPRIGHT",p,"TOPRIGHT",0,23)
    QUI.Style.PaintPanel(bar);finish(bar,.25,true);rim(bar,true)
    if not Maps.zoneTitle then
        Maps.zoneTitle=tab:CreateFontString(nil,"OVERLAY");zone.owned[Maps.zoneTitle]=true
        Maps.zoneTitle:SetJustifyH("LEFT");Maps.zoneTitle:SetPoint("LEFT",bar,"LEFT",9,0);Maps.zoneTitle:SetSize(140,16)
        local button=CreateFrame("Button",nil,tab);zone.owned[button]=true;Maps.zoneSettings=button
        button:SetSize(18,18);button:SetPoint("RIGHT",bar,"RIGHT",-25,0)
        button:SetScript("OnClick",function(self) ToggleDropDownMenu(1,nil,BattlefieldMinimapTabDropDown,self,0,0) end)
    end
    local zoneName=(GetRealZoneText and GetRealZoneText()) or ""
    if zoneName=="" then zoneName="Карта зоны" end
    Maps.zoneTitle:SetWidth(math.max(40,width-60));Maps.zoneTitle:SetFont(QUI.Style.Font(),math.min(11,config().fontSize),"");Maps.zoneTitle:SetText(zoneName);Maps.zoneTitle:SetTextColor(.87,.88,.94,1);Maps.zoneTitle:Show()
    Maps.zoneSettings:Show();zone:Button(Maps.zoneSettings,"ui-options.tga");zone.panels[Maps.zoneSettings]:Hide()
    local close=_G.BattlefieldMinimapCloseButton
    place(zone,close,18,18,"TOPRIGHT",bar,"TOPRIGHT",-3,-2);zone:Button(close,"ui-close.tga")
    if close then zone.panels[close]:Hide() end
    if close then
        zone:Layer(close,tab:GetFrameStrata(),tab:GetFrameLevel()+2)
        zone:Save(close).alpha=alpha;zone:Alpha(close,tab:GetAlpha())
        if not Maps.tabFadeHook then
            Maps.tabFadeHook=true
            hooksecurefunc(tab,"SetAlpha",function(_,value) if config().battlefield then close:SetAlpha(value) end end)
        end
    end
    if not QUI.Movers.entries["battlefield-map"] then
        QUI.Movers.Register("battlefield-map",tab,function() return {enabled=config().battlefield} end,{label="Карта зоны · Shift-M",position=true,restore=true,
            active=function() return config().battlefield and f:IsVisible() end,related=function() return {f} end})
        QUI.Style.RegisterHoverFade("battlefield-map", {
            hit = { f, tab },
            targets = { f, tab },
            enabled = function() return config().battlefield and config().fadeBattlefield end,
            showInCombat = function() return config().fadeBattlefieldCombat end,
        })
    end
    if not Maps.tabDragHook then
        Maps.tabDragHook=true
        hooksecurefunc(tab,"StopMovingOrSizing",function()
            local entry=QUI.Movers.entries["battlefield-map"]
            if not entry.positionApplied or QUI.Movers.unlocked then return end
            local x,y=tab:GetCenter();local px,py=UIParent:GetCenter()
            if x and px then
                local ratio=tab:GetEffectiveScale()/UIParent:GetEffectiveScale()
                -- A native unlocked drag becomes the latest layout preference,
                -- so a later map update cannot pull the tab back again.
                QUI.db.layout["battlefield-map"]={x=x*ratio-px,y=y*ratio-py}
            end
        end)
    end
    QUI.Movers.Position("battlefield-map",tab)
end
function Maps.RegisterMenu(frame,resolve,field)
    if frame then Maps.extraMenus[frame]={resolve=resolve,field=field} end
end
local function menuConfig()
    local extra=Maps.extraMenus[UIDROPDOWNMENU_OPEN_MENU];local c=extra and extra.resolve() or config()
    return {enabled=Maps.menuActive==true,border=c.border,opacity=.90,fontSize=math.min(12,math.max(10,c.fontSize))}
end
local menus=QUI.NativeSkin.New(menuConfig,function() Maps.Menus() end)
local opacity=QUI.NativeSkin.New(menuConfig,function() Maps.Opacity() end)
Maps.menus,Maps.opacity=menus,opacity
local function menuOwner()
    local owner=UIDROPDOWNMENU_OPEN_MENU
    if not owner then return false end
    local extra=Maps.extraMenus[owner];if extra then return extra.resolve().enabled end
    for _,name in ipairs({"WorldMapTitleDropDown","WorldMapContinentDropDown","WorldMapZoneDropDown","WorldMapLevelDropDown","WorldMapZoneMinimapDropDown","WorldMapShowDropDown"}) do
        if owner==_G[name] then return config().enabled end
    end
    return owner==_G.BattlefieldMinimapTabDropDown and config().battlefield
end
local function resetMenu()
    for o,r in pairs(menus.saved) do capture(o,r) end
    menus:Reset()
end
function Maps.Menus()
    if Maps.paintingMenu or InCombatLockdown() then return end
    local want=menuOwner()
    if not want and not Maps.menuActive then return end
    Maps.paintingMenu=true
    if Maps.menuActive then resetMenu() end
    Maps.menuActive=want
    if Maps.menuActive then
        for level=1,UIDROPDOWNMENU_MAXLEVELS or 2 do
            local name="DropDownList"..level;local list=_G[name]
            if list and list:IsShown() then
                if not Maps.watched[list] then
                    Maps.watched[list]=true
                    list:HookScript("OnShow",function() QUI.Call(Maps.Menus) end)
                    list:HookScript("OnHide",function() QUI.Call(Maps.Menus) end)
                end
                menus:Backdrop(_G[name.."Backdrop"]);menus:Backdrop(_G[name.."MenuBackdrop"])
                local extra=Maps.extraMenus[UIDROPDOWNMENU_OPEN_MENU]
                local field=level==1 and ((Maps.fullLayout and Maps.choices[UIDROPDOWNMENU_OPEN_MENU] and UIDROPDOWNMENU_OPEN_MENU) or (extra and extra.field))
                local fieldWidth=field and field:GetWidth()*field:GetEffectiveScale()/list:GetEffectiveScale()
                local width=fieldWidth or list:GetWidth()
                for i=1,list.numButtons or 0 do
                    local prefix=name.."Button"..i;local b=_G[prefix]
                    if b then
                        local t=b:GetFontString() or _G[prefix.."NormalText"]
                        if t then
                            menus.shared[t]=true;menus:Font(t)
                            local on=b:IsEnabled();menus:Color(t,on and on~=0 and .91 or .50,on and on~=0 and .92 or .51,on and on~=0 and .97 or .59,1)
                            if not fieldWidth then width=math.max(width,t:GetStringWidth()+52) end
                        end
                        menus:Highlight(_G[prefix.."Highlight"])
                        local check=_G[prefix.."Check"];local c=QUI.db.general.accent
                        -- Keep radio/checkbox textures, coordinates and visibility native.
                        menus:Vertex(check,.55+c[1]*.45,.55+c[2]*.45,.55+c[3]*.45,1)
                        local arrow=_G[prefix.."ExpandArrow"]
                        if arrow then menus:Button(arrow,"ui-chevron.tga",-math.pi/2);menus.panels[arrow]:Hide() end
                    end
                end
                capture(list,menus.saved[list]);menus:Size(list,width,list:GetHeight());menus.saved[list].mapSize={width,list:GetHeight()}
                if field then place(menus,list,width,list:GetHeight(),"TOPLEFT",field,"BOTTOMLEFT",0,-3*QUI.Style.Pixel(list)) end
                for i=1,list.numButtons or 0 do
                    local b=_G[name.."Button"..i]
                    if b then menus:Width(b,width-25);menus.saved[b].mapSize={width-25,b:GetHeight()} end
                end
                if list.IsClampedToScreen then menus:Save(list).k=true;list:SetClampedToScreen(true) end
                local p=menus:Panel(list);QUI.Style.PaintPanel(p);rim(p,true);finish(p,.25,true)
            end
        end
    end
    Maps.paintingMenu=false
end
function Maps.Opacity()
    local f=_G.OpacityFrame;local slider=_G.OpacityFrameSlider
    if not f or not slider then return end
    local owner=f.opacityFunc
    local active=(owner and owner==_G.WorldMapFrame_ChangeOpacity and config().enabled) or (owner and owner==_G.BattlefieldMinimap_UpdateOpacity and config().battlefield)
    if not f:IsShown() or not active then opacity:Reset();if Maps.opacityTrack then Maps.opacityTrack:Hide() end;return end
    capture(f,opacity.saved[f]);opacity:Size(f,124,180);opacity.saved[f].mapSize={124,180}
    opacity:Backdrop(f);opacity:Backdrop(slider);readable(opacity,slider)
    local p=opacity:Panel(f);QUI.Style.PaintPanel(p);rim(p,true);finish(p,.3,true)
    local thumb=slider:GetThumbTexture()
    if thumb then opacity:Texture(thumb,QUI.Style.white);opacity:Coords(thumb,0,1,0,1);opacity:Size(thumb,5,16);local c=QUI.db.general.accent;opacity:Vertex(thumb,c[1],c[2],c[3],1) end
    if not Maps.opacityTrack then
        local t=slider:CreateTexture(nil,"BACKGROUND");opacity.owned[t]=true;Maps.opacityTrack=t;t:SetTexture(QUI.Style.white)
        t:SetPoint("TOP",slider,"TOP",0,-6);t:SetPoint("BOTTOM",slider,"BOTTOM",0,6);t:SetWidth(2)
    end
    Maps.opacityTrack:SetVertexColor(.65,.67,.76,.25);Maps.opacityTrack:Show()
end
function Maps.Hook()
    if type(_G.PanelTemplates_TabResize)=="function" and not Maps.hooks.PanelTemplates_TabResize then
        Maps.hooks.PanelTemplates_TabResize=true
        hooksecurefunc("PanelTemplates_TabResize",function(tab) if tab==_G.BattlefieldMinimapTab and config().battlefield then QUI.Call(Maps.Zone) end end)
    end
    if type(_G.UIDropDownMenu_Initialize)=="function" and not Maps.hooks.UIDropDownMenu_Initialize then
        Maps.hooks.UIDropDownMenu_Initialize=true
        hooksecurefunc("UIDropDownMenu_Initialize",function(frame)
            if Maps.fullLayout and Maps.choices[frame] then QUI.Call(Maps.World) end
        end)
    end
    for _,name in ipairs({"ToggleDropDownMenu","UIDropDownMenu_AddButton","UIDropDownMenu_Refresh"}) do
        if type(_G[name])=="function" and not Maps.hooks[name] then Maps.hooks[name]=true;hooksecurefunc(name,function()
            if InCombatLockdown() then return end
            if Maps.fullLayout and Maps.choices[UIDROPDOWNMENU_OPEN_MENU] then QUI.Call(Maps.World) end
            if Maps.menuRunner then
                Maps.menuRunner:SetScript("OnUpdate",function(self) self:SetScript("OnUpdate",nil);QUI.Call(Maps.Menus) end)
            else QUI.Call(Maps.Menus) end
        end) end
    end
    if _G.OpacityFrame and not Maps.watched[OpacityFrame] then
        Maps.watched[OpacityFrame]=true
        OpacityFrame:HookScript("OnShow",function() QUI.Call(Maps.Opacity) end)
        OpacityFrame:HookScript("OnHide",function() QUI.Call(Maps.Opacity) end)
    end
    for _,name in ipairs({"WorldMapTitleDropDown_ToggleOpacity","BattlefieldMinimapTabDropDown_ShowOpacity"}) do
        if type(_G[name])=="function" and not Maps.hooks[name] then Maps.hooks[name]=true;hooksecurefunc(name,function() QUI.Call(Maps.Opacity) end) end
    end
    for _,name in ipairs({"WorldMap_ToggleSizeUp","WorldMap_ToggleSizeDown","WorldMapFrame_SetFullMapView","WorldMapFrame_SetQuestMapView",
        "WorldMapFrame_SetMiniMode","WorldMapFrame_SetOpacity","WorldMapFrame_ResetFrameLevels","WorldMapFrame_UpdateQuests","WorldMapFrame_UpdateMap",
        "WorldMapFrame_SelectQuestFrame","WorldMapFrame_SetMapName"}) do
        if type(_G[name])=="function" and not Maps.hooks[name] then Maps.hooks[name]=true;hooksecurefunc(name,function() QUI.Call(Maps.World) end) end
    end
    for _,name in ipairs({"BattlefieldMinimap_UpdateOpacity","BattlefieldMinimap_Update"}) do
        if type(_G[name])=="function" and not Maps.hooks[name] then Maps.hooks[name]=true;hooksecurefunc(name,function() QUI.Call(Maps.Zone) end) end
    end
end
function Maps.Refresh() Maps.Hook();Maps.World();Maps.Zone();Maps.Menus();Maps.Opacity() end
function Maps.Request() if Maps.runner then Maps.runner:SetScript("OnUpdate",function(self) self:SetScript("OnUpdate",nil);QUI.Call(Maps.Refresh) end) end end
function Maps.Build()
    Maps.runner=CreateFrame("Frame");Maps.menuRunner=CreateFrame("Frame");Maps.Hook()
    QUI.On("ADDON_LOADED",function(_,name) if name=="Blizzard_BattlefieldMinimap" then QUI.Call(Maps.Refresh) end end)
end
QUI.RegisterModule("Maps",Maps)
