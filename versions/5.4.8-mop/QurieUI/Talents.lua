local _, QUI = ...
local T = { hooks = {}, watched = {}, selectedBg = {}, extras = {}, runner = CreateFrame("Frame") }
QUI.Talents = T

local function cfg()
    local c = QUI.db.talents
    return { enabled = c.enabled and c.standard, border = c.border, fontSize = c.fontSize, opacity = c.opacity }
end

local ui = QUI.NativeSkin.New(cfg, function() T.Request() end)
T.ui = ui

local function watch(frame)
    if not frame or T.watched[frame] then return end
    T.watched[frame] = true
    frame:HookScript("OnShow", function() T.Request() end)
end

local function paintSelection(b, isSelected)
    local sel = T.selectedBg[b]
    if not sel then
        local glow = b:CreateTexture(nil, "BACKGROUND")
        glow:SetTexture(QUI.Style.white)
        glow:SetAllPoints(b)
        ui.owned[glow] = true

        local bar = b:CreateTexture(nil, "OVERLAY")
        bar:SetTexture(QUI.Style.white)
        bar:SetPoint("TOPLEFT", b, "TOPLEFT", 1, -4)
        bar:SetPoint("BOTTOMLEFT", b, "BOTTOMLEFT", 1, 4)
        bar:SetWidth(3)
        ui.owned[bar] = true

        sel = { glow = glow, bar = bar }
        T.selectedBg[b] = sel
    end
    if isSelected then
        local c = QUI.db.general.accent
        sel.glow:SetVertexColor(c[1], c[2], c[3], 0.18)
        sel.glow:Show()
        sel.bar:SetVertexColor(c[1], c[2], c[3], 0.95)
        sel.bar:Show()
    else
        sel.glow:Hide()
        sel.bar:Hide()
    end
end

local function ensureDecor(root)
    if T.extras.specSidebar then return end
    local sidebar = CreateFrame("Frame", nil, root)
    sidebar:EnableMouse(false)
    ui.owned[sidebar] = true
    T.extras.specSidebar = sidebar

    local sep = root:CreateTexture(nil, "OVERLAY")
    sep:SetTexture(QUI.Style.white)
    sep:SetWidth(1)
    ui.owned[sep] = true
    T.extras.sep = sep
end

local function hideExtras()
    if T.extras.specSidebar then T.extras.specSidebar:Hide() end
    if T.extras.sep then T.extras.sep:Hide() end
    for _, sel in pairs(T.selectedBg) do sel.glow:Hide(); sel.bar:Hide() end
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
        local th = QUI.Style.Theme()
        local c = QUI.db.general.accent
        ui:Font(label, QUI.db.talents.fontSize)
        ui:Color(label, selected and c[1] or th.text[1], selected and c[2] or th.text[2], selected and c[3] or th.text[3], 1)
    end
end

local function skinSpecPanel(root, spec, maxButtons, prefix)
    if not spec then return end
    ui:StripChrome(spec)
    for _, key in ipairs({ "bg", "bgLeft", "bgRight", "bgTop", "bgBottom", "bgTile" }) do
        if spec[key] then ui:Alpha(spec[key], 0) end
    end
    for _, ch in ipairs({ spec:GetChildren() }) do
        if not ch:GetName() and not ui.owned[ch] and not ch.quiLightPanel then
            ui:Decor(ch); ui:Backdrop(ch)
        end
    end

    local sidebar = T.extras.specSidebar
    local sep = T.extras.sep
    local c = QUI.db.general.accent
    if spec:IsShown() and sidebar then
        sidebar:ClearAllPoints()
        sidebar:SetPoint("TOPLEFT", root, "TOPLEFT", 14, -48)
        sidebar:SetPoint("BOTTOMLEFT", root, "BOTTOMLEFT", 14, 48)
        sidebar:SetWidth(206)
        sidebar:SetFrameLevel(root:GetFrameLevel() + 1)
        sidebar:Show()
        ui:Panel(sidebar, .12)

        sep:ClearAllPoints()
        sep:SetPoint("TOPLEFT", sidebar, "TOPRIGHT", 6, -4)
        sep:SetPoint("BOTTOMLEFT", sidebar, "BOTTOMRIGHT", 6, 4)
        sep:SetVertexColor(c[1], c[2], c[3], .22)
        sep:Show()
    end

    local learn = _G[prefix .. "LearnButton"]
    if learn then
        ui:Place(learn, 148, 26, "BOTTOM", root, "BOTTOM", 0, 12)
        ui:Button(learn)
    end

    local spellsScroll = spec.spellsScroll
    if spellsScroll then
        ui:StripChrome(spellsScroll)
        ui:Place(spellsScroll, root:GetWidth() - 262, root:GetHeight() - 96, "TOPLEFT", root, "TOPLEFT", 232, -48)
        ui:Panel(spellsScroll, .14)
        local sbar = spellsScroll.ScrollBar or (spellsScroll:GetName() and _G[spellsScroll:GetName() .. "ScrollBar"])
        if sbar then
            ui:Decor(sbar, sbar:GetThumbTexture())
            for _, k in ipairs({ "ScrollBarTop", "ScrollBarMiddle", "ScrollBarBottom", "trackBG", "Background" }) do
                if type(sbar[k]) == "table" then ui:Alpha(sbar[k], 0) end
            end
            ui:Scrollbar(spellsScroll, 3)
        end
        if spellsScroll.child then
            local child = spellsScroll.child
            ui:Decor(child, child.specIcon)
            if child.specIcon then
                ui:Coords(child.specIcon, .07, .93, .07, .93)
                ui:Alpha(child.specIcon, 1)
            end
            if child.ring then ui:Alpha(child.ring, 0) end
            local th = QUI.Style.Theme()
            if child.specName then ui:Font(child.specName, QUI.db.talents.fontSize + 4); ui:Color(child.specName, th.text[1], th.text[2], th.text[3], 1) end
            if child.description then ui:Font(child.description, QUI.db.talents.fontSize); ui:Color(child.description, th.muted[1], th.muted[2], th.muted[3], 1) end
            if child.roleName then ui:Font(child.roleName, QUI.db.talents.fontSize); ui:Color(child.roleName, th.text[1], th.text[2], th.text[3], 1) end
            for _, ab in ipairs({ child:GetChildren() }) do
                if ab.icon then
                    ui:Decor(ab, ab.icon)
                    ui:Coords(ab.icon, .07, .93, .07, .93); ui:Alpha(ab.icon, 1)
                    if ab.ring then ui:Alpha(ab.ring, 0) end
                    if ab.name then ui:Font(ab.name, QUI.db.talents.fontSize); ui:Color(ab.name, th.text[1], th.text[2], th.text[3], 1) end
                    if ab.subText then ui:Font(ab.subText, math.max(9, QUI.db.talents.fontSize - 1)); ui:Color(ab.subText, th.muted[1], th.muted[2], th.muted[3], 1) end
                end
            end
        end
    end

    local idx = 0
    for i = 1, maxButtons do
        local sb = _G[prefix .. "SpecButton" .. i]
        if sb then
            local keep = {}
            if sb.specIcon then keep[sb.specIcon] = true end
            if sb.roleIcon then keep[sb.roleIcon] = true end
            for _, reg in ipairs({ sb:GetRegions() }) do
                if reg:GetObjectType() == "Texture" and not ui.owned[reg] and not keep[reg] then
                    ui:Alpha(reg, 0)
                end
            end
            for _, k in ipairs({ "ring", "bg", "selectedTex", "learnedTex" }) do
                if sb[k] then ui:Alpha(sb[k], 0) end
            end
            ui:Backdrop(sb)
            if sb:IsShown() then
                ui:Place(sb, 190, 68, "TOPLEFT", root, "TOPLEFT", 22, -58 - idx * 76)
                idx = idx + 1
            end
            if sidebar and sb:GetFrameLevel() < sidebar:GetFrameLevel() + 2 then
                sb:SetFrameLevel(sidebar:GetFrameLevel() + 2)
            end
            ui:Panel(sb, .20)
            if sb.specIcon then
                ui:Place(sb.specIcon, 42, 42, "LEFT", sb, "LEFT", 10, 0)
                ui:Coords(sb.specIcon, .07, .93, .07, .93)
                ui:Alpha(sb.specIcon, 1)
            end
            if sb.roleIcon then ui:Alpha(sb.roleIcon, 1) end
            local isSel = sb.selected or (sb.selectedTex and sb.selectedTex:IsShown())
            paintSelection(sb, isSel)
            local th = QUI.Style.Theme()
            local title = sb.specName or sb.name
            if title then
                local fs = QUI.db.talents.fontSize + 1
                ui:Font(title, fs)
                local tc = isSel and th.text or th.muted
                ui:Color(title, tc[1], tc[2], tc[3], 1)
                ui:Place(title, 122, 22, "TOPLEFT", sb, "TOPLEFT", 58, -14)
                title:SetJustifyH("LEFT")
                local measured = title:GetStringWidth() or 0
                if measured > 120 then ui:Font(title, math.max(9, math.floor(fs * 118 / measured))) end
            end
        end
    end
end

function T.SkinTalents()
    local root = _G.PlayerTalentFrame
    if not root then return end
    watch(root)
    if InCombatLockdown() and root:IsProtected() then
        QUI.AfterCombat("talents-refresh", T.Refresh)
        return
    end
    if not cfg().enabled then
        hideExtras()
        ui:Reset()
        return
    end
    ui:StripChrome(root)
    local p = ui:Panel(root)
    if p then
        QUI.Style.FinishPanel(p, {
            enabled = true,
            intensity = .55,
            headerHeight = 40,
            glint = true,
            glintY = 40,
        })
    end
    ui:Dress(root, 0)
    ensureDecor(root)

    local th = QUI.Style.Theme()
    if _G.PlayerTalentFrameTitleText then
        ui:Font(_G.PlayerTalentFrameTitleText, QUI.db.talents.fontSize + 2)
        ui:Color(_G.PlayerTalentFrameTitleText, th.text[1], th.text[2], th.text[3], 1)
        ui:Place(_G.PlayerTalentFrameTitleText, root:GetWidth() - 80, 20, "TOP", root, "TOP", 0, -12)
        _G.PlayerTalentFrameTitleText:SetJustifyH("CENTER")
    end
    if _G.PlayerTalentFrameCloseButton then
        if _G.PlayerTalentFrameCloseButton:GetFrameLevel() < root:GetFrameLevel() + 8 then
            _G.PlayerTalentFrameCloseButton:SetFrameLevel(root:GetFrameLevel() + 8)
        end
        ui:Place(_G.PlayerTalentFrameCloseButton, 20, 20, "TOPRIGHT", root, "TOPRIGHT", -10, -10)
        ui:Button(_G.PlayerTalentFrameCloseButton, "ui-close.tga")
    end
    if _G.PlayerTalentFrameActivateButton then ui:Button(_G.PlayerTalentFrameActivateButton) end

    local activeTab = root.selectedTab or (PanelTemplates_GetSelectedTab and PanelTemplates_GetSelectedTab(root)) or 1
    local tabX = 14
    for i = 1, 4 do
        local tab = _G["PlayerTalentFrameTab" .. i]
        if tab and tab:IsShown() then
            local fs = tab.GetFontString and tab:GetFontString()
            local w = math.max(84, (fs and fs:GetStringWidth() or 68) + 24)
            ui:Place(tab, w, 24, "TOPLEFT", root, "BOTTOMLEFT", tabX, -4)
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

    local showSpec = (_G.PlayerTalentFrameSpecialization and _G.PlayerTalentFrameSpecialization:IsShown())
        or (_G.PlayerTalentFramePetSpecialization and _G.PlayerTalentFramePetSpecialization:IsShown())
    if not showSpec then
        if T.extras.specSidebar then T.extras.specSidebar:Hide() end
        if T.extras.sep then T.extras.sep:Hide() end
    end

    -- Specialization & Pet Specialization tabs
    skinSpecPanel(root, _G.PlayerTalentFrameSpecialization, 4, "PlayerTalentFrameSpecialization")
    skinSpecPanel(root, _G.PlayerTalentFramePetSpecialization, 3, "PlayerTalentFramePetSpecialization")

    -- 6-tier Talents grid (unlocks at level 15 in MoP)
    local talents = _G.PlayerTalentFrameTalents
    if talents then
        ui:StripChrome(talents)
        if talents.bg then ui:Alpha(talents.bg, 0) end
        if _G.PlayerTalentFrameTalentsLearnButton then
            ui:Place(_G.PlayerTalentFrameTalentsLearnButton, 148, 26, "BOTTOM", root, "BOTTOM", 0, 12)
            ui:Button(_G.PlayerTalentFrameTalentsLearnButton)
        end
        local clearTalents = _G.PlayerTalentFrameTalentsClearInfoFrame
        if clearTalents then ui:Decor(clearTalents, clearTalents.icon); if clearTalents.icon then ui:Alpha(clearTalents.icon, 1) end end
        for row = 1, 6 do
            local rf = _G["PlayerTalentFrameTalentsTalentRow" .. row]
            if rf then
                ui:Decor(rf)
                ui:Panel(rf, .14)
                if rf.level then
                    ui:Font(rf.level, QUI.db.talents.fontSize + 1, true)
                    ui:Color(rf.level, th.muted[1], th.muted[2], th.muted[3], 1)
                end
                for col = 1, 3 do
                    skinTalentButton(_G["PlayerTalentFrameTalentsTalentRow" .. row .. "Talent" .. col])
                end
            end
        end
    end

    -- Glyphs tab (Blizzard_GlyphUI, unlocks at level 25)
    local glyph = _G.GlyphFrame
    if glyph then
        watch(glyph)
        ui:StripChrome(glyph)
        if _G.GlyphFrameBackground then ui:Alpha(_G.GlyphFrameBackground, QUI.db.talents.background or 0.30) end
        if _G.GlyphFrameSpecIcon then ui:Alpha(_G.GlyphFrameSpecIcon, 1); ui:Coords(_G.GlyphFrameSpecIcon, .07, .93, .07, .93) end
        for i = 1, 2 do
            local lt = glyph["levelOverlayText" .. i]
            if lt then ui:Font(lt, QUI.db.talents.fontSize + 1); ui:Color(lt, th.text[1], th.text[2], th.text[3], 1) end
            local hdr = _G["GlyphFrameHeader" .. i]
            if hdr then ui:Decor(hdr); ui:FlatPanel(hdr, .18) end
        end
        if _G.GlyphFrameSideInset then ui:Decor(_G.GlyphFrameSideInset); ui:Panel(_G.GlyphFrameSideInset, .14) end
        if _G.GlyphFrameScrollFrame then ui:Scrollbar(_G.GlyphFrameScrollFrame) end
        if _G.GlyphFrameSearchBox then
            ui:Decor(_G.GlyphFrameSearchBox)
            ui:FlatPanel(_G.GlyphFrameSearchBox, .28)
            ui:Font(_G.GlyphFrameSearchBox, QUI.db.talents.fontSize)
        end
        if _G.GlyphFrameFilterDropDown then
            ui:DropDown(_G.GlyphFrameFilterDropDown)
        end
        local clearGlyph = _G.GlyphFrameClearInfoFrame
        if clearGlyph then ui:Decor(clearGlyph, clearGlyph.icon); if clearGlyph.icon then ui:Alpha(clearGlyph.icon, 1) end end
    end

    if not QUI.Movers.entries["talents"] then
        QUI.Movers.Register("talents", root, cfg, {
            label = "Таланты и символы", position = true, restore = true,
            active = function() return cfg().enabled and root:IsShown() end,
        })
    end
    QUI.Movers.Position("talents", root)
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
        QUI.Call(T.Refresh)
    end)
end

function T.Build()
    T.Hook()
    QUI.On("ADDON_LOADED", function(_, name)
        if name == "Blizzard_TalentUI" or name == "Blizzard_GlyphUI" then T.Request() end
    end)
end

QUI.RegisterModule("Talents", T)
