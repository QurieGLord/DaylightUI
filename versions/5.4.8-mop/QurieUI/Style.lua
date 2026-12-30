local _, QUI = ...
local Style = { shells = {}, panels = {}, buttons = {}, texts = {}, textEntries = {}, animated = {} }
QUI.Style = Style
Style.white = "Interface\\Buttons\\WHITE8X8"
Style.fill = QUI.media .. "bar-plain.tga"
Style.back = QUI.media .. "bar-back.tga"
Style.fontNames = {fira = "Fira Sans", rubik = "Rubik", expressway = "Expressway", game = "Игровой"}
Style.fontOrder = {"fira", "rubik", "expressway", "game"}
Style.themeNames = {slate = "Графитовый", monokai = "Монокай", midnight = "Полночь", dark = "Тёмный"}
Style.themeOrder = {"slate", "monokai", "midnight", "dark"}
Style.windowStyleNames = {solid = "Собранный", glass = "Полупрозрачный", soft = "Мягкий модерн"}
Style.windowStyleOrder = {"solid", "glass", "soft"}
Style.accentPresets = {
    {name = "Аметист", color = {0.58, 0.50, 0.77}},
    {name = "Нефрит",  color = {0.16, 0.78, 0.56}},
    {name = "Небо",    color = {0.34, 0.68, 0.94}},
    {name = "Янтарь",  color = {0.92, 0.68, 0.28}},
    {name = "Рубин",   color = {0.88, 0.34, 0.42}},
}
Style.themes = {
    slate = {
        isSlate = true,
        panelBg = {0.182, 0.195, 0.228},
        shellBg = {0.172, 0.184, 0.215},
        cardBg  = {0.234, 0.250, 0.292},
        buttonBg = {0.280, 0.298, 0.346},
        flatBg = {0.140, 0.150, 0.176},
        deepBg = {0.110, 0.118, 0.140},
        text = {0.960, 0.966, 0.988},
        muted = {0.715, 0.744, 0.815},
        disabled = {0.490, 0.515, 0.580},
        icon = {0.910, 0.925, 0.968},
        shadow = 0.48,
        unitBg = {{0.150, 0.160, 0.188}, {0.212, 0.226, 0.264}},
        unitOuter = {0.085, 0.092, 0.112},
        minOpacity = 0.56,
    },
    monokai = {
        isSlate = true,
        isWarm = true,
        panelBg = {0.186, 0.159, 0.140},
        shellBg = {0.174, 0.149, 0.132},
        cardBg  = {0.238, 0.204, 0.179},
        buttonBg = {0.286, 0.244, 0.214},
        flatBg = {0.140, 0.119, 0.106},
        deepBg = {0.108, 0.092, 0.082},
        text = {0.986, 0.962, 0.916},
        muted = {0.772, 0.708, 0.636},
        disabled = {0.525, 0.478, 0.432},
        icon = {0.958, 0.912, 0.838},
        shadow = 0.50,
        unitBg = {{0.154, 0.132, 0.118}, {0.222, 0.190, 0.168}},
        unitOuter = {0.088, 0.074, 0.066},
        minOpacity = 0.56,
    },
    midnight = {
        isSlate = true,
        panelBg = {0.138, 0.164, 0.226},
        shellBg = {0.130, 0.154, 0.214},
        cardBg  = {0.186, 0.218, 0.294},
        buttonBg = {0.230, 0.268, 0.354},
        flatBg = {0.102, 0.122, 0.174},
        deepBg = {0.076, 0.092, 0.134},
        text = {0.954, 0.968, 0.996},
        muted = {0.690, 0.740, 0.846},
        disabled = {0.470, 0.510, 0.608},
        icon = {0.900, 0.928, 0.988},
        shadow = 0.52,
        unitBg = {{0.110, 0.132, 0.184}, {0.166, 0.198, 0.270}},
        unitOuter = {0.058, 0.072, 0.106},
        minOpacity = 0.54,
    },
    dark = {
        isSlate = false,
        panelBg = {0.122, 0.128, 0.150},
        shellBg = {0.114, 0.120, 0.140},
        cardBg  = {0.168, 0.176, 0.204},
        buttonBg = {0.210, 0.220, 0.254},
        flatBg = {0.088, 0.093, 0.110},
        deepBg = {0.064, 0.068, 0.082},
        text = {0.952, 0.956, 0.974},
        muted = {0.670, 0.698, 0.764},
        disabled = {0.455, 0.475, 0.532},
        icon = {0.892, 0.904, 0.952},
        shadow = 0.54,
        unitBg = {{0.094, 0.100, 0.118}, {0.146, 0.155, 0.184}},
        unitOuter = {0.048, 0.052, 0.064},
        minOpacity = 0,
    },
}

function Style.Theme()
    local key = QUI.db and QUI.db.general and QUI.db.general.theme or "slate"
    return Style.themes[key] or Style.themes.slate
end

function Style.IsGlass()
    return QUI.db and QUI.db.general and QUI.db.general.windowStyle == "glass"
end

function Style.IsSoft()
    return QUI.db and QUI.db.general and QUI.db.general.windowStyle == "soft"
end

function Style.CornerRadius(kind)
    local g = QUI.db and QUI.db.general
    local base = g and g.cornerRadius or 0
    if Style.IsSoft() then
        base = math.max(8, base)
    end
    if base <= 0 then return 0 end
    if kind == "main" or kind == "shell" then
        return math.min(14, base)
    elseif kind == "card" or kind == "meter" then
        return math.max(2, math.min(10, math.floor(base * 0.72 + 0.5)))
    elseif kind == "button" or kind == "tab" or kind == "input" then
        return math.max(2, math.min(9, math.floor(base * 0.62 + 0.5)))
    elseif kind == "recessed" then
        return math.max(2, math.min(8, math.floor(base * 0.58 + 0.5)))
    end
    return math.min(12, base)
end

-- Unified lightweight UI animation engine (window fade-in, smooth button hover, smooth scroll).
-- Automatically hides itself when idle = 0% CPU overhead when nothing is animating.
Style.fadeAnims = {}
Style.hoverAnims = {}
Style.scrollAnims = {}
Style.uiAnimFrame = CreateFrame("Frame")
Style.uiAnimFrame:Hide()
Style.uiAnimFrame:SetScript("OnUpdate", function(self, elapsed)
    local dt = math.min(elapsed or 0.016, 0.08)
    local active = false

    for frame, anim in pairs(Style.fadeAnims) do
        if not frame:IsShown() then
            Style.fadeAnims[frame] = nil
        else
            anim.t = anim.t + dt / anim.dur
            if anim.t >= 1 then
                frame:SetAlpha(anim.target)
                Style.fadeAnims[frame] = nil
            else
                local inv = 1 - anim.t
                local ease = 1 - inv * inv * inv
                frame:SetAlpha(anim.from + (anim.target - anim.from) * ease)
                active = true
            end
        end
    end

    local hoverSpeed = Style.IsSoft() and 7.5 or 10.0
    for btn, target in pairs(Style.hoverAnims) do
        local cur = btn.quiHoverT or 0
        local diff = target - cur
        if math.abs(diff) <= 0.015 or not btn:IsVisible() then
            btn.quiHoverT = target
            Style.hoverAnims[btn] = nil
            Style.PaintButton(btn, target > 0.5, target)
        else
            cur = cur + diff * math.min(1, dt * hoverSpeed)
            btn.quiHoverT = cur
            Style.PaintButton(btn, target > 0.5, cur)
            active = true
        end
    end

    local scrollSpeed = Style.IsSoft() and 11.0 or 14.0
    for bar, anim in pairs(Style.scrollAnims) do
        local cur = bar:GetValue()
        local diff = anim.target - cur
        if math.abs(diff) <= 0.4 or not bar:IsVisible() then
            bar:SetValue(anim.target)
            Style.scrollAnims[bar] = nil
        else
            bar:SetValue(cur + diff * math.min(1, dt * scrollSpeed))
            active = true
        end
    end

    if not active then self:Hide() end
end)

function Style.FadeIn(frame, targetAlpha, duration)
    if not frame or frame.quiNoFade then return end
    if InCombatLockdown() and frame.IsProtected and frame:IsProtected() then return end
    local target = targetAlpha or 1
    if not (QUI.db and QUI.db.general and QUI.db.general.smoothUI) then
        Style.fadeAnims[frame] = nil
        frame:SetAlpha(target)
        return
    end
    local dur = duration or (Style.IsSoft() and 0.16 or 0.11)
    frame:SetAlpha(0.02)
    Style.fadeAnims[frame] = { from = 0.02, target = target, t = 0, dur = dur }
    Style.uiAnimFrame:Show()
end

function Style.BindSmoothShow(frame)
    if not frame or frame.quiSmoothShowBound or frame.quiNoFade then return end
    frame.quiSmoothShowBound = true
    frame:HookScript("OnShow", function(self)
        if QUI.ready then Style.FadeIn(self, 1) end
    end)
end

function Style.AnimateHover(button, hovered)
    if not button then return end
    local target = hovered and 1 or 0
    if not (QUI.db and QUI.db.general and QUI.db.general.smoothUI) then
        Style.hoverAnims[button] = nil
        button.quiHoverT = target
        Style.PaintButton(button, hovered, target)
        return
    end
    Style.hoverAnims[button] = target
    Style.uiAnimFrame:Show()
end

function Style.SmoothScroll(scrollFrame, scrollBar, delta, lo, hi)
    if not scrollBar then return end
    lo = lo or 0
    hi = hi or select(2, scrollBar:GetMinMaxValues()) or 0
    local base = (Style.scrollAnims[scrollBar] and Style.scrollAnims[scrollBar].target) or scrollBar:GetValue()
    local target = math.max(lo, math.min(hi, base + delta))
    if not (QUI.db and QUI.db.general and QUI.db.general.smoothUI) then
        Style.scrollAnims[scrollBar] = nil
        scrollBar:SetValue(target)
        return
    end
    Style.scrollAnims[scrollBar] = { target = target }
    Style.uiAnimFrame:Show()
end

-- Unified smooth fade-on-hover (hide by default, reveal smoothly on cursor hover) for all HUD elements.
-- Uses cursor bounding-box hit-testing (zero gap flicker across buttons/tabs) + SetAlpha (safe in combat lockdown).
Style.hoverFadeEntries = {}
Style.hoverFadeFrame = CreateFrame("Frame")
Style.hoverFadeFrame:Hide()

local function isCursorInFrame(frame, pad)
    if not frame or not frame.GetLeft or not frame:IsVisible() then return false end
    local l, r, b, t = frame:GetLeft(), frame:GetRight(), frame:GetBottom(), frame:GetTop()
    if not l or not r or not b or not t then return false end
    local scale = frame:GetEffectiveScale() or 1
    if scale <= 0 then return false end
    local cx, cy = GetCursorPosition()
    if not cx or not cy then return false end
    cx, cy = cx / scale, cy / scale
    pad = pad or 8
    return cx >= (l - pad) and cx <= (r + pad) and cy >= (b - pad) and cy <= (t + pad)
end

local function isEntryHovered(entry)
    local hits = type(entry.hit) == "function" and entry.hit() or entry.hit
    if hits then
        for _, f in ipairs(hits) do
            if f and f.IsVisible and f:IsVisible() then
                if isCursorInFrame(f, entry.pad or 8) or (f.IsMouseOver and f:IsMouseOver()) then
                    return true
                end
            end
        end
    end
    return false
end

local function applyEntryAlpha(entry, alpha)
    local targets = type(entry.targets) == "function" and entry.targets() or entry.targets
    if not targets then return end
    for _, t in ipairs(targets) do
        if t and t.SetAlpha and not t.quiHoverSkip then
            if not t.GetAlpha or math.abs((t:GetAlpha() or 1) - alpha) > 0.002 then
                t:SetAlpha(alpha)
            end
        end
    end
end

local hoverPollAccum = 0
Style.hoverFadeFrame:SetScript("OnUpdate", function(self, elapsed)
    local dt = math.min(elapsed or 0.016, 0.08)
    local anyEnabled = false
    local anyAnimating = false
    hoverPollAccum = hoverPollAccum + dt
    local doPoll = hoverPollAccum >= 0.04
    if doPoll then hoverPollAccum = 0 end

    local smooth = not QUI.db or not QUI.db.general or QUI.db.general.smoothUI ~= false
    local inSpeed = Style.IsSoft() and 16.0 or 19.0
    local outSpeed = Style.IsSoft() and 12.0 or 15.0
    local inCombat = (UnitAffectingCombat and UnitAffectingCombat("player")) or InCombatLockdown()
    local hasTarget = UnitExists and UnitExists("target")

    for _, entry in pairs(Style.hoverFadeEntries) do
        local enabled = entry.enabled and entry.enabled()
        if enabled then
            anyEnabled = true
            local combatShow = inCombat and entry.showInCombat and entry.showInCombat()
            local targetShow = hasTarget and entry.showOnTarget and entry.showOnTarget()
            local keep = (QUI.Movers and QUI.Movers.unlocked) or combatShow or targetShow or (entry.keep and entry.keep())
            if doPoll or entry.hovered == nil then
                local cursorOver = isEntryHovered(entry)
                entry.cursorHovered = cursorOver
                entry.hovered = keep or cursorOver
            elseif keep then
                entry.hovered = true
            end

            if entry.hovered then
                entry.leaveTimer = entry.cursorHovered and 0.20 or 0
                entry.targetAlpha = 1
            else
                entry.leaveTimer = math.max(0, (entry.leaveTimer or 0) - dt)
                if entry.leaveTimer <= 0 then
                    entry.targetAlpha = entry.hiddenAlpha or 0
                end
            end

            local cur = entry.alpha
            if cur == nil then cur = entry.targetAlpha or 0 end
            local target = entry.targetAlpha or 0
            local diff = target - cur

            if not smooth or math.abs(diff) <= 0.015 then
                if cur ~= target or entry.dirty then
                    entry.alpha = target
                    entry.dirty = false
                    applyEntryAlpha(entry, target)
                elseif doPoll then
                    -- Guard against Blizzard / third-party addons resetting SetAlpha(1) on events (e.g. target change)
                    applyEntryAlpha(entry, target)
                end
            else
                local speed = diff > 0 and inSpeed or outSpeed
                cur = cur + diff * math.min(1, dt * speed)
                entry.alpha = cur
                entry.dirty = false
                applyEntryAlpha(entry, cur)
                anyAnimating = true
            end
            entry.wasEnabled = true
        elseif entry.wasEnabled then
            entry.wasEnabled = false
            entry.alpha = 1
            entry.targetAlpha = 1
            entry.hovered = nil
            applyEntryAlpha(entry, 1)
        end
    end

    if not anyEnabled and not anyAnimating then
        self:Hide()
    end
end)

function Style.RegisterHoverFade(key, spec)
    if not key or not spec then return end
    local prev = Style.hoverFadeEntries[key]
    spec.key = key
    if prev then
        spec.alpha = prev.alpha
        spec.targetAlpha = prev.targetAlpha
        spec.leaveTimer = prev.leaveTimer
        spec.wasEnabled = prev.wasEnabled
    end
    spec.dirty = true
    Style.hoverFadeEntries[key] = spec
    Style.RefreshHoverFade()
end

function Style.RefreshHoverFade()
    local anyEnabled = false
    local inCombat = (UnitAffectingCombat and UnitAffectingCombat("player")) or InCombatLockdown()
    local hasTarget = UnitExists and UnitExists("target")
    for _, entry in pairs(Style.hoverFadeEntries) do
        local enabled = entry.enabled and entry.enabled()
        if enabled then
            anyEnabled = true
            entry.dirty = true
            local combatShow = inCombat and entry.showInCombat and entry.showInCombat()
            local targetShow = hasTarget and entry.showOnTarget and entry.showOnTarget()
            local keep = (QUI.Movers and QUI.Movers.unlocked) or combatShow or targetShow or (entry.keep and entry.keep())
            local cursorOver = isEntryHovered(entry)
            local hovered = keep or cursorOver
            entry.cursorHovered = cursorOver
            entry.hovered = hovered
            if not hovered and not cursorOver then entry.leaveTimer = 0 end
            entry.targetAlpha = hovered and 1 or (entry.hiddenAlpha or 0)
            if entry.alpha == nil or not entry.wasEnabled then
                entry.alpha = entry.targetAlpha
                applyEntryAlpha(entry, entry.alpha)
            end
            entry.wasEnabled = true
        elseif entry.wasEnabled then
            entry.wasEnabled = false
            entry.alpha = 1
            entry.targetAlpha = 1
            entry.hovered = nil
            applyEntryAlpha(entry, 1)
        end
    end
    if anyEnabled then
        Style.hoverFadeFrame:Show()
    else
        Style.hoverFadeFrame:Hide()
    end
end
QUI.On("PLAYER_REGEN_DISABLED", function() Style.RefreshHoverFade() end)
QUI.On("PLAYER_REGEN_ENABLED", function() Style.RefreshHoverFade() end)
QUI.On("PLAYER_TARGET_CHANGED", function() Style.RefreshHoverFade() end)

-- Helper to draw a crisp 7-piece anti-aliased rounded rectangle directly as Textures on a target frame
-- (ZERO child frames! Guarantees 100% native clickability and deterministic draw-layer order).
local function drawRoundTextures(owner, storeKey, drawLayer, inset, radius, topCol, botCol, alpha)
    local parts = owner[storeKey]
    if not parts then
        parts = {}
        for i = 1, 7 do
            local t = owner:CreateTexture(nil, drawLayer)
            t.quiOwned = true
            parts[i] = t
        end
        owner[storeKey] = parts
    end
    if not alpha or alpha <= 0.005 then
        for i = 1, 7 do parts[i]:Hide() end
        return
    end
    local w, h = owner:GetWidth() - inset * 2, owner:GetHeight() - inset * 2
    if w <= 1 or h <= 1 then
        for i = 1, 7 do parts[i]:Hide() end
        return
    end
    local r = math.min(radius, w / 2, h / 2)
    local n = math.max(1, math.min(16, math.floor(r / Style.Pixel(owner) + 0.5)))
    local bCol = botCol or topCol
    local positions = {
        {0, 0, r, r, 0, 1, 0, 1, topCol},
        {w - r, 0, r, r, 1, 0, 0, 1, topCol},
        {0, h - r, r, r, 0, 1, 1, 0, bCol},
        {w - r, h - r, r, r, 1, 0, 1, 0, bCol},
        {r, 0, w - 2 * r, h, 0, 1, 0, 1, nil},
        {0, r, r, h - 2 * r, 0, 1, 0, 1, nil},
        {w - r, r, r, h - 2 * r, 0, 1, 0, 1, nil},
    }
    for i, p in ipairs(positions) do
        local t = parts[i]
        t:ClearAllPoints()
        t:SetPoint("TOPLEFT", owner, "TOPLEFT", inset + p[1], -inset - p[2])
        t:SetSize(math.max(p[3], 0.01), math.max(p[4], 0.01))
        local file = i <= 4 and (QUI.media .. "ui-corner-" .. n .. ".tga") or Style.white
        if t.quiFile ~= file then t:SetTexture(file); t.quiFile = file end
        t:SetTexCoord(p[5], p[6], p[7], p[8])
        if p[9] then
            t:SetVertexColor(p[9][1], p[9][2], p[9][3], alpha)
        elseif botCol and t.SetGradientAlpha then
            t:SetVertexColor(1, 1, 1, 1)
            t:SetGradientAlpha("VERTICAL", bCol[1], bCol[2], bCol[3], alpha, topCol[1], topCol[2], topCol[3], alpha)
        else
            t:SetVertexColor(topCol[1], topCol[2], topCol[3], alpha)
        end
        if p[3] > 0.01 and p[4] > 0.01 then t:Show() else t:Hide() end
    end
end

local function hideRoundTextures(owner, storeKey)
    local parts = owner and owner[storeKey]
    if not parts then return end
    for i = 1, 7 do if parts[i] then parts[i]:Hide() end end
end

-- Helper to draw a crisp 7-piece anti-aliased rounded rectangle layer on a given child host frame.
local function drawRoundLayer(owner, storeKey, idx, hostLevel, inset, radius, topCol, botCol, alpha)
    owner[storeKey] = owner[storeKey] or {}
    local parts = owner[storeKey][idx]
    if not parts then
        parts = {}
        local host = CreateFrame("Frame", nil, owner)
        host:EnableMouse(false)
        host.quiOwned = true
        host.quiDecoration = idx
        parts.host = host
        for i = 1, 7 do
            local t = host:CreateTexture(nil, "BACKGROUND")
            t.quiOwned = true
            parts[i] = t
        end
        owner[storeKey][idx] = parts
    end
    parts.host:SetFrameLevel(math.max(0, hostLevel))
    parts.host:ClearAllPoints()
    parts.host:SetAllPoints(owner)
    if not alpha or alpha <= 0.005 then
        for i = 1, 7 do parts[i]:Hide() end
        return
    end
    local w, h = owner:GetWidth() - inset * 2, owner:GetHeight() - inset * 2
    if w <= 1 or h <= 1 then
        for i = 1, 7 do parts[i]:Hide() end
        return
    end
    local r = math.min(radius, w / 2, h / 2)
    local n = math.max(1, math.min(16, math.floor(r / Style.Pixel(owner) + 0.5)))
    local bCol = botCol or topCol
    local positions = {
        {0, 0, r, r, 0, 1, 0, 1, topCol},
        {w - r, 0, r, r, 1, 0, 0, 1, topCol},
        {0, h - r, r, r, 0, 1, 1, 0, bCol},
        {w - r, h - r, r, r, 1, 0, 1, 0, bCol},
        {r, 0, w - 2 * r, h, 0, 1, 0, 1, nil},
        {0, r, r, h - 2 * r, 0, 1, 0, 1, nil},
        {w - r, r, r, h - 2 * r, 0, 1, 0, 1, nil},
    }
    for i, p in ipairs(positions) do
        local t = parts[i]
        t:ClearAllPoints()
        t:SetPoint("TOPLEFT", owner, "TOPLEFT", inset + p[1], -inset - p[2])
        t:SetSize(math.max(p[3], 0.01), math.max(p[4], 0.01))
        local file = i <= 4 and (QUI.media .. "ui-corner-" .. n .. ".tga") or Style.white
        if t.quiFile ~= file then t:SetTexture(file); t.quiFile = file end
        t:SetTexCoord(p[5], p[6], p[7], p[8])
        if p[9] then
            t:SetVertexColor(p[9][1], p[9][2], p[9][3], alpha)
        elseif botCol and t.SetGradientAlpha then
            t:SetVertexColor(1, 1, 1, 1)
            t:SetGradientAlpha("VERTICAL", bCol[1], bCol[2], bCol[3], alpha, topCol[1], topCol[2], topCol[3], alpha)
        else
            t:SetVertexColor(topCol[1], topCol[2], topCol[3], alpha)
        end
        if p[3] > 0.01 and p[4] > 0.01 then t:Show() else t:Hide() end
    end
end

local function hideRoundLayers(owner, storeKey)
    local store = owner and owner[storeKey]
    if not store then return end
    for _, parts in pairs(store) do
        for i = 1, 7 do if parts[i] then parts[i]:Hide() end end
    end
end

function Style.SurfaceColor(opacity, kind)
    local th = Style.Theme()
    local glass = Style.IsGlass()
    local rgb = kind == "flat" and th.flatBg
        or kind == "button" and th.buttonBg
        or kind == "shell" and th.shellBg
        or kind == "deep" and th.deepBg
        or kind == "chat" and th.shellBg
        or th.panelBg
    local a = opacity or 0.85
    if glass and kind ~= "button" then
        if kind == "chat" then
            a = math.min(0.62, math.max(0.24, a * 0.86))
        elseif kind == "flat" then
            a = math.min(0.56, math.max(0.20, a * 0.68))
        else
            a = math.min(0.72, math.max(0.30, a * 0.76))
        end
    elseif kind == "chat" then
        a = math.min(0.86, math.max(0.32, a + (th.isSlate and 0.16 or 0.08)))
    elseif th.isSlate then
        if kind == "flat" then
            a = math.min(0.88, math.max(0.34, a + 0.10))
        else
            a = math.min(0.92, math.max(th.minOpacity, a + 0.06))
        end
    end
    return {rgb[1], rgb[2], rgb[3], a}
end

function Style.Font(role)
    local key = role == "number" and QUI.db.general.numberFont or QUI.db.general.font
    local files = { fira = "FiraSans-Medium.ttf", rubik = "Rubik-Bold.ttf", expressway = "ExpresswayFree.ttf" }
    return key == "game" and STANDARD_TEXT_FONT or QUI.media .. "fonts\\" .. (files[key] or files.fira)
end

function Style.Pixel(frame)
    return 1 / math.max(0.01, frame:GetEffectiveScale())
end

function Style.Snap(value, frame)
    local pixel = Style.Pixel(frame)
    return math.floor(value / pixel + 0.5) * pixel
end

function Style.EdgeColor()
    local c=QUI.db.general.accent
    local th=Style.Theme()
    if th.isWarm then
        return {0.42+c[1]*0.24,0.34+c[2]*0.20,0.27+c[3]*0.16,1}
    end
    if th.isSlate then
        return {0.32+c[1]*0.22,0.34+c[2]*0.22,0.40+c[3]*0.22,1}
    end
    return {0.22+c[1]*0.22,0.23+c[2]*0.22,0.27+c[3]*0.22,1}
end

-- Balanced architectural minimalism (golden middle):
--   Pure 1px vector geometry (no 3D slot bevel textures, no noise grain, no glossy sheens),
--   paired with clear tonal steps, crisp calibrated hairlines, and unmistakable QUI accents.
function Style.PaintPanel(panel,cfg)
    cfg=cfg or panel.quiPanelConfig()
    local parent=panel:GetParent()
    if parent:GetFrameLevel()<2 and (not InCombatLockdown() or not parent:IsProtected()) then parent:SetFrameLevel(2) end
    local below=math.max(1,parent:GetFrameLevel()-1)
    panel:SetFrameLevel(below)
    if panel.host then panel.host:SetFrameLevel(below) end

    local isMeter=panel.quiIsMeter==true
    local isMain=(panel.quiFinishOptions~=nil) and (not isMeter)
    local isButton=panel.quiIsButton==true
    local isGhost=panel.quiGhost==true
    local isTab=panel.quiIsTab==true
    local isInput=panel.quiIsInput==true
    local glass=Style.IsGlass()
    local soft=Style.IsSoft()
    local op=cfg.opacity or 0.76
    local isRecessed=(not isMain) and (not isMeter) and (not isButton) and (not isInput) and op <= 0.145
    local isCard=(not isMain) and (not isMeter) and (not isButton) and (not isInput) and op > 0.145 and op < 0.45
    local th=Style.Theme()
    local acc=QUI.db.general.accent
    local ec=Style.EdgeColor()
    local hovered=panel.quiHoverBorder==true
    local surfKind = isMain and "main" or isMeter and "meter" or isButton and "button" or isTab and "tab" or isInput and "input" or isRecessed and "recessed" or isCard and "card" or "card"
    local radius = Style.CornerRadius(surfKind)
    if radius >= 1 and parent:GetFrameLevel() < 6 and (not InCombatLockdown() or not parent:IsProtected()) then
        parent:SetFrameLevel(6)
        below = math.max(5, parent:GetFrameLevel() - 1)
        panel:SetFrameLevel(below)
        if panel.host then panel.host:SetFrameLevel(below) end
    end

    local bg, alpha
    if isGhost then
        if hovered then
            if panel.quiIsClose then
                bg = {0.88, 0.30, 0.34}; alpha = 0.34
            else
                bg = acc; alpha = 0.24
            end
        else
            bg = th.buttonBg; alpha = (panel.quiIsClose or panel.quiShowChrome) and (glass and 0.28 or 0.48) or 0
        end
    elseif isTab then
        if panel.quiTabActive then
            bg = th.buttonBg; alpha = glass and 0.76 or 0.92
        elseif hovered then
            bg = th.cardBg; alpha = glass and 0.56 or 0.80
        else
            bg = th.flatBg; alpha = glass and 0.32 or 0.62
        end
    elseif isButton then
        if hovered then
            bg = {
                math.min(1, th.buttonBg[1]*0.78 + acc[1]*0.26),
                math.min(1, th.buttonBg[2]*0.78 + acc[2]*0.26),
                math.min(1, th.buttonBg[3]*0.78 + acc[3]*0.26),
            }
            alpha = glass and 0.82 or 0.96
        elseif panel.quiPrimary then
            bg = {
                math.min(1, th.buttonBg[1]*0.76 + acc[1]*0.26),
                math.min(1, th.buttonBg[2]*0.76 + acc[2]*0.26),
                math.min(1, th.buttonBg[3]*0.76 + acc[3]*0.26),
            }
            alpha = glass and 0.76 or 0.94
        else
            bg = th.buttonBg
            alpha = glass and 0.62 or 0.90
        end
    elseif isInput then
        bg = th.deepBg
        alpha = glass and 0.50 or 0.84
    elseif isMeter then
        bg = th.shellBg
        alpha = glass and math.min(0.62, math.max(0.24, op * 0.86))
            or math.min(0.84, math.max(0.38, op + 0.16))
    elseif isMain then
        bg = th.panelBg
        alpha = glass and math.min(0.74, math.max(0.48, op * 0.80))
            or math.min(0.94, math.max(0.88, op + 0.10))
    elseif isRecessed then
        bg = th.flatBg
        alpha = glass and 0.36 or 0.72
    elseif isCard then
        bg = th.cardBg
        alpha = glass and 0.54 or 0.90
    else
        bg = th.panelBg
        alpha = glass and math.min(0.70, math.max(0.34, op * 0.78)) or math.min(0.92, math.max(0.56, op + 0.10))
    end

    local topMul, botMul = 1.05, 0.91
    if isRecessed or isInput then
        topMul, botMul = 0.88, 1.04
    elseif isButton then
        topMul, botMul = 1.09, 0.88
    elseif isMain then
        topMul, botMul = 1.07, 0.87
    elseif isCard or isTab then
        topMul, botMul = 1.06, 0.90
    elseif isMeter then
        topMul, botMul = 1.04, 0.93
    end
    if soft and alpha > 0.005 and not isGhost then
        alpha = isMain and math.min(0.90, math.max(0.78, alpha * 0.95))
            or isRecessed and math.min(0.66, alpha * 0.90)
            or math.min(0.92, alpha * 0.95)
    end

    local px = Style.Pixel(panel)
    local stroke = math.max(px, Style.Snap(1, panel))

    -- Compute calibrated hairline border color & opacity
    local er, eg, eb, ea = ec[1], ec[2], ec[3], 0
    if isGhost then
        if hovered then
            if panel.quiIsClose then er, eg, eb, ea = 0.94, 0.38, 0.42, 0.85
            else er, eg, eb, ea = acc[1], acc[2], acc[3], 0.75 end
        elseif panel.quiIsClose or panel.quiShowChrome then
            ea = glass and 0.30 or 0.48
        end
    elseif isTab then
        if panel.quiTabActive then
            er, eg, eb, ea = acc[1]*0.55 + ec[1]*0.45, acc[2]*0.55 + ec[2]*0.45, acc[3]*0.55 + ec[3]*0.45, glass and 0.65 or 0.85
        elseif hovered then
            er, eg, eb, ea = acc[1], acc[2], acc[3], 0.65
        else
            ea = glass and 0.24 or 0.38
        end
    elseif isButton then
        if hovered then
            er, eg, eb, ea = acc[1], acc[2], acc[3], 0.95
        elseif panel.quiPrimary then
            er, eg, eb, ea = acc[1], acc[2], acc[3], 0.72
        else
            ea = glass and 0.46 or 0.68
        end
    elseif isInput then
        if hovered then
            er, eg, eb, ea = acc[1], acc[2], acc[3], 0.90
        else
            ea = glass and 0.38 or 0.56
        end
    elseif isMeter then
        ea = glass and 0.34 or 0.50
    elseif isMain then
        ea = glass and 0.58 or 0.82
    elseif isRecessed then
        ea = glass and 0.22 or 0.36
    elseif isCard then
        if hovered then
            er, eg, eb, ea = acc[1], acc[2], acc[3], 0.82
        else
            ea = glass and 0.34 or 0.52
        end
    else
        ea = glass and 0.34 or 0.52
    end
    if soft and not hovered and ea > 0 then
        ea = ea * (isMain and 0.58 or 0.52)
    end

    if radius >= 1 then
        if panel.bg then panel.bg:Hide() end
        if panel.quiTopRim then panel.quiTopRim:Hide() end
        if panel.quiDropShadow then panel.quiDropShadow:Hide() end
        if panel.quiDropOuter then panel.quiDropOuter:Hide() end
        if panel.edges then for i = 1, 4 do panel.edges[i]:Hide() end end
        local shScale = QUI.db.general.shadow or 0.35
        if isMain then
            drawRoundLayer(panel, "quiPanelRounds", 1, below - 4, soft and -5 or -3, radius + (soft and 5 or 3), {0, 0, 0}, nil, shScale * (soft and 0.28 or 0.24))
            drawRoundLayer(panel, "quiPanelRounds", 2, below - 3, soft and -2 or -1, radius + (soft and 2 or 1), {0, 0, 0}, nil, shScale * (soft and 0.52 or 0.48))
        else
            drawRoundLayer(panel, "quiPanelRounds", 1, below - 4, 0, 1, {0, 0, 0}, nil, 0)
            drawRoundLayer(panel, "quiPanelRounds", 2, below - 3, 0, 1, {0, 0, 0}, nil, 0)
        end
        drawRoundLayer(panel, "quiPanelRounds", 3, below - 2, 0, radius, {er, eg, eb}, nil, ea)
        if alpha > 0.005 then
            local topC = {math.min(1, bg[1] * topMul), math.min(1, bg[2] * topMul), math.min(1, bg[3] * topMul)}
            local botC = {math.min(1, bg[1] * botMul), math.min(1, bg[2] * botMul), math.min(1, bg[3] * botMul)}
            drawRoundLayer(panel, "quiPanelRounds", 4, below - 1, stroke, math.max(1, radius - stroke), topC, botC, alpha)
        else
            drawRoundLayer(panel, "quiPanelRounds", 4, below - 1, stroke, 1, bg, nil, 0)
        end
        if panel.host then panel.host:SetFrameLevel(below) end
    else
        hideRoundLayers(panel, "quiPanelRounds")
        if panel.bg then
            if alpha > 0.005 then
                panel.bg:SetVertexColor(1, 1, 1, 1)
                panel.bg:SetGradientAlpha("VERTICAL",
                    math.min(1, bg[1] * botMul), math.min(1, bg[2] * botMul), math.min(1, bg[3] * botMul), alpha,
                    math.min(1, bg[1] * topMul), math.min(1, bg[2] * topMul), math.min(1, bg[3] * topMul), alpha)
                panel.bg:Show()
            else
                panel.bg:Hide()
            end
        end

        if not panel.quiTopRim then
            local rim = panel.host:CreateTexture(nil, "ARTWORK"); rim.quiOwned = true; rim:SetTexture(Style.white)
            panel.quiTopRim = rim
        end
        local rim = panel.quiTopRim
        if alpha > 0.005 and not isGhost then
            rim:ClearAllPoints()
            rim:SetPoint("TOPLEFT", panel, "TOPLEFT", stroke, -stroke)
            rim:SetPoint("TOPRIGHT", panel, "TOPRIGHT", -stroke, -stroke)
            rim:SetHeight(stroke)
            if isRecessed or isInput then
                rim:SetVertexColor(0, 0, 0, glass and 0.18 or 0.30)
            else
                local lr, lg, lb = th.isWarm and 1.0 or 0.94, th.isWarm and 0.94 or 0.96, th.isWarm and 0.84 or 1.0
                local la = isButton and (glass and 0.09 or 0.13)
                    or isMain and (glass and 0.06 or 0.09)
                    or (glass and 0.05 or 0.08)
                rim:SetVertexColor(lr, lg, lb, la)
            end
            rim:Show()
        else
            rim:Hide()
        end

        if isMain then
            if not panel.quiDropShadow then
                local sh = panel.host:CreateTexture(nil, "BACKGROUND"); sh.quiOwned = true; sh:SetTexture(Style.white)
                panel.quiDropShadow = sh
            end
            if not panel.quiDropOuter then
                local sh2 = panel.host:CreateTexture(nil, "BACKGROUND"); sh2.quiOwned = true; sh2:SetTexture(Style.white)
                panel.quiDropOuter = sh2
            end
            local sh = panel.quiDropShadow
            sh:ClearAllPoints(); sh:SetPoint("TOPLEFT", panel, "TOPLEFT", -1, 1); sh:SetPoint("BOTTOMRIGHT", panel, "BOTTOMRIGHT", 1, -1)
            sh:SetVertexColor(0, 0, 0, glass and 0.34 or 0.52); sh:Show()
            local sh2 = panel.quiDropOuter
            sh2:ClearAllPoints(); sh2:SetPoint("TOPLEFT", panel, "TOPLEFT", -3, 3); sh2:SetPoint("BOTTOMRIGHT", panel, "BOTTOMRIGHT", 3, -3)
            sh2:SetVertexColor(0, 0, 0, glass and 0.16 or 0.26); sh2:Show()
        else
            if panel.quiDropShadow then panel.quiDropShadow:Hide() end
            if panel.quiDropOuter then panel.quiDropOuter:Hide() end
        end

        local edges = panel.edges
        if edges then
            edges[1]:SetHeight(stroke); edges[2]:SetHeight(stroke)
            edges[3]:SetWidth(stroke);  edges[4]:SetWidth(stroke)
            for i = 1, 4 do
                if ea > 0.005 then
                    edges[i]:SetVertexColor(er, eg, eb, ea)
                    edges[i]:Show()
                else
                    edges[i]:Hide()
                end
            end
        end
    end

    panel.quiResolvedBorder = 1
    if panel.quiFinishOptions then Style.PaintFinish(panel, cfg) end
end

function Style.PaintFinish(panel,cfg)
    local options=panel.quiFinishOptions;local fx=panel.quiFinish
    if not fx then
        local host = panel.host or (panel.quiRoundParts and panel.quiRoundParts[3] and panel.quiRoundParts[3].host)
        if not host then return end
        fx={};panel.quiFinish=fx
        for _,key in ipairs({"header","accentTop","accentSide","headerLine","glintLeft","glintRight","divider","glow","crest"}) do
            fx[key]=host:CreateTexture(nil,"ARTWORK");fx[key].quiOwned=true
        end
        for _,key in ipairs({"header","accentTop","accentSide","headerLine","glintLeft","glintRight","divider"}) do fx[key]:SetTexture(Style.white) end
        fx.glow:SetTexture(QUI.media.."crest-glow.tga")
    end
    cfg=cfg or (panel.quiPanelConfig and panel.quiPanelConfig()) or {opacity=1}
    if not options.enabled then for _,t in pairs(fx) do t:Hide() end;return end
    local w,h=panel:GetWidth(),panel:GetHeight()
    local accent=options.color or QUI.db.general.accent
    local th=Style.Theme()
    local ec=Style.EdgeColor()
    local glass=Style.IsGlass()
    local function rect(t,x,y,width,height)
        t:ClearAllPoints();t:SetPoint("TOPLEFT",panel,"TOPLEFT",x,-y);t:SetSize(math.max(.01,width),math.max(.01,height));t:Show()
    end

    if options.hero then
        fx.header:Hide();fx.accentTop:Hide();fx.accentSide:Hide();fx.headerLine:Hide();fx.glintLeft:Hide();fx.glintRight:Hide();fx.divider:Hide()
        local n=math.min(w-16,h-16)
        rect(fx.glow,(w-n)/2,(h-n)/2,n,n);fx.glow:SetVertexColor(accent[1],accent[2],accent[3],.16)
        if options.crest then rect(fx.crest,(w-n*.68)/2,(h-n*.68)/2,n*.68,n*.68);fx.crest:SetTexture(options.crest);fx.crest:SetVertexColor(1,1,1,.06) else fx.crest:Hide() end
        return
    end

    fx.glow:Hide();fx.crest:Hide()

    -- Clean structured header band (subtle tonal anchor + soft accent tint, NOT pitch black)
    local hh = math.min(options.headerHeight or 40, h - 4)
    local rInset = math.min(6, math.floor(Style.CornerRadius("main") * 0.55))
    local soft = Style.IsSoft()
    if options.glint ~= false then
        rect(fx.header, 1 + rInset, 1, math.max(1, w - 2 - rInset * 2), hh)
        local hr = th.flatBg[1]*0.86 + accent[1]*0.14
        local hg = th.flatBg[2]*0.86 + accent[2]*0.14
        local hb = th.flatBg[3]*0.86 + accent[3]*0.14
        fx.header:SetVertexColor(hr, hg, hb, glass and 0.45 or (soft and 0.54 or 0.78))

        -- Signature QUI accent marks: crisp 2px top accent bar + left header accent notch
        local sweepW = math.min(260, math.max(80, w * 0.45))
        rect(fx.accentTop, 1 + rInset, 1, math.max(1, sweepW - rInset), 2)
        fx.accentTop:SetGradientAlpha("HORIZONTAL", accent[1], accent[2], accent[3], soft and 0.82 or 1.0, accent[1], accent[2], accent[3], 0.0)
        rect(fx.accentSide, 1 + math.max(0, rInset - 2), 9, 2, math.min(22, math.max(12, hh - 18)))
        fx.accentSide:SetVertexColor(accent[1], accent[2], accent[3], soft and 0.85 or 0.95)

        -- Full crisp 1px header divider + centered luminous accent highlight
        local lineY = options.glintY or hh
        rect(fx.headerLine, 1 + rInset, lineY, math.max(1, w - 2 - rInset * 2), 1)
        fx.headerLine:SetVertexColor(ec[1], ec[2], ec[3], glass and 0.36 or (soft and 0.34 or 0.56))
        local gLen = math.min(140, math.max(44, (w - 24) * 0.34))
        rect(fx.glintLeft, w/2 - gLen, lineY, gLen, 1)
        rect(fx.glintRight, w/2, lineY, gLen, 1)
        fx.glintLeft:SetGradientAlpha("HORIZONTAL", accent[1], accent[2], accent[3], 0, accent[1], accent[2], accent[3], soft and 0.70 or 0.85)
        fx.glintRight:SetGradientAlpha("HORIZONTAL", accent[1], accent[2], accent[3], soft and 0.70 or 0.85, accent[1], accent[2], accent[3], 0)
    else
        fx.header:Hide(); fx.accentTop:Hide(); fx.accentSide:Hide()
        fx.headerLine:Hide(); fx.glintLeft:Hide(); fx.glintRight:Hide()
    end

    if options.divider then
        rect(fx.divider, options.divider, 60, 1, math.max(1, h - 80))
        fx.divider:SetVertexColor(ec[1], ec[2], ec[3], glass and 0.28 or 0.42)
    else
        fx.divider:Hide()
    end
end

function Style.FinishPanel(panel,options)
    if not panel then return end
    panel.quiFinishOptions=options
    if options and options.enabled and not options.hero then
        local target = panel.quiLightPanel and panel:GetParent() or panel
        if target then Style.BindSmoothShow(target) end
    end
    if panel.quiLightPanel then Style.PaintPanel(panel) else Style.Paint(panel) end
end

function Style.LightPanel(owner,config)
    local panel=CreateFrame("Frame",nil,owner);panel.quiLightPanel=true;panel.quiPanelConfig=config
    panel:EnableMouse(false);panel:SetAllPoints(owner)
    local host=CreateFrame("Frame",nil,panel);host.quiLightPanel=true;host:EnableMouse(false);host:SetAllPoints(panel)
    panel.host=host
    local bg=host:CreateTexture(nil,"BACKGROUND");bg.quiOwned=true;bg:SetTexture(Style.white);bg:SetAllPoints(host)
    panel.bg=bg
    local top=host:CreateTexture(nil,"BORDER");top.quiOwned=true;top:SetTexture(Style.white);top:SetPoint("TOPLEFT",host,"TOPLEFT",0,0);top:SetPoint("TOPRIGHT",host,"TOPRIGHT",0,0)
    local bot=host:CreateTexture(nil,"BORDER");bot.quiOwned=true;bot:SetTexture(Style.white);bot:SetPoint("BOTTOMLEFT",host,"BOTTOMLEFT",0,0);bot:SetPoint("BOTTOMRIGHT",host,"BOTTOMRIGHT",0,0)
    local left=host:CreateTexture(nil,"BORDER");left.quiOwned=true;left:SetTexture(Style.white);left:SetPoint("TOPLEFT",host,"TOPLEFT",0,0);left:SetPoint("BOTTOMLEFT",host,"BOTTOMLEFT",0,0)
    local right=host:CreateTexture(nil,"BORDER");right.quiOwned=true;right:SetTexture(Style.white);right:SetPoint("TOPRIGHT",host,"TOPRIGHT",0,0);right:SetPoint("BOTTOMRIGHT",host,"BOTTOMRIGHT",0,0)
    panel.edges={top,bot,left,right}
    panel:HookScript("OnSizeChanged",function(self) if QUI.ready then QUI.Call(Style.PaintPanel,self) end end)
    table.insert(Style.panels,panel)
    return panel
end

-- Scroll-safe direct-texture card surface (renders on BACKGROUND/BORDER of the frame itself,
-- so it can NEVER cover FontStrings, Icons, or child Stat/Row frames inside ScrollFrames).
function Style.PaintCard(frame, opts)
    if not frame then return end
    opts = opts or {}
    local card = frame.quiDirectCard
    if not card then
        card = { edges = {} }
        local bg = frame:CreateTexture(nil, "BACKGROUND")
        bg:SetTexture(Style.white); bg.quiOwned = true; bg.quiCharacterOwned = true
        card.bg = bg
        for i = 1, 4 do
            local e = frame:CreateTexture(nil, "BORDER")
            e:SetTexture(Style.white); e.quiOwned = true; e.quiCharacterOwned = true
            card.edges[i] = e
        end
        local bar = frame:CreateTexture(nil, "ARTWORK")
        bar:SetTexture(Style.white); bar.quiOwned = true; bar.quiCharacterOwned = true
        card.bar = bar
        local topRim = frame:CreateTexture(nil, "ARTWORK")
        topRim:SetTexture(Style.white); topRim.quiOwned = true; topRim.quiCharacterOwned = true
        card.topRim = topRim
        frame.quiDirectCard = card
    end
    local ix = opts.insetX or 0
    local iy = opts.insetY or 0
    local px = Style.Pixel(frame)
    local stroke = math.max(px, Style.Snap(1, frame))
    local bg = card.bg
    bg:ClearAllPoints()
    bg:SetPoint("TOPLEFT", frame, "TOPLEFT", ix, -iy)
    bg:SetPoint("BOTTOMRIGHT", frame, "BOTTOMRIGHT", -ix, iy)

    local e = card.edges
    e[1]:ClearAllPoints(); e[1]:SetPoint("TOPLEFT", bg, "TOPLEFT", 0, 0); e[1]:SetPoint("TOPRIGHT", bg, "TOPRIGHT", 0, 0); e[1]:SetHeight(stroke)
    e[2]:ClearAllPoints(); e[2]:SetPoint("BOTTOMLEFT", bg, "BOTTOMLEFT", 0, 0); e[2]:SetPoint("BOTTOMRIGHT", bg, "BOTTOMRIGHT", 0, 0); e[2]:SetHeight(stroke)
    e[3]:ClearAllPoints(); e[3]:SetPoint("TOPLEFT", bg, "TOPLEFT", 0, 0); e[3]:SetPoint("BOTTOMLEFT", bg, "BOTTOMLEFT", 0, 0); e[3]:SetWidth(stroke)
    e[4]:ClearAllPoints(); e[4]:SetPoint("TOPRIGHT", bg, "TOPRIGHT", 0, 0); e[4]:SetPoint("BOTTOMRIGHT", bg, "BOTTOMRIGHT", 0, 0); e[4]:SetWidth(stroke)

    local th = Style.Theme()
    local acc = QUI.db.general.accent
    local ec = Style.EdgeColor()
    local glass = Style.IsGlass()
    local selected = opts.selected == true
    local hovered = opts.hovered == true

    local r, g, b, a
    if selected then
        r = th.cardBg[1] * 0.72 + acc[1] * 0.28
        g = th.cardBg[2] * 0.72 + acc[2] * 0.28
        b = th.cardBg[3] * 0.72 + acc[3] * 0.28
        a = glass and 0.72 or 0.94
    elseif hovered then
        r = th.buttonBg[1] * 0.84 + acc[1] * 0.16
        g = th.buttonBg[2] * 0.84 + acc[2] * 0.16
        b = th.buttonBg[3] * 0.84 + acc[3] * 0.16
        a = glass and 0.64 or 0.92
    else
        r, g, b = th.cardBg[1], th.cardBg[2], th.cardBg[3]
        a = glass and 0.52 or 0.88
    end
    bg:SetVertexColor(1, 1, 1, 1)
    bg:SetGradientAlpha("VERTICAL",
        math.min(1, r * 0.90), math.min(1, g * 0.90), math.min(1, b * 0.90), a,
        math.min(1, r * 1.07), math.min(1, g * 1.07), math.min(1, b * 1.07), a)
    bg:Show()

    if card.topRim then
        local lr, lg, lb = th.isWarm and 1.0 or 0.94, th.isWarm and 0.94 or 0.96, th.isWarm and 0.84 or 1.0
        card.topRim:ClearAllPoints()
        card.topRim:SetPoint("TOPLEFT", bg, "TOPLEFT", stroke, -stroke)
        card.topRim:SetPoint("TOPRIGHT", bg, "TOPRIGHT", -stroke, -stroke)
        card.topRim:SetHeight(stroke)
        card.topRim:SetVertexColor(lr, lg, lb, glass and 0.06 or 0.10)
        card.topRim:Show()
    end

    local er, eg, eb, ea
    if selected then
        er, eg, eb, ea = acc[1], acc[2], acc[3], 0.95
    elseif hovered then
        er, eg, eb, ea = acc[1], acc[2], acc[3], 0.78
    else
        er, eg, eb, ea = ec[1], ec[2], ec[3], glass and 0.36 or 0.54
    end
    for i = 1, 4 do
        e[i]:SetVertexColor(er, eg, eb, ea)
        e[i]:Show()
    end

    if selected or opts.accentBar then
        card.bar:ClearAllPoints()
        card.bar:SetPoint("TOPLEFT", bg, "TOPLEFT", 0, -1)
        card.bar:SetPoint("BOTTOMLEFT", bg, "BOTTOMLEFT", 0, 1)
        card.bar:SetWidth(3)
        card.bar:SetVertexColor(acc[1], acc[2], acc[3], selected and 1.0 or 0.65)
        card.bar:Show()
    else
        card.bar:Hide()
    end
    return card
end

function Style.HideCard(frame)
    local card = frame and frame.quiDirectCard
    if not card then return end
    card.bg:Hide()
    for i = 1, 4 do card.edges[i]:Hide() end
    card.bar:Hide()
    if card.topRim then card.topRim:Hide() end
end

function Style.Refresh()
    local general = QUI.db.general
    local th = Style.Theme()
    Style.font = Style.Font()
    for _, entry in ipairs(Style.texts) do
        entry.text:SetFont(Style.Font(entry.role), entry.size or general.fontSize, entry.flags or "")
        if not entry.preserveColor then
            entry.text:SetTextColor(th.text[1], th.text[2], th.text[3])
        end
        entry.text:SetShadowColor(0, 0, 0, th.shadow)
    end
    for _, frame in ipairs(Style.shells) do Style.Paint(frame) end
    for _, panel in ipairs(Style.panels) do if panel:IsShown() then Style.PaintPanel(panel) end end
    for _, btn in ipairs(Style.buttons) do Style.PaintButton(btn) end
    if QUI.Chat and QUI.Chat.Layout then QUI.Chat.Layout() end
    if QUI.Meters and QUI.Meters.Refresh then QUI.Meters.Refresh() end
    if QUI.Arena and QUI.Arena.Refresh then QUI.Arena.Refresh() end
    if QUI.Options and QUI.Options.RefreshTheme then QUI.Options.RefreshTheme() end
    if not general.smoothBars then
        for bar in pairs(Style.animated) do bar.displayValue = bar.value; bar:Draw() end
        Style.animated = {}
    end
end

function Style.Soften(r, g, b)
    local cfg = QUI.db.general
    local s, brightness = cfg.softness, cfg.brightness
    return (r * (1 - s) + s * 0.5) * brightness,
        (g * (1 - s) + s * 0.5) * brightness, (b * (1 - s) + s * 0.5) * brightness
end

function Style.Color(unit)
    if UnitIsPlayer(unit) then
        local _, class = UnitClass(unit)
        local c = RAID_CLASS_COLORS[class]
        if c then return Style.Soften(c.r, c.g, c.b) end
    end
    local reaction = UnitReaction(unit, "player") or 5
    if reaction <= 3 then return Style.Soften(1, 0.35, 0.28) end
    if reaction == 4 then return Style.Soften(1, 0.92, 0.4) end
    return Style.Soften(0.55, 0.95, 0.45)
end

function Style.DressText(text, size)
    local th = Style.Theme()
    text:SetFont(Style.font, size or QUI.db.general.fontSize, "")
    text:SetTextColor(th.text[1], th.text[2], th.text[3])
    text:SetShadowColor(0, 0, 0, th.shadow)
    text:SetShadowOffset(1, -1)
    local entry = {text = text, size = size}
    table.insert(Style.texts, entry)
    Style.textEntries[text] = entry
    return text
end

function Style.Text(parent, size, align)
    local text = Style.DressText(parent:CreateFontString(nil, "OVERLAY"), size)
    text:SetJustifyH(align or "LEFT")
    return text
end

function Style.HideRound(frame)
    for _, parts in ipairs(frame.quiRoundParts or {}) do for _, texture in ipairs(parts) do texture:Hide() end end
end

function Style.ShowRound(frame)
    for _,parts in ipairs(frame.quiRoundParts or {}) do
        for _,texture in ipairs(parts) do if texture.quiVisible then texture:Show() else texture:Hide() end end
    end
end

local function roundRect(frame, index, inset, radius, color)
    frame.quiRoundParts=frame.quiRoundParts or {}
    local parts=frame.quiRoundParts[index]
    if not parts then
        parts={}
        -- 3.3.5 must not rely on modern texture sublevels. Give each complete
        -- silhouette a separate frame below the original widget's content.
        local host=CreateFrame("Frame",nil,frame)
        host:EnableMouse(false);host.quiDecoration=index;parts.host=host
        for i=1,7 do
            local t=host:CreateTexture(nil,"BACKGROUND")
            t.quiOwned=true;parts[i]=t
        end
        frame.quiRoundParts[index]=parts
    end
    parts.host:SetFrameLevel(math.max(0,frame:GetFrameLevel()-4+index))
    parts.host:ClearAllPoints();parts.host:SetAllPoints(frame)
    local w,h=frame:GetWidth()-inset*2,frame:GetHeight()-inset*2
    local r=math.min(radius,w/2,h/2)
    if w<=0 or h<=0 then for _,t in ipairs(parts) do t:Hide() end;return end
    local n=math.max(1,math.min(16,math.floor(r/Style.Pixel(frame)+0.5)))
    local positions={{0,0,r,r,0,1,0,1},{w-r,0,r,r,1,0,0,1},
        {0,h-r,r,r,0,1,1,0},{w-r,h-r,r,r,1,0,1,0},
        {r,0,w-2*r,h},{0,r,r,h-2*r},{w-r,r,r,h-2*r}}
    for i,p in ipairs(positions) do
        local t=parts[i]
        t:ClearAllPoints();t:SetPoint("TOPLEFT",frame,"TOPLEFT",inset+p[1],-inset-p[2])
        t:SetSize(math.max(p[3],0.01),math.max(p[4],0.01))
        local file = i <= 4 and (QUI.media .. "ui-corner-" .. n .. ".tga") or Style.white
        if t.quiFile ~= file then t:SetTexture(file); t.quiFile = file end
        t:SetTexCoord(p[5] or 0,p[6] or 1,p[7] or 0,p[8] or 1)
        t:SetVertexColor(unpack(color))
        t.quiVisible=p[3]>0 and p[4]>0
        if t.quiVisible then t:Show() else t:Hide() end
    end
end

function Style.Paint(frame)
    if frame.quiAngular or frame.quiEnabled==false then Style.HideRound(frame);return end
    local cfg=QUI.db.general
    if frame:GetFrameLevel()<4 then frame:SetFrameLevel(4) end
    local border=type(frame.quiBorder)=="function" and frame.quiBorder() or frame.quiBorder or cfg.border
    border=math.max(Style.Pixel(frame),Style.Snap(border,frame))
    frame.quiResolvedBorder=border
    local radius = Style.CornerRadius("shell")
    if radius <= 0 then radius = frame.quiCorner or 5 end
    local th=Style.Theme()
    local glass=Style.IsGlass()
    local soft=Style.IsSoft()
    local baseBg=frame.quiIsButton and th.buttonBg or th.shellBg
    local opacity
    if glass and not frame.quiIsButton then
        opacity=math.min(0.76,math.max(0.42,cfg.opacity*0.78))
    elseif soft and not frame.quiIsButton then
        opacity=math.min(0.90,math.max(0.76,cfg.opacity*0.92))
    else
        opacity=th.isSlate and math.min(0.97,math.max(th.minOpacity,cfg.opacity+0.04)) or cfg.opacity
    end
    local background=type(frame.quiBackground)=="function" and frame.quiBackground() or frame.quiBackground or {baseBg[1],baseBg[2],baseBg[3],opacity}
    local ec = frame.quiBorderTint or Style.EdgeColor()
    local edgeCol = {ec[1], ec[2], ec[3], (ec[4] or 1) * (glass and 0.62 or (soft and 0.56 or 0.88))}
    frame:SetBackdrop(nil)
    roundRect(frame,1,soft and -4 or -2,radius+(soft and 4 or 2),{0,0,0,cfg.shadow*(soft and 0.40 or 0.34)})
    roundRect(frame,2,0,radius,edgeCol)
    roundRect(frame,3,border,math.max(0.01,radius-border),background)
    if frame.quiTextHost then frame.quiTextHost:SetFrameLevel(frame:GetFrameLevel()+1) end
    if frame.quiFinishOptions then Style.PaintFinish(frame,{opacity=background[4]}) end
end

function Style.LiftContent(frame)
    if frame:GetFrameLevel()<8 then frame:SetFrameLevel(8) end
end

function Style.BorderColor(frame,r,g,b,a)
    frame.quiBorderTint={r,g,b,a or 1};Style.Paint(frame)
end

function Style.SetTextSize(text, size, role)
    text:SetFont(Style.Font(role), size, "")
    if Style.textEntries[text] then
        Style.textEntries[text].size, Style.textEntries[text].role = size, role
    end
end

local gradients = {
    WARRIOR = {{0.35, 0.16, 0.08}, {0.90, 0.70, 0.45}},
    PALADIN = {{0.60, 0.12, 0.35}, {1, 0.72, 0.85}},
    HUNTER = {{0.22, 0.38, 0.10}, {0.75, 1, 0.45}},
    ROGUE = {{0.70, 0.40, 0}, {1, 0.95, 0.40}},
    PRIEST = {{0.45, 0.45, 0.50}, {0.98, 0.98, 1}},
    SHAMAN = {{0, 0.12, 0.40}, {0.25, 0.65, 1}},
    MAGE = {{0.02, 0.22, 0.50}, {0.60, 0.92, 1}},
    WARLOCK = {{0.22, 0.14, 0.42}, {0.78, 0.55, 0.95}},
    DRUID = {{0.55, 0.10, 0}, {1, 0.70, 0.20}},
    DEATHKNIGHT = {{0.35, 0.03, 0.08}, {1, 0.30, 0.35}},
    MONK = {{0.00, 0.42, 0.25}, {0.00, 1.00, 0.59}},
    friendly = {{0.10, 0.40, 0.12}, {0.55, 0.95, 0.45}},
    neutral = {{0.65, 0.42, 0}, {1, 0.92, 0.40}},
    hostile = {{0.42, 0.04, 0.04}, {1, 0.35, 0.28}},
}

function Style.Gradient(unit, sampleClass)
    local _, class = UnitClass(unit)
    local reaction = UnitReaction(unit, "player") or 5
    local key = sampleClass or (UnitIsPlayer(unit) and class) or
        (reaction <= 3 and "hostile" or reaction == 4 and "neutral" or "friendly")
    local pair = gradients[key] or gradients.friendly
    return {Style.Soften(unpack(pair[1]))}, {Style.Soften(unpack(pair[2]))}
end

local function blend(a, b, f)
    return a[1] + (b[1] - a[1]) * f, a[2] + (b[2] - a[2]) * f,
        a[3] + (b[3] - a[3]) * f
end

-- Two texture pieces make a slanted quad. No runtime masks or pixel strips.
function Style.Shape(parent, bar)
    local shape = CreateFrame("Frame", nil, parent)
    shape:EnableMouse(false)
    shape.center = shape:CreateTexture(nil, "ARTWORK")
    shape.center:SetTexture(bar and QUI.media .. "bar-center.tga" or Style.white)
    shape.cap = shape:CreateTexture(nil, "ARTWORK")
    shape.left = shape:CreateTexture(nil, "ARTWORK")
    shape.right = shape:CreateTexture(nil, "ARTWORK")
    shape.kind = bar and "bar" or "solid"
    return shape
end

local curveSizes = {8,10,12,16,20,24,28,32,40,48,56,64,80,96,128,160,192}
local drawA, drawB = {0, 0, 0}, {0, 0, 0}

function Style.DrawShape(shape, width, height, cut, side, lo, hi, alpha)
    local pixel = Style.Pixel(shape)
    width, height = math.max(Style.Snap(width, shape), pixel), math.max(Style.Snap(height, shape), pixel)
    cut = side and math.min(Style.Snap(cut, shape), width) or 0
    shape:SetSize(width, height)
    if QUI.db.general.rounded then
        local physical = height / pixel
        local size = curveSizes[1]
        for i = 2, #curveSizes do
            local n = curveSizes[i]
            if math.abs(n - physical) < math.abs(size - physical) then size = n end
        end
        local left = math.max(pixel, Style.Snap(height * 0.18 + (side == "left" and cut or 0), shape))
        local right = math.max(pixel, Style.Snap(height * 0.18 + (side == "right" and cut or 0), shape))
        if left + right > width then
            local ratio = width / (left + right)
            left, right = left * ratio, right * ratio
        end
        shape.cap:Hide()
        drawA[1], drawA[2], drawA[3] = blend(lo, hi, left / width)
        drawB[1], drawB[2], drawB[3] = blend(lo, hi, 1 - right / width)
        local function apply(tex, x, span, low, high, prefix)
            tex:ClearAllPoints()
            tex:SetPoint("TOPLEFT", shape, "TOPLEFT", x, 0)
            tex:SetSize(math.max(span, 0.01), height)
            if prefix then
                local file = QUI.media .. "curves\\" .. prefix .. "-" .. shape.kind .. "-" .. size .. ".tga"
                if tex.quiFile ~= file then tex:SetTexture(file); tex.quiFile = file end
            end
            tex:SetGradientAlpha("HORIZONTAL", low[1], low[2], low[3], alpha, high[1], high[2], high[3], alpha)
            if span > 0.01 then tex:Show() else tex:Hide() end
        end
        apply(shape.left, 0, left, lo, drawA, "left-" .. (side == "left" and "slant" or "round"))
        apply(shape.center, left, width - left - right, drawA, drawB)
        apply(shape.right, width - right, right, drawB, hi, "right-" .. (side == "right" and "slant" or "round"))
        return
    end
    shape.left:Hide()
    shape.right:Hide()
    local body = width - cut
    shape.center:ClearAllPoints()
    shape.cap:ClearAllPoints()
    shape.center:SetPoint("TOPLEFT", shape, "TOPLEFT", side == "left" and cut or 0, 0)
    shape.center:SetSize(math.max(body, 0.01), height)
    shape.cap:SetSize(math.max(cut, 0.01), height)
    shape.cap:SetPoint("TOPLEFT", shape, "TOPLEFT", side == "left" and 0 or body, 0)
    if cut > 0 then
        local size = math.max(1, math.min(48, math.floor(cut / pixel + 0.5)))
        local file = QUI.media .. "caps\\" .. side .. "-" .. shape.kind .. "-" .. size .. ".tga"
        if shape.cap.quiFile ~= file then shape.cap:SetTexture(file); shape.cap.quiFile = file end
        shape.cap:Show()
    else shape.cap:Hide() end
    if body > 0 then shape.center:Show() else shape.center:Hide() end
    local split = (side == "left" and cut or body) / width
    local r, g, b = blend(lo, hi, split)
    if side == "left" then
        shape.cap:SetGradientAlpha("HORIZONTAL", lo[1], lo[2], lo[3], alpha, r, g, b, alpha)
        shape.center:SetGradientAlpha("HORIZONTAL", r, g, b, alpha, hi[1], hi[2], hi[3], alpha)
    else
        shape.center:SetGradientAlpha("HORIZONTAL", lo[1], lo[2], lo[3], alpha, r, g, b, alpha)
        shape.cap:SetGradientAlpha("HORIZONTAL", r, g, b, alpha, hi[1], hi[2], hi[3], alpha)
    end
end

function Style.UnitShell(frame, width, height, side, border)
    frame.quiAngular = true
    Style.HideRound(frame)
    frame:SetBackdrop(nil)
    if frame.quiShadow then frame.quiShadow:Hide() end
    if not frame.layers then
        frame.layers = {}
        for i = 1, 4 do
            local layer = Style.Shape(frame)
            frame.layers[i] = layer
        end
    end
    local cut = side and height * 0.21 or 0
    local cfg = QUI.db.general
    local accent=cfg.accent
    local edge=frame.quiBorderTint or {.23+accent[1]*.10,.23+accent[2]*.10,.23+accent[3]*.10}
    local th = Style.Theme()
    local unitAlpha = th.isSlate and math.min(0.97, math.max(th.minOpacity, cfg.opacity + 0.04)) or cfg.opacity
    local specs = {
        {-3, -3, {0, 0, 0}, {0, 0, 0}, frame.quiNamePanel and 0 or cfg.shadow * 0.6},
        {0, 0, th.unitOuter, th.unitOuter, 1},
        {1, 1, edge, edge, 1},
        {border, border, th.unitBg[1], th.unitBg[2], unitAlpha},
    }
    for i, spec in ipairs(specs) do
        local layer, inset = frame.layers[i], spec[1]
        -- Explicit levels: sibling frames at equal levels do not provide a
        -- reliable paint order across a cold login and a UI reload.
        layer:SetFrameLevel(frame:GetFrameLevel() + (frame.quiNamePanel and 0 or 4) + i - 1)
        inset = Style.Snap(inset, frame)
        layer:ClearAllPoints()
        layer:SetPoint("TOPLEFT", frame, "TOPLEFT", inset, -inset)
        Style.DrawShape(layer, width - 2 * inset, height - 2 * inset,
            math.max(0, cut - inset * 0.15), side, spec[3], spec[4], spec[5])
    end
end

Style.animationFrame = CreateFrame("Frame")
Style.animationFrame:Hide()
Style.animationFrame:SetScript("OnUpdate", function(self, elapsed)
    local active = false
    local speed = 1 - math.exp(-math.min(elapsed, 0.1) / QUI.db.general.smoothTime)
    for bar in pairs(Style.animated) do
        if not bar:IsVisible() then
            bar.displayValue = bar.value
        else
            bar.displayValue = bar.displayValue + (bar.value - bar.displayValue) * speed
        end
        if math.abs(bar.value - bar.displayValue) < math.max(0.05, (bar.maximum - bar.minimum) * 0.0005) then
            bar.displayValue = bar.value
            Style.animated[bar] = nil
        else active = true end
        bar:Draw()
    end
    if not active then self:Hide() end
end)

function Style.AngledBar(parent)
    local bar = CreateFrame("Frame", nil, parent)
    bar:SetFrameLevel(parent:GetFrameLevel() + 8)
    bar.background = Style.Shape(bar)
    bar.background:SetFrameLevel(bar:GetFrameLevel())
    bar.background:SetPoint("TOPLEFT", bar, "TOPLEFT")
    bar.fill = Style.Shape(bar, true)
    bar.fill:SetFrameLevel(bar:GetFrameLevel() + 1)
    bar.fill:SetPoint("TOPLEFT", bar, "TOPLEFT")
    bar.low, bar.high, bar.minimum, bar.maximum, bar.value = {0.1, 0.3, 0.5}, {0.3, 0.7, 1}, 0, 1, 1
    function bar:Draw()
        if not self.fullWidth then return end
        local w, h, cut = self.fullWidth, self.fullHeight, self.cut or 0
        local fraction = math.max(0, math.min(1, ((self.displayValue or self.value) - self.minimum) / math.max(1, self.maximum - self.minimum)))
        if self.backgroundDirty then
            Style.DrawShape(self.background, w, h, cut, self.side,
                {self.low[1] * 0.22, self.low[2] * 0.22, self.low[3] * 0.22},
                {self.high[1] * 0.22, self.high[2] * 0.22, self.high[3] * 0.22}, 1)
            self.backgroundDirty=false
        end
        local fw = w * fraction
        if self.ghosts then
            -- Ghost layers sit between background and fill: only the part
            -- that extends past the live value stays visible, and it keeps
            -- the same slanted silhouette as the bar itself.
            local base = (self.displayValue or self.value) - self.minimum
            local range = math.max(1, self.maximum - self.minimum)
            local total = base
            for i, ghost in ipairs(self.ghosts) do
                total = total + math.max(0, self.ghostAmounts[i] or 0)
                local gf = math.max(0, math.min(1, total / range))
                if gf > fraction + 0.002 then
                    local gw = w * gf
                    ghost:ClearAllPoints()
                    ghost:SetPoint("TOPLEFT", self, "TOPLEFT", self.side == "left" and w - gw or 0, 0)
                    local c = self.ghostColors[i]
                    Style.DrawShape(ghost, gw, h, math.min(cut, gw), self.side, c, c, c[4])
                    ghost:Show()
                else ghost:Hide() end
            end
        end
        self.fill:ClearAllPoints()
        self.fill:SetPoint("TOPLEFT", self, "TOPLEFT", self.side == "left" and w - fw or 0, 0)
        if fraction <= 0 then self.fill:Hide(); return end
        self.fill:Show()
        local lo, hi = self.low, self.high
        if self.side == "left" then lo, hi = hi, lo end
        Style.DrawShape(self.fill, fw, h, math.min(cut, fw), self.side, lo, hi, 1)
    end
    function bar:Layout(width, height, side)
        width = math.max(Style.Pixel(self), Style.Snap(width, self))
        height = math.max(Style.Pixel(self), Style.Snap(height, self))
        self.fullWidth, self.fullHeight, self.side, self.cut = width, height, side, side and height * 0.21 or 0
        self.backgroundDirty=true
        self:SetSize(width, height)
        self:Draw()
    end
    function bar:SetMinMaxValues(lo, hi)
        if self.minimum ~= lo or self.maximum ~= hi then
            self.minimum, self.maximum = lo, hi
            self:Draw()
        end
    end
    function bar:SnapNext() self.snapNext = true end
    function bar:SetValue(value, instant)
        self.value = value
        if instant or self.snapNext or not self.initialized or not QUI.db.general.smoothBars then
            self.displayValue, self.initialized, self.snapNext = value, true, nil
            Style.animated[self] = nil
            self:Draw()
        elseif self.displayValue ~= value then
            Style.animated[self] = true
            Style.animationFrame:Show()
        end
    end
    function bar:SetColors(lo, hi)
        local same = true
        for i = 1, 3 do if self.low[i] ~= lo[i] or self.high[i] ~= hi[i] then same = false end end
        if not same then self.low, self.high = lo, hi; self.backgroundDirty=true; self:Draw() end
    end
    function bar:SetStatusBarColor(r, g, b)
        self:SetColors({r * 0.5, g * 0.5, b * 0.5}, {r, g, b})
    end
    -- Optional incoming-heal / absorb layers (amounts are added on top of
    -- the displayed value, so they follow the smoothing animation).
    function bar:EnableGhosts()
        if self.ghosts then return end
        local level = self:GetFrameLevel()
        self.ghosts, self.ghostAmounts = {}, {0, 0}
        self.ghostColors = {{0.42, 0.92, 0.55, 0.42}, {0.86, 0.92, 1.00, 0.36}}
        for i = 1, 2 do
            local ghost = Style.Shape(self, true)
            ghost:SetFrameLevel(level + 3 - i)
            ghost:Hide()
            self.ghosts[i] = ghost
        end
        self.fill:SetFrameLevel(level + 3)
    end
    function bar:SetGhosts(heal, absorb)
        if not self.ghosts then return end
        heal, absorb = heal or 0, absorb or 0
        if self.ghostAmounts[1] ~= heal or self.ghostAmounts[2] ~= absorb then
            self.ghostAmounts[1], self.ghostAmounts[2] = heal, absorb
            self:Draw()
        end
    end
    return bar
end

function Style.Shell(frame,border,corner)
    if border then frame.quiBorder=border end
    if corner then frame.quiCorner=corner end
    if frame.quiShell then Style.Paint(frame);return frame end
    frame.quiShell = true
    table.insert(Style.shells, frame)
    frame:HookScript("OnSizeChanged",function(self)
        if QUI.ready then
            if InCombatLockdown() and self:IsProtected() then
                QUI.AfterCombat("paint:"..tostring(self),function() Style.Paint(self) end)
            else QUI.Call(Style.Paint,self) end
        end
    end)
    Style.Paint(frame)
    return frame
end

function Style.SmoothStatusBar(bar)
    if not bar or bar.quiSmoothBound then return bar end
    bar.quiSmoothBound = true
    bar.minimum, bar.maximum, bar.value, bar.displayValue = 0, 1, 1, 1
    bar._rawSetMinMax = bar.SetMinMaxValues
    bar._rawSetValue = bar.SetValue
    function bar:Draw()
        self:_rawSetValue(self.displayValue or self.value or 0)
    end
    function bar:SetMinMaxValues(lo, hi)
        self.minimum, self.maximum = lo or 0, hi or 1
        self:_rawSetMinMax(self.minimum, self.maximum)
    end
    function bar:SetSmoothValue(val, instant)
        val = val or 0
        self.value = val
        if instant or not self.initialized or not (QUI.db and QUI.db.general and QUI.db.general.smoothBars) then
            self.displayValue, self.initialized = val, true
            Style.animated[self] = nil
            self:_rawSetValue(val)
        elseif self.displayValue ~= val then
            Style.animated[self] = true
            Style.animationFrame:Show()
        end
    end
    return bar
end

function Style.Bar(parent)
    local bar = CreateFrame("StatusBar", nil, parent)
    bar:SetStatusBarTexture(Style.fill)
    bar:SetMinMaxValues(0, 1)
    bar:SetValue(1)
    local back = bar:CreateTexture(nil, "BACKGROUND")
    back:SetAllPoints(bar)
    back:SetTexture(Style.back)
    back:SetVertexColor(0.16, 0.16, 0.19, 0.8)
    bar.back = back
    return Style.SmoothStatusBar(bar)
end

function Style.PaintButton(button, hovered, hoverT)
    if not button or not button.quiBtnBg then return end
    local th = Style.Theme()
    local c = QUI.db.general.accent
    local ec = Style.EdgeColor()
    local glass = Style.IsGlass()
    local soft = Style.IsSoft()
    local t = hoverT
    if t == nil then
        t = button.quiHoverT
        if t == nil then t = hovered and 1 or 0 end
    end
    local r = Style.CornerRadius("button")
    local baseAlpha = glass and 0.66 or (soft and 0.86 or 0.94)
    local bgR, bgG, bgB, bgA
    local edR, edG, edB, edA

    if button.quiGhost then
        if button.quiIsClose then
            local idleA = glass and 0.28 or (soft and 0.36 or 0.46)
            bgR = th.buttonBg[1] * (1 - t) + 0.88 * t
            bgG = th.buttonBg[2] * (1 - t) + 0.30 * t
            bgB = th.buttonBg[3] * (1 - t) + 0.34 * t
            bgA = idleA * (1 - t) + 0.36 * t
            edR = ec[1] * (1 - t) + 0.94 * t
            edG = ec[2] * (1 - t) + 0.38 * t
            edB = ec[3] * (1 - t) + 0.42 * t
            edA = (soft and 0.28 or 0.42) * (1 - t) + 0.85 * t
        elseif button.quiActive then
            local actR = th.cardBg[1] * 0.78 + c[1] * 0.22
            local actG = th.cardBg[2] * 0.78 + c[2] * 0.22
            local actB = th.cardBg[3] * 0.78 + c[3] * 0.22
            bgR = actR * (1 - t * 0.3) + c[1] * (t * 0.3)
            bgG = actG * (1 - t * 0.3) + c[2] * (t * 0.3)
            bgB = actB * (1 - t * 0.3) + c[3] * (t * 0.3)
            bgA = glass and 0.65 or (soft and 0.84 or 0.92)
            edR = (c[1] * 0.5 + ec[1] * 0.5) * (1 - t) + c[1] * t
            edG = (c[2] * 0.5 + ec[2] * 0.5) * (1 - t) + c[2] * t
            edB = (c[3] * 0.5 + ec[3] * 0.5) * (1 - t) + c[3] * t
            edA = (soft and 0.42 or 0.55) * (1 - t) + 0.72 * t
        else
            bgR, bgG, bgB, bgA = c[1], c[2], c[3], 0.22 * t
            edR, edG, edB, edA = c[1], c[2], c[3], 0.55 * t
        end
    else
        local bg = th.buttonBg
        local hR = math.min(1, bg[1] * 0.78 + c[1] * 0.25)
        local hG = math.min(1, bg[2] * 0.78 + c[2] * 0.25)
        local hB = math.min(1, bg[3] * 0.78 + c[3] * 0.25)
        bgR = bg[1] * (1 - t) + hR * t
        bgG = bg[2] * (1 - t) + hG * t
        bgB = bg[3] * (1 - t) + hB * t
        bgA = baseAlpha * (1 - t) + (glass and 0.84 or 0.98) * t
        local idleEA = glass and 0.46 or (soft and 0.42 or 0.68)
        edR = ec[1] * (1 - t) + c[1] * t
        edG = ec[2] * (1 - t) + c[2] * t
        edB = ec[3] * (1 - t) + c[3] * t
        edA = idleEA * (1 - t) + (soft and 0.82 or 0.95) * t
    end

    if r >= 1 then
        button.quiBtnBg:Hide()
        for _, e in ipairs(button.quiBtnEdges) do e:Hide() end
        local px = Style.Pixel(button)
        local stroke = math.max(px, Style.Snap(1, button))
        -- Zero child frames: border on BACKGROUND, fill on BORDER, label on OVERLAY!
        drawRoundTextures(button, "quiBtnRoundEdge", "BACKGROUND", 0, r, {edR, edG, edB}, nil, edA)
        drawRoundTextures(button, "quiBtnRoundFill", "BORDER", stroke, math.max(1, r - stroke), {bgR, bgG, bgB}, nil, bgA)
    else
        hideRoundTextures(button, "quiBtnRoundEdge")
        hideRoundTextures(button, "quiBtnRoundFill")
        if bgA > 0.005 then
            button.quiBtnBg:SetVertexColor(bgR, bgG, bgB, bgA)
            button.quiBtnBg:Show()
        else
            button.quiBtnBg:Hide()
        end
        for _, e in ipairs(button.quiBtnEdges) do
            if edA > 0.005 then
                e:SetVertexColor(edR, edG, edB, edA); e:Show()
            else
                e:Hide()
            end
        end
    end
end

function Style.Button(parent, label, width, callback)
    local button = CreateFrame("Button", nil, parent)
    button:EnableMouse(true)
    button:RegisterForClicks("LeftButtonUp")
    button:SetSize(width or 140, 28)

    local bg = button:CreateTexture(nil, "BACKGROUND")
    bg:SetAllPoints(button)
    bg:SetTexture(Style.white)
    button.quiBtnBg = bg

    local edges = {}
    local top = button:CreateTexture(nil, "BORDER")
    top:SetTexture(Style.white); top:SetPoint("TOPLEFT", button, "TOPLEFT", 0, 0); top:SetPoint("TOPRIGHT", button, "TOPRIGHT", 0, 0); top:SetHeight(1)
    local bot = button:CreateTexture(nil, "BORDER")
    bot:SetTexture(Style.white); bot:SetPoint("BOTTOMLEFT", button, "BOTTOMLEFT", 0, 0); bot:SetPoint("BOTTOMRIGHT", button, "BOTTOMRIGHT", 0, 0); bot:SetHeight(1)
    local left = button:CreateTexture(nil, "BORDER")
    left:SetTexture(Style.white); left:SetPoint("TOPLEFT", button, "TOPLEFT", 0, 0); left:SetPoint("BOTTOMLEFT", button, "BOTTOMLEFT", 0, 0); left:SetWidth(1)
    local right = button:CreateTexture(nil, "BORDER")
    right:SetTexture(Style.white); right:SetPoint("TOPRIGHT", button, "TOPRIGHT", 0, 0); right:SetPoint("BOTTOMRIGHT", button, "BOTTOMRIGHT", 0, 0); right:SetWidth(1)
    edges[1], edges[2], edges[3], edges[4] = top, bot, left, right
    button.quiBtnEdges = edges

    local text = Style.Text(button)
    text:SetPoint("CENTER", button, "CENTER", 0, 0)
    text:SetText(label)
    button.label = text

    table.insert(Style.buttons, button)
    Style.PaintButton(button, false, 0)

    button:SetScript("OnClick", callback)
    button:SetScript("OnEnter", function(self) Style.AnimateHover(self, true) end)
    button:SetScript("OnLeave", function(self) Style.AnimateHover(self, false) end)
    button:HookScript("OnSizeChanged", function(self)
        if QUI.ready then Style.PaintButton(self) end
    end)
    return button
end

function Style.Number(value)
    if value >= 1000000 then return string.format("%.1fM", value / 1000000) end
    if value >= 1000 then return string.format("%.1fK", value / 1000) end
    return tostring(math.floor(value))
end

-- Shared lightweight progress geometry for casts and legacy nameplates.
function Style.ProgressPanel(parent)
    local panel=CreateFrame("Frame",nil,parent)
    panel.quiAngular=true;panel:EnableMouse(false)
    panel.bar=Style.AngledBar(panel);panel.bar:SetMinMaxValues(0,100)
    panel.over=CreateFrame("Frame",nil,panel);panel.over:EnableMouse(false)
    panel.over:SetAllPoints(panel);panel.over:SetFrameLevel(panel:GetFrameLevel()+12)
    panel.hover=Style.Shape(panel.over)
    panel.hover:SetFrameLevel(panel.over:GetFrameLevel())
    panel.hover:Hide()
    panel.label=Style.Text(panel.over,11)
    if panel.label.SetWordWrap then panel.label:SetWordWrap(false) end
    panel.timer=Style.Text(panel.over,11,"RIGHT")
    if panel.timer.SetWordWrap then panel.timer:SetWordWrap(false) end
    panel.label:SetPoint("LEFT",panel,"LEFT",5,0)
    panel.timer:SetPoint("RIGHT",panel,"RIGHT",-5,0)
    function panel:SetHover(active)
        if self.quiHovered==active then return end
        self.quiHovered=active
        if active then self.hover:Show() else self.hover:Hide() end
    end
    function panel:Layout(width,height,border,fontSize)
        self:SetSize(width,height)
        Style.UnitShell(self,width,height,"right",border+1)
        local inset=border+1
        local innerW=width-2*inset
        local innerH=height-2*inset
        self.bar:ClearAllPoints();self.bar:SetPoint("TOPLEFT",self,"TOPLEFT",inset,-inset)
        self.bar:SetFrameLevel(self:GetFrameLevel()+8)
        self.bar.background:SetFrameLevel(self:GetFrameLevel()+8)
        self.bar.fill:SetFrameLevel(self:GetFrameLevel()+9)
        self.bar:Layout(innerW,innerH,"right")
        self.over:SetFrameLevel(self:GetFrameLevel()+12)
        self.hover:ClearAllPoints();self.hover:SetPoint("TOPLEFT",self.bar,"TOPLEFT")
        self.hover:SetFrameLevel(self.over:GetFrameLevel())
        Style.DrawShape(self.hover,innerW,innerH,innerH*0.21,"right",{1,1,1},{1,1,1},0.16)
        local rightPad=math.ceil(height*0.21)+inset+4
        self.label:ClearAllPoints();self.label:SetPoint("LEFT",self,"LEFT",inset+4,0)
        self.timer:ClearAllPoints();self.timer:SetPoint("RIGHT",self,"RIGHT",-rightPad,0)
        self.label:SetWidth(math.max(12,width-rightPad-46));self.label:SetHeight(height)
        self.timer:SetWidth(42);self.timer:SetHeight(height)
        Style.SetTextSize(self.label,fontSize);Style.SetTextSize(self.timer,fontSize,"number")
    end
    return panel
end
