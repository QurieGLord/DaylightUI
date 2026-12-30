local _,QUI=...
local Bars={groups={},buttons={},art={},saved={},grid={},visuals={},icons={},aux={}}
QUI.ActionBars=Bars
local specs={
    {key="main",label="Основная панель",container="MainMenuBarArtFrame",prefix="ActionButton",count=12,columns=12,point="BOTTOM",x=0,y=18},
    {key="bottomleft",label="Панель снизу 1",container="MultiBarBottomLeft",prefix="MultiBarBottomLeftButton",count=12,columns=12,point="BOTTOM",x=0,y=66},
    {key="bottomright",label="Панель снизу 2",container="MultiBarBottomRight",prefix="MultiBarBottomRightButton",count=12,columns=12,point="BOTTOM",x=0,y=114},
    {key="right",label="Правая панель",container="MultiBarRight",prefix="MultiBarRightButton",count=12,columns=1,point="RIGHT",x=-18,y=0},
    {key="left",label="Правая панель 2",container="MultiBarLeft",prefix="MultiBarLeftButton",count=12,columns=1,point="RIGHT",x=-66,y=0},
    {key="petbar",label="Панель питомца",container="PetActionBarFrame",prefix="PetActionButton",count=10,columns=10,point="BOTTOM",x=0,y=162,small=true},
    {key="stances",label="Стойки и формы",container="StanceBarFrame",prefix="StanceButton",count=10,columns=10,point="BOTTOM",x=0,y=204,small=true},
    {key="possess",label="Контроль существа",container="PossessBarFrame",prefix="PossessButton",count=2,columns=2,point="BOTTOM",x=-260,y=162,small=true},
}
local function points(object)
    local result={};for i=1,object:GetNumPoints() do result[i]={object:GetPoint(i)} end;return result
end
local function save(object)
    if not object or Bars.saved[object] then return end
    local state={points=points(object),width=object:GetWidth(),height=object:GetHeight(),alpha=object:GetAlpha(),mouse=object.IsMouseEnabled and object:IsMouseEnabled(),statehidden=object.GetAttribute and object:GetAttribute("statehidden"),level=object.GetFrameLevel and object:GetFrameLevel()}
    if object.GetFont then state.font={object:GetFont()} end
    if object.GetVertexColor then state.vertex={object:GetVertexColor()} end
    if object.GetTexture then state.texture=object:GetTexture();state.coords={object:GetTexCoord()} end
    Bars.saved[object]=state
end
local function restore(object)
    local state=Bars.saved[object];if not state then return end
    object:ClearAllPoints();for _,point in ipairs(state.points) do object:SetPoint(unpack(point)) end
    object:SetSize(state.width,state.height);object:SetAlpha(state.alpha)
    if state.level then object:SetFrameLevel(state.level) end
    if state.font then object:SetFont(unpack(state.font)) end
    if state.vertex then object:SetVertexColor(unpack(state.vertex)) end
    if state.coords then object:SetTexture(state.texture);object:SetTexCoord(unpack(state.coords)) end
end
local function hideArt(object,enabled)
    if not object then return end
    if Bars.art[object]==nil then Bars.art[object]=object:GetAlpha() end
    object:SetAlpha(enabled and 0 or Bars.art[object])
end
local function checked(button) return button.GetCheckedTexture and button:GetCheckedTexture() end
local function disabled(button) return button.GetDisabledTexture and button:GetDisabledTexture() end
local function inset(object,button,n)
    if not object then return end
    object:ClearAllPoints();object:SetPoint("TOPLEFT",button,"TOPLEFT",n,-n)
    object:SetPoint("BOTTOMRIGHT",button,"BOTTOMRIGHT",-n,n)
end
local function surface(owner)
    local host=CreateFrame("Frame",nil,owner);host:EnableMouse(false);host:SetAllPoints(owner)
    local art={host=host,edges={}}
    art.well=host:CreateTexture(nil,"BACKGROUND");art.well:SetTexture(QUI.media.."action-well.tga");art.well:SetAllPoints(owner)
    for i=1,8 do art.edges[i]=host:CreateTexture(nil,"ARTWORK") end
    art.shade=host:CreateTexture(nil,"OVERLAY");art.shade:SetTexture(QUI.media.."action-inner-shadow.tga");art.shade:SetAlpha(.38)
    return art
end
local function layoutSurface(art,owner,stroke)
    local w,h=owner:GetWidth(),owner:GetHeight()
    local border=math.max(1,math.min(6,math.floor((stroke or QUI.db.actionbars.border)+.5)))
    art.host:SetFrameLevel(owner:GetFrameLevel()+1)
    if art.labelHost then art.labelHost:SetFrameLevel(owner:GetFrameLevel()+5) end
    if art.w==w and art.h==h and art.border==border then return end
    art.w,art.h,art.border=w,h,border
    local c=math.min(8,w/2,h/2)
    local pieces={{0,0,c,c,0,.25,0,.25},{w-c,0,c,c,.75,1,0,.25},
        {0,h-c,c,c,0,.25,.75,1},{w-c,h-c,c,c,.75,1,.75,1},
        {c,0,w-2*c,c,.25,.75,0,.25},{c,h-c,w-2*c,c,.25,.75,.75,1},
        {0,c,c,h-2*c,0,.25,.25,.75},{w-c,c,c,h-2*c,.75,1,.25,.75}}
    for i,part in ipairs(pieces) do
        local texture=art.edges[i]
        texture:SetTexture(QUI.media.."action-edge-"..border..".tga")
        texture:ClearAllPoints();texture:SetPoint("TOPLEFT",owner,"TOPLEFT",part[1],-part[2])
        texture:SetSize(math.max(.01,part[3]),math.max(.01,part[4]));texture:SetTexCoord(part[5],part[6],part[7],part[8])
    end
    inset(art.shade,owner,border+1)
end
local function showSurface(art,visible,empty,cfg)
    cfg=cfg or QUI.db.actionbars
    for _,texture in ipairs(art.edges) do if visible and cfg.showBorders then texture:Show() else texture:Hide() end end
    if visible and empty and cfg.showBackground then art.well:Show() else art.well:Hide() end
    if visible and cfg.showBackground then art.shade:Show() else art.shade:Hide() end
end
Bars.CreateSurface=surface;Bars.LayoutSurface=layoutSurface;Bars.ShowSurface=showSurface
function Bars.Skin(button)
    if not button or not Bars.buttons[button] then return end
    local cfg=QUI.db.actionbars
    local name=button:GetName()
    local icon=Bars.icons[button] or _G[name.."Icon"]
    if not cfg.enabled then return end
    button.quiEnabled=false;QUI.Style.HideRound(button)
    local art=Bars.visuals[button]
    if not art and not InCombatLockdown() then art=surface(button);Bars.visuals[button]=art end
    if art and not InCombatLockdown() then QUI.Style.LiftContent(button);layoutSurface(art,button) end
    local filled=not button.action or HasAction(button.action)
    if art then showSurface(art,filled or cfg.showEmpty or Bars.grid[button],not filled) end
    -- Keep native secure parents, page/form routing, range colors and clicks.
    if icon then inset(icon,button,cfg.border+1);icon:SetTexCoord(.07,.93,.07,.93) end
    local normal=button:GetNormalTexture();if normal then normal:SetAlpha(0) end
    local gray=disabled(button);if gray then gray:SetAlpha(0) end
    local equipped=_G[name.."Border"];if equipped then equipped:SetAlpha(0) end
    local fbg=_G[name.."FloatingBG"];if fbg then fbg:SetAlpha(0) end
    for _,suffix in ipairs({"FlyoutBorder","FlyoutBorderShadow"}) do local fb=_G[name..suffix];if fb then fb:SetAlpha(0) end end
    local flash=_G[name.."Flash"]
    if flash then flash:SetTexture(QUI.media.."action-hover.tga");flash:SetVertexColor(1,.18,.15);flash:SetAlpha(.8);inset(flash,button,2) end
    local countText=_G[name.."Count"]
    if countText then countText:SetFont(QUI.Style.Font("number"),11,"OUTLINE") end
    local nameText=_G[name.."Name"]
    if nameText then nameText:SetFont(QUI.Style.font,10,"OUTLINE") end
    local hotkey=_G[name.."HotKey"]
    if hotkey then hotkey:SetFont(QUI.Style.font,10,"") end
    if hotkey and art then
        if not art.key and not InCombatLockdown() then
            art.labelHost=CreateFrame("Frame",nil,button);art.labelHost:EnableMouse(false);art.labelHost:SetAllPoints(button)
            art.labelHost:SetFrameLevel(button:GetFrameLevel()+5)
            art.key=art.labelHost:CreateFontString(nil,"OVERLAY")
            art.key:SetJustifyH("RIGHT");art.key:SetPoint("TOPRIGHT",button,"TOPRIGHT",-2,-2)
        end
        if art.key then
            local text=hotkey:GetText() or ""
            local isDot=text==(RANGE_INDICATOR or "●")
            if isDot then text="" end
            local kr,kg,kb
            if hotkey.GetTextColor then kr,kg,kb=hotkey:GetTextColor()
            elseif hotkey.GetVertexColor then kr,kg,kb=hotkey:GetVertexColor() end
            if not kr or (kr>0.55 and kg>0.55 and kb>0.55) then kr,kg,kb=1,1,0.97 end
            art.key:SetFont(QUI.Style.Font(),10,"OUTLINE")
            art.key:SetShadowColor(0,0,0,1);art.key:SetShadowOffset(1,-1);art.key:SetTextColor(kr,kg,kb,1)
            art.key:SetWidth(math.max(12,button:GetWidth()-4));art.key:SetText(text)
            art.key:SetAlpha(cfg.showBindings and (filled or cfg.showEmpty or Bars.grid[button]) and 1 or 0)
            art.key:Show()
        end
        hotkey:SetAlpha(0)
    end
    local c=QUI.db.general.accent
    for _,info in ipairs({{button:GetPushedTexture(),"press",1,1,1,1},
        {button:GetHighlightTexture(),"hover",1,1,1,.7},
        {checked(button),"checked",c[1],c[2],c[3],.65}}) do
        local texture=info[1]
        if texture then
            texture:SetTexture(QUI.media.."action-"..info[2]..".tga");texture:SetTexCoord(0,1,0,1)
            texture:SetVertexColor(info[3],info[4],info[5]);texture:SetAlpha(info[6]);inset(texture,button,1)
        end
    end
    if not InCombatLockdown() then inset(_G[name.."Cooldown"],button,cfg.border+1) end
    if button.quiHoverKey and QUI.Style and QUI.Style.hoverFadeEntries then
        local entry = QUI.Style.hoverFadeEntries[button.quiHoverKey]
        if entry and entry.wasEnabled and not button.quiHoverSkip then
            button:SetAlpha(entry.alpha or 0)
        end
    end
end
local function capture(button)
    if Bars.buttons[button] then return end
    Bars.buttons[button]=true;save(button);save(Bars.icons[button]);save(disabled(button))
    local name=button:GetName()
    for _,suffix in ipairs({"Icon","Border","FloatingBG","Flash","Count","Name","HotKey","Cooldown"}) do save(_G[name..suffix]) end
    for _,texture in pairs({button:GetNormalTexture(),button:GetPushedTexture(),button:GetHighlightTexture(),checked(button)}) do save(texture) end
end
local function backing(container,root)
    local panel=CreateFrame("Frame",nil,container)
    panel:SetFrameLevel(math.max(4,container:GetFrameLevel()+1))
    panel:SetPoint("TOPLEFT",root,"TOPLEFT");panel:SetPoint("BOTTOMRIGHT",root,"BOTTOMRIGHT")
    panel:EnableMouse(false)
    return panel
end
local function discover(group)
    local spec,root=group.spec,group.root
    for i=#group.slots+1,spec.count do
        local button=_G[spec.prefix..i]
        if not button then break end
        button.quiHoverKey = "bar_" .. spec.key
        capture(button)
        local placeholder=CreateFrame("Frame",nil,root);placeholder:EnableMouse(false);placeholder:SetFrameLevel(4)
        local slot={button=button,buttons={button},placeholder=placeholder,art=surface(placeholder)}
        group.slots[#group.slots+1]=slot
        if spec.key=="main" and _G["BonusActionButton"..i] then
            local bonus=_G["BonusActionButton"..i];bonus.quiHoverKey="bar_"..spec.key;capture(bonus);slot.buttons[#slot.buttons+1]=bonus
        end
    end
end
function Bars.Sync()
    if not QUI.db then return end
    local cfg=QUI.db.actionbars
    for _,group in ipairs(Bars.groups) do
        for _,slot in ipairs(group.slots) do
            local active=slot.button
            local bonus=cfg.enabled and group.spec.key=="main" and BonusActionBarFrame and BonusActionBarFrame:IsVisible()
            if bonus and slot.buttons[2] then active=slot.buttons[2] end
            if group.spec.key=="main" and cfg.enabled then
                local hiddenSlot = (not slot.included) or bonus
                slot.button.quiHoverSkip = hiddenSlot
                local mainFade = cfg.fadeOnHover or (cfg.bars and cfg.bars.main and cfg.bars.main.fadeOnHover)
                if hiddenSlot then
                    if slot.button:GetAlpha()~=0 then slot.button:SetAlpha(0) end
                elseif not mainFade then
                    local alpha=Bars.saved[slot.button].alpha
                    if slot.button:GetAlpha()~=alpha then slot.button:SetAlpha(alpha) end
                end
            end
            local visible=cfg.enabled and slot.included and cfg.showEmpty and group.container:IsVisible() and not active:IsShown()
            slot.placeholder.quiSlotVisible=visible
            showSurface(slot.art,visible,true)
        end
    end
end
local function pager(button,root,up)
    if not button then return end
    save(button)
    local cfg=QUI.db.actionbars
    if not button.quiPagerIcon then
        button.quiPagerIcon=button:CreateTexture(nil,"OVERLAY");button.quiPagerIcon.quiOwned=true
        button.quiPagerIcon:SetSize(10,7);button.quiPagerIcon:SetPoint("CENTER",button,"CENTER")
        button.quiPagerIcon:SetTexture(QUI.media.."ui-chevron.tga")
        if up then button.quiPagerIcon:SetRotation(math.pi) end
        Bars.saved[button].insets={button:GetHitRectInsets()}
    end
    for _,region in ipairs({button:GetRegions()}) do
        if region:GetObjectType()=="Texture" and not region.quiOwned then hideArt(region,cfg.enabled) end
    end
    button.quiEnabled=cfg.enabled and cfg.showPaging
    if cfg.enabled then
        local ps=math.min(18,math.max(13,math.floor((root:GetHeight()-6)/2)))
        button:SetAlpha(cfg.showPaging and Bars.saved[button].alpha or 0)
        button:EnableMouse(cfg.showPaging and Bars.saved[button].mouse)
        button:SetSize(ps,ps);button:SetHitRectInsets(0,0,0,0)
        button:ClearAllPoints();button:SetPoint(up and "TOPLEFT" or "BOTTOMLEFT",root,up and "TOPRIGHT" or "BOTTOMRIGHT",5,up and -1 or 1)
        button:SetFrameLevel(math.max(8,button:GetParent():GetFrameLevel()+8))
        if cfg.showPaging then QUI.Style.Shell(button,1,4);button.quiPagerIcon:Show()
        else QUI.Style.HideRound(button);button.quiPagerIcon:Hide() end
    else
        QUI.Style.HideRound(button);button.quiPagerIcon:Hide();restore(button)
        button:SetHitRectInsets(unpack(Bars.saved[button].insets));button:EnableMouse(Bars.saved[button].mouse)
    end
end
function Bars.Progress(root)
    local cfg=QUI.db.actionbars
    for i=0,3 do
        for _,prefix in ipairs({"MainMenuXPBarTexture","MainMenuMaxLevelBar","ReputationWatchBarTexture","ReputationXPBarTexture"}) do
            hideArt(_G[prefix..i],cfg.enabled)
        end
    end
    for i=1,19 do hideArt(_G["MainMenuXPBarDiv"..i],cfg.enabled) end
    for _,name in ipairs({"MainMenuXPBarTextureLeftCap","MainMenuXPBarTextureRightCap","MainMenuXPBarTextureMid",
        "ReputationWatchStatusBarBackground","MainMenuBarMaxLevelBar"}) do
        local o=_G[name]
        if o then
            hideArt(o,cfg.enabled)
            if o.EnableMouse then o:EnableMouse(not cfg.enabled) end
        end
    end
    local xpShown=MainMenuExpBar and MainMenuExpBar:IsShown()
    for _,info in ipairs({{MainMenuExpBar,-7},{ReputationWatchBar,xpShown and -13 or -7}}) do
        local frame=info[1]
        if frame then
            save(frame)
            if cfg.enabled then
                frame:ClearAllPoints();frame:SetPoint("BOTTOMLEFT",root,"BOTTOMLEFT",6,info[2])
                frame:SetSize(root:GetWidth()-12,4)
            else restore(frame) end
        end
    end
    if ReputationWatchStatusBar then
        save(ReputationWatchStatusBar)
        if cfg.enabled then ReputationWatchStatusBar:ClearAllPoints();ReputationWatchStatusBar:SetAllPoints(ReputationWatchBar)
        else restore(ReputationWatchStatusBar) end
    end
    for _,bar in pairs({MainMenuExpBar,ReputationWatchStatusBar}) do
        local texture=bar:GetStatusBarTexture();save(texture)
        if cfg.enabled then bar:SetStatusBarTexture(QUI.Style.white) else restore(texture) end
    end
    for _,info in ipairs({{MainMenuBarExpText,MainMenuExpBar},{ReputationWatchStatusBarText,ReputationWatchStatusBar}}) do
        local text,bar=info[1],info[2]
        if text and bar then
            save(text)
            if cfg.enabled then text:SetFont(QUI.Style.font,10,"");text:ClearAllPoints();text:SetPoint("CENTER",bar,"CENTER",0,1)
            else restore(text) end
        end
    end
    if ExhaustionLevelFillBar then
        save(ExhaustionLevelFillBar)
        if cfg.enabled then ExhaustionLevelFillBar:SetHeight(4) else restore(ExhaustionLevelFillBar) end
    end
    hideArt(ExhaustionTick,cfg.enabled)
end
function Bars.Refresh()
    local cfg=QUI.db.actionbars
    local stackBottom=18
    local rightWidth=cfg.size+12
    for _,group in ipairs(Bars.groups) do
        discover(group)
        local spec,root=group.spec,group.root
        local size=spec.small and math.floor(cfg.size*.82+.5) or cfg.size
        local layout=cfg.bars[spec.key]
        local count=math.min(#group.slots,layout.count)
        local columns=math.min(count,layout.columns)
        if columns>0 then
            local rows=math.ceil(count/columns)
            root:SetSize(columns*size+(columns-1)*cfg.spacing+4,rows*size+(rows-1)*cfg.spacing+4)
            local x,y=spec.x,spec.y
            if spec.key=="right" then rightWidth=root:GetWidth()
            elseif spec.key=="left" then x=-18-rightWidth-4
            elseif spec.key~="possess" then
                y=stackBottom;stackBottom=stackBottom+root:GetHeight()+4
            end
            root:ClearAllPoints();root:SetPoint(spec.point,UIParent,spec.point,x,y)
            QUI.Movers.Position("bar_"..spec.key,root)
        end
        for _,panel in ipairs(group.panels) do
            panel.quiEnabled=cfg.enabled
            if cfg.enabled then panel:Show() else panel:Hide() end
        end
        for i,slot in ipairs(group.slots) do
            local x=2+((i-1)%columns)*(size+cfg.spacing)
            local y=-2-math.floor((i-1)/columns)*(size+cfg.spacing)
            slot.placeholder:SetSize(size,size);slot.placeholder:ClearAllPoints();slot.placeholder:SetPoint("TOPLEFT",root,"TOPLEFT",x,y)
            layoutSurface(slot.art,slot.placeholder)
            slot.included=i<=count
            for _,button in ipairs(slot.buttons) do
                if cfg.enabled then
                    local state=Bars.saved[button]
                    button.quiHoverSkip = (i > count)
                    button:SetAlpha(i>count and 0 or state.alpha)
                    button:EnableMouse(i<=count and state.mouse)
                    if i>count then button:Hide() elseif button.action and HasAction(button.action) then button:Show() end
                    button:SetFrameLevel(math.max(8,button:GetParent():GetFrameLevel()+8))
                    button:SetSize(size,size);button:ClearAllPoints();button:SetPoint("TOPLEFT",root,"TOPLEFT",x,y)
                    Bars.Skin(button)
                else
                    button.quiEnabled=false;QUI.Style.HideRound(button);if Bars.visuals[button] then showSurface(Bars.visuals[button],false,false);if Bars.visuals[button].key then Bars.visuals[button].key:Hide() end end;restore(button)
                    button:EnableMouse(Bars.saved[button].mouse)
                    if button.action and HasAction(button.action) then button:Show() end
                    local name=button:GetName()
                    for _,suffix in ipairs({"Icon","Border","FloatingBG","Flash","Count","Name","HotKey","Cooldown"}) do restore(_G[name..suffix]) end
                    for _,texture in pairs({button:GetNormalTexture(),button:GetPushedTexture(),button:GetHighlightTexture(),checked(button)}) do restore(texture) end
                end
            end
        end
    end
    local main=Bars.groups[1]
    if main and main.spec.key=="main" then
        pager(ActionBarUpButton,main.root,true);pager(ActionBarDownButton,main.root,false)
        Bars.Progress(main.root)
    end
    if main and main.pageHost then
        if cfg.enabled and cfg.showPaging then main.pageHost:Show();Bars.Page() else main.pageHost:Hide() end
    end
    hideArt(MainMenuBarPageNumber,cfg.enabled)
    for i=0,3 do hideArt(_G["MainMenuBarTexture"..i],cfg.enabled) end
    for _,name in ipairs({"MainMenuBarLeftEndCap","MainMenuBarRightEndCap","MainMenuBarPerformanceBarFrame","BonusActionBarTexture0","BonusActionBarTexture1",
        "SlidingActionBarTexture0","SlidingActionBarTexture1","ShapeshiftBarLeft","ShapeshiftBarMiddle","ShapeshiftBarRight",
        "StanceBarLeft","StanceBarMiddle","StanceBarRight","PossessBackground1","PossessBackground2"}) do hideArt(_G[name],cfg.enabled) end
    Bars.RefreshAux()
    Bars.Sync()
end
function Bars.Page()
    local main=Bars.groups[1]
    local page=(MainMenuBarArtFrame and MainMenuBarArtFrame.GetAttribute and MainMenuBarArtFrame:GetAttribute("actionpage")) or GetActionBarPage()
    if main and main.pageText then main.pageText:SetText(page) end
end
QUI.On("ACTIONBAR_PAGE_CHANGED",Bars.Page)
QUI.On("UPDATE_BONUS_ACTIONBAR",Bars.Page)
QUI.On("UPDATE_OVERRIDE_ACTIONBAR",Bars.Page)
local microSpecs={
    {"CharacterMicroButton","INV_Chest_Cloth_17"},{"SpellbookMicroButton","INV_Misc_Book_09"},
    {"TalentMicroButton","Ability_Marksmanship"},{"AchievementMicroButton","Achievement_General"},
    {"QuestLogMicroButton","INV_Misc_Note_01"},{"GuildMicroButton","INV_Misc_GroupNeedMore"},
    {"PVPMicroButton","INV_Sword_04"},{"LFDMicroButton","INV_Misc_Eye_01"},
    {"CompanionsMicroButton","Ability_Mount_RidingHorse"},{"EJMicroButton","INV_Misc_Book_11"},
    {"StoreMicroButton","INV_Misc_Coin_02"},
    {"MainMenuMicroButton","Trade_Engineering"},{"HelpMicroButton","INV_Misc_QuestionMark"},
}
function Bars.RequestAux()
    Bars.auxRunner:SetScript("OnUpdate",function(self)
        self:SetScript("OnUpdate",nil)
        QUI.AfterCombat("aux-controls",function() Bars.RefreshAux();QUI.Movers.Refresh() end)
    end)
end
function Bars.BuildAux()
    Bars.auxRunner=CreateFrame("Frame")
    for _,spec in ipairs({{key="micro",label="Микроменю",items=microSpecs},
        {key="bags",label="Кнопки сумок",items={{"MainMenuBarBackpackButton"},{"CharacterBag0Slot"},
        {"CharacterBag1Slot"},{"CharacterBag2Slot"},{"CharacterBag3Slot"}}}}) do
        local root=CreateFrame("Frame",nil,UIParent);root:EnableMouse(false)
        local group={key=spec.key,root=root,buttons={}};Bars.aux[#Bars.aux+1]=group
        for _,item in ipairs(spec.items) do
            local button=_G[item[1]]
            if button then
                local info={button=button}
                if item[2] then
                    info.icon=button:CreateTexture(nil,"ARTWORK");info.icon:SetTexture("Interface\\Icons\\"..item[2]);info.owned=true
                else info.icon=_G[item[1].."IconTexture"] end
                Bars.icons[button]=info.icon;button.quiHoverKey="buttons_"..spec.key;capture(button)
                Bars.saved[button].insets={button:GetHitRectInsets()}
                group.buttons[#group.buttons+1]=info
            end
        end
        QUI.Movers.Register("buttons_"..spec.key,root,function() return QUI.db.actionbars end,{label=spec.label,position=true,
            active=function() return #group.buttons>0 and MainMenuBarArtFrame and MainMenuBarArtFrame:IsVisible() end})
        local auxKey = spec.key
        QUI.Style.RegisterHoverFade("buttons_" .. auxKey, {
            hit = { root },
            targets = function()
                local list = {}
                for _, info in ipairs(group.buttons) do list[#list + 1] = info.button end
                return list
            end,
            enabled = function()
                local c = QUI.db and QUI.db.actionbars
                if not (c and c.enabled) then return false end
                return c.fadeOnHover or (auxKey == "micro" and c.fadeMicro) or (auxKey == "bags" and c.fadeBags)
            end,
            showInCombat = function()
                local c = QUI.db and QUI.db.actionbars
                if not c then return false end
                return (c.fadeOnHover and c.fadeInCombat)
                    or (auxKey == "micro" and c.fadeMicro and c.fadeMicroCombat)
                    or (auxKey == "bags" and c.fadeBags and c.fadeBagsCombat)
            end,
        })
    end
end
function Bars.RefreshAux()
    local cfg=QUI.db.actionbars
    local mainRoot=Bars.groups[1] and Bars.groups[1].root
    local left=mainRoot and math.floor(mainRoot:GetWidth()/2)+36 or 260
    for _,group in ipairs(Bars.aux) do
        local size=math.floor(cfg.size*.76+.5)
        local visible=0
        for _,info in ipairs(group.buttons) do if info.button:IsShown() then visible=visible+1 end end
        group.root:SetSize(math.max(size,visible*size+math.max(0,visible-1)*cfg.spacing)+4,size+4)
        group.root:ClearAllPoints();group.root:SetPoint("BOTTOMLEFT",UIParent,"BOTTOM",left,14)
        QUI.Movers.Position("buttons_"..group.key,group.root)
        left=left+group.root:GetWidth()+8
        local column=0
        for _,info in ipairs(group.buttons) do
            local button=info.button
            if cfg.enabled then
                if info.owned then
                    info.icon:Show()
                    -- Hide all Blizzard micro-button stock textures & overlays (Guild tabard, portraits, tall 28x58 frames, flash)
                    for _,region in ipairs({button:GetRegions()}) do
                        if region:GetObjectType()=="Texture" and region~=info.icon then hideArt(region,true) end
                    end
                    for _,child in ipairs({button:GetChildren()}) do
                        local cname=child:GetName() or ""
                        if cname:find("Tabard") or cname:find("Flash") or cname:find("Download") then hideArt(child,true) end
                    end
                end
                button:SetSize(size,size);button:SetHitRectInsets(0,0,0,0)
                button:SetFrameLevel(button:GetParent():GetFrameLevel()+8)
                button:ClearAllPoints();button:SetPoint("TOPLEFT",group.root,"TOPLEFT",2+column*(size+cfg.spacing),-2)
                if button:IsShown() then column=column+1 end
                Bars.Skin(button)
            else
                if info.owned then
                    for _,region in ipairs({button:GetRegions()}) do
                        if region:GetObjectType()=="Texture" and region~=info.icon then hideArt(region,false) end
                    end
                    for _,child in ipairs({button:GetChildren()}) do
                        local cname=child:GetName() or ""
                        if cname:find("Tabard") or cname:find("Flash") or cname:find("Download") then hideArt(child,false) end
                    end
                end
                if Bars.visuals[button] then showSurface(Bars.visuals[button],false,false) end
                restore(button);restore(info.icon);restore(disabled(button))
                for _,texture in pairs({button:GetNormalTexture(),button:GetPushedTexture(),button:GetHighlightTexture(),checked(button)}) do restore(texture) end
                for _,suffix in ipairs({"IconTexture","Border","Count"}) do restore(_G[button:GetName()..suffix]) end
                button:SetHitRectInsets(unpack(Bars.saved[button].insets))
                if info.owned then info.icon:Hide() end
            end
        end
    end
    for _,name in ipairs({"MicroButtonPortrait","PVPMicroButtonTexture","MainMenuBarPerformanceBar","MainMenuBarDownload","GuildMicroButtonTabard","GuildMicroButtonTabardBackground","GuildMicroButtonTabardEmblem","GuildMicroButtonTabardBorder"}) do
        hideArt(_G[name],cfg.enabled)
    end
    if _G.ExtraActionButton1 then
        capture(_G.ExtraActionButton1)
        if cfg.enabled then Bars.Skin(_G.ExtraActionButton1) end
    end
end
function Bars.Build()
    for _,spec in ipairs(specs) do
        local container=_G[spec.container]
        if container then
            local root=CreateFrame("Frame",nil,UIParent);root:EnableMouse(false)
            local group={spec=spec,root=root,container=container,slots={},panels={}}
            Bars.groups[#Bars.groups+1]=group
            group.panels[1]=backing(container,root)
            -- The bonus background also intercepts clicks over empty bonus slots,
            -- preventing the underlying main bar from receiving them.
            if spec.key=="main" and BonusActionBarFrame then
                local panel=backing(BonusActionBarFrame,root);panel:EnableMouse(true)
                group.panels[#group.panels+1]=panel
            end
            discover(group)
            if spec.key=="main" then
                local host=CreateFrame("Frame",nil,container);host:SetSize(20,20)
                host:SetPoint("LEFT",root,"RIGHT",28,0);host:SetFrameLevel(math.max(8,container:GetFrameLevel()+8))
                group.pageHost=host;group.pageText=QUI.Style.Text(host,10,"CENTER")
                QUI.Style.SetTextSize(group.pageText,10,"number");group.pageText:SetPoint("CENTER",host,"CENTER")
            end
            QUI.Movers.Register("bar_"..spec.key,root,function() return QUI.db.actionbars end,{label=spec.label,position=true,
                active=function() return container:IsVisible() end,
                related=function()
                    local result={}
                    if spec.key=="main" then
                        for _,frame in pairs({ActionBarUpButton,ActionBarDownButton,MainMenuExpBar,ReputationWatchBar,MainMenuBarOverlayFrame,group.pageHost}) do result[#result+1]=frame end
                    end
                    for _,slot in ipairs(group.slots) do for _,button in ipairs(slot.buttons) do result[#result+1]=button end end
                    for _,panel in ipairs(group.panels) do result[#result+1]=panel end
                    return result
                end})
            local barKey = spec.key
            QUI.Style.RegisterHoverFade("bar_" .. barKey, {
                hit = function()
                    local list = { root }
                    if barKey == "main" then
                        for _, frame in pairs({ActionBarUpButton, ActionBarDownButton, MainMenuExpBar, ReputationWatchBar, group.pageHost}) do
                            list[#list + 1] = frame
                        end
                    end
                    return list
                end,
                targets = function()
                    local list = { root }
                    for _, slot in ipairs(group.slots) do
                        for _, button in ipairs(slot.buttons) do list[#list + 1] = button end
                    end
                    for _, panel in ipairs(group.panels) do list[#list + 1] = panel end
                    if barKey == "main" then
                        for _, frame in pairs({ActionBarUpButton, ActionBarDownButton, MainMenuExpBar, ReputationWatchBar, group.pageHost}) do
                            list[#list + 1] = frame
                        end
                    end
                    return list
                end,
                keep = function() return GetCursorInfo and GetCursorInfo() ~= nil end,
                enabled = function()
                    local c = QUI.db and QUI.db.actionbars
                    if not (c and c.enabled) then return false end
                    local bc = c.bars and c.bars[barKey]
                    return c.fadeOnHover or (bc and bc.fadeOnHover)
                end,
                showInCombat = function()
                    local c = QUI.db and QUI.db.actionbars
                    if not c then return false end
                    local bc = c.bars and c.bars[barKey]
                    return (c.fadeOnHover and c.fadeInCombat) or (bc and bc.fadeOnHover and bc.fadeInCombat)
                end,
            })
            container:HookScript("OnShow",function()
                QUI.Call(Bars.Sync)
            end)
            container:HookScript("OnHide",function() QUI.Call(Bars.Sync) end)
        end
    end
    Bars.BuildAux()
    for _,name in ipairs({"UpdateMicroButtons","MoveMicroButtons","UpdateMicroButtonsParent","CharacterMicroButton_SetNormal","CharacterMicroButton_SetPushed","PVPMicroButton_SetNormal","PVPMicroButton_SetPushed","MainMenuMicroButton_SetNormal","MainMenuMicroButton_SetPushed","GuildMicroButton_UpdateTabard","MicroButtonPulse"}) do
        if type(_G[name])=="function" then
            hooksecurefunc(name,Bars.RequestAux)
        end
    end
    if type(ReputationWatchBar_Update)=="function" then
        hooksecurefunc("ReputationWatchBar_Update",function()
            QUI.AfterCombat("bar-progress",function() if Bars.groups[1] then Bars.Progress(Bars.groups[1].root) end end)
        end)
    end
    for _,name in ipairs({"PetActionBar_Update","StanceBar_Update","StanceBar_UpdateState","ShapeshiftBar_Update","PossessBar_Update"}) do
        if type(_G[name])=="function" then
            hooksecurefunc(name,function()
                QUI.AfterCombat("bar-discover",function() Bars.Refresh();QUI.Movers.Refresh() end)
            end)
        end
    end
    hooksecurefunc("ActionButton_Update",function(button) QUI.Call(Bars.Skin,button) end)
    hooksecurefunc("ActionButton_UpdateHotkeys",function(button) QUI.Call(Bars.Skin,button) end)
    hooksecurefunc("ActionButton_ShowGrid",function(button) Bars.grid[button]=true;QUI.Call(Bars.Skin,button);QUI.Call(Bars.Sync) end)
    hooksecurefunc("ActionButton_HideGrid",function(button) Bars.grid[button]=nil;QUI.Call(Bars.Skin,button);QUI.Call(Bars.Sync) end)
end
QUI.RegisterModule("ActionBars",Bars)
