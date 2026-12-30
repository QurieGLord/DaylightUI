local _, QUI = ...
local Tip = {frames = {}, fonts = {}}
QUI.Tooltip = Tip
local names = {"GameTooltip","ItemRefTooltip","ShoppingTooltip1","ShoppingTooltip2","ShoppingTooltip3",
    "ItemRefShoppingTooltip1","ItemRefShoppingTooltip2","ItemRefShoppingTooltip3",
    "WorldMapTooltip","WorldMapCompareTooltip1","WorldMapCompareTooltip2","WorldMapCompareTooltip3",
    "FloatingBattlePetTooltip","SmallTextTooltip"}

local function skinStatusBar(unit)
    local bar = _G.GameTooltipStatusBar
    if not bar then return end
    local cfg = QUI.db.tooltip
    if not Tip.barSaved then
        local tex = bar:GetStatusBarTexture()
        local pts = {}; for i = 1, bar:GetNumPoints() do pts[i] = {bar:GetPoint(i)} end
        Tip.barSaved = {height = bar:GetHeight(), texture = tex and tex:GetTexture() or "Interface\\TargetingFrame\\UI-StatusBar", points = pts}
    end
    if not cfg.enabled then
        bar:SetHeight(Tip.barSaved.height)
        bar:SetStatusBarTexture(Tip.barSaved.texture)
        bar:ClearAllPoints()
        for _, p in ipairs(Tip.barSaved.points) do bar:SetPoint(unpack(p)) end
        if Tip.barBg then Tip.barBg:Hide() end
        return
    end
    bar:SetHeight(5)
    bar:ClearAllPoints()
    bar:SetPoint("TOPLEFT", GameTooltip, "BOTTOMLEFT", 4, -4)
    bar:SetPoint("TOPRIGHT", GameTooltip, "BOTTOMRIGHT", -4, -4)
    bar:SetStatusBarTexture(QUI.media .. "bar-center.tga")
    if not Tip.barBg then
        Tip.barBg = bar:CreateTexture(nil, "BACKGROUND")
        Tip.barBg:SetTexture(QUI.Style.white)
        Tip.barBg:SetAllPoints(bar)
    end
    local db = QUI.Style.Theme().deepBg
    Tip.barBg:SetVertexColor(db[1], db[2], db[3], 0.9)
    Tip.barBg:Show()
    if unit then
        local r, g, b = QUI.Style.Color(unit)
        bar:SetStatusBarColor(r, g, b)
    end
end

local function addTargetLine(tooltip, unit)
    if not unit or not UnitExists then return end
    local target = unit .. "target"
    if not UnitExists(target) then return end
    local tname = UnitName(target)
    if not tname then return end
    local r, g, b = QUI.Style.Color(target)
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
    if not QUI.db then return end
    local cfg, saved = QUI.db.tooltip, Tip.frames[tooltip]
    if not saved then return end
    if not cfg.enabled then
        tooltip.quiEnabled=false;QUI.Style.HideRound(tooltip)
        tooltip:SetBackdrop(saved.backdrop)
        tooltip:SetBackdropColor(unpack(saved.background))
        tooltip:SetBackdropBorderColor(unpack(saved.border))
        tooltip:SetScale(saved.scale)
        for object, original in pairs(Tip.fonts) do object:SetFont(unpack(original)) end
        skinStatusBar(nil)
        return
    end
    tooltip.quiEnabled=true;tooltip.quiBackground=function() return QUI.Style.SurfaceColor(0.96,"shell") end
    QUI.Style.Shell(tooltip,function() return QUI.db.tooltip.border end,6)
    local ec = QUI.Style.EdgeColor()
    QUI.Style.BorderColor(tooltip,ec[1],ec[2],ec[3],1)
    tooltip:SetScale(saved.scale * cfg.scale)
    local _, unit = tooltip.GetUnit and tooltip:GetUnit() or nil
    if unit then
        if fromUnit then addTargetLine(tooltip, unit) end
        QUI.Style.BorderColor(tooltip,QUI.Style.Color(unit))
        if tooltip == _G.GameTooltip then skinStatusBar(unit) end
    else
        local _, link = tooltip.GetItem and tooltip:GetItem() or nil
        if link then
            local _, _, quality = GetItemInfo(link)
            local color = quality and ITEM_QUALITY_COLORS[quality]
            if color then QUI.Style.BorderColor(tooltip,color.r,color.g,color.b,1) end
        end
    end
    if tooltip.NumLines then
        for i = 1, tooltip:NumLines() do
            local sz = i == 1 and (cfg.fontSize + 1.5) or cfg.fontSize
            for _, side in ipairs({"Left","Right"}) do
                local text = _G[tooltip:GetName().."Text"..side..i]
                if text then
                    if not Tip.fonts[text] then Tip.fonts[text] = {text:GetFont()} end
                    text:SetFont(QUI.Style.font, sz, "")
                end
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
    tooltip:HookScript("OnShow", function(self) QUI.Call(Tip.Paint,self,false) end)
    if tooltip:HasScript("OnTooltipSetUnit") then tooltip:HookScript("OnTooltipSetUnit",function(self) QUI.Call(Tip.Paint,self,true) end) end
    if tooltip:HasScript("OnTooltipSetItem") then tooltip:HookScript("OnTooltipSetItem",function(self) QUI.Call(Tip.Paint,self,false) end) end
    if tooltip:HasScript("OnTooltipSetSpell") then tooltip:HookScript("OnTooltipSetSpell",function(self) QUI.Call(Tip.Paint,self,false) end) end
    if tooltip:HasScript("OnTooltipSetQuest") then tooltip:HookScript("OnTooltipSetQuest",function(self) QUI.Call(Tip.Paint,self,false) end) end
    if tooltip:HasScript("OnTooltipCleared") then
        tooltip:HookScript("OnTooltipCleared",function(self)
            if QUI.db and QUI.db.tooltip.enabled then
                local ec = QUI.Style.EdgeColor()
                QUI.Style.BorderColor(self,ec[1],ec[2],ec[3],1)
            end
        end)
    end
end
function Tip.Build() for _,name in ipairs(names) do Tip.Register(_G[name]) end end
QUI.RegisterModule("Tooltip", Tip)
