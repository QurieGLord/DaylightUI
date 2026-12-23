local _, DUI = ...
local Options = {section = "general", unit = "player", bar="main", castUnit="player", refreshing = false}
DUI.Options = Options
local labels = {general = "Общие", unitframes = "Юнит-фреймы", chat = "Чат", tooltip = "Подсказки", buffs="Баффы",minimap="Миникарта",actionbars="Панели",layout="Расположение",castbars="Кастбары",nameplates="Неймплейты",inventory="Сумки и банк",talents="Таланты",meters="Счётчики боя",pvp="PvP: арены и БГ",character="Персонаж",quests="Задания",maps="Карта",commerce="Торговля и добыча",npc="Диалоги и учитель"}
local order = {"general", "unitframes", "castbars","nameplates", "chat", "tooltip","buffs","minimap","maps","actionbars","inventory","character","quests","commerce","npc","talents","pvp","meters","layout"}
local unitLabels = {player="Игрок", target="Цель", targettarget="Цель цели", pet="Питомец", focus="Фокус", party="Группа", raid="Рейд"}
unitLabels.common="Общие"
local unitOrder = {"player","target","targettarget","pet","focus","party","raid","common"}
local barLabels={main="Основная",bottomleft="Нижняя 1",bottomright="Нижняя 2",right="Справа 1",left="Справа 2",petbar="Питомец",stances="Формы",possess="Контроль"}
local barOrder={"main","bottomleft","bottomright","right","left","petbar","stances","possess"}
local function barConfig() return DUI.db.actionbars.bars[Options.bar] end
local castLabels={player="Игрок",target="Цель",focus="Фокус",pet="Питомец"}
local castOrder={"player","target","focus","pet"}
local descriptions = {
    castbars="Привязанные полосы повторяют ширину юнит-фрейма. Серые — непрерываемые заклинания.",
    nameplates="Оформление полос здоровья и каста. Масштаб постоянный; видимость — кнопкой ниже или V.",
    inventory="Штатные окна и Bagnon. Сортировка — иконкой в заголовке; обычные клики и перенос предметов сохраняются.",
    talents="Оформление специализаций, 6 тиров талантов и символов MoP 5.4.8.",
    meters="Лёгкое оформление Details, Skada и Recount. Окна перемещаются в общем редакторе. Размеры и режимы — в самих счётчиках.",
    pvp="Окно PvP (честь, завоевание, военные игры и рейтинг). Очереди и награды работают по правилам клиента. Положение — в общем редакторе.",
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
    if Options.section == "general" or Options.section == "layout" then return DUI.db.general end
    if Options.section == "castbars" then return DUI.db.castbars[Options.castUnit] end
    if Options.section == "unitframes" then return Options.unit=="common" and DUI.db.general or DUI.db.units[Options.unit] end
    return DUI.db[Options.section]
end
local function general() return DUI.db.general end
local function changed()
    if Options.refreshing then return end
    if Options.section=="actionbars" then
        local cfg=barConfig();cfg.columns=math.min(cfg.columns,cfg.count)
    end
    DUI.Refresh()
    if Options.section=="actionbars" then Options.ShowSection("actionbars") end
    Options.notice:SetText(InCombatLockdown() and "Изменения защищённых рамок применятся после боя." or "Настройки сохраняются автоматически.")
end
local function slider(parent, spec, index)
    local row = CreateFrame("Frame", nil, parent)
    row:SetSize(470,48);row:EnableMouse(false)
    row.key, row.resolve = spec[2], spec[6] or config
    local title = DUI.Style.Text(row)
    title:SetPoint("TOPLEFT",row,"TOPLEFT",0,-2); title:SetText(spec[1])
    local value = DUI.Style.Text(row,11,"RIGHT")
    value:SetPoint("TOPRIGHT",row,"TOPRIGHT",0,-2)
    local control = CreateFrame("Slider","DaylightUI548Slider"..index,row,"OptionsSliderTemplate")
    control:EnableMouse(true);control:EnableMouseWheel(true);control:SetOrientation("HORIZONTAL")
    control:SetPoint("BOTTOMLEFT",row,"BOTTOMLEFT",0,3)
    control:SetWidth(465); control:SetMinMaxValues(spec[3],spec[4]); control:SetValueStep(spec[5])
    control:SetScript("OnMouseWheel",function(self,delta)
        local lo,hi=self:GetMinMaxValues()
        local nextVal=math.max(lo,math.min(hi,self:GetValue()+delta*spec[5]))
        self:SetValue(nextVal)
    end)
    control:SetHeight(7)
    control:SetBackdrop({bgFile=DUI.Style.white,edgeFile=DUI.Style.white,edgeSize=1})
    control:SetBackdropColor(0.08,0.075,0.10,1);control:SetBackdropBorderColor(0.22,0.20,0.27,1)
    local thumb=control:GetThumbTexture();thumb:SetTexture(DUI.Style.white);thumb:SetSize(7,13)
    local accent=DUI.db.general.accent;thumb:SetVertexColor(accent[1],accent[2],accent[3],1)
    for _, suffix in ipairs({"Low","High","Text"}) do _G[control:GetName()..suffix]:SetText("") end
    control:SetScript("OnValueChanged",function(_,n)
        n=math.floor(n/spec[5]+0.5)*spec[5]
        value:SetFormattedText(spec[5]<1 and "%.2f" or "%d",n)
        if not Options.refreshing then row.resolve()[row.key]=n; changed() end
    end)
    row.control=control
    return row
end
local function checkbox(parent,label,key,index,resolve)
    local row=CreateFrame("CheckButton","DaylightUI548Check"..index,parent,"UICheckButtonTemplate")
    row:SetSize(26,26);row:EnableMouse(true); row.key=key; row.resolve=resolve or config
    row:SetNormalTexture("");row:SetPushedTexture("");row:SetHighlightTexture("")
    row:SetCheckedTexture(DUI.media.."ui-check.tga")
    DUI.Style.Shell(row,1,4)
    _G[row:GetName().."Text"]:SetText(label)
    DUI.Style.DressText(_G[row:GetName().."Text"])
    row:SetScript("OnClick",function(self) row.resolve()[key]=self:GetChecked() and true or false; changed() end)
    return row
end
local function cycleFont(key)
    local current=DUI.db.general[key]
    for i,font in ipairs(DUI.Style.fontOrder) do
        if font==current then DUI.db.general[key]=DUI.Style.fontOrder[i % #DUI.Style.fontOrder+1]; break end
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
    local y=key=="castbars" and -112 or (key=="unitframes" or key=="actionbars") and -146 or -76
    if key=="castbars" then for _,button in pairs(Options.castNav) do button:Show() end end
    if key=="unitframes" then
        for id,button in pairs(Options.unitNav) do
            button:Show(); button.label:SetTextColor(id==Options.unit and 0.80 or 0.64,id==Options.unit and 0.73 or 0.64,0.92)
        end
    end
    if key=="actionbars" then
        for _,button in pairs(Options.barNav) do button:Show() end
        local maximum=DUI.DB.defaults.actionbars.bars[Options.bar].count
        Options.rows.actionbars[1].control:SetMinMaxValues(1,maximum)
        Options.rows.actionbars[2].control:SetMinMaxValues(1,barConfig().count)
    end
    local group=key=="unitframes" and (Options.unit=="common" and "unitcommon" or "units") or key
    for _,row in ipairs(Options.rows[group]) do
        -- Unit-specific options (e.g. auras) exist only where defaults define them.
        if row.resolve()[row.key]~=nil then
            row:ClearAllPoints(); row:SetPoint("TOPLEFT",Options.content,"TOPLEFT",0,y)
            row:SetHeight(key=="nameplates" and 42 or 48)
            row.control:SetValue(row.resolve()[row.key]); row:Show(); y=y-(key=="nameplates" and 44 or 51)
        end
    end
    local checks={}
    for _,row in ipairs(Options.pageChecks[Options.unit=="common" and key=="unitframes" and "unitcommon" or key]) do
        if row.resolve()[row.key]~=nil then table.insert(checks,row) end
    end
    local checkTop=y
    for index,row in ipairs(checks) do
        row:ClearAllPoints()
        local x=-4
        if key=="actionbars" or key=="nameplates" then x=x+((index-1)%2)*240;y=checkTop-math.floor((index-1)/2)*29 end
        row:SetPoint("TOPLEFT",Options.content,"TOPLEFT",x,y)
        row:SetChecked(row.resolve()[row.key]);row:Show()
        if key~="actionbars" and key~="nameplates" then y=y-29 end
    end
    if key=="actionbars" or key=="nameplates" then y=checkTop-math.ceil(#checks/2)*29 end
    if key=="general" then
        Options.font:ClearAllPoints(); Options.font:SetPoint("TOPLEFT",Options.content,"TOPLEFT",0,y-5)
        Options.font.label:SetText("Текст: "..DUI.Style.fontNames[DUI.db.general.font]); Options.font:Show()
        Options.numberFont:ClearAllPoints(); Options.numberFont:SetPoint("LEFT",Options.font,"RIGHT",12,0)
        Options.numberFont.label:SetText("Числа: "..DUI.Style.fontNames[DUI.db.general.numberFont]); Options.numberFont:Show()
        Options.color:ClearAllPoints(); Options.color:SetPoint("TOPLEFT",Options.font,"BOTTOMLEFT",0,-12); Options.color:Show()
        Options.theme:ClearAllPoints(); Options.theme:SetPoint("LEFT",Options.color,"RIGHT",12,0)
        Options.theme.label:SetText("Стиль: "..(DUI.Style.themeNames[DUI.db.general.theme] or "Графитовый")); Options.theme:Show()
        local px=0
        for _,swatch in ipairs(Options.swatches or {}) do
            swatch:ClearAllPoints(); swatch:SetPoint("TOPLEFT",Options.color,"BOTTOMLEFT",px,-10); swatch:Show()
            px=px+swatch:GetWidth()+8
        end
    elseif key=="castbars" then
        Options.castPreview:ClearAllPoints();Options.castPreview:SetPoint("TOPLEFT",Options.content,"TOPLEFT",0,y-5);Options.castPreview:Show()
    elseif key=="nameplates" then
        Options.platePreview:ClearAllPoints();Options.platePreview:SetPoint("TOPLEFT",Options.content,"TOPLEFT",0,y-2);Options.platePreview:Show()
        Options.plateVisibility:ClearAllPoints();Options.plateVisibility:SetPoint("LEFT",Options.platePreview,"RIGHT",10,0);Options.plateVisibility:Show()
        Options.plateVisibility.label:SetText(GetCVar("nameplateShowEnemies")=="1" and "Вражеские: вкл" or "Вражеские: выкл")
    elseif key=="unitframes" then
        local text={value="Здоровье: число",percent="Здоровье: проценты",both="Здоровье: оба"}
        Options.format:ClearAllPoints();Options.preview:ClearAllPoints()
        if Options.unit=="common" then
            Options.preview:SetPoint("TOPLEFT",Options.content,"TOPLEFT",0,y-5)
        else
            Options.format:SetPoint("TOPLEFT",Options.content,"TOPLEFT",0,y-5)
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
        if b.duiNavTop<offset then Options.navBar:SetValue(b.duiNavTop)
        elseif b.duiNavTop+b:GetHeight()>offset+Options.navScroll:GetHeight() then Options.navBar:SetValue(b.duiNavTop+b:GetHeight()-Options.navScroll:GetHeight()) end
    end
    Options.profile:SetFont(DUI.Style.font,12,"")
    Options.profile:SetText(DUI.DB.name)
    Options.refreshing=false
    Options.RefreshTheme()
end
function Options.RefreshTheme()
    if not Options.frame then return end
    local c=DUI.db.general.accent
    local th=DUI.Style.Theme()
    local idle=th.isSlate and {0.82,0.83,0.88} or {0.72,0.72,0.78}
    Options.title:SetText("DaylightUI"); Options.title:SetTextColor(unpack(c))
    if Options.navBar then Options.navBar:GetThumbTexture():SetVertexColor(c[1],c[2],c[3],.6) end
    local ec=DUI.Style.EdgeColor()
    for _,row in ipairs(Options.controls or {}) do
        row.control:GetThumbTexture():SetVertexColor(c[1],c[2],c[3],1)
        row.control:SetBackdropColor(th.deepBg[1], th.deepBg[2], th.deepBg[3], 1)
        row.control:SetBackdropBorderColor(ec[1], ec[2], ec[3], 0.9)
    end
    for _,swatch in ipairs(Options.swatches or {}) do
        if swatch.duiSwatchColor then
            local sc=swatch.duiSwatchColor
            swatch.label:SetTextColor(sc[1],sc[2],sc[3],1)
        elseif swatch.duiIsClassSwatch then
            local _,cls=UnitClass("player")
            local cc=cls and RAID_CLASS_COLORS[cls]
            if cc then swatch.label:SetTextColor(cc.r,cc.g,cc.b,1) end
        end
    end
    for _,row in ipairs(Options.checks or {}) do
        local mark=row:GetCheckedTexture();if mark then mark:SetVertexColor(c[1],c[2],c[3],1) end
    end
    for id,button in pairs(Options.nav or {}) do
        button.label:SetTextColor(unpack(id==Options.section and c or idle))
        if not button.duiActiveBar then
            local bar=button:CreateTexture(nil,"OVERLAY");bar:SetTexture(DUI.Style.white)
            bar:SetPoint("TOPLEFT",button,"TOPLEFT",3,-5);bar:SetPoint("BOTTOMLEFT",button,"BOTTOMLEFT",3,5);bar:SetWidth(2)
            button.duiActiveBar=bar
        end
        if id==Options.section then button.duiActiveBar:SetVertexColor(c[1],c[2],c[3],0.95);button.duiActiveBar:Show()
        else button.duiActiveBar:Hide() end
    end
    for id,button in pairs(Options.unitNav or {}) do
        button.label:SetTextColor(unpack(id==Options.unit and c or idle))
    end
    for id,button in pairs(Options.barNav or {}) do
        button.label:SetTextColor(unpack(id==Options.bar and c or idle))
    end
    for id,button in pairs(Options.castNav or {}) do button.label:SetTextColor(unpack(id==Options.castUnit and c or idle)) end
    if Options.unlock then Options.unlock.label:SetText(DUI.Movers.unlocked and "Завершить перемещение" or "Переместить элементы") end
    if Options.color then Options.color.label:SetTextColor(unpack(c)) end
    if Options.theme then Options.theme.label:SetText("Стиль: "..(DUI.Style.themeNames[DUI.db.general.theme] or "Графитовый")) end
end
-- Keep the dialog in an interactive legacy stratum. Give every input a
-- level above its containing frame; decorative hosts never receive mouse.
function Options.Layer(root,level)
    root:SetFrameStrata("FULLSCREEN_DIALOG");root:SetFrameLevel(math.max(0,level))
    for _,child in ipairs({root:GetChildren()}) do
        if child.duiDecoration then
            child:SetFrameStrata("FULLSCREEN_DIALOG");child:SetFrameLevel(math.max(0,level-4+child.duiDecoration));child:EnableMouse(false)
        elseif child.duiTextHost then
            child:SetFrameStrata("FULLSCREEN_DIALOG");child:SetFrameLevel(math.max(0,level+1));child:EnableMouse(false)
        else Options.Layer(child,level+8) end
    end
end
function Options.Build()
    local f=CreateFrame("Frame","DaylightUI548Options",UIParent)
    f:SetSize(760,710); f:SetPoint("CENTER",UIParent,"CENTER"); f:SetFrameStrata("FULLSCREEN_DIALOG"); f:SetFrameLevel(40)
    f:SetClampedToScreen(true); f:EnableMouse(true); f:SetMovable(true); f:RegisterForDrag("LeftButton")
    f:SetScript("OnDragStart",f.StartMoving); f:SetScript("OnDragStop",f.StopMovingOrSizing)
    DUI.Style.Shell(f,nil,9); Options.frame=f; table.insert(UISpecialFrames,f:GetName())
    local title=DUI.Style.Text(f,24); Options.title=title; title:SetPoint("TOPLEFT",f,"TOPLEFT",24,-22); title:SetText("|cffb4a0dcDaylight|rUI")
    local subtitle=DUI.Style.Text(f,10); subtitle:SetPoint("LEFT",title,"RIGHT",14,-4); subtitle:SetText("MoP 5.4.8 • "..DUI.version)
    local close=DUI.Style.Button(f,"×",28,function() f:Hide() end); close:SetPoint("TOPRIGHT",f,"TOPRIGHT",-16,-18)
    Options.nav={}
    local nav=CreateFrame("ScrollFrame","DaylightUI548Navigation",f);nav:SetSize(174,420);nav:SetPoint("TOPLEFT",f,"TOPLEFT",18,-86);nav:EnableMouseWheel(true)
    local navContent=CreateFrame("Frame",nil,nav);navContent:SetSize(158,#order*28-2);nav:SetScrollChild(navContent);Options.navScroll=nav
    local navBar=CreateFrame("Slider",nil,f);navBar:EnableMouse(true);navBar:SetOrientation("VERTICAL");navBar:SetSize(4,420)
    navBar:SetPoint("TOPRIGHT",nav,"TOPRIGHT",-3,0);navBar:SetMinMaxValues(0,math.max(0,navContent:GetHeight()-nav:GetHeight()));navBar:SetValueStep(1)
    local navTrack=f:CreateTexture(nil,"BACKGROUND");navTrack:SetTexture(DUI.Style.white)
    navTrack:SetPoint("TOP",navBar,"TOP");navTrack:SetPoint("BOTTOM",navBar,"BOTTOM");navTrack:SetWidth(2)
    navTrack:SetVertexColor(0.5,0.5,0.55,0.20)
    navBar:SetThumbTexture(DUI.Style.white);navBar:GetThumbTexture():SetSize(4,math.max(24,420*math.min(1,420/navContent:GetHeight())))
    local accent=DUI.db.general.accent;navBar:GetThumbTexture():SetVertexColor(accent[1],accent[2],accent[3],.6)
    navBar:SetScript("OnValueChanged",function(_,value) nav:SetVerticalScroll(value) end);navBar:SetValue(0);Options.navBar=navBar
    local function wheel(_,delta) local _,maximum=navBar:GetMinMaxValues();navBar:SetValue(math.max(0,math.min(maximum,nav:GetVerticalScroll()-delta*28))) end
    nav:SetScript("OnMouseWheel",wheel)
    for i,key in ipairs(order) do
        local section=key
        local button=DUI.Style.Button(navContent,labels[key],158,function() Options.ShowSection(section) end)
        button:SetHeight(26);button:SetPoint("TOPLEFT",navContent,"TOPLEFT",0,-(i-1)*28);button.duiNavTop=(i-1)*28
        button:EnableMouseWheel(true);button:SetScript("OnMouseWheel",wheel);Options.nav[key]=button
    end
    local content=CreateFrame("Frame",nil,f)
    content:EnableMouse(false);content:SetPoint("TOPLEFT",f,"TOPLEFT",210,-86); content:SetSize(480,530); Options.content=content
    Options.heading=DUI.Style.Text(content,19); Options.heading:SetPoint("TOPLEFT",content,"TOPLEFT")
    Options.description=DUI.Style.Text(content,11); Options.description:SetPoint("TOPLEFT",content,"TOPLEFT",0,-29)
    Options.description:SetSize(470,32)
    Options.unitNav={}
    for i,key in ipairs(unitOrder) do
        local unit=key
        local button=DUI.Style.Button(content,unitLabels[key],110,function() Options.unit=unit; Options.ShowSection("unitframes") end)
        button:SetPoint("TOPLEFT",content,"TOPLEFT",((i-1)%4)*120,-70-math.floor((i-1)/4)*34)
        Options.unitNav[key]=button
    end
    Options.barNav={}
    for i,key in ipairs(barOrder) do
        local id=key
        local button=DUI.Style.Button(content,barLabels[key],110,function() Options.bar=id;Options.ShowSection("actionbars") end)
        button:SetPoint("TOPLEFT",content,"TOPLEFT",((i-1)%4)*120,-70-math.floor((i-1)/4)*34)
        Options.barNav[key]=button
    end
    Options.castNav={}
    for i,key in ipairs(castOrder) do
        local unit=key
        local button=DUI.Style.Button(content,castLabels[key],110,function() Options.castUnit=unit;Options.ShowSection("castbars") end)
        button:SetPoint("TOPLEFT",content,"TOPLEFT",(i-1)*120,-70);Options.castNav[key]=button
    end
    Options.controls,Options.checks={},{}
    Options.rows={general={},units={},unitcommon={},chat={},tooltip={},buffs={},minimap={},actionbars={},layout={},castbars={},nameplates={},inventory={},talents={},meters={},pvp={},character={},quests={},maps={},commerce={},npc={}}
    local specs={
        general={{"Масштаб рамок","scale",0.6,1.8,0.05},{"Размер текста","fontSize",8,20,1},
            {"Рамки менеджера","border",1,6,1},{"Прозрачность фона","opacity",0.2,1,0.05},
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
        pvp={{"Толщина рамок","border",1,4,1},{"Размер текста","fontSize",9,14,1},{"Прозрачность фона","opacity",.2,1,.05}},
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
    local function check(label,key,resolve)
        local row=checkbox(content,label,key,#Options.checks+1,resolve); table.insert(Options.checks,row); return row
    end
    Options.pageChecks={
        npc={check("Включить оформление","enabled"),check("Диалоги NPC","gossip"),check("Окно учителя","trainer"),check("Мягкая фактура","embellish")},
        commerce={check("Включить оформление","enabled"),check("Торговец и выкуп","merchant"),check("Окно добычи","loot"),check("Аукцион и Auctionator","auction"),check("Цвет качества предметов","quality"),check("Мягкая фактура","embellish")},
        maps={check("Оформлять карту мира","enabled"),check("Оформлять карту Shift-M","battlefield"),check("Фактура и декоративные акценты","embellish")},
        quests={check("Оформлять окна заданий","enabled"),check("Фактура и декоративные акценты","embellish")},
        character={check("Оформлять окно персонажа","enabled"),check("Цвет качества экипировки","quality"),check("Фактура и декоративные акценты","embellish")},
        pvp={check("Оформлять окна PvP","enabled"),check("Скин Gladius","gladius"),check("Скин PvB Hub","pvbHub"),check("Скин PvB Progress","pvbProgress"),check("Скин PvB Forge","pvbForge"),check("Фактура и декоративные акценты","embellish")},
        meters={check("Оформлять счётчики боя","enabled"),check("Details","details"),check("Skada","skada"),check("Recount","recount"),check("Фактура и декоративные акценты","embellish")},
        talents={check("Включить оформление","enabled"),check("Окно талантов и символов","standard")},
        inventory={check("Включить оформление","enabled"),check("Штатные сумки и банк","standard"),check("Скин Bagnon","bagnon"),
            check("Контуры ячеек","showBorders"),check("Фоны ячеек","showBackground"),check("Цвет качества предметов","quality"),check("Иконка сортировки","sortButton"),check("Мягкая фактура окна","embellish")},
        castbars={check("Включить кастбар","enabled"),check("Под юнит-фреймом","attach"),check("Иконка заклинания","icon"),check("Оставшееся время","timer")},
        nameplates={check("Оформлять неймплейты","enabled"),check("Здоровье в процентах","healthText"),check("Показывать уровень","level"),
            check("Полоса каста","casts"),check("Рейдовые метки","markers"),check("Дракон элиты","elite"),check("Боевая подсветка","threat")},
        general={}, layout={check("Привязка к сетке (sticky frames)","sticky",general)},
        unitframes={check("Включить рамки","enabled"),check("Портрет класса","portrait"),check("Баффы и дебаффы над рамкой","auras")},
        unitcommon={check("Скруглять все рамки","rounded",general),check("Заменять стандартные рамки","replaceUnitFrames",general),
            check("Плавное обновление полос","smoothBars",general)},
        chat={check("Стилизовать чат","enabled"),check("Мягкая фактура окна","embellish")}, tooltip={check("Стилизовать подсказки","enabled")},
        buffs={check("Стилизовать баффы и дебаффы","enabled")},
        actionbars={check("Свои панели команд","enabled"),check("Контуры ячеек","showBorders"),check("Фоны ячеек","showBackground"),check("Показывать пустые ячейки","showEmpty"),check("Показывать клавиши","showBindings"),check("Стрелки и номер страницы","showPaging")},
        minimap={check("Стилизовать миникарту","enabled"),check("Собирать кнопки аддонов","collectAddons"),check("Скин MinimapButtonFrame","mbf")},
    }
    Options.format=DUI.Style.Button(content,"",180,function()
        config().format=({value="percent",percent="both",both="value"})[config().format]; changed(); Options.ShowSection("unitframes")
    end)
    Options.preview=DUI.Style.Button(content,"Образцы",130,function() DUI.UnitFrames.SetPreview(not DUI.UnitFrames.preview) end)
    Options.unlock=DUI.Style.Button(f,"Переместить элементы",158,function() DUI.Movers.SetUnlocked(not DUI.Movers.unlocked) end)
    Options.unlock:SetPoint("BOTTOMLEFT",f,"BOTTOMLEFT",18,157)
    Options.resetLayout=DUI.Style.Button(f,"Сбросить положение",158,function() DUI.Movers.Reset() end)
    Options.resetLayout:SetPoint("TOPLEFT",Options.unlock,"BOTTOMLEFT",0,-10)
    Options.font=DUI.Style.Button(content,"",230,function() cycleFont("font") end)
    Options.numberFont=DUI.Style.Button(content,"",230,function() cycleFont("numberFont") end)
    local function snapshotLayers(root, store)
        store[root] = {root:GetFrameStrata(), root:GetFrameLevel()}
        for _, child in ipairs({root:GetChildren()}) do snapshotLayers(child, store) end
    end
    local function restoreLayers(store)
        for frame, pair in pairs(store) do
            frame:SetFrameStrata(pair[1]); frame:SetFrameLevel(pair[2])
        end
    end
    Options.color=DUI.Style.Button(content,"Акцент интерфейса",230,function()
        local cfg=DUI.db.general; local previous={unpack(cfg.accent)}
        ColorPickerFrame:Hide(); ColorPickerFrame.hasOpacity=false
        ColorPickerFrame.opacityFunc=nil; ColorPickerFrame.previousValues=previous
        if not ColorPickerFrame.duiHooked then
            ColorPickerFrame.duiHooked=true
            ColorPickerFrame:HookScript("OnHide",function(self)
                if self.duiRestoreLayers then
                    local saved=self.duiRestoreLayers; self.duiRestoreLayers=nil
                    restoreLayers(saved)
                end
            end)
        end
        local saved={}; snapshotLayers(ColorPickerFrame, saved)
        ColorPickerFrame.duiRestoreLayers=saved
        Options.Layer(ColorPickerFrame,90)
        local pickerFunc=function() cfg.accent={ColorPickerFrame:GetColorRGB()}; changed() end
        Options.activePickerFunc=pickerFunc
        ColorPickerFrame.func=pickerFunc
        ColorPickerFrame.cancelFunc=function() cfg.accent=previous; changed() end
        ColorPickerFrame:SetColorRGB(unpack(previous)); ColorPickerFrame:Show()
    end)
    Options.theme=DUI.Style.Button(content,"",230,function()
        local order=DUI.Style.themeOrder
        local cur=DUI.db.general.theme
        local nextTheme=order[1]
        for i,t in ipairs(order) do if t==cur then nextTheme=order[i % #order + 1]; break end end
        DUI.db.general.theme=nextTheme
        DUI.Refresh(); Options.ShowSection("general")
    end)
    Options.swatches={}
    for _,preset in ipairs(DUI.Style.accentPresets or {}) do
        local col=preset.color
        local b=DUI.Style.Button(content,preset.name,72,function()
            DUI.db.general.accent={col[1],col[2],col[3]}; changed()
        end)
        b.duiSwatchColor=col
        if DUI.Style.textEntries[b.label] then DUI.Style.textEntries[b.label].preserveColor=true end
        b.label:SetTextColor(col[1],col[2],col[3])
        table.insert(Options.swatches,b)
    end
    local classBtn=DUI.Style.Button(content,"Класс",74,function()
        local _,cls=UnitClass("player")
        local cc=cls and RAID_CLASS_COLORS[cls]
        if cc then DUI.db.general.accent={cc.r,cc.g,cc.b}; changed() end
    end)
    classBtn.duiIsClassSwatch=true
    if DUI.Style.textEntries[classBtn.label] then DUI.Style.textEntries[classBtn.label].preserveColor=true end
    table.insert(Options.swatches,classBtn)
    Options.castPreview=DUI.Style.Button(content,"Образцы кастбаров",220,function() DUI.CastBars.SetPreview(not DUI.CastBars.preview) end)
    Options.platePreview=DUI.Style.Button(content,"Образец неймплейта",220,function() DUI.Nameplates.SetPreview(not DUI.Nameplates.preview) end)
    Options.plateVisibility=DUI.Style.Button(content,"",220,function()
        SetCVar("nameplateShowEnemies",GetCVar("nameplateShowEnemies")=="1" and "0" or "1");Options.ShowSection("nameplates")
    end)
    Options.extras={Options.castPreview,Options.platePreview,Options.plateVisibility,Options.format,Options.preview,Options.font,Options.numberFont,Options.color,Options.theme}
    for _,s in ipairs(Options.swatches) do table.insert(Options.extras,s) end
    local profileLabel=DUI.Style.Text(f,11); profileLabel:SetPoint("BOTTOMLEFT",f,"BOTTOMLEFT",20,56); profileLabel:SetText("Профиль")
    local edit=CreateFrame("EditBox","DaylightUI548ProfileName",f,"InputBoxTemplate")
    edit:EnableMouse(true);edit:SetAutoFocus(false); edit:SetSize(190,26); edit:SetPoint("LEFT",profileLabel,"RIGHT",15,0); edit:SetMaxLetters(40)
    for _,suffix in ipairs({"Left","Middle","Right"}) do local t=_G["DaylightUI548ProfileName"..suffix]; if t then t:SetAlpha(0) end end
    edit:SetTextInsets(8,8,0,0)
    DUI.Style.Shell(edit,1,4)
    edit:SetScript("OnEscapePressed",edit.ClearFocus); Options.profile=edit
    local select=DUI.Style.Button(f,"Открыть / создать",142,function()
        if not DUI.DB.Select(edit:GetText()) then DUI.Print("Укажи корректное имя профиля.") end
        edit:ClearFocus(); Options.ShowSection(Options.section)
    end)
    select:SetPoint("LEFT",edit,"RIGHT",12,0)
    local clone=DUI.Style.Button(f,"Копия",84,function()
        if not DUI.DB.Clone(edit:GetText()) then DUI.Print("Укажи новое имя профиля.") end
        edit:ClearFocus(); Options.ShowSection(Options.section)
    end)
    clone:SetPoint("LEFT",select,"RIGHT",8,0)
    local resetProf=DUI.Style.Button(f,"Сброс профиля",122,function()
        DUI.DB.Reset(); edit:ClearFocus(); Options.ShowSection(Options.section)
        DUI.Print("Профиль «"..DUI.DB.name.."» сброшен к значениям по умолчанию.")
    end)
    resetProf:SetPoint("LEFT",clone,"RIGHT",8,0)
    Options.notice=DUI.Style.Text(f,10); Options.notice:SetPoint("BOTTOMLEFT",f,"BOTTOMLEFT",20,18)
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
    if DUI.Movers.unlocked then
        DUI.Movers.SetUnlocked(false)
        if not (Options.frame and Options.frame:IsShown()) then Options.Open() end
        return
    end
    if Options.frame and Options.frame:IsShown() then Options.frame:Hide() else Options.Open() end
end
