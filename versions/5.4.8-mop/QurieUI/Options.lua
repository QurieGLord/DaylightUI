local _, QUI = ...
local Options = {section = "general", unit = "player", bar="main", castUnit="player", refreshing = false}
QUI.Options = Options
local labels = {general = "Общие", unitframes = "Юнит-фреймы", chat = "Чат", tooltip = "Подсказки", buffs="Баффы",minimap="Миникарта",actionbars="Панели",layout="Расположение",castbars="Кастбары",nameplates="Неймплейты",inventory="Сумки и банк",talents="Таланты",meters="Счётчики боя",pvp="PvP: арены и БГ",character="Персонаж",quests="Задания",maps="Карта",commerce="Торговля и добыча",npc="Диалоги и учитель"}
local order = {"general", "unitframes", "castbars","nameplates", "chat", "tooltip","buffs","minimap","maps","actionbars","inventory","character","quests","commerce","npc","talents","pvp","meters","layout"}
local unitLabels = {player="Игрок", target="Цель", targettarget="Цель цели", pet="Питомец", focus="Фокус", party="Группа", raid="Рейд"}
unitLabels.common="Общие"
local unitOrder = {"player","target","targettarget","pet","focus","party","raid","common"}
local barLabels={main="Основная",bottomleft="Нижняя 1",bottomright="Нижняя 2",right="Справа 1",left="Справа 2",petbar="Питомец",stances="Формы",possess="Контроль"}
local barOrder={"main","bottomleft","bottomright","right","left","petbar","stances","possess"}
local function barConfig() return QUI.db.actionbars.bars[Options.bar] end
local castLabels={player="Игрок",target="Цель",focus="Фокус",pet="Питомец"}
local castOrder={"player","target","focus","pet"}
local descriptions = {
    castbars="Привязанные полосы повторяют ширину юнит-фрейма. Серые — непрерываемые заклинания.",
    nameplates="PvP-неймплейты: умный Tab только по игрокам, компактные петы/тотемы, подсветка цели и режим без наложения.",
    inventory="Штатные окна и Bagnon. Сортировка — иконкой в заголовке; обычные клики и перенос предметов сохраняются.",
    talents="Оформление специализаций, 6 тиров талантов и символов MoP 5.4.8.",
    meters="Лёгкое оформление Details, Skada и Recount. Окна перемещаются в общем редакторе. Размеры и режимы — в самих счётчиках.",
    pvp="Окно PvP и встроенные фреймы арены Gladius (тринкеты, DR, кастбары, CC). Положение — в редакторе, проверка — кнопкой «Тест арены».",
    character="Экипировка, характеристики, титулы, валюты и репутация. Родные действия и показатели сохраняются. Положение — в общем редакторе.",
    npc="Диалоги NPC, задания и услуги; учителя классов и профессий. Выбор реплик, фильтры, цены и изучение остаются штатными. Положение — в общем редакторе.",
    commerce="Торговец, выкуп, ремонт, аукцион (и Auctionator) и окно добычи. Покупка, разделение стопок и получение предметов остаются штатными.",
    maps="Полная и уменьшенная карта мира, закрепляемая карта Shift-M. Размер, отметки, прозрачность карты и управление остаются штатными.",
    quests="Журнал, отдельное описание и задания у NPC. Выбор награды и действия остаются штатными. Положение — в общем редакторе.",
    general="Шрифты, формы и цвета всего интерфейса.",
    unitframes="Оформление рамок, показатели здоровья и ресурсов. Выбери тип рамки ниже.",
    chat="Общее оформление окон чата, вкладок и строки ввода.",
    tooltip="Шрифт и масштаб подсказок. Цвет рамки зависит от персонажа или качества предмета.",
    buffs="Оформление штатных баффов и дебаффов. Привычные клики и подсказки сохраняются.",
    actionbars="Ячейки и столбцы — для выбранной панели. Размер и оформление — для всех панелей.",
    layout="В редакторе видны сетка и оси экрана. Привязка выравнивает края, а рядом с осями — центр элемента.",
    minimap="Размер и тонкая рамка миникарты, единый шрифт подписей.",
}
local function config()
    if Options.section == "general" or Options.section == "layout" then return QUI.db.general end
    if Options.section == "castbars" then return QUI.db.castbars[Options.castUnit] end
    if Options.section == "unitframes" then return Options.unit=="common" and QUI.db.general or QUI.db.units[Options.unit] end
    return QUI.db[Options.section]
end
local function general() return QUI.db.general end
local function changed()
    if Options.refreshing then return end
    if Options.section=="actionbars" then
        local cfg=barConfig();cfg.columns=math.min(cfg.columns,cfg.count)
    end
    QUI.Refresh()
    if Options.section=="actionbars" then Options.ShowSection("actionbars") end
    Options.notice:SetText(InCombatLockdown() and "Изменения защищённых рамок применятся после боя." or "Настройки сохраняются автоматически.")
end
local function slider(parent, spec, index)
    local row = CreateFrame("Frame", nil, parent)
    row:SetSize(510,44);row:EnableMouse(false)
    row.key, row.resolve = spec[2], spec[6] or config
    local title = QUI.Style.Text(row, 12)
    title:SetPoint("TOPLEFT",row,"TOPLEFT",0,-2); title:SetText(spec[1])
    local value = QUI.Style.Text(row,11,"RIGHT")
    value:SetPoint("TOPRIGHT",row,"TOPRIGHT",0,-2)
    row.valueText = value
    local control = CreateFrame("Slider","QurieUI548Slider"..index,row,"OptionsSliderTemplate")
    control:EnableMouse(true);control:EnableMouseWheel(true);control:SetOrientation("HORIZONTAL")
    control:SetPoint("BOTTOMLEFT",row,"BOTTOMLEFT",0,4)
    control:SetWidth(510); control:SetMinMaxValues(spec[3],spec[4]); control:SetValueStep(spec[5])
    control:SetScript("OnMouseWheel",function(self,delta)
        local lo,hi=self:GetMinMaxValues()
        local nextVal=math.max(lo,math.min(hi,self:GetValue()+delta*spec[5]))
        self:SetValue(nextVal)
    end)
    control:SetHeight(4)
    control:SetBackdrop(nil)
    local track = control:CreateTexture(nil, "BACKGROUND")
    track:SetTexture(QUI.Style.white); track:SetAllPoints(control)
    row.track = track
    local fill = control:CreateTexture(nil, "ARTWORK")
    fill:SetTexture(QUI.Style.white)
    fill:SetPoint("TOPLEFT", control, "TOPLEFT", 0, 0)
    fill:SetPoint("BOTTOMLEFT", control, "BOTTOMLEFT", 0, 0)
    fill:SetWidth(1)
    row.fill = fill
    local thumb=control:GetThumbTexture();thumb:SetTexture(QUI.Style.white);thumb:SetSize(8,14)
    local accent=QUI.db.general.accent;thumb:SetVertexColor(accent[1],accent[2],accent[3],1)
    for _, suffix in ipairs({"Low","High","Text"}) do _G[control:GetName()..suffix]:SetText("") end
    local function syncFill(val)
        local lo, hi = control:GetMinMaxValues()
        local frac = (hi > lo) and math.max(0, math.min(1, (val - lo) / (hi - lo))) or 0
        fill:SetWidth(math.max(1, control:GetWidth() * frac))
    end
    row.syncFill = syncFill
    control:SetScript("OnValueChanged",function(_,n)
        n=math.floor(n/spec[5]+0.5)*spec[5]
        value:SetFormattedText(spec[5]<1 and "%.2f" or "%d",n)
        syncFill(n)
        if not Options.refreshing then row.resolve()[row.key]=n; changed() end
    end)
    row.control=control
    return row
end
local function checkbox(parent,label,key,index,resolve)
    local row=CreateFrame("CheckButton","QurieUI548Check"..index,parent,"UICheckButtonTemplate")
    row:SetSize(20,20);row:EnableMouse(true); row.key=key; row.resolve=resolve or config
    row:SetNormalTexture("");row:SetPushedTexture("");row:SetHighlightTexture("")
    local checkTex = row:CreateTexture(nil, "OVERLAY")
    checkTex:SetTexture(QUI.media.."ui-check.tga")
    checkTex:SetSize(13, 13); checkTex:SetPoint("CENTER", row, "CENTER", 0, 0)
    row:SetCheckedTexture(checkTex)
    local boxBg = row:CreateTexture(nil, "BACKGROUND")
    boxBg:SetTexture(QUI.Style.white); boxBg:SetAllPoints(row)
    row.quiBoxBg = boxBg
    local edges = {}
    for i, sp in ipairs({{"TOPLEFT","TOPRIGHT",1,true},{"BOTTOMLEFT","BOTTOMRIGHT",1,true},{"TOPLEFT","BOTTOMLEFT",1,false},{"TOPRIGHT","BOTTOMRIGHT",1,false}}) do
        local e = row:CreateTexture(nil, "BORDER"); e:SetTexture(QUI.Style.white)
        e:SetPoint(sp[1], row, sp[1], 0, 0); e:SetPoint(sp[2], row, sp[2], 0, 0)
        if sp[4] then e:SetHeight(sp[3]) else e:SetWidth(sp[3]) end
        edges[i] = e
    end
    row.quiBoxEdges = edges
    local txt = _G[row:GetName().."Text"]
    txt:ClearAllPoints(); txt:SetPoint("LEFT", row, "RIGHT", 8, 0)
    txt:SetText(label)
    QUI.Style.DressText(txt, 12)
    row:SetScript("OnClick",function(self)
        row.resolve()[key]=self:GetChecked() and true or false
        changed()
        if Options.frame and Options.frame:IsShown() then Options.ShowSection(Options.section) end
    end)
    return row
end
local function cycleFont(key)
    local current=QUI.db.general[key]
    for i,font in ipairs(QUI.Style.fontOrder) do
        if font==current then QUI.db.general[key]=QUI.Style.fontOrder[i % #QUI.Style.fontOrder+1]; break end
    end
    changed(); Options.ShowSection("general")
end
function Options.ShowSection(key)
    if unitLabels[key] then Options.unit=key; key="unitframes" end
    Options.section=key
    Options.refreshing=true
    Options.heading:SetText(labels[key]); Options.description:SetText(descriptions[key])
    for _,row in ipairs(Options.controls) do row:Hide() end
    for _,row in ipairs(Options.checks) do row:Hide() end
    for _,button in pairs(Options.unitNav) do button:Hide() end
    for _,button in pairs(Options.barNav) do button:Hide() end
    for _,button in pairs(Options.castNav) do button:Hide() end
    for _,button in ipairs(Options.extras) do button:Hide() end
    local y=key=="castbars" and -104 or (key=="unitframes" or key=="actionbars") and -136 or -70
    if key=="castbars" then for _,button in pairs(Options.castNav) do button:Show() end end
    if key=="unitframes" then
        for _,button in pairs(Options.unitNav) do button:Show() end
    end
    if key=="actionbars" then
        for _,button in pairs(Options.barNav) do button:Show() end
        local maximum=QUI.DB.defaults.actionbars.bars[Options.bar].count
        Options.rows.actionbars[1].control:SetMinMaxValues(1,maximum)
        Options.rows.actionbars[2].control:SetMinMaxValues(1,barConfig().count)
    end
    local group=key=="unitframes" and (Options.unit=="common" and "unitcommon" or "units") or key
    for _,row in ipairs(Options.rows[group]) do
        -- Unit-specific options (e.g. auras) exist only where defaults define them.
        if row.resolve()[row.key]~=nil then
            row:ClearAllPoints(); row:SetPoint("TOPLEFT",Options.content,"TOPLEFT",0,y)
            local compact = (key=="nameplates" or key=="general" or key=="actionbars")
            row:SetHeight(compact and 38 or 44)
            row.control:SetValue(row.resolve()[row.key])
            if row.syncFill then row.syncFill(row.resolve()[row.key]) end
            row:Show(); y=y-(compact and 41 or 48)
        end
    end
    local checks={}
    for _,row in ipairs(Options.pageChecks[Options.unit=="common" and key=="unitframes" and "unitcommon" or key]) do
        if row.resolve()[row.key]~=nil and (not row.visible or row.visible()) then table.insert(checks,row) end
    end
    local checkTop=y-4
    local twoCol=(key=="general" or key=="actionbars" or key=="nameplates" or key=="inventory" or key=="pvp" or key=="commerce" or key=="meters" or key=="unitframes")
    local rowStep=(twoCol and #checks>10) and 25 or 28
    for index,row in ipairs(checks) do
        row:ClearAllPoints()
        local x=0
        if twoCol then
            x=((index-1)%2)*256;y=checkTop-math.floor((index-1)/2)*rowStep
        end
        row:SetPoint("TOPLEFT",Options.content,"TOPLEFT",x,y)
        row:SetChecked(row.resolve()[row.key]);row:Show()
        if not twoCol then y=y-30 end
    end
    if twoCol then y=checkTop-math.ceil(#checks/2)*rowStep end
    if key=="general" then
        Options.font:ClearAllPoints(); Options.font:SetPoint("TOPLEFT",Options.content,"TOPLEFT",0,y-8)
        Options.font.label:SetText("Текст: "..QUI.Style.fontNames[QUI.db.general.font]); Options.font:Show()
        Options.numberFont:ClearAllPoints(); Options.numberFont:SetPoint("LEFT",Options.font,"RIGHT",10,0)
        Options.numberFont.label:SetText("Числа: "..QUI.Style.fontNames[QUI.db.general.numberFont]); Options.numberFont:Show()
        Options.theme:ClearAllPoints(); Options.theme:SetPoint("TOPLEFT",Options.font,"BOTTOMLEFT",0,-10)
        Options.theme.label:SetText("Тема: "..(QUI.Style.themeNames[QUI.db.general.theme] or "Графитовый")); Options.theme:Show()
        Options.windowStyle:ClearAllPoints(); Options.windowStyle:SetPoint("LEFT",Options.theme,"RIGHT",10,0)
        Options.windowStyle.label:SetText("Окна: "..(QUI.Style.windowStyleNames[QUI.db.general.windowStyle] or "Собранный")); Options.windowStyle:Show()
        Options.color:ClearAllPoints(); Options.color:SetPoint("LEFT",Options.windowStyle,"RIGHT",10,0); Options.color:Show()
        local px=0
        for _,swatch in ipairs(Options.swatches or {}) do
            swatch:ClearAllPoints(); swatch:SetPoint("TOPLEFT",Options.theme,"BOTTOMLEFT",px,-12); swatch:Show()
            px=px+swatch:GetWidth()+8
        end
    elseif key=="castbars" then
        Options.castPreview:ClearAllPoints();Options.castPreview:SetPoint("TOPLEFT",Options.content,"TOPLEFT",0,y-8);Options.castPreview:Show()
    elseif key=="nameplates" then
        Options.platePreview:ClearAllPoints();Options.platePreview:SetPoint("TOPLEFT",Options.content,"TOPLEFT",0,y-6);Options.platePreview:Show()
        Options.plateVisibility:ClearAllPoints();Options.plateVisibility:SetPoint("LEFT",Options.platePreview,"RIGHT",10,0);Options.plateVisibility:Show()
        Options.plateVisibility.label:SetText(GetCVar("nameplateShowEnemies")=="1" and "Вражеские: вкл" or "Вражеские: выкл")
    elseif key=="pvp" then
        Options.arenaTest:ClearAllPoints();Options.arenaTest:SetPoint("TOPLEFT",Options.content,"TOPLEFT",0,y-8);Options.arenaTest:Show()
        Options.arenaMove:ClearAllPoints();Options.arenaMove:SetPoint("LEFT",Options.arenaTest,"RIGHT",10,0);Options.arenaMove:Show()
    elseif key=="unitframes" then
        local text={value="Здоровье: число",percent="Здоровье: проценты",both="Здоровье: оба"}
        Options.format:ClearAllPoints();Options.preview:ClearAllPoints()
        if Options.unit=="common" then
            Options.preview:SetPoint("TOPLEFT",Options.content,"TOPLEFT",0,y-8)
        else
            Options.format:SetPoint("TOPLEFT",Options.content,"TOPLEFT",0,y-8)
            Options.format.label:SetText(text[config().format]); Options.format:Show()
            Options.preview:SetPoint("LEFT",Options.format,"RIGHT",10,0)
        end
        Options.preview:Show()

    end
    for id,button in pairs(Options.nav) do
        button.label:SetTextColor(id==key and 0.80 or 0.64,id==key and 0.73 or 0.64,0.92)
    end
    if Options.navScroll then
        local b=Options.nav[key];local offset=Options.navScroll:GetVerticalScroll()
        if b.quiNavTop<offset then Options.navBar:SetValue(b.quiNavTop)
        elseif b.quiNavTop+b:GetHeight()>offset+Options.navScroll:GetHeight() then Options.navBar:SetValue(b.quiNavTop+b:GetHeight()-Options.navScroll:GetHeight()) end
    end
    Options.profile:SetFont(QUI.Style.font,12,"")
    Options.profile:SetText(QUI.DB.name)
    Options.refreshing=false
    Options.RefreshTheme()
end
function Options.RefreshTheme()
    if not Options.frame then return end
    local c=QUI.db.general.accent
    local th=QUI.Style.Theme()
    local ec=QUI.Style.EdgeColor()
    local glass=QUI.Style.IsGlass()
    local idle=th.muted
    Options.title:SetText("QurieUI"); Options.title:SetTextColor(c[1], c[2], c[3], 1)
    if Options.subtitle then Options.subtitle:SetTextColor(th.muted[1], th.muted[2], th.muted[3], 1) end
    if Options.description then Options.description:SetTextColor(th.muted[1], th.muted[2], th.muted[3], 1) end
    if Options.notice then Options.notice:SetTextColor(th.muted[1], th.muted[2], th.muted[3], 1) end
    if Options.profileLabel then Options.profileLabel:SetTextColor(th.muted[1], th.muted[2], th.muted[3], 1) end
    if Options.heading then
        Options.heading:SetTextColor(c[1]*0.38+th.text[1]*0.62, c[2]*0.38+th.text[2]*0.62, c[3]*0.38+th.text[3]*0.62, 1)
    end
    if Options.sidebarBg then
        Options.sidebarBg:SetVertexColor(th.deepBg[1], th.deepBg[2], th.deepBg[3], glass and 0.42 or 0.82)
    end
    for _, sep in ipairs(Options.seps or {}) do
        sep:SetVertexColor(ec[1], ec[2], ec[3], glass and 0.34 or 0.52)
    end
    if Options.navBar then Options.navBar:GetThumbTexture():SetVertexColor(c[1]*0.72+th.text[1]*0.28, c[2]*0.72+th.text[2]*0.28, c[3]*0.72+th.text[3]*0.28, 0.90) end
    for _,row in ipairs(Options.controls or {}) do
        row.control:GetThumbTexture():SetVertexColor(c[1],c[2],c[3],1)
        if row.track then row.track:SetVertexColor(th.deepBg[1], th.deepBg[2], th.deepBg[3], glass and 0.72 or 1) end
        if row.fill then row.fill:SetVertexColor(c[1], c[2], c[3], 0.95) end
        if row.valueText then row.valueText:SetTextColor(c[1]*0.45+th.text[1]*0.55, c[2]*0.45+th.text[2]*0.55, c[3]*0.45+th.text[3]*0.55, 1) end
    end
    for _,swatch in ipairs(Options.swatches or {}) do
        if swatch.quiSwatchColor then
            local sc=swatch.quiSwatchColor
            if swatch.quiDot then swatch.quiDot:SetVertexColor(sc[1], sc[2], sc[3], 1) end
            swatch.label:SetTextColor(th.text[1], th.text[2], th.text[3], 1)
        elseif swatch.quiIsClassSwatch then
            local _,cls=UnitClass("player")
            local cc=cls and RAID_CLASS_COLORS[cls]
            if cc and swatch.quiDot then swatch.quiDot:SetVertexColor(cc.r,cc.g,cc.b,1) end
            swatch.label:SetTextColor(th.text[1], th.text[2], th.text[3], 1)
        end
    end
    for _,row in ipairs(Options.checks or {}) do
        local mark=row:GetCheckedTexture();if mark then mark:SetVertexColor(c[1],c[2],c[3],1) end
        if row.quiBoxBg then row.quiBoxBg:SetVertexColor(th.deepBg[1], th.deepBg[2], th.deepBg[3], glass and 0.55 or 0.90) end
        for _, e in ipairs(row.quiBoxEdges or {}) do e:SetVertexColor(ec[1], ec[2], ec[3], glass and 0.30 or 0.48) end
    end
    for id,button in pairs(Options.nav or {}) do
        local isAct = (id == Options.section)
        button.quiActive = isAct
        QUI.Style.PaintButton(button, false)
        button.label:SetTextColor(unpack(isAct and th.text or idle))
        if not button.quiActiveBar then
            local bar=button:CreateTexture(nil,"OVERLAY");bar:SetTexture(QUI.Style.white)
            bar:SetPoint("TOPLEFT",button,"TOPLEFT",0,-4);bar:SetPoint("BOTTOMLEFT",button,"BOTTOMLEFT",0,4);bar:SetWidth(2)
            button.quiActiveBar=bar
        end
        if isAct then button.quiActiveBar:SetVertexColor(c[1],c[2],c[3],0.95);button.quiActiveBar:Show()
        else button.quiActiveBar:Hide() end
    end
    local function paintSubNav(map, current)
        for id, button in pairs(map or {}) do
            local isAct = (id == current)
            button.quiActive = isAct
            QUI.Style.PaintButton(button, false)
            button.label:SetTextColor(unpack(isAct and th.text or idle))
            if not button.quiSubBar then
                local bar = button:CreateTexture(nil, "OVERLAY"); bar:SetTexture(QUI.Style.white)
                bar:SetPoint("BOTTOMLEFT", button, "BOTTOMLEFT", 6, 0); bar:SetPoint("BOTTOMRIGHT", button, "BOTTOMRIGHT", -6, 0); bar:SetHeight(2)
                button.quiSubBar = bar
            end
            if isAct then button.quiSubBar:SetVertexColor(c[1], c[2], c[3], 0.95); button.quiSubBar:Show()
            else button.quiSubBar:Hide() end
        end
    end
    paintSubNav(Options.unitNav, Options.unit)
    paintSubNav(Options.barNav, Options.bar)
    paintSubNav(Options.castNav, Options.castUnit)
    if Options.profileBg then Options.profileBg:SetVertexColor(th.deepBg[1], th.deepBg[2], th.deepBg[3], glass and 0.50 or 0.85) end
    if Options.profileLine then Options.profileLine:SetVertexColor(ec[1], ec[2], ec[3], glass and 0.30 or 0.45) end
    if Options.unlock then Options.unlock.label:SetText(QUI.Movers.unlocked and "Завершить перемещение" or "Переместить элементы") end
    if Options.color then Options.color.label:SetTextColor(unpack(c)) end
    if Options.theme then Options.theme.label:SetText("Тема: "..(QUI.Style.themeNames[QUI.db.general.theme] or "Графитовый")) end
    if Options.windowStyle then Options.windowStyle.label:SetText("Окна: "..(QUI.Style.windowStyleNames[QUI.db.general.windowStyle] or "Собранный")) end
    if Options.arenaTest and QUI.Arena then
        Options.arenaTest.label:SetText(QUI.Arena.test and "Тест арены: вкл" or "Тест арены (Gladius)")
        Options.arenaTest.quiActive = QUI.Arena.test and true or false
        QUI.Style.PaintButton(Options.arenaTest, false)
    end
end
-- Keep the dialog in an interactive legacy stratum. Give every input a
-- level above its containing frame; decorative hosts never receive mouse.
function Options.Layer(root,level)
    root:SetFrameStrata("FULLSCREEN_DIALOG");root:SetFrameLevel(math.max(0,level))
    for _,child in ipairs({root:GetChildren()}) do
        if child.quiDecoration then
            child:SetFrameStrata("FULLSCREEN_DIALOG");child:SetFrameLevel(math.max(0,level-4+child.quiDecoration));child:EnableMouse(false)
        elseif child.quiTextHost then
            child:SetFrameStrata("FULLSCREEN_DIALOG");child:SetFrameLevel(math.max(0,level+1));child:EnableMouse(false)
        else Options.Layer(child,level+8) end
    end
end
function Options.Build()
    local f=CreateFrame("Frame","QurieUI548Options",UIParent)
    f:SetSize(780,680); f:SetPoint("CENTER",UIParent,"CENTER"); f:SetFrameStrata("FULLSCREEN_DIALOG"); f:SetFrameLevel(40)
    f:SetClampedToScreen(true); f:EnableMouse(true); f:SetMovable(true); f:RegisterForDrag("LeftButton")
    f:SetScript("OnDragStart",f.StartMoving); f:SetScript("OnDragStop",f.StopMovingOrSizing)
    QUI.Style.Shell(f,1,6); Options.frame=f; table.insert(UISpecialFrames,f:GetName())
    QUI.Style.FinishPanel(f, { enabled = true, headerHeight = 52, glint = true, glintY = 52 })
    local wellHost = CreateFrame("Frame", nil, f)
    wellHost:EnableMouse(false); wellHost.quiDecoration = 4; wellHost:SetAllPoints(f)
    -- Clean borderless tonal sidebar + whisper hairlines (zero nested boxes!)
    local sbBg = wellHost:CreateTexture(nil, "BACKGROUND")
    sbBg:SetTexture(QUI.Style.white)
    sbBg:SetPoint("TOPLEFT", wellHost, "TOPLEFT", 1, -53)
    sbBg:SetPoint("BOTTOMLEFT", wellHost, "BOTTOMLEFT", 1, 1)
    sbBg:SetWidth(196)
    Options.sidebarBg = sbBg
    local sepV = wellHost:CreateTexture(nil, "BORDER")
    sepV:SetTexture(QUI.Style.white)
    sepV:SetPoint("TOPLEFT", wellHost, "TOPLEFT", 197, -53)
    sepV:SetPoint("BOTTOMLEFT", wellHost, "BOTTOMLEFT", 197, 1)
    sepV:SetWidth(1)
    local sepBottom = wellHost:CreateTexture(nil, "BORDER")
    sepBottom:SetTexture(QUI.Style.white)
    sepBottom:SetPoint("BOTTOMLEFT", wellHost, "BOTTOMLEFT", 220, 74)
    sepBottom:SetPoint("BOTTOMRIGHT", wellHost, "BOTTOMRIGHT", -22, 74)
    sepBottom:SetHeight(1)
    local sepSideBot = wellHost:CreateTexture(nil, "BORDER")
    sepSideBot:SetTexture(QUI.Style.white)
    sepSideBot:SetPoint("BOTTOMLEFT", wellHost, "BOTTOMLEFT", 16, 86)
    sepSideBot:SetPoint("BOTTOMLEFT", wellHost, "BOTTOMLEFT", 180, 86)
    sepSideBot:SetSize(164, 1)
    Options.seps = { sepV, sepBottom, sepSideBot }

    local title=QUI.Style.Text(f,20); Options.title=title; title:SetPoint("TOPLEFT",f,"TOPLEFT",20,-15); title:SetText("QurieUI")
    if QUI.Style.textEntries[title] then QUI.Style.textEntries[title].preserveColor=true end
    local subtitle=QUI.Style.Text(f,10); Options.subtitle=subtitle; subtitle:SetPoint("LEFT",title,"RIGHT",10,-1); subtitle:SetText("MoP 5.4.8 • "..QUI.version)
    if QUI.Style.textEntries[subtitle] then QUI.Style.textEntries[subtitle].preserveColor=true end
    local close=QUI.Style.Button(f,"×",26,function() f:Hide() end)
    close:SetHeight(26); close.quiGhost = true; close.quiIsClose = true; QUI.Style.PaintButton(close, false)
    close:SetPoint("TOPRIGHT",f,"TOPRIGHT",-12,-13)

    Options.nav={}
    local nav=CreateFrame("ScrollFrame","QurieUI548Navigation",f);nav:SetSize(184,512);nav:SetPoint("TOPLEFT",f,"TOPLEFT",8,-64);nav:EnableMouseWheel(true)
    local navContent=CreateFrame("Frame",nil,nav);navContent:SetSize(172,#order*28-2);nav:SetScrollChild(navContent);Options.navScroll=nav
    local navBar=CreateFrame("Slider",nil,f);navBar:EnableMouse(true);navBar:SetOrientation("VERTICAL");navBar:SetSize(4,512)
    navBar:SetPoint("TOPRIGHT",nav,"TOPRIGHT",-2,0);navBar:SetMinMaxValues(0,math.max(0,navContent:GetHeight()-nav:GetHeight()));navBar:SetValueStep(1)
    navBar:SetThumbTexture(QUI.Style.white);navBar:GetThumbTexture():SetSize(3,math.max(28,512*math.min(1,512/navContent:GetHeight())))
    navBar:SetScript("OnValueChanged",function(_,value) nav:SetVerticalScroll(value) end);navBar:SetValue(0);Options.navBar=navBar
    local function wheel(_,delta)
        local _,maximum=navBar:GetMinMaxValues()
        if QUI.Style and QUI.Style.SmoothScroll then
            QUI.Style.SmoothScroll(nav, navBar, -delta * 42, 0, maximum)
        else
            navBar:SetValue(math.max(0,math.min(maximum,nav:GetVerticalScroll()-delta*28)))
        end
    end
    nav:SetScript("OnMouseWheel",wheel)
    for i,key in ipairs(order) do
        local section=key
        local button=QUI.Style.Button(navContent,labels[key],172,function() Options.ShowSection(section) end)
        button.quiGhost = true
        button.label:ClearAllPoints(); button.label:SetPoint("LEFT", button, "LEFT", 12, 0); button.label:SetJustifyH("LEFT")
        if QUI.Style.textEntries[button.label] then QUI.Style.textEntries[button.label].preserveColor = true end
        button:SetHeight(26);button:SetPoint("TOPLEFT",navContent,"TOPLEFT",0,-(i-1)*28);button.quiNavTop=(i-1)*28
        button:EnableMouseWheel(true);button:SetScript("OnMouseWheel",wheel);Options.nav[key]=button
    end
    local content=CreateFrame("Frame",nil,f)
    content:EnableMouse(false);content:SetPoint("TOPLEFT",f,"TOPLEFT",226,-70); content:SetSize(526,520); Options.content=content
    Options.heading=QUI.Style.Text(content,19); Options.heading:SetPoint("TOPLEFT",content,"TOPLEFT")
    if QUI.Style.textEntries[Options.heading] then QUI.Style.textEntries[Options.heading].preserveColor=true end
    Options.description=QUI.Style.Text(content,11); Options.description:SetPoint("TOPLEFT",content,"TOPLEFT",0,-26)
    Options.description:SetSize(510,32)
    if QUI.Style.textEntries[Options.description] then QUI.Style.textEntries[Options.description].preserveColor=true end
    Options.unitNav={}
    for i,key in ipairs(unitOrder) do
        local unit=key
        local button=QUI.Style.Button(content,unitLabels[key],120,function() Options.unit=unit; Options.ShowSection("unitframes") end)
        button.quiGhost = true; button:SetHeight(24)
        if QUI.Style.textEntries[button.label] then QUI.Style.textEntries[button.label].preserveColor = true end
        button:SetPoint("TOPLEFT",content,"TOPLEFT",((i-1)%4)*128,-66-math.floor((i-1)/4)*30)
        Options.unitNav[key]=button
    end
    Options.barNav={}
    for i,key in ipairs(barOrder) do
        local id=key
        local button=QUI.Style.Button(content,barLabels[key],120,function() Options.bar=id;Options.ShowSection("actionbars") end)
        button.quiGhost = true; button:SetHeight(24)
        if QUI.Style.textEntries[button.label] then QUI.Style.textEntries[button.label].preserveColor = true end
        button:SetPoint("TOPLEFT",content,"TOPLEFT",((i-1)%4)*128,-66-math.floor((i-1)/4)*30)
        Options.barNav[key]=button
    end
    Options.castNav={}
    for i,key in ipairs(castOrder) do
        local unit=key
        local button=QUI.Style.Button(content,castLabels[key],120,function() Options.castUnit=unit;Options.ShowSection("castbars") end)
        button.quiGhost = true; button:SetHeight(24)
        if QUI.Style.textEntries[button.label] then QUI.Style.textEntries[button.label].preserveColor = true end
        button:SetPoint("TOPLEFT",content,"TOPLEFT",(i-1)*128,-66);Options.castNav[key]=button
    end
    Options.controls,Options.checks={},{}
    Options.rows={general={},units={},unitcommon={},chat={},tooltip={},buffs={},minimap={},actionbars={},layout={},castbars={},nameplates={},inventory={},talents={},meters={},pvp={},character={},quests={},maps={},commerce={},npc={}}
    local function arenaCfg() return QUI.db.pvp.arena end
    local specs={
        general={{"Масштаб рамок","scale",0.6,1.8,0.05},{"Размер текста","fontSize",8,20,1},
            {"Скругление углов","cornerRadius",0,14,1},{"Рамки менеджера","border",1,6,1},{"Прозрачность фона","opacity",0.2,1,0.05},
            {"Тень","shadow",0,1,0.05},{"Мягкость цветов","softness",0,0.6,0.05}},
        units={{"Ширина","width",60,400,1},{"Высота","height",20,90,1},
            {"Полоса ресурса","power",0,18,1},{"Толщина рамки (0 — общая)","border",0,10,1},{"Размер аур","auraSize",14,36,1}},
        unitcommon={{"Толщина рамок","unitBorder",1,10,1,general},{"Время плавного перехода","smoothTime",0.04,0.4,0.01,general}},
        chat={{"Размер текста чата","fontSize",9,20,1},{"Прозрачность панели","background",0,1,0.05},
            {"Внешняя рамка","border",1,6,1},{"Разделитель поля ввода","inputBorder",1,6,1},{"Подчёркивание вкладок","tabBorder",1,6,1}},
        tooltip={{"Размер текста подсказок","fontSize",9,20,1},{"Масштаб подсказок","scale",0.7,1.5,0.05},{"Толщина рамки","border",1,6,1}},
        buffs={{"Размер значков","size",20,48,1},{"Толщина рамки","border",1,6,1}},
        talents={{"Толщина рамок","border",1,4,1},{"Размер текста","fontSize",9,16,1},{"Яркость фона символов","background",0,.65,.02},{"Прозрачность окна","opacity",.35,1,.05}},
        meters={{"Толщина рамок","border",1,4,1},{"Размер текста","fontSize",9,16,1},{"Прозрачность фона","opacity",.15,1,.05}},
        pvp={{"Толщина рамок","border",1,4,1},{"Размер текста","fontSize",9,14,1},{"Прозрачность фона","opacity",.2,1,.05},{"Масштаб Gladius","scale",.7,1.4,.05,arenaCfg}},
        character={{"Толщина рамок","border",1,4,1},{"Размер текста","fontSize",9,14,1},{"Прозрачность фона","opacity",.2,1,.05}},
        npc={{"Толщина рамок","border",1,4,1},{"Размер текста","fontSize",10,16,1},{"Прозрачность фона","opacity",.2,1,.05}},
        commerce={{"Толщина рамок","border",1,4,1},{"Размер текста","fontSize",9,14,1},{"Прозрачность фона","opacity",.2,1,.05}},
        maps={{"Толщина рамок","border",1,4,1},{"Размер текста","fontSize",9,16,1},{"Прозрачность оформления","opacity",.2,1,.05}},
        quests={{"Толщина рамок","border",1,4,1},{"Размер текста","fontSize",10,16,1},{"Прозрачность фона","opacity",.2,1,.05}},
        inventory={{"Толщина рамок окон","border",1,4,1},{"Толщина контуров ячеек","itemBorder",1,4,1},{"Размер текста","fontSize",9,16,1},{"Прозрачность фона","opacity",.5,1,.05}},
        castbars={{"Ширина отдельной полосы","width",80,800,1},{"Высота","height",12,36,1},{"Толщина рамки","border",1,3,1},{"Размер текста","fontSize",8,16,1}},
        nameplates={{"Ширина","width",90,240,1},{"Высота здоровья","height",12,28,1},{"Высота каста","castHeight",10,24,1},
            {"Размер имени","fontSize",9,16,1},{"Масштаб","scale",.6,1.6,.05},{"Толщина рамки","border",1,3,1},{"Смещение по вертикали","offsetY",-40,40,1}},
        layout={{"Шаг сетки","grid",4,32,1}},
        actionbars={{"Количество ячеек","count",1,12,1,barConfig},{"Количество столбцов","columns",1,12,1,barConfig},{"Размер всех кнопок","size",24,48,1},{"Промежуток между ячейками","spacing",0,20,1},{"Толщина рамки","border",1,6,1}},
        minimap={{"Размер миникарты","size",110,240,1},{"Толщина рамки","border",1,6,1},{"Отступ от края экрана","margin",8,48,1}},
    }
    for _,group in ipairs({"general","units","unitcommon","chat","tooltip","buffs","minimap","actionbars","layout","castbars","nameplates","inventory","talents","meters","pvp","character","quests","maps","commerce","npc"}) do
        for _,spec in ipairs(specs[group]) do
            local row=slider(content,spec,#Options.controls+1)
            table.insert(Options.controls,row); table.insert(Options.rows[group],row)
        end
    end
    local function check(label,key,resolve,visible)
        local row=checkbox(content,label,key,#Options.checks+1,resolve); row.visible=visible; table.insert(Options.checks,row); return row
    end
    local function barsAll() return QUI.db.actionbars end
    Options.pageChecks={
        npc={check("Включить оформление","enabled"),check("Диалоги NPC","gossip"),check("Окно учителя","trainer"),check("Мягкая фактура","embellish")},
        commerce={check("Включить оформление","enabled"),check("Торговец и выкуп","merchant"),check("Окно добычи","loot"),check("Аукцион и Auctionator","auction"),check("Цвет качества предметов","quality"),check("Мягкая фактура","embellish")},
        maps={check("Оформлять карту мира","enabled"),check("Оформлять карту Shift-M","battlefield"),check("Карта Shift-M при наведении","fadeBattlefield"),check("• Показывать в бою","fadeBattlefieldCombat",nil,function() return QUI.db.maps.fadeBattlefield end),check("Фактура и декоративные акценты","embellish")},
        quests={check("Оформлять окна заданий","enabled"),check("Трекер заданий при наведении","fadeTracker"),check("• Показывать в бою","fadeTrackerCombat",nil,function() return QUI.db.quests.fadeTracker end),check("Фактура и декоративные акценты","embellish")},
        character={check("Оформлять окно персонажа","enabled"),check("Цвет качества экипировки","quality"),check("Фактура и декоративные акценты","embellish")},
        pvp={check("Оформлять окна PvP","enabled"),check("Встроенный Gladius (QUI)","enabled",arenaCfg),check("Gladius при наведении","fadeOnHover",arenaCfg),check("• Gladius: показывать в бою","fadeInCombat",arenaCfg,function() return arenaCfg().fadeOnHover end),check("Тринкеты арены","trinket",arenaCfg),check("Трекер DR","dr",arenaCfg),check("Кастбары арены","casts",arenaCfg),check("Контроль (CC) на иконке","ccOverlay",arenaCfg),check("Скин внешнего Gladius","gladius"),check("Скин PvB Hub","pvbHub"),check("Скин PvB Progress","pvbProgress"),check("Скин PvB Forge","pvbForge")},
        meters={check("Оформлять счётчики боя","enabled"),check("Показывать при наведении","fadeOnHover"),check("• Показывать в бою","fadeInCombat",nil,function() return QUI.db.meters.fadeOnHover end),check("Details","details"),check("Skada","skada"),check("Recount","recount"),check("Фактура и декоративные акценты","embellish")},
        talents={check("Включить оформление","enabled"),check("Окно талантов и символов","standard")},
        inventory={check("Включить оформление","enabled"),check("Штатные сумки и банк","standard"),check("Скин Bagnon","bagnon"),
            check("Контуры ячеек","showBorders"),check("Фоны ячеек","showBackground"),check("Цвет качества предметов","quality"),check("Иконка сортировки","sortButton"),check("Мягкая фактура окна","embellish")},
        castbars={check("Включить кастбар","enabled"),check("Под юнит-фреймом","attach"),check("Иконка заклинания","icon"),check("Оставшееся время","timer"),check("Показывать при наведении","fadeOnHover"),check("• Показывать в бою","fadeInCombat",nil,function() return config().fadeOnHover end)},
        nameplates={check("Оформлять неймплейты","enabled"),check("Умный Tab в PvP (только игроки)","smartPvpTab"),
            check("Стопкой (без наложений)","stacking"),check("Скрывать призывных в PvP","hideGuardians"),
            check("Компактные петы и тотемы","compactMinions"),check("Выделять важные PvP-тотемы","priorityTotems"),
            check("Выделять цель / приглушать прочих","targetFocus"),check("Здоровье в процентах","healthText"),
            check("Показывать уровень","level"),check("Полоса каста","casts"),
            check("Рейдовые метки","markers"),check("Боевая подсветка","threat")},
        general={check("Плавные анимации интерфейса","smoothUI",general),check("Плавные полосы повсюду","smoothBars",general),check("Панели команд при наведении","fadeOnHover",barsAll),check("• Панели: показывать в бою","fadeInCombat",barsAll,function() return QUI.db.actionbars.fadeOnHover end)}, layout={check("Привязка к сетке (sticky frames)","sticky",general)},
        unitframes={check("Включить рамки","enabled"),check("Портрет класса","portrait"),check("Баффы и дебаффы над рамкой","auras"),check("Показывать при наведении","fadeOnHover"),check("• Показывать в бою","fadeInCombat",nil,function() return config().fadeOnHover end),check("• Показывать при выборе цели","fadeOnTarget",nil,function() return config().fadeOnHover end)},
        unitcommon={check("Скруглять все рамки","rounded",general),check("Заменять стандартные рамки","replaceUnitFrames",general),
            check("Плавное обновление полос","smoothBars",general),check("Все юнит-фреймы при наведении","fadeUnitFrames",general),check("• Все фреймы: в бою","fadeUnitFramesCombat",general,function() return QUI.db.general.fadeUnitFrames end),check("• Все фреймы: при выборе цели","fadeUnitFramesTarget",general,function() return QUI.db.general.fadeUnitFrames end)},
        chat={check("Стилизовать чат","enabled"),check("Показывать при наведении","fadeOnHover"),check("• Показывать в бою","fadeInCombat",nil,function() return QUI.db.chat.fadeOnHover end),check("Мягкая фактура окна","embellish")}, tooltip={check("Стилизовать подсказки","enabled")},
        buffs={check("Стилизовать баффы и дебаффы","enabled"),check("Показывать при наведении","fadeOnHover"),check("• Показывать в бою","fadeInCombat",nil,function() return QUI.db.buffs.fadeOnHover end)},
        actionbars={check("Свои панели команд","enabled"),check("Контуры ячеек","showBorders"),check("Фоны ячеек","showBackground"),check("Показывать пустые ячейки","showEmpty"),check("Показывать клавиши","showBindings"),check("Стрелки и номер страницы","showPaging"),check("Все панели при наведении","fadeOnHover"),check("• Все панели: в бою","fadeInCombat",nil,function() return QUI.db.actionbars.fadeOnHover end),check("Эта панель при наведении","fadeOnHover",barConfig),check("• Эта панель: в бою","fadeInCombat",barConfig,function() return barConfig().fadeOnHover end),check("Микроменю при наведении","fadeMicro"),check("• Микроменю: в бою","fadeMicroCombat",nil,function() return QUI.db.actionbars.fadeMicro end),check("Кнопки сумок при наведении","fadeBags"),check("• Сумки: в бою","fadeBagsCombat",nil,function() return QUI.db.actionbars.fadeBags end)},
        minimap={check("Стилизовать миникарту","enabled"),check("Показывать при наведении","fadeOnHover"),check("• Показывать в бою","fadeInCombat",nil,function() return QUI.db.minimap.fadeOnHover end),check("Собирать кнопки аддонов","collectAddons"),check("Скин MinimapButtonFrame","mbf")},
    }
    Options.format=QUI.Style.Button(content,"",180,function()
        config().format=({value="percent",percent="both",both="value"})[config().format]; changed(); Options.ShowSection("unitframes")
    end)
    Options.preview=QUI.Style.Button(content,"Образцы",130,function() QUI.UnitFrames.SetPreview(not QUI.UnitFrames.preview) end)
    Options.unlock=QUI.Style.Button(f,"Переместить элементы",172,function() QUI.Movers.SetUnlocked(not QUI.Movers.unlocked) end)
    Options.unlock:SetHeight(26); Options.unlock:SetPoint("BOTTOMLEFT",f,"BOTTOMLEFT",12,48)
    Options.resetLayout=QUI.Style.Button(f,"Сбросить положение",172,function() QUI.Movers.Reset() end)
    Options.resetLayout:SetHeight(26); Options.resetLayout:SetPoint("BOTTOMLEFT",f,"BOTTOMLEFT",12,16)
    Options.font=QUI.Style.Button(content,"",250,function() cycleFont("font") end)
    Options.numberFont=QUI.Style.Button(content,"",250,function() cycleFont("numberFont") end)
    local function snapshotLayers(root, store)
        store[root] = {root:GetFrameStrata(), root:GetFrameLevel()}
        for _, child in ipairs({root:GetChildren()}) do snapshotLayers(child, store) end
    end
    local function restoreLayers(store)
        for frame, pair in pairs(store) do
            frame:SetFrameStrata(pair[1]); frame:SetFrameLevel(pair[2])
        end
    end
    Options.color=QUI.Style.Button(content,"Акцент",138,function()
        local cfg=QUI.db.general; local previous={unpack(cfg.accent)}
        ColorPickerFrame:Hide(); ColorPickerFrame.hasOpacity=false
        ColorPickerFrame.opacityFunc=nil; ColorPickerFrame.previousValues=previous
        if not ColorPickerFrame.quiHooked then
            ColorPickerFrame.quiHooked=true
            ColorPickerFrame:HookScript("OnHide",function(self)
                if self.quiRestoreLayers then
                    local saved=self.quiRestoreLayers; self.quiRestoreLayers=nil
                    restoreLayers(saved)
                end
            end)
        end
        local saved={}; snapshotLayers(ColorPickerFrame, saved)
        ColorPickerFrame.quiRestoreLayers=saved
        Options.Layer(ColorPickerFrame,90)
        local pickerFunc=function() cfg.accent={ColorPickerFrame:GetColorRGB()}; changed() end
        Options.activePickerFunc=pickerFunc
        ColorPickerFrame.func=pickerFunc
        ColorPickerFrame.cancelFunc=function() cfg.accent=previous; changed() end
        ColorPickerFrame:SetColorRGB(unpack(previous)); ColorPickerFrame:Show()
    end)
    Options.theme=QUI.Style.Button(content,"",174,function()
        local order=QUI.Style.themeOrder
        local cur=QUI.db.general.theme
        local nextTheme=order[1]
        for i,t in ipairs(order) do if t==cur then nextTheme=order[i % #order + 1]; break end end
        QUI.db.general.theme=nextTheme
        QUI.Refresh(); Options.ShowSection("general")
    end)
    Options.windowStyle=QUI.Style.Button(content,"",196,function()
        local order=QUI.Style.windowStyleOrder
        local cur=QUI.db.general.windowStyle or "solid"
        local nextStyle=order[1]
        for i,st in ipairs(order) do if st==cur then nextStyle=order[i % #order + 1]; break end end
        QUI.db.general.windowStyle=nextStyle
        if nextStyle=="soft" and (QUI.db.general.cornerRadius or 0) < 8 then
            QUI.db.general.cornerRadius=10
        end
        QUI.Refresh(); Options.ShowSection("general")
    end)
    Options.swatches={}
    for _,preset in ipairs(QUI.Style.accentPresets or {}) do
        local col=preset.color
        local b=QUI.Style.Button(content,preset.name,78,function()
            QUI.db.general.accent={col[1],col[2],col[3]}; changed()
        end)
        local dot = b:CreateTexture(nil, "OVERLAY")
        dot:SetTexture(QUI.Style.white); dot:SetSize(8, 8); dot:SetPoint("LEFT", b, "LEFT", 8, 0)
        dot:SetVertexColor(col[1], col[2], col[3], 1)
        b.quiDot = dot
        b.label:ClearAllPoints(); b.label:SetPoint("LEFT", dot, "RIGHT", 6, 0); b.label:SetJustifyH("LEFT")
        b.quiSwatchColor=col
        if QUI.Style.textEntries[b.label] then QUI.Style.textEntries[b.label].preserveColor=true end
        table.insert(Options.swatches,b)
    end
    local classBtn=QUI.Style.Button(content,"Класс",78,function()
        local _,cls=UnitClass("player")
        local cc=cls and RAID_CLASS_COLORS[cls]
        if cc then QUI.db.general.accent={cc.r,cc.g,cc.b}; changed() end
    end)
    local cdot = classBtn:CreateTexture(nil, "OVERLAY")
    cdot:SetTexture(QUI.Style.white); cdot:SetSize(8, 8); cdot:SetPoint("LEFT", classBtn, "LEFT", 8, 0)
    classBtn.quiDot = cdot
    classBtn.label:ClearAllPoints(); classBtn.label:SetPoint("LEFT", cdot, "RIGHT", 6, 0); classBtn.label:SetJustifyH("LEFT")
    classBtn.quiIsClassSwatch=true
    if QUI.Style.textEntries[classBtn.label] then QUI.Style.textEntries[classBtn.label].preserveColor=true end
    table.insert(Options.swatches,classBtn)
    Options.castPreview=QUI.Style.Button(content,"Образцы кастбаров",220,function() QUI.CastBars.SetPreview(not QUI.CastBars.preview) end)
    Options.arenaTest=QUI.Style.Button(content,"Тест арены (Gladius)",204,function()
        if QUI.Arena then
            QUI.Arena.SetTest(not QUI.Arena.test)
            Options.RefreshTheme()
        end
    end)
    Options.arenaMove=QUI.Style.Button(content,"Переместить Gladius",204,function()
        if QUI.Arena and not QUI.Arena.test then QUI.Arena.SetTest(true) end
        QUI.Movers.SetUnlocked(true)
    end)
    Options.platePreview=QUI.Style.Button(content,"Образец неймплейта",220,function() QUI.Nameplates.SetPreview(not QUI.Nameplates.preview) end)
    Options.plateVisibility=QUI.Style.Button(content,"",220,function()
        SetCVar("nameplateShowEnemies",GetCVar("nameplateShowEnemies")=="1" and "0" or "1");Options.ShowSection("nameplates")
    end)
    Options.extras={Options.castPreview,Options.arenaTest,Options.arenaMove,Options.platePreview,Options.plateVisibility,Options.format,Options.preview,Options.font,Options.numberFont,Options.color,Options.theme,Options.windowStyle}
    for _,s in ipairs(Options.swatches) do table.insert(Options.extras,s) end
    local profileLabel=QUI.Style.Text(f,11); Options.profileLabel=profileLabel; profileLabel:SetPoint("BOTTOMLEFT",f,"BOTTOMLEFT",226,44); profileLabel:SetText("Профиль")
    if QUI.Style.textEntries[profileLabel] then QUI.Style.textEntries[profileLabel].preserveColor=true end
    local edit=CreateFrame("EditBox","QurieUI548ProfileName",f,"InputBoxTemplate")
    edit:EnableMouse(true);edit:SetAutoFocus(false); edit:SetSize(166,24); edit:SetPoint("LEFT",profileLabel,"RIGHT",10,0); edit:SetMaxLetters(40)
    for _,suffix in ipairs({"Left","Middle","Right"}) do local t=_G["QurieUI548ProfileName"..suffix]; if t then t:SetAlpha(0) end end
    edit:SetTextInsets(8,8,0,0)
    local pbg = edit:CreateTexture(nil, "BACKGROUND"); pbg:SetTexture(QUI.Style.white); pbg:SetAllPoints(edit); Options.profileBg = pbg
    local pln = edit:CreateTexture(nil, "BORDER"); pln:SetTexture(QUI.Style.white); pln:SetPoint("BOTTOMLEFT", edit, "BOTTOMLEFT", 0, 0); pln:SetPoint("BOTTOMRIGHT", edit, "BOTTOMRIGHT", 0, 0); pln:SetHeight(1); Options.profileLine = pln
    edit:SetScript("OnEscapePressed",edit.ClearFocus); Options.profile=edit
    local select=QUI.Style.Button(f,"Открыть",86,function()
        if not QUI.DB.Select(edit:GetText()) then QUI.Print("Укажи корректное имя профиля.") end
        edit:ClearFocus(); Options.ShowSection(Options.section)
    end)
    select:SetHeight(24); select:SetPoint("LEFT",edit,"RIGHT",8,0)
    local clone=QUI.Style.Button(f,"Копия",72,function()
        if not QUI.DB.Clone(edit:GetText()) then QUI.Print("Укажи новое имя профиля.") end
        edit:ClearFocus(); Options.ShowSection(Options.section)
    end)
    clone:SetHeight(24); clone:SetPoint("LEFT",select,"RIGHT",6,0)
    local resetProf=QUI.Style.Button(f,"Сброс",74,function()
        QUI.DB.Reset(); edit:ClearFocus(); Options.ShowSection(Options.section)
        QUI.Print("Профиль «"..QUI.DB.name.."» сброшен к значениям по умолчанию.")
    end)
    resetProf:SetHeight(24); resetProf:SetPoint("LEFT",clone,"RIGHT",6,0)
    Options.notice=QUI.Style.Text(f,10); Options.notice:SetPoint("BOTTOMLEFT",f,"BOTTOMLEFT",226,16)
    if QUI.Style.textEntries[Options.notice] then QUI.Style.textEntries[Options.notice].preserveColor=true end
    Options.notice:SetText("Настройки сохраняются автоматически.")
    f:SetScript("OnHide",function()
        if ColorPickerFrame:IsShown() and ColorPickerFrame.func==Options.activePickerFunc then ColorPickerFrame:Hide() end
    end)
    Options.Layer(f,40)
    f:Hide()
end
function Options.Open()
    if not Options.frame then Options.Build() end
    Options.ShowSection(Options.section);Options.Layer(Options.frame,40);Options.frame:Show()
end
function Options.Toggle()
    if QUI.Movers.unlocked then
        QUI.Movers.SetUnlocked(false)
        if not (Options.frame and Options.frame:IsShown()) then Options.Open() end
        return
    end
    if Options.frame and Options.frame:IsShown() then Options.frame:Hide() else Options.Open() end
end
