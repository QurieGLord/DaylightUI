local _, DUI = ...
local T = { hooks = {}, watched = {}, runner = CreateFrame("Frame") }
DUI.Talents = T

local function cfg()
    local c = DUI.db.talents
    return { enabled = c.enabled and c.standard, border = c.border, fontSize = c.fontSize, opacity = c.opacity }
end

local ui = DUI.NativeSkin.New(cfg, function() T.Request() end)
T.ui = ui

local function watch(frame)
    if not frame or T.watched[frame] then return end
    T.watched[frame] = true
    frame:HookScript("OnShow", function() T.Request() end)
end

local function skinTalentButton(b)
    if not b then return end
    ui:Decor(b)
    ui:Panel(b, .18)
    local icon = b.icon or _G[b:GetName() .. "IconTexture"]
    if icon then
        ui:Coords(icon, .07, .93, .07, .93)
    end
    local hl = b.GetHighlightTexture and b:GetHighlightTexture()
    if hl then ui:Highlight(hl) end
end

function T.SkinTalents()
    local root = _G.PlayerTalentFrame
    if not root then return end
    watch(root)
    if InCombatLockdown() and root:IsProtected() then
        DUI.AfterCombat("talents-refresh", T.Refresh)
        return
    end
    if not cfg().enabled then
        ui:Reset()
        return
    end
    ui:Decor(root)
    ui:Backdrop(root)
    if _G.PlayerTalentFrameInset then ui:Decor(_G.PlayerTalentFrameInset) end
    ui:Alpha(_G.PlayerTalentFramePortrait, 0)
    ui:Alpha(_G.PlayerTalentFramePortraitFrame, 0)
    local p = ui:Panel(root)
    if p then
        DUI.Style.FinishPanel(p, { enabled = true, intensity = .55, headerHeight = 44, glint = false })
    end
    ui:Dress(root, 0)
    if _G.PlayerTalentFrameCloseButton then
        ui:Place(_G.PlayerTalentFrameCloseButton, 22, 22, "TOPRIGHT", root, "TOPRIGHT", -8, -8)
        ui:Button(_G.PlayerTalentFrameCloseButton, "ui-close.tga")
    end
    if _G.PlayerTalentFrameActivateButton then ui:Button(_G.PlayerTalentFrameActivateButton) end
    for i = 1, 4 do
        local tab = _G["PlayerTalentFrameTab" .. i]
        if tab then ui:Button(tab) end
    end
    for i = 1, 2 do
        local specTab = _G["PlayerSpecTab" .. i]
        if specTab then
            ui:Decor(specTab)
            ui:Panel(specTab, .22)
            local nt = specTab:GetNormalTexture()
            if nt then ui:Coords(nt, .07, .93, .07, .93) end
        end
    end

    -- Specialization tab (MoP 5.4.8)
    local spec = _G.PlayerTalentFrameSpecialization
    if spec then
        ui:Decor(spec)
        if _G.PlayerTalentFrameSpecializationLearnButton then ui:Button(_G.PlayerTalentFrameSpecializationLearnButton) end
        for i = 1, 4 do
            local sb = _G["PlayerTalentFrameSpecializationSpecButton" .. i]
            if sb then
                ui:Decor(sb)
                ui:Panel(sb, .16)
                if sb.specIcon then ui:Coords(sb.specIcon, .07, .93, .07, .93) end
            end
        end
    end

    -- Pet specialization tab (Hunters in MoP)
    local petSpec = _G.PlayerTalentFramePetSpecialization
    if petSpec then
        ui:Decor(petSpec)
        if _G.PlayerTalentFramePetSpecializationLearnButton then ui:Button(_G.PlayerTalentFramePetSpecializationLearnButton) end
        for i = 1, 3 do
            local sb = _G["PlayerTalentFramePetSpecializationSpecButton" .. i]
            if sb then
                ui:Decor(sb)
                ui:Panel(sb, .16)
                if sb.specIcon then ui:Coords(sb.specIcon, .07, .93, .07, .93) end
            end
        end
    end

    -- 6-tier Talents grid (MoP 5.4.8)
    local talents = _G.PlayerTalentFrameTalents
    if talents then
        ui:Decor(talents)
        if _G.PlayerTalentFrameTalentsLearnButton then ui:Button(_G.PlayerTalentFrameTalentsLearnButton) end
        for row = 1, 6 do
            local rf = _G["PlayerTalentFrameTalentsTalentRow" .. row]
            if rf then
                ui:Decor(rf)
                ui:Panel(rf, .10)
                for col = 1, 3 do
                    skinTalentButton(_G["PlayerTalentFrameTalentsTalentRow" .. row .. "Talent" .. col])
                end
            end
        end
    end

    -- Glyphs tab (Blizzard_GlyphUI)
    local glyph = _G.GlyphFrame
    if glyph then
        watch(glyph)
        ui:Decor(glyph)
        if _G.GlyphFrameSideInset then ui:Decor(_G.GlyphFrameSideInset); ui:Panel(_G.GlyphFrameSideInset, .12) end
        if _G.GlyphFrameScrollFrame then ui:Scrollbar(_G.GlyphFrameScrollFrame) end
        if _G.GlyphFrameSearchBox then
            ui:Decor(_G.GlyphFrameSearchBox)
            ui:FlatPanel(_G.GlyphFrameSearchBox, .25)
            ui:Font(_G.GlyphFrameSearchBox, DUI.db.talents.fontSize)
        end
        if _G.GlyphFrameFilterDropDown then
            ui:Decor(_G.GlyphFrameFilterDropDown)
            ui:FlatPanel(_G.GlyphFrameFilterDropDown, .20)
        end
        if _G.GlyphFrameClearInfoFrame then ui:Decor(_G.GlyphFrameClearInfoFrame) end
    end

    if not DUI.Movers.entries["talents"] then
        DUI.Movers.Register("talents", root, cfg, {
            label = "Таланты и символы", position = true, restore = true,
            active = function() return cfg().enabled and root:IsShown() end,
        })
    end
    DUI.Movers.Position("talents", root)
end

function T.Hook()
    for _, name in ipairs({
        "PlayerTalentFrame_Update", "PlayerTalentFrame_UpdateTabs",
        "PlayerTalentFrame_UpdateSpecFrame", "PlayerTalentFrame_Refresh",
        "GlyphFrame_Update", "GlyphFrame_UpdateGlyphList",
    }) do
        if type(_G[name]) == "function" and not T.hooks[name] then
            T.hooks[name] = true
            hooksecurefunc(name, T.Request)
        end
    end
end

function T.Refresh()
    T.Hook()
    T.SkinTalents()
end

function T.Request()
    if T.queued then return end
    T.queued = true
    T.runner:SetScript("OnUpdate", function(self)
        self:SetScript("OnUpdate", nil)
        T.queued = false
        DUI.Call(T.Refresh)
    end)
end

function T.Build()
    T.Hook()
    DUI.On("ADDON_LOADED", function(_, name)
        if name == "Blizzard_TalentUI" or name == "Blizzard_GlyphUI" then T.Request() end
    end)
end

DUI.RegisterModule("Talents", T)
