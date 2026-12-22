local _, DUI = ...
local Tip = {frames = {}, fonts = {}}
DUI.Tooltip = Tip
local names = {"GameTooltip","ItemRefTooltip","ShoppingTooltip1","ShoppingTooltip2","WorldMapTooltip","WorldMapCompareTooltip1","WorldMapCompareTooltip2","WorldMapCompareTooltip3"}

local function skinStatusBar(unit)
    local bar = _G.GameTooltipStatusBar
    if not bar then return end
    local cfg = DUI.db.tooltip
    if not Tip.barSaved then
        local tex = bar:GetStatusBarTexture()
        Tip.barSaved = {height = bar:GetHeight(), texture = tex and tex:GetTexture() or "Interface\\TargetingFrame\\UI-StatusBar"}
    end
    if not cfg.enabled then
        bar:SetHeight(Tip.barSaved.height)
        bar:SetStatusBarTexture(Tip.barSaved.texture)
        if Tip.barBg then Tip.barBg:Hide() end
        return
    end
    bar:SetHeight(5)
    bar:SetStatusBarTexture(DUI.media .. "bar-center.tga")
    if not Tip.barBg then
        Tip.barBg = bar:CreateTexture(nil, "BACKGROUND")
        Tip.barBg:SetTexture(DUI.Style.white)
        Tip.barBg:SetAllPoints(bar)
    end
    local db = DUI.Style.Theme().deepBg
    Tip.barBg:SetVertexColor(db[1], db[2], db[3], 0.9)
    Tip.barBg:Show()
    if unit then
        local r, g, b = DUI.Style.Color(unit)
        bar:SetStatusBarColor(r, g, b)
    end
end

local function addTargetLine(tooltip, unit)
    if not unit or not UnitExists then return end
    local target = unit .. "target"
    if not UnitExists(target) then return end
    local tname = UnitName(target)
    if not tname then return end
    local r, g, b = DUI.Style.Color(target)
    local hex = string.format("|cff%02x%02x%02x", math.floor(r * 255 + 0.5), math.floor(g * 255 + 0.5), math.floor(b * 255 + 0.5))
    local label = UnitIsUnit and UnitIsUnit(target, "player") and "|cffff4d4dВЫ|r" or (hex .. tname .. "|r")
    -- Avoid duplicating the line if OnShow fires right after OnTooltipSetUnit
    for i = 1, tooltip:NumLines() do
        local left = _G[tooltip:GetName() .. "TextLeft" .. i]
        if left and (left:GetText() or ""):find("^Цель:") then return end
    end
    tooltip:AddLine("Цель: " .. label, 0.72, 0.74, 0.82)
end

function Tip.Paint(tooltip, fromUnit)
    if not DUI.db then return end
    local cfg, saved = DUI.db.tooltip, Tip.frames[tooltip]
    if not saved then return end
    if not cfg.enabled then
        tooltip.duiEnabled=false;DUI.Style.HideRound(tooltip)
        tooltip:SetBackdrop(saved.backdrop)
        tooltip:SetBackdropColor(unpack(saved.background))
        tooltip:SetBackdropBorderColor(unpack(saved.border))
        tooltip:SetScale(saved.scale)
        for object, original in pairs(Tip.fonts) do object:SetFont(unpack(original)) end
        skinStatusBar(nil)
        return
    end
    tooltip.duiEnabled=true;tooltip.duiBackground=function() return DUI.Style.SurfaceColor(0.96,"shell") end
    DUI.Style.Shell(tooltip,function() return DUI.db.tooltip.border end,6)
    DUI.Style.BorderColor(tooltip,0.28,0.26,0.34,1)
    tooltip:SetScale(saved.scale * cfg.scale)
    local _, unit = tooltip:GetUnit()
    if unit then
        if fromUnit then addTargetLine(tooltip, unit) end
        DUI.Style.BorderColor(tooltip,DUI.Style.Color(unit))
        if tooltip == _G.GameTooltip then skinStatusBar(unit) end
    else
        local _, link = tooltip:GetItem()
        if link then
            local _, _, quality = GetItemInfo(link)
            local color = quality and ITEM_QUALITY_COLORS[quality]
            if color then DUI.Style.BorderColor(tooltip,color.r,color.g,color.b,1) end
        end
    end
    for i = 1, tooltip:NumLines() do
        local sz = i == 1 and (cfg.fontSize + 1.5) or cfg.fontSize
        for _, side in ipairs({"Left","Right"}) do
            local text = _G[tooltip:GetName().."Text"..side..i]
            if text then
                if not Tip.fonts[text] then Tip.fonts[text] = {text:GetFont()} end
                text:SetFont(DUI.Style.font, sz, "")
            end
        end
    end
end

function Tip.Refresh()
    for _,name in ipairs(names) do Tip.Register(_G[name]) end
    for tooltip in pairs(Tip.frames) do Tip.Paint(tooltip) end
end

function Tip.Register(tooltip)
    if not tooltip or Tip.frames[tooltip] then return end
    Tip.frames[tooltip] = {backdrop=tooltip:GetBackdrop(), background={tooltip:GetBackdropColor()},
        border={tooltip:GetBackdropBorderColor()},scale=tooltip:GetScale()}
    tooltip:HookScript("OnShow", function(self) DUI.Call(Tip.Paint,self,false) end)
    tooltip:HookScript("OnTooltipSetUnit",function(self) DUI.Call(Tip.Paint,self,true) end)
    tooltip:HookScript("OnTooltipSetItem",function(self) DUI.Call(Tip.Paint,self,false) end)
end
function Tip.Build() for _,name in ipairs(names) do Tip.Register(_G[name]) end end
DUI.RegisterModule("Tooltip", Tip)
