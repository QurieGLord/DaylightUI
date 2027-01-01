local _, QUI = ...
local DB = {}
QUI.DB = DB

DB.defaults = {
    general = { scale = 1, fontSize = 11, font = "fira", numberFont = "rubik", theme = "slate", windowStyle = "solid", border = 2, unitBorder = 4,
        cornerRadius = 6, smoothUI = true, smoothBars = true, smoothTime = 0.14, rounded = true,
        shadow = 0.35, opacity = 0.92, softness = 0.15, brightness = 0.95,
        accent = {0.58, 0.50, 0.77}, sticky = true, grid = 8, replaceUnitFrames = true, fadeUnitFrames = false, fadeUnitFramesCombat = false, fadeUnitFramesTarget = true },
    chat = { embellish=true, enabled = true, fontSize = 12, background = 0.48, border = 1, inputBorder = 1, tabBorder = 1, fadeOnHover = false, fadeInCombat = false },
    tooltip = { enabled = true, fontSize = 12, scale = 1, border = 1 },
    buffs = { enabled = true, size = 30, border = 1, fadeOnHover = false, fadeInCombat = false },
    minimap = { enabled = true, size = 160, border = 1, collectAddons = true, mbf = true, margin = 16, fadeOnHover = false, fadeInCombat = false },
    actionbars = {enabled=true,size=34,spacing=4,border=1,showEmpty=true,showBindings=true,showBorders=true,showBackground=true,showPaging=true,
        fadeOnHover=false,fadeInCombat=false,fadeMicro=false,fadeMicroCombat=false,fadeBags=false,fadeBagsCombat=false,bars={
        main={count=12,columns=12,fadeOnHover=false,fadeInCombat=false},bottomleft={count=12,columns=12,fadeOnHover=false,fadeInCombat=false},bottomright={count=12,columns=12,fadeOnHover=false,fadeInCombat=false},
        right={count=12,columns=1,fadeOnHover=false,fadeInCombat=false},left={count=12,columns=1,fadeOnHover=false,fadeInCombat=false},petbar={count=10,columns=10,fadeOnHover=false,fadeInCombat=false},
        stances={count=10,columns=10,fadeOnHover=false,fadeInCombat=false},possess={count=2,columns=2,fadeOnHover=false,fadeInCombat=false}}},
    castbars = {
        player={enabled=true,width=220,height=20,border=1,fontSize=11,icon=true,timer=true,attach=true,fadeOnHover=false,fadeInCombat=false},
        target={enabled=true,width=187,height=18,border=1,fontSize=11,icon=true,timer=true,attach=true,fadeOnHover=false,fadeInCombat=false},
        focus={enabled=true,width=153,height=18,border=1,fontSize=10,icon=true,timer=true,attach=true,fadeOnHover=false,fadeInCombat=false},
        pet={enabled=true,width=120,height=16,border=1,fontSize=9,icon=false,timer=true,attach=true,fadeOnHover=false,fadeInCombat=false},
    },
    nameplates={enabled=true,width=150,height=16,castHeight=12,fontSize=12,border=1,offsetY=0,scale=1,
        healthText=true,level=true,casts=true,markers=true,elite=true,threat=true,
        smartPvpTab=true,stacking=true,hideGuardians=true,compactMinions=true,priorityTotems=true,targetFocus=true},
    inventory={embellish=true,enabled=true,standard=true,bagnon=true,border=1,itemBorder=1,fontSize=11,opacity=.94,showBorders=true,showBackground=true,quality=true,sortButton=true},
    talents={enabled=true,standard=true,talented=true,border=1,fontSize=11,background=.34,opacity=.80},
    meters={embellish=true,enabled=true,details=true,skada=true,recount=true,border=1,fontSize=11,opacity=.50,fadeOnHover=false,fadeInCombat=false},
    pvp={embellish=true,enabled=true,gladius=true,border=1,fontSize=11,opacity=.76,artwork=.24,pvbHub=true,pvbProgress=true,pvbForge=true,
        arena={enabled=true,width=216,height=46,powerHeight=9,castHeight=16,spacing=24,trinket=true,dr=true,casts=true,ccOverlay=true,classIcon=true,scale=1,fadeOnHover=false,fadeInCombat=false}},
    character={enabled=true,border=1,fontSize=11,opacity=.76,quality=true,embellish=true},
    npc={enabled=true,gossip=true,trainer=true,border=1,fontSize=12,opacity=.76,embellish=true},
    commerce={enabled=true,merchant=true,loot=true,auction=true,border=1,fontSize=11,opacity=.76,embellish=true,quality=true},
    maps={enabled=true,battlefield=true,border=1,fontSize=11,opacity=.76,embellish=true,fadeBattlefield=false,fadeBattlefieldCombat=false},
    quests={enabled=true,border=1,fontSize=12,opacity=.76,embellish=true,fadeTracker=false,fadeTrackerCombat=false},
    layout = {},
    units = {
        player = { enabled = true, width = 187, height = 43, power = 11, portrait = true,
            format = "value", x = -210, y = -170, fadeOnHover = false, fadeInCombat = false, fadeOnTarget = true },
        target = { enabled = true, width = 187, height = 43, power = 11, portrait = true,
            format = "percent", x = 210, y = -170, auras = true, auraSize = 22, fadeOnHover = false, fadeInCombat = false, fadeOnTarget = true },
        targettarget = { enabled = true, width = 100, height = 24, power = 4, portrait = false,
            format = "percent", x = 380, y = -170, fadeOnHover = false, fadeInCombat = false, fadeOnTarget = true },
        pet = { enabled = true, width = 100, height = 24, power = 4, portrait = false,
            format = "percent", x = -250, y = -235, fadeOnHover = false, fadeInCombat = false, fadeOnTarget = true },
        focus = { enabled = true, width = 153, height = 34, power = 7, portrait = true,
            format = "percent", x = -420, y = -70, auras = true, auraSize = 18, fadeOnHover = false, fadeInCombat = false, fadeOnTarget = true },
        party = { enabled = true, width = 170, height = 34, power = 7, portrait = false,
            format = "percent", x = -440, y = 155, gap = 12, fadeOnHover = false, fadeInCombat = false, fadeOnTarget = false },
        raid = { enabled = true, width = 84, height = 34, power = 4, portrait = false,
            format = "percent", x = -300, y = 210, gap = 6, fadeOnHover = false, fadeInCombat = false, fadeOnTarget = false },
    },
}

function DB.Copy(value)
    if type(value) ~= "table" then return value end
    local result = {}
    for key, item in pairs(value) do result[key] = DB.Copy(item) end
    return result
end

function DB.Fill(saved, defaults)
    if type(saved) ~= "table" then saved = {} end
    for key, value in pairs(defaults) do
        if type(value) == "table" then
            saved[key] = DB.Fill(saved[key], value)
        elseif type(saved[key]) ~= type(value) then
            saved[key] = value
        end
    end
    return saved
end

local function number(value, minimum, maximum, fallback)
    if type(value) ~= "number" or value ~= value or value == math.huge or value == -math.huge then
        return fallback
    end
    return math.max(minimum, math.min(maximum, value))
end

function DB.Validate(profile)
    profile = DB.Fill(profile, DB.defaults)
    for key,position in pairs(profile.layout) do
        if type(position)~="table" or type(position.x)~="number" or type(position.y)~="number" then
            profile.layout[key]=nil
        else
            position.x=number(position.x,-3000,3000,0)
            position.y=number(position.y,-2000,2000,0)
        end
    end
    local g = profile.general
    if not g.fontVersion then
        if g.font == "expressway" then g.font = "fira" end
        g.fontVersion = 1
    end
    if not g.visualVersion then
        -- The previous alpha deliberately left Blizzard's frames enabled.
        -- Migrate appearance only; retain user dimensions and positions.
        g.replaceUnitFrames = true
        if g.border == 2 then g.border = 8 end
        g.visualVersion = 1
    end
    if not g.borderVersion then
        if g.border == 8 then g.border = 2 end
        g.borderVersion = 1
    end
    local bounds = { scale = {0.6, 1.8}, fontSize = {8, 20}, border = {1, 6}, unitBorder = {1, 10},
        cornerRadius = {0, 14}, shadow = {0, 1}, opacity = {0.2, 1}, softness = {0, 0.6}, brightness = {0.5, 1.2},
        grid = {4, 32}, smoothTime = {0.04, 0.4} }
    for key, range in pairs(bounds) do
        g[key] = number(g[key], range[1], range[2], DB.defaults.general[key])
    end
    local fonts = {fira = true, rubik = true, expressway = true, game = true}
    if not fonts[g.font] then g.font = "fira" end
    if not fonts[g.numberFont] then g.numberFont = "rubik" end
    if g.theme ~= "slate" and g.theme ~= "monokai" and g.theme ~= "midnight" and g.theme ~= "dark" then g.theme = "slate" end
    if g.windowStyle ~= "solid" and g.windowStyle ~= "glass" and g.windowStyle ~= "soft" then g.windowStyle = "solid" end
    if not profile.chat.unifiedVersion then
        if profile.chat.background==.65 then profile.chat.background=.48 end
        profile.chat.unifiedVersion=1
    end
    if not profile.talents.softVersion then
        if profile.talents.background==.12 then profile.talents.background=.34 end
        if profile.talents.opacity==.96 then profile.talents.opacity=.80 end
        profile.talents.softVersion=1
    end
    profile.chat.fontSize = number(profile.chat.fontSize, 9, 20, 12)
    profile.chat.background = number(profile.chat.background, 0, 1, 0.48)
    for _, key in ipairs({"border","inputBorder","tabBorder"}) do profile.chat[key] = number(profile.chat[key],1,6,1) end
    profile.tooltip.fontSize = number(profile.tooltip.fontSize, 9, 20, 12)
    profile.tooltip.scale = number(profile.tooltip.scale, 0.7, 1.5, 1)
    profile.tooltip.border = number(profile.tooltip.border,1,6,1)
    profile.buffs.border = number(profile.buffs.border,1,6,1)
    profile.buffs.size = number(profile.buffs.size,20,48,30)
    profile.minimap.border = number(profile.minimap.border,1,6,1)
    profile.minimap.size = number(profile.minimap.size,110,240,160)
    profile.minimap.margin = number(profile.minimap.margin,8,48,16)
    profile.actionbars.size=number(profile.actionbars.size,24,48,34)
    profile.actionbars.spacing=number(profile.actionbars.spacing,0,20,4)
    profile.actionbars.border=number(profile.actionbars.border,1,6,1)
    for key,default in pairs(DB.defaults.actionbars.bars) do
        local bar=profile.actionbars.bars[key]
        bar.count=math.floor(number(bar.count,1,default.count,default.count))
        bar.columns=math.floor(number(bar.columns,1,bar.count,math.min(default.columns,bar.count)))
    end
    for key,range in pairs({border={1,4,1},fontSize={9,16,11},background={0,.65,.34},opacity={.35,1,.80}}) do
        profile.talents[key]=number(profile.talents[key],range[1],range[2],range[3])
    end
    for key,range in pairs({border={1,4,1},fontSize={9,16,11},opacity={.15,1,.50}}) do
        profile.meters[key]=number(profile.meters[key],range[1],range[2],range[3])
    end
    for key,range in pairs({border={1,4,1},fontSize={9,14,11},opacity={.2,1,.76},artwork={0,.55,.24}}) do
        profile.pvp[key]=number(profile.pvp[key],range[1],range[2],range[3])
    end
    for key,range in pairs({width={140,320,216},height={34,68,46},powerHeight={4,16,8},castHeight={12,24,15},spacing={14,48,22},scale={.7,1.4,1}}) do
        profile.pvp.arena[key]=number(profile.pvp.arena[key],range[1],range[2],range[3])
    end
    for key,range in pairs({border={1,4,1},fontSize={9,14,11},opacity={.2,1,.76}}) do
        profile.character[key]=number(profile.character[key],range[1],range[2],range[3])
    end
    for key,range in pairs({border={1,4,1},fontSize={9,16,11},opacity={.2,1,.76}}) do
        profile.maps[key]=number(profile.maps[key],range[1],range[2],range[3])
    end
    for key,range in pairs({border={1,4,1},fontSize={9,14,11},opacity={.2,1,.76}}) do
        profile.commerce[key]=number(profile.commerce[key],range[1],range[2],range[3])
    end
    for key,range in pairs({border={1,4,1},fontSize={10,16,12},opacity={.2,1,.76}}) do
        profile.npc[key]=number(profile.npc[key],range[1],range[2],range[3])
    end
    for key,range in pairs({border={1,4,1},fontSize={10,16,12},opacity={.2,1,.76}}) do
        profile.quests[key]=number(profile.quests[key],range[1],range[2],range[3])
    end
    for key,range in pairs({border={1,4,1},itemBorder={1,4,1},fontSize={9,16,11},opacity={.5,1,.94}}) do
        profile.inventory[key]=number(profile.inventory[key],range[1],range[2],range[3])
    end
    for unit in pairs(DB.defaults.castbars) do
        local cfg=profile.castbars[unit]
        for key,range in pairs({width={80,800,187},height={12,36,18},border={1,3,1},fontSize={8,16,11}}) do
            cfg[key]=number(cfg[key],range[1],range[2],range[3])
        end
    end
    for key,range in pairs({width={90,240,150},height={12,28,16},castHeight={10,24,12},fontSize={9,16,12},
        border={1,3,1},offsetY={-40,40,0},scale={.6,1.6,1}}) do
        profile.nameplates[key]=number(profile.nameplates[key],range[1],range[2],range[3])
    end
    for i = 1, 3 do g.accent[i] = number(g.accent[i], 0, 1, DB.defaults.general.accent[i]) end
    for key, cfg in pairs(profile.units) do
        local default = DB.defaults.units[key]
        if default and type(cfg) == "table" then
            cfg.border = number(cfg.border,0,10,0)
            cfg.width = number(cfg.width, 60, 400, default.width)
            cfg.height = number(cfg.height, 20, 90, default.height)
            cfg.power = number(cfg.power, 0, 18, default.power)
            cfg.x = number(cfg.x, -3000, 3000, default.x)
            cfg.y = number(cfg.y, -2000, 2000, default.y)
            if default.gap then cfg.gap = number(cfg.gap, 0, 40, default.gap) end
            if default.auraSize then cfg.auraSize = math.floor(number(cfg.auraSize, 14, 36, default.auraSize)) end
            if cfg.format ~= "value" and cfg.format ~= "percent" and cfg.format ~= "both" then
                cfg.format = default.format
            end
        end
    end
    return profile
end

function DB.Init()
    local root = type(QurieUI548DB) == "table" and QurieUI548DB or {}
    root.version = 1
    root.profiles = type(root.profiles) == "table" and root.profiles or {}
    root.characters = type(root.characters) == "table" and root.characters or {}
    DB.character = (UnitName("player") or "Player") .. "-" .. GetRealmName()
    DB.root = root
    _G.QurieUI548DB = root
    local selected = root.characters[DB.character]
    if type(selected) ~= "string" or type(root.profiles[selected]) ~= "table" then
        selected = "Default"
    end
    DB.Select(selected, true)
end

function DB.Select(name, quiet)
    if type(name) ~= "string" then return false end
    name = name:match("^%s*(.-)%s*$")
    if name == "" or #name > 80 then return false end
    if not DB.root.profiles[name] then DB.root.profiles[name] = DB.Copy(DB.defaults) end
    DB.root.profiles[name] = DB.Validate(DB.root.profiles[name])
    DB.root.characters[DB.character] = name
    DB.name, QUI.db = name, DB.root.profiles[name]
    if not quiet then QUI.Refresh() end
    return true
end

function DB.Clone(name)
    if type(name) ~= "string" then return false end
    name = name:match("^%s*(.-)%s*$")
    if name == "" or #name > 80 or DB.root.profiles[name] then return false end
    DB.root.profiles[name] = DB.Copy(QUI.db)
    return DB.Select(name)
end

function DB.Reset()
    DB.root.profiles[DB.name] = DB.Copy(DB.defaults)
    DB.Select(DB.name)
end
