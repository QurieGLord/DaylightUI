local _, QUI = ...
local SB = { hooks = {}, watched = {}, extras = {}, cards = {}, coreCards = {}, runner = CreateFrame("Frame") }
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
    for _, card in pairs(SB.coreCards) do card:Hide() end
end

local function ensureCoreCard(i, parent)
    local card = SB.coreCards[i]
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
        SB.coreCards[i] = card
    end
    return card
end

local function skinCoreAbilities(root)
    local core = _G.SpellBookCoreAbilitiesFrame
    if not core then return end
    watch(core)
    ui:StripChrome(core)
    ui:Decor(core)
    ui:Backdrop(core)

    local th = QUI.Style.Theme()
    local c = QUI.db.general.accent
    local fSize = QUI.db.character.fontSize or 11
    local W = root:GetWidth()

    -- Spec heading cleanly placed below the window header
    if core.SpecName then
        ui:Font(core.SpecName, fSize + 3)
        ui:Color(core.SpecName, c[1] * 0.45 + th.text[1] * 0.55, c[2] * 0.45 + th.text[2] * 0.55, c[3] * 0.45 + th.text[3] * 0.55, 1)
        ui:Place(core.SpecName, W - 40, 22, "TOPLEFT", root, "TOPLEFT", 18, -50)
        core.SpecName:SetJustifyH("LEFT")
    end

    -- Recessed container holding stacked ability cards
    local gridBg = SB.extras.gridBg
    gridBg:ClearAllPoints()
    gridBg:SetPoint("TOPLEFT", root, "TOPLEFT", 14, -76)
    gridBg:SetPoint("BOTTOMRIGHT", root, "BOTTOMRIGHT", -14, 16)
    gridBg:SetFrameLevel(root:GetFrameLevel() + 1)
    gridBg:Show()
    ui:Panel(gridBg, .12)
    if SB.extras.sepV then SB.extras.sepV:Hide() end
    if SB.extras.sepFooter then SB.extras.sepFooter:Hide() end
    for _, card in pairs(SB.cards) do card:Hide() end
    for _, navName in ipairs({ "SpellBookPageText", "SpellBookPrevPageButton", "SpellBookNextPageButton" }) do
        if _G[navName] then ui:Alpha(_G[navName], 0) end
    end

    local list = core.Abilities or {}
    local cardW = W - 48
    local cardH = 66
    local gap = 8
    local shownIdx = 0

    for i = 1, 10 do
        local btn = list[i] or _G["SpellBookCoreAbilitiesFrameAbility" .. i]
        local card = SB.coreCards[i]
        if btn and btn:IsShown() then
            shownIdx = shownIdx + 1
            card = ensureCoreCard(i, gridBg)
            card:ClearAllPoints()
            card:SetPoint("TOPLEFT", gridBg, "TOPLEFT", 10, -10 - (shownIdx - 1) * (cardH + gap))
            card:SetSize(cardW, cardH)
            card:SetFrameLevel(gridBg:GetFrameLevel() + 1)
            card:Show()
            ui:Panel(card, .22)

            -- Strip ornate gold parchment textures around icon & place icon neatly inside card
            local icon = btn.iconTexture
            ui:Decor(btn, icon)
            ui:Backdrop(btn)
            for _, key in ipairs({ "EmptySlot", "ActiveTexture", "FutureTexture", "Background", "SlotFrame" }) do
                if btn[key] and btn[key].SetAlpha then ui:Alpha(btn[key], 0) end
            end
            local nt = btn.GetNormalTexture and btn:GetNormalTexture()
            if nt and nt ~= icon then ui:Alpha(nt, 0) end
            local hl = btn.GetHighlightTexture and btn:GetHighlightTexture()
            if hl then ui:Highlight(hl) end

            if btn:GetFrameLevel() < card:GetFrameLevel() + 2 then
                btn:SetFrameLevel(card:GetFrameLevel() + 2)
            end
            ui:Place(btn, 40, 40, "LEFT", card, "LEFT", 12, 0)
            ui:Panel(btn, .28)
            if icon then
                ui:Place(icon, 36, 36, "CENTER", btn, "CENTER", 0, 0)
                ui:Coords(icon, .07, .93, .07, .93)
                ui:Alpha(icon, 1)
            end
            if not btn.quiCoreHoverHooked then
                btn.quiCoreHoverHooked = true
                btn:HookScript("OnEnter", function()
                    if cfg().enabled and card:IsShown() then
                        local ac = QUI.db.general.accent
                        card.hover:SetVertexColor(ac[1], ac[2], ac[3], 0.11)
                        card.hover:Show()
                    end
                end)
                btn:HookScript("OnLeave", function() card.hover:Hide() end)
            end

            local textW = math.max(180, cardW - 76)
            if btn.Name then
                ui:Font(btn.Name, fSize + 1)
                ui:Color(btn.Name, th.text[1], th.text[2], th.text[3], 1)
                ui:Place(btn.Name, textW - 96, 18, "TOPLEFT", card, "TOPLEFT", 64, -9)
                btn.Name:SetJustifyH("LEFT")
            end
            if btn.RequiredLevel then
                ui:Font(btn.RequiredLevel, math.max(9, fSize - 1), true)
                ui:Color(btn.RequiredLevel, 0.94, 0.74, 0.36, 1)
                ui:Place(btn.RequiredLevel, 100, 16, "TOPRIGHT", card, "TOPRIGHT", -12, -10)
                btn.RequiredLevel:SetJustifyH("RIGHT")
            end
            if btn.InfoText then
                ui:Font(btn.InfoText, math.max(9, fSize - 1))
                ui:Color(btn.InfoText, th.muted[1], th.muted[2], th.muted[3], 1)
                ui:Place(btn.InfoText, textW, 34, "TOPLEFT", card, "TOPLEFT", 64, -27)
                btn.InfoText:SetJustifyH("LEFT")
                btn.InfoText:SetJustifyV("TOP")
            end
        elseif card then
            card:Hide()
        end
    end

    -- Adjust root height neatly if 5+ abilities are shown
    local neededH = math.max(468, 98 + shownIdx * (cardH + gap) + 18)
    ui:Size(root, W, neededH)

    -- Right-side spec tabs for Core Abilities (same sleek look as SkillLineTabs)
    local specTabs = core.SpecTabs or {}
    local tabIdx = 0
    for i = 1, 6 do
        local tab = specTabs[i]
        if tab then
            local nt = tab:GetNormalTexture()
            ui:Decor(tab, nt)
            ui:Backdrop(tab)
            if tab:IsShown() then
                ui:Place(tab, 32, 32, "TOPLEFT", root, "TOPRIGHT", 4, -48 - tabIdx * 38)
                tabIdx = tabIdx + 1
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
    for _, key in ipairs({ "FlyoutArrow", "AutoCastable", "UnlearnedFrame", "TrainFrame" }) do
        local keep = b[key] or _G["SpellButton" .. i .. key]
        if keep and keep.SetAlpha then ui:Alpha(keep, 1) end
    end
    for _, suf in ipairs({ "SlotFrame", "Background", "SpellNameBackground", "SeeTrainerString" }) do
        local o = _G["SpellButton" .. i .. suf]
        if o and o:GetObjectType() == "Texture" then ui:Alpha(o, 0) end
    end
    local nt = b.GetNormalTexture and b:GetNormalTexture()
    if nt and nt ~= icon then ui:Alpha(nt, 0) end
    local hl = b.GetHighlightTexture and b:GetHighlightTexture()
    if hl then ui:Highlight(hl) end

    local th = QUI.Style.Theme()
    local textW = math.max(100, colW - 56)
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
    local reqText = _G["SpellButton" .. i .. "RequiredLevelString"]
    if reqText then
        ui:Font(reqText, math.max(9, QUI.db.character.fontSize - 1))
        ui:Color(reqText, th.muted[1], th.muted[2], th.muted[3], 1)
        ui:Place(reqText, textW, 14, "TOPLEFT", b, "TOPRIGHT", 10, -33)
        reqText:SetJustifyH("LEFT")
    end
end

local function skinProfessions(root)
    local prof = _G.SpellBookProfessionFrame
    if not prof then return end
    ui:StripChrome(prof)
    local th = QUI.Style.Theme()
    local c = QUI.db.general.accent
    local cardW = root:GetWidth() - 32
    local primY = -50
    for idx, name in ipairs({ "PrimaryProfession1", "PrimaryProfession2" }) do
        local f = _G[name]
        if f then
            ui:Decor(f, f.icon)
            ui:Backdrop(f)
            ui:Place(f, cardW, 84, "TOPLEFT", root, "TOPLEFT", 16, primY - (idx - 1) * 92)
            ui:Panel(f, .20)
            if f.icon then
                ui:Place(f.icon, 48, 48, "LEFT", f, "LEFT", 14, 0)
                ui:Coords(f.icon, .07, .93, .07, .93)
                local unlearned = f.missingHeader and f.missingHeader:IsShown()
                if f.icon.SetDesaturated then f.icon:SetDesaturated(unlearned and true or false) end
                if unlearned then ui:Vertex(f.icon, .65, .64, .70, .40) else ui:Vertex(f.icon, 1, 1, 1, 1) end
                ui:Alpha(f.icon, 1)
            end
            if f.statusBar then
                local tex = f.statusBar:GetStatusBarTexture()
                ui:Decor(f.statusBar, tex)
                ui:FlatPanel(f.statusBar, .24)
                if tex then ui:Texture(tex, QUI.media .. "bar-center.tga") end
            end
            if f.missingHeader then
                ui:Font(f.missingHeader, QUI.db.character.fontSize + 1)
                ui:Color(f.missingHeader, c[1]*0.45+th.text[1]*0.55, c[2]*0.45+th.text[2]*0.55, c[3]*0.45+th.text[3]*0.55, 1)
                ui:Place(f.missingHeader, cardW - 92, 18, "TOPLEFT", f, "TOPLEFT", 76, -12)
                f.missingHeader:SetJustifyH("LEFT")
            end
            if f.missingText then
                ui:Font(f.missingText, math.max(9, QUI.db.character.fontSize - 1))
                ui:Color(f.missingText, th.muted[1], th.muted[2], th.muted[3], 1)
                ui:Place(f.missingText, cardW - 92, 48, "TOPLEFT", f, "TOPLEFT", 76, -32)
                f.missingText:SetJustifyH("LEFT")
                f.missingText:SetJustifyV("TOP")
            end
            for _, tkey in ipairs({ "professionName", "rank" }) do
                if f[tkey] then ui:Font(f[tkey], QUI.db.character.fontSize); ui:Color(f[tkey], th.text[1], th.text[2], th.text[3], 1) end
            end
            for _, bkey in ipairs({ "button1", "button2" }) do
                local btn = f[bkey]
                if btn then
                    local icon = btn.iconTexture or (btn:GetName() and _G[btn:GetName() .. "IconTexture"])
                    ui:Decor(btn, icon)
                    ui:Panel(btn, .22)
                    if icon then ui:Coords(icon, .07, .93, .07, .93); ui:Alpha(icon, 1) end
                end
            end
        end
    end
    local secY = -240
    for idx, name in ipairs({ "SecondaryProfession1", "SecondaryProfession2", "SecondaryProfession3", "SecondaryProfession4" }) do
        local f = _G[name]
        if f then
            ui:Decor(f, f.icon)
            ui:Backdrop(f)
            ui:Place(f, cardW, 68, "TOPLEFT", root, "TOPLEFT", 16, secY - (idx - 1) * 74)
            ui:Panel(f, .16)
            if f.icon then ui:Coords(f.icon, .07, .93, .07, .93); ui:Alpha(f.icon, 1) end
            if f.statusBar then
                local tex = f.statusBar:GetStatusBarTexture()
                ui:Decor(f.statusBar, tex)
                ui:FlatPanel(f.statusBar, .24)
                if tex then ui:Texture(tex, QUI.media .. "bar-center.tga") end
            end
            if f.missingHeader then
                ui:Font(f.missingHeader, QUI.db.character.fontSize)
                ui:Color(f.missingHeader, th.text[1], th.text[2], th.text[3], 1)
                ui:Place(f.missingHeader, 132, 20, "LEFT", f, "LEFT", 14, 0)
                f.missingHeader:SetJustifyH("LEFT")
            end
            if f.missingText then
                ui:Font(f.missingText, math.max(9, QUI.db.character.fontSize - 1))
                ui:Color(f.missingText, th.muted[1], th.muted[2], th.muted[3], 1)
                ui:Place(f.missingText, cardW - 166, 56, "LEFT", f, "LEFT", 152, 0)
                f.missingText:SetJustifyH("LEFT")
                f.missingText:SetJustifyV("MIDDLE")
            end
            for _, tkey in ipairs({ "professionName", "rank" }) do
                if f[tkey] then ui:Font(f[tkey], QUI.db.character.fontSize); ui:Color(f[tkey], th.text[1], th.text[2], th.text[3], 1) end
            end
            for _, bkey in ipairs({ "button1", "button2" }) do
                local btn = f[bkey]
                if btn then
                    local icon = btn.iconTexture or (btn:GetName() and _G[btn:GetName() .. "IconTexture"])
                    ui:Decor(btn, icon)
                    ui:Panel(btn, .22)
                    if icon then ui:Coords(icon, .07, .93, .07, .93); ui:Alpha(icon, 1) end
                end
            end
        end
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

    local isProf = _G.SpellBookProfessionFrame and _G.SpellBookProfessionFrame:IsShown()
    local isCore = (not isProf) and _G.SpellBookCoreAbilitiesFrame and _G.SpellBookCoreAbilitiesFrame:IsShown()
    local W, H = isProf and 552 or (isCore and 540 or 532), isProf and 548 or 472
    ui:Size(root, W, H)
    ui:Save(root).i = true
    root:SetHitRectInsets(0, 0, 0, 0)
    ui:StripChrome(root)
    for _, name in ipairs({
        "SpellBookPage1", "SpellBookPage2", "SpellBookFrameInset",
        "SpellBookSpellIconsFrame", "SpellBookSideTabsFrame", "SpellBookPageNavigationFrame",
        "SpellBookFramePortrait", "SpellBookFramePortraitFrame", "SpellBookCoreAbilitiesFrame",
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
    local title = _G.SpellBookFrameTitleText or _G.SpellBookTitleText
    if title then
        ui:Font(title, QUI.db.character.fontSize + 2)
        ui:Color(title, th.text[1], th.text[2], th.text[3], 1)
        ui:Place(title, W - 80, 20, "TOP", root, "TOP", 0, -12)
        title:SetJustifyH("CENTER")
    end

    local closeBtn = _G.SpellBookFrameCloseButton or _G.SpellBookCloseButton
    if closeBtn then
        if closeBtn:GetFrameLevel() < root:GetFrameLevel() + 6 then
            closeBtn:SetFrameLevel(root:GetFrameLevel() + 6)
        end
        ui:Place(closeBtn, 20, 20, "TOPRIGHT", root, "TOPRIGHT", -10, -10)
        ui:Button(closeBtn, "ui-close.tga")
    end

    if isProf then
        hideExtras()
        skinProfessions(root)
    elseif isCore then
        skinCoreAbilities(root)
    else
        for _, card in pairs(SB.coreCards) do card:Hide() end
        -- Clean symmetrical recessed container + individual spell cards in a crisp 2x6 grid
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
        sepV:SetVertexColor(c[1], c[2], c[3], .16)
        sepV:Show()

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
        local rowH = 58
        for i = 1, 12 do
            skinSpellButton(i, gridBg, colW, col1X, col2X, startY, rowH)
        end

        -- Properly oriented paging arrows: Prev = left (<), Next = right (>)
        local prev = _G.SpellBookPrevPageButton
        local nextBtn = _G.SpellBookNextPageButton
        if prev then
            ui:Alpha(prev, 1)
            ui:Place(prev, 22, 22, "BOTTOMRIGHT", root, "BOTTOMRIGHT", -44, 11)
            ui:Button(prev, "ui-chevron.tga", -math.pi / 2)
        end
        if nextBtn then
            ui:Alpha(nextBtn, 1)
            ui:Place(nextBtn, 22, 22, "BOTTOMRIGHT", root, "BOTTOMRIGHT", -16, 11)
            ui:Button(nextBtn, "ui-chevron.tga", math.pi / 2)
        end
        if _G.SpellBookPageText then
            ui:Alpha(_G.SpellBookPageText, 1)
            ui:Font(_G.SpellBookPageText, QUI.db.character.fontSize, true)
            ui:Color(_G.SpellBookPageText, th.muted[1], th.muted[2], th.muted[3], 1)
            ui:Place(_G.SpellBookPageText, 90, 18, "RIGHT", prev or root, prev and "LEFT" or "BOTTOMRIGHT", prev and -10 or -76, prev and 0 or 20)
            _G.SpellBookPageText:SetJustifyH("RIGHT")
        end
    end

    -- Right-side school/spec tabs stacked cleanly with uniform spacing and zero stock borders
    local sideIdx = 0
    for i = 1, 8 do
        local tab = _G["SpellBookSkillLineTab" .. i]
        if tab then
            local nt = tab:GetNormalTexture()
            ui:Decor(tab, nt)
            ui:Backdrop(tab)
            for _, ch in ipairs({ tab:GetChildren() }) do
                if not ui.owned[ch] and not ch.quiLightPanel then
                    ui:Decor(ch)
                    ui:Backdrop(ch)
                end
            end
            for _, suf in ipairs({ "TabardEmblem", "TabardIconFrame" }) do
                local o = tab[suf] or _G["SpellBookSkillLineTab" .. i .. suf]
                if o then ui:Alpha(o, 0) end
            end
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
    if _G.SpellBookFrameTutorialButton then ui:Alpha(_G.SpellBookFrameTutorialButton, 0) end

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
        "SpellButton_UpdateButton", "SpellBook_UpdateProfTab",
        "SpellBook_UpdateCoreAbilitiesTab", "SpellBook_UpdateWhatHasChangedTab",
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
