local _,QUI=...
local Buffs={saved={}}
QUI.Buffs=Buffs
local function points(object)
    local p={};for i=1,object:GetNumPoints() do p[i]={object:GetPoint(i)} end;return p
end
function Buffs.SkinButton(button,icon,border,filter,index)
    if not QUI.db or not button or not icon then return end
    local cfg=QUI.db.buffs
    local saved=Buffs.saved[button]
    if not saved then
        saved={width=button:GetWidth(),height=button:GetHeight(),points=points(icon),coords={icon:GetTexCoord()},fonts={},border=border,
            borderAlpha=border and border:GetAlpha()}
        Buffs.saved[button]=saved
    end
    if not cfg.enabled then
        button.quiEnabled=false;QUI.Style.HideRound(button)
        button:SetSize(saved.width,saved.height);icon:ClearAllPoints()
        for _,point in ipairs(saved.points) do icon:SetPoint(unpack(point)) end
        icon:SetTexCoord(unpack(saved.coords))
        if saved.border then saved.border:SetAlpha(saved.borderAlpha) end
        for text,original in pairs(saved.fonts) do text:SetFont(unpack(original)) end
        return
    end
    button.quiEnabled=true;button:SetSize(cfg.size,cfg.size)
    QUI.Style.Shell(button,function() return QUI.db.buffs.border end,4)
    if saved.border then saved.border:SetAlpha(0) end
    icon:ClearAllPoints();icon:SetPoint("TOPLEFT",button,"TOPLEFT",cfg.border,-cfg.border)
    icon:SetPoint("BOTTOMRIGHT",button,"BOTTOMRIGHT",-cfg.border,cfg.border)
    icon:SetTexCoord(0.08,0.92,0.08,0.92)
    local bname=button:GetName()
    if bname then
        for _,suffix in ipairs({"Duration","Count"}) do
            local text=_G[bname..suffix]
            if text then
                if not saved.fonts[text] then saved.fonts[text]={text:GetFont()} end
                text:SetFont(QUI.Style.Font("number"),10,"OUTLINE")
            end
        end
    end
    if filter=="HARMFUL" and index then
        local _,_,_,_,kind=UnitAura("player",index,filter)
        local color=DebuffTypeColor[kind or "none"] or DebuffTypeColor.none
        if color then QUI.Style.BorderColor(button,color.r,color.g,color.b,1) end
    elseif filter=="ENCHANT" then
        QUI.Style.BorderColor(button,0.62,0.38,0.88,1)
    else
        button.quiBorderTint=nil
    end
end
function Buffs.Skin(prefix,index,filter)
    local button=_G[prefix..index];if not button then return end
    Buffs.SkinButton(button,_G[prefix..index.."Icon"],_G[prefix..index.."Border"],filter,index)
end
-- Reflow buff & debuff rows cleanly when cfg.size differs from Blizzard's 30px assumption.
function Buffs.Reflow()
    if not QUI.db or not QUI.db.buffs.enabled or InCombatLockdown() then return end
    local cfg=QUI.db.buffs
    local size,gap,rowGap=cfg.size,5,16
    local perRow=8
    local shown={}
    if ConsolidatedBuffs and ConsolidatedBuffs:IsShown() then table.insert(shown,ConsolidatedBuffs) end
    for i=1,3 do local b=_G["TempEnchant"..i]; if b and b:IsShown() then table.insert(shown,b) end end
    for i=1,32 do local b=_G["BuffButton"..i]; if b and b:IsShown() and not b.consolidated then table.insert(shown,b) end end
    local root=Buffs.anchor or BuffFrame
    if not root then return end
    for idx,b in ipairs(shown) do
        local col=(idx-1)%perRow
        local row=math.floor((idx-1)/perRow)
        b:ClearAllPoints()
        b:SetPoint("TOPRIGHT",root,"TOPRIGHT",-col*(size+gap),-row*(size+rowGap))
    end
    local buffRows=math.max(1,math.ceil(#shown/perRow))
    local debuffY=buffRows*(size+rowGap)+6
    local dIdx=0
    for i=1,16 do
        local b=_G["DebuffButton"..i]
        if b and b:IsShown() then
            local col=dIdx%perRow
            local row=math.floor(dIdx/perRow)
            b:ClearAllPoints()
            b:SetPoint("TOPRIGHT",root,"TOPRIGHT",-col*(size+gap),-debuffY-row*(size+rowGap))
            dIdx=dIdx+1
        end
    end
end
function Buffs.Layout()
    if not Buffs.anchor then return end
    local cfg=QUI.db.buffs
    if not cfg.enabled then
        for frame,saved in pairs(Buffs.anchors) do
            frame:ClearAllPoints();for _,point in ipairs(saved) do frame:SetPoint(unpack(point)) end
        end
        return
    end
    local anchor=Buffs.anchor
    anchor:SetSize((cfg.size+5)*8,3*(cfg.size+18))
    anchor:ClearAllPoints()
    if QUI.db.minimap.enabled and MinimapCluster then anchor:SetPoint("TOPRIGHT",MinimapCluster,"TOPLEFT",-12,0)
    else
        for _,point in ipairs(Buffs.anchors[ConsolidatedBuffs] or {}) do anchor:SetPoint(unpack(point)) end
    end
    QUI.Movers.Position("buffs",anchor)
    if ConsolidatedBuffs then
        ConsolidatedBuffs:ClearAllPoints();ConsolidatedBuffs:SetPoint("TOPRIGHT",anchor,"TOPRIGHT")
    end
    if BuffFrame and ConsolidatedBuffs then
        BuffFrame:ClearAllPoints();BuffFrame:SetPoint("TOPRIGHT",ConsolidatedBuffs,"TOPRIGHT")
    end
    if BuffFrame_UpdateAllBuffAnchors then BuffFrame_UpdateAllBuffAnchors() end
end
function Buffs.Refresh()
    if ConsolidatedBuffs then Buffs.SkinButton(ConsolidatedBuffs,_G.ConsolidatedBuffsIcon,nil,"HELPFUL") end
    for i=1,3 do Buffs.Skin("TempEnchant",i,"ENCHANT") end
    for i=1,32 do Buffs.Skin("BuffButton",i,"HELPFUL") end
    for i=1,16 do Buffs.Skin("DebuffButton",i,"HARMFUL") end
    Buffs.Layout()
    Buffs.Reflow()
end
function Buffs.Build()
    if BuffFrame and ConsolidatedBuffs then
        Buffs.anchors={[BuffFrame]=points(BuffFrame),[ConsolidatedBuffs]=points(ConsolidatedBuffs)}
        Buffs.anchor=CreateFrame("Frame",nil,UIParent)
        Buffs.anchor:EnableMouse(false)
        QUI.Movers.Register("buffs",Buffs.anchor,function() return QUI.db.buffs end,{label="Баффы и дебаффы",position=true,
            related=function() return {BuffFrame,ConsolidatedBuffs,TemporaryEnchantFrame} end})
        QUI.Style.RegisterHoverFade("buffs", {
            hit = { Buffs.anchor, BuffFrame, ConsolidatedBuffs, TemporaryEnchantFrame },
            targets = { BuffFrame, ConsolidatedBuffs, TemporaryEnchantFrame },
            enabled = function() return QUI.db and QUI.db.buffs and QUI.db.buffs.enabled and QUI.db.buffs.fadeOnHover end,
            showInCombat = function() return QUI.db and QUI.db.buffs and QUI.db.buffs.fadeInCombat end,
        })
    end
    hooksecurefunc("AuraButton_Update",function(prefix,index,filter) QUI.Call(Buffs.Skin,prefix,index,filter) end)
    if type(BuffFrame_UpdateAllBuffAnchors)=="function" then
        hooksecurefunc("BuffFrame_UpdateAllBuffAnchors",function() QUI.Call(Buffs.Reflow) end)
    end
    if type(DebuffButton_UpdateAnchors)=="function" then
        hooksecurefunc("DebuffButton_UpdateAnchors",function() QUI.Call(Buffs.Reflow) end)
    end
end
QUI.RegisterModule("Buffs",Buffs)
