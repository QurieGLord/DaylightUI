local _,QUI=...
local Casts={frames={},originals={},preview=false}
QUI.CastBars=Casts
local units={"player","target","focus","pet"}
local labels={player="Каст игрока",target="Каст цели",focus="Каст фокуса",pet="Каст питомца"}
local colors={cast={{.36,.23,.07},{.94,.75,.34}},channel={{.08,.32,.29},{.35,.85,.69}},
    locked={{.18,.20,.24},{.51,.54,.61}},failed={{.35,.06,.06},{.88,.25,.22}},done={{.10,.32,.15},{.45,.88,.55}}}
local function palette(f,kind)
    local pair=colors[kind];f.body.bar:SetColors(pair[1],pair[2])
end
local function wakeRunner()
    if Casts.runner then Casts.runner:Show() end
end
local function finish(f,failed,event)
    if not f.data then return end
    f.data=nil;f.hold=GetTime()+(failed and .5 or .16)
    palette(f,failed and "failed" or "done");f.body.bar:SetValue(100,true)
    if f.spark then f.spark:Hide() end
    if failed then f.body.label:SetText(event=="UNIT_SPELLCAST_INTERRUPTED" and "Прервано" or "Неудача") end
    f.body.timer:SetText("")
    wakeRunner()
end
function Casts.Sync(unit,reset)
    local f=Casts.frames[unit];if not f then return end
    if reset then f.data=nil;f.hold=nil end
    if not QUI.db.castbars[unit].enabled or not UnitExists(unit) then f.data=nil;f.hold=nil;f:Hide();return end
    local name,_,text,texture,startMS,endMS,_,id,locked=UnitCastingInfo(unit)
    local channel=false
    if not name then
        name,_,text,texture,startMS,endMS,_,locked=UnitChannelInfo(unit)
        id=nil;channel=true
    end
    if not name or not startMS or not endMS or endMS<=startMS then
        f.data=nil;if not f.hold then f:Hide() end;return
    end
    f.data={name=text or name,texture=texture,start=startMS/1000,finish=endMS/1000,
        id=id,channel=channel,locked=locked and true or false,guid=UnitGUID(unit)}
    f.hold=nil;f:Show();wakeRunner()
    palette(f,locked and "locked" or channel and "channel" or "cast")
    f.body.label:SetText(f.data.name);f.icon:SetTexture(texture)
end
function Casts.Event(event,unit,spell,rank,id)
    local f=Casts.frames[unit];if not f then return end
    if event=="UNIT_SPELLCAST_STOP" or event=="UNIT_SPELLCAST_CHANNEL_STOP" then
        if not f.data then return end
        if event=="UNIT_SPELLCAST_STOP" and (f.data.channel or (id and f.data.id and id~=f.data.id)) then return end
        if event=="UNIT_SPELLCAST_CHANNEL_STOP" and not f.data.channel then return end
        finish(f,false,event)
    elseif event=="UNIT_SPELLCAST_FAILED" then
        -- Channels have no cast id; a failed GCD spell press must not abort an active channel.
        if f.data and not f.data.channel and not (id and f.data.id and id~=f.data.id) then finish(f,true,event) end
    elseif event=="UNIT_SPELLCAST_INTERRUPTED" then
        if f.data and (f.data.channel or not (id and f.data.id and id~=f.data.id)) then finish(f,true,event) end
    elseif (event=="UNIT_SPELLCAST_INTERRUPTIBLE" or event=="UNIT_SPELLCAST_NOT_INTERRUPTIBLE") and f.data then
        f.data.locked=event=="UNIT_SPELLCAST_NOT_INTERRUPTIBLE"
        palette(f,f.data.locked and "locked" or f.data.channel and "channel" or "cast")
    else Casts.Sync(unit) end
end
function Casts.Render(f,now)
    local cfg=QUI.db.castbars[f.unit]
    if not cfg.enabled then f:Hide();return false end
    if Casts.preview or (QUI.Movers.unlocked and not f.data and not f.hold) then
        f:Show();f:SetAlpha(Casts.preview and 1 or .65)
        local pct=Casts.preview and (now%2.5)/2.5 or .45
        palette(f,f.unit=="focus" and "locked" or f.unit=="target" and "channel" or "cast")
        f.body.bar:SetValue(pct*100,true);f.body.label:SetText(labels[f.unit]);f.body.timer:SetText(cfg.timer and "1.4" or "")
        f.icon:SetTexture("Interface\\Icons\\Spell_Nature_Lightning")
        if f.spark then
            local bw=f.body.bar.fullWidth or 0
            f.spark:ClearAllPoints();f.spark:SetPoint("CENTER",f.body.bar,"LEFT",bw*pct,0);f.spark:Show()
        end
        return true
    end
    if not cfg.fadeOnHover then f:SetAlpha(1) end
    if f.hold then if now>=f.hold then f.hold=nil;f:Hide();return false end;return true end
    local data=f.data
    if not data then f:Hide();return false end
    if UnitGUID(f.unit)~=data.guid then f.data=nil;f:Hide();return false end
    local duration=data.finish-data.start
    local left=math.max(0,data.finish-now)
    if left<=0 then finish(f,false);return true end
    local pct=math.max(0,math.min(1,data.channel and left/duration or (now-data.start)/duration))
    f.body.bar:SetValue(pct*100,true)
    if f.spark then
        local bw=f.body.bar.fullWidth or 0
        f.spark:ClearAllPoints();f.spark:SetPoint("CENTER",f.body.bar,"LEFT",bw*pct,0);f.spark:Show()
    end
    if cfg.timer then f.body.timer:SetFormattedText("%.1f",left) else f.body.timer:SetText("") end
    return true
end
function Casts.SuppressStock()
    for _,pair in ipairs({{CastingBarFrame,"player"},{TargetFrameSpellBar,"target"},{FocusFrameSpellBar,"focus"},{PetCastingBarFrame,"pet"}}) do
        local frame,unit=pair[1],pair[2]
        if frame then
            if not Casts.originals[frame] then Casts.originals[frame]=frame:GetParent() end
            frame:SetParent(QUI.db.castbars[unit].enabled and Casts.hidden or Casts.originals[frame])
        end
    end
end
function Casts.Reposition(unit)
    local f=Casts.frames[unit];if not f or not QUI.db then return end
    local cfg=QUI.db.castbars[unit]
    local anchor=QUI.UnitFrames and QUI.UnitFrames.roots and QUI.UnitFrames.roots[unit]
    local extraY=unit=="player" and QUI.UnitFrames.ClassPowerHeight and QUI.UnitFrames.ClassPowerHeight() or 0
    f:ClearAllPoints()
    if cfg.attach and anchor then f:SetPoint("TOPLEFT",anchor,"BOTTOMLEFT",0,-8-extraY)
    else
        f:SetPoint("CENTER",UIParent,"CENTER",0,unit=="player" and -250 or unit=="target" and -290 or unit=="focus" and -330 or -370)
        QUI.Movers.Position("cast_"..unit,f)
    end
end
function Casts.Refresh()
    Casts.SuppressStock()
    for _,unit in ipairs(units) do
        local f=Casts.frames[unit];local cfg=QUI.db.castbars[unit]
        local anchor=QUI.UnitFrames.roots[unit]
        local width=cfg.attach and anchor and anchor:GetWidth() or cfg.width
        f:SetSize(width,cfg.height)
        Casts.Reposition(unit)
        local offset=cfg.icon and cfg.height+5 or 0
        f.iconBox:SetSize(cfg.height,cfg.height)
        if cfg.icon then f.iconBox:Show() else f.iconBox:Hide() end
        f.body:ClearAllPoints();f.body:SetPoint("TOPLEFT",f,"TOPLEFT",offset,0)
        f.body:Layout(math.max(40,width-offset),cfg.height,cfg.border,cfg.fontSize)
        if f.spark then f.spark:SetSize(3,math.max(4,cfg.height-2*(cfg.border+1))) end
        Casts.Sync(unit);Casts.Render(f,GetTime())
    end
    wakeRunner()
end
function Casts.SetPreview(enabled)
    Casts.preview=enabled and not InCombatLockdown()
    for unit,f in pairs(Casts.frames) do if not Casts.preview then Casts.Sync(unit) end;Casts.Render(f,GetTime()) end
    if Casts.preview then wakeRunner() end
end
function Casts.Build()
    Casts.hidden=CreateFrame("Frame",nil,UIParent);Casts.hidden:Hide()
    for _,unit in ipairs(units) do
        local key=unit
        local f=CreateFrame("Frame",nil,UIParent);f.unit=unit;f:EnableMouse(false)
        f.body=QUI.Style.ProgressPanel(f)
        f.spark=f.body.over:CreateTexture(nil,"ARTWORK")
        f.spark:SetTexture(QUI.Style.white);f.spark:SetBlendMode("ADD")
        f.spark:SetVertexColor(1,1,1,.65);f.spark:Hide()
        f.iconBox=CreateFrame("Frame",nil,f);f.iconBox:EnableMouse(false);f.iconBox:SetPoint("TOPLEFT",f,"TOPLEFT")
        QUI.Style.Shell(f.iconBox,1,3)
        f.icon=f.iconBox:CreateTexture(nil,"ARTWORK");f.icon:SetPoint("TOPLEFT",f.iconBox,"TOPLEFT",1,-1)
        f.icon:SetPoint("BOTTOMRIGHT",f.iconBox,"BOTTOMRIGHT",-1,1);f.icon:SetTexCoord(.07,.93,.07,.93)
        f:Hide();Casts.frames[unit]=f
        QUI.Movers.Register("cast_"..unit,f,function() return QUI.db.castbars[key] end,
            {label=labels[unit],position=true,onMoved=function(frame) local cfg=QUI.db.castbars[key];if cfg.attach then cfg.width=math.max(80,math.min(800,frame:GetWidth())) end;cfg.attach=false end})
        QUI.Style.RegisterHoverFade("cast_" .. key, {
            hit = { f },
            targets = { f },
            enabled = function() local c = QUI.db and QUI.db.castbars and QUI.db.castbars[key]; return c and c.enabled and c.fadeOnHover end,
            showInCombat = function() local c = QUI.db and QUI.db.castbars and QUI.db.castbars[key]; return c and c.fadeOnHover and c.fadeInCombat end,
            keep = function() return Casts.preview end,
        })
    end
    Casts.runner=CreateFrame("Frame")
    Casts.runner:Hide()
    Casts.runner:SetScript("OnUpdate",function(self)
        local now,active=GetTime(),false
        for _,f in pairs(Casts.frames) do if Casts.Render(f,now) then active=true end end
        if not active then self:Hide() end
    end)
    if type(TargetFrame_CreateSpellbar)=="function" then
        hooksecurefunc("TargetFrame_CreateSpellbar",function() QUI.AfterCombat("stock-casts",Casts.SuppressStock) end)
    end
end
for _,event in ipairs({"UNIT_SPELLCAST_START","UNIT_SPELLCAST_DELAYED","UNIT_SPELLCAST_STOP","UNIT_SPELLCAST_FAILED",
    "UNIT_SPELLCAST_INTERRUPTED","UNIT_SPELLCAST_CHANNEL_START","UNIT_SPELLCAST_CHANNEL_UPDATE","UNIT_SPELLCAST_CHANNEL_STOP",
    "UNIT_SPELLCAST_INTERRUPTIBLE","UNIT_SPELLCAST_NOT_INTERRUPTIBLE"}) do QUI.On(event,Casts.Event) end
QUI.On("PLAYER_TARGET_CHANGED",function() if QUI.ready then Casts.Sync("target",true) end end)
QUI.On("PLAYER_FOCUS_CHANGED",function() if QUI.ready then Casts.Sync("focus",true) end end)
QUI.On("UNIT_PET",function(_,unit) if QUI.ready and unit=="player" then Casts.Sync("pet",true) end end)
QUI.On("PLAYER_REGEN_DISABLED",function() Casts.SetPreview(false) end)
QUI.RegisterModule("CastBars",Casts)
