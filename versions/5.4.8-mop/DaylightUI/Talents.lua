local _, DUI = ...
local T = { hooks = {}, watched = {}, selectedBg = {}, runner = CreateFrame("Frame") }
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

local function paintSelection(b, isSelected)
    local glow = T.selectedBg[b]
    if not glow then
        glow = b:CreateTexture(nil, "BACKGROUND")
        glow:SetTexture(DUI.Style.white)
        glow:SetAllPoints(b)
        ui.owned[glow] = true
        T.selectedBg[b] = glow
    end
    if isSelected then
        local c = DUI.db.general.accent
        glow:SetVertexColor(c[1], c[2], c[3], 0.24)
        glow:Show()
    else
        glow:Hide()
    end
end

local function skinTalentButton(b)
    if not b then return end
    local name = b:GetName()
    local icon = b.icon or (name and _G[name .. "IconTexture"])
    ui:Decor(b, icon)
    ui:Backdrop(b)
    ui:Panel(b, .18)
    if icon then
        ui:Coords(icon, .07, .93, .07, .93)
        ui:Alpha(icon, 1)
    end
    for _, key in ipairs({ "Slot", "Border", "Cover", "GlowFrame", "knownSelection", "learnSelection" }) do
        local o = b[key] or (name and _G[name .. key])
        if o and o ~= icon then ui:Alpha(o, 0) end
    end
    local selected = (b.knownSelection and b.knownSelection:IsShown()) or (b.learnSelection and b.learnSelection:IsShown())
    paintSelection(b, selected)
    local hl = b.GetHighlightTexture and b:GetHighlightTexture()
    if hl then ui:Highlight(hl) end
    local label = b.name or (name and _G[name .. "Name"])
    if label then
        local th = DUI.Style.Theme()
        local c = DUI.db.general.accent
        ui:Font(label, DUI.db.talents.fontSize)
        ui:Color(label, selected and c[1] or th.text[1], selected and c[2] or th.text[2], selected and c[3] or th.text[3], 1)
    end
end

local function skinSpecPanel(spec, maxButtons, prefix)
    if not spec then return end
    ui:StripChrome(spec)
    for _, key in ipairs({ "bg", "bgLeft", "bgRight", "bgTop", "bgBottom", "bgTile" }) do
        if spec[key] then ui:Alpha(spec[key], 0) end
    end
    -- Strip Blizzard's unnamed shadow/gold-border child frames inside SpecializationFrameTemplate
    for _, ch in ipairs({ spec:GetChildren() }) do
        if not ch:GetName() and not ui.owned[ch] and not ch.duiLightPanel then
            ui:Decor(ch); ui:Backdrop(ch)
        end
    end
    local learn = _G[prefix .. "LearnButton"]
    if learn then ui:Button(learn) end
    local spellsScroll = spec.spellsScroll
    if spellsScroll then
        ui:StripChrome(spellsScroll)
        ui:Panel(spellsScroll, .14)
        if spellsScroll.child then
            local child = spellsScroll.child
            ui:Decor(child, child.specIcon)
            if child.specIcon then ui:Coords(child.specIcon, .07, .93, .07, .93) end
            if child.ring then ui:Alpha(child.ring, 0) end
            local th = DUI.Style.Theme()
            if child.specName then ui:Font(child.specName, DUI.db.talents.fontSize + 4); ui:Color(child.specName, th.text[1], th.text[2], th.text[3], 1) end
            if child.description then ui:Font(child.description, DUI.db.talents.fontSize); ui:Color(child.description, th.muted[1], th.muted[2], th.muted[3], 1) end
            if child.roleName then ui:Font(child.roleName, DUI.db.talents.fontSize); ui:Color(child.roleName, th.text[1], th.text[2], th.text[3], 1) end
            for _, ab in ipairs({ child:GetChildren() }) do
                if ab.icon then
                    ui:Decor(ab, ab.icon)
                    ui:Coords(ab.icon, .07, .93, .07, .93); ui:Alpha(ab.icon, 1)
                    if ab.ring then ui:Alpha(ab.ring, 0) end
                    if ab.name then ui:Font(ab.name, DUI.db.talents.fontSize); ui:Color(ab.name, th.text[1], th.text[2], th.text[3], 1) end
                    if ab.subText then ui:Font(ab.subText, math.max(9, DUI.db.talents.fontSize - 1)); ui:Color(ab.subText, th.muted[1], th.muted[2], th.muted[3], 1) end
                end
            end
        end
    end
    for i = 1, maxButtons do
        local sb = _G[prefix .. "SpecButton" .. i]
        if sb then
            ui:Decor(sb, sb.specIcon)
            ui:Backdrop(sb)
            ui:Panel(sb, .16)
            if sb.ring then ui:Alpha(sb.ring, 0) end
            if sb.bg then ui:Alpha(sb.bg, 0) end
            if sb.selectedTex then ui:Alpha(sb.selectedTex, 0) end
            if sb.specIcon then ui:Coords(sb.specIcon, .07, .93, .07, .93); ui:Alpha(sb.specIcon, 1) end
            if sb.roleIcon then ui:Alpha(sb.roleIcon, 1) end
            local isSel = sb.selected or (sb.selectedTex and sb.selectedTex:IsShown())
            paintSelection(sb, isSel)
            local th = DUI.Style.Theme()
            local c = DUI.db.general.accent
            local title = sb.specName or sb.name
            if title then
                ui:Font(title, DUI.db.talents.fontSize + 1)
                ui:Color(title, isSel and c[1] or th.text[1], isSel and c[2] or th.text[2], isSel and c[3] or th.text[3], 1)
            end
        end
    end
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
        for _, g in pairs(T.selectedBg) do g:Hide() end
        ui:Reset()
        return
    end
    ui:StripChrome(root)
    local p = ui:Panel(root)
    if p then
        DUI.Style.FinishPanel(p, { enabled = true, intensity = .55, headerHeight = 44, glint = false })
    end
    ui:Dress(root, 0)
    if _G.PlayerTalentFrameTitleText then
        local th = DUI.Style.Theme()
        ui:Font(_G.PlayerTalentFrameTitleText, DUI.db.talents.fontSize + 2)
        ui:Color(_G.PlayerTalentFrameTitleText, th.text[1], th.text[2], th.text[3], 1)
    end
    if _G.PlayerTalentFrameCloseButton then
        ui:Place(_G.PlayerTalentFrameCloseButton, 22, 22, "TOPRIGHT", root, "TOPRIGHT", -8, -8)
        ui:Button(_G.PlayerTalentFrameCloseButton, "ui-close.tga")
    end
    if _G.PlayerTalentFrameActivateButton then ui:Button(_G.PlayerTalentFrameActivateButton) end
    local activeTab = root.selectedTab or (PanelTemplates_GetSelectedTab and PanelTemplates_GetSelectedTab(root)) or 1
    local tabX = 12
    for i = 1, 4 do
        local tab = _G["PlayerTalentFrameTab" .. i]
        if tab and tab:IsShown() then
            local fs = tab.GetFontString and tab:GetFontString()
            local w = math.max(84, (fs and fs:GetStringWidth() or 68) + 24)
            ui:Place(tab, w, 24, "TOPLEFT", root, "BOTTOMLEFT", tabX, -2)
            ui:Button(tab)
            ui:SetButtonActive(tab, i == activeTab)
            tabX = tabX + w + 4
        end
    end
    local activeGroup = GetActiveSpecGroup and GetActiveSpecGroup() or 1
    for i = 1, 2 do
        local specTab = _G["PlayerSpecTab" .. i]
        if specTab then
            local nt = specTab:GetNormalTexture()
            ui:Decor(specTab, nt)
            ui:Panel(specTab, .22)
            if nt then ui:Coords(nt, .07, .93, .07, .93); ui:Alpha(nt, 1) end
            paintSelection(specTab, i == activeGroup)
        end
    end
    for _, help in ipairs({ _G.PlayerTalentFrameSpecializationTutorialButton, _G.PlayerTalentFrameTalentsTutorialButton }) do
        if help then ui:Alpha(help, 0) end
    end

    -- Specialization & Pet Specialization tabs
    skinSpecPanel(_G.PlayerTalentFrameSpecialization, 4, "PlayerTalentFrameSpecialization")
    skinSpecPanel(_G.PlayerTalentFramePetSpecialization, 3, "PlayerTalentFramePetSpecialization")

    -- 6-tier Talents grid
    local talents = _G.PlayerTalentFrameTalents
    if talents then
        ui:StripChrome(talents)
        if talents.bg then ui:Alpha(talents.bg, 0) end
        if _G.PlayerTalentFrameTalentsLearnButton then ui:Button(_G.PlayerTalentFrameTalentsLearnButton) end
        local clearTalents = _G.PlayerTalentFrameTalentsClearInfoFrame
        if clearTalents then ui:Decor(clearTalents, clearTalents.icon); if clearTalents.icon then ui:Alpha(clearTalents.icon, 1) end end
        local th = DUI.Style.Theme()
        for row = 1, 6 do
            local rf = _G["PlayerTalentFrameTalentsTalentRow" .. row]
            if rf then
                ui:Decor(rf)
                ui:Panel(rf, .12)
                if rf.level then
                    ui:Font(rf.level, DUI.db.talents.fontSize + 1, true)
                    ui:Color(rf.level, th.muted[1], th.muted[2], th.muted[3], 1)
                end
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
        ui:StripChrome(glyph)
        if _G.GlyphFrameBackground then ui:Alpha(_G.GlyphFrameBackground, DUI.db.talents.background or 0.30) end
        if _G.GlyphFrameSpecIcon then ui:Alpha(_G.GlyphFrameSpecIcon, 1); ui:Coords(_G.GlyphFrameSpecIcon, .07, .93, .07, .93) end
        local th = DUI.Style.Theme()
        for i = 1, 2 do
            local lt = glyph["levelOverlayText" .. i]
            if lt then ui:Font(lt, DUI.db.talents.fontSize + 1); ui:Color(lt, th.text[1], th.text[2], th.text[3], 1) end
            local hdr = _G["GlyphFrameHeader" .. i]
            if hdr then ui:Decor(hdr); ui:FlatPanel(hdr, .18) end
        end
        if _G.GlyphFrameSideInset then ui:Decor(_G.GlyphFrameSideInset); ui:Panel(_G.GlyphFrameSideInset, .14) end
        if _G.GlyphFrameScrollFrame then ui:Scrollbar(_G.GlyphFrameScrollFrame) end
        if _G.GlyphFrameSearchBox then
            ui:Decor(_G.GlyphFrameSearchBox)
            ui:FlatPanel(_G.GlyphFrameSearchBox, .28)
            ui:Font(_G.GlyphFrameSearchBox, DUI.db.talents.fontSize)
        end
        if _G.GlyphFrameFilterDropDown then
            ui:Decor(_G.GlyphFrameFilterDropDown)
            ui:FlatPanel(_G.GlyphFrameFilterDropDown, .22)
        end
        local clearGlyph = _G.GlyphFrameClearInfoFrame
        if clearGlyph then ui:Decor(clearGlyph, clearGlyph.icon); if clearGlyph.icon then ui:Alpha(clearGlyph.icon, 1) end end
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
