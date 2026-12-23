local _, DUI = ...
local P = { hooks = {}, watched = {}, gladiusPanels = {}, runner = CreateFrame("Frame") }
DUI.PVP = P

local function pvpCfg()
    local c = DUI.db.pvp
    return { enabled = c.enabled, border = c.border, fontSize = c.fontSize, opacity = c.opacity }
end

local ui = DUI.NativeSkin.New(pvpCfg, function() P.Request() end)
P.ui = ui

local function watch(frame)
    if not frame or P.watched[frame] then return end
    P.watched[frame] = true
    frame:HookScript("OnShow", function() P.Request() end)
end

-- Skin MoP 5.4.8 Blizzard_PVPUI (PVPUIFrame: HonorFrame, ConquestFrame, WarGamesFrame)
function P.SkinBlizzardPVP()
    local root = _G.PVPUIFrame
    if not root then return end
    watch(root)
    if InCombatLockdown() and root:IsProtected() then
        DUI.AfterCombat("pvp-refresh", P.Refresh)
        return
    end
    if not DUI.db.pvp.enabled then
        ui:Reset()
        return
    end
    ui:StripChrome(root)
    local p = ui:Panel(root)
    if p then
        DUI.Style.FinishPanel(p, { enabled = DUI.db.pvp.embellish, intensity = .6, headerHeight = 44, glint = false })
    end
    ui:Dress(root, 0)
    if _G.PVPUIFrameCloseButton then
        ui:Place(_G.PVPUIFrameCloseButton, 22, 22, "TOPRIGHT", root, "TOPRIGHT", -8, -8)
        ui:Button(_G.PVPUIFrameCloseButton, "ui-close.tga")
    end

    local queue = _G.PVPQueueFrame
    if queue then
        ui:Decor(queue)
        for i = 1, 3 do
            local cat = queue["CategoryButton" .. i]
            if cat then
                ui:Decor(cat, cat.Icon)
                ui:Panel(cat, .18)
                if cat.Icon then ui:Coords(cat.Icon, .07, .93, .07, .93); ui:Alpha(cat.Icon, 1) end
                local hl = cat.GetHighlightTexture and cat:GetHighlightTexture()
                if hl then ui:Highlight(hl) end
            end
        end
    end

    -- Bottom tabs on PVPUIFrame
    local activeTab = root.selectedTab or (PanelTemplates_GetSelectedTab and PanelTemplates_GetSelectedTab(root)) or 1
    local tabX = 12
    for i = 1, 2 do
        local tab = _G["PVPUIFrameTab" .. i]
        if tab and tab:IsShown() then
            local fs = tab.GetFontString and tab:GetFontString()
            local w = math.max(92, (fs and fs:GetStringWidth() or 72) + 24)
            ui:Place(tab, w, 24, "TOPLEFT", root, "BOTTOMLEFT", tabX, -2)
            ui:Button(tab)
            ui:SetButtonActive(tab, i == activeTab)
            tabX = tabX + w + 4
        end
    end

    local honor = _G.HonorFrame
    if honor then
        ui:Decor(honor)
        if honor.Inset then ui:Decor(honor.Inset); ui:Panel(honor.Inset, .12) end
        if honor.BonusFrame then
            ui:Decor(honor.BonusFrame)
            for _, key in ipairs({ "RandomBGButton", "CallToArmsButton", "Arena1Button", "WorldPVP1Button", "WorldPVP2Button" }) do
                local b = honor.BonusFrame[key]
                if b then ui:Decor(b); ui:Panel(b, .16); local hl = b.GetHighlightTexture and b:GetHighlightTexture(); if hl then ui:Highlight(hl) end end
            end
        end
        if _G.HonorFrameSpecificFrameScrollBar then ui:Scrollbar(_G.HonorFrameSpecificFrame) end
        if _G.HonorFrameSoloQueueButton then ui:Button(_G.HonorFrameSoloQueueButton) end
        if _G.HonorFrameGroupQueueButton then ui:Button(_G.HonorFrameGroupQueueButton) end
        if _G.HonorFrameTypeDropDown then ui:Decor(_G.HonorFrameTypeDropDown); ui:FlatPanel(_G.HonorFrameTypeDropDown, .20) end
    end

    local conquest = _G.ConquestFrame
    if conquest then
        ui:Decor(conquest)
        if conquest.Inset then ui:Decor(conquest.Inset); ui:Panel(conquest.Inset, .12) end
        if conquest.ShadowOverlay then ui:Alpha(conquest.ShadowOverlay, 0) end
        if conquest.ConquestBar then
            ui:Decor(conquest.ConquestBar)
            ui:FlatPanel(conquest.ConquestBar, .20)
        end
        for _, key in ipairs({ "Arena2v2", "Arena3v3", "Arena5v5", "RatedBG" }) do
            local b = conquest[key]
            if b then ui:Decor(b); ui:Panel(b, .16) end
        end
        if conquest.JoinButton then ui:Button(conquest.JoinButton) end
    end

    local teams = _G.PVPArenaTeamsFrame
    if teams then
        ui:Decor(teams)
        if teams.Inset then ui:Decor(teams.Inset); ui:Panel(teams.Inset, .12) end
        if teams.AddMemberButton then ui:Button(teams.AddMemberButton) end
    end

    local wargames = _G.WarGamesFrame
    if wargames then
        ui:Decor(wargames)
        if wargames.RightInset then ui:Decor(wargames.RightInset); ui:Panel(wargames.RightInset, .12) end
        if _G.WarGamesFrameScrollFrame then ui:Scrollbar(_G.WarGamesFrameScrollFrame) end
        if _G.WarGamesFrameInfoScrollFrame then ui:Scrollbar(_G.WarGamesFrameInfoScrollFrame) end
        if _G.WarGameStartButton then ui:Button(_G.WarGameStartButton) end
        if _G.WarGamesFrameDescription then
            local th = DUI.Style.Theme()
            ui:Color(_G.WarGamesFrameDescription, th.text[1], th.text[2], th.text[3], 1)
        end
    end

    if not DUI.Movers.entries["pvp"] then
        DUI.Movers.Register("pvp", root, pvpCfg, {
            label = "PvP", position = true, restore = true,
            active = function() return DUI.db.pvp.enabled and root:IsShown() end,
        })
    end
    DUI.Movers.Position("pvp", root)
end

-- Skin Gladius 3.3.6 (MoP 5.4.8) arena frames
local function skinGladiusFrame(frame)
    if not frame then return end
    local on = DUI.db.pvp.enabled and DUI.db.pvp.gladius
    local p = P.gladiusPanels[frame]
    if not p then
        p = DUI.Style.LightPanel(frame, function() return { border = DUI.db.pvp.border, opacity = DUI.db.pvp.opacity } end)
        p.duiPvpOwned = true
        P.gladiusPanels[frame] = p
    end
    if not on then
        p.duiEnabled = false
        p:Hide()
        if frame.duiSavedBackdrop and frame.SetBackdrop then
            frame:SetBackdrop(frame.duiSavedBackdrop)
            if frame.duiSavedBg and #frame.duiSavedBg >= 3 then frame:SetBackdropColor(unpack(frame.duiSavedBg)) end
            if frame.duiSavedEdge and #frame.duiSavedEdge >= 3 then frame:SetBackdropBorderColor(unpack(frame.duiSavedEdge)) end
        end
        return
    end
    if frame.GetBackdrop and not frame.duiSavedBackdrop then
        frame.duiSavedBackdrop = frame:GetBackdrop()
        frame.duiSavedBg = { frame:GetBackdropColor() }
        frame.duiSavedEdge = { frame:GetBackdropBorderColor() }
    end
    if frame.SetBackdrop then frame:SetBackdrop(nil) end
    p.duiEnabled = true
    p:Show()
    DUI.Style.PaintPanel(p, { border = DUI.db.pvp.border, opacity = DUI.db.pvp.opacity })
    for _, child in ipairs({ frame:GetChildren() }) do
        if not child.duiPvpOwned and not child.duiLightPanel then
            if child:GetObjectType() == "StatusBar" then
                local tex = child:GetStatusBarTexture()
                if tex then tex:SetTexture(DUI.media .. "bar-center.tga") end
            end
            for _, reg in ipairs({ child:GetRegions() }) do
                if reg:GetObjectType() == "FontString" then
                    local _, sz = reg:GetFont()
                    reg:SetFont(DUI.Style.Font(), math.max(9, math.min(14, sz or DUI.db.pvp.fontSize)), "")
                end
            end
        end
    end
end

function P.SkinGladius()
    if not _G.Gladius then return end
    if InCombatLockdown() then
        DUI.AfterCombat("pvp-gladius", P.SkinGladius)
        return
    end
    for i = 1, 5 do
        local f = _G["GladiusButtonFramearena" .. i]
        if f then skinGladiusFrame(f) end
    end
end

function P.Hook()
    for _, name in ipairs({
        "PVPUIFrame_ShowFrame", "HonorFrame_UpdateQueueButtons",
        "HonorFrameBonusFrame_Update", "HonorFrameSpecificList_Update",
        "ConquestFrame_Update", "WarGamesFrame_Update",
        "PVPArenaTeamsFrame_ShowTeam", "PVPArenaTeamsFrame_UpdateTeams",
    }) do
        if type(_G[name]) == "function" and not P.hooks[name] then
            P.hooks[name] = true
            hooksecurefunc(name, P.Request)
        end
    end
    local g = _G.Gladius
    if g and not P.hooks.Gladius then
        P.hooks.Gladius = true
        for _, method in ipairs({ "UpdateFrame", "UpdateUnit" }) do
            if type(g[method]) == "function" then
                hooksecurefunc(g, method, function() P.Request() end)
            end
        end
    end
end

function P.Refresh()
    P.Hook()
    P.SkinBlizzardPVP()
    P.SkinGladius()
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
    P.Hook()
    DUI.On("ADDON_LOADED", function(_, name)
        if name == "Blizzard_PVPUI" or name == "Gladius" then P.Request() end
    end)
end

DUI.RegisterModule("PVP", P)
