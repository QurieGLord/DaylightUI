local _, QUI = ...
local UF = { frames = {}, roots = {}, samples = {}, preview = false, originals = {} }
QUI.UnitFrames = UF
local Style = QUI.Style
local keys = {"player", "target", "targettarget", "pet", "focus", "party", "raid"}
local classes = {"WARRIOR", "PALADIN", "HUNTER", "ROGUE", "PRIEST", "DEATHKNIGHT", "SHAMAN", "MAGE", "WARLOCK", "MONK", "DRUID"}
if not QUI.isMoP then table.remove(classes, 10) end
local auraUnits = {target = true, focus = true}
local sampleAuraIcons = {"Spell_Shadow_ShadowWordPain", "Ability_Rogue_Rupture", "Spell_Frost_FrostNova",
    "Spell_Holy_PowerWordShield", "Spell_Holy_WordFortitude", "Spell_Nature_Regeneration", "Spell_Holy_MagicalSentry"}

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
    local format = QUI.db.units[frame.key].format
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
        frame.portrait:SetTexture(QUI.media .. "class\\" .. class:lower() .. "-round.tga")
    else
        SetPortraitTexture(frame.portrait, frame.unit)
    end
    frame.portrait:SetTexCoord(0, 1, 0, 1)
    local lo, hi = Style.Gradient(frame.unit, class)
    frame.ring:SetGradientAlpha("HORIZONTAL", lo[1], lo[2], lo[3], 1, hi[1], hi[2], hi[3], 1)
end

-- Level prefix for target/focus: difficulty colour, "+" for elites, "??" for skulls.
local function levelPrefix(unit)
    local level = UnitLevel(unit) or 0
    local class = UnitClassification and UnitClassification(unit) or "normal"
    local text, r, g, b
    if level <= 0 or class == "worldboss" then
        text, r, g, b = "??", 1, 0.32, 0.28
    else
        local c = GetQuestDifficultyColor and GetQuestDifficultyColor(level) or {r = 1, g = 0.82, b = 0}
        text, r, g, b = tostring(level), c.r, c.g, c.b
        if class == "elite" or class == "rareelite" then text = text .. "+" elseif class == "rare" then text = text .. "*" end
    end
    return string.format("|cff%02x%02x%02x%s|r  ", r * 255, g * 255, b * 255, text)
end

local function writeName(frame, name)
    if frame.lastName == name then return end
    frame.lastName = name
    if frame.nameTab:IsShown() and frame.tabMaxWidth then
        frame.name:SetWidth(0)
        frame.name:SetText(name)
        local width = math.min(frame.tabMaxWidth, math.max(56, frame.name:GetStringWidth() + 20))
        frame.nameTab:SetWidth(width)
        frame.name:SetWidth(math.max(20, width - 12))
        Style.UnitShell(frame.nameTab, width, 18, frame.tabSide, 2)
    else
        frame.name:SetText(name)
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
        frame.auraDirty = true
    end
    frame.health:SetMinMaxValues(0, math.max(max, 1))
    frame.health:SetValue(connected and h or 0, not connected or dead)
    frame.health:SetColors(Style.Gradient(unit))
    if frame.health.ghosts then
        local heal = (not dead and UnitGetIncomingHeals) and UnitGetIncomingHeals(unit) or 0
        local absorb = (not dead and UnitGetTotalAbsorbs) and UnitGetTotalAbsorbs(unit) or 0
        frame.health:SetGhosts(heal, absorb)
    end
    local name = UnitName(unit) or ""
    if frame.showLevel then name = levelPrefix(unit) .. name end
    writeName(frame, name)
    local status = not connected and "Не в сети" or UnitIsGhost(unit) and "Призрак" or dead and "Мёртв" or nil
    frame.value:SetText(healthText(frame, h, max, status))
    if frame.auras and frame.auraDirty then UF.UpdateAuras(frame) end
    local power, maxPower = UnitPower(unit), UnitPowerMax(unit)
    frame.power:SetMinMaxValues(0, math.max(maxPower, 1))
    frame.power:SetValue(power)
    local ptype, ptoken, altR, altG, altB = UnitPowerType(unit)
    local color = PowerBarColor[ptoken] or PowerBarColor[ptype]
    if color and color.r then
        frame.power:SetStatusBarColor(Style.Soften(color.r, color.g, color.b))
    elseif altR then
        frame.power:SetStatusBarColor(Style.Soften(altR, altG, altB))
    else
        local mana = PowerBarColor.MANA
        frame.power:SetStatusBarColor(Style.Soften(mana.r, mana.g, mana.b))
    end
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
            frame.stateIcon:SetTexCoord(0.5, 1.0, 0.0, 0.5)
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
        if checkedRange and not inRange then alpha = 0.58 end
    end
    frame:SetAlpha(alpha)
end

local function create(key, unit, parent, sample)
    -- `sample and nil or name` still produces name in Lua. Samples must have
    -- neither a global name nor a secure template: otherwise the second player
    -- frame collides with the live button and stops construction of all roots.
    local name, template
    if not sample then
        name = QUI.prefix .. "Unit_" .. unit
        template = "SecureUnitButtonTemplate"
    end
    local frame = CreateFrame("Button", name, parent, template)
    frame.key, frame.unit, frame.sample = key, unit, sample
    frame.quiAngular=true
    Style.Shell(frame)
    if not sample then
        SecureUnitButton_OnLoad(frame, unit, menu)
        frame:RegisterForClicks("AnyUp")
        frame:SetScript("OnEnter", function(self)
            if self.hoverGlow then self.hoverGlow:Show() end
            if self.shellW then
                local c = QUI.db.general.accent
                self.quiBorderTint = {c[1], c[2], c[3]}
                Style.UnitShell(self, self.shellW, self.shellH, self.shellSide, self.shellBorder)
            end
            GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
            GameTooltip:SetUnit(self.unit)
        end)
        frame:SetScript("OnLeave", function(self)
            if self.hoverGlow then self.hoverGlow:Hide() end
            if self.quiBorderTint and self.shellW then
                self.quiBorderTint = nil
                Style.UnitShell(self, self.shellW, self.shellH, self.shellSide, self.shellBorder)
            end
            GameTooltip:Hide()
        end)
        frame:SetScript("OnHide", function(self)
            if self.hoverGlow then self.hoverGlow:Hide() end
            if self.quiBorderTint and self.shellW then
                self.quiBorderTint = nil
                Style.UnitShell(self, self.shellW, self.shellH, self.shellSide, self.shellBorder)
            end
        end)
        frame:SetScript("OnShow", UF.Update)
        ClickCastFrames = ClickCastFrames or {}
        ClickCastFrames[frame] = true
    else frame:EnableMouse(false) end
    frame.health = Style.AngledBar(frame)
    frame.power = Style.AngledBar(frame)
    if not sample and (UnitGetIncomingHeals or UnitGetTotalAbsorbs) then frame.health:EnableGhosts() end
    frame.showLevel = key == "target" or key == "focus"
    -- A dedicated overlay keeps text above child status bars on the old renderer.
    frame.overlay = CreateFrame("Frame", nil, frame)
    frame.overlay:SetAllPoints(frame)
    frame.overlay:SetFrameLevel(frame:GetFrameLevel() + 12)
    frame.nameTab = CreateFrame("Frame", nil, frame.overlay)
    frame.nameTab:EnableMouse(false)
    frame.nameTab.quiNamePanel = true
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
    frame.portraitShadow:SetTexture(QUI.media .. "crest-glow.tga")
    frame.portraitShadow:SetVertexColor(0, 0, 0, 0.8)
    frame.portraitDisc = frame.portraitFrame:CreateTexture(nil, "BORDER")
    frame.portraitDisc:SetTexture(QUI.media .. "crest-disc.tga")
    local dp=Style.Theme().deepBg;frame.portraitDisc:SetVertexColor(dp[1], dp[2], dp[3], 1)
    frame.portrait = frame.portraitFrame:CreateTexture(nil, "ARTWORK")
    frame.ring = frame.portraitFrame:CreateTexture(nil, "OVERLAY")
    frame.ring:SetTexture(QUI.media .. "portrait-ring-padded.tga")
    frame.marker = frame.overlay:CreateTexture(nil, "OVERLAY")
    frame.marker:SetTexture("Interface\\TargetingFrame\\UI-RaidTargetingIcons")
    frame.marker:SetSize(16, 16)
    frame.marker:SetPoint("CENTER", frame, "TOP", 0, 14)
    frame.marker:Hide()
    -- True angled+rounded hover sheen matching frame.health's exact silhouette.
    frame.hoverGlow = Style.Shape(frame.overlay)
    frame.hoverGlow:SetFrameLevel(frame.overlay:GetFrameLevel() - 1)
    frame.hoverGlow:Hide()
    frame.leader = frame.overlay:CreateTexture(nil, "OVERLAY")
    frame.leader:SetTexture("Interface\\GroupFrame\\UI-Group-LeaderIcon")
    frame.leader:SetSize(12, 12)
    frame.leader:SetPoint("TOPRIGHT", frame, "TOPRIGHT", -2, 5)
    frame.leader:Hide()
    if unit == "player" then
        frame.stateIcon = frame.portraitFrame:CreateTexture(nil, "OVERLAY")
        frame.stateIcon:SetTexture("Interface\\CharacterFrame\\UI-StateIcon")
        frame.stateIcon:SetSize(18, 18)
        frame.stateIcon:SetPoint("BOTTOMRIGHT", frame.portraitFrame, "BOTTOMRIGHT", 2, -2)
        frame.stateIcon:Hide()
    end
    if auraUnits[key] then
        frame.auras = CreateFrame("Frame", nil, frame.overlay)
        frame.auras:SetSize(1, 1)
        frame.auras:SetFrameLevel(frame.overlay:GetFrameLevel() + 2)
        frame.auras.icons = {}
        frame.auraDirty = true
    end
    if sample then table.insert(UF.samples, frame) else table.insert(UF.frames, frame) end
    return frame
end

-- Aura icons: square, 1px tinted edge, reverse cooldown sweep, stack count.
local function auraIcon(frame, index)
    local holder = frame.auras
    local b = holder.icons[index]
    if b then return b end
    b = CreateFrame("Button", nil, holder)
    b:SetFrameLevel(holder:GetFrameLevel() + 1)
    b.edge = b:CreateTexture(nil, "BACKGROUND")
    b.edge:SetAllPoints(b)
    b.edge:SetTexture(Style.white)
    b.icon = b:CreateTexture(nil, "ARTWORK")
    b.icon:SetPoint("TOPLEFT", b, "TOPLEFT", 1, -1)
    b.icon:SetPoint("BOTTOMRIGHT", b, "BOTTOMRIGHT", -1, 1)
    b.icon:SetTexCoord(0.08, 0.92, 0.08, 0.92)
    b.cd = CreateFrame("Cooldown", nil, b, "CooldownFrameTemplate")
    b.cd:ClearAllPoints()
    b.cd:SetAllPoints(b.icon)
    b.cd:SetReverse(true)
    b.textHost = CreateFrame("Frame", nil, b)
    b.textHost:SetAllPoints(b)
    b.textHost:SetFrameLevel(b:GetFrameLevel() + 3)
    b.count = Style.Text(b.textHost, 10, "RIGHT")
    b.count:SetPoint("BOTTOMRIGHT", b, "BOTTOMRIGHT", 1, 0)
    if frame.sample then
        b:EnableMouse(false)
    else
        b:SetScript("OnEnter", function(self)
            if not self.filter then return end
            GameTooltip:SetOwner(self, "ANCHOR_BOTTOMRIGHT")
            GameTooltip:SetUnitAura(frame.unit, self.index, self.filter)
        end)
        b:SetScript("OnLeave", function() GameTooltip:Hide() end)
    end
    holder.icons[index] = b
    return b
end

local function placeAura(frame, slot, size, row, column, data)
    local b = auraIcon(frame, slot)
    local cfg = QUI.db.units[frame.key]
    local gap = 3
    local fromRight = frame.auraAlign == "RIGHT"
    local x = column * (size + gap)
    local y = row
    b:SetSize(size, size)
    b:ClearAllPoints()
    if fromRight then b:SetPoint("BOTTOMRIGHT", frame.auras, "BOTTOMRIGHT", -x, y)
    else b:SetPoint("BOTTOMLEFT", frame.auras, "BOTTOMLEFT", x, y) end
    b.index, b.filter = data.index, data.filter
    b.icon:SetTexture(data.icon)
    b.icon:SetDesaturated(data.dim and true or false)
    b.icon:SetVertexColor(1, 1, 1, data.dim and 0.75 or 1)
    local e = data.edge
    b.edge:SetVertexColor(e[1], e[2], e[3], 1)
    Style.SetTextSize(b.count, math.max(8, math.floor(size * 0.45)), "number")
    b.count:SetText((data.count or 0) > 1 and data.count or "")
    if data.duration and data.duration > 0 and data.expires then
        b.cd:SetCooldown(data.expires - data.duration, data.duration)
        b.cd:Show()
    else b.cd:Hide() end
    b:Show()
    return b
end

local function collect(unit, filter, hostile, limit)
    local list, own = {}, {}
    local edge = Style.EdgeColor()
    for i = 1, 40 do
        local name, _, icon, count, dtype, duration, expires, caster, steal = UnitAura(unit, i, filter)
        if not name then break end
        local mine = caster == "player" or caster == "pet" or caster == "vehicle"
        local data = {index = i, filter = filter, icon = icon, count = count, duration = duration, expires = expires}
        if filter == "HARMFUL" then
            local c = DebuffTypeColor and DebuffTypeColor[dtype or "none"] or {r = 0.8, g = 0, b = 0}
            data.edge = {c.r, c.g, c.b}
            -- On enemies other players' debuffs are context, not priority.
            data.dim = hostile and not mine
        else
            data.edge = (hostile and (steal or dtype == "Magic")) and {0.34, 0.70, 1.0} or edge
        end
        table.insert((mine and filter == "HARMFUL") and own or list, data)
    end
    for _, data in ipairs(list) do table.insert(own, data) end
    while #own > limit do table.remove(own) end
    return own
end

function UF.UpdateAuras(frame)
    local holder = frame.auras
    frame.auraDirty = false
    if not holder then return end
    local cfg = QUI.db.units[frame.key]
    for _, b in ipairs(holder.icons) do b:Hide() end
    if not cfg.auras or (not frame.sample and not UnitExists(frame.unit)) then holder:Hide(); return end
    holder:Show()
    local gap = 3
    local size = cfg.auraSize or 22
    local small = math.max(12, math.floor(size * 0.82 + 0.5))
    local debuffs, buffs
    if frame.sample then
        debuffs, buffs = {}, {}
        for i, icon in ipairs(sampleAuraIcons) do
            local data = {icon = "Interface\\Icons\\" .. icon, count = i == 2 and 3 or 0,
                edge = i <= 3 and {0.80, 0, 0} or Style.EdgeColor(), dim = i == 3}
            table.insert(i <= 3 and debuffs or buffs, data)
        end
    else
        local hostile = UnitCanAttack("player", frame.unit)
        debuffs = collect(frame.unit, "HARMFUL", hostile, math.max(1, math.floor((cfg.width + gap) / (size + gap))))
        buffs = collect(frame.unit, "HELPFUL", hostile, math.max(1, math.floor((cfg.width + gap) / (small + gap))))
    end
    local slot, y = 0, 0
    if #debuffs > 0 then
        for i, data in ipairs(debuffs) do slot = slot + 1; placeAura(frame, slot, size, y, i - 1, data) end
        y = y + size + gap
    end
    for i, data in ipairs(buffs) do slot = slot + 1; placeAura(frame, slot, small, y, i - 1, data) end
end

local function layout(frame, index)
    local cfg = QUI.db.units[frame.key]
    frame:SetSize(cfg.width, cfg.height)
    frame:SetScale(QUI.db.general.scale)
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
    local selectedBorder = cfg.border and cfg.border > 0 and cfg.border or QUI.db.general.unitBorder
    local border = math.min(selectedBorder * 0.7, math.floor((cfg.height - cfg.power - 6) / 2))
    border = math.max(1, border)
    border = math.max(Style.Pixel(frame), Style.Snap(border, frame))
    local power = math.min(cfg.power, cfg.height - 2 * border - 4)
    local healthHeight = math.max(3, cfg.height - 2 * border - power)
    -- Each horizontal slice follows the body's full diagonal. A mana strip
    -- near the bottom must be inset farther than the health strip above it.
    local function slice(bar, top, height, extraOuter)
        local shift = side and 0.21 * top or 0
        shift = Style.Snap(shift, frame)
        local outer = extraOuter or 0
        local x = border + (side == "left" and shift or outer)
        local w = math.max(Style.Pixel(frame), cfg.width - 2 * border - shift - outer)
        bar:ClearAllPoints()
        bar:SetPoint("TOPLEFT", frame, "TOPLEFT", x, -top)
        bar:Layout(w, height, side)
        bar.sliceX, bar.sliceTop = x, top
        return w
    end
    frame.shellW, frame.shellH, frame.shellSide, frame.shellBorder = cfg.width, cfg.height, side, border
    Style.UnitShell(frame, cfg.width, cfg.height, side, border)
    local healthW = slice(frame.health, border, healthHeight, 0)
    local powerHeight = math.max(1, power - 2)
    local powerOuter = (QUI.db.general.rounded and not cfg.portrait and side) and 2 or 0
    slice(frame.power, cfg.height - border - powerHeight, powerHeight, powerOuter)
    if power > 0 then frame.power:Show() else frame.power:Hide() end
    if frame.hoverGlow then
        frame.hoverGlow:ClearAllPoints()
        frame.hoverGlow:SetPoint("TOPLEFT", frame.health, "TOPLEFT")
        frame.hoverGlow:SetFrameLevel(frame.health:GetFrameLevel() + 3)
        Style.DrawShape(frame.hoverGlow, healthW, healthHeight, side and healthHeight * 0.21 or 0, side, {1, 1, 1}, {1, 1, 1}, 0.14)
    end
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
    if frame.auras then
        -- Auras grow upward above the name tab, aligned to the slanted inner end,
        -- so they never collide with the attached cast bar below the frame.
        frame.auraAlign = side == "left" and "LEFT" or "RIGHT"
        frame.auras:ClearAllPoints()
        frame.auras:SetPoint("BOTTOMLEFT", frame, "TOPLEFT", 0, 24)
        frame.auras:SetPoint("BOTTOMRIGHT", frame, "TOPRIGHT", 0, 24)
        frame.auraDirty = true
    end
    local reach = (cfg.portrait and side) and d * 0.675 or 0
    local topReach = (cfg.height < 30 or frame.key == "raid") and 0 or -18
    frame:SetHitRectInsets(outside == "LEFT" and -reach or 0,
        outside == "RIGHT" and -reach or 0, topReach, cfg.portrait and -math.max(0, (d - cfg.height) / 2) or 0)
    -- A mirror pair: the portrait and name tab sit at each frame's outer end;
    -- the large health number sits at the slanted inner end.
    local compact = cfg.height < 30 or frame.key == "raid"
    local fontScale = QUI.db.general.fontSize / 11
    Style.SetTextSize(frame.name, (compact and 10 or 12) * fontScale)
    Style.SetTextSize(frame.value, (compact and 10 or frame.key == "focus" and 13 or 20) * fontScale, "number")
    frame.value:ClearAllPoints()
    local inner = side == "left" and "LEFT" or "RIGHT"
    local valInset = side and (healthHeight * 0.21 + (QUI.db.general.rounded and 8 or 6)) or 5
    frame.value:SetPoint(inner, frame.health, inner, (side == "left" and 1 or -1) * valInset, -1)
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
    writeName(frame, (frame.showLevel and "|cffffd100" .. (UnitLevel("player") or 80) .. "|r  " or "") .. "Образец • " .. frame.unit)
    frame.value:SetText(healthText(frame, 12000 + (index % 4) * 1500, 20000))
    portrait(frame, class)
    if frame.auras then UF.UpdateAuras(frame) end
end

function UF.SetPreview(enabled)
    if enabled and InCombatLockdown() then QUI.Print("Образцы доступны вне боя."); return end
    UF.preview = enabled
    -- Samples are unprotected and never target or cast. Combat hides them immediately.
    for index, frame in ipairs(UF.samples) do
        if enabled and QUI.db.units[frame.key].enabled then sampleData(frame, index); frame:Show()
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

-- Blizzard's MoP rune order is Blood, Blood, Frost, Frost, Unholy, Unholy.
local runeOrder = QUI.isMoP and {1, 2, 5, 6, 3, 4} or {1, 2, 3, 4, 5, 6}
local runeColors = {
    [1] = {0.88, 0.24, 0.28}, -- Blood
    [2] = {0.32, 0.82, 0.36}, -- Unholy
    [3] = {0.26, 0.72, 0.96}, -- Frost
    [4] = {0.74, 0.44, 0.94}, -- Death
}

local function detectClassPower()
    local _, class = UnitClass("player")
    if not QUI.isMoP and (class == "MONK" or class == "PALADIN" or class == "PRIEST" or class == "WARLOCK") then
        return nil
    elseif class == "MONK" then
        local maxChi = UnitPowerMax("player", SPELL_POWER_CHI or 12) or 0
        if maxChi > 0 then
            return "segments", maxChi, UnitPower("player", SPELL_POWER_CHI or 12) or 0, {0.00, 0.94, 0.60}, 1
        end
    elseif class == "PALADIN" then
        local maxHP = UnitPowerMax("player", SPELL_POWER_HOLY_POWER or 9) or 0
        if maxHP > 0 then
            return "segments", maxHP, UnitPower("player", SPELL_POWER_HOLY_POWER or 9) or 0, {0.96, 0.84, 0.30}, 1
        end
    elseif class == "PRIEST" and GetSpecialization and GetSpecialization() == 3 then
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
        local form = GetShapeshiftFormID and GetShapeshiftFormID()
        local isCat = form == 1 -- CAT_FORM
        if isCat and GetComboPoints then
            local cp = GetComboPoints("player", "target") or 0
            if cp > 0 or UnitExists("target") then return "segments", 5, cp, {0.96, 0.56, 0.22}, 1 end
        end
        local spec = GetSpecialization and GetSpecialization()
        if QUI.isMoP and spec == 1 and UnitPowerMax("player", SPELL_POWER_ECLIPSE or 8) > 0 then
            return "eclipse", 200, (UnitPower("player", SPELL_POWER_ECLIPSE or 8) or 0) + 100, {0.32, 0.64, 0.96}, 1
        end
        if GetComboPoints then
            local cp = GetComboPoints("player", "target") or 0
            if cp > 0 then return "segments", 5, cp, {0.96, 0.56, 0.22}, 1 end
        end
    elseif class == "ROGUE" then
        if GetComboPoints then
            local cp = GetComboPoints("player", "target") or 0
            -- An empty row with no target is just noise.
            if cp > 0 or UnitExists("target") then return "segments", 5, cp, {0.96, 0.46, 0.22}, 1 end
        end
    end
    return nil
end

local comboColors = {
    [1] = {0.95, 0.78, 0.26},
    [2] = {0.96, 0.66, 0.22},
    [3] = {0.97, 0.52, 0.18},
    [4] = {0.96, 0.36, 0.18},
    [5] = {0.95, 0.22, 0.22},
}

function UF.ClassPowerHeight()
    local scale = (QUI.db and QUI.db.general and QUI.db.general.scale) or 1
    return (UF.classPower and UF.classPower:IsShown()) and math.floor(19 * scale + 0.5) or 0
end

function UF.UpdateClassPower(forceLayout)
    local cp = UF.classPower
    if not cp or not QUI.db then return end
    if not QUI.db.units.player.enabled or not UF.playerFrame then cp:Hide(); return end
    local mode, maxVal, curVal, col, step = detectClassPower()
    if not mode then
        if cp:IsShown() then
            cp:Hide()
            if QUI.CastBars and QUI.CastBars.Reposition then QUI.CastBars.Reposition("player") end
        end
        return
    end
    local wasShown = cp:IsShown()
    local cfg = QUI.db.units.player
    local scale = QUI.db.general.scale
    -- Flush alignment with player frame: clear circular portrait on left (mirroring nameTab)
    -- and end flush with the slanted bottom-right edge so nothing protrudes.
    local d = cfg.height * 1.33
    local leftInset = cfg.portrait and math.floor(d * 0.325 + 8) or 2
    local rightInset = math.floor(cfg.height * 0.21 + 2)
    local rawW = math.max(96, cfg.width - leftInset - rightInset)
    local w = math.floor(rawW * scale + 0.5)
    local h = math.max(12, math.floor(14 * scale + 0.5))
    local count = (mode == "segments" or mode == "runes") and math.max(1, math.min(6, maxVal)) or 1
    local padL = 4
    local padR = math.max(5, math.ceil(h * 0.26) + 3)
    local padY = 3
    local gap = 3
    local innerW = math.max(20, w - padL - padR)
    local innerH = math.max(5, h - padY * 2)
    local needLayout = forceLayout or not wasShown or cp.lastW ~= w or cp.lastH ~= h or cp.lastMode ~= mode or cp.lastCount ~= count or cp.lastLeft ~= leftInset
    if needLayout then
        cp.lastW, cp.lastH, cp.lastMode, cp.lastCount, cp.lastLeft = w, h, mode, count, leftInset
        cp:SetSize(w, h)
        cp:ClearAllPoints()
        cp:SetPoint("TOPLEFT", UF.roots.player, "BOTTOMLEFT", math.floor(leftInset * scale + 0.5), -math.max(2, math.floor(3 * scale + 0.5)))
        cp:Show()
        Style.UnitShell(cp, w, h, "right", 2)
        cp.content:SetFrameLevel(cp:GetFrameLevel() + 8)
    end
    local th = Style.Theme()
    local _, playerClass = UnitClass("player")
    local isCombo = (playerClass == "ROGUE" or playerClass == "DRUID") and mode == "segments"
    if mode == "segments" or mode == "runes" then
        local segW = (innerW - gap * (count - 1)) / count
        local now = GetTime()
        for i = 1, 6 do
            local seg = cp.segments[i]
            if i <= count then
                if needLayout then
                    seg:ClearAllPoints()
                    seg:SetPoint("TOPLEFT", cp.content, "TOPLEFT", padL + (i - 1) * (segW + gap), -padY)
                    seg:SetSize(segW, innerH)
                end
                seg.bg:SetVertexColor(th.deepBg[1], th.deepBg[2], th.deepBg[3], 0.96)
                local activeCol = isCombo and (comboColors[i] or col) or col
                local isFull = false
                if mode == "runes" then
                    local rune = runeOrder[i]
                    local start, duration, ready = GetRuneCooldown(rune)
                    local rtype = GetRuneType and GetRuneType(rune) or 1
                    activeCol = runeColors[rtype] or col
                    seg:SetMinMaxValues(0, 1)
                    if ready or not start or not duration or duration <= 0 then
                        seg:SetValue(1)
                        seg:SetStatusBarColor(activeCol[1], activeCol[2], activeCol[3], 1)
                        isFull = true
                    else
                        local frac = math.max(0, math.min(1, (now - start) / duration))
                        seg:SetValue(frac)
                        seg:SetStatusBarColor(activeCol[1] * 0.48, activeCol[2] * 0.48, activeCol[3] * 0.48, 0.85)
                    end
                else
                    seg:SetMinMaxValues(0, step)
                    local filled = math.max(0, math.min(step, curVal - (i - 1) * step))
                    seg:SetValue(filled)
                    if filled >= step then
                        seg:SetStatusBarColor(activeCol[1], activeCol[2], activeCol[3], 1)
                        isFull = true
                    elseif filled > 0 then
                        seg:SetStatusBarColor(activeCol[1] * 0.65, activeCol[2] * 0.65, activeCol[3] * 0.65, 0.90)
                    else
                        seg:SetStatusBarColor(activeCol[1], activeCol[2], activeCol[3], 0)
                    end
                end
                if isFull then
                    seg.gloss:SetVertexColor(1, 1, 1, 0.34)
                    seg.gloss:Show()
                    seg.rim:SetVertexColor(math.min(1, activeCol[1] + 0.18), math.min(1, activeCol[2] + 0.18), math.min(1, activeCol[3] + 0.18), 0.72)
                    seg.rim:Show()
                else
                    seg.gloss:Hide()
                    seg.rim:SetVertexColor(th.unitOuter[1], th.unitOuter[2], th.unitOuter[3], 0.85)
                    seg.rim:Show()
                end
                seg:Show()
            else
                seg:Hide()
            end
        end
        cp.single:Hide()
        if cp.midTick then cp.midTick:Hide() end
        if cp.valueText then cp.valueText:Hide() end
    else
        for i = 1, 6 do cp.segments[i]:Hide() end
        local bar = cp.single
        if needLayout then
            bar:ClearAllPoints()
            bar:SetPoint("TOPLEFT", cp.content, "TOPLEFT", padL, -padY)
            bar:SetSize(innerW, innerH)
        end
        bar.bg:SetVertexColor(th.deepBg[1], th.deepBg[2], th.deepBg[3], 0.96)
        bar:SetMinMaxValues(0, math.max(1, maxVal))
        bar:SetValue(curVal)
        if mode == "eclipse" then
            local isSolar = curVal >= 100
            bar:SetStatusBarColor(isSolar and 0.96 or 0.30, isSolar and 0.74 or 0.62, isSolar and 0.22 or 0.96, 1)
            if cp.midTick then cp.midTick:Show() end
            if cp.valueText then cp.valueText:SetText(tostring(math.abs(curVal - 100))); cp.valueText:Show() end
        else
            bar:SetStatusBarColor(col[1], col[2], col[3], 1)
            if cp.midTick then cp.midTick:Hide() end
            if cp.valueText then cp.valueText:SetText(tostring(math.floor(curVal))); cp.valueText:Show() end
        end
        bar:Show()
    end
    if not wasShown and QUI.CastBars and QUI.CastBars.Reposition then QUI.CastBars.Reposition("player") end
end

local function createClassPower()
    local cp = CreateFrame("Frame", QUI.prefix .. "ClassPower", UIParent)
    cp:SetFrameStrata("LOW")
    cp:SetFrameLevel(10)
    cp:EnableMouse(false)
    cp.quiAngular = true
    cp.content = CreateFrame("Frame", nil, cp)
    cp.content:SetAllPoints(cp)
    cp.content:SetFrameLevel(cp:GetFrameLevel() + 8)
    cp.content:EnableMouse(false)
    cp.segments = {}
    for i = 1, 6 do
        local seg = CreateFrame("StatusBar", nil, cp.content)
        seg:SetStatusBarTexture(QUI.media .. "bar-center.tga")
        seg.rim = seg:CreateTexture(nil, "BACKGROUND")
        seg.rim:SetTexture(Style.white)
        seg.rim:SetPoint("TOPLEFT", seg, "TOPLEFT", -1, 1)
        seg.rim:SetPoint("BOTTOMRIGHT", seg, "BOTTOMRIGHT", 1, -1)
        seg.bg = seg:CreateTexture(nil, "BORDER")
        seg.bg:SetTexture(Style.white)
        seg.bg:SetAllPoints(seg)
        seg.gloss = seg:CreateTexture(nil, "OVERLAY")
        seg.gloss:SetTexture(Style.white)
        seg.gloss:SetPoint("TOPLEFT", seg, "TOPLEFT", 0, 0)
        seg.gloss:SetPoint("TOPRIGHT", seg, "TOPRIGHT", 0, 0)
        seg.gloss:SetHeight(1.5)
        seg.gloss:Hide()
        seg:Hide()
        cp.segments[i] = seg
    end
    local single = CreateFrame("StatusBar", nil, cp.content)
    single:SetStatusBarTexture(QUI.media .. "bar-center.tga")
    single.bg = single:CreateTexture(nil, "BACKGROUND")
    single.bg:SetTexture(Style.white)
    single.bg:SetAllPoints(single)
    single:Hide()
    cp.single = single
    local tick = single:CreateTexture(nil, "OVERLAY")
    tick:SetTexture(Style.white)
    tick:SetVertexColor(1, 1, 1, 0.80)
    tick:SetWidth(1)
    tick:SetPoint("TOP", single, "TOP", 0, 0)
    tick:SetPoint("BOTTOM", single, "BOTTOM", 0, 0)
    tick:Hide()
    cp.midTick = tick
    local vt = Style.Text(cp.content, 9, "CENTER")
    vt:SetPoint("CENTER", single, "CENTER", 0, 0)
    vt:Hide()
    cp.valueText = vt
    cp:Hide()
    UF.classPower = cp
end

function UF.Refresh()
    local scale = QUI.db.general.scale
    for _, key in ipairs(keys) do
        local cfg, root = QUI.db.units[key], UF.roots[key]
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
        local cfg = QUI.db.units[frame.key]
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
    local replace = QUI.db.general.replaceUnitFrames
    park(PlayerFrame, replace and QUI.db.units.player.enabled)
    park(TargetFrame, replace and QUI.db.units.target.enabled)
    park(FocusFrame, replace and QUI.db.units.focus.enabled)
    park(PetFrame, replace and QUI.db.units.pet.enabled)
    -- Park stock class resource bars when our integrated classPower replaces them.
    -- ShardBarFrame is a child of WarlockPowerFrame, so do not detach it separately.
    local replaceClass = replace and QUI.db.units.player.enabled
    for _, resource in ipairs({"RuneFrame", "PaladinPowerBar", "EclipseBarFrame",
        "PriestBarFrame", "MonkHarmonyBar", "WarlockPowerFrame", "ComboFrame"}) do
        park(_G[resource], replaceClass)
    end
    -- Suppress Blizzard's CompactRaidFrames when our party/raid frames are active.
    local replaceRaid = replace and (QUI.db.units.raid.enabled or QUI.db.units.party.enabled)
    park(_G.CompactRaidFrameManager, replaceRaid)
    park(_G.CompactRaidFrameContainer, replaceRaid)
    -- Anchor TotemFrame cleanly under our player unit frame when stock PlayerFrame is parked.
    if _G.TotemFrame then
        if UF.originals[PlayerFrame] then
            if not TotemFrame.quiParent then TotemFrame.quiParent = TotemFrame:GetParent() end
            TotemFrame:SetParent(UIParent)
            TotemFrame:ClearAllPoints()
            TotemFrame:SetPoint("TOPLEFT", UF.roots.player, "BOTTOMLEFT", 0, -28)
        elseif TotemFrame.quiParent then
            TotemFrame:SetParent(TotemFrame.quiParent); TotemFrame.quiParent = nil
        end
    end
    UF.UpdateClassPower(true)
    for i = 1, 4 do park(_G["PartyMemberFrame" .. i], replace and QUI.db.units.party.enabled) end
    UF.SetPreview(UF.preview)
end

function UF.Build()
    UF.hidden = CreateFrame("Frame", nil, UIParent)
    UF.hidden.unit = "player"
    UF.hidden:Hide()
    UF.dropdown = CreateFrame("Frame", QUI.prefix .. "UnitMenu", UIParent, "UIDropDownMenuTemplate")
    if type(UnitPopupFrames) == "table" then table.insert(UnitPopupFrames, QUI.prefix .. "UnitMenu") end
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
        QUI.Movers.Register(key, root, function() return QUI.db.units[group] end)
        QUI.Style.RegisterHoverFade("unit_" .. group, {
            hit = function()
                local list = { root }
                if group == "player" and UF.classPower then list[#list + 1] = UF.classPower end
                return list
            end,
            targets = function()
                local list = { root }
                if group == "player" and UF.classPower then list[#list + 1] = UF.classPower end
                return list
            end,
            enabled = function()
                local u = QUI.db and QUI.db.units and QUI.db.units[group]
                return u and u.enabled and ((QUI.db.general and QUI.db.general.fadeUnitFrames) or u.fadeOnHover)
            end,
            showInCombat = function()
                local u = QUI.db and QUI.db.units and QUI.db.units[group]
                local g = QUI.db and QUI.db.general
                return (g and g.fadeUnitFrames and g.fadeUnitFramesCombat) or (u and u.fadeOnHover and u.fadeInCombat)
            end,
            showOnTarget = function()
                local u = QUI.db and QUI.db.units and QUI.db.units[group]
                local g = QUI.db and QUI.db.general
                return (g and g.fadeUnitFrames and g.fadeUnitFramesTarget) or (u and u.fadeOnHover and u.fadeOnTarget)
            end,
            keep = function() return UF.preview end,
        })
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

local function event(name, unit)
    if not QUI.ready then return end
    for _, frame in ipairs(UF.frames) do
        if not unit or unit == frame.unit then
            if frame.auras and (name == "UNIT_AURA" or not unit) then frame.auraDirty = true end
            UF.Update(frame)
        end
    end
end
for _, name in ipairs({"UNIT_HEALTH", "UNIT_MAXHEALTH", "UNIT_POWER", "UNIT_MAXPOWER",
    "UNIT_POWER_FREQUENT", "UNIT_MANA", "UNIT_RAGE", "UNIT_ENERGY", "UNIT_RUNIC_POWER",
    "UNIT_MAXMANA", "UNIT_MAXRAGE", "UNIT_MAXENERGY", "UNIT_MAXRUNIC_POWER",
    "UNIT_DISPLAYPOWER", "UNIT_NAME_UPDATE", "UNIT_PORTRAIT_UPDATE",
    "UNIT_AURA", "UNIT_FLAGS", "UNIT_COMBO_POINTS", "UNIT_LEVEL", "UNIT_CLASSIFICATION_CHANGED",
    "UNIT_HEAL_PREDICTION", "UNIT_ABSORB_AMOUNT_CHANGED", "UNIT_CONNECTION"}) do
    QUI.On(name, function(ev, unit)
        event(ev, unit)
        if ev ~= "UNIT_AURA" and (not unit or unit == "player") then UF.UpdateClassPower() end
    end)
end
for _, name in ipairs({"PLAYER_TARGET_CHANGED", "PLAYER_FOCUS_CHANGED", "GROUP_ROSTER_UPDATE",
    "PARTY_MEMBERS_CHANGED", "RAID_ROSTER_UPDATE",
    "PARTY_LEADER_CHANGED", "PLAYER_UPDATE_RESTING", "PLAYER_REGEN_ENABLED",
    "RAID_TARGET_UPDATE", "PLAYER_ENTERING_WORLD", "PLAYER_TALENT_UPDATE",
    "ACTIVE_TALENT_GROUP_CHANGED", "UPDATE_SHAPESHIFT_FORM", "RUNE_POWER_UPDATE", "RUNE_TYPE_UPDATE"}) do
    QUI.On(name, function(ev)
        event(ev); UF.UpdateClassPower()
        if ev == "PLAYER_TARGET_CHANGED" then
            local has = UnitExists and UnitExists("target") and true or false
            if has and not UF.hadTarget and UF.roots.target then
                local g = QUI.db and QUI.db.general
                local u = QUI.db and QUI.db.units and QUI.db.units.target
                if not ((g and g.fadeUnitFrames) or (u and u.fadeOnHover)) then
                    QUI.Style.FadeIn(UF.roots.target, 1, 0.16)
                end
            end
            UF.hadTarget = has
        elseif ev == "PLAYER_FOCUS_CHANGED" then
            local has = UnitExists and UnitExists("focus") and true or false
            if has and not UF.hadFocus and UF.roots.focus then
                local g = QUI.db and QUI.db.general
                local u = QUI.db and QUI.db.units and QUI.db.units.focus
                if not ((g and g.fadeUnitFrames) or (u and u.fadeOnHover)) then
                    QUI.Style.FadeIn(UF.roots.focus, 1, 0.16)
                end
            end
            UF.hadFocus = has
        end
    end)
end
QUI.On("PLAYER_REGEN_DISABLED", function(ev) UF.SetPreview(false); event(ev, "player") end)
QUI.RegisterModule("UnitFrames", UF)
