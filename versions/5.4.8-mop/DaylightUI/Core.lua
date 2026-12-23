local addon, DUI = ...
_G.DaylightUI = DUI
DUI.name = addon
DUI.media = "Interface\\AddOns\\" .. addon .. "\\Media\\"
DUI.version = "0.16.1-mop"
DUI.build = select(4, GetBuildInfo()) or 0
DUI.isMoP = DUI.build >= 50000
-- Global name prefix of created frames; keeps SavedVariables/frames per client.
DUI.prefix = DUI.isMoP and "DaylightUI548" or "DaylightUI335"
DUI.modules, DUI.moduleOrder, DUI.events = {}, {}, {}
DUI.deferred = {}
DUI.errors = {}
DUI.errorLog = {}

function DUI.Print(message)
    DEFAULT_CHAT_FRAME:AddMessage("|cff9380c5DaylightUI|r: " .. tostring(message))
end

-- Lua 5.1 xpcall has no argument forwarding. Keep nils and the true arity.
function DUI.Call(fn, ...)
    local args, count = {...}, select("#", ...)
    local ok, err = xpcall(function() return fn(unpack(args, 1, count)) end,
        function(errorText) return tostring(errorText) .. "\n" .. debugstack(2) end)
    if not ok and not DUI.errors[err] then
        DUI.errors[err] = true
        if #DUI.errorLog < 20 then table.insert(DUI.errorLog, err) end
        if DUI.DB and DUI.DB.root then DUI.DB.root.lastErrors = DUI.errorLog end
        DUI.Print("|cffff7777Ошибка:|r " .. (err:match("^[^\n]+") or err))
        -- A failure in Blizzard's error dialog must not abort our caller and
        -- turn one module failure into further initialization failures.
        pcall(geterrorhandler(), err)
    end
    return ok, err
end

function DUI.On(event, callback)
    if not DUI.events[event] then
        -- Unknown events (e.g. MoP-only ones on 3.3.5) must not abort a module.
        if not pcall(DUI.eventFrame.RegisterEvent, DUI.eventFrame, event) then return end
        DUI.events[event] = {}
    end
    table.insert(DUI.events[event], callback)
end

function DUI.AfterCombat(key, callback)
    if InCombatLockdown() then
        DUI.deferred[key] = callback
        return false
    end
    DUI.deferred[key] = nil
    DUI.Call(callback)
    return true
end

function DUI.FlushDeferred()
    if InCombatLockdown() then return end
    local work = DUI.deferred
    DUI.deferred = {}
    for _, callback in pairs(work) do DUI.Call(callback) end
end

function DUI.RegisterModule(key, module)
    assert(not DUI.modules[key], "Duplicate DaylightUI module: " .. key)
    DUI.modules[key] = module
    table.insert(DUI.moduleOrder, key)
end

function DUI.Refresh()
    if not DUI.ready then return end
    DUI.AfterCombat("refresh", function()
        DUI.Style.Refresh()
        for _, key in ipairs(DUI.moduleOrder) do
            local module = DUI.modules[key]
            if module.Refresh and module.built ~= false then DUI.Call(module.Refresh) end
        end
        DUI.Movers.Refresh()
    end)
end

function DUI.Status()
    DUI.Print("MoP 5.4.8 " .. DUI.version .. "; запуск: " ..
        (DUI.ready and "выполнен" or "не выполнен") .. "; ошибок: " .. #DUI.errorLog)
    for _, key in ipairs({"DB", "Style", "Movers", "Options", "UnitFrames", "Chat", "Tooltip"}) do
        DUI.Print(key .. ": " .. (DUI[key] and "файл загружен" or "НЕ ЗАГРУЖЕН"))
    end
    local uf = DUI.UnitFrames
    if uf then
        local visible = 0
        for _, frame in ipairs(uf.frames) do if frame:IsVisible() then visible = visible + 1 end end
        DUI.Print("Юнит-фреймы: создано " .. #uf.frames .. ", видно " .. visible)
        if uf.built == false then DUI.Print("Модуль рамок остановлен из-за ошибки при создании.") end
    end
    if DUI.db then
        DUI.Print("Профиль: " .. DUI.DB.name .. "; игрок: " ..
            (DUI.db.units.player.enabled and "включён" or "выключен"))
    end
end

function DUI.Login()
    if DUI.ready then return end
    -- LoadAddOn can run after PLAYER_LOGIN, including through addon managers.
    if InCombatLockdown() then
        DUI.deferred.startup = DUI.Login
        return
    end
    for _, key in ipairs({"DB", "Style", "Movers", "Options", "UnitFrames"}) do
        assert(DUI[key], "DaylightUI: не загрузился файл " .. key .. ".lua; /dui status")
    end
    DUI.DB.Init()
    if type(DUI.DB.root.lastErrors) == "table" and #DUI.DB.root.lastErrors > 0 then
        DUI.DB.root.previousErrors = DUI.DB.root.lastErrors
    end
    DUI.DB.root.lastErrors = DUI.errorLog
    DUI.Style.Refresh()
    DUI.ready = true
    DUI.Call(DUI.Movers.Build)
    for _, key in ipairs(DUI.moduleOrder) do
        local module = DUI.modules[key]
        if module.Build then module.built = DUI.Call(module.Build) end
    end
    DUI.Refresh()
    DUI.Print("MoP 5.4.8 " .. DUI.version .. " — /dui")
end

DUI.eventFrame = CreateFrame("Frame")
DUI.eventFrame:SetScript("OnEvent", function(_, event, ...)
    local callbacks = DUI.events[event]
    if callbacks then
        for _, callback in ipairs(callbacks) do DUI.Call(callback, event, ...) end
    end
end)
DUI.On("PLAYER_LOGIN", DUI.Login)
DUI.On("ADDON_LOADED", function(_, name)
    if name == addon then
        DUI.loaded = true
        DUI.Print("Файлы MoP 5.4.8 " .. DUI.version .. " загружены.")
        if IsLoggedIn() then DUI.Login() end
    end
end)
DUI.On("PLAYER_ENTERING_WORLD", function()
    if not DUI.loaded then return end
    if not DUI.ready then DUI.Login() else DUI.Refresh() end
    -- World entry finalizes UI scale and unit data after the login callbacks.
    -- Refresh on the next rendered frame as well, without relying on C_Timer.
    DUI.eventFrame:SetScript("OnUpdate", function(self)
        self:SetScript("OnUpdate", nil)
        DUI.Refresh()
    end)
end)
DUI.On("PLAYER_REGEN_ENABLED", DUI.FlushDeferred)
DUI.On("CVAR_UPDATE", function(_, name)
    if name == "UISCALE" or name == "USE_UISCALE" or name == "uiscale" or name == "useUiScale" then DUI.Refresh() end
end)
DUI.On("UI_SCALE_CHANGED", function() DUI.Refresh() end)
DUI.On("DISPLAY_SIZE_CHANGED", function() DUI.Refresh() end)

SLASH_DAYLIGHTUI1 = "/dui"
SLASH_DAYLIGHTUI2 = "/daylightui"
SlashCmdList.DAYLIGHTUI = function(message)
    local command = (message or ""):match("^%s*(%S*)"):lower()
    if command == "rl" or command == "reload" then ReloadUI(); return end
    if command == "help" then
        DUI.Print("Команды: /dui — настройки · /dui unlock / lock — редактор · /dui test — образцы · /dui status — статус · /dui errors — ошибки · /dui rl — перезагрузка")
        return
    end
    if command == "status" then DUI.Status(); return end
    if command == "errors" then
        if #DUI.errorLog == 0 then DUI.Print("Зарегистрированных ошибок нет.") end
        for _, err in ipairs(DUI.errorLog) do DUI.Print(err) end
        return
    end
    if not DUI.ready then DUI.Status(); return end
    if command == "unlock" or command == "lock" then
        DUI.Movers.SetUnlocked(command == "unlock")
    elseif command == "test" then
        DUI.UnitFrames.SetPreview(not DUI.UnitFrames.preview)
    else
        DUI.Call(DUI.Options.Toggle)
    end
end
