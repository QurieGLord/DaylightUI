local _, QUI = ...
local S = { hooks = {}, watched = {}, runner = CreateFrame("Frame") }
QUI.Social = S

local function cfg()
    local c = QUI.db.character
    return { enabled = c.enabled, border = c.border, fontSize = c.fontSize, opacity = c.opacity, embellish = c.embellish }
end

local ui = QUI.NativeSkin.New(cfg, function() S.Request() end)
S.ui = ui

local function luminousAccent()
    local c = QUI.db.general.accent
    local th = QUI.Style.Theme()
    return c[1] * 0.40 + th.text[1] * 0.60, c[2] * 0.40 + th.text[2] * 0.60, c[3] * 0.40 + th.text[3] * 0.60
end

local function watch(frame)
    if not frame or S.watched[frame] then return end
    S.watched[frame] = true
    frame:HookScript("OnShow", function() S.Request() end)
end

local function styleHeader(root, titleObj, closeBtn, headerH)
    local hh = headerH or 38
    ui:StripChrome(root)
    local p = ui:Panel(root)
    if p then
        QUI.Style.FinishPanel(p, {
            enabled = QUI.db.character.embellish,
            intensity = .55,
            headerHeight = hh,
            glint = true,
            glintY = hh,
        })
    end
    ui:Dress(root, 0)
    local th = QUI.Style.Theme()
    if titleObj then
        ui:Font(titleObj, QUI.db.character.fontSize + 2)
        ui:Color(titleObj, th.text[1], th.text[2], th.text[3], 1)
        ui:Place(titleObj, math.max(120, root:GetWidth() - 72), 20, "TOP", root, "TOP", 0, -10)
        titleObj:SetJustifyH("CENTER")
    end
    if closeBtn then
        if closeBtn:GetFrameLevel() < root:GetFrameLevel() + 8 then
            closeBtn:SetFrameLevel(root:GetFrameLevel() + 8)
        end
        ui:Place(closeBtn, 20, 20, "TOPRIGHT", root, "TOPRIGHT", -9, -9)
        ui:Button(closeBtn, "ui-close.tga")
    end
end

local function styleBottomTabs(root, prefix, maxTabs, activeIdx)
    local tabX = 12
    for i = 1, maxTabs do
        local tab = _G[prefix .. i]
        if tab and tab:IsShown() then
            local fs = tab.GetFontString and tab:GetFontString()
            local w = math.max(66, (fs and fs:GetStringWidth() or 54) + 22)
            ui:Place(tab, w, 24, "TOPLEFT", root, "BOTTOMLEFT", tabX, -4)
            ui:Button(tab)
            ui:SetButtonActive(tab, i == activeIdx)
            tabX = tabX + w + 4
        end
    end
end

local function styleButtons(names)
    for _, name in ipairs(names) do
        local b = _G[name]
        if b then ui:Button(b) end
    end
end

local function styleEditBoxes(names)
    for _, name in ipairs(names) do
        local eb = _G[name]
        if eb then
            ui:Decor(eb)
            ui:Backdrop(eb)
            ui:FlatPanel(eb, .28)
            ui:Font(eb, QUI.db.character.fontSize)
        end
    end
end

local function styleScrolls(names)
    for _, name in ipairs(names) do
        local sf = _G[name]
        if sf then ui:Scrollbar(sf) end
    end
end

local function skinFriends()
    local f = _G.FriendsFrame
    if not f then return end
    watch(f)
    local W, H = math.max(352, f:GetWidth()), math.max(430, f:GetHeight())
    ui:Size(f, W, H)
    styleHeader(f, _G.FriendsFrameTitleText, _G.FriendsFrameCloseButton, 38)
    for _, k in ipairs({ "FriendsFrameInset", "FriendsFrameIcon", "FriendsFramePortrait", "FriendsFramePortraitFrame", "FriendsListFrame", "IgnoreListFrame", "PendingListFrame", "WhoFrame", "ChannelFrame", "RaidFrame" }) do
        local o = _G[k]
        if o then
            if o.GetRegions then ui:StripChrome(o) else ui:Alpha(o, 0) end
        end
    end
    local inset = _G.FriendsFrameInset
    if inset then
        ui:Place(inset, W - 28, H - 118, "TOPLEFT", f, "TOPLEFT", 14, -74)
        ui:Panel(inset, .12)
    end
    if _G.FriendsFrameBattlenetFrame then ui:Decor(_G.FriendsFrameBattlenetFrame); ui:FlatPanel(_G.FriendsFrameBattlenetFrame, .22) end
    if _G.FriendsFrameBroadcastInput then
        ui:Decor(_G.FriendsFrameBroadcastInput); ui:Backdrop(_G.FriendsFrameBroadcastInput); ui:FlatPanel(_G.FriendsFrameBroadcastInput, .28)
    end
    if _G.FriendsTabHeader then
        ui:Decor(_G.FriendsTabHeader)
        local activeSub = _G.FriendsTabHeader.selectedTab or (PanelTemplates_GetSelectedTab and PanelTemplates_GetSelectedTab(_G.FriendsTabHeader)) or 1
        local subX = 14
        local maxSubW = W - 134
        for i = 1, 3 do
            local st = _G["FriendsTabHeaderTab" .. i]
            if st and st:IsShown() then
                local fs = st.GetFontString and st:GetFontString()
                local rawW = fs and fs:GetStringWidth() or 60
                local w = math.max(76, math.min(126, rawW + 22))
                if subX + w > 14 + maxSubW then w = math.max(62, 14 + maxSubW - subX) end
                ui:Place(st, w, 22, "TOPLEFT", f, "TOPLEFT", subX, -44)
                ui:Button(st)
                ui:SetButtonActive(st, i == activeSub)
                subX = subX + w + 4
            end
        end
    end
    if _G.FriendsFrameStatusDropDown then
        ui:Place(_G.FriendsFrameStatusDropDown, 98, 22, "TOPRIGHT", f, "TOPRIGHT", -14, -44)
        ui:DropDown(_G.FriendsFrameStatusDropDown, 98, 22)
    end
    if _G.WhoFrameDropDown then ui:DropDown(_G.WhoFrameDropDown) end
    local btnW = math.floor((W - 36) / 2)
    if _G.FriendsFrameAddFriendButton then ui:Place(_G.FriendsFrameAddFriendButton, btnW, 24, "BOTTOMLEFT", f, "BOTTOMLEFT", 14, 12) end
    if _G.FriendsFrameSendMessageButton then ui:Place(_G.FriendsFrameSendMessageButton, btnW, 24, "BOTTOMRIGHT", f, "BOTTOMRIGHT", -14, 12) end
    if _G.FriendsFrameIgnorePlayerButton then ui:Place(_G.FriendsFrameIgnorePlayerButton, btnW, 24, "BOTTOMLEFT", f, "BOTTOMLEFT", 14, 12) end
    if _G.FriendsFrameUnsquelchButton then ui:Place(_G.FriendsFrameUnsquelchButton, btnW, 24, "BOTTOMRIGHT", f, "BOTTOMRIGHT", -14, 12) end
    styleButtons({
        "FriendsFrameAddFriendButton", "FriendsFrameSendMessageButton",
        "FriendsFrameIgnorePlayerButton", "FriendsFrameUnsquelchButton",
        "WhoFrameWhoButton", "WhoFrameAddFriendButton", "WhoFrameGroupInviteButton",
        "ChannelFrameNewButton", "RaidFrameConvertToRaidButton", "RaidFrameRaidInfoButton",
    })
    styleEditBoxes({ "WhoFrameEditBox" })
    if inset then
        for _, sfName in ipairs({ "FriendsFrameFriendsScrollFrame", "FriendsFrameIgnoreScrollFrame" }) do
            local sf = _G[sfName]
            if sf then
                ui:Place(sf, W - 54, H - 130, "TOPLEFT", inset, "TOPLEFT", 6, -6)
                ui:Scrollbar(sf, 3)
            end
        end
    else
        styleScrolls({ "FriendsFrameFriendsScrollFrame", "FriendsFrameIgnoreScrollFrame" })
    end
    styleScrolls({ "WhoListScrollFrame", "ChannelRosterScrollFrame" })
    local active = f.selectedTab or (PanelTemplates_GetSelectedTab and PanelTemplates_GetSelectedTab(f)) or 1
    styleBottomTabs(f, "FriendsFrameTab", 5, active)
end

local function skinLookingForGuild()
    local f = _G.LookingForGuildFrame
    if not f then return end
    watch(f)
    local W, H = f:GetWidth(), f:GetHeight()
    styleHeader(f, _G.LookingForGuildFrameTitleText, _G.LookingForGuildFrameCloseButton, 38)
    for _, k in ipairs({ "LookingForGuildFrameInset", "LookingForGuildFramePortrait", "LookingForGuildFrameTabardBackground", "LookingForGuildFrameTabardEmblem", "LookingForGuildFrameTabardBorder" }) do
        local o = _G[k]
        if o then
            if o.GetRegions then ui:StripChrome(o) else ui:Alpha(o, 0) end
        end
    end
    local inset = _G.LookingForGuildFrameInset
    local insetW = W - 28
    if inset then
        ui:Place(inset, insetW, H - 90, "TOPLEFT", f, "TOPLEFT", 14, -46)
        ui:Panel(inset, .12)
    end
    local lr, lg, lb = luminousAccent()
    local cardW = insetW - 14
    local cardSpecs = {
        { "LookingForGuildInterestFrame", -8, 72 },
        { "LookingForGuildAvailabilityFrame", -86, 56 },
        { "LookingForGuildRolesFrame", -148, 86 },
        { "LookingForGuildCommentFrame", -240, 96 },
    }
    for _, spec in ipairs(cardSpecs) do
        local o = _G[spec[1]]
        if o then
            if inset then ui:Place(o, cardW, spec[3], "TOPLEFT", inset, "TOPLEFT", 7, spec[2]) end
            ui:Decor(o); ui:Backdrop(o); ui:Panel(o, .20)
            for _, reg in ipairs({ o:GetRegions() }) do
                if reg:GetObjectType() == "FontString" and not ui.owned[reg] then
                    local r, g, b = ui:NativeColor(reg)
                    if (r or 0) > 0.85 and (g or 0) > 0.70 and (b or 1) < 0.35 then
                        ui:Font(reg, QUI.db.character.fontSize)
                        ui:Color(reg, lr, lg, lb, 1)
                    end
                end
            end
            for _, ch in ipairs({ o:GetChildren() }) do
                if not ui.owned[ch] and not ch.quiLightPanel then
                    if ch:GetObjectType() == "CheckButton" then
                        ui:CheckBox(ch, 16)
                    elseif ch.checkButton then
                        ui:CheckBox(ch.checkButton, 16)
                        ui:Place(ch.checkButton, 16, 16, "RIGHT", ch, "LEFT", -3, 0)
                    end
                end
            end
        end
    end
    local cIn = _G.LookingForGuildCommentInputFrame
    local cFrame = _G.LookingForGuildCommentFrame
    if cIn then
        if cFrame then ui:Place(cIn, cardW - 16, 58, "BOTTOMLEFT", cFrame, "BOTTOMLEFT", 8, 8) end
        ui:Decor(cIn); ui:Backdrop(cIn); ui:Panel(cIn, .12)
    end
    if _G.LookingForGuildBrowseButton then ui:Place(_G.LookingForGuildBrowseButton, 136, 24, "BOTTOMRIGHT", f, "BOTTOMRIGHT", -14, 12) end
    if _G.LookingForGuildRequestButton then ui:Place(_G.LookingForGuildRequestButton, 136, 24, "BOTTOMRIGHT", f, "BOTTOMRIGHT", -14, 12) end
    styleButtons({ "LookingForGuildBrowseButton", "LookingForGuildRequestButton" })
    styleScrolls({ "LookingForGuildBrowseFrameContainer", "LookingForGuildAppsFrameContainer" })
    local active = f.selectedTab or (PanelTemplates_GetSelectedTab and PanelTemplates_GetSelectedTab(f)) or 1
    styleBottomTabs(f, "LookingForGuildFrameTab", 3, active)
end

local function skinGuild()
    local f = _G.GuildFrame
    if not f then return end
    watch(f)
    styleHeader(f, _G.GuildFrameTitleText, _G.GuildFrameCloseButton, 38)
    for _, k in ipairs({ "GuildFrameInset", "GuildFrameTabardBackground", "GuildFrameTabardEmblem", "GuildFrameTabardBorder", "GuildLevelFrame" }) do
        local o = _G[k]
        if o then
            if o.GetRegions then ui:StripChrome(o) else ui:Alpha(o, 0) end
        end
    end
    if _G.GuildFrameInset then ui:Panel(_G.GuildFrameInset, .12) end
    styleButtons({ "GuildAddMemberButton", "GuildViewLogButton", "GuildControlButton", "GuildRosterShowOfflineButton" })
    styleScrolls({ "GuildRosterContainer", "GuildNewsContainer", "GuildRewardsContainer", "GuildPerksContainer" })
    local active = f.selectedTab or (PanelTemplates_GetSelectedTab and PanelTemplates_GetSelectedTab(f)) or 1
    styleBottomTabs(f, "GuildFrameTab", 5, active)
end

local function skinPVE()
    local f = _G.PVEFrame or _G.LFDParentFrame
    if not f then return end
    watch(f)
    styleHeader(f, _G.PVEFrameTitleText or _G.LFDParentFrameTitleText, _G.PVEFrameCloseButton or _G.LFDParentFrameCloseButton, 38)
    for _, k in ipairs({ "PVEFrameLeftInset", "GroupFinderFrame", "LFDParentFrameInset", "LFDQueueFrame", "LFDQueueFrameBackground", "RaidFinderFrame", "ScenarioFinderFrame" }) do
        local o = _G[k]
        if o then
            if o.GetRegions then ui:StripChrome(o) else ui:Alpha(o, 0) end
        end
    end
    if _G.PVEFrameLeftInset then ui:Panel(_G.PVEFrameLeftInset, .12) end
    if _G.GroupFinderFrame then
        for i = 1, 3 do
            local b = _G["GroupFinderFrameGroupButton" .. i]
            if b then
                ui:Decor(b, b.icon)
                ui:Panel(b, .18)
                if b.icon then ui:Coords(b.icon, .07, .93, .07, .93); ui:Alpha(b.icon, 1) end
            end
        end
    end
    if _G.LFDQueueFrameTypeDropDown then ui:DropDown(_G.LFDQueueFrameTypeDropDown) end
    styleButtons({ "LFDQueueFrameFindGroupButton", "RaidFinderQueueFrameFindGroupButton", "ScenarioQueueFrameFindGroupButton" })
    local active = f.selectedTab or (PanelTemplates_GetSelectedTab and PanelTemplates_GetSelectedTab(f)) or 1
    if _G.PVEFrameTab1 then styleBottomTabs(f, "PVEFrameTab", 3, active) end
end

local function skinMail()
    local f = _G.MailFrame
    if f then
        watch(f)
        styleHeader(f, _G.InboxTitleText or _G.SendMailTitleText, _G.MailFrameCloseButton or _G.InboxCloseButton, 38)
        if _G.MailFrameInset then ui:StripChrome(_G.MailFrameInset); ui:Panel(_G.MailFrameInset, .12) end
        styleButtons({ "SendMailMailButton", "SendMailCancelButton", "OpenAllMail" })
        styleEditBoxes({ "SendMailNameEditBox", "SendMailSubjectEditBox", "SendMailMoneyGold", "SendMailMoneySilver", "SendMailMoneyCopper" })
        local active = f.selectedTab or (PanelTemplates_GetSelectedTab and PanelTemplates_GetSelectedTab(f)) or 1
        styleBottomTabs(f, "MailFrameTab", 2, active)
    end
    local om = _G.OpenMailFrame
    if om then
        watch(om)
        styleHeader(om, _G.OpenMailTitleText, _G.OpenMailFrameCloseButton or _G.OpenMailCloseButton, 38)
        styleButtons({ "OpenMailReplyButton", "OpenMailDeleteButton", "OpenMailCancelButton", "OpenMailReportSpamButton" })
        styleScrolls({ "OpenMailScrollFrame" })
    end
end

local function skinMenusAndPopups()
    local th = QUI.Style.Theme()
    local c = QUI.db.general.accent

    -- ESC Game Menu: clean header + properly spaced button groups below the header divider
    local gm = _G.GameMenuFrame
    if gm then
        watch(gm)
        ui:StripChrome(gm)
        if _G.GameMenuFrameHeader then ui:Alpha(_G.GameMenuFrameHeader, 0) end
        local titleFs
        for _, reg in ipairs({ gm:GetRegions() }) do
            if reg:GetObjectType() == "FontString" and not ui.owned[reg] then
                titleFs = reg; break
            end
        end
        local groups = {
            { "GameMenuButtonHelp", "GameMenuButtonStore", "GameMenuButtonWhatsNew" },
            { "GameMenuButtonOptions", "GameMenuButtonUIOptions", "GameMenuButtonKeybindings", "GameMenuButtonMacros", "GameMenuButtonAddons", "GameMenuButtonRatings" },
            { "GameMenuButtonLogout", "GameMenuButtonQuit" },
            { "GameMenuButtonContinue" },
        }
        local btnW, btnH = 160, 24
        local y = -46
        local shownGroups = 0
        for _, grp in ipairs(groups) do
            local any = false
            for _, bname in ipairs(grp) do
                local b = _G[bname]
                if b and b:IsShown() then
                    if not any and shownGroups > 0 then y = y - 10 end
                    any = true
                    ui:Place(b, btnW, btnH, "TOP", gm, "TOP", 0, y)
                    ui:Button(b)
                    y = y - (btnH + 5)
                end
            end
            if any then shownGroups = shownGroups + 1 end
        end
        local totalH = math.max(160, math.abs(y) + 12)
        ui:Size(gm, 196, totalH)
        local p = ui:Panel(gm)
        if p then
            QUI.Style.FinishPanel(p, { enabled = QUI.db.character.embellish, intensity = .55, headerHeight = 34, glint = true, glintY = 34 })
        end
        ui:Dress(gm, 0)
        if titleFs then
            ui:Font(titleFs, QUI.db.character.fontSize + 2)
            ui:Color(titleFs, th.text[1], th.text[2], th.text[3], 1)
            ui:Place(titleFs, 176, 18, "TOP", gm, "TOP", 0, -9)
            titleFs:SetJustifyH("CENTER")
        end
    end

    -- StaticPopups (confirmations, resurrection timer, release spirit, logout, delete item, etc.)
    for i = 1, 4 do
        local sp = _G["StaticPopup" .. i]
        if sp then
            S.SkinStaticPopup(i, sp, true)
        end
    end

    -- GhostFrame (Return to Graveyard button)
    local ghost = _G.GhostFrame
    if ghost then
        watch(ghost)
        ui:StripChrome(ghost)
        ui:Panel(ghost, .86)
        local contents = _G.GhostFrameContentsFrame
        if contents then ui:Decor(contents, _G.GhostFrameContentsFrameIcon) end
        local gIcon = _G.GhostFrameContentsFrameIcon
        if gIcon then ui:Coords(gIcon, .07, .93, .07, .93); ui:Alpha(gIcon, 1) end
        local gText = _G.GhostFrameContentsFrameText
        if gText then ui:Font(gText, QUI.db.character.fontSize); ui:Color(gText, th.text[1], th.text[2], th.text[3], 1) end
    end

    -- ReadyCheckFrame
    local rc = _G.ReadyCheckFrame
    if rc then
        watch(rc)
        ui:StripChrome(rc)
        if _G.ReadyCheckPortrait then ui:Alpha(_G.ReadyCheckPortrait, 0) end
        local p = ui:Panel(rc)
        if p then QUI.Style.FinishPanel(p, { enabled = QUI.db.character.embellish, hero = true, intensity = .45, glint = false }) end
        ui:Dress(rc, 0)
        if _G.ReadyCheckFrameText then
            ui:Font(_G.ReadyCheckFrameText, QUI.db.character.fontSize + 1)
            ui:Color(_G.ReadyCheckFrameText, th.text[1], th.text[2], th.text[3], 1)
            ui:Place(_G.ReadyCheckFrameText, math.max(200, (rc:GetWidth() or 300) - 36), 44, "TOP", rc, "TOP", 0, -18)
            _G.ReadyCheckFrameText:SetJustifyH("CENTER")
        end
        if _G.ReadyCheckFrameYesButton then ui:Place(_G.ReadyCheckFrameYesButton, 116, 24, "BOTTOMRIGHT", rc, "BOTTOM", -6, 14); ui:Button(_G.ReadyCheckFrameYesButton) end
        if _G.ReadyCheckFrameNoButton then ui:Place(_G.ReadyCheckFrameNoButton, 116, 24, "BOTTOMLEFT", rc, "BOTTOM", 6, 14); ui:Button(_G.ReadyCheckFrameNoButton) end
    end

    -- Queue & Role Ready Popups (PvP BG/Arena invite, Dungeon Ready, Role Check)
    for _, popName in ipairs({ "PVPReadyDialog", "LFGDungeonReadyDialog", "LFGDungeonReadyStatus", "LFDRoleCheckPopup", "RolePollPopup" }) do
        local pf = _G[popName]
        if pf then
            watch(pf)
            ui:StripChrome(pf)
            local p = ui:Panel(pf)
            if p then QUI.Style.FinishPanel(p, { enabled = QUI.db.character.embellish, intensity = .50, headerHeight = 32, glint = true, glintY = 32 }) end
            ui:Dress(pf, 0)
            for _, bkey in ipairs({ "enterButton", "leaveButton", "acceptButton", "declineButton" }) do
                if type(pf[bkey]) == "table" then ui:Button(pf[bkey]) end
            end
            for _, suf in ipairs({ "EnterDungeonButton", "LeaveQueueButton", "AcceptButton", "DeclineButton" }) do
                local b = _G[popName .. suf]
                if b then ui:Button(b) end
            end
            local cb = pf.closeButton or _G[popName .. "CloseButton"]
            if type(cb) == "table" then
                ui:Place(cb, 18, 18, "TOPRIGHT", pf, "TOPRIGHT", -8, -8)
                ui:Button(cb, "ui-close.tga")
            end
        end
    end

    -- Mirror Timers (Breath / Fatigue / Feign Death)
    for i = 1, 3 do
        local mt = _G["MirrorTimer" .. i]
        if mt then
            watch(mt)
            local bar = _G["MirrorTimer" .. i .. "StatusBar"]
            ui:Decor(mt)
            ui:Alpha(_G["MirrorTimer" .. i .. "Border"], 0)
            ui:Panel(mt, .26)
            if bar then
                local tex = bar:GetStatusBarTexture()
                if tex then ui:Texture(tex, QUI.media .. "bar-center.tga") end
                ui:Place(bar, math.max(160, mt:GetWidth() - 4), math.max(12, mt:GetHeight() - 4), "CENTER", mt, "CENTER", 0, 0)
            end
            local mtxt = _G["MirrorTimer" .. i .. "Text"]
            if mtxt then
                ui:Font(mtxt, QUI.db.character.fontSize)
                ui:Color(mtxt, th.text[1], th.text[2], th.text[3], 1)
                ui:Place(mtxt, math.max(140, mt:GetWidth() - 12), 16, "CENTER", mt, "CENTER", 0, 0)
            end
        end
    end
end

-- Lightweight per-popup skinner: avoids full-UI refresh storms when StaticPopup_Resize ticks every frame
-- (e.g., BG Spirit Healer resurrection countdown while dead/ghost).
function S.SkinStaticPopup(i, sp, forceFull)
    if not sp or not cfg().enabled then return end
    local name = sp:GetName()
    if not i and name then i = tonumber(name:match("^StaticPopup(%d+)$")) end
    if not i then return end

    local btnMask = 0
    local visibleBtns = {}
    local suffixes = { "Button1", "Button2", "Button3", "ExtraButton" }
    for bit, suf in ipairs(suffixes) do
        local b = _G["StaticPopup" .. i .. suf]
        if b and b:IsShown() then
            btnMask = btnMask + (2 ^ (bit - 1))
            visibleBtns[#visibleBtns + 1] = b
        end
    end
    local spW = math.floor((sp:GetWidth() or 320) + .5)
    local spH = math.floor((sp:GetHeight() or 120) + .5)
    local sig = spW .. ":" .. spH .. ":" .. btnMask
    if not forceFull and sp.quiPopupSkinned and sp.quiPopupSig == sig then
        return
    end
    sp.quiPopupSig = sig

    local th = QUI.Style.Theme()
    if forceFull or not sp.quiPopupSkinned then
        sp.quiPopupSkinned = true
        ui:StripChrome(sp)
        local p = ui:Panel(sp)
        if p then
            QUI.Style.FinishPanel(p, { enabled = QUI.db.character.embellish, hero = true, intensity = .45, glint = false })
        end
        ui:Dress(sp, 0)
        for _, suf in ipairs(suffixes) do
            local b = _G["StaticPopup" .. i .. suf]
            if b then ui:Button(b) end
        end
        local eb = _G["StaticPopup" .. i .. "EditBox"]
        if eb then
            ui:Decor(eb); ui:Backdrop(eb); ui:Panel(eb, .12)
            ui:Font(eb, QUI.db.character.fontSize)
        end
        local itemF = _G["StaticPopup" .. i .. "ItemFrame"]
        if itemF then
            ui:Decor(itemF, _G["StaticPopup" .. i .. "ItemFrameIconTexture"])
            local ic = _G["StaticPopup" .. i .. "ItemFrameIconTexture"]
            if ic then ui:Coords(ic, .07, .93, .07, .93); ui:Alpha(ic, 1) end
        end
        local closeB = _G["StaticPopup" .. i .. "CloseButton"]
        if closeB then
            ui:Place(closeB, 18, 18, "TOPRIGHT", sp, "TOPRIGHT", -8, -8)
            ui:Button(closeB, "ui-close.tga")
        end
    end

    local txt = _G["StaticPopup" .. i .. "Text"]
    if txt then
        ui:Font(txt, QUI.db.character.fontSize + 1)
        ui:Color(txt, th.text[1], th.text[2], th.text[3], 1)
        local maxW = math.max(240, spW - 44)
        ui:Width(txt, maxW)
    end
    if #visibleBtns > 0 then
        local w = math.max(300, spW)
        local gap = 8
        local availW = w - 28 - gap * (#visibleBtns - 1)
        local bW = math.min(148, math.max(90, math.floor(availW / #visibleBtns)))
        local rowW = bW * #visibleBtns + gap * (#visibleBtns - 1)
        local startX = -rowW / 2 + bW / 2
        for idx, b in ipairs(visibleBtns) do
            ui:Place(b, bW, 24, "BOTTOM", sp, "BOTTOM", startX + (idx - 1) * (bW + gap), 14)
        end
    end
end

function S.Refresh()
    if InCombatLockdown() then
        QUI.AfterCombat("social-refresh", S.Refresh)
        return
    end
    if not cfg().enabled then
        for i = 1, 4 do
            local sp = _G["StaticPopup" .. i]
            if sp then sp.quiPopupSkinned = nil; sp.quiPopupSig = nil end
        end
        ui:Reset()
        return
    end
    skinFriends()
    skinLookingForGuild()
    skinGuild()
    skinPVE()
    skinMail()
    skinMenusAndPopups()
end

function S.Request()
    if S.queued then return end
    S.queued = true
    S.runner:SetScript("OnUpdate", function(self)
        self:SetScript("OnUpdate", nil)
        S.queued = false
        QUI.Call(S.Refresh)
    end)
end

function S.Hook()
    for _, name in ipairs({
        "FriendsFrame_Update", "FriendsFrame_ShowSubFrame", "WhoList_Update",
        "LookingForGuildFrame_Update", "GuildFrame_Update", "PVEFrame_ShowFrame",
        "MailFrameTab_OnClick",
        "ShowReadyCheck", "PVPReadyDialog_Display", "LFGDungeonReadyPopup_Update",
        "MirrorTimer_Show",
    }) do
        if type(_G[name]) == "function" and not S.hooks[name] then
            S.hooks[name] = true
            hooksecurefunc(name, S.Request)
        end
    end
    if type(_G.StaticPopup_Show) == "function" and not S.hooks.StaticPopup_Show then
        S.hooks.StaticPopup_Show = true
        hooksecurefunc("StaticPopup_Show", function()
            if not cfg().enabled or InCombatLockdown() then return end
            for i = 1, 4 do
                local sp = _G["StaticPopup" .. i]
                if sp and sp:IsShown() then QUI.Call(S.SkinStaticPopup, i, sp, false) end
            end
        end)
    end
    if type(_G.StaticPopup_Resize) == "function" and not S.hooks.StaticPopup_Resize then
        S.hooks.StaticPopup_Resize = true
        hooksecurefunc("StaticPopup_Resize", function(dialog)
            if not cfg().enabled or not dialog or InCombatLockdown() then return end
            QUI.Call(S.SkinStaticPopup, nil, dialog, false)
        end)
    end
end

function S.Build()
    S.Hook()
    QUI.On("ADDON_LOADED", function(_, name)
        if name == "Blizzard_LookingForGuildUI" or name == "Blizzard_GuildUI" then S.Request() end
    end)
    S.Request()
end

QUI.RegisterModule("Social", S)
