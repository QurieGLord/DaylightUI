local _, QUI = ...
local Movers = { entries = {}, unlocked = false }
QUI.Movers = Movers
local names={player="Игрок",target="Цель",targettarget="Цель цели",pet="Питомец",focus="Фокус",party="Группа",raid="Рейд"}

local function points(frame)
    local result={};for i=1,frame:GetNumPoints() do result[i]={frame:GetPoint(i)} end;return result
end
local function restorePoints(frame,saved)
    frame:ClearAllPoints();for _,point in ipairs(saved) do frame:SetPoint(unpack(point)) end
end
local function position(entry)
    if entry.options.position then
        local value=QUI.db.layout[entry.key]
        if not value then value={};QUI.db.layout[entry.key]=value end
        return value
    end
    return entry.config()
end
local function center(frame,x,y)
    local ratio=UIParent:GetEffectiveScale()/frame:GetEffectiveScale()
    frame:ClearAllPoints();frame:SetPoint("CENTER",UIParent,"CENTER",x*ratio,y*ratio)
end
function Movers.Position(key,frame)
    local entry=Movers.entries[key]
    local cfg=QUI.db.layout[key]
    if cfg and cfg.x and cfg.y then
        center(frame,cfg.x,cfg.y)
        if entry then entry.positionApplied=true end
    elseif entry and entry.positionApplied and entry.options.restore then
        restorePoints(frame,entry.originalPoints);entry.positionApplied=false
    end
end
local function labelText(entry, showCoords)
    local base = entry.options.label or names[entry.key] or entry.key
    if not showCoords then return base end
    local cfg = entry.options.position and QUI.db.layout[entry.key] or entry.config()
    local x, y = cfg and cfg.x, cfg and cfg.y
    if not x or not y then
        local fx, fy = entry.frame:GetCenter()
        local px, py = UIParent:GetCenter()
        local ratio = entry.frame:GetEffectiveScale() / UIParent:GetEffectiveScale()
        if fx and px then x, y = fx * ratio - px, fy * ratio - py end
    end
    if x and y then return string.format("%s  (%d, %d)", base, math.floor(x + 0.5), math.floor(y + 0.5)) end
    return base
end
local function nudge(entry, dx, dy)
    if InCombatLockdown() then return end
    local cfg = position(entry)
    if not cfg.x or not cfg.y then
        local fx, fy = entry.frame:GetCenter()
        local px, py = UIParent:GetCenter()
        local ratio = entry.frame:GetEffectiveScale() / UIParent:GetEffectiveScale()
        cfg.x = fx and px and (fx * ratio - px) or 0
        cfg.y = fy and py and (fy * ratio - py) or 0
    end
    cfg.x = math.floor(cfg.x + dx + 0.5)
    cfg.y = math.floor(cfg.y + dy + 0.5)
    center(entry.frame, cfg.x, cfg.y)
    entry.handle.text:SetText(labelText(entry, true))
    if entry.options.onMoved then QUI.Call(entry.options.onMoved, entry.frame) end
    Movers.Refresh()
end
local function resetOne(entry)
    if InCombatLockdown() then return end
    if entry.options.position then
        QUI.db.layout[entry.key] = nil
    else
        local def = QUI.DB.defaults.units[entry.key]
        if def then local cfg = entry.config(); cfg.x, cfg.y = def.x, def.y end
    end
    QUI.Print("Сброшена позиция: " .. (entry.options.label or names[entry.key] or entry.key))
    QUI.Refresh()
end
local function saveDrag(entry)
    local cx,cy=GetCursorPosition()
    local scale=UIParent:GetEffectiveScale()
    local px,py=UIParent:GetCenter()
    if not cx or not px then return end
    local x=cx/scale-px+entry.cursorOffsetX
    local y=cy/scale-py+entry.cursorOffsetY
    local ratio=entry.frame:GetEffectiveScale()/scale
    local halfW,halfH=entry.frame:GetWidth()*ratio/2,entry.frame:GetHeight()*ratio/2
    local g=QUI.db.general
    local step=g.sticky and g.grid or QUI.Style.Pixel(UIParent)
    -- Align the visible left/top edges, so differently sized blocks can share
    -- the same grid lines. The handle remains anchored to the real block.
    local radius=math.max(4,math.min(step,12))
    entry.snapCenterX=g.sticky and math.abs(x)<=radius*(entry.snapCenterX and 1.5 or 1)
    entry.snapCenterY=g.sticky and math.abs(y)<=radius*(entry.snapCenterY and 1.5 or 1)
    x=entry.snapCenterX and 0 or math.floor((x-halfW)/step+.5)*step+halfW
    y=entry.snapCenterY and 0 or math.floor((y+halfH)/step+.5)*step-halfH
    local limitX=math.max(0,UIParent:GetWidth()/2-halfW)
    local limitY=math.max(0,UIParent:GetHeight()/2-halfH)
    x=math.max(-limitX,math.min(limitX,x));y=math.max(-limitY,math.min(limitY,y))
    local cfg=position(entry);cfg.x,cfg.y=x,y
    center(entry.frame,x,y)
    entry.handle.text:SetText(labelText(entry,true))
    local c=QUI.db.general.accent
    Movers.centerX:SetVertexColor(entry.snapCenterX and c[1] or .9,entry.snapCenterX and c[2] or .88,entry.snapCenterX and c[3] or 1,entry.snapCenterX and 1 or .6)
    Movers.centerY:SetVertexColor(entry.snapCenterY and c[1] or .9,entry.snapCenterY and c[2] or .88,entry.snapCenterY and c[3] or 1,entry.snapCenterY and 1 or .6)
    if g.sticky then
        local w,h=UIParent:GetWidth(),UIParent:GetHeight()
        Movers.guideX:ClearAllPoints();Movers.guideX:SetPoint("BOTTOMLEFT",UIParent,"CENTER",entry.snapCenterX and 0 or x-halfW,-h/2)
        Movers.guideX:SetSize(QUI.Style.Pixel(UIParent),h);Movers.guideX:Show()
        Movers.guideY:ClearAllPoints();Movers.guideY:SetPoint("BOTTOMLEFT",UIParent,"CENTER",-w/2,entry.snapCenterY and 0 or y+halfH)
        Movers.guideY:SetSize(w,QUI.Style.Pixel(UIParent));Movers.guideY:Show()
    end
end
function Movers.DrawGrid()
    if not Movers.grid then
        local frame=CreateFrame("Frame",nil,UIParent)
        frame:SetAllPoints(UIParent);frame:SetFrameStrata("BACKGROUND");frame:SetFrameLevel(0);frame:EnableMouse(false)
        Movers.grid=frame;Movers.lines={}
        Movers.guideX=frame:CreateTexture(nil,"OVERLAY");Movers.guideX:SetTexture(QUI.Style.white)
        Movers.guideY=frame:CreateTexture(nil,"OVERLAY");Movers.guideY:SetTexture(QUI.Style.white)
    end
    if not Movers.unlocked then Movers.grid:Hide();if Movers.axes then Movers.axes:Hide() end;return end
    Movers.grid:Show()
    if not Movers.axes then
        Movers.axes=CreateFrame("Frame",nil,UIParent);Movers.axes:SetAllPoints(UIParent);Movers.axes:EnableMouse(false)
        Movers.axes:SetFrameStrata("LOW");Movers.axes:SetFrameLevel(0)
        Movers.centerX=Movers.axes:CreateTexture(nil,"OVERLAY");Movers.centerX:SetTexture(QUI.Style.white)
        Movers.centerY=Movers.axes:CreateTexture(nil,"OVERLAY");Movers.centerY:SetTexture(QUI.Style.white)
    end
    Movers.axes:Show()
    local w,h=UIParent:GetWidth(),UIParent:GetHeight()
    local pixel=QUI.Style.Pixel(UIParent)
    Movers.centerX:ClearAllPoints();Movers.centerX:SetPoint("BOTTOM",UIParent,"BOTTOM",0,0);Movers.centerX:SetSize(pixel,h)
    Movers.centerY:ClearAllPoints();Movers.centerY:SetPoint("LEFT",UIParent,"LEFT",0,0);Movers.centerY:SetSize(w,pixel)
    Movers.centerX:SetVertexColor(.9,.88,1,.6);Movers.centerY:SetVertexColor(.9,.88,1,.6)
    local step=QUI.db.general.grid
    -- Cap grid density so small snap steps (e.g. 4px) don't spawn 1000+ textures.
    local drawStep=step
    while (w/drawStep + h/drawStep) > 180 do drawStep=drawStep*2 end
    local c=QUI.db.general.accent
    Movers.guideX:SetVertexColor(c[1],c[2],c[3],.65);Movers.guideY:SetVertexColor(c[1],c[2],c[3],.65)
    if not Movers.activeEntry then Movers.guideX:Hide();Movers.guideY:Hide() end
    local index=0
    local function line(vertical,offset)
        index=index+1
        local texture=Movers.lines[index]
        if not texture then texture=Movers.grid:CreateTexture(nil,"BACKGROUND");texture:SetTexture(QUI.Style.white);Movers.lines[index]=texture end
        texture:ClearAllPoints()
        local major=math.abs(offset/drawStep)%4==0
        texture:SetVertexColor(c[1],c[2],c[3],offset==0 and .24 or major and .14 or .065)
        texture:SetPoint("BOTTOMLEFT",UIParent,"BOTTOMLEFT",vertical and w/2+offset or 0,vertical and 0 or h/2+offset)
        texture:SetSize(vertical and QUI.Style.Pixel(UIParent) or w,vertical and h or QUI.Style.Pixel(UIParent));texture:Show()
    end
    for offset=0,w/2,drawStep do line(true,offset);if offset>0 then line(true,-offset) end end
    for offset=0,h/2,drawStep do line(false,offset);if offset>0 then line(false,-offset) end end
    for i=index+1,#Movers.lines do Movers.lines[i]:Hide() end
end
function Movers.Register(key, frame, config, options)
    if Movers.entries[key] then
        local entry=Movers.entries[key]
        if entry.frame~=frame then entry.frame=frame;entry.originalPoints=points(frame) end
        entry.config=config;entry.options=options or entry.options
        entry.handle.text:SetText(entry.options.label or names[key] or key)
        return entry
    end
    options=options or {}
    local handle=CreateFrame("Button",nil,UIParent)
    handle:SetFrameStrata("TOOLTIP");handle:SetFrameLevel(100)
    handle:EnableMouse(true);handle:EnableMouseWheel(true);handle:RegisterForDrag("LeftButton");handle:RegisterForClicks("RightButtonUp")
    handle.quiBackground={0.045,0.045,0.065,0.06}
    QUI.Style.Shell(handle,1,5)
    handle.text=QUI.Style.Text(handle,11,"CENTER")
    handle.text:SetPoint("BOTTOMLEFT",handle,"TOPLEFT",0,4);handle.text:SetText(options.label or names[key] or key)
    local entry={key=key,frame=frame,handle=handle,config=config,options=options,originalPoints=points(frame)}
    Movers.entries[key]=entry
    handle:SetScript("OnEnter",function(self)
        local c=QUI.db.general.accent
        self.quiBorderTint={c[1],c[2],c[3],.85};self.quiBackground={c[1],c[2],c[3],.12};QUI.Style.Paint(self)
        self.text:SetText(labelText(entry,true))
    end)
    handle:SetScript("OnLeave",function(self)
        if not entry.dragging then
            self.quiBorderTint=nil;self.quiBackground={0.045,0.045,0.065,0.06};QUI.Style.Paint(self)
            self.text:SetText(labelText(entry,false))
        end
    end)
    handle:SetScript("OnClick",function(_,btn) if btn=="RightButton" then resetOne(entry) end end)
    handle:SetScript("OnMouseWheel",function(_,delta)
        local step=IsControlKeyDown() and 5 or 1
        if IsShiftKeyDown() then nudge(entry,delta*step,0) else nudge(entry,0,delta*step) end
    end)
    handle:SetScript("OnDragStart",function(self)
        if InCombatLockdown() then return end
        local x,y=entry.frame:GetCenter();local px,py=UIParent:GetCenter()
        local cx,cy=GetCursorPosition()
        if not x or not px or not cx then return end
        local scale=UIParent:GetEffectiveScale()
        local ratio=entry.frame:GetEffectiveScale()/scale
        entry.cursorOffsetX=x*ratio-px-(cx/scale-px)
        entry.cursorOffsetY=y*ratio-py-(cy/scale-py)
        entry.snapCenterX=nil;entry.snapCenterY=nil;entry.dragging=true;Movers.activeEntry=entry
        local c=QUI.db.general.accent
        self.quiBorderTint={c[1],c[2],c[3],QUI.db.general.sticky and .85 or .45};QUI.Style.Paint(self)
        self:SetScript("OnUpdate",function() if not InCombatLockdown() then saveDrag(entry) end end)
    end)
    handle:SetScript("OnDragStop",function(self)
        self:SetScript("OnUpdate",nil)
        if entry.dragging and not InCombatLockdown() then saveDrag(entry) end
        entry.dragging=false;Movers.activeEntry=nil;self.quiBorderTint=nil
        if entry.options.onMoved then QUI.Call(entry.options.onMoved,entry.frame) end
        QUI.Refresh()
    end)
    handle:Hide()
    return entry
end
function Movers.Refresh()
    if not QUI.db or InCombatLockdown() then return end
    for _,entry in pairs(Movers.entries) do
        local frame,handle=entry.frame,entry.handle
        if entry.options.autoPosition then Movers.Position(entry.key,frame) end
        local active=entry.config().enabled~=false and (not entry.options.active or entry.options.active())
        if not entry.dragging then
            handle:ClearAllPoints();handle:SetPoint("CENTER",frame,"CENTER")
            local ratio=frame:GetEffectiveScale()/UIParent:GetEffectiveScale()
            handle:SetSize(math.max(24,frame:GetWidth()*ratio),math.max(24,frame:GetHeight()*ratio))
            local top=handle:GetTop()
            handle.text:ClearAllPoints()
            if top and UIParent:GetHeight() and top > UIParent:GetHeight() - 28 then
                handle.text:SetPoint("TOPLEFT",handle,"BOTTOMLEFT",0,-4)
            else
                handle.text:SetPoint("BOTTOMLEFT",handle,"TOPLEFT",0,4)
            end
        end
        if Movers.unlocked and active then
            handle:Show()
        else handle:Hide() end
    end
    Movers.DrawGrid()
    if Movers.done then if Movers.unlocked then Movers.done:Show() else Movers.done:Hide() end end
end
function Movers.SetUnlocked(unlocked)
    QUI.AfterCombat("unlock",function()
        if not Movers.done then
            Movers.done=QUI.Style.Button(UIParent,"Готово · ЛКМ двигать · Колесо 1px (Shift X / Ctrl 5px) · ПКМ сброс",460,function() Movers.returnToOptions=true;Movers.SetUnlocked(false) end)
            Movers.done:SetPoint("TOP",UIParent,"TOP",0,-20);Movers.done:SetFrameStrata("TOOLTIP");Movers.done:SetFrameLevel(110);QUI.Style.PaintButton(Movers.done)
        end
        if unlocked and not Movers.unlocked then
            local options=QUI.Options.frame
            Movers.returnToOptions=options and options:IsShown() or false
            if options then options:Hide() end
        end
        Movers.unlocked=unlocked
        if not unlocked then
            Movers.activeEntry=nil
            for _,entry in pairs(Movers.entries) do
                if entry.dragging then saveDrag(entry) end
                entry.handle:SetScript("OnUpdate",nil);entry.dragging=false;entry.handle.quiBorderTint=nil
            end
        end
        if QUI.Arena and QUI.Arena.OnMoverToggle then QUI.Arena.OnMoverToggle(unlocked) end
        Movers.Refresh()
        if QUI.Style and QUI.Style.RefreshHoverFade then QUI.Style.RefreshHoverFade() end
        if QUI.Options then QUI.Options.RefreshTheme() end
        if not unlocked and Movers.returnToOptions then
            Movers.returnToOptions=false;QUI.Options.Open()
        end
    end)
end
function Movers.Build()
    local tracker=_G.WatchFrame or _G.QuestWatchFrame
    if tracker then
        Movers.Register("quests",tracker,function() return QUI.db.general end,
            {label="Задания и достижения",position=true,restore=true,autoPosition=true,active=function() return tracker:IsShown() end})
        QUI.Style.RegisterHoverFade("quest_tracker", {
            hit = { tracker },
            targets = { tracker },
            enabled = function() return QUI.db and QUI.db.quests and QUI.db.quests.fadeTracker end,
            showInCombat = function() return QUI.db and QUI.db.quests and QUI.db.quests.fadeTrackerCombat end,
        })
        if type(UIParent_ManageFramePositions)=="function" then
            hooksecurefunc("UIParent_ManageFramePositions",function()
                if InCombatLockdown() or not QUI.db or not QUI.db.layout or not QUI.db.layout.quests then return end
                Movers.Position("quests",tracker)
                if tracker:GetHeight() > UIParent:GetHeight() * 0.72 then
                    tracker:SetHeight(math.floor(UIParent:GetHeight() * 0.72))
                end
            end)
        end
    end
end
function Movers.Reset()
    QUI.db.layout={}
    for key,cfg in pairs(QUI.db.units) do
        local default=QUI.DB.defaults.units[key]
        if default then cfg.x,cfg.y=default.x,default.y end
    end
    QUI.Refresh()
end
QUI.On("PLAYER_REGEN_DISABLED",function()
    Movers.unlocked=false;Movers.activeEntry=nil
    for _,entry in pairs(Movers.entries) do
        entry.handle:SetScript("OnUpdate",nil);entry.dragging=false;entry.handle:Hide()
    end
    if Movers.done then Movers.done:Hide() end
    if Movers.grid then Movers.grid:Hide() end
    if Movers.axes then Movers.axes:Hide() end
    if Movers.returnToOptions then
        Movers.returnToOptions=false
        QUI.AfterCombat("mover-menu",QUI.Options.Open)
    end
    if QUI.Options then QUI.Options.RefreshTheme() end
end)
