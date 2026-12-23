local _, DUI = ...
local P = { hooked = {}, runner = CreateFrame("Frame") }
DUI.PvB = P

local function hubConfig()
    local c = DUI.db.pvp
    return { enabled = c.enabled and c.pvbHub, border = c.border, fontSize = c.fontSize, opacity = c.opacity, embellish = c.embellish }
end

local function progressConfig()
    local c = DUI.db.pvp
    return { enabled = c.enabled and c.pvbProgress, border = c.border, fontSize = c.fontSize, opacity = c.opacity, embellish = c.embellish }
end

local function forgeConfig()
    local c = DUI.db.pvp
    return { enabled = c.enabled and c.pvbForge, border = c.border, fontSize = c.fontSize, opacity = c.opacity, embellish = c.embellish }
end

local hubUI = DUI.NativeSkin.New(hubConfig, function() P.Request() end)
local progUI = DUI.NativeSkin.New(progressConfig, function() P.Request() end)
local forgeUI = DUI.NativeSkin.New(forgeConfig, function() P.Request() end)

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
    local panel = ui:FlatPanel(b, .20)
    local function paint(hover)
        local th = DUI.Style.Theme()
        local on = not b.IsEnabled or (b:IsEnabled() and b:IsEnabled() ~= 0)
        local t = b.GetFontString and b:GetFontString()
        if t then
            local col = on and th.text or th.disabled
            ui:Font(t, cfg.fontSize)
            ui:Color(t, col[1], col[2], col[3], 1)
        end
        if panel and panel.SetVertexColor then
            local alpha = hover and on and .34 or .20
            local c = th.panelBg or { .16, .17, .20 }
            panel:SetVertexColor(c[1], c[2], c[3], alpha)
        end
    end
    paint(false)
    if not b._duiScrollBtnHooked then
        b._duiScrollBtnHooked = true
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
    ui:FlatPanel(eb, .28)
    ui:Font(eb, cfg.fontSize)
end

local function skinWindow(ui, cfg, data, scrollChildren, progressBar)
    if not data or not data.frame then return end
    local f = data.frame
    if InCombatLockdown() and f:IsProtected() then
        DUI.AfterCombat("pvb-skin:" .. tostring(f), P.Refresh)
        return
    end
    if not cfg.enabled then
        if progressBar and progressBar._duiOrigTex then
            progressBar:SetStatusBarTexture(progressBar._duiOrigTex)
            local oc = progressBar._duiOrigCol
            if oc then progressBar:SetStatusBarColor(oc[1], oc[2], oc[3], oc[4] or 1) end
        end
        ui:Reset()
        return
    end

    if f:GetFrameLevel() < 8 then f:SetFrameLevel(8) end
    ui:Backdrop(f)
    local p = ui:Panel(f)
    if p then
        DUI.Style.FinishPanel(p, {
            enabled = cfg.embellish,
            intensity = .55,
            headerHeight = 48,
            glint = true,
            glintY = 48,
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
            -- Preserve PvBProgress tier-color borders on nested tier nodes while lifting them cleanly above pathCard.
            if card:GetFrameLevel() <= parentLevel then
                card:SetFrameLevel(parentLevel + 2)
            end
        elseif isInAnyScrollChild(card, scrollChildren) then
            ui:Backdrop(card)
            ui:FlatPanel(card, .24)
        else
            ui:Backdrop(card)
            local minLevel = math.max(f:GetFrameLevel() + 2, parentLevel + 2)
            if card:GetFrameLevel() < minLevel then
                card:SetFrameLevel(minLevel)
            end
            ui:Panel(card, .22)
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

    -- Accent active tab indicator
    if data.tabs and data.activeTab then
        local accent = DUI.db.general.accent
        for id, tab in pairs(data.tabs) do
            local fs = tab.GetFontString and tab:GetFontString()
            if fs then
                if id == data.activeTab then
                    ui:Color(fs, accent[1], accent[2], accent[3], 1)
                else
                    local th = DUI.Style.Theme()
                    ui:Color(fs, th.text[1], th.text[2], th.text[3], 0.85)
                end
            end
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
        if closeBtn:GetFrameLevel() < f:GetFrameLevel() + 4 then
            closeBtn:SetFrameLevel(f:GetFrameLevel() + 4)
        end
        ui:Place(closeBtn, 24, 24, "TOPRIGHT", f, "TOPRIGHT", -10, -10)
        ui:Button(closeBtn, "ui-close.tga")
    end

    local bgScroll = data.bgScroll or _G.PvBHubMoPBGScroll
    if bgScroll then
        ui:Scrollbar(bgScroll)
    end
    for _, sf in ipairs(data.scrollFrames or {}) do
        ui:Scrollbar(sf)
    end
    for _, eb in ipairs(data.editBoxes or {}) do
        skinEditBox(ui, eb, cfg)
    end

    if progressBar then
        if not progressBar._duiOrigTex then
            local tex = progressBar:GetStatusBarTexture()
            progressBar._duiOrigTex = tex and tex:GetTexture() or "Interface\\TargetingFrame\\UI-StatusBar"
            local r, g, b, a = progressBar:GetStatusBarColor()
            progressBar._duiOrigCol = { r or 0.78, g or 0.58, b or 0.20, a or 1 }
        end
        local c = DUI.db.general.accent
        progressBar:SetStatusBarTexture(DUI.Style.fill)
        progressBar:SetStatusBarColor(c[1], c[2], c[3])
    end

    if data.title then
        local c = DUI.db.general.accent
        ui:Font(data.title, cfg.fontSize + 5)
        ui:Color(data.title, c[1], c[2], c[3], 1)
    end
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
    for _, method in ipairs({ "SelectTab", "RefreshBattlegrounds" }) do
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
        local sc = _G.PvBHub.ui.bgScrollChild and { _G.PvBHub.ui.bgScrollChild } or nil
        skinWindow(hubUI, hubConfig(), _G.PvBHub.ui, sc, nil)
    end
    if _G.PvBProgress and _G.PvBProgress.ui then
        hookAddon("progress", _G.PvBProgress, progUI, progressConfig)
        skinWindow(progUI, progressConfig(), _G.PvBProgress.ui, nil, _G.PvBProgress.ui.progressBar)
    end
    if _G.PvBForge and _G.PvBForge.ui then
        hookAddon("forge", _G.PvBForge, forgeUI, forgeConfig)
        skinWindow(forgeUI, forgeConfig(), _G.PvBForge.ui, _G.PvBForge.ui.scrollChildren, nil)
    end
end

function P.Request()
    if P.queued then return end
    P.queued = true
    P.runner:SetScript("OnUpdate", function(self)
        self:SetScript("OnUpdate", nil)
        P.queued = false
        DUI.Call(P.Refresh)
    end)
end

function P.Build()
    DUI.On("ADDON_LOADED", function(_, name)
        if name == "PvBHub" or name == "PvBProgress" or name == "PvBForge" then P.Request() end
    end)
    DUI.On("PLAYER_ENTERING_WORLD", function() P.Request() end)
    P.Request()
end

DUI.RegisterModule("PvB", P)
