local _, DUI = ...
local SB = { hooks = {}, watched = {}, runner = CreateFrame("Frame") }
DUI.SpellBook = SB

local function cfg()
    local c = DUI.db.character
    return { enabled = c.enabled, border = c.border, fontSize = c.fontSize, opacity = c.opacity }
end

local ui = DUI.NativeSkin.New(cfg, function() SB.Request() end)
SB.ui = ui

local function watch(frame)
    if not frame or SB.watched[frame] then return end
    SB.watched[frame] = true
    frame:HookScript("OnShow", function() SB.Request() end)
end

local function skinSpellButton(i)
    local b = _G["SpellButton" .. i]
    if not b then return end
    local icon = _G["SpellButton" .. i .. "IconTexture"]
    ui:Decor(b, icon)
    ui:Backdrop(b)
    ui:Panel(b, .18)
    if icon then
        ui:Coords(icon, .07, .93, .07, .93)
        ui:Alpha(icon, 1)
    end
    -- Restore functional Blizzard overlays that Decor() would otherwise hide.
    for _, key in ipairs({ "FlyoutArrow", "AutoCastable", "UnlearnedFrame", "TrainFrame" }) do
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

    local th = DUI.Style.Theme()
    local nameText = _G["SpellButton" .. i .. "SpellName"]
    if nameText then
        ui:Font(nameText, DUI.db.character.fontSize)
        ui:Color(nameText, th.text[1], th.text[2], th.text[3], 1)
    end
    local subText = _G["SpellButton" .. i .. "SubSpellName"]
    if subText then
        ui:Font(subText, math.max(9, DUI.db.character.fontSize - 1))
        ui:Color(subText, th.muted[1], th.muted[2], th.muted[3], 1)
    end
    local reqText = _G["SpellButton" .. i .. "RequiredLevelString"]
    if reqText then
        ui:Font(reqText, math.max(9, DUI.db.character.fontSize - 1))
        ui:Color(reqText, th.muted[1], th.muted[2], th.muted[3], 1)
    end
end

local function skinProfessions()
    local prof = _G.SpellBookProfessionFrame
    if not prof then return end
    ui:StripChrome(prof)
    local th = DUI.Style.Theme()
    for _, name in ipairs({ "PrimaryProfession1", "PrimaryProfession2", "SecondaryProfession1", "SecondaryProfession2", "SecondaryProfession3", "SecondaryProfession4" }) do
        local f = _G[name]
        if f then
            ui:Decor(f, f.icon)
            if f.icon then ui:Alpha(f.icon, 1) end
            ui:Panel(f, .14)
            if f.statusBar then
                local tex = f.statusBar:GetStatusBarTexture()
                ui:Decor(f.statusBar, tex)
                if tex then ui:Texture(tex, DUI.media .. "bar-center.tga") end
            end
            for _, tkey in ipairs({ "professionName", "rank", "missingHeader", "missingText" }) do
                if f[tkey] then ui:Font(f[tkey], DUI.db.character.fontSize); ui:Color(f[tkey], th.text[1], th.text[2], th.text[3], 1) end
            end
            for _, bkey in ipairs({ "button1", "button2" }) do
                local btn = f[bkey]
                if btn then
                    local icon = btn.iconTexture or (btn:GetName() and _G[btn:GetName() .. "IconTexture"])
                    ui:Decor(btn, icon)
                    ui:Panel(btn, .18)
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
        DUI.AfterCombat("spellbook-refresh", SB.Refresh)
        return
    end
    if not cfg().enabled then
        ui:Reset()
        return
    end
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
        DUI.Style.FinishPanel(p, { enabled = DUI.db.character.embellish, intensity = .55, badge = "ui-section-character.tga", headerHeight = 44, glint = false })
    end
    ui:Dress(root, 0)

    local th = DUI.Style.Theme()
    local title = _G.SpellBookFrameTitleText or _G.SpellBookTitleText
    if title then
        ui:Font(title, DUI.db.character.fontSize + 2)
        ui:Color(title, th.text[1], th.text[2], th.text[3], 1)
    end
    if _G.SpellBookPageText then
        ui:Font(_G.SpellBookPageText, DUI.db.character.fontSize, true)
        ui:Color(_G.SpellBookPageText, th.muted[1], th.muted[2], th.muted[3], 1)
    end
    local closeBtn = _G.SpellBookFrameCloseButton or _G.SpellBookCloseButton
    if closeBtn then
        ui:Place(closeBtn, 22, 22, "TOPRIGHT", root, "TOPRIGHT", -8, -8)
        ui:Button(closeBtn, "ui-close.tga")
    end
    if _G.SpellBookPrevPageButton then ui:Button(_G.SpellBookPrevPageButton, "ui-chevron.tga", math.pi / 2) end
    if _G.SpellBookNextPageButton then ui:Button(_G.SpellBookNextPageButton, "ui-chevron.tga", -math.pi / 2) end

    for i = 1, 12 do skinSpellButton(i) end

    -- Side school tabs
    for i = 1, 8 do
        local tab = _G["SpellBookSkillLineTab" .. i]
        if tab then
            local nt = tab:GetNormalTexture()
            ui:Decor(tab, nt)
            ui:Panel(tab, .20)
            if nt then ui:Coords(nt, .07, .93, .07, .93); ui:Alpha(nt, 1) end
            for _, suf in ipairs({ "TabardEmblem", "TabardIconFrame" }) do
                local o = tab[suf] or _G["SpellBookSkillLineTab" .. i .. suf]
                if o then ui:Alpha(o, 1) end
            end
            local checked = tab.GetCheckedTexture and tab:GetCheckedTexture()
            if checked then
                local c = DUI.db.general.accent
                ui:Texture(checked, DUI.media .. "action-checked.tga")
                ui:Coords(checked, 0, 1, 0, 1)
                ui:Vertex(checked, c[1], c[2], c[3], .85)
                ui:Alpha(checked, 1)
            end
            local hl = tab.GetHighlightTexture and tab:GetHighlightTexture()
            if hl then ui:Highlight(hl) end
        end
    end

    -- Bottom tabs (Spellbook / Professions / Pet / Core Abilities / etc.) with clean spacing
    local activeTab = root.bookType
    local tabX = 12
    for i = 1, 5 do
        local tab = _G["SpellBookFrameTabButton" .. i]
        if tab and tab:IsShown() then
            local fs = tab.GetFontString and tab:GetFontString()
            local w = math.max(76, (fs and fs:GetStringWidth() or 64) + 22)
            ui:Place(tab, w, 24, "TOPLEFT", root, "BOTTOMLEFT", tabX, -2)
            ui:Button(tab)
            local isAct = (tab.bookType and tab.bookType == activeTab) or (tab.IsEnabled and not tab:IsEnabled())
            ui:SetButtonActive(tab, isAct)
            tabX = tabX + w + 4
        end
    end
    if _G.SpellBookFrameTutorialButton then ui:Alpha(_G.SpellBookFrameTutorialButton, 0) end

    skinProfessions()

    if not DUI.Movers.entries["spellbook"] then
        DUI.Movers.Register("spellbook", root, cfg, {
            label = "Книга заклинаний", position = true, restore = true,
            active = function() return cfg().enabled and root:IsShown() end,
        })
    end
    DUI.Movers.Position("spellbook", root)
end

function SB.Hook()
    for _, name in ipairs({
        "SpellBookFrame_Update", "SpellBookFrame_UpdateSpells",
        "SpellBookFrame_UpdateSkillLineTabs", "SpellBookFrame_UpdatePages",
        "SpellButton_UpdateButton", "SpellBook_UpdateProfTab",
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
        DUI.Call(SB.Refresh)
    end)
end

function SB.Build()
    SB.Hook()
end

DUI.RegisterModule("SpellBook", SB)
