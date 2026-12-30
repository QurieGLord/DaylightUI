local _, QUI = ...
local SB = { hooks = {}, watched = {}, extras = {}, cards = {}, runner = CreateFrame("Frame") }
QUI.SpellBook = SB

local function cfg()
    local c = QUI.db.character
    return { enabled = c.enabled, border = c.border, fontSize = c.fontSize, opacity = c.opacity }
end

local ui = QUI.NativeSkin.New(cfg, function() SB.Request() end)
SB.ui = ui

local function watch(frame)
    if not frame or SB.watched[frame] then return end
    SB.watched[frame] = true
    frame:HookScript("OnShow", function() SB.Request() end)
end

local function ensureDecor(root)
    if SB.extras.gridBg then return end
    local gridBg = CreateFrame("Frame", nil, root)
    gridBg:EnableMouse(false)
    ui.owned[gridBg] = true
    SB.extras.gridBg = gridBg

    local sepV = gridBg:CreateTexture(nil, "OVERLAY")
    sepV:SetTexture(QUI.Style.white)
    sepV:SetWidth(1)
    ui.owned[sepV] = true
    SB.extras.sepV = sepV

    local sepFooter = root:CreateTexture(nil, "OVERLAY")
    sepFooter:SetTexture(QUI.Style.white)
    sepFooter:SetHeight(1)
    ui.owned[sepFooter] = true
    SB.extras.sepFooter = sepFooter
end

local function hideExtras()
    if SB.extras.gridBg then SB.extras.gridBg:Hide() end
    if SB.extras.sepFooter then SB.extras.sepFooter:Hide() end
    for _, card in pairs(SB.cards) do card:Hide() end
end

local function ensureCard(i, parent)
    local card = SB.cards[i]
    if not card then
        card = CreateFrame("Frame", nil, parent)
        card:EnableMouse(false)
        ui.owned[card] = true
        local hover = card:CreateTexture(nil, "OVERLAY")
        hover:SetTexture(QUI.Style.white)
        hover:SetAllPoints(card)
        hover:Hide()
        ui.owned[hover] = true
        card.hover = hover
        SB.cards[i] = card
    end
    return card
end

local function skinSpellButton(i, gridBg, colW, col1X, col2X, startY, rowH)
    local b = _G["SpellButton" .. i]
    local card = ensureCard(i, gridBg)
    if not b or not b:IsShown() then
        card:Hide()
        return
    end
    local col = (i - 1) % 2
    local row = math.floor((i - 1) / 2)
    local x = col == 0 and col1X or col2X
    local y = startY - row * rowH

    card:ClearAllPoints()
    card:SetPoint("TOPLEFT", gridBg, "TOPLEFT", x, y)
    card:SetSize(colW, 50)
    card:SetFrameLevel(gridBg:GetFrameLevel() + 1)
    card:Show()
    ui:Panel(card, .20)

    if b:GetFrameLevel() < card:GetFrameLevel() + 2 then
        b:SetFrameLevel(card:GetFrameLevel() + 2)
    end
    ui:Place(b, 34, 34, "LEFT", card, "LEFT", 8, 0)
    if not b.quiCardHoverHooked then
        b.quiCardHoverHooked = true
        b:HookScript("OnEnter", function()
            if cfg().enabled and card:IsShown() then
                local ac = QUI.db.general.accent
                card.hover:SetVertexColor(ac[1], ac[2], ac[3], 0.11)
                card.hover:Show()
            end
        end)
        b:HookScript("OnLeave", function() card.hover:Hide() end)
    end

    local icon = _G["SpellButton" .. i .. "IconTexture"]
    ui:Decor(b, icon)
    ui:Backdrop(b)
    ui:Panel(b, .26)
    if icon then
        ui:Place(icon, 30, 30, "CENTER", b, "CENTER", 0, 0)
        ui:Coords(icon, .07, .93, .07, .93)
        ui:Alpha(icon, 1)
    end
    for _, key in ipairs({ "AutoCastable", "AutoCast" }) do
        local keep = b[key] or _G["SpellButton" .. i .. key]
        if keep and keep.SetAlpha then ui:Alpha(keep, 1) end
    end
    for _, suf in ipairs({ "SlotFrame", "Background" }) do
        local o = _G["SpellButton" .. i .. suf]
        if o and o:GetObjectType() == "Texture" then ui:Alpha(o, 0) end
    end
    local nt = b.GetNormalTexture and b:GetNormalTexture()
    if nt and nt ~= icon then ui:Alpha(nt, 0) end
    local hl = b.GetHighlightTexture and b:GetHighlightTexture()
    if hl then ui:Highlight(hl) end

    local th = QUI.Style.Theme()
    local textW = math.max(96, colW - 56)
    local nameText = _G["SpellButton" .. i .. "SpellName"]
    if nameText then
        ui:Font(nameText, QUI.db.character.fontSize)
        ui:Color(nameText, th.text[1], th.text[2], th.text[3], 1)
        ui:Place(nameText, textW, 24, "TOPLEFT", b, "TOPRIGHT", 10, 1)
        nameText:SetJustifyH("LEFT")
        nameText:SetJustifyV("TOP")
    end
    local subText = _G["SpellButton" .. i .. "SubSpellName"]
    if subText then
        ui:Font(subText, math.max(9, QUI.db.character.fontSize - 1))
        ui:Color(subText, th.muted[1], th.muted[2], th.muted[3], 1)
        ui:Place(subText, textW, 14, "TOPLEFT", b, "TOPRIGHT", 10, -21)
        subText:SetJustifyH("LEFT")
    end
end

function SB.Skin()
    local root = _G.SpellBookFrame
    if not root then return end
    watch(root)
    if InCombatLockdown() then
        QUI.AfterCombat("spellbook-refresh", SB.Refresh)
        return
    end
    if not cfg().enabled then
        hideExtras()
        ui:Reset()
        return
    end

    local W, H = 488, 466
    ui:Size(root, W, H)
    ui:Save(root).i = true
    root:SetHitRectInsets(0, 0, 0, 0)
    ui:StripChrome(root)
    for _, name in ipairs({
        "SpellBookPage1", "SpellBookPage2", "SpellBookFrameInset",
        "SpellBookSpellIconsFrame", "SpellBookSideTabsFrame", "SpellBookPageNavigationFrame",
        "SpellBookFramePortrait", "SpellBookFramePortraitFrame",
    }) do
        local o = _G[name]
        if o then
            if o.GetRegions then ui:Decor(o); ui:Backdrop(o) else ui:Alpha(o, 0) end
        end
    end

    local p = ui:Panel(root)
    if p then
        QUI.Style.FinishPanel(p, {
            enabled = QUI.db.character.embellish,
            intensity = .55,
            headerHeight = 40,
            glint = true,
            glintY = 40,
        })
    end
    ui:Dress(root, 0)
    ensureDecor(root)

    local th = QUI.Style.Theme()
    local c = QUI.db.general.accent
    local title = _G.SpellBookTitleText or _G.SpellBookFrameTitleText
    if title then
        ui:Font(title, QUI.db.character.fontSize + 2)
        ui:Color(title, th.text[1], th.text[2], th.text[3], 1)
        ui:Place(title, W - 80, 20, "TOP", root, "TOP", 0, -12)
        title:SetJustifyH("CENTER")
    end

    local closeBtn = _G.SpellBookCloseButton or _G.SpellBookFrameCloseButton
    if closeBtn then
        if closeBtn:GetFrameLevel() < root:GetFrameLevel() + 6 then
            closeBtn:SetFrameLevel(root:GetFrameLevel() + 6)
        end
        ui:Place(closeBtn, 20, 20, "TOPRIGHT", root, "TOPRIGHT", -10, -10)
        ui:Button(closeBtn, "ui-close.tga")
    end

    local gridBg = SB.extras.gridBg
    gridBg:ClearAllPoints()
    gridBg:SetPoint("TOPLEFT", root, "TOPLEFT", 14, -48)
    gridBg:SetPoint("BOTTOMRIGHT", root, "BOTTOMRIGHT", -14, 46)
    gridBg:SetFrameLevel(root:GetFrameLevel() + 1)
    gridBg:Show()
    ui:Panel(gridBg, .12)

    local sepV = SB.extras.sepV
    sepV:ClearAllPoints()
    sepV:SetPoint("TOP", gridBg, "TOP", 0, -10)
    sepV:SetPoint("BOTTOM", gridBg, "BOTTOM", 0, 10)
    sepV:SetVertexColor(c[1], c[2], c[3], .18)

    local sepF = SB.extras.sepFooter
    sepF:ClearAllPoints()
    sepF:SetPoint("BOTTOMLEFT", root, "BOTTOMLEFT", 14, 42)
    sepF:SetPoint("BOTTOMRIGHT", root, "BOTTOMRIGHT", -14, 42)
    sepF:SetVertexColor(c[1], c[2], c[3], .18)
    sepF:Show()

    local innerW = W - 28
    local colW = math.floor((innerW - 36) / 2)
    local col1X = 10
    local col2X = 10 + colW + 16
    local startY = -12
    local rowH = 57
    for i = 1, 12 do
        skinSpellButton(i, gridBg, colW, col1X, col2X, startY, rowH)
    end

    if _G.ShowAllSpellRanksCheckBox then
        ui:CheckBox(_G.ShowAllSpellRanksCheckBox, 16)
        ui:Place(_G.ShowAllSpellRanksCheckBox, 16, 16, "BOTTOMLEFT", root, "BOTTOMLEFT", 16, 14)
    end

    local prev = _G.SpellBookPrevPageButton
    local nextBtn = _G.SpellBookNextPageButton
    if prev then
        ui:Place(prev, 22, 22, "BOTTOMRIGHT", root, "BOTTOMRIGHT", -44, 11)
        ui:Button(prev, "ui-chevron.tga", -math.pi / 2)
    end
    if nextBtn then
        ui:Place(nextBtn, 22, 22, "BOTTOMRIGHT", root, "BOTTOMRIGHT", -16, 11)
        ui:Button(nextBtn, "ui-chevron.tga", math.pi / 2)
    end
    if _G.SpellBookPageText then
        ui:Font(_G.SpellBookPageText, QUI.db.character.fontSize, true)
        ui:Color(_G.SpellBookPageText, th.muted[1], th.muted[2], th.muted[3], 1)
        ui:Place(_G.SpellBookPageText, 90, 18, "RIGHT", prev or root, prev and "LEFT" or "BOTTOMRIGHT", prev and -10 or -76, prev and 0 or 20)
        _G.SpellBookPageText:SetJustifyH("RIGHT")
    end

    -- Right-side school tabs stacked cleanly
    local sideIdx = 0
    for i = 1, 8 do
        local tab = _G["SpellBookSkillLineTab" .. i]
        if tab then
            local nt = tab:GetNormalTexture()
            ui:Decor(tab, nt)
            ui:Backdrop(tab)
            if tab:IsShown() then
                ui:Place(tab, 32, 32, "TOPLEFT", root, "TOPRIGHT", 4, -48 - sideIdx * 38)
                sideIdx = sideIdx + 1
            end
            ui:Panel(tab, .22)
            if nt then
                ui:Place(nt, 28, 28, "CENTER", tab, "CENTER", 0, 0)
                ui:Coords(nt, .07, .93, .07, .93)
                ui:Alpha(nt, 1)
            end
            local checked = tab.GetCheckedTexture and tab:GetCheckedTexture()
            if checked then
                ui:Texture(checked, QUI.media .. "action-checked.tga")
                ui:Coords(checked, 0, 1, 0, 1)
                ui:Vertex(checked, c[1], c[2], c[3], .85)
                ui:Alpha(checked, 1)
            end
            local hl = tab.GetHighlightTexture and tab:GetHighlightTexture()
            if hl then ui:Highlight(hl) end
        end
    end

    -- Bottom tabs
    local activeTab = root.bookType
    local tabX = 14
    for i = 1, 5 do
        local tab = _G["SpellBookFrameTabButton" .. i]
        if tab and tab:IsShown() then
            local fs = tab.GetFontString and tab:GetFontString()
            local w = math.max(82, (fs and fs:GetStringWidth() or 64) + 24)
            ui:Place(tab, w, 24, "TOPLEFT", root, "BOTTOMLEFT", tabX, -4)
            ui:Button(tab)
            local isAct = (tab.bookType and tab.bookType == activeTab) or (tab.IsEnabled and not tab:IsEnabled())
            ui:SetButtonActive(tab, isAct)
            tabX = tabX + w + 4
        end
    end

    if not QUI.Movers.entries["spellbook"] then
        QUI.Movers.Register("spellbook", root, cfg, {
            label = "Книга заклинаний", position = true, restore = true,
            active = function() return cfg().enabled and root:IsShown() end,
        })
    end
    QUI.Movers.Position("spellbook", root)
end

function SB.Hook()
    for _, name in ipairs({
        "SpellBookFrame_Update", "SpellBookFrame_UpdateSpells",
        "SpellBookFrame_UpdateSkillLineTabs", "SpellBookFrame_UpdatePages",
        "SpellButton_UpdateButton",
    }) do
        if type(_G[name]) == "function" and not SB.hooks[name] then
            SB.hooks[name] = true
            hooksecurefunc(name, SB.Request)
        end
    end
end

function SB.Refresh()
    SB.Hook()
    SB.Skin()
end

function SB.Request()
    if SB.queued then return end
    SB.queued = true
    SB.runner:SetScript("OnUpdate", function(self)
        self:SetScript("OnUpdate", nil)
        SB.queued = false
        QUI.Call(SB.Refresh)
    end)
end

function SB.Build()
    SB.Hook()
end

QUI.RegisterModule("SpellBook", SB)
