local _, QUI = ...
local P = { hooked = {}, resultsRows = {}, runner = CreateFrame("Frame") }
QUI.PvB = P

local function hubConfig()
    local c = QUI.db.pvp
    return { enabled = c.enabled and c.pvbHub, border = c.border, fontSize = c.fontSize, opacity = c.opacity, embellish = c.embellish }
end

local function progressConfig()
    local c = QUI.db.pvp
    return { enabled = c.enabled and c.pvbProgress, border = c.border, fontSize = c.fontSize, opacity = c.opacity, embellish = c.embellish }
end

local function forgeConfig()
    local c = QUI.db.pvp
    return { enabled = c.enabled and c.pvbForge, border = c.border, fontSize = c.fontSize, opacity = c.opacity, embellish = c.embellish }
end

local function resultsConfig()
    local c = QUI.db.pvp
    return { enabled = c.enabled and (c.pvbHub ~= false), border = c.border, fontSize = c.fontSize, opacity = c.opacity, embellish = c.embellish }
end

local hubUI = QUI.NativeSkin.New(hubConfig, function() P.Request() end)
local progUI = QUI.NativeSkin.New(progressConfig, function() P.Request() end)
local forgeUI = QUI.NativeSkin.New(forgeConfig, function() P.Request() end)
local factionUI = QUI.NativeSkin.New(hubConfig, function() P.Request() end)
local resultsUI = QUI.NativeSkin.New(resultsConfig, function() P.Request() end)
local passUI = QUI.NativeSkin.New(hubConfig, function() P.Request() end)
local wardrobeUI = QUI.NativeSkin.New(hubConfig, function() P.Request() end)
local quickBarUI = QUI.NativeSkin.New(hubConfig, function() P.Request() end)

local function luminousAccent()
    local c = QUI.db.general.accent
    local th = QUI.Style.Theme()
    return c[1] * 0.42 + th.text[1] * 0.58, c[2] * 0.42 + th.text[2] * 0.58, c[3] * 0.42 + th.text[3] * 0.58
end

local function isInAnyScrollChild(frame, scrollChildren)
    if not frame or not scrollChildren then return false end
    local cur = frame
    for _ = 1, 6 do
        for _, sc in ipairs(scrollChildren) do
            if cur == sc then return true end
        end
        cur = cur:GetParent()
        if not cur then break end
    end
    return false
end

local function skinScrollButton(ui, b, cfg)
    if not b then return end
    ui:Decor(b)
    ui:Backdrop(b)
    local function paint(hover)
        local th = QUI.Style.Theme()
        local on = not b.IsEnabled or (b:IsEnabled() and b:IsEnabled() ~= 0)
        local t = b.GetFontString and b:GetFontString()
        if t then
            local col = on and th.text or th.disabled
            ui:Font(t, cfg.fontSize)
            ui:Color(t, col[1], col[2], col[3], 1)
        end
        QUI.Style.PaintCard(b, { insetX = 0, insetY = 0, hovered = (hover and on) })
    end
    paint(false)
    if not b._quiScrollBtnHooked then
        b._quiScrollBtnHooked = true
        b:HookScript("OnEnter", function() paint(true) end)
        b:HookScript("OnLeave", function() paint(false) end)
        b:HookScript("OnEnable", function() paint(false) end)
        b:HookScript("OnDisable", function() paint(false) end)
    end
end

local function skinEditBox(ui, eb, cfg)
    if not eb then return end
    ui:Decor(eb)
    ui:Backdrop(eb)
    local ep = ui:Panel(eb, .12)
    if ep then ep.quiIsInput = true; ep.quiInputUnderline = true; QUI.Style.PaintPanel(ep) end
    ui:Font(eb, cfg.fontSize)
end

local function skinWindow(ui, cfg, data, scrollChildren, progressBar, headerH, cardOpacity)
    if not data or not data.frame then return end
    local f = data.frame
    if InCombatLockdown() and f:IsProtected() then
        QUI.AfterCombat("pvb-skin:" .. tostring(f), P.Refresh)
        return
    end
    if not cfg.enabled then
        if progressBar and progressBar._quiOrigTex then
            progressBar:SetStatusBarTexture(progressBar._quiOrigTex)
            local oc = progressBar._quiOrigCol
            if oc then progressBar:SetStatusBarColor(oc[1], oc[2], oc[3], oc[4] or 1) end
        end
        for _, node in ipairs(data.tierNodes or {}) do
            if node.quiTierBar then node.quiTierBar:Hide() end
        end
        ui:Reset()
        return
    end

    local hh = headerH or 46
    if f:GetFrameLevel() < 8 then f:SetFrameLevel(8) end
    QUI.Style.BindSmoothShow(f)
    ui:Backdrop(f)
    local p = ui:Panel(f)
    if p then
        QUI.Style.FinishPanel(p, {
            enabled = cfg.embellish,
            intensity = .55,
            headerHeight = hh,
            glint = true,
            glintY = hh,
        })
    end
    ui:Dress(f, 0)

    local tierNodeSet = {}
    for _, node in ipairs(data.tierNodes or {}) do
        tierNodeSet[node] = true
    end

    for _, card in ipairs(data.cards or {}) do
        local parentLevel = card:GetParent() and card:GetParent():GetFrameLevel() or f:GetFrameLevel()
        if tierNodeSet[card] then
            -- Strip Blizzard UI-Tooltip-Border and use sculpted QUI tile + crisp top tier-color strip
            ui:Backdrop(card)
            local minLevel = math.max(f:GetFrameLevel() + 4, parentLevel + 2)
            if card:GetFrameLevel() < minLevel then
                card:SetFrameLevel(minLevel)
            end
            ui:Panel(card, .22)
            if not card.quiTierBar then
                local bar = card:CreateTexture(nil, "OVERLAY")
                bar:SetTexture(QUI.Style.white)
                bar:SetPoint("TOPLEFT", card, "TOPLEFT", 2, -2)
                bar:SetPoint("TOPRIGHT", card, "TOPRIGHT", -2, -2)
                bar:SetHeight(2)
                ui.owned[bar] = true
                card.quiTierBar = bar
            end
            local tr, tg, tb = 0.55, 0.57, 0.64
            if card.title and card.title.GetTextColor then
                tr, tg, tb = card.title:GetTextColor()
            end
            local active = (card.exactCount or 0) > 0
            card.quiTierBar:SetVertexColor(tr, tg, tb, active and 0.95 or 0.28)
            card.quiTierBar:Show()
        elseif isInAnyScrollChild(card, scrollChildren) then
            ui:Backdrop(card)
            QUI.Style.PaintCard(card, { insetX = 0, insetY = 0 })
        else
            ui:Backdrop(card)
            local minLevel = math.max(f:GetFrameLevel() + 2, parentLevel + 2)
            if card:GetFrameLevel() < minLevel then
                card:SetFrameLevel(minLevel)
            end
            ui:Panel(card, cardOpacity or .12)
        end
    end

    for _, btn in ipairs(data.buttons or {}) do
        if isInAnyScrollChild(btn, scrollChildren) then
            skinScrollButton(ui, btn, cfg)
        else
            local parentLevel = btn:GetParent() and btn:GetParent():GetFrameLevel() or f:GetFrameLevel()
            local minLevel = math.max(f:GetFrameLevel() + 4, parentLevel + 2)
            if btn:GetFrameLevel() < minLevel then
                btn:SetFrameLevel(minLevel)
            end
            ui:Button(btn)
        end
    end

    -- Unified active tab indicator (crisp bright text + 2px accent bar)
    if data.tabs and data.activeTab then
        for id, tab in pairs(data.tabs) do
            ui:SetButtonActive(tab, id == data.activeTab)
        end
    end

    local closeBtn = data.closeButton
    if not closeBtn then
        for _, ch in ipairs({ f:GetChildren() }) do
            if ch:GetObjectType() == "Button" and ch:GetWidth() >= 20 and ch:GetWidth() <= 36 and ch:GetHeight() == ch:GetWidth() then
                local nt = ch:GetNormalTexture()
                local tex = nt and tostring(nt:GetTexture() or "") or ""
                if tex:lower():find("minimizebutton") or tex:lower():find("close") then closeBtn = ch; break end
            end
        end
    end
    if closeBtn then
        if closeBtn:GetFrameLevel() < f:GetFrameLevel() + 6 then
            closeBtn:SetFrameLevel(f:GetFrameLevel() + 6)
        end
        ui:Place(closeBtn, 20, 20, "TOPRIGHT", f, "TOPRIGHT", -10, -10)
        ui:Button(closeBtn, "ui-close.tga")
    end

    local bgScroll = data.bgScroll or _G.PvBHubMoPBGScroll
    if bgScroll then
        ui:Scrollbar(bgScroll, 3)
        if not bgScroll._pvbSmoothScroll and not bgScroll._quiSmoothWheel then
            bgScroll._quiSmoothWheel = true
            bgScroll:EnableMouseWheel(true)
            bgScroll:SetScript("OnMouseWheel", function(self, delta)
                local sb = self.ScrollBar or _G[(self:GetName() or "") .. "ScrollBar"]
                if sb then QUI.Style.SmoothScroll(self, sb, -delta * 56) end
            end)
        end
    end
    for _, sf in ipairs(data.scrollFrames or {}) do
        ui:Scrollbar(sf, 3)
        if not sf._pvbSmoothScroll and not sf._quiSmoothWheel then
            sf._quiSmoothWheel = true
            sf:EnableMouseWheel(true)
            sf:SetScript("OnMouseWheel", function(self, delta)
                local sb = self.ScrollBar or _G[(self:GetName() or "") .. "ScrollBar"]
                if sb then QUI.Style.SmoothScroll(self, sb, -delta * 56) end
            end)
        end
    end
    for _, eb in ipairs(data.editBoxes or {}) do
        skinEditBox(ui, eb, cfg)
    end

    if progressBar then
        if not progressBar._quiOrigTex then
            local tex = progressBar:GetStatusBarTexture()
            progressBar._quiOrigTex = tex and tex:GetTexture() or "Interface\\TargetingFrame\\UI-StatusBar"
            local r, g, b, a = progressBar:GetStatusBarColor()
            progressBar._quiOrigCol = { r or 0.78, g or 0.58, b or 0.20, a or 1 }
        end
        local c = QUI.db.general.accent
        progressBar:SetStatusBarTexture(QUI.Style.fill)
        progressBar:SetStatusBarColor(c[1], c[2], c[3])
        ui:Panel(progressBar, .12)
    end

    if data.title then
        local th = QUI.Style.Theme()
        ui:Font(data.title, cfg.fontSize + 4)
        ui:Color(data.title, th.text[1], th.text[2], th.text[3], 1)
    end
end

local function polishProgress(cfg, data)
    if not cfg.enabled or not data or not data.frame then return end
    local th = QUI.Style.Theme()
    local ec = QUI.Style.EdgeColor()
    local lr, lg, lb = luminousAccent()

    -- Remove cramped legacy icon badge in header so title breathes cleanly
    if data.crest then
        progUI:Alpha(data.crest, 0)
    end
    if data.title then
        progUI:Place(data.title, 420, 20, "TOPLEFT", data.frame, "TOPLEFT", 18, -11)
        data.title:SetJustifyH("LEFT")
    end
    if data.stageBadge then
        progUI:Place(data.stageBadge, 540, 14, "TOPLEFT", data.frame, "TOPLEFT", 18, -32)
        data.stageBadge:SetJustifyH("LEFT")
    end

    -- Harmonize raw yellow/gold/cyan section titles inside PvBProgress cards with QUI theme
    local tierNodeSet = {}
    for _, node in ipairs(data.tierNodes or {}) do tierNodeSet[node] = true end
    for _, card in ipairs(data.cards or {}) do
        if not tierNodeSet[card] then
            for _, reg in ipairs({ card:GetRegions() }) do
                if reg:GetObjectType() == "FontString" and not progUI.owned[reg]
                    and reg ~= data.stageBadge and reg ~= data.progressLabel
                    and reg ~= data.statsText and reg ~= data.currencyText then
                    local r, g, b = progUI:NativeColor(reg)
                    if ((r or 0) > 0.80 and (g or 0) > 0.65 and (b or 1) < 0.55)
                        or ((b or 0) > 0.85 and (r or 1) < 0.65) then
                        progUI:Font(reg, cfg.fontSize + 1)
                        progUI:Color(reg, lr, lg, lb, 1)
                    end
                end
            end
        end
    end

    if data.stageBadge then
        progUI:Font(data.stageBadge, cfg.fontSize)
        progUI:Color(data.stageBadge, th.muted[1], th.muted[2], th.muted[3], 1)
    end
    if data.progressLabel then
        progUI:Font(data.progressLabel, cfg.fontSize)
        progUI:Color(data.progressLabel, th.text[1], th.text[2], th.text[3], 1)
    end
    if data.statsText then
        progUI:Font(data.statsText, cfg.fontSize)
        progUI:Color(data.statsText, th.text[1], th.text[2], th.text[3], 1)
    end
    if data.currencyText then
        progUI:Font(data.currencyText, cfg.fontSize)
        progUI:Color(data.currencyText, th.text[1], th.text[2], th.text[3], 1)
    end
    for _, tile in ipairs(data.slotTiles or {}) do
        if tile.caption then progUI:Font(tile.caption, math.max(9, cfg.fontSize - 1), true) end
        if tile.slotName then
            progUI:Font(tile.slotName, math.max(9, cfg.fontSize - 2))
            progUI:Color(tile.slotName, th.muted[1], th.muted[2], th.muted[3], 1)
        end
        if tile.border and not GetInventoryItemLink("player", tile.slotId) then
            tile.border:SetVertexColor(ec[1], ec[2], ec[3], 0.55)
        end
        if tile.icon and not GetInventoryItemLink("player", tile.slotId) then
            tile.icon:SetVertexColor(0.58, 0.56, 0.62, 0.28)
        elseif tile.icon then
            tile.icon:SetVertexColor(1, 1, 1, 1)
        end
    end
    for _, node in ipairs(data.tierNodes or {}) do
        if node.title then progUI:Font(node.title, math.max(9, cfg.fontSize - 1)) end
        if node.count then progUI:Font(node.count, cfg.fontSize + 1, true); progUI:Color(node.count, th.text[1], th.text[2], th.text[3], 1) end
        if node.setTxt then progUI:Font(node.setTxt, math.max(9, cfg.fontSize - 2)); progUI:Color(node.setTxt, th.muted[1], th.muted[2], th.muted[3], 1) end
    end
end

local function paintResultsRows(f)
    if not f or not resultsConfig().enabled then return end
    local th = QUI.Style.Theme()
    local c = QUI.db.general.accent
    local glass = QUI.Style.IsGlass()
    local lr, lg, lb = luminousAccent()

    -- Column header strip
    for _, hInfo in pairs(f.headers or {}) do
        if hInfo.view and hInfo.view.text then
            resultsUI:Font(hInfo.view.text, QUI.db.pvp.fontSize)
            local r, g, b = hInfo.view.text:GetTextColor()
            -- PvBResults tints active sort header warm gold (r > .90); map active sort to luminous accent, others to muted
            if (r or 0) > 0.85 and (b or 1) < 0.55 then
                resultsUI:Color(hInfo.view.text, lr, lg, lb, 1)
            else
                resultsUI:Color(hInfo.view.text, th.muted[1], th.muted[2], th.muted[3], 1)
            end
        end
    end

    -- Score rows: QUI theme-matched alternating surfaces + accent highlight for own row
    local playerName = UnitName("player")
    for i, view in ipairs(f.rows or {}) do
        if view and view:IsShown() then
            local firstField = view.fields and view.fields[1]
            local rowText = firstField and firstField:GetText() or ""
            local isMine = playerName and rowText:sub(1, #playerName) == playerName and (rowText:sub(#playerName + 1, #playerName + 2) == " [")
            if view.background then
                if isMine then
                    view.background:SetVertexColor(c[1] * 0.34 + th.cardBg[1] * 0.66, c[2] * 0.34 + th.cardBg[2] * 0.66, c[3] * 0.34 + th.cardBg[3] * 0.66, glass and 0.56 or 0.90)
                else
                    local bg = (i % 2 == 0) and th.panelBg or th.flatBg
                    view.background:SetVertexColor(bg[1], bg[2], bg[3], glass and 0.30 or 0.62)
                end
            end
            if view.bar and isMine then
                view.bar:SetVertexColor(c[1], c[2], c[3], 0.98)
            end
            for j, fs in ipairs(view.fields or {}) do
                resultsUI:Font(fs, QUI.db.pvp.fontSize, j >= 3)
            end
        end
    end
end

local function skinResults()
    local f = (_G.PvBResults and _G.PvBResults.ui and _G.PvBResults.ui.frame) or _G.PvBResultsWindow
    local scoreBtn = _G.PvBResultsScoreButton
    local cfg = resultsConfig()

    if scoreBtn then
        if cfg.enabled then resultsUI:Button(scoreBtn) else resultsUI:Restore(scoreBtn) end
    end

    if _G.PvBResults and not P.hooked.resultsCallback then
        P.hooked.resultsCallback = true
        local prev = _G.PvBResults.OnSkinRefresh
        _G.PvBResults.OnSkinRefresh = function()
            if prev then prev() end
            P.Request()
        end
    end

    if not f then return end
    if not P.hooked.resultsFrame then
        P.hooked.resultsFrame = true
        f:HookScript("OnShow", function() P.Request() end)
        if type(f.Refresh) == "function" then
            hooksecurefunc(f, "Refresh", function()
                if resultsConfig().enabled then paintResultsRows(f) end
            end)
        end
    end

    local data = (_G.PvBResults and _G.PvBResults.ui) or {
        frame = f,
        title = f.title,
        cards = f.cards or {},
        buttons = { f.older, f.newer },
        scrollFrames = f.scroll and { f.scroll } or {},
    }

    if not cfg.enabled then
        if f.quiTableBg then f.quiTableBg:Hide() end
        if f.quiHeaderBg then f.quiHeaderBg:Hide() end
        skinWindow(resultsUI, cfg, data, nil, nil, 60, .22)
        return
    end

    skinWindow(resultsUI, cfg, data, nil, nil, 60, .22)

    local th = QUI.Style.Theme()
    local c = QUI.db.general.accent
    if f.topBar and f.topBar.bg then resultsUI:Alpha(f.topBar.bg, 0) end
    if f.topLine then resultsUI:Alpha(f.topLine, 0) end
    if f.subtitle then
        resultsUI:Font(f.subtitle, cfg.fontSize)
        resultsUI:Color(f.subtitle, th.muted[1], th.muted[2], th.muted[3], 1)
    end
    if f.counter then
        resultsUI:Font(f.counter, cfg.fontSize)
        resultsUI:Color(f.counter, th.muted[1], th.muted[2], th.muted[3], 1)
    end
    if f.footer then
        resultsUI:Font(f.footer, math.max(9, cfg.fontSize - 1))
        resultsUI:Color(f.footer, th.muted[1], th.muted[2], th.muted[3], 1)
    end

    -- KPI cards: crisp QUI recessed tiles + accent edge bar
    for idx, card in ipairs(f.cards or {}) do
        if card.bg then resultsUI:Alpha(card.bg, 0) end
        if card.accentBar then
            resultsUI:Vertex(card.accentBar, c[1], c[2], c[3], 0.92)
        end
        if card.caption then
            resultsUI:Font(card.caption, math.max(9, cfg.fontSize - 1))
            resultsUI:Color(card.caption, th.muted[1], th.muted[2], th.muted[3], 1)
        end
        if card.value then
            resultsUI:Font(card.value, cfg.fontSize + 5, idx ~= 2)
            resultsUI:Color(card.value, th.text[1], th.text[2], th.text[3], 1)
        end
    end

    -- Sculpted recessed table container + header strip behind column titles & rows
    if not f.quiTableBg then
        local tbg = CreateFrame("Frame", nil, f)
        tbg:EnableMouse(false)
        resultsUI.owned[tbg] = true
        f.quiTableBg = tbg

        local hbg = tbg:CreateTexture(nil, "BACKGROUND")
        hbg:SetTexture(QUI.Style.white)
        hbg:SetPoint("TOPLEFT", tbg, "TOPLEFT", 2, -2)
        hbg:SetPoint("TOPRIGHT", tbg, "TOPRIGHT", -2, -2)
        hbg:SetHeight(28)
        resultsUI.owned[hbg] = true
        f.quiHeaderBg = hbg

        local hline = tbg:CreateTexture(nil, "OVERLAY")
        hline:SetTexture(QUI.Style.white)
        hline:SetPoint("TOPLEFT", tbg, "TOPLEFT", 2, -30)
        hline:SetPoint("TOPRIGHT", tbg, "TOPRIGHT", -2, -30)
        hline:SetHeight(1)
        resultsUI.owned[hline] = true
        f.quiHeaderLine = hline
    end
    f.quiTableBg:ClearAllPoints()
    f.quiTableBg:SetPoint("TOPLEFT", f, "TOPLEFT", 14, -150)
    f.quiTableBg:SetPoint("BOTTOMRIGHT", f, "BOTTOMRIGHT", -14, 36)
    f.quiTableBg:SetFrameLevel(f:GetFrameLevel() + 1)
    f.quiTableBg:Show()
    resultsUI:Panel(f.quiTableBg, .12)
    f.quiHeaderBg:SetVertexColor(th.flatBg[1], th.flatBg[2], th.flatBg[3], QUI.Style.IsGlass() and 0.32 or 0.72)
    f.quiHeaderBg:Show()
    local ec = QUI.Style.EdgeColor()
    f.quiHeaderLine:SetVertexColor(ec[1], ec[2], ec[3], 0.24)
    f.quiHeaderLine:Show()

    if f.scroll and f.scroll:GetFrameLevel() < f.quiTableBg:GetFrameLevel() + 2 then
        f.scroll:SetFrameLevel(f.quiTableBg:GetFrameLevel() + 2)
    end
    for _, hInfo in pairs(f.headers or {}) do
        if hInfo.view and hInfo.view:GetFrameLevel() < f.quiTableBg:GetFrameLevel() + 2 then
            hInfo.view:SetFrameLevel(f.quiTableBg:GetFrameLevel() + 2)
        end
    end
    paintResultsRows(f)
end

local function hookAddon(key, addon, ui, cfgFn)
    if not addon or not addon.ui or not addon.ui.frame or P.hooked[key] then return end
    P.hooked[key] = true
    addon.ui.frame:HookScript("OnShow", function() P.Request() end)
    local prev = addon.OnSkinRefresh
    addon.OnSkinRefresh = function()
        if prev then prev() end
        if cfgFn().enabled then P.Request() end
    end
    for _, method in ipairs({ "SelectTab", "RefreshBattlegrounds", "Refresh" }) do
        if type(addon[method]) == "function" then
            hooksecurefunc(addon, method, function()
                if cfgFn().enabled then P.Request() end
            end)
        end
    end
end

function P.Refresh()
    if _G.PvBHub and _G.PvBHub.ui then
        hookAddon("hub", _G.PvBHub, hubUI, hubConfig)
        local cfg = hubConfig()
        local sc = _G.PvBHub.ui.bgScrollChild and { _G.PvBHub.ui.bgScrollChild } or nil
        skinWindow(hubUI, cfg, _G.PvBHub.ui, sc, nil, 52, .16)
        if cfg.enabled and _G.PvBHub.ui.currencyText then
            local th = QUI.Style.Theme()
            hubUI:Font(_G.PvBHub.ui.currencyText, math.max(9, cfg.fontSize - 1))
            hubUI:Color(_G.PvBHub.ui.currencyText, th.muted[1], th.muted[2], th.muted[3], 1)
        end
    end
    if _G.PvBProgress and _G.PvBProgress.ui then
        hookAddon("progress", _G.PvBProgress, progUI, progressConfig)
        local cfg = progressConfig()
        skinWindow(progUI, cfg, _G.PvBProgress.ui, nil, _G.PvBProgress.ui.progressBar, 54)
        polishProgress(cfg, _G.PvBProgress.ui)
    end
    if _G.PvBForge and _G.PvBForge.ui then
        hookAddon("forge", _G.PvBForge, forgeUI, forgeConfig)
        skinWindow(forgeUI, forgeConfig(), _G.PvBForge.ui, _G.PvBForge.ui.scrollChildren, nil, 46)
    end
    if _G.PvBPass and _G.PvBPass.ui then
        hookAddon("pass", _G.PvBPass, passUI, hubConfig)
        local cfg = hubConfig()
        local data = _G.PvBPass.ui
        skinWindow(passUI, cfg, data, data.scrollChildren, data.progressBar, 46, .16)
        if cfg.enabled then
            local th = QUI.Style.Theme()
            local c = QUI.db.general.accent
            if data.seasonTag then
                passUI:Font(data.seasonTag, math.max(9, cfg.fontSize - 1))
                passUI:Color(data.seasonTag, th.muted[1], th.muted[2], th.muted[3], 1)
            end
            if data.currencyText then
                passUI:Font(data.currencyText, cfg.fontSize)
            end
            if data.xpLabel then
                passUI:Font(data.xpLabel, math.max(9, cfg.fontSize - 1))
                passUI:Color(data.xpLabel, th.text[1], th.text[2], th.text[3], 1)
            end
            if data.previewSub then
                passUI:Font(data.previewSub, math.max(9, cfg.fontSize - 1))
                passUI:Color(data.previewSub, th.muted[1], th.muted[2], th.muted[3], 1)
            end
            if data.previewInfo then
                passUI:Font(data.previewInfo, math.max(9, cfg.fontSize - 1))
                passUI:Color(data.previewInfo, th.text[1], th.text[2], th.text[3], 0.94)
            end
            if data.shopCount then
                passUI:Font(data.shopCount, math.max(9, cfg.fontSize - 1))
                passUI:Color(data.shopCount, th.muted[1], th.muted[2], th.muted[3], 1)
            end
            for _, qc in ipairs(data.questCards or {}) do
                if qc.bar then
                    qc.bar:SetStatusBarTexture(QUI.Style.fill)
                    qc.bar:SetStatusBarColor(c[1], c[2], c[3], 1)
                    passUI:Panel(qc.bar, .12)
                end
            end
        end
    end
    if _G.PvBWardrobe and _G.PvBWardrobe.ui then
        hookAddon("wardrobe", _G.PvBWardrobe, wardrobeUI, hubConfig)
        local cfg = hubConfig()
        local data = _G.PvBWardrobe.ui
        skinWindow(wardrobeUI, cfg, data, data.scrollChildren, nil, 48, .16)
        if cfg.enabled then
            local th = QUI.Style.Theme()
            if data.sub then
                wardrobeUI:Font(data.sub, math.max(9, cfg.fontSize - 1))
                wardrobeUI:Color(data.sub, th.muted[1], th.muted[2], th.muted[3], 1)
            end
            if data.slotHeader then wardrobeUI:Font(data.slotHeader, cfg.fontSize + 2) end
            if data.setsCount then
                wardrobeUI:Font(data.setsCount, math.max(9, cfg.fontSize - 1))
                wardrobeUI:Color(data.setsCount, th.muted[1], th.muted[2], th.muted[3], 1)
            end
            if data.setSub then
                wardrobeUI:Font(data.setSub, math.max(9, cfg.fontSize - 1))
                wardrobeUI:Color(data.setSub, th.muted[1], th.muted[2], th.muted[3], 1)
            end
            if data.setInfo then
                wardrobeUI:Font(data.setInfo, math.max(9, cfg.fontSize - 1))
                wardrobeUI:Color(data.setInfo, th.text[1], th.text[2], th.text[3], 0.94)
            end
        end
    end
    if _G.PvBFaction and _G.PvBFaction.ui and _G.PvBFaction.ui.frame then
        hookAddon("faction", _G.PvBFaction, factionUI, hubConfig)
        local cfg = hubConfig()
        local data = _G.PvBFaction.ui
        skinWindow(factionUI, cfg, data, nil, nil, 46, .22)
        if cfg.enabled then
            local th = QUI.Style.Theme()
            if data.subtitle then
                factionUI:Font(data.subtitle, cfg.fontSize)
                factionUI:Color(data.subtitle, th.muted[1], th.muted[2], th.muted[3], 1)
            end
            for _, key in ipairs({ "Alliance", "Horde" }) do
                local card = data.factionCards and data.factionCards[key]
                if card then
                    local acc = card._accent or QUI.db.general.accent
                    if card.accentBar then
                        local r = factionUI:Save(card.accentBar)
                        r.p = true; r.z = true
                        card.accentBar:ClearAllPoints()
                        card.accentBar:SetHeight(2)
                        card.accentBar:SetPoint("TOPLEFT", card, "TOPLEFT", 1, -1)
                        card.accentBar:SetPoint("TOPRIGHT", card, "TOPRIGHT", -1, -1)
                        factionUI:Vertex(card.accentBar, acc[1], acc[2], acc[3], 0.95)
                        card.accentBar:Show()
                    end
                    if card.badge then
                        local minBadgeLevel = card:GetFrameLevel() + 2
                        if card.badge:GetFrameLevel() < minBadgeLevel then
                            card.badge:SetFrameLevel(minBadgeLevel)
                        end
                        factionUI:Backdrop(card.badge)
                        factionUI:Panel(card.badge, 0.50)
                    end
                    if card.heading then
                        factionUI:Font(card.heading, cfg.fontSize + 4)
                        factionUI:Color(card.heading, acc[1], acc[2], acc[3], 1)
                    end
                    if card.capital then
                        factionUI:Font(card.capital, cfg.fontSize - 1)
                        factionUI:Color(card.capital, th.muted[1], th.muted[2], th.muted[3], 1)
                    end
                    if card.desc then
                        factionUI:Font(card.desc, cfg.fontSize)
                        factionUI:Color(card.desc, th.text[1], th.text[2], th.text[3], 0.94)
                    end
                end
            end
            if data.confirmText then
                factionUI:Font(data.confirmText, cfg.fontSize)
                factionUI:Color(data.confirmText, th.text[1], th.text[2], th.text[3], 1)
            end
            if data.hintText then
                factionUI:Font(data.hintText, cfg.fontSize - 1)
                factionUI:Color(data.hintText, th.muted[1], th.muted[2], th.muted[3], 0.90)
            end
        end
    end
    skinResults()
    if _G.PvBQuickBar and _G.PvBQuickBar.frame then
        local qb = _G.PvBQuickBar
        local f = qb.frame
        local cfg = hubConfig()
        if not P.hooked.quickBar then
            P.hooked.quickBar = true
            local prev = qb.OnSkinRefresh
            qb.OnSkinRefresh = function()
                if prev then prev() end
                P.Request()
            end
            QUI.Movers.Register("pvb_quickbar", f, function() return QUI.db.pvp end, {
                label = "PvB Кнопки",
                position = true,
            })
        end
        if cfg.enabled then
            local th = QUI.Style.Theme()
            quickBarUI:Backdrop(f)
            local p = quickBarUI:Panel(f, .14)
            if p then
                QUI.Style.FinishPanel(p, { enabled = cfg.embellish, intensity = .35, glint = false })
            end
            for _, btn in ipairs(qb.buttons or {}) do
                quickBarUI:Backdrop(btn)
                if btn.nativeHL then btn.nativeHL:SetAlpha(0) end
                if not btn._quiQuickBtnHooked then
                    btn._quiQuickBtnHooked = true
                    btn.quiBorder = function() return QUI.db.pvp.border end
                    QUI.Style.Shell(btn, btn.quiBorder, 5)
                    btn:HookScript("OnEnter", function(self) QUI.Style.AnimateHover(self, true) end)
                    btn:HookScript("OnLeave", function(self) QUI.Style.AnimateHover(self, false) end)
                end
                btn.quiEnabled = true
                QUI.Style.PaintButton(btn, false, btn.quiHoverT or 0)
                if btn.label then
                    quickBarUI:Font(btn.label, math.max(10, cfg.fontSize - 1))
                    quickBarUI:Color(btn.label, th.text[1], th.text[2], th.text[3], 1)
                end
            end
            QUI.Movers.Position("pvb_quickbar", f)
        else
            for _, btn in ipairs(qb.buttons or {}) do
                btn.quiEnabled = false
                QUI.Style.HideRound(btn)
                if btn.nativeHL then btn.nativeHL:SetAlpha(1) end
            end
            quickBarUI:Reset()
        end
    end
end

function P.Request()
    if P.queued then return end
    P.queued = true
    P.runner:SetScript("OnUpdate", function(self)
        self:SetScript("OnUpdate", nil)
        P.queued = false
        QUI.Call(P.Refresh)
    end)
end

function P.Build()
    QUI.On("ADDON_LOADED", function(_, name)
        if name == "PvBHub" or name == "PvBProgress" or name == "PvBForge" or name == "PvBResults" or name == "PvBPass" or name == "PvBWardrobe" then P.Request() end
    end)
    QUI.On("PLAYER_ENTERING_WORLD", function() P.Request() end)
    P.Request()
end

QUI.RegisterModule("PvB", P)
