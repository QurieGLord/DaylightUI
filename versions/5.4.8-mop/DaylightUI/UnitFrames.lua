local _, DUI = ...
local UF = { frames = {}, roots = {}, samples = {}, preview = false, originals = {} }
DUI.UnitFrames = UF
local Style = DUI.Style
local keys = {"player", "target", "targettarget", "pet", "focus", "party", "raid"}
local classes = {"WARRIOR", "PALADIN", "HUNTER", "ROGUE", "PRIEST", "DEATHKNIGHT", "SHAMAN", "MAGE", "WARLOCK", "MONK", "DRUID"}

local function menu(frame)
    local unit = frame.unit
    local which = "TARGET"
    if unit == "player" then which = "SELF"
    elseif unit == "focus" then which = "FOCUS"
    elseif unit == "pet" then which = "PET"
    elseif unit:match("^party%d$") then which = "PARTY"
    elseif unit:match("^raid%d+$") then which = "RAID_PLAYER"
    elseif UnitIsPlayer(unit) then which = "PLAYER" end
    UF.dropdown.unit, UF.dropdown.which = unit, which
    ToggleDropDownMenu(1, nil, UF.dropdown, frame:GetName(), 0, 0)
end

local function healthText(frame, value, maximum, status)
    if status then return status end
    local format = DUI.db.units[frame.key].format
    local percent = math.floor(value / math.max(maximum, 1) * 100 + 0.5)
    if format == "percent" then return percent .. "%" end
    if format == "both" then return Style.Number(value) .. " | " .. percent .. "%" end
    return Style.Number(value)
end

local function portrait(frame, class)
    local identity = class or (UnitGUID(frame.unit) or frame.unit)
    if frame.portraitIdentity == identity then return end
    frame.portraitIdentity = identity
    if class then
        frame.portrait:SetTexture(DUI.media .. "class\\" .. class:lower() .. "-round.tga")
    else
        SetPortraitTexture(frame.portrait, frame.unit)
    end
    frame.portrait:SetTexCoord(0, 1, 0, 1)
    local lo, hi = Style.Gradient(frame.unit, class)
    frame.ring:SetGradientAlpha("HORIZONTAL", lo[1], lo[2], lo[3], 1, hi[1], hi[2], hi[3], 1)
end

local function writeName(frame, name)
    if frame.lastName == name then return end
    frame.lastName = name
    frame.name:SetText(name)
    if frame.nameTab:IsShown() and frame.tabMaxWidth then
        local width = math.min(frame.tabMaxWidth, math.max(56, frame.name:GetStringWidth() + 20))
        frame.nameTab:SetWidth(width)
        frame.name:SetWidth(math.max(20, width - 12))
        Style.UnitShell(frame.nameTab, width, 18, frame.tabSide, 2)
    end
end

function UF.Update(frame)
    local unit = frame.unit
    if not frame:IsVisible() or not UnitExists(unit) then return end
    local h, max = UnitHealth(unit), UnitHealthMax(unit)
    local connected = UnitIsConnected(unit)
    local dead = UnitIsDeadOrGhost(unit)
    local guid = UnitGUID(unit)
    if frame.unitGUID ~= guid then
        frame.unitGUID = guid
        frame.health:SnapNext()
        frame.power:SnapNext()
    end
    frame.health:SetMinMaxValues(0, math.max(max, 1))
    frame.health:SetValue(connected and h or 0, not connected or dead)
    frame.health:SetColors(Style.Gradient(unit))
    writeName(frame, UnitName(unit) or "")
    frame.value:SetText(healthText(frame, h, max, not connected and "Не в сети" or dead and "Мёртв" or nil))
    local power, maxPower = UnitPower(unit), UnitPowerMax(unit)
    frame.power:SetMinMaxValues(0, math.max(maxPower, 1))
    frame.power:SetValue(power)
    local color = PowerBarColor[UnitPowerType(unit)] or PowerBarColor.MANA
    frame.power:SetStatusBarColor(Style.Soften(color.r, color.g, color.b))
    local _, class = UnitClass(unit)
    portrait(frame, UnitIsPlayer(unit) and class or nil)
    local icon = GetRaidTargetIndex(unit)
    if icon then
        SetRaidTargetIconTexture(frame.marker, icon)
        frame.marker:Show()
    else frame.marker:Hide() end
    if frame.leader then
        local isLeader = (UnitIsGroupLeader and UnitIsGroupLeader(unit)) or (UnitIsPartyLeader and UnitIsPartyLeader(unit))
        if isLeader then frame.leader:Show() else frame.leader:Hide() end
    end
    if frame.stateIcon then
        if unit == "player" and UnitAffectingCombat and UnitAffectingCombat("player") then
            frame.stateIcon:SetTexCoord(0.5, 1.0, 0.0, 0.49)
            frame.stateIcon:Show()
        elseif unit == "player" and IsResting and IsResting() then
            frame.stateIcon:SetTexCoord(0.0, 0.5, 0.0, 0.421875)
            frame.stateIcon:Show()
        else
            frame.stateIcon:Hide()
        end
    end
    local alpha = connected and 1 or 0.55
    if connected and (frame.key == "party" or frame.key == "raid") and UnitInRange then
        local inRange, checkedRange = UnitInRange(unit)
        if checkedRange ~= false and not inRange then alpha = 0.58 end
    end
    frame:SetAlpha(alpha)
end

local function create(key, unit, parent, sample)
    -- `sample and nil or name` still produces name in Lua. Samples must have
    -- neither a global name nor a secure template: otherwise the second player
    -- frame collides with the live button and stops construction of all roots.
    local name, template
    if not sample then
        name = "DaylightUI548Unit_" .. unit
        template = "SecureUnitButtonTemplate"
    end
    local frame = CreateFrame("Button", name, parent, template)
    frame.key, frame.unit, frame.sample = key, unit, sample
    frame.duiAngular=true
    Style.Shell(frame)
    if not sample then
        SecureUnitButton_OnLoad(frame, unit, menu)
        frame:RegisterForClicks("AnyUp")
        frame:SetScript("OnEnter", function(self)
            if self.hoverGlow then self.hoverGlow:Show() end
            GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
            GameTooltip:SetUnit(self.unit)
        end)
        frame:SetScript("OnLeave", function(self)
            if self.hoverGlow then self.hoverGlow:Hide() end
            GameTooltip:Hide()
        end)
        frame:SetScript("OnShow", UF.Update)
        ClickCastFrames = ClickCastFrames or {}
        ClickCastFrames[frame] = true
    else frame:EnableMouse(false) end
    frame.health = Style.AngledBar(frame)
    frame.power = Style.AngledBar(frame)
    -- A dedicated overlay keeps text above child status bars on the old renderer.
    frame.overlay = CreateFrame("Frame", nil, frame)
    frame.overlay:SetAllPoints(frame)
    frame.overlay:SetFrameLevel(frame:GetFrameLevel() + 12)
    frame.nameTab = CreateFrame("Frame", nil, frame.overlay)
    frame.nameTab:EnableMouse(false)
    frame.nameTab.duiNamePanel = true
    frame.nameTab:SetFrameLevel(frame:GetFrameLevel())
    frame.nameHost = CreateFrame("Frame", nil, frame.nameTab)
    frame.nameHost:SetFrameLevel(frame.overlay:GetFrameLevel() + 1)
    frame.nameHost:SetAllPoints(frame.nameTab)
    frame.name = Style.Text(frame.overlay)
    frame.name:SetPoint("BOTTOMLEFT", frame, "TOPLEFT", 3, 4)
    frame.name:SetPoint("BOTTOMRIGHT", frame, "TOPRIGHT", -3, 4)
    frame.name:SetHeight(18)
    frame.value = Style.Text(frame.overlay, nil, "RIGHT")
    frame.value:SetPoint("RIGHT", frame.health, "RIGHT", -6, 0)
    frame.value:SetPoint("LEFT", frame.health, "LEFT", 3, 0)
    frame.portraitFrame = CreateFrame("Frame", nil, frame.overlay)
    frame.portraitFrame:EnableMouse(false)
    frame.portraitFrame:SetFrameLevel(frame.overlay:GetFrameLevel() + 6)
    frame.portraitShadow = frame.portraitFrame:CreateTexture(nil, "BACKGROUND")
    frame.portraitShadow:SetTexture(DUI.media .. "crest-glow.tga")
    frame.portraitShadow:SetVertexColor(0, 0, 0, 0.8)
    frame.portraitDisc = frame.portraitFrame:CreateTexture(nil, "BORDER")
    frame.portraitDisc:SetTexture(DUI.media .. "crest-disc.tga")
    local dp=Style.Theme().deepBg;frame.portraitDisc:SetVertexColor(dp[1], dp[2], dp[3], 1)
    frame.portrait = frame.portraitFrame:CreateTexture(nil, "ARTWORK")
    frame.ring = frame.portraitFrame:CreateTexture(nil, "OVERLAY")
    frame.ring:SetTexture(DUI.media .. "portrait-ring-padded.tga")
    frame.marker = frame.overlay:CreateTexture(nil, "OVERLAY")
    frame.marker:SetTexture("Interface\\TargetingFrame\\UI-RaidTargetingIcons")
    frame.marker:SetSize(16, 16)
    frame.marker:SetPoint("CENTER", frame, "TOP", 0, 8)
    frame.marker:Hide()
    frame.hoverGlow = frame.overlay:CreateTexture(nil, "ARTWORK")
    frame.hoverGlow:SetTexture(Style.white)
    frame.hoverGlow:SetAllPoints(frame.health)
    frame.hoverGlow:SetVertexColor(1, 1, 1, 0.12)
    frame.hoverGlow:Hide()
    frame.leader = frame.overlay:CreateTexture(nil, "OVERLAY")
    frame.leader:SetTexture("Interface\\GroupFrame\\UI-Group-LeaderIcon")
    frame.leader:SetSize(13, 13)
    frame.leader:SetPoint("BOTTOMLEFT", frame, "TOPLEFT", 2, -2)
    frame.leader:Hide()
    if unit == "player" then
        frame.stateIcon = frame.portraitFrame:CreateTexture(nil, "OVERLAY")
        frame.stateIcon:SetTexture("Interface\\CharacterFrame\\UI-StateIcon")
        frame.stateIcon:SetSize(18, 18)
        frame.stateIcon:SetPoint("BOTTOMRIGHT", frame.portraitFrame, "BOTTOMRIGHT", 2, -2)
        frame.stateIcon:Hide()
    end
    if sample then table.insert(UF.samples, frame) else table.insert(UF.frames, frame) end
    return frame
end

local function layout(frame, index)
    local cfg = DUI.db.units[frame.key]
    frame:SetSize(cfg.width, cfg.height)
    frame:SetScale(DUI.db.general.scale)
    frame:ClearAllPoints()
    local x, y = 0, 0
    if frame.key == "party" then y = -(index - 1) * (cfg.height + 22 + cfg.gap)
    elseif frame.key == "raid" then
        local col, row = math.floor((index - 1) / 5), (index - 1) % 5
        x, y = col * (cfg.width + cfg.gap), -row * (cfg.height + 22 + cfg.gap)
    end
    frame:SetPoint("TOPLEFT", UF.roots[frame.key], "TOPLEFT", x, y)
    local side = (frame.key == "target" or frame.key == "targettarget") and "left" or "right"
    if frame.key == "raid" then side = nil end
    local selectedBorder = cfg.border and cfg.border > 0 and cfg.border or DUI.db.general.unitBorder
    local border = math.min(selectedBorder * 0.7, math.floor((cfg.height - cfg.power - 6) / 2))
    border = math.max(1, border)
    border = math.max(Style.Pixel(frame), Style.Snap(border, frame))
    local power = math.min(cfg.power, cfg.height - 2 * border - 4)
    local healthHeight = math.max(3, cfg.height - 2 * border - power)
    -- Each horizontal slice follows the body's full diagonal. A mana strip
    -- near the bottom must be inset farther than the health strip above it.
    local function slice(bar, top, height)
        local shift = side and 0.21 * top or 0
        shift = Style.Snap(shift, frame)
        local x = border + (side == "left" and shift or 0)
        bar:ClearAllPoints()
        bar:SetPoint("TOPLEFT", frame, "TOPLEFT", x, -top)
        bar:Layout(cfg.width - 2 * border - shift, height, side)
        bar.sliceX, bar.sliceTop = x, top
    end
    Style.UnitShell(frame, cfg.width, cfg.height, side, border)
    slice(frame.health, border, healthHeight)
    local powerHeight = math.max(1, power - 2)
    slice(frame.power, cfg.height - border - powerHeight, powerHeight)
    if power > 0 then frame.power:Show() else frame.power:Hide() end
    local d = Style.Snap(cfg.height * 1.33, frame)
    local outside = side == "left" and "RIGHT" or "LEFT"
    local direction = side == "left" and 1 or -1
    frame.portraitFrame:SetSize(d, d)
    frame.ring:ClearAllPoints()
    frame.ring:SetPoint("CENTER", frame.portraitFrame, "CENTER")
    frame.ring:SetSize(d * 176 / 154, d * 176 / 154)
    frame.portraitFrame:ClearAllPoints()
    frame.portraitFrame:SetPoint("CENTER", frame, outside, Style.Snap(direction * d * 0.175, frame), 0)
    for _, entry in ipairs({{frame.portraitShadow, 1.4}, {frame.portraitDisc, 0.8}, {frame.portrait, 0.79}}) do
        entry[1]:ClearAllPoints()
        entry[1]:SetPoint("CENTER", frame.portraitFrame, "CENTER")
        entry[1]:SetSize(d * entry[2], d * entry[2])
    end
    if cfg.portrait then frame.portraitFrame:Show() else frame.portraitFrame:Hide() end
    local reach = cfg.portrait and d * 0.675 or 0
    frame:SetHitRectInsets(outside == "LEFT" and -reach or 0,
        outside == "RIGHT" and -reach or 0, -18, -math.max(0, (d - cfg.height) / 2))
    -- A mirror pair: the portrait and name tab sit at each frame's outer end;
    -- the large health number sits at the slanted inner end.
    local compact = cfg.height < 30 or frame.key == "raid"
    local fontScale = DUI.db.general.fontSize / 11
    Style.SetTextSize(frame.name, (compact and 10 or 12) * fontScale)
    Style.SetTextSize(frame.value, (compact and 10 or frame.key == "focus" and 13 or 20) * fontScale, "number")
    frame.value:ClearAllPoints()
    local inner = side == "left" and "LEFT" or "RIGHT"
    frame.value:SetPoint(inner, frame.health, inner, (side == "left" and 1 or -1) * (healthHeight * 0.21 + 6), -1)
    frame.value:SetJustifyH(inner)
    frame.name:ClearAllPoints()
    if compact then
        frame.name:SetParent(frame.overlay)
        frame.nameTab:Hide()
        frame.name:SetPoint("BOTTOMLEFT", frame, "TOPLEFT", 3, 3)
        frame.name:SetWidth(cfg.width - 6)
    else
        frame.name:SetParent(frame.nameHost)
        local overlap = cfg.portrait and d * 0.325 or 0
        local tabWidth = math.min(cfg.width - overlap - 14, math.max(56, frame.name:GetStringWidth() + 20))
        frame.tabMaxWidth, frame.tabSide = cfg.width - overlap - 14, side
        frame.nameTab:SetSize(tabWidth, 18)
        frame.nameTab:ClearAllPoints()
        frame.nameTab:SetPoint("BOTTOM" .. outside, frame, "TOP" .. outside,
            -direction * (overlap + 6), -Style.Pixel(frame) * 2)
        Style.UnitShell(frame.nameTab, tabWidth, 18, side, 2)
        frame.nameTab:Show()
        frame.name:SetPoint("CENTER", frame.nameTab, "CENTER", 0, 1)
        frame.name:SetWidth(math.max(20, tabWidth - 12))
        frame.name:SetJustifyH("CENTER")
    end
    frame.name:SetHeight(18)
    frame.lastName = nil
    frame.portraitIdentity = nil
end

local function sampleData(frame, index)
    local class = classes[(index - 1) % #classes + 1]
    local color = RAID_CLASS_COLORS[class] or RAID_CLASS_COLORS.WARRIOR
    frame.health:SetMinMaxValues(0, 20000)
    frame.health:SetValue(12000 + (index % 4) * 1500)
    frame.health:SetColors(Style.Gradient(frame.unit, class))
    frame.power:SetMinMaxValues(0, 100)
    frame.power:SetValue(65)
    frame.power:SetStatusBarColor(0.25, 0.45, 0.8)
    writeName(frame, "Образец • " .. frame.unit)
    frame.value:SetText(healthText(frame, 12000 + (index % 4) * 1500, 20000))
    portrait(frame, class)
end

function UF.SetPreview(enabled)
    if enabled and InCombatLockdown() then DUI.Print("Образцы доступны вне боя."); return end
    UF.preview = enabled
    -- Samples are unprotected and never target or cast. Combat hides them immediately.
    for index, frame in ipairs(UF.samples) do
        if enabled and DUI.db.units[frame.key].enabled then sampleData(frame, index); frame:Show()
        else frame:Hide() end
    end
end

local function park(frame, wanted)
    if not frame then return end
    if wanted and not UF.originals[frame] then
        UF.originals[frame] = frame:GetParent()
        frame:SetParent(UF.hidden)
    elseif not wanted and UF.originals[frame] then
        frame:SetParent(UF.originals[frame])
        UF.originals[frame] = nil
    end
end

local runeColors = {
    [1] = {0.88, 0.24, 0.28}, -- Blood
    [2] = {0.32, 0.82, 0.36}, -- Unholy
    [3] = {0.26, 0.72, 0.96}, -- Frost
    [4] = {0.74, 0.44, 0.94}, -- Death
}

local function detectClassPower()
    local _, class = UnitClass("player")
    if class == "MONK" then
        local maxChi = UnitPowerMax("player", SPELL_POWER_CHI or 12) or 0
        if maxChi > 0 then
            return "segments", maxChi, UnitPower("player", SPELL_POWER_CHI or 12) or 0, {0.00, 0.94, 0.60}, 1
        end
    elseif class == "PALADIN" then
        local maxHP = UnitPowerMax("player", SPELL_POWER_HOLY_POWER or 9) or 0
        if maxHP > 0 then
            return "segments", maxHP, UnitPower("player", SPELL_POWER_HOLY_POWER or 9) or 0, {0.96, 0.84, 0.30}, 1
        end
    elseif class == "PRIEST" then
        local maxOrbs = UnitPowerMax("player", SPELL_POWER_SHADOW_ORBS or 13) or 0
        if maxOrbs > 0 then
            return "segments", maxOrbs, UnitPower("player", SPELL_POWER_SHADOW_ORBS or 13) or 0, {0.66, 0.36, 0.96}, 1
        end
    elseif class == "WARLOCK" then
        local spec = GetSpecialization and GetSpecialization()
        if spec == 3 then -- Destruction: Burning Embers (partial 0..10 per ember)
            local maxE = UnitPowerMax("player", SPELL_POWER_BURNING_EMBERS or 14, true) or 0
            local curE = UnitPower("player", SPELL_POWER_BURNING_EMBERS or 14, true) or 0
            if maxE > 0 then return "segments", math.max(1, math.floor(maxE / 10)), curE, {0.96, 0.44, 0.14}, 10 end
        elseif spec == 2 then -- Demonology: Demonic Fury
            local maxF = UnitPowerMax("player", SPELL_POWER_DEMONIC_FURY or 15) or 0
            if maxF > 0 then return "bar", maxF, UnitPower("player", SPELL_POWER_DEMONIC_FURY or 15) or 0, {0.62, 0.32, 0.94}, 1 end
        else -- Affliction: Soul Shards
            local maxS = UnitPowerMax("player", SPELL_POWER_SOUL_SHARDS or 7) or 0
            if maxS > 0 then return "segments", maxS, UnitPower("player", SPELL_POWER_SOUL_SHARDS or 7) or 0, {0.64, 0.35, 0.92}, 1 end
        end
    elseif class == "DEATHKNIGHT" then
        if GetRuneCooldown then return "runes", 6, 0, {0.3, 0.7, 0.95}, 1 end
    elseif class == "DRUID" then
        local spec = GetSpecialization and GetSpecialization()
        if spec == 1 and UnitPowerMax("player", SPELL_POWER_ECLIPSE or 8) > 0 then
            return "eclipse", 200, (UnitPower("player", SPELL_POWER_ECLIPSE or 8) or 0) + 100, {0.32, 0.64, 0.96}, 1
        end
        if GetComboPoints then
            local cp = GetComboPoints("player", "target") or 0
            if cp > 0 then return "segments", 5, cp, {0.96, 0.56, 0.22}, 1 end
        end
    elseif class == "ROGUE" then
        if GetComboPoints then
            return "segments", 5, GetComboPoints("player", "target") or 0, {0.96, 0.46, 0.22}, 1
        end
    end
    return nil
end

function UF.ClassPowerHeight()
    return (UF.classPower and UF.classPower:IsShown()) and 14 or 0
end

function UF.UpdateClassPower()
    local cp = UF.classPower
    if not cp or not DUI.db then return end
    if not DUI.db.units.player.enabled or not UF.playerFrame then cp:Hide(); return end
    local mode, maxVal, curVal, col, step = detectClassPower()
    if not mode then
        if cp:IsShown() then cp:Hide(); if DUI.CastBars then DUI.CastBars.Refresh() end end
        return
    end
    local wasShown = cp:IsShown()
    local cfg = DUI.db.units.player
    local scale = DUI.db.general.scale
    local w = cfg.width * scale
    local h = 10
    cp:SetSize(w, h)
    cp:ClearAllPoints()
    cp:SetPoint("TOPLEFT", UF.roots.player, "BOTTOMLEFT", 0, -4)
    cp:Show()
    Style.Paint(cp)
    local pad, gap = 2, 2
    local innerW = math.max(10, w - pad * 2)
    local innerH = math.max(4, h - pad * 2)
    local th = Style.Theme()
    if mode == "segments" or mode == "runes" then
        local count = math.max(1, math.min(6, maxVal))
        local segW = (innerW - gap * (count - 1)) / count
        local now = GetTime()
        for i = 1, 6 do
            local seg = cp.segments[i]
            if i <= count then
                seg:ClearAllPoints()
                seg:SetPoint("TOPLEFT", cp, "TOPLEFT", pad + (i - 1) * (segW + gap), -pad)
                seg:SetSize(segW, innerH)
                seg.bg:SetVertexColor(th.deepBg[1], th.deepBg[2], th.deepBg[3], 0.92)
                if mode == "runes" then
                    local start, duration, ready = GetRuneCooldown(i)
                    local rtype = GetRuneType and GetRuneType(i) or 1
                    local rc = runeColors[rtype] or col
                    seg:SetMinMaxValues(0, 1)
                    if ready or not start or not duration or duration <= 0 then
                        seg:SetValue(1)
                        seg:SetStatusBarColor(rc[1], rc[2], rc[3], 1)
                    else
                        local frac = math.max(0, math.min(1, (now - start) / duration))
                        seg:SetValue(frac)
                        seg:SetStatusBarColor(rc[1] * 0.55, rc[2] * 0.55, rc[3] * 0.55, 0.85)
                    end
                else
                    seg:SetMinMaxValues(0, step)
                    local filled = math.max(0, math.min(step, curVal - (i - 1) * step))
                    seg:SetValue(filled)
                    if filled >= step then
                        seg:SetStatusBarColor(col[1], col[2], col[3], 1)
                    elseif filled > 0 then
                        seg:SetStatusBarColor(col[1] * 0.72, col[2] * 0.72, col[3] * 0.72, 0.9)
                    else
                        seg:SetStatusBarColor(col[1], col[2], col[3], 0)
                    end
                end
                seg:Show()
            else
                seg:Hide()
            end
        end
        cp.single:Hide()
    else
        for i = 1, 6 do cp.segments[i]:Hide() end
        local bar = cp.single
        bar:ClearAllPoints()
        bar:SetPoint("TOPLEFT", cp, "TOPLEFT", pad, -pad)
        bar:SetSize(innerW, innerH)
        bar.bg:SetVertexColor(th.deepBg[1], th.deepBg[2], th.deepBg[3], 0.92)
        bar:SetMinMaxValues(0, math.max(1, maxVal))
        bar:SetValue(curVal)
        if mode == "eclipse" then
            local isSolar = curVal >= 100
            bar:SetStatusBarColor(isSolar and 0.96 or 0.30, isSolar and 0.74 or 0.62, isSolar and 0.22 or 0.96, 1)
        else
            bar:SetStatusBarColor(col[1], col[2], col[3], 1)
        end
        bar:Show()
    end
    if not wasShown and DUI.CastBars then DUI.CastBars.Refresh() end
end

local function createClassPower()
    local cp = CreateFrame("Frame", "DaylightUI548ClassPower", UIParent)
    cp:SetFrameStrata("LOW")
    cp:SetFrameLevel(12)
    cp:EnableMouse(false)
    cp.duiEnabled = true
    Style.Shell(cp, 1, 3)
    cp.segments = {}
    for i = 1, 6 do
        local seg = CreateFrame("StatusBar", nil, cp)
        seg:SetStatusBarTexture(DUI.media .. "bar-center.tga")
        seg.bg = seg:CreateTexture(nil, "BACKGROUND")
        seg.bg:SetTexture(Style.white)
        seg.bg:SetAllPoints(seg)
        seg:Hide()
        cp.segments[i] = seg
    end
    local single = CreateFrame("StatusBar", nil, cp)
    single:SetStatusBarTexture(DUI.media .. "bar-center.tga")
    single.bg = single:CreateTexture(nil, "BACKGROUND")
    single.bg:SetTexture(Style.white)
    single.bg:SetAllPoints(single)
    single:Hide()
    cp.single = single
    cp:Hide()
    UF.classPower = cp
end

function UF.Refresh()
    local scale = DUI.db.general.scale
    for _, key in ipairs(keys) do
        local cfg, root = DUI.db.units[key], UF.roots[key]
        local width, height = cfg.width, cfg.height
        if key == "party" then height = 4 * (cfg.height + 22 + cfg.gap) - 22 - cfg.gap end
        if key == "raid" then
            width = 8 * (cfg.width + cfg.gap) - cfg.gap
            height = 5 * (cfg.height + 22 + cfg.gap) - 22 - cfg.gap
        end
        root:SetSize(width * scale, height * scale)
        root:ClearAllPoints()
        root:SetPoint("CENTER", UIParent, "CENTER", cfg.x, cfg.y)
    end
    local indices = {}
    for _, frame in ipairs(UF.frames) do
        indices[frame.key] = (indices[frame.key] or 0) + 1
        layout(frame, indices[frame.key])
        local cfg = DUI.db.units[frame.key]
        local rule = "hide"
        if cfg.enabled then
            rule = "[target=" .. frame.unit .. ",exists] show; hide"
            if frame.key == "party" then rule = "[group:raid] hide; " .. rule end
        end
        RegisterStateDriver(frame, "visibility", rule)
        UF.Update(frame)
    end
    indices = {}
    for _, frame in ipairs(UF.samples) do
        indices[frame.key] = (indices[frame.key] or 0) + 1
        layout(frame, indices[frame.key])
    end
    local replace = DUI.db.general.replaceUnitFrames
    park(PlayerFrame, replace and DUI.db.units.player.enabled)
    park(TargetFrame, replace and DUI.db.units.target.enabled)
    park(FocusFrame, replace and DUI.db.units.focus.enabled)
    park(PetFrame, replace and DUI.db.units.pet.enabled)
    -- Park stock class resource bars when our integrated classPower replaces them.
    local replaceClass = replace and DUI.db.units.player.enabled
    for _, resource in ipairs({"RuneFrame", "PaladinPowerBar", "EclipseBarFrame",
        "ShardBarFrame", "PriestBarFrame", "MonkHarmonyBar", "WarlockPowerFrame"}) do
        park(_G[resource], replaceClass)
    end
    -- Keep TotemFrame visible when stock PlayerFrame is parked
    if _G.TotemFrame then
        if UF.originals[PlayerFrame] then
            if not TotemFrame.duiParent then TotemFrame.duiParent = TotemFrame:GetParent() end
            TotemFrame:SetParent(UIParent)
        elseif TotemFrame.duiParent then
            TotemFrame:SetParent(TotemFrame.duiParent); TotemFrame.duiParent = nil
        end
    end
    UF.UpdateClassPower()
    for i = 1, 4 do park(_G["PartyMemberFrame" .. i], replace and DUI.db.units.party.enabled) end
    UF.SetPreview(UF.preview)
end

function UF.Build()
    UF.hidden = CreateFrame("Frame", nil, UIParent)
    UF.hidden:Hide()
    UF.dropdown = CreateFrame("Frame", "DaylightUI548UnitMenu", UIParent, "UIDropDownMenuTemplate")
    UIDropDownMenu_Initialize(UF.dropdown, function(drop)
        -- WotLK initializes the menu immediately at registration. There is
        -- no clicked unit yet; UnitName(nil) would abort the entire module.
        if type(drop.unit) ~= "string" or not drop.which then return end
        UnitPopup_ShowMenu(drop, drop.which, drop.unit, UnitName(drop.unit))
    end, "MENU")
    for _, key in ipairs(keys) do
        local group = key
        local root = CreateFrame("Frame", nil, UIParent)
        UF.roots[key] = root
        DUI.Movers.Register(key, root, function() return DUI.db.units[group] end)
        local count = key == "raid" and 40 or key == "party" and 4 or 1
        for i = 1, count do
            local unit = (key == "raid" or key == "party") and key .. i or key
            local created = create(key, unit, root, false)
            if unit == "player" then UF.playerFrame = created end
            if key ~= "raid" or i <= 10 then create(key, unit, root, true) end
        end
    end
    createClassPower()
    local elapsed = 0
    local poll = CreateFrame("Frame")
    poll:SetScript("OnUpdate", function(_, delta)
        elapsed = elapsed + delta
        if elapsed < 0.15 then return end
        elapsed = 0
        -- Also catches target-of-target changes, range, and rune cooldowns.
        for _, frame in ipairs(UF.frames) do UF.Update(frame) end
        UF.UpdateClassPower()
    end)
end

local function event(_, unit)
    if not DUI.ready then return end
    for _, frame in ipairs(UF.frames) do
        if not unit or unit == frame.unit then UF.Update(frame) end
    end
end
for _, name in ipairs({"UNIT_HEALTH", "UNIT_MAXHEALTH", "UNIT_POWER", "UNIT_MAXPOWER",
    "UNIT_POWER_FREQUENT", "UNIT_DISPLAYPOWER", "UNIT_NAME_UPDATE", "UNIT_PORTRAIT_UPDATE",
    "UNIT_AURA", "UNIT_FLAGS", "UNIT_COMBO_POINTS"}) do
    DUI.On(name, function(ev, unit)
        event(ev, unit)
        if not unit or unit == "player" then UF.UpdateClassPower() end
    end)
end
for _, name in ipairs({"PLAYER_TARGET_CHANGED", "PLAYER_FOCUS_CHANGED", "GROUP_ROSTER_UPDATE",
    "RAID_TARGET_UPDATE", "PLAYER_ENTERING_WORLD", "PLAYER_TALENT_UPDATE",
    "ACTIVE_TALENT_GROUP_CHANGED", "UPDATE_SHAPESHIFT_FORM", "RUNE_POWER_UPDATE", "RUNE_TYPE_UPDATE"}) do
    DUI.On(name, function() event(); UF.UpdateClassPower() end)
end
DUI.On("PLAYER_REGEN_DISABLED", function() UF.SetPreview(false) end)
DUI.RegisterModule("UnitFrames", UF)
