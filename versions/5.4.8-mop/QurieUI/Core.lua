local addon, QUI = ...
_G.QurieUI = QUI
_G.QUI = QUI
QUI.name = addon
QUI.media = "Interface\\AddOns\\" .. addon .. "\\Media\\"
QUI.version = "0.16.1-mop"
QUI.build = select(4, GetBuildInfo()) or 0
QUI.isMoP = QUI.build >= 50000
-- Global name prefix of created frames; keeps SavedVariables/frames per client.
QUI.prefix = QUI.isMoP and "QurieUI548" or "QurieUI335"
QUI.modules, QUI.moduleOrder, QUI.events = {}, {}, {}
QUI.deferred = {}
QUI.errors = {}
QUI.errorLog = {}

function QUI.Print(message)
    DEFAULT_CHAT_FRAME:AddMessage("|cff9380c5QurieUI|r: " .. tostring(message))
end

-- Lua 5.1 xpcall has no argument forwarding. Keep nils and the true arity.
function QUI.Call(fn, ...)
    local args, count = {...}, select("#", ...)
    local ok, err = xpcall(function() return fn(unpack(args, 1, count)) end,
        function(errorText) return tostring(errorText) .. "\n" .. debugstack(2) end)
    if not ok and not QUI.errors[err] then
        QUI.errors[err] = true
        if #QUI.errorLog < 20 then table.insert(QUI.errorLog, err) end
        if QUI.DB and QUI.DB.root then QUI.DB.root.lastErrors = QUI.errorLog end
        QUI.Print("|cffff7777Ошибка:|r " .. (err:match("^[^\n]+") or err))
        -- A failure in Blizzard's error dialog must not abort our caller and
        -- turn one module failure into further initialization failures.
        pcall(geterrorhandler(), err)
    end
    return ok, err
end

function QUI.On(event, callback)
    if not QUI.events[event] then
        -- Unknown events (e.g. MoP-only ones on 3.3.5) must not abort a module.
        if not pcall(QUI.eventFrame.RegisterEvent, QUI.eventFrame, event) then return end
        QUI.events[event] = {}
    end
    table.insert(QUI.events[event], callback)
end

function QUI.AfterCombat(key, callback)
    if InCombatLockdown() then
        QUI.deferred[key] = callback
        return false
    end
    QUI.deferred[key] = nil
    QUI.Call(callback)
    return true
end

function QUI.FlushDeferred()
    if InCombatLockdown() then return end
    local work = QUI.deferred
    QUI.deferred = {}
    for _, callback in pairs(work) do QUI.Call(callback) end
end

function QUI.RegisterModule(key, module)
    assert(not QUI.modules[key], "Duplicate QurieUI module: " .. key)
    QUI.modules[key] = module
    table.insert(QUI.moduleOrder, key)
end

function QUI.Refresh()
    if not QUI.ready then return end
    QUI.AfterCombat("refresh", function()
        QUI.Style.Refresh()
        for _, key in ipairs(QUI.moduleOrder) do
            local module = QUI.modules[key]
            if module.Refresh and module.built ~= false then QUI.Call(module.Refresh) end
        end
        QUI.Movers.Refresh()
        if QUI.Style and QUI.Style.RefreshHoverFade then QUI.Style.RefreshHoverFade() end
    end)
end

function QUI.Status()
    QUI.Print("MoP 5.4.8 " .. QUI.version .. "; запуск: " ..
        (QUI.ready and "выполнен" or "не выполнен") .. "; ошибок: " .. #QUI.errorLog)
    for _, key in ipairs({"DB", "Style", "Movers", "Options", "UnitFrames", "Chat", "Tooltip"}) do
        QUI.Print(key .. ": " .. (QUI[key] and "файл загружен" or "НЕ ЗАГРУЖЕН"))
    end
    local uf = QUI.UnitFrames
    if uf then
        local visible = 0
        for _, frame in ipairs(uf.frames) do if frame:IsVisible() then visible = visible + 1 end end
        QUI.Print("Юнит-фреймы: создано " .. #uf.frames .. ", видно " .. visible)
        if uf.built == false then QUI.Print("Модуль рамок остановлен из-за ошибки при создании.") end
    end
    if QUI.db then
        QUI.Print("Профиль: " .. QUI.DB.name .. "; игрок: " ..
            (QUI.db.units.player.enabled and "включён" or "выключен"))
    end
end

function QUI.Login()
    if QUI.ready then return end
    -- LoadAddOn can run after PLAYER_LOGIN, including through addon managers.
    if InCombatLockdown() then
        QUI.deferred.startup = QUI.Login
        return
    end
    for _, key in ipairs({"DB", "Style", "Movers", "Options", "UnitFrames"}) do
        assert(QUI[key], "QurieUI: не загрузился файл " .. key .. ".lua; /qui status")
    end
    QUI.DB.Init()
    if type(QUI.DB.root.lastErrors) == "table" and #QUI.DB.root.lastErrors > 0 then
        QUI.DB.root.previousErrors = QUI.DB.root.lastErrors
    end
    QUI.DB.root.lastErrors = QUI.errorLog
    QUI.Style.Refresh()
    QUI.ready = true
    QUI.Call(QUI.Movers.Build)
    for _, key in ipairs(QUI.moduleOrder) do
        local module = QUI.modules[key]
        if module.Build then module.built = QUI.Call(module.Build) end
    end
    QUI.Refresh()
    QUI.Print("MoP 5.4.8 " .. QUI.version .. " — /qui")
end

QUI.eventFrame = CreateFrame("Frame")
QUI.eventFrame:SetScript("OnEvent", function(_, event, ...)
    local callbacks = QUI.events[event]
    if callbacks then
        for _, callback in ipairs(callbacks) do QUI.Call(callback, event, ...) end
    end
end)
QUI.On("PLAYER_LOGIN", QUI.Login)
QUI.On("ADDON_LOADED", function(_, name)
    if name == addon then
        QUI.loaded = true
        QUI.Print("Файлы MoP 5.4.8 " .. QUI.version .. " загружены.")
        if IsLoggedIn() then QUI.Login() end
    end
end)
QUI.On("PLAYER_ENTERING_WORLD", function()
    if not QUI.loaded then return end
    if not QUI.ready then QUI.Login() else QUI.Refresh() end
    -- World entry finalizes UI scale and unit data after the login callbacks.
    -- Refresh on the next rendered frame as well, without relying on C_Timer.
    QUI.eventFrame:SetScript("OnUpdate", function(self)
        self:SetScript("OnUpdate", nil)
        QUI.Refresh()
    end)
end)
QUI.On("PLAYER_REGEN_ENABLED", QUI.FlushDeferred)
QUI.On("CVAR_UPDATE", function(_, name)
    if name == "UISCALE" or name == "USE_UISCALE" or name == "uiscale" or name == "useUiScale" then QUI.Refresh() end
end)
QUI.On("UI_SCALE_CHANGED", function() QUI.Refresh() end)
QUI.On("DISPLAY_SIZE_CHANGED", function() QUI.Refresh() end)

SLASH_QURIEUI1 = "/qui"
SLASH_QURIEUI2 = "/qurieui"
SlashCmdList.QURIEUI = function(message)
    local command, arg1, arg2 = (message or ""):match("^%s*(%S*)%s*(%S*)%s*(%S*)")
    command = (command or ""):lower()
    arg1 = (arg1 or ""):lower()
    if command == "rl" or command == "reload" then ReloadUI(); return end
    if command == "help" then
        QUI.Print("Команды: /qui — настройки · /qui arena — настройки арены (Gladius) · /qui arena test — тест арены · /qui unlock / lock — редактор · /qui test — образцы · /qui status — статус · /qui errors — ошибки · /qui rl — перезагрузка")
        return
    end
    if command == "status" then QUI.Status(); return end
    if command == "errors" then
        if #QUI.errorLog == 0 then QUI.Print("Зарегистрированных ошибок нет.") end
        for _, err in ipairs(QUI.errorLog) do QUI.Print(err) end
        return
    end
    if not QUI.ready then QUI.Status(); return end
    if command == "unlock" or command == "lock" then
        QUI.Movers.SetUnlocked(command == "unlock")
    elseif command == "test" then
        QUI.UnitFrames.SetPreview(not QUI.UnitFrames.preview)
    elseif command == "gladius" or command == "arena" then
        if arg1 == "test" then
            if QUI.Arena then
                local cnt = tonumber(arg2)
                if cnt then QUI.Arena.SetTest(true, cnt) else QUI.Arena.SetTest(not QUI.Arena.test) end
                QUI.Print("Gladius (QUI): тест " .. (QUI.Arena.test and ("включён (" .. (QUI.Arena.testCount or 3) .. " врага).") or "выключен."))
            end
        elseif arg1 == "hide" or arg1 == "off" then
            if QUI.Arena then QUI.Arena.SetTest(false); QUI.Print("Gladius (QUI): тест выключен.") end
        elseif arg1 == "unlock" then
            if QUI.Arena and not QUI.Arena.test then QUI.Arena.SetTest(true) end
            QUI.Movers.SetUnlocked(true)
        elseif arg1 == "lock" then
            QUI.Movers.SetUnlocked(false)
        else
            QUI.Call(QUI.Options.Open)
            QUI.Call(QUI.Options.ShowSection, "pvp")
        end
    else
        QUI.Call(QUI.Options.Toggle)
    end
end
