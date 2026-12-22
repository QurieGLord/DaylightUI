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
    ui:Decor(root)
    ui:Backdrop(root)
    ui:Alpha(_G.PVPUIFramePortrait, 0)
    ui:Alpha(_G.PVPUIFramePortraitFrame, 0)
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
                ui:Decor(cat)
                ui:Panel(cat, .18)
                if cat.Icon then ui:Coords(cat.Icon, .07, .93, .07, .93) end
            end
        end
    end

    local honor = _G.HonorFrame
    if honor then
        ui:Decor(honor)
        if honor.Inset then ui:Decor(honor.Inset); ui:Panel(honor.Inset, .12) end
        if honor.RoleInset then ui:Decor(honor.RoleInset); ui:Panel(honor.RoleInset, .12) end
        if _G.HonorFrameSpecificFrameScrollBar then ui:Scrollbar(_G.HonorFrameSpecificFrame) end
        if _G.HonorFrameQueueButton then ui:Button(_G.HonorFrameQueueButton) end
        if _G.HonorFrameSoloQueueButton then ui:Button(_G.HonorFrameSoloQueueButton) end
        if _G.HonorFrameGroupQueueButton then ui:Button(_G.HonorFrameGroupQueueButton) end
        if _G.HonorFrameTypeDropDown then ui:Decor(_G.HonorFrameTypeDropDown); ui:FlatPanel(_G.HonorFrameTypeDropDown, .20) end
    end

    local conquest = _G.ConquestFrame
    if conquest then
        ui:Decor(conquest)
        if conquest.Inset then ui:Decor(conquest.Inset); ui:Panel(conquest.Inset, .12) end
        for _, key in ipairs({ "Arena2v2", "Arena3v3", "Arena5v5", "RatedBG" }) do
            local b = conquest[key]
            if b then ui:Decor(b); ui:Panel(b, .16) end
        end
        if _G.ConquestJoinButton then ui:Button(_G.ConquestJoinButton) end
    end

    local wargames = _G.WarGamesFrame
    if wargames then
        ui:Decor(wargames)
        if wargames.RightInset then ui:Decor(wargames.RightInset); ui:Panel(wargames.RightInset, .12) end
        if _G.WarGamesFrameScrollFrame then ui:Scrollbar(_G.WarGamesFrameScrollFrame) end
        if _G.WarGamesFrameInfoScrollFrame then ui:Scrollbar(_G.WarGamesFrameInfoScrollFrame) end
        if _G.WarGameStartButton then ui:Button(_G.WarGameStartButton) end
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
        return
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
    for i = 1, 5 do
        local f = _G["GladiusButtonFramearena" .. i]
        if f then skinGladiusFrame(f) end
    end
end

function P.Hook()
    for _, name in ipairs({
        "PVPUIFrame_ShowFrame", "HonorFrame_UpdateQueueButtons",
        "ConquestFrame_Update", "WarGamesFrame_Update",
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
