local _, QUI = ...
local P = { hooks = {}, watched = {}, gladiusPanels = {}, selectedBg = {}, extras = {}, runner = CreateFrame("Frame") }
QUI.PVP = P

local function pvpCfg()
    local c = QUI.db.pvp
    return { enabled = c.enabled, border = c.border, fontSize = c.fontSize, opacity = c.opacity }
end

local ui = QUI.NativeSkin.New(pvpCfg, function() P.Request() end)
P.ui = ui

local function watch(frame)
    if not frame or P.watched[frame] then return end
    P.watched[frame] = true
    frame:HookScript("OnShow", function() P.Request() end)
end

local function paintSelection(b, isSelected)
    local sel = P.selectedBg[b]
    if not sel then
        local glow = b:CreateTexture(nil, "BORDER")
        glow:SetTexture(QUI.Style.white)
        glow:SetAllPoints(b)
        ui.owned[glow] = true

        local bar = b:CreateTexture(nil, "OVERLAY")
        bar:SetTexture(QUI.Style.white)
        bar:SetPoint("TOPLEFT", b, "TOPLEFT", 1, -3)
        bar:SetPoint("BOTTOMLEFT", b, "BOTTOMLEFT", 1, 3)
        bar:SetWidth(3)
        ui.owned[bar] = true

        sel = { glow = glow, bar = bar }
        P.selectedBg[b] = sel
    end
    local bp = ui.panels[b]
    if bp then
        bp.quiHoverBorder = isSelected
        QUI.Style.PaintPanel(bp)
    end
    if isSelected then
        local c = QUI.db.general.accent
        sel.glow:SetVertexColor(c[1], c[2], c[3], 0.22)
        sel.glow:Show()
        sel.bar:SetVertexColor(c[1], c[2], c[3], 1.0)
        sel.bar:Show()
    else
        sel.glow:Hide()
        sel.bar:Hide()
    end
end

local function ensureDecor(root)
    if P.extras.sidebar then return end
    local sidebar = CreateFrame("Frame", nil, root)
    sidebar:EnableMouse(false)
    ui.owned[sidebar] = true
    P.extras.sidebar = sidebar

    local sep = root:CreateTexture(nil, "OVERLAY")
    sep:SetTexture(QUI.Style.white)
    sep:SetWidth(1)
    ui.owned[sep] = true
    P.extras.sep = sep
end

local function hideExtras()
    if P.extras.sidebar then P.extras.sidebar:Hide() end
    if P.extras.sep then P.extras.sep:Hide() end
    for _, sel in pairs(P.selectedBg) do sel.glow:Hide(); sel.bar:Hide() end
    if _G.HonorFrameSpecificFrame then
        for _, btn in ipairs(_G.HonorFrameSpecificFrame.buttons or {}) do QUI.Style.HideCard(btn) end
    end
end

local function stripDeepChrome(frame, keepSet, depth)
    if not frame or (depth or 0) > 2 then return end
    ui:StripChrome(frame)
    for _, reg in ipairs({ frame:GetRegions() }) do
        if reg:GetObjectType() == "Texture" and not ui.owned[reg] and (not keepSet or not keepSet[reg]) then
            ui:Alpha(reg, 0)
        end
    end
    for _, key in ipairs({ "shadows", "Shadows", "LeftInset", "Inset", "VerticalBar", "VerticalBorder", "TopTileStreaks", "PortraitFrame", "Bg", "Border" }) do
        local o = frame[key]
        if type(o) == "table" and not ui.owned[o] then
            if o.GetRegions then ui:Decor(o); ui:Backdrop(o) else ui:Alpha(o, 0) end
        end
    end
    for _, ch in ipairs({ frame:GetChildren() }) do
        if not ui.owned[ch] and not ch.quiLightPanel then
            local nm = ch:GetName() or ""
            local isRoleInset = (_G.HonorFrame and ch == _G.HonorFrame.RoleInset) or nm:find("RoleInset")
            if not isRoleInset and (nm == "" or nm:find("Border") or nm:find("Shadow") or nm:find("Bg") or nm:find("Inset") or nm:find("Bar") or nm:find("Divider") or nm:find("Tile") or nm:find("Frame")) then
                if ch ~= _G.HonorFrame and ch ~= _G.ConquestFrame and ch ~= _G.WarGamesFrame and ch ~= _G.PVPArenaTeamsFrame and ch ~= _G.PVPQueueFrame and ch ~= _G.HonorFrameSpecificFrame then
                    ui:Decor(ch)
                    ui:Backdrop(ch)
                    stripDeepChrome(ch, keepSet, (depth or 0) + 1)
                end
            end
            for _, reg in ipairs({ ch:GetRegions() }) do
                if reg:GetObjectType() == "Texture" and not ui.owned[reg] and (not keepSet or not keepSet[reg]) then
                    local rw, rh = reg:GetWidth() or 0, reg:GetHeight() or 0
                    if (rw > 0 and rw <= 24 and rh >= 120) or (rh > 0 and rh <= 24 and rw >= 160) then
                        ui:Alpha(reg, 0)
                    end
                end
            end
        end
    end
end

local function skinRoleInset(roleInset, owner, rightW)
    if not roleInset then return end
    ui:StripChrome(roleInset)
    for _, reg in ipairs({ roleInset:GetRegions() }) do
        if reg:GetObjectType() == "Texture" and not ui.owned[reg] then
            ui:Alpha(reg, 0)
        end
    end
    for _, key in ipairs({ "Bg", "TopTileStreaks", "NineSlice", "InsetBorderTop", "InsetBorderBottom", "InsetBorderLeft", "InsetBorderRight" }) do
        local o = roleInset[key]
        if o then
            if o.GetRegions then ui:Decor(o); ui:Backdrop(o) else ui:Alpha(o, 0) end
        end
    end
    ui:Place(roleInset, rightW, 50, "TOPLEFT", owner, "TOPLEFT", 0, 0)
    ui:Panel(roleInset, .16)
    local icons = { roleInset.TankIcon, roleInset.HealerIcon, roleInset.DPSIcon }
    local slots = { 0.21, 0.52, 0.83 }
    for idx, icon in ipairs(icons) do
        if icon then
            ui:Alpha(icon, 1)
            for _, reg in ipairs({ icon:GetRegions() }) do
                if reg:GetObjectType() == "Texture" and not ui.owned[reg] then ui:Alpha(reg, 1) end
            end
            if icon.GetNormalTexture then ui:Alpha(icon:GetNormalTexture(), 1) end
            ui:Place(icon, 32, 32, "CENTER", roleInset, "LEFT", math.floor(rightW * slots[idx]), 0)
            if icon.checkButton then
                ui:CheckBox(icon.checkButton, 16)
                ui:Place(icon.checkButton, 16, 16, "RIGHT", icon, "LEFT", -4, 0)
            end
        end
    end
end

-- Skin MoP 5.4.8 Blizzard_PVPUI (PVPUIFrame: HonorFrame, ConquestFrame, WarGamesFrame)
function P.SkinBlizzardPVP()
    local root = _G.PVPUIFrame
    if not root then return end
    watch(root)
    if InCombatLockdown() and root:IsProtected() then
        QUI.AfterCombat("pvp-refresh", P.Refresh)
        return
    end
    if not QUI.db.pvp.enabled then
        hideExtras()
        ui:Reset()
        return
    end

    local W, H = 584, 456
    ui:Size(root, W, H)
    ui:Save(root).i = true
    root:SetHitRectInsets(0, 0, 0, 0)
    stripDeepChrome(root)

    local p = ui:Panel(root)
    if p then
        QUI.Style.FinishPanel(p, {
            enabled = QUI.db.pvp.embellish,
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
    local title = _G.PVPUIFrameTitleText or root.TitleText
    if title then
        ui:Font(title, QUI.db.pvp.fontSize + 2)
        ui:Color(title, th.text[1], th.text[2], th.text[3], 1)
        ui:Place(title, W - 80, 20, "TOP", root, "TOP", 0, -12)
        title:SetJustifyH("CENTER")
    end

    if _G.PVPUIFrameCloseButton then
        if _G.PVPUIFrameCloseButton:GetFrameLevel() < root:GetFrameLevel() + 8 then
            _G.PVPUIFrameCloseButton:SetFrameLevel(root:GetFrameLevel() + 8)
        end
        ui:Place(_G.PVPUIFrameCloseButton, 20, 20, "TOPRIGHT", root, "TOPRIGHT", -10, -10)
        ui:Button(_G.PVPUIFrameCloseButton, "ui-close.tga")
    end

    -- Left sidebar panel + crisp vertical divider
    local sidebar = P.extras.sidebar
    sidebar:ClearAllPoints()
    sidebar:SetPoint("TOPLEFT", root, "TOPLEFT", 14, -48)
    sidebar:SetPoint("BOTTOMLEFT", root, "BOTTOMLEFT", 14, 14)
    sidebar:SetWidth(186)
    sidebar:SetFrameLevel(root:GetFrameLevel() + 1)
    sidebar:Show()
    ui:Panel(sidebar, .12)

    local sep = P.extras.sep
    sep:ClearAllPoints()
    sep:SetPoint("TOPLEFT", sidebar, "TOPRIGHT", 6, -4)
    sep:SetPoint("BOTTOMLEFT", sidebar, "BOTTOMRIGHT", 6, 4)
    sep:SetVertexColor(c[1], c[2], c[3], .22)
    sep:Show()

    local queue = _G.PVPQueueFrame
    if queue then
        stripDeepChrome(queue)
        if queue.NewSeasonPopup then ui:StripChrome(queue.NewSeasonPopup) end
        for i = 1, 3 do
            local cat = queue["CategoryButton" .. i]
            if cat then
                local keep = {}
                if cat.Icon then keep[cat.Icon] = true end
                if cat.CurrencyIcon then keep[cat.CurrencyIcon] = true end
                for _, reg in ipairs({ cat:GetRegions() }) do
                    if reg:GetObjectType() == "Texture" and not ui.owned[reg] and not keep[reg] then
                        ui:Alpha(reg, 0)
                    end
                end
                for _, suf in ipairs({ "Background", "Ring", "SelectedTexture", "Border" }) do
                    if cat[suf] then ui:Alpha(cat[suf], 0) end
                end
                ui:Backdrop(cat)
                ui:Place(cat, 170, 68, "TOPLEFT", sidebar, "TOPLEFT", 8, -10 - (i - 1) * 76)
                if cat:GetFrameLevel() < sidebar:GetFrameLevel() + 2 then
                    cat:SetFrameLevel(sidebar:GetFrameLevel() + 2)
                end
                ui:Panel(cat, .20)
                if cat.Icon then
                    ui:Place(cat.Icon, 40, 40, "LEFT", cat, "LEFT", 10, 0)
                    ui:Coords(cat.Icon, .07, .93, .07, .93)
                    ui:Alpha(cat.Icon, 1)
                end
                if cat.Name then
                    ui:Font(cat.Name, QUI.db.pvp.fontSize + 1)
                    ui:Place(cat.Name, 106, 18, "TOPLEFT", cat, "TOPLEFT", 58, -15)
                    cat.Name:SetJustifyH("LEFT")
                end
                if cat.CurrencyAmount then
                    ui:Font(cat.CurrencyAmount, QUI.db.pvp.fontSize, true)
                    ui:Color(cat.CurrencyAmount, th.muted[1], th.muted[2], th.muted[3], 1)
                    ui:Place(cat.CurrencyAmount, 76, 16, "TOPLEFT", cat, "TOPLEFT", 58, -38)
                    cat.CurrencyAmount:SetJustifyH("LEFT")
                end
                if cat.CurrencyIcon then
                    ui:Alpha(cat.CurrencyIcon, 0)
                end
                local isSel = (queue.selection == cat) or (cat.SelectedTexture and cat.SelectedTexture:IsShown())
                paintSelection(cat, isSel)
                if cat.Name then
                    local nc = isSel and th.text or th.muted
                    ui:Color(cat.Name, nc[1], nc[2], nc[3], 1)
                end
                local hl = cat.GetHighlightTexture and cat:GetHighlightTexture()
                if hl then ui:Highlight(hl) end
            end
        end
    end

    -- Bottom tabs on PVPUIFrame
    local activeTab = root.selectedTab or (PanelTemplates_GetSelectedTab and PanelTemplates_GetSelectedTab(root)) or 1
    local tabX = 14
    for i = 1, 2 do
        local tab = _G["PVPUIFrameTab" .. i]
        if tab and tab:IsShown() then
            local fs = tab.GetFontString and tab:GetFontString()
            local w = math.max(92, (fs and fs:GetStringWidth() or 72) + 24)
            ui:Place(tab, w, 24, "TOPLEFT", root, "BOTTOMLEFT", tabX, -4)
            ui:Button(tab)
            ui:SetButtonActive(tab, i == activeTab)
            tabX = tabX + w + 4
        end
    end

    local rightW = W - 226
    local rightH = H - 62

    local honor = _G.HonorFrame
    if honor then
        ui:Place(honor, rightW, rightH, "TOPLEFT", root, "TOPLEFT", 212, -48)
        stripDeepChrome(honor)
        if honor.RoleInset then
            skinRoleInset(honor.RoleInset, honor, rightW)
        end
        local dd = _G.HonorFrameTypeDropDown
        if dd then
            ui:Place(dd, 186, 22, "TOPRIGHT", honor, "TOPRIGHT", 0, -58)
            ui:DropDown(dd, 186, 22)
            local ddTxt = _G.HonorFrameTypeDropDownText or dd.Text
            local typeLbl = honor.TypeLabel or _G.HonorFrameTypeLabel or _G.HonorFrameTypeDropDownLabel
            if not typeLbl then
                for _, host in ipairs({ dd, honor }) do
                    for _, reg in ipairs({ host:GetRegions() }) do
                        if reg:GetObjectType() == "FontString" and not ui.owned[reg] and reg ~= ddTxt then
                            local tx = reg:GetText()
                            if tx and tx ~= "" then typeLbl = reg; break end
                        end
                    end
                    if typeLbl then break end
                end
            end
            if typeLbl then
                ui:Font(typeLbl, QUI.db.pvp.fontSize)
                ui:Color(typeLbl, th.muted[1], th.muted[2], th.muted[3], 1)
                ui:Place(typeLbl, 80, 18, "RIGHT", dd, "LEFT", -10, 0)
                typeLbl:SetJustifyH("RIGHT")
            end
        end
        if honor.Inset then
            ui:StripChrome(honor.Inset)
            ui:Place(honor.Inset, rightW, rightH - 122, "TOPLEFT", honor, "TOPLEFT", 0, -88)
            ui:Panel(honor.Inset, .12)
        end
        if honor.BonusFrame then
            stripDeepChrome(honor.BonusFrame)
            if honor.BonusFrame.ShadowOverlay then ui:Alpha(honor.BonusFrame.ShadowOverlay, 0) end
            local bonusW = rightW - 16
            for _, key in ipairs({ "RandomBGButton", "CallToArmsButton", "Arena1Button", "WorldPVP1Button", "WorldPVP2Button" }) do
                local b = honor.BonusFrame[key]
                if b then
                    if ui.panels[b] then ui.panels[b]:Hide() end
                    ui:Decor(b)
                    ui:Width(b, bonusW)
                    if b.SelectedTexture then ui:Alpha(b.SelectedTexture, 0) end
                    local isSel = (honor.BonusFrame.selectedButton == b) or (b.SelectedTexture and b.SelectedTexture:IsShown())
                    b._quiBonusSel = isSel
                    QUI.Style.PaintCard(b, { insetX = 0, insetY = 2, selected = isSel, hovered = false })
                    if not b._quiBonusHooked then
                        b._quiBonusHooked = true
                        b:HookScript("OnEnter", function() if QUI.db.pvp.enabled then QUI.Style.PaintCard(b, { insetX = 0, insetY = 2, selected = b._quiBonusSel, hovered = true }) end end)
                        b:HookScript("OnLeave", function() if QUI.db.pvp.enabled then QUI.Style.PaintCard(b, { insetX = 0, insetY = 2, selected = b._quiBonusSel, hovered = false }) end end)
                    end
                    local hl = b.GetHighlightTexture and b:GetHighlightTexture()
                    if hl then ui:Alpha(hl, 0) end
                end
            end
        end
        if _G.HonorFrameSpecificFrame then
            local sf = _G.HonorFrameSpecificFrame
            local sb = _G.HonorFrameSpecificFrameScrollBar
            local minV, maxV = 0, 0
            if sb and sb.GetMinMaxValues then minV, maxV = sb:GetMinMaxValues() end
            local needScroll = sb and sb:IsShown() and (maxV or 0) > (minV or 0) + 0.5
            local pad = 8
            local listW = needScroll and (rightW - pad - 18) or (rightW - pad * 2)
            ui:Place(sf, listW, rightH - 138, "TOPLEFT", honor.Inset or honor, "TOPLEFT", pad, honor.Inset and -pad or -96)
            ui:Scrollbar(sf, 4)
            if sf.scrollChild then ui:Width(sf.scrollChild, listW) end
            for _, btn in ipairs(sf.buttons or {}) do
                if ui.panels[btn] then ui.panels[btn]:Hide() end
                ui:Decor(btn, btn.Icon)
                if btn.SelectedTexture then ui:Alpha(btn.SelectedTexture, 0) end
                if btn.Bg then ui:Alpha(btn.Bg, 0) end
                if btn.Border then ui:Alpha(btn.Border, 0) end
                ui:Width(btn, listW)
                local isSel = (btn.bgID and honor.SpecificFrame and honor.SpecificFrame.selection == btn.bgID)
                    or (btn.SelectedTexture and btn.SelectedTexture:IsShown())
                btn._quiBgSelected = isSel
                local function paintBgRow(hovered)
                    if not QUI.db.pvp.enabled then return end
                    local selNow = btn._quiBgSelected == true
                    QUI.Style.PaintCard(btn, { insetX = 0, insetY = 2, selected = selNow, hovered = hovered })
                    local curTh = QUI.Style.Theme()
                    local curAcc = QUI.db.general.accent
                    if btn.NameText then
                        ui:Font(btn.NameText, QUI.db.pvp.fontSize + 1)
                        local nc = selNow and { curAcc[1]*0.45 + curTh.text[1]*0.55, curAcc[2]*0.45 + curTh.text[2]*0.55, curAcc[3]*0.45 + curTh.text[3]*0.55 }
                            or curTh.text
                        ui:Color(btn.NameText, nc[1], nc[2], nc[3], 1)
                    end
                    if btn.SizeText then
                        ui:Font(btn.SizeText, QUI.db.pvp.fontSize, true)
                        local sc = selNow and curTh.text or curTh.muted
                        ui:Color(btn.SizeText, sc[1], sc[2], sc[3], 1)
                    end
                    if btn.InfoText then
                        ui:Font(btn.InfoText, math.max(9, QUI.db.pvp.fontSize - 1))
                        ui:Color(btn.InfoText, curTh.muted[1], curTh.muted[2], curTh.muted[3], 1)
                    end
                end
                paintBgRow(false)
                if not btn._quiBgHooked then
                    btn._quiBgHooked = true
                    btn:HookScript("OnEnter", function() paintBgRow(true) end)
                    btn:HookScript("OnLeave", function() paintBgRow(false) end)
                end
                if btn.Icon then
                    ui:Place(btn.Icon, 34, 34, "LEFT", btn, "LEFT", 8, 0)
                    ui:Coords(btn.Icon, .07, .93, .07, .93)
                    ui:Alpha(btn.Icon, 1)
                end
                if btn.NameText then
                    ui:Place(btn.NameText, math.max(120, listW - 148), 18, "LEFT", btn, "LEFT", 50, 0)
                    btn.NameText:SetJustifyH("LEFT")
                end
                if btn.SizeText then
                    ui:Place(btn.SizeText, 86, 16, "TOPRIGHT", btn, "TOPRIGHT", -10, -7)
                    btn.SizeText:SetJustifyH("RIGHT")
                end
                if btn.InfoText then
                    ui:Place(btn.InfoText, 110, 14, "BOTTOMRIGHT", btn, "BOTTOMRIGHT", -10, 7)
                    btn.InfoText:SetJustifyH("RIGHT")
                end
                local hl = btn.GetHighlightTexture and btn:GetHighlightTexture()
                if hl then ui:Alpha(hl, 0) end
            end
        end
        local btnW1 = math.floor((rightW - 8) / 2)
        local btnW2 = rightW - btnW1 - 8
        if _G.HonorFrameSoloQueueButton then
            ui:Place(_G.HonorFrameSoloQueueButton, btnW1, 26, "BOTTOMLEFT", honor, "BOTTOMLEFT", 0, 0)
            ui:Button(_G.HonorFrameSoloQueueButton)
        end
        if _G.HonorFrameGroupQueueButton then
            ui:Place(_G.HonorFrameGroupQueueButton, btnW2, 26, "BOTTOMRIGHT", honor, "BOTTOMRIGHT", 0, 0)
            ui:Button(_G.HonorFrameGroupQueueButton)
        end
    end

    local conquest = _G.ConquestFrame
    if conquest then
        ui:Place(conquest, rightW, rightH, "TOPLEFT", root, "TOPLEFT", 212, -48)
        ui:Decor(conquest)
        if conquest.ShadowOverlay then ui:Alpha(conquest.ShadowOverlay, 0) end
        if conquest.ConquestBar then
            ui:Decor(conquest.ConquestBar)
            ui:FlatPanel(conquest.ConquestBar, .22)
        end
        if conquest.Inset then
            ui:StripChrome(conquest.Inset)
            ui:Place(conquest.Inset, rightW, rightH - 72, "TOPLEFT", conquest, "TOPLEFT", 0, -34)
            ui:Panel(conquest.Inset, .12)
        end
        local conqW = rightW - 16
        for _, key in ipairs({ "Arena2v2", "Arena3v3", "Arena5v5", "RatedBG" }) do
            local b = conquest[key]
            if b then
                if ui.panels[b] then ui.panels[b]:Hide() end
                ui:Decor(b)
                ui:Width(b, conqW)
                if b.SelectedTexture then ui:Alpha(b.SelectedTexture, 0) end
                local isSel = (conquest.selectedButton == b) or (b.SelectedTexture and b.SelectedTexture:IsShown())
                b._quiConqSel = isSel
                QUI.Style.PaintCard(b, { insetX = 0, insetY = 2, selected = isSel, hovered = false })
                if not b._quiConqHooked then
                    b._quiConqHooked = true
                    b:HookScript("OnEnter", function() if QUI.db.pvp.enabled then QUI.Style.PaintCard(b, { insetX = 0, insetY = 2, selected = b._quiConqSel, hovered = true }) end end)
                    b:HookScript("OnLeave", function() if QUI.db.pvp.enabled then QUI.Style.PaintCard(b, { insetX = 0, insetY = 2, selected = b._quiConqSel, hovered = false }) end end)
                end
                local hl = b.GetHighlightTexture and b:GetHighlightTexture()
                if hl then ui:Alpha(hl, 0) end
            end
        end
        if conquest.JoinButton then
            ui:Place(conquest.JoinButton, 180, 26, "BOTTOM", conquest, "BOTTOM", 0, 2)
            ui:Button(conquest.JoinButton)
        end
    end

    local teams = _G.PVPArenaTeamsFrame
    if teams then
        ui:Place(teams, rightW, rightH, "TOPLEFT", root, "TOPLEFT", 212, -48)
        ui:Decor(teams)
        if teams.Inset then ui:StripChrome(teams.Inset); ui:Panel(teams.Inset, .12) end
        if teams.AddMemberButton then ui:Button(teams.AddMemberButton) end
    end

    local wargames = _G.WarGamesFrame
    if wargames then
        ui:Place(wargames, rightW, rightH, "TOPLEFT", root, "TOPLEFT", 212, -48)
        ui:Decor(wargames)
        if wargames.RightInset then ui:StripChrome(wargames.RightInset); ui:Panel(wargames.RightInset, .12) end
        if _G.WarGamesFrameScrollFrame then ui:Scrollbar(_G.WarGamesFrameScrollFrame) end
        if _G.WarGamesFrameInfoScrollFrame then ui:Scrollbar(_G.WarGamesFrameInfoScrollFrame) end
        if _G.WarGameStartButton then
            ui:Place(_G.WarGameStartButton, 180, 26, "BOTTOM", wargames, "BOTTOM", 0, 2)
            ui:Button(_G.WarGameStartButton)
        end
        if _G.WarGamesFrameDescription then
            ui:Color(_G.WarGamesFrameDescription, th.text[1], th.text[2], th.text[3], 1)
        end
    end

    if not QUI.Movers.entries["pvp"] then
        QUI.Movers.Register("pvp", root, pvpCfg, {
            label = "PvP", position = true, restore = true,
            active = function() return QUI.db.pvp.enabled and root:IsShown() end,
        })
    end
    QUI.Movers.Position("pvp", root)
end

-- Skin Gladius 3.3.6 (MoP 5.4.8) arena frames
local function skinGladiusFrame(frame)
    if not frame then return end
    local on = QUI.db.pvp.enabled and QUI.db.pvp.gladius
    local p = P.gladiusPanels[frame]
    if not p then
        p = QUI.Style.LightPanel(frame, function() return { border = QUI.db.pvp.border, opacity = QUI.db.pvp.opacity } end)
        p.quiPvpOwned = true
        P.gladiusPanels[frame] = p
    end
    if not on then
        p.quiEnabled = false
        p:Hide()
        if frame.quiSavedBackdrop and frame.SetBackdrop then
            frame:SetBackdrop(frame.quiSavedBackdrop)
            if frame.quiSavedBg and #frame.quiSavedBg >= 3 then frame:SetBackdropColor(unpack(frame.quiSavedBg)) end
            if frame.quiSavedEdge and #frame.quiSavedEdge >= 3 then frame:SetBackdropBorderColor(unpack(frame.quiSavedEdge)) end
        end
        return
    end
    if frame.GetBackdrop and not frame.quiSavedBackdrop then
        frame.quiSavedBackdrop = frame:GetBackdrop()
        frame.quiSavedBg = { frame:GetBackdropColor() }
        frame.quiSavedEdge = { frame:GetBackdropBorderColor() }
    end
    if frame.SetBackdrop then frame:SetBackdrop(nil) end
    p.quiEnabled = true
    p:Show()
    QUI.Style.PaintPanel(p, { border = QUI.db.pvp.border, opacity = QUI.db.pvp.opacity })
    for _, child in ipairs({ frame:GetChildren() }) do
        if not child.quiPvpOwned and not child.quiLightPanel then
            if child:GetObjectType() == "StatusBar" then
                local tex = child:GetStatusBarTexture()
                if tex then tex:SetTexture(QUI.media .. "bar-center.tga") end
            end
            for _, reg in ipairs({ child:GetRegions() }) do
                if reg:GetObjectType() == "FontString" then
                    local _, sz = reg:GetFont()
                    reg:SetFont(QUI.Style.Font(), math.max(9, math.min(14, sz or QUI.db.pvp.fontSize)), "")
                end
            end
        end
    end
end

function P.SkinGladius()
    local g = _G.Gladius
    if not g then return end
    if QUI.db.pvp.enabled and QUI.db.pvp.arena and QUI.db.pvp.arena.enabled then
        if QUI.Arena and QUI.Arena.SuppressExternalGladius then QUI.Arena.SuppressExternalGladius() end
        return
    end
    if InCombatLockdown() then
        QUI.AfterCombat("pvp-gladius", P.SkinGladius)
        return
    end
    if g.background then skinGladiusFrame(g.background) end
    if g.buttons then
        for _, btn in pairs(g.buttons) do skinGladiusFrame(btn) end
    end
    for i = 1, 5 do
        local f = _G["GladiusButtonFramearena" .. i]
        if f then skinGladiusFrame(f) end
    end
    if g.anchor and not QUI.Movers.entries["gladius-ext"] then
        QUI.Movers.Register("gladius-ext", g.anchor, pvpCfg, {
            label = "Gladius (внешний)", position = true, restore = true,
            active = function() return QUI.db.pvp.enabled and QUI.db.pvp.gladius and g.anchor:IsShown() end,
        })
    end
end

function P.Hook()
    for _, name in ipairs({
        "PVPUIFrame_ShowFrame", "PVPQueueFrame_SelectButton",
        "HonorFrame_UpdateQueueButtons", "HonorFrameBonusFrame_Update",
        "HonorFrameSpecificList_Update", "HonorFrameSpecificBattlegroundButton_OnClick",
        "HonorFrameBonusFrame_SelectButton", "ConquestFrame_Update", "ConquestFrame_SelectButton",
        "WarGamesFrame_Update", "PVPArenaTeamsFrame_ShowTeam",
        "PVPArenaTeamsFrame_UpdateTeams",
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
        QUI.Call(P.Refresh)
    end)
end

function P.Build()
    P.Hook()
    QUI.On("ADDON_LOADED", function(_, name)
        if name == "Blizzard_PVPUI" or name == "Gladius" then P.Request() end
    end)
end

QUI.RegisterModule("PVP", P)

-- === INTEGRATED QUI GLADIUS (ARENA FRAMES) ===
do
local A = { frames = {}, dr = {}, trinkets = {}, test = false, testCount = 3, moverPreview = false, hiddenBlizz = false, built = false }
QUI.Arena = A

local IS_MOP = select(4, GetBuildInfo()) >= 40000
local MAX_ARENA = 5
local DR_RESET_TIME = 18

local POWER_COLORS = {
    [0] = {0.22, 0.56, 0.94}, -- Mana
    [1] = {0.88, 0.28, 0.28}, -- Rage
    [2] = {0.96, 0.54, 0.24}, -- Focus
    [3] = {0.95, 0.84, 0.28}, -- Energy
    [6] = {0.26, 0.80, 0.96}, -- Runic Power
}

local CLASS_RU = {
    WARRIOR = "Воин", PALADIN = "Паладин", HUNTER = "Охотник", ROGUE = "Разбойник",
    PRIEST = "Жрец", DEATHKNIGHT = "Рыцарь смерти", SHAMAN = "Шаман", MAGE = "Маг",
    WARLOCK = "Чернокнижник", MONK = "Монах", DRUID = "Друид",
}

-- Key PvP crowd control & immunity spells (shared WotLK 3.3.5a + MoP 5.4.8 IDs)
-- Priority: higher number wins on the class/spec icon overlay.
local CC_SPELLS = {
    -- Immunities (priority 5)
    [45438] = {prio = 5, cat = nil},      -- Ice Block
    [642]   = {prio = 5, cat = nil},      -- Divine Shield
    [19263] = {prio = 5, cat = nil},      -- Deterrence
    [31224] = {prio = 5, cat = nil},      -- Cloak of Shadows
    [48707] = {prio = 5, cat = nil},      -- Anti-Magic Shell
    [1022]  = {prio = 5, cat = nil},      -- Hand of Protection
    [122470]= {prio = 5, cat = nil},      -- Touch of Karma
    -- Cyclone / Banish (priority 4)
    [33786] = {prio = 4, cat = "cyclone"},-- Cyclone
    [710]   = {prio = 4, cat = "cyclone"},-- Banish
    -- Stuns (priority 3)
    [408]   = {prio = 3, cat = "stun"},   -- Kidney Shot
    [1833]  = {prio = 3, cat = "stun"},   -- Cheap Shot
    [853]   = {prio = 3, cat = "stun"},   -- Hammer of Justice
    [105593]= {prio = 3, cat = "stun"},   -- Fist of Justice
    [46968] = {prio = 3, cat = "stun"},   -- Shockwave
    [107570]= {prio = 3, cat = "stun"},   -- Storm Bolt
    [119381]= {prio = 3, cat = "stun"},   -- Leg Sweep
    [44572] = {prio = 3, cat = "stun"},   -- Deep Freeze
    [30283] = {prio = 3, cat = "stun"},   -- Shadowfury
    [5211]  = {prio = 3, cat = "stun"},   -- Mighty Bash
    [22570] = {prio = 3, cat = "stun"},   -- Maim
    [19577] = {prio = 3, cat = "stun"},   -- Intimidation
    [108194]= {prio = 3, cat = "stun"},   -- Asphyxiate
    [91800] = {prio = 3, cat = "stun"},   -- Gnaw
    [47481] = {prio = 3, cat = "stun"},   -- Gnaw (WotLK)
    [89766] = {prio = 3, cat = "stun"},   -- Axe Toss
    [118905]= {prio = 3, cat = "stun"},   -- Static Charge (Capacitor)
    -- Incaps / Polymorphs (priority 3)
    [118]   = {prio = 3, cat = "incap"},  -- Polymorph
    [28271] = {prio = 3, cat = "incap"},  -- Polymorph Turtle
    [28272] = {prio = 3, cat = "incap"},  -- Polymorph Pig
    [61305] = {prio = 3, cat = "incap"},  -- Polymorph Black Cat
    [51514] = {prio = 3, cat = "incap"},  -- Hex
    [3355]  = {prio = 3, cat = "incap"},  -- Freezing Trap
    [6770]  = {prio = 3, cat = "incap"},  -- Sap
    [1776]  = {prio = 3, cat = "incap"},  -- Gouge
    [20066] = {prio = 3, cat = "incap"},  -- Repentance
    [115078]= {prio = 3, cat = "incap"},  -- Paralysis
    [82691] = {prio = 3, cat = "incap"},  -- Ring of Frost
    [19503] = {prio = 3, cat = "incap"},  -- Scatter Shot
    [31661] = {prio = 3, cat = "incap"},  -- Dragon's Breath
    [99]    = {prio = 3, cat = "incap"},  -- Disorienting Roar
    [2637]  = {prio = 3, cat = "incap"},  -- Hibernate
    -- Fears / Blind (priority 3)
    [8122]  = {prio = 3, cat = "fear"},   -- Psychic Scream
    [5782]  = {prio = 3, cat = "fear"},   -- Fear
    [118699]= {prio = 3, cat = "fear"},   -- Fear (MoP)
    [5484]  = {prio = 3, cat = "fear"},   -- Howl of Terror
    [5246]  = {prio = 3, cat = "fear"},   -- Intimidating Shout
    [2094]  = {prio = 3, cat = "fear"},   -- Blind
    [6789]  = {prio = 3, cat = "fear"},   -- Mortal Coil
    [64044] = {prio = 3, cat = "fear"},   -- Psychic Horror
    -- Silences (priority 2)
    [15487] = {prio = 2, cat = "silence"},-- Silence
    [47476] = {prio = 2, cat = "silence"},-- Strangulate
    [81261] = {prio = 2, cat = "silence"},-- Solar Beam
    [1330]  = {prio = 2, cat = "silence"},-- Garrote - Silence
    [34490] = {prio = 2, cat = "silence"},-- Silencing Shot
    [55021] = {prio = 2, cat = "silence"},-- Improved Counterspell
    [116709]= {prio = 2, cat = "silence"},-- Spear Hand Strike Silence
    -- Roots (priority 1)
    [122]   = {prio = 1, cat = "root"},   -- Frost Nova
    [339]   = {prio = 1, cat = "root"},   -- Entangling Roots
    [33395] = {prio = 1, cat = "root"},   -- Freeze (Water Elemental)
    [64695] = {prio = 1, cat = "root"},   -- Earthgrab
    [116706]= {prio = 1, cat = "root"},   -- Disable Root
}

-- PvP Trinkets & racial CC breaks
local TRINKET_SPELLS = {
    [42292]  = 120, -- PvP Trinket
    [59752]  = 120, -- Every Man for Himself
    [7744]   = 120, -- Will of the Forsaken
    [137459] = 120, -- MoP PvP Trinket variant
}

local DR_STAGE_COLOR = {
    [1] = {0.96, 0.80, 0.26}, -- 1/2
    [2] = {0.96, 0.50, 0.18}, -- 1/4
    [3] = {0.94, 0.24, 0.30}, -- IMMUNE
}
local DR_STAGE_LABEL = { [1] = "1/2", [2] = "1/4", [3] = "IMM" }

local TEST_UNITS = {
    {
        name = "Громмаш", class = "WARRIOR", spec = "Оружие",
        icon = "Interface\\Icons\\Ability_Warrior_SavageBlow",
        hp = 0.86, maxHp = 485000, power = 0.62, powerType = 1,
        target = true, focus = false, trinketCd = 0,
        drs = { {icon = "Interface\\Icons\\Spell_Holy_SealOfMight", stage = 1, rem = 14} },
    },
    {
        name = "Джайна", class = "MAGE", spec = "Лёд",
        icon = "Interface\\Icons\\Spell_Frost_FrostBolt02",
        hp = 0.62, maxHp = 412000, power = 0.78, powerType = 0,
        target = false, focus = true, trinketCd = 84,
        cast = {name = "Превращение", icon = "Interface\\Icons\\Spell_Nature_Polymorph", dur = 1.6},
        drs = { {icon = "Interface\\Icons\\Spell_Shadow_PsychicScream", stage = 2, rem = 9} },
    },
    {
        name = IS_MOP and "Чэнь" or "Андуин",
        class = IS_MOP and "MONK" or "PRIEST",
        spec = IS_MOP and "Ткач туманов" or "Послушание",
        icon = IS_MOP and "Interface\\Icons\\spell_monk_mistweaver_spec" or "Interface\\Icons\\Spell_Holy_PowerWordShield",
        hp = 0.94, maxHp = 448000, power = 0.91, powerType = 0,
        target = false, focus = false, trinketCd = 0,
        cc = {icon = "Interface\\Icons\\Spell_Nature_EarthBind", rem = 4.8},
        drs = {
            {icon = "Interface\\Icons\\Ability_Rogue_KidneyShot", stage = 3, rem = 16},
            {icon = "Interface\\Icons\\Spell_Shadow_ImpPhaseShift", stage = 1, rem = 11},
        },
    },
    {
        name = "Сильвана", class = "HUNTER", spec = "Выживание",
        icon = "Interface\\Icons\\Ability_Hunter_Camouflage",
        hp = 0.74, maxHp = 430000, power = 0.55, powerType = 2,
        target = false, focus = false, trinketCd = 41,
        drs = {},
    },
    {
        name = "Гул'дан", class = "WARLOCK", spec = "Колдовство",
        icon = "Interface\\Icons\\Spell_Shadow_DeathCoil",
        hp = 0.51, maxHp = 465000, power = 0.82, powerType = 0,
        target = false, focus = false, trinketCd = 0,
        drs = { {icon = "Interface\\Icons\\Spell_Frost_ChainsOfIce", stage = 1, rem = 12} },
    },
}

local function cfg()
    return QUI.db and QUI.db.pvp and QUI.db.pvp.arena
end

local function isEnabled()
    local p = QUI.db and QUI.db.pvp
    local c = cfg()
    return p and p.enabled and c and c.enabled
end

local function inArena()
    if not IsInInstance then return false end
    local _, instType = IsInInstance()
    return instType == "arena"
end

local function fmtShort(n)
    if not n then return "0" end
    if n >= 1000000 then return string.format("%.1fM", n / 1000000) end
    if n >= 1000 then return string.format("%.0fk", n / 1000) end
    return tostring(math.floor(n))
end

local function fmtTime(sec)
    if not sec or sec <= 0 then return "" end
    if sec >= 60 then
        return string.format("%d:%02d", math.floor(sec / 60), math.floor(sec % 60))
    elseif sec >= 10 then
        return string.format("%d", math.floor(sec + 0.5))
    else
        return string.format("%.1f", sec)
    end
end

local function setClassIcon(tex, classFile, specIcon)
    if specIcon then
        tex:SetTexture(specIcon)
        tex:SetTexCoord(0.07, 0.93, 0.07, 0.93)
        return
    end
    local coords = classFile and CLASS_ICON_TCOORDS and CLASS_ICON_TCOORDS[classFile]
    if coords then
        tex:SetTexture("Interface\\GLUES\\CHARACTERCREATE\\UI-CHARACTERCREATE-CLASSES")
        tex:SetTexCoord(coords[1] + 0.015, coords[2] - 0.015, coords[3] + 0.015, coords[4] - 0.015)
    else
        tex:SetTexture("Interface\\Icons\\INV_Misc_QuestionMark")
        tex:SetTexCoord(0.07, 0.93, 0.07, 0.93)
    end
end

local function trinketTexture()
    local fac = UnitFactionGroup and UnitFactionGroup("player")
    return fac == "Horde" and "Interface\\Icons\\INV_Jewelry_TrinketPVP_01" or "Interface\\Icons\\INV_Jewelry_TrinketPVP_02"
end

local function suppressFrame(f)
    if not f then return end
    if not f.quiArenaHidden then
        f.quiArenaHidden = true
        if f.UnregisterAllEvents then pcall(f.UnregisterAllEvents, f) end
        f:HookScript("OnShow", function(self)
            if isEnabled() then
                self:SetAlpha(0)
                if not InCombatLockdown() then self:Hide() end
            end
        end)
    end
    f:SetAlpha(0)
    if not InCombatLockdown() then f:Hide() end
end

function A.SuppressExternalGladius()
    local g = _G.Gladius
    if g then
        if not g.quiDisabledByQUI then
            g.quiDisabledByQUI = true
            if type(g.Disable) == "function" then pcall(g.Disable, g) end
            if type(g.UnregisterAllEvents) == "function" then pcall(g.UnregisterAllEvents, g) end
            if type(g.HideFrame) == "function" then pcall(g.HideFrame, g) end
        end
        suppressFrame(g.background)
        suppressFrame(g.anchor)
        suppressFrame(_G.GladiusFrame)
        if type(g.buttons) == "table" then
            for _, b in pairs(g.buttons) do suppressFrame(b) end
        end
        for i = 1, 5 do
            suppressFrame(_G["GladiusButtonFramearena" .. i])
            suppressFrame(_G["GladiusButtonFrame" .. i])
            suppressFrame(_G["GladiusPetButtonFrame" .. i])
        end
    end
    local extMover = QUI.Movers and QUI.Movers.entries and QUI.Movers.entries["gladius-ext"]
    if extMover and extMover.handle then extMover.handle:Hide() end
end

local function hideBlizzArena()
    suppressFrame(_G.ArenaEnemyFrames)
    suppressFrame(_G.ArenaPrepFrames)
    for i = 1, 5 do
        suppressFrame(_G["ArenaEnemyFrame" .. i])
        suppressFrame(_G["ArenaPrepFrame" .. i])
        suppressFrame(_G["ArenaEnemyFrame" .. i .. "CastingBar"])
        suppressFrame(_G["ArenaEnemyFrame" .. i .. "PetFrame"])
    end
    A.SuppressExternalGladius()
end

local function makeBorderBox(parent, withShadow)
    local box = CreateFrame("Frame", nil, parent)
    if withShadow then
        local sh = box:CreateTexture(nil, "BACKGROUND")
        sh:SetTexture(QUI.Style.white)
        sh:SetPoint("TOPLEFT", box, "TOPLEFT", -2, 2)
        sh:SetPoint("BOTTOMRIGHT", box, "BOTTOMRIGHT", 2, -3)
        sh:SetVertexColor(0, 0, 0, 0.34)
        box.shadow = sh
    end
    local bg = box:CreateTexture(nil, "BORDER")
    bg:SetTexture(QUI.Style.white); bg:SetAllPoints(box)
    box.bg = bg
    local edges = {}
    for i, sp in ipairs({
        {"TOPLEFT", "TOPRIGHT", true},
        {"BOTTOMLEFT", "BOTTOMRIGHT", true},
        {"TOPLEFT", "BOTTOMLEFT", false},
        {"TOPRIGHT", "BOTTOMRIGHT", false},
    }) do
        local e = box:CreateTexture(nil, "OVERLAY")
        e:SetTexture(QUI.Style.white)
        e:SetPoint(sp[1], box, sp[1], 0, 0)
        e:SetPoint(sp[2], box, sp[2], 0, 0)
        if sp[3] then e:SetHeight(1) else e:SetWidth(1) end
        edges[i] = e
    end
    box.edges = edges
    return box
end

local function paintBox(box, bgCol, bgAlpha, edgeCol, edgeAlpha, thickness)
    if not box then return end
    local th = thickness or 1
    box.bg:SetVertexColor(bgCol[1], bgCol[2], bgCol[3], bgAlpha)
    for i = 1, 4 do
        if i <= 2 then box.edges[i]:SetHeight(th) else box.edges[i]:SetWidth(th) end
        box.edges[i]:SetVertexColor(edgeCol[1], edgeCol[2], edgeCol[3], edgeAlpha)
    end
end

local function createEnemyFrame(index)
    local unit = "arena" .. index
    local btn = CreateFrame("Button", "QurieUIArenaFrame" .. index, A.anchor, "SecureUnitButtonTemplate")
    btn.index = index
    btn.unit = unit
    btn:RegisterForClicks("AnyUp")
    btn:SetAttribute("unit", unit)
    btn:SetAttribute("type1", "target")
    btn:SetAttribute("type2", "focus")
    btn:EnableMouse(true)

    local baseFont = QUI.Style.Font()
    local numFont = QUI.Style.Font("number")

    -- Main QUI themed backdrop panel
    btn.panel = QUI.Style.LightPanel(btn, function()
        return { border = QUI.db.pvp.border, opacity = QUI.db.pvp.opacity }
    end)

    -- Left class/spec icon box + CC overlay + Focus badge
    local cBox = makeBorderBox(btn, true)
    local cIcon = cBox:CreateTexture(nil, "ARTWORK")
    cIcon:SetPoint("TOPLEFT", cBox, "TOPLEFT", 1, -1)
    cIcon:SetPoint("BOTTOMRIGHT", cBox, "BOTTOMRIGHT", -1, 1)
    cBox.icon = cIcon

    local ccShade = cBox:CreateTexture(nil, "OVERLAY")
    ccShade:SetTexture(QUI.Style.white)
    ccShade:SetAllPoints(cIcon)
    ccShade:SetVertexColor(0, 0, 0, 0.52)
    ccShade:Hide()
    cBox.ccShade = ccShade

    local ccTime = cBox:CreateFontString(nil, "OVERLAY")
    ccTime:SetFont(numFont, 15, "OUTLINE")
    ccTime:SetPoint("CENTER", cBox, "CENTER", 0, 0)
    ccTime:SetShadowOffset(1, -1)
    ccTime:SetShadowColor(0, 0, 0, 0.95)
    ccTime:Hide()
    cBox.ccTime = ccTime

    -- Focus badge cleanly tucked into bottom-left corner of spec icon (never overlaps name!)
    local focusBadge = CreateFrame("Frame", nil, cBox)
    focusBadge:SetSize(15, 14)
    focusBadge:SetPoint("BOTTOMLEFT", cBox, "BOTTOMLEFT", 2, 2)
    focusBadge:SetFrameLevel(cBox:GetFrameLevel() + 4)
    local fbBg = focusBadge:CreateTexture(nil, "BACKGROUND")
    fbBg:SetTexture(QUI.Style.white); fbBg:SetAllPoints(focusBadge)
    fbBg:SetVertexColor(0.08, 0.07, 0.09, 0.92)
    local focusTag = focusBadge:CreateFontString(nil, "OVERLAY")
    focusTag:SetFont(numFont, 9, "OUTLINE")
    focusTag:SetPoint("CENTER", focusBadge, "CENTER", 0, 0)
    focusTag:SetText("F")
    focusTag:SetTextColor(0.98, 0.82, 0.28, 1)
    focusBadge:Hide()
    btn.focusBadge = focusBadge
    btn.focusTag = focusTag
    btn.classBox = cBox

    -- Health bar with subtle QUI depth gradient + smooth value animation
    local hp = CreateFrame("StatusBar", nil, btn)
    hp:SetStatusBarTexture(QUI.media .. "bar-center.tga")
    QUI.Style.SmoothStatusBar(hp)
    hp:SetMinMaxValues(0, 1)
    hp:SetSmoothValue(1, true)
    local hpBg = hp:CreateTexture(nil, "BACKGROUND")
    hpBg:SetTexture(QUI.Style.white); hpBg:SetAllPoints(hp)
    hp.bg = hpBg
    local hpGrad = hp:CreateTexture(nil, "ARTWORK")
    hpGrad:SetTexture(QUI.Style.white)
    hpGrad:SetAllPoints(hp)
    if hpGrad.SetGradientAlpha then
        hpGrad:SetGradientAlpha("VERTICAL", 0, 0, 0, 0.28, 1, 0.97, 0.92, 0.09)
    else
        hpGrad:SetVertexColor(0, 0, 0, 0.14)
    end
    hp.grad = hpGrad
    local hpHi = hp:CreateTexture(nil, "OVERLAY")
    hpHi:SetTexture(QUI.Style.white)
    hpHi:SetPoint("TOPLEFT", hp, "TOPLEFT", 0, 0)
    hpHi:SetPoint("TOPRIGHT", hp, "TOPRIGHT", 0, 0)
    hpHi:SetHeight(1)
    hpHi:SetVertexColor(1, 0.97, 0.92, 0.18)
    hp.hi = hpHi
    local targetStrip = hp:CreateTexture(nil, "OVERLAY")
    targetStrip:SetTexture(QUI.Style.white)
    targetStrip:SetPoint("TOPLEFT", hp, "TOPLEFT", 0, 0)
    targetStrip:SetPoint("BOTTOMLEFT", hp, "BOTTOMLEFT", 0, 0)
    targetStrip:SetWidth(3)
    targetStrip:Hide()
    btn.targetStrip = targetStrip
    btn.hp = hp

    -- Power bar with smooth value animation
    local pow = CreateFrame("StatusBar", nil, btn)
    pow:SetStatusBarTexture(QUI.media .. "bar-center.tga")
    QUI.Style.SmoothStatusBar(pow)
    pow:SetMinMaxValues(0, 1)
    pow:SetSmoothValue(1, true)
    local powBg = pow:CreateTexture(nil, "BACKGROUND")
    powBg:SetTexture(QUI.Style.white); powBg:SetAllPoints(pow)
    pow.bg = powBg
    local powGrad = pow:CreateTexture(nil, "ARTWORK")
    powGrad:SetTexture(QUI.Style.white)
    powGrad:SetAllPoints(pow)
    if powGrad.SetGradientAlpha then
        powGrad:SetGradientAlpha("VERTICAL", 0, 0, 0, 0.25, 1, 1, 1, 0.08)
    else
        powGrad:SetVertexColor(0, 0, 0, 0.12)
    end
    btn.power = pow

    local sep = btn:CreateTexture(nil, "OVERLAY")
    sep:SetTexture(QUI.Style.white); sep:SetHeight(1)
    btn.sep = sep

    -- Text overlay frame (above bars)
    local txtHost = CreateFrame("Frame", nil, btn)
    txtHost:SetAllPoints(hp)
    txtHost:SetFrameLevel(hp:GetFrameLevel() + 3)

    local nameTxt = txtHost:CreateFontString(nil, "OVERLAY")
    nameTxt:SetFont(baseFont, 11, "")
    nameTxt:SetPoint("TOPLEFT", txtHost, "TOPLEFT", 7, -4)
    nameTxt:SetJustifyH("LEFT")
    if nameTxt.SetWordWrap then nameTxt:SetWordWrap(false) end
    nameTxt:SetShadowOffset(1, -1); nameTxt:SetShadowColor(0, 0, 0, 0.90)
    btn.nameText = nameTxt

    local pctTxt = txtHost:CreateFontString(nil, "OVERLAY")
    pctTxt:SetFont(numFont, 11, "")
    pctTxt:SetPoint("TOPRIGHT", txtHost, "TOPRIGHT", -7, -4)
    pctTxt:SetJustifyH("RIGHT")
    pctTxt:SetShadowOffset(1, -1); pctTxt:SetShadowColor(0, 0, 0, 0.90)
    btn.pctText = pctTxt

    local specTxt = txtHost:CreateFontString(nil, "OVERLAY")
    specTxt:SetFont(baseFont, 9, "")
    specTxt:SetPoint("BOTTOMLEFT", txtHost, "BOTTOMLEFT", 7, 3)
    specTxt:SetJustifyH("LEFT")
    if specTxt.SetWordWrap then specTxt:SetWordWrap(false) end
    specTxt:SetShadowOffset(1, -1); specTxt:SetShadowColor(0, 0, 0, 0.90)
    btn.specText = specTxt

    local hpTxt = txtHost:CreateFontString(nil, "OVERLAY")
    hpTxt:SetFont(numFont, 9, "")
    hpTxt:SetPoint("BOTTOMRIGHT", txtHost, "BOTTOMRIGHT", -7, 3)
    hpTxt:SetJustifyH("RIGHT")
    hpTxt:SetShadowOffset(1, -1); hpTxt:SetShadowColor(0, 0, 0, 0.90)
    btn.hpText = hpTxt

    -- Target / Focus highlight border
    local hiHost = CreateFrame("Frame", nil, btn)
    hiHost:SetAllPoints(btn)
    hiHost:SetFrameLevel(txtHost:GetFrameLevel() + 2)
    local tEdges = {}
    for i, sp in ipairs({
        {"TOPLEFT", "TOPRIGHT", true},
        {"BOTTOMLEFT", "BOTTOMRIGHT", true},
        {"TOPLEFT", "BOTTOMLEFT", false},
        {"TOPRIGHT", "BOTTOMRIGHT", false},
    }) do
        local e = hiHost:CreateTexture(nil, "OVERLAY")
        e:SetTexture(QUI.Style.white)
        e:SetPoint(sp[1], hiHost, sp[1], 0, 0)
        e:SetPoint(sp[2], hiHost, sp[2], 0, 0)
        e:Hide()
        tEdges[i] = e
    end
    btn.targetEdges = tEdges

    -- Raid target icon (Skull / Moon / etc.) docked crisply on top-center of arena frame
    local rMark = hiHost:CreateTexture(nil, "OVERLAY")
    rMark:SetTexture("Interface\\TargetingFrame\\UI-RaidTargetingIcons")
    rMark:SetSize(18, 18)
    rMark:SetPoint("CENTER", btn, "TOP", 0, 2)
    rMark:Hide()
    btn.raidMark = rMark

    -- PvP Trinket box on the right
    local tBox = makeBorderBox(btn, true)
    local tIcon = tBox:CreateTexture(nil, "ARTWORK")
    tIcon:SetPoint("TOPLEFT", tBox, "TOPLEFT", 1, -1)
    tIcon:SetPoint("BOTTOMRIGHT", tBox, "BOTTOMRIGHT", -1, 1)
    tIcon:SetTexture(trinketTexture())
    tIcon:SetTexCoord(0.08, 0.92, 0.08, 0.92)
    tBox.icon = tIcon

    local tReady = tBox:CreateTexture(nil, "OVERLAY")
    tReady:SetTexture(QUI.Style.white)
    tReady:SetPoint("BOTTOMLEFT", tBox, "BOTTOMLEFT", 1, 1)
    tReady:SetPoint("BOTTOMRIGHT", tBox, "BOTTOMRIGHT", -1, 1)
    tReady:SetHeight(2)
    tReady:SetVertexColor(0.28, 0.88, 0.56, 0.96)
    tBox.readyBar = tReady

    local tShade = tBox:CreateTexture(nil, "OVERLAY")
    tShade:SetTexture(QUI.Style.white)
    tShade:SetAllPoints(tIcon)
    tShade:SetVertexColor(0, 0, 0, 0.64)
    tShade:Hide()
    tBox.shade = tShade

    local tCd = CreateFrame("Cooldown", nil, tBox, "CooldownFrameTemplate")
    tCd:SetAllPoints(tIcon)
    tBox.cd = tCd

    local tTime = tBox:CreateFontString(nil, "OVERLAY")
    tTime:SetFont(numFont, 12, "OUTLINE")
    tTime:SetPoint("CENTER", tBox, "CENTER", 0, 0)
    tTime:SetShadowOffset(1, -1); tTime:SetShadowColor(0, 0, 0, 0.95)
    tTime:Hide()
    tBox.time = tTime
    btn.trinketBox = tBox

    -- 3 DR slots to the right of Trinket
    btn.drSlots = {}
    for d = 1, 3 do
        local dBox = makeBorderBox(btn, true)
        local dIcon = dBox:CreateTexture(nil, "ARTWORK")
        dIcon:SetPoint("TOPLEFT", dBox, "TOPLEFT", 1, -1)
        dIcon:SetPoint("BOTTOMRIGHT", dBox, "BOTTOMRIGHT", -1, 1)
        dIcon:SetTexCoord(0.08, 0.92, 0.08, 0.92)
        dBox.icon = dIcon

        local dShade = dBox:CreateTexture(nil, "OVERLAY")
        dShade:SetTexture(QUI.Style.white)
        dShade:SetAllPoints(dIcon)
        dShade:SetVertexColor(0, 0, 0, 0.34)
        dBox.shade = dShade

        local dPill = dBox:CreateTexture(nil, "OVERLAY")
        dPill:SetTexture(QUI.Style.white)
        dPill:SetPoint("BOTTOMLEFT", dBox, "BOTTOMLEFT", 1, 1)
        dPill:SetPoint("BOTTOMRIGHT", dBox, "BOTTOMRIGHT", -1, 1)
        dPill:SetHeight(10)
        dPill:SetVertexColor(0.06, 0.06, 0.08, 0.82)
        dBox.pill = dPill

        local dStage = dBox:CreateFontString(nil, "OVERLAY")
        dStage:SetFont(numFont, 8, "OUTLINE")
        dStage:SetPoint("BOTTOM", dBox, "BOTTOM", 0, 2)
        dStage:SetShadowOffset(1, -1); dStage:SetShadowColor(0, 0, 0, 0.95)
        dBox.stageText = dStage

        local dTime = dBox:CreateFontString(nil, "OVERLAY")
        dTime:SetFont(numFont, 10, "OUTLINE")
        dTime:SetPoint("TOP", dBox, "TOP", 0, -2)
        dTime:SetShadowOffset(1, -1); dTime:SetShadowColor(0, 0, 0, 0.95)
        dBox.timeText = dTime

        dBox:Hide()
        btn.drSlots[d] = dBox
    end

    -- Built-in enemy cast bar cleanly docked below the main frame
    local castHost = makeBorderBox(btn, true)
    local castIcon = castHost:CreateTexture(nil, "ARTWORK")
    castIcon:SetTexCoord(0.08, 0.92, 0.08, 0.92)
    castHost.icon = castIcon

    local castBar = CreateFrame("StatusBar", nil, castHost)
    castBar:SetStatusBarTexture(QUI.media .. "bar-center.tga")
    castBar:SetMinMaxValues(0, 1)
    castBar:SetValue(0)
    local castHi = castBar:CreateTexture(nil, "ARTWORK")
    castHi:SetTexture(QUI.Style.white)
    castHi:SetPoint("TOPLEFT", castBar, "TOPLEFT", 0, 0)
    castHi:SetPoint("TOPRIGHT", castBar, "TOPRIGHT", 0, 0)
    castHi:SetHeight(1)
    castHi:SetVertexColor(1, 0.98, 0.92, 0.22)
    castHost.bar = castBar

    local castName = castBar:CreateFontString(nil, "OVERLAY")
    castName:SetFont(baseFont, 9, "")
    castName:SetPoint("LEFT", castBar, "LEFT", 5, 0)
    castName:SetJustifyH("LEFT")
    if castName.SetWordWrap then castName:SetWordWrap(false) end
    castName:SetShadowOffset(1, -1); castName:SetShadowColor(0, 0, 0, 0.90)
    castHost.name = castName

    local castTime = castBar:CreateFontString(nil, "OVERLAY")
    castTime:SetFont(numFont, 9, "")
    castTime:SetPoint("RIGHT", castBar, "RIGHT", -5, 0)
    castTime:SetJustifyH("RIGHT")
    castTime:SetShadowOffset(1, -1); castTime:SetShadowColor(0, 0, 0, 0.90)
    castHost.time = castTime

    castHost:Hide()
    btn.cast = castHost

    btn:Hide()
    return btn
end

function A.Layout()
    local c = cfg()
    if not c or not A.anchor then return end
    local th = QUI.Style.Theme()
    local ec = QUI.Style.EdgeColor()
    local glass = QUI.Style.IsGlass()
    local w = c.width or 216
    local h = c.height or 46
    local ph = math.min(h - 20, c.powerHeight or 8)
    local ch = c.castHeight or 15
    local sp = c.spacing or 22
    local gap = 2
    local showClass = c.classIcon ~= false
    local showTrinket = c.trinket ~= false
    local iconW = showClass and h or 0
    local trinketW = showTrinket and h or 0
    local totalW = w + (showClass and (iconW + gap) or 0) + (showTrinket and (trinketW + gap) or 0)
    local step = h + sp

    A.anchor:SetScale(c.scale or 1)
    local visibleSlots = (A.test or A.moverPreview) and math.max(1, math.min(5, A.testCount or 3)) or 3
    A.anchor:SetSize(totalW, step * visibleSlots - math.max(0, sp - ch - 4))

    if A.testHeader then
        local acc = QUI.db.general.accent
        A.testHeader:SetFont(QUI.Style.Font(), 10, "")
        A.testHeader:SetTextColor(acc[1] * 0.55 + th.text[1] * 0.45, acc[2] * 0.55 + th.text[2] * 0.45, acc[3] * 0.55 + th.text[3] * 0.45, 0.95)
        A.testHeader:SetText("QUI Gladius • тест (" .. tostring(visibleSlots) .. " врага)")
        if A.test and not A.moverPreview then A.testHeader:Show() else A.testHeader:Hide() end
    end

    local fSize = QUI.db.pvp.fontSize or 11
    for i = 1, MAX_ARENA do
        local btn = A.frames[i]
        if btn then
            if not InCombatLockdown() then
                btn:ClearAllPoints()
                btn:SetPoint("TOPLEFT", A.anchor, "TOPLEFT", showClass and (iconW + gap) or 0, -(i - 1) * step)
                btn:SetSize(w, h)
            end
            QUI.Style.PaintPanel(btn.panel)

            -- HP & Power inside main block
            btn.hp:ClearAllPoints()
            btn.hp:SetPoint("TOPLEFT", btn, "TOPLEFT", 1, -1)
            btn.hp:SetPoint("TOPRIGHT", btn, "TOPRIGHT", -1, -1)
            btn.hp:SetHeight(math.max(14, h - ph - 3))
            btn.hp.bg:SetVertexColor(th.deepBg[1], th.deepBg[2], th.deepBg[3], glass and 0.65 or 0.92)

            btn.sep:ClearAllPoints()
            btn.sep:SetPoint("TOPLEFT", btn.hp, "BOTTOMLEFT", 0, 0)
            btn.sep:SetPoint("TOPRIGHT", btn.hp, "BOTTOMRIGHT", 0, 0)
            btn.sep:SetVertexColor(0, 0, 0, 0.78)

            btn.power:ClearAllPoints()
            btn.power:SetPoint("TOPLEFT", btn.sep, "BOTTOMLEFT", 0, 0)
            btn.power:SetPoint("BOTTOMRIGHT", btn, "BOTTOMRIGHT", -1, 1)
            btn.power.bg:SetVertexColor(th.deepBg[1], th.deepBg[2], th.deepBg[3], glass and 0.72 or 0.95)

            -- Fonts
            btn.nameText:SetFont(QUI.Style.Font(), fSize, "")
            btn.nameText:SetTextColor(0.98, 0.96, 0.93, 1)
            btn.nameText:SetWidth(math.max(60, w - 60))
            btn.nameText:SetHeight(fSize + 3)
            btn.pctText:SetFont(QUI.Style.Font("number"), fSize, "")
            btn.pctText:SetTextColor(0.98, 0.96, 0.93, 1)
            btn.specText:SetFont(QUI.Style.Font(), math.max(9, fSize - 2), "")
            btn.specText:SetTextColor(0.90, 0.87, 0.83, 0.92)
            btn.specText:SetWidth(math.max(60, w - 68))
            btn.specText:SetHeight(math.max(11, fSize))
            btn.hpText:SetFont(QUI.Style.Font("number"), math.max(9, fSize - 2), "")
            btn.hpText:SetTextColor(0.92, 0.89, 0.85, 0.90)
            btn.focusTag:SetFont(QUI.Style.Font("number"), 9, "OUTLINE")

            -- Class / Spec icon box on left
            if showClass then
                btn.classBox:ClearAllPoints()
                btn.classBox:SetPoint("TOPRIGHT", btn, "TOPLEFT", -gap, 0)
                btn.classBox:SetSize(h, h)
                paintBox(btn.classBox, th.deepBg, glass and 0.65 or 0.94, ec, glass and 0.55 or 0.82, 1)
                btn.classBox.ccTime:SetFont(QUI.Style.Font("number"), math.max(12, math.floor(h * 0.34)), "OUTLINE")
                btn.classBox:Show()
            else
                btn.classBox:Hide()
            end

            -- Trinket box on right
            if showTrinket then
                btn.trinketBox:ClearAllPoints()
                btn.trinketBox:SetPoint("TOPLEFT", btn, "TOPRIGHT", gap, 0)
                btn.trinketBox:SetSize(h, h)
                paintBox(btn.trinketBox, th.deepBg, glass and 0.65 or 0.94, ec, glass and 0.55 or 0.82, 1)
                btn.trinketBox.time:SetFont(QUI.Style.Font("number"), math.max(11, math.floor(h * 0.28)), "OUTLINE")
                btn.trinketBox:Show()
            else
                btn.trinketBox:Hide()
            end

            -- DR slots to the right of trinket (or main frame if trinket hidden)
            local drSize = math.min(28, math.max(24, math.floor(h * 0.60)))
            local drAnchor = showTrinket and btn.trinketBox or btn
            for d = 1, 3 do
                local dBox = btn.drSlots[d]
                dBox:ClearAllPoints()
                dBox:SetPoint("LEFT", drAnchor, "RIGHT", 5 + (d - 1) * (drSize + 4), 0)
                dBox:SetSize(drSize, drSize)
                dBox.timeText:SetFont(QUI.Style.Font("number"), 10, "OUTLINE")
                dBox.stageText:SetFont(QUI.Style.Font("number"), 8, "OUTLINE")
            end

            -- Castbar directly below main block
            btn.cast:ClearAllPoints()
            btn.cast:SetPoint("TOPLEFT", btn, "BOTTOMLEFT", 0, -2)
            btn.cast:SetSize(w, ch)
            paintBox(btn.cast, th.deepBg, glass and 0.72 or 0.95, ec, glass and 0.50 or 0.76, 1)
            btn.cast.icon:ClearAllPoints()
            btn.cast.icon:SetPoint("TOPLEFT", btn.cast, "TOPLEFT", 1, -1)
            btn.cast.icon:SetSize(ch - 2, ch - 2)
            btn.cast.bar:ClearAllPoints()
            btn.cast.bar:SetPoint("TOPLEFT", btn.cast, "TOPLEFT", ch, -1)
            btn.cast.bar:SetPoint("BOTTOMRIGHT", btn.cast, "BOTTOMRIGHT", -1, 1)
            btn.cast.name:SetFont(QUI.Style.Font(), math.max(9, fSize - 2), "")
            btn.cast.name:SetTextColor(0.97, 0.95, 0.92, 1)
            btn.cast.name:SetWidth(math.max(40, w - ch - 44))
            btn.cast.name:SetHeight(ch)
            btn.cast.time:SetFont(QUI.Style.Font("number"), math.max(9, fSize - 2), "")
            btn.cast.time:SetTextColor(0.97, 0.95, 0.92, 1)
        end
    end
end

local function updateHighlight(btn, isTarget, isFocus)
    local acc = QUI.db.general.accent
    local edges = btn.targetEdges
    if isTarget then
        for i = 1, 4 do
            if i <= 2 then edges[i]:SetHeight(2) else edges[i]:SetWidth(2) end
            edges[i]:SetVertexColor(acc[1], acc[2], acc[3], 0.98)
            edges[i]:Show()
        end
        if btn.targetStrip then
            btn.targetStrip:SetVertexColor(acc[1], acc[2], acc[3], 1)
            btn.targetStrip:Show()
        end
    elseif isFocus then
        for i = 1, 4 do
            if i <= 2 then edges[i]:SetHeight(1) else edges[i]:SetWidth(1) end
            edges[i]:SetVertexColor(0.98, 0.80, 0.26, 0.94)
            edges[i]:Show()
        end
        if btn.targetStrip then btn.targetStrip:Hide() end
    else
        for i = 1, 4 do edges[i]:Hide() end
        if btn.targetStrip then btn.targetStrip:Hide() end
    end
    if btn.focusBadge then
        if isFocus then btn.focusBadge:Show() else btn.focusBadge:Hide() end
    end
end

local function updateTrinketVisual(btn, expires, duration)
    local tBox = btn.trinketBox
    if not tBox then return end
    local now = GetTime()
    local rem = expires and (expires - now) or 0
    if rem > 0.2 then
        tBox.icon:SetDesaturated(true)
        tBox.icon:SetVertexColor(0.55, 0.55, 0.55, 1)
        tBox.shade:Show()
        tBox.readyBar:Hide()
        tBox.time:SetText(fmtTime(rem))
        tBox.time:SetTextColor(1, 0.88, 0.45, 1)
        tBox.time:Show()
    else
        tBox.icon:SetDesaturated(false)
        tBox.icon:SetVertexColor(1, 1, 1, 1)
        tBox.shade:Hide()
        tBox.readyBar:Show()
        tBox.time:Hide()
    end
end

local function updateDrVisuals(btn, drList)
    local c = cfg()
    local th = QUI.Style.Theme()
    local showDr = c and c.dr ~= false
    local now = GetTime()
    for d = 1, 3 do
        local slot = btn.drSlots[d]
        local entry = showDr and drList and drList[d]
        if entry and entry.expires and entry.expires > now then
            local rem = entry.expires - now
            local col = DR_STAGE_COLOR[math.min(3, entry.stage or 1)] or DR_STAGE_COLOR[1]
            slot.icon:SetTexture(entry.icon or "Interface\\Icons\\INV_Misc_QuestionMark")
            paintBox(slot, th.deepBg, 0.90, col, 0.95, 1)
            slot.timeText:SetText(string.format("%d", math.ceil(rem)))
            slot.timeText:SetTextColor(1, 1, 1, 1)
            slot.stageText:SetText(DR_STAGE_LABEL[math.min(3, entry.stage or 1)] or "")
            slot.stageText:SetTextColor(col[1], col[2], col[3], 1)
            slot:Show()
        else
            slot:Hide()
        end
    end
end

local function scanUnitCC(unit)
    local bestPrio, bestIcon, bestExp = 0, nil, 0
    local function scan(fn)
        for idx = 1, 40 do
            local name, _, icon, _, _, dur, exp, _, _, _, spellId = fn(unit, idx)
            if not name then break end
            local info = spellId and CC_SPELLS[spellId]
            if info and info.prio >= bestPrio and exp and exp > GetTime() then
                bestPrio, bestIcon, bestExp = info.prio, icon, exp
            end
        end
    end
    scan(UnitDebuff)
    scan(UnitBuff)
    return bestIcon, bestExp
end

local function updateUnitFrame(btn)
    local c = cfg()
    if not c or not isEnabled() then
        if not InCombatLockdown() then btn:Hide() end
        return
    end
    local i = btn.index
    local unit = btn.unit

    if A.test or A.moverPreview then
        local maxT = math.max(1, math.min(5, A.testCount or 3))
        local sample = i <= maxT and TEST_UNITS[i] or nil
        if not sample then
            if not InCombatLockdown() then btn:Hide() end
            return
        end
        if not InCombatLockdown() then btn:Show() end
        btn:SetAlpha(1)
        local cc = RAID_CLASS_COLORS and RAID_CLASS_COLORS[sample.class] or {r = 0.6, g = 0.6, b = 0.6}
        local r, g, b = QUI.Style.Soften(cc.r, cc.g, cc.b)
        btn.hp:SetMinMaxValues(0, 1)
        btn.hp:SetSmoothValue(sample.hp, true)
        btn.hp:SetStatusBarColor(r, g, b, 1)
        local pc = POWER_COLORS[sample.powerType] or POWER_COLORS[0]
        btn.power:SetMinMaxValues(0, 1)
        btn.power:SetSmoothValue(sample.power, true)
        btn.power:SetStatusBarColor(pc[1], pc[2], pc[3], 1)
        btn.nameText:SetText(sample.name)
        btn.pctText:SetText(string.format("%d%%", math.floor(sample.hp * 100 + 0.5)))
        btn.specText:SetText(sample.spec)
        btn.hpText:SetText(fmtShort(sample.maxHp * sample.hp))

        if sample.cc and c.ccOverlay ~= false then
            btn.classBox.icon:SetTexture(sample.cc.icon)
            btn.classBox.icon:SetTexCoord(0.07, 0.93, 0.07, 0.93)
            btn.classBox.ccShade:Show()
            btn.classBox.ccTime:SetText(fmtTime(sample.cc.rem))
            btn.classBox.ccTime:SetTextColor(1, 0.86, 0.35, 1)
            btn.classBox.ccTime:Show()
        else
            setClassIcon(btn.classBox.icon, sample.class, sample.icon)
            btn.classBox.ccShade:Hide()
            btn.classBox.ccTime:Hide()
        end

        updateHighlight(btn, sample.target, sample.focus)
        if btn.raidMark then
            local sampleMark = (i == 1 and 8) or (i == 2 and 5) or nil
            if sampleMark and SetRaidTargetIconTexture then
                SetRaidTargetIconTexture(btn.raidMark, sampleMark)
                btn.raidMark:Show()
            else
                btn.raidMark:Hide()
            end
        end
        local now = GetTime()
        updateTrinketVisual(btn, sample.trinketCd > 0 and (now + sample.trinketCd) or 0, 120)

        local drList = {}
        for _, d in ipairs(sample.drs or {}) do
            table.insert(drList, {icon = d.icon, stage = d.stage, expires = now + d.rem})
        end
        updateDrVisuals(btn, drList)

        if sample.cast and c.casts ~= false then
            local prog = (now % sample.cast.dur) / sample.cast.dur
            btn.cast.icon:SetTexture(sample.cast.icon)
            btn.cast.bar:SetMinMaxValues(0, 1)
            btn.cast.bar:SetValue(prog)
            local acc = QUI.db.general.accent
            btn.cast.bar:SetStatusBarColor(acc[1] * 0.6 + 0.38, acc[2] * 0.5 + 0.30, acc[3] * 0.4 + 0.14, 1)
            btn.cast.name:SetText(sample.cast.name)
            btn.cast.time:SetText(string.format("%.1f", sample.cast.dur * (1 - prog)))
            btn.cast:Show()
        else
            btn.cast:Hide()
        end
        return
    end

    -- Real Arena mode
    local exists = UnitExists(unit)
    local numOpps = GetNumArenaOpponents and GetNumArenaOpponents() or 0
    local numPrep = GetNumArenaOpponentSpecs and GetNumArenaOpponentSpecs() or 0
    local maxShown = math.max(numOpps, numPrep)

    if not inArena() or (not exists and i > maxShown) then
        if not InCombatLockdown() then btn:Hide() end
        return
    end
    if not InCombatLockdown() then btn:Show() end

    local specName, specIcon
    if GetArenaOpponentSpec and GetSpecializationInfoByID then
        local specID = GetArenaOpponentSpec(i)
        if specID and specID > 0 then
            local _, sName, _, sIcon = GetSpecializationInfoByID(specID)
            specName, specIcon = sName, sIcon
        end
    end

    if exists then
        btn:SetAlpha(1)
        local name = UnitName(unit) or ("Враг " .. i)
        local _, classFile = UnitClass(unit)
        local dead = UnitIsDeadOrGhost(unit)
        local hpVal = dead and 0 or (UnitHealth(unit) or 0)
        local hpMax = math.max(1, UnitHealthMax(unit) or 1)
        local powVal = UnitPower(unit) or 0
        local powMax = math.max(1, UnitPowerMax(unit) or 1)
        local powType = UnitPowerType(unit) or 0

        local cc = classFile and RAID_CLASS_COLORS and RAID_CLASS_COLORS[classFile] or {r = 0.6, g = 0.6, b = 0.6}
        local r, g, b = QUI.Style.Soften(cc.r, cc.g, cc.b)
        btn.hp:SetMinMaxValues(0, hpMax)
        btn.hp:SetSmoothValue(hpVal)
        btn.hp:SetStatusBarColor(r, g, b, dead and 0.35 or 1)

        local pc = POWER_COLORS[powType] or POWER_COLORS[0]
        btn.power:SetMinMaxValues(0, powMax)
        btn.power:SetSmoothValue(powVal)
        btn.power:SetStatusBarColor(pc[1], pc[2], pc[3], dead and 0.35 or 1)

        btn.nameText:SetText(name)
        btn.pctText:SetText(dead and "Мёртв" or string.format("%d%%", math.floor(hpVal / hpMax * 100 + 0.5)))
        btn.specText:SetText(specName or (classFile and CLASS_RU[classFile]) or "")
        btn.hpText:SetText(dead and "" or fmtShort(hpVal))

        local ccIcon, ccExp = nil, 0
        if c.ccOverlay ~= false and not dead then
            ccIcon, ccExp = scanUnitCC(unit)
        end
        if ccIcon and ccExp > GetTime() then
            btn.classBox.icon:SetTexture(ccIcon)
            btn.classBox.icon:SetTexCoord(0.07, 0.93, 0.07, 0.93)
            btn.classBox.ccShade:Show()
            btn.classBox.ccTime:SetText(fmtTime(ccExp - GetTime()))
            btn.classBox.ccTime:SetTextColor(1, 0.86, 0.35, 1)
            btn.classBox.ccTime:Show()
        else
            setClassIcon(btn.classBox.icon, classFile, specIcon)
            btn.classBox.ccShade:Hide()
            btn.classBox.ccTime:Hide()
        end

        updateHighlight(btn, UnitIsUnit("target", unit), UnitIsUnit("focus", unit))
        if btn.raidMark then
            local rIdx = GetRaidTargetIndex and GetRaidTargetIndex(unit)
            if rIdx and rIdx >= 1 and rIdx <= 8 and SetRaidTargetIconTexture then
                SetRaidTargetIconTexture(btn.raidMark, rIdx)
                btn.raidMark:Show()
            else
                btn.raidMark:Hide()
            end
        end

        local guid = UnitGUID(unit)
        btn.guid = guid
        local tk = guid and A.trinkets[guid]
        updateTrinketVisual(btn, tk and tk.expires, tk and tk.dur)

        local drList = {}
        local now = GetTime()
        local byCat = guid and A.dr[guid]
        if byCat then
            for cat, entry in pairs(byCat) do
                if entry.expires > now then
                    table.insert(drList, entry)
                else
                    byCat[cat] = nil
                end
            end
            table.sort(drList, function(a, b2) return a.expires > b2.expires end)
        end
        updateDrVisuals(btn, drList)

        -- Castbar update
        if c.casts ~= false then
            local cname, _, _, ctex, startMS, endMS, _, _, notInt = UnitCastingInfo(unit)
            local channeling = false
            if not cname then
                cname, _, _, ctex, startMS, endMS, _, notInt = UnitChannelInfo(unit)
                channeling = cname ~= nil
            end
            if cname and startMS and endMS and endMS > startMS then
                local nowS = GetTime()
                local sS, eS = startMS / 1000, endMS / 1000
                local dur = math.max(0.1, eS - sS)
                local val = channeling and math.max(0, eS - nowS) or math.max(0, nowS - sS)
                btn.cast.icon:SetTexture(ctex or "Interface\\Icons\\INV_Misc_QuestionMark")
                btn.cast.bar:SetMinMaxValues(0, dur)
                btn.cast.bar:SetValue(val)
                if notInt then
                    btn.cast.bar:SetStatusBarColor(0.58, 0.62, 0.70, 1)
                else
                    local acc = QUI.db.general.accent
                    btn.cast.bar:SetStatusBarColor(acc[1] * 0.55 + 0.42, acc[2] * 0.5 + 0.30, acc[3] * 0.4 + 0.14, 1)
                end
                btn.cast.name:SetText(cname)
                btn.cast.time:SetText(string.format("%.1f", math.max(0, eS - nowS)))
                btn.cast:Show()
            else
                btn.cast:Hide()
            end
        else
            btn.cast:Hide()
        end
    else
        -- Stealth / Prep state: enemy exists in bracket but not currently visible
        btn:SetAlpha(0.52)
        btn.hp:SetMinMaxValues(0, 1); btn.hp:SetValue(1)
        btn.hp:SetStatusBarColor(0.35, 0.34, 0.38, 1)
        btn.power:SetMinMaxValues(0, 1); btn.power:SetValue(1)
        btn.power:SetStatusBarColor(0.28, 0.34, 0.46, 1)
        btn.nameText:SetText("Враг " .. i)
        btn.pctText:SetText("")
        btn.specText:SetText(specName or "Незаметность")
        btn.hpText:SetText("")
        setClassIcon(btn.classBox.icon, nil, specIcon)
        btn.classBox.ccShade:Hide(); btn.classBox.ccTime:Hide()
        updateHighlight(btn, false, false)
        if btn.raidMark then btn.raidMark:Hide() end
        btn.cast:Hide()
        updateDrVisuals(btn, nil)
        updateTrinketVisual(btn, 0, 120)
    end
end

function A.UpdateAll()
    for i = 1, MAX_ARENA do
        if A.frames[i] then updateUnitFrame(A.frames[i]) end
    end
end

local function onCombatLog(...)
    if not isEnabled() or not inArena() then return end
    local subevent, srcGUID, destGUID, spellId
    if IS_MOP then
        subevent = select(2, ...)
        srcGUID  = select(4, ...)
        destGUID = select(8, ...)
        spellId  = select(12, ...)
    else
        subevent = select(2, ...)
        srcGUID  = select(3, ...)
        destGUID = select(6, ...)
        spellId  = select(9, ...)
    end
    if not spellId then return end

    if subevent == "SPELL_CAST_SUCCESS" and srcGUID and TRINKET_SPELLS[spellId] then
        local dur = TRINKET_SPELLS[spellId]
        local now = GetTime()
        A.trinkets[srcGUID] = { expires = now + dur, dur = dur }
        for i = 1, MAX_ARENA do
            local btn = A.frames[i]
            if btn and btn.guid == srcGUID and btn.trinketBox and btn.trinketBox.cd then
                btn.trinketBox.cd:SetCooldown(now, dur)
            end
        end
    elseif (subevent == "SPELL_AURA_APPLIED" or subevent == "SPELL_AURA_REFRESH" or subevent == "SPELL_AURA_REMOVED") and destGUID then
        local info = CC_SPELLS[spellId]
        if info and info.cat then
            local byCat = A.dr[destGUID]
            if not byCat then byCat = {}; A.dr[destGUID] = byCat end
            local now = GetTime()
            local cur = byCat[info.cat]
            local _, _, icon = GetSpellInfo(spellId)
            if subevent == "SPELL_AURA_REMOVED" then
                if cur then cur.expires = now + DR_RESET_TIME end
            else
                if not cur or cur.expires <= now then
                    cur = { stage = 1, icon = icon, expires = now + DR_RESET_TIME + 4 }
                    byCat[info.cat] = cur
                else
                    cur.stage = math.min(3, (cur.stage or 1) + 1)
                    cur.icon = icon or cur.icon
                    cur.expires = now + DR_RESET_TIME + 4
                end
            end
        end
    end
end

function A.SetTest(on, count)
    if on and not isEnabled() then
        QUI.Print("Включи «Оформлять окна PvP» и «Встроенный Gladius (QUI)» в /qui arena.")
        return
    end
    A.test = on and true or false
    if count then A.testCount = math.max(1, math.min(5, tonumber(count) or 3)) end
    A.Refresh()
    if QUI.Movers and QUI.Movers.unlocked then QUI.Movers.Refresh() end
    if QUI.Options and QUI.Options.RefreshTheme then QUI.Options.RefreshTheme() end
end

function A.OnMoverToggle(unlocked)
    A.moverPreview = unlocked and true or false
    A.Refresh()
end

function A.Refresh()
    if not A.built then return end
    if InCombatLockdown() then
        QUI.AfterCombat("arena-refresh", A.Refresh)
        return
    end
    if isEnabled() then
        hideBlizzArena()
        local unlocked = QUI.Movers and QUI.Movers.unlocked
        if A.test and not unlocked then
            A.anchor:SetFrameStrata("FULLSCREEN_DIALOG")
            A.anchor:SetFrameLevel(82)
        else
            A.anchor:SetFrameStrata("MEDIUM")
            A.anchor:SetFrameLevel(10)
        end
        QUI.Movers.Position("arena", A.anchor)
        A.Layout()
        A.UpdateAll()
        if A.test or A.moverPreview or inArena() then
            A.anchor:Show()
        else
            A.anchor:Hide()
        end
    else
        A.anchor:Hide()
        for i = 1, MAX_ARENA do
            if A.frames[i] then A.frames[i]:Hide() end
        end
    end
end

function A.Build()
    if A.built then return end
    A.built = true

    local anchor = CreateFrame("Frame", "QurieUIArenaAnchor", UIParent)
    anchor:SetFrameStrata("MEDIUM")
    anchor:SetFrameLevel(10)
    anchor:SetSize(312, 200)
    anchor:SetPoint("CENTER", UIParent, "CENTER", 320, 90)
    anchor:SetClampedToScreen(true)
    A.anchor = anchor

    local hdr = anchor:CreateFontString(nil, "OVERLAY")
    hdr:SetFont(QUI.Style.Font(), 10, "")
    hdr:SetPoint("BOTTOMLEFT", anchor, "TOPLEFT", 2, 5)
    hdr:SetShadowOffset(1, -1); hdr:SetShadowColor(0, 0, 0, 0.9)
    hdr:Hide()
    A.testHeader = hdr

    for i = 1, MAX_ARENA do
        A.frames[i] = createEnemyFrame(i)
    end

    QUI.Movers.Register("arena", anchor, function() return QUI.db.pvp.arena end, {
        label = "Арена (QUI Gladius)",
        position = true,
        restore = true,
        autoPosition = true,
        active = function() return isEnabled() end,
    })
    QUI.Style.RegisterHoverFade("arena", {
        hit = { anchor },
        targets = { anchor },
        keep = function() return A.test end,
        enabled = function() return isEnabled() and QUI.db and QUI.db.pvp and QUI.db.pvp.arena and QUI.db.pvp.arena.fadeOnHover end,
        showInCombat = function() return QUI.db and QUI.db.pvp and QUI.db.pvp.arena and QUI.db.pvp.arena.fadeInCombat end,
    })

    -- Always register /gladius slash commands for integrated QUI Gladius
    SLASH_QUIGLADIUS1 = "/gladius"
    SlashCmdList.QUIGLADIUS = function(msg)
        local cmd, arg = (msg or ""):match("^%s*(%S*)%s*(%S*)")
        cmd = (cmd or ""):lower()
        if cmd == "test" then
            local cnt = tonumber(arg)
            if cnt then A.SetTest(true, cnt) else A.SetTest(not A.test, 3) end
            QUI.Print("Gladius (QUI): тест " .. (A.test and ("включён (" .. (A.testCount or 3) .. " врага).") or "выключен."))
        elseif cmd == "hide" or cmd == "off" then
            A.SetTest(false)
            QUI.Print("Gladius (QUI): тест выключен.")
        elseif cmd == "unlock" then
            if not A.test then A.SetTest(true) end
            QUI.Movers.SetUnlocked(true)
        elseif cmd == "lock" then
            QUI.Movers.SetUnlocked(false)
        else
            if QUI.Options then
                QUI.Options.Open()
                QUI.Options.ShowSection("pvp")
            end
        end
    end

    local ev = CreateFrame("Frame")
    ev:RegisterEvent("ADDON_LOADED")
    ev:RegisterEvent("PLAYER_ENTERING_WORLD")
    ev:RegisterEvent("ARENA_OPPONENT_UPDATE")
    if IS_MOP then ev:RegisterEvent("ARENA_PREP_OPPONENT_SPECIALIZATIONS") end
    ev:RegisterEvent("UNIT_HEALTH")
    ev:RegisterEvent("UNIT_MAXHEALTH")
    ev:RegisterEvent("UNIT_POWER")
    ev:RegisterEvent("UNIT_MAXPOWER")
    ev:RegisterEvent("UNIT_AURA")
    ev:RegisterEvent("PLAYER_TARGET_CHANGED")
    ev:RegisterEvent("PLAYER_FOCUS_CHANGED")
    ev:RegisterEvent("RAID_TARGET_UPDATE")
    ev:RegisterEvent("COMBAT_LOG_EVENT_UNFILTERED")
    ev:SetScript("OnEvent", function(_, event, ...)
        if event == "ADDON_LOADED" then
            local name = ...
            if name == "Blizzard_ArenaUI" and isEnabled() then
                QUI.AfterCombat("arena-hide-blizz", hideBlizzArena)
            end
        elseif event == "PLAYER_ENTERING_WORLD" then
            A.dr = {}
            A.trinkets = {}
            QUI.Call(A.Refresh)
        elseif event == "COMBAT_LOG_EVENT_UNFILTERED" then
            QUI.Call(onCombatLog, ...)
        elseif event == "ARENA_OPPONENT_UPDATE" or event == "ARENA_PREP_OPPONENT_SPECIALIZATIONS" then
            if isEnabled() then
                if not InCombatLockdown() then hideBlizzArena() end
                QUI.Call(A.Refresh)
            end
        elseif isEnabled() and (A.test or A.moverPreview or inArena()) then
            QUI.Call(A.UpdateAll)
        end
    end)

    local acc = 0
    ev:SetScript("OnUpdate", function(_, elapsed)
        if not isEnabled() or (not A.test and not A.moverPreview and not inArena()) then return end
        acc = acc + elapsed
        if acc >= 0.08 then
            acc = 0
            QUI.Call(A.UpdateAll)
        end
    end)
    A.events = ev
end

QUI.RegisterModule("Arena", A)
end
