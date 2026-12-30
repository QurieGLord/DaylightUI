#!/usr/bin/env python3
"""Unified LuaJIT 5.1 syntax and smoke test for all QurieUI expansion ports."""
import ctypes
import ctypes.util
import os
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]


def load_luajit():
    libname = ctypes.util.find_library("luajit-5.1")
    if not libname:
        raise SystemExit("libluajit-5.1 is required")
    lua = ctypes.CDLL(libname)
    lua.luaL_newstate.restype = ctypes.c_void_p
    lua.luaL_openlibs.argtypes = [ctypes.c_void_p]
    lua.luaL_loadfile.argtypes = [ctypes.c_void_p, ctypes.c_char_p]
    lua.luaL_loadstring.argtypes = [ctypes.c_void_p, ctypes.c_char_p]
    lua.lua_pcall.argtypes = [ctypes.c_void_p, ctypes.c_int, ctypes.c_int, ctypes.c_int]
    lua.lua_tolstring.argtypes = [ctypes.c_void_p, ctypes.c_int, ctypes.POINTER(ctypes.c_size_t)]
    lua.lua_tolstring.restype = ctypes.c_char_p
    lua.lua_close.argtypes = [ctypes.c_void_p]
    return lua


def check_version(lua, ver_name: str, addon_dir: Path):
    toc = addon_dir / "QurieUI.toc"
    files = [l.strip() for l in toc.read_text().splitlines() if l.strip() and not l.strip().startswith("#")]
    assert (addon_dir / "Media" / "bar-plain.tga").is_file(), f"{ver_name}: Media symlink/files missing!"

    # 1) Syntax check
    st = lua.luaL_newstate()
    lua.luaL_openlibs(st)
    for rel in files:
        rc = lua.luaL_loadfile(st, str(addon_dir / rel).encode())
        if rc != 0:
            err = lua.lua_tolstring(st, -1, None).decode(errors="replace")
            lua.lua_close(st)
            raise SystemExit(f"{ver_name} syntax error in {rel}: {err}")
    lua.lua_close(st)

    # 2) Smoke load + themes (including monokai & midnight) + Options + Movers + Tooltip + Chat
    lua_files = ",".join(f'"{f}"' for f in files)
    build = 50400 if ver_name.startswith("5.") else 30300
    code = f'''
local function makeObj(kind, name, parent, isRegion)
    local o = {{ _kind = kind, _name = name, _parent = parent, _children = {{}}, _regions = {{}}, _scripts = {{}}, _events = {{}}, _points = {{}}, _shown = true, _alpha = 1, _w = 200, _h = 100, _level = 1, _scale = 1, _strata = "MEDIUM", _text = "", _val = 50, _min = 0, _max = 100 }}
    setmetatable(o, {{
        __index = function(self, k)
            if type(k) ~= "string" then return nil end
            if k == "GetObjectType" then return function() return self._kind end
            elseif k == "GetName" then return function() return self._name end
            elseif k == "GetParent" then return function() return self._parent end
            elseif k == "SetParent" then return function(_, p) self._parent = p end
            elseif k == "GetChildren" then return function() return unpack(self._children) end
            elseif k == "GetNumChildren" then return function() return #self._children end
            elseif k == "GetRegions" then return function() return unpack(self._regions) end
            elseif k == "CreateTexture" then return function(_, n) local t = makeObj("Texture", n, self, true); table.insert(self._regions, t); return t end
            elseif k == "CreateFontString" then return function(_, n) local t = makeObj("FontString", n, self, true); t._fontSet = false; table.insert(self._regions, t); return t end
            elseif k == "SetScript" or k == "HookScript" then return function(_, ev, fn) self._scripts[ev] = fn end
            elseif k == "GetScript" then return function(_, ev) return self._scripts[ev] end
            elseif k == "RegisterEvent" then return function(_, ev) self._events[ev] = true end
            elseif k == "IsShown" or k == "IsVisible" then return function() return self._shown end
            elseif k == "Show" then return function() self._shown = true end
            elseif k == "Hide" then return function() self._shown = false end
            elseif k == "GetAlpha" then return function() return self._alpha end
            elseif k == "SetAlpha" then return function(_, a) self._alpha = a end
            elseif k == "GetWidth" then return function() return self._w end
            elseif k == "GetHeight" then return function() return self._h end
            elseif k == "SetSize" then return function(_, w, h) self._w, self._h = w or self._w, h or self._h end
            elseif k == "SetWidth" then return function(_, w) self._w = w end
            elseif k == "SetHeight" then return function(_, h) self._h = h end
            elseif k == "GetFrameLevel" then return function() return self._level end
            elseif k == "SetFrameLevel" then return function(_, l) self._level = l end
            elseif k == "GetScale" or k == "GetEffectiveScale" then return function() return self._scale end
            elseif k == "SetScale" then return function(_, s) self._scale = s end
            elseif k == "GetFrameStrata" then return function() return self._strata end
            elseif k == "SetFrameStrata" then return function(_, s) self._strata = s end
            elseif k == "GetNumPoints" then return function() return #self._points end
            elseif k == "GetPoint" then return function(_, i) return unpack(self._points[i] or {{"CENTER", UIParent, "CENTER", 0, 0}}) end
            elseif k == "SetPoint" then return function(_, ...) table.insert(self._points, {{...}}) end
            elseif k == "ClearAllPoints" then return function() self._points = {{}} end
            elseif k == "GetFont" then return function() return "Fonts\\\\FRIZQT__.TTF", 12, "" end
            elseif k == "SetFont" then return function(_, f, s) if f and s then self._fontSet = true end end
            elseif k == "GetTextColor" or k == "GetVertexColor" or k == "GetShadowColor" or k == "GetBackdropColor" or k == "GetBackdropBorderColor" or k == "GetStatusBarColor" then return function() return 1,1,1,1 end
            elseif k == "GetShadowOffset" then return function() return 1,-1 end
            elseif k == "GetTexCoord" or k == "GetHitRectInsets" then return function() return 0,1,0,1 end
            elseif k == "GetMinMaxValues" then return function() return self._min, self._max end
            elseif k == "SetMinMaxValues" then return function(_, a, b) self._min, self._max = a, b end
            elseif k == "GetValue" then return function() return self._val end
            elseif k == "SetValue" then return function(_, v) self._val = v end
            elseif k == "GetVerticalScroll" then return function() return 0 end
            elseif k == "GetStringWidth" then return function() return 60 end
            elseif k == "GetText" then return function() return self._text end
            elseif k == "SetText" then return function(_, s) if self._kind == "FontString" and self._fontSet == false then error((self._name or "<unnamed>") .. ":SetText(): Font not set") end; self._text = tostring(s or "") end
            elseif k == "GetTexture" then return function() return "" end
            elseif k == "GetUnit" then return function() return "Quriee", "player" end
            elseif k == "GetID" then return function() return 1 end
            elseif k == "GetCenter" then return function() return 500, 400 end
            elseif k == "NumLines" then return function() return 1 end
            elseif k == "IsProtected" then return function() return false end
            elseif k == "IsMouseEnabled" or k == "IsClampedToScreen" or k == "IsEnabled" then return function() return true end
            elseif k == "GetStatusBarTexture" then return function() if not self._sb then self._sb = makeObj("Texture", nil, self, true) end return self._sb end
            elseif k == "GetFontString" then return function() if not self._fs then self._fs = makeObj("FontString", nil, self, true) end return self._fs end
            elseif k == "GetNormalTexture" or k == "GetPushedTexture" or k == "GetHighlightTexture" or k == "GetCheckedTexture" or k == "GetDisabledTexture" or k == "GetThumbTexture" then
                return function() return makeObj("Texture", nil, self, true) end
            elseif k:match("^[A-Z]") then return function() end
            else return nil end
        end
    }})
    if name then _G[name] = o end
    if not isRegion and parent and parent._children then table.insert(parent._children, o) end
    return o
end
_G.CreateFrame = function(kind, name, parent)
    local f = makeObj(kind or "Frame", name, parent, false)
    if name and (kind == "Slider" or kind == "CheckButton") then
        for _, suf in ipairs({{"Low","High","Text"}}) do makeObj("FontString", name..suf, f, true) end
    end
    return f
end
_G.UIParent = makeObj("Frame", "UIParent")
_G.WorldFrame = makeObj("Frame", "WorldFrame")
_G.DEFAULT_CHAT_FRAME = makeObj("ScrollingMessageFrame", "DEFAULT_CHAT_FRAME")
_G.ChatFrame1 = makeObj("ScrollingMessageFrame", "ChatFrame1")
_G.GameTooltip = makeObj("GameTooltip", "GameTooltip")
_G.GameTooltipStatusBar = makeObj("StatusBar", "GameTooltipStatusBar", GameTooltip)
_G.ColorPickerFrame = makeObj("Frame", "ColorPickerFrame")
_G.Minimap = makeObj("Minimap", "Minimap")
_G.MinimapCluster = makeObj("Frame", "MinimapCluster")
_G.UISpecialFrames, _G.SlashCmdList, _G.STANDARD_TEXT_FONT = {{}}, {{}}, "Fonts\\\\FRIZQT__.TTF"
_G.RAID_CLASS_COLORS = {{ WARRIOR={{r=0.78,g=0.61,b=0.43}}, MONK={{r=0,g=1,b=0.59}}, MAGE={{r=0.41,g=0.8,b=0.94}} }}
_G.PowerBarColor = {{ MANA={{r=0,g=0,b=1}}, [0]={{r=0,g=0,b=1}} }}
_G.ITEM_QUALITY_COLORS = {{ [4]={{r=0.64,g=0.21,b=0.93}} }}
_G.DebuffTypeColor = {{ none={{r=0.8,g=0,b=0}} }}
_G.InCombatLockdown = function() return false end
_G.IsLoggedIn = function() return true end
_G.IsShiftKeyDown = function() return false end
_G.IsControlKeyDown = function() return false end
_G.IsResting = function() return true end
_G.UnitAffectingCombat = function() return false end
_G.UnitIsGroupLeader = function() return true end
_G.UnitInRange = function() return true, true end
_G.UnitIsUnit = function() return false end
_G.GetTime = function() return 100 end
_G.UnitName = function() return "Quriee" end
_G.GetRealmName = function() return "PvB" end
_G.UnitClass = function() return "Monk", "MONK" end
_G.UnitReaction = function() return 5 end
_G.UnitIsPlayer = function() return true end
_G.UnitExists = function() return true end
_G.UnitHealth = function() return 100000 end
_G.UnitHealthMax = function() return 100000 end
_G.UnitPower = function() return 100 end
_G.UnitPowerMax = function() return 100 end
_G.UnitPowerType = function() return 0 end
_G.UnitIsConnected = function() return true end
_G.UnitIsDeadOrGhost = function() return false end
_G.UnitGUID = function() return "0x01" end
_G.UnitCastingInfo = function() return nil end
_G.UnitChannelInfo = function() return nil end
_G.GetRaidTargetIndex = function() return nil end
_G.GetCVar = function() return "0" end
_G.GetActionBarPage = function() return 1 end
_G.HasAction = function() return false end
_G.RegisterStateDriver = function() end
_G.SecureUnitButton_OnLoad = function() end
_G.UIDropDownMenu_Initialize = function() end
_G.hooksecurefunc = function() end
_G.debugstack = function() return "" end
_G.geterrorhandler = function() return function(e) error(e) end end
_G.date = os.date
_G.GetBuildInfo = function() return "x", "0", "x", {build} end
_G.UnitAura = function(_, i) if i == 1 then return "Aura", "", "Interface\\\\Icons\\\\X", 2, "Magic", 10, 105, "player", true end end
_G.UnitLevel = function() return 90 end
_G.UnitClassification = function() return "elite" end
_G.GetQuestDifficultyColor = function() return {{r=1,g=0.8,b=0}} end
_G.UnitCanAttack = function() return true end
_G.UnitIsGhost = function() return false end
if {build} >= 50000 then
    _G.UnitGetIncomingHeals = function() return 5000 end
    _G.UnitGetTotalAbsorbs = function() return 8000 end
    _G.GetSpecialization = function() return 1 end
end

local ns = {{}}
for _, f in ipairs({{{lua_files}}}) do
    assert(loadfile("{addon_dir}/" .. f))("QurieUI", ns)
end
ns.Login()
for _, ws in ipairs({{"solid", "glass", "soft"}}) do
    ns.db.general.windowStyle = ws
    for _, th in ipairs({{"slate", "monokai", "midnight", "dark"}}) do
        ns.db.general.theme = th
        assert(ns.Style.Theme() == ns.Style.themes[th], "Theme missing: " .. th)
        ns.Refresh()
    end
end
ns.db.general.windowStyle = "solid"
ns.Options.Toggle()
assert(ns.Options.windowStyle:GetNumChildren() == 0, "QUI buttons must not spawn child frames that can block clicks")
for _, key in ipairs({{"general","unitframes","castbars","nameplates","chat","tooltip","buffs","minimap","maps","actionbars","inventory","character","quests","commerce","npc","talents","pvp","meters","layout","player","target","focus","raid","common"}}) do
    ns.Options.ShowSection(key)
end
ns.UnitFrames.SetPreview(true)
for _, f in ipairs(ns.UnitFrames.frames) do ns.UnitFrames.Update(f) end
ns.UnitFrames.SetPreview(false)
if ns.Arena then
    assert(ns.Arena.built == true, "QUI.Arena did not build")
    assert(ns.Movers.entries.arena ~= nil, "arena mover missing")
    SlashCmdList.QURIEUI("arena")
    assert(ns.Options.section == "pvp" and ns.Options.frame:IsShown(), "/qui arena did not open pvp options")
    ns.Arena.SetTest(true)
    assert(ns.Arena.anchor:IsShown() and ns.Arena.frames[1]:IsShown(), "QUI.Arena test did not show")
    ns.Arena.UpdateAll()
    ns.Movers.SetUnlocked(true)
    assert(ns.Movers.entries.arena.handle:IsShown(), "arena mover handle did not show")
    ns.Movers.SetUnlocked(false)
    ns.Arena.SetTest(false)
end
ns.Movers.SetUnlocked(true)
ns.Movers.SetUnlocked(false)
-- Hover-fade smoke test: toggle on, run OnUpdate ticks, verify frame hides then restores when disabled
local prevUnitExists = _G.UnitExists
_G.UnitExists = function(u) return u == "player" end
ns.db.actionbars.fadeOnHover = true
ns.db.chat.fadeOnHover = true
ns.db.meters.fadeOnHover = true
ns.db.general.fadeUnitFrames = true
ns.db.general.fadeUnitFramesTarget = true
ns.db.minimap.fadeOnHover = true
ns.db.buffs.fadeOnHover = true
ns.db.quests.fadeTracker = true
ns.Refresh()
assert(ns.Style.hoverFadeFrame:IsShown(), "hoverFadeFrame did not activate when fadeOnHover enabled")
local upd = ns.Style.hoverFadeFrame:GetScript("OnUpdate")
assert(upd, "hoverFadeFrame missing OnUpdate")
for _ = 1, 20 do upd(ns.Style.hoverFadeFrame, 0.05) end
assert(ns.UnitFrames.roots.player:GetAlpha() < 0.05, "unit_player did not fade out when fadeUnitFrames=true")
assert(_G.ChatFrame1:GetAlpha() < 0.05, "ChatFrame1 did not fade out when chat.fadeOnHover=true")
-- Test "show on target" symmetric reveal for unit frames
_G.UnitExists = function(u) return u == "player" or u == "target" end
ns.Style.RefreshHoverFade()
for _ = 1, 20 do upd(ns.Style.hoverFadeFrame, 0.05) end
assert(ns.UnitFrames.roots.player:GetAlpha() > 0.95, "unit_player did not reveal on target when fadeUnitFramesTarget=true")
assert(ns.UnitFrames.roots.target:GetAlpha() > 0.95, "unit_target did not reveal on target symmetrically")
_G.UnitExists = function(u) return u == "player" end
ns.Style.RefreshHoverFade()
for _ = 1, 25 do upd(ns.Style.hoverFadeFrame, 0.05) end
assert(ns.UnitFrames.roots.player:GetAlpha() < 0.05, "unit_player did not fade out after clearing target")
-- Test "show in combat" option
ns.db.general.fadeUnitFramesCombat = true
_G.UnitAffectingCombat = function() return true end
ns.Style.RefreshHoverFade()
for _ = 1, 20 do upd(ns.Style.hoverFadeFrame, 0.05) end
assert(ns.UnitFrames.roots.player:GetAlpha() > 0.95, "unit_player did not reveal in combat when fadeUnitFramesCombat=true")
_G.UnitAffectingCombat = function() return false end
ns.db.general.fadeUnitFramesCombat = false
ns.Style.RefreshHoverFade()
for _ = 1, 25 do upd(ns.Style.hoverFadeFrame, 0.05) end
assert(ns.UnitFrames.roots.player:GetAlpha() < 0.05, "unit_player did not fade back out after leaving combat")
_G.UnitExists = prevUnitExists
ns.Movers.SetUnlocked(true)
for _ = 1, 20 do upd(ns.Style.hoverFadeFrame, 0.05) end
assert(ns.UnitFrames.roots.player:GetAlpha() > 0.95, "unit_player did not reveal while Movers unlocked")
ns.Movers.SetUnlocked(false)
ns.db.actionbars.fadeOnHover = false
ns.db.chat.fadeOnHover = false
ns.db.meters.fadeOnHover = false
ns.db.general.fadeUnitFrames = false
ns.db.minimap.fadeOnHover = false
ns.db.buffs.fadeOnHover = false
ns.db.quests.fadeTracker = false
ns.Refresh()
assert(ns.UnitFrames.roots.player:GetAlpha() == 1, "unit_player did not restore to alpha 1 when disabled")
assert(not ns.Style.hoverFadeFrame:IsShown(), "hoverFadeFrame stayed active with all fadeOnHover disabled")
ns.Tooltip.Paint(GameTooltip, true)
assert(#ns.errorLog == 0, table.concat(ns.errorLog, "\\n"))
print("OK: {ver_name} ({len(files)} files, 4 themes incl. monokai, 0 errors)")
'''
    st = lua.luaL_newstate()
    lua.luaL_openlibs(st)
    rc = lua.luaL_loadstring(st, code.encode())
    if rc == 0:
        rc = lua.lua_pcall(st, 0, 0, 0)
    if rc != 0:
        err = lua.lua_tolstring(st, -1, None).decode(errors="replace")
        lua.lua_close(st)
        raise SystemExit(f"{ver_name} smoke failed: {err}")
    lua.lua_close(st)


def main():
    lua = load_luajit()
    for ver_dir in sorted((ROOT / "versions").iterdir()):
        addon_dir = ver_dir / "QurieUI"
        if addon_dir.is_dir():
            check_version(lua, ver_dir.name, addon_dir)


if __name__ == "__main__":
    main()
