local _,QUI=...
local Plates={records={},preview=false,marks={}}
QUI.Nameplates=Plates
local signature="Interface\\TargetingFrame\\UI-TargetingFrame-Flash"
local function conflict() return _G.TidyPlates or _G.KuiNameplates end
local function shortName(n)
    if not n or n=="" then return "" end
    local s=n:gsub("|c%x%x%x%x%x%x%x%x",""):gsub("|r",""):gsub("^%s+",""):gsub("%s+$","")
    return s:match("^([^%-]+)") or s
end
local function recordUnitMark(unit,out)
    if not UnitExists(unit) then return end
    local idx=GetRaidTargetIndex(unit)
    if idx and idx>=1 and idx<=8 then
        local nm=UnitName(unit)
        if nm and nm~="" then
            out[nm]=idx
            out[shortName(nm)]=idx
        end
    end
end
function Plates.RefreshMarks()
    local out={}
    recordUnitMark("target",out)
    recordUnitMark("focus",out)
    recordUnitMark("mouseover",out)
    for i=1,5 do
        recordUnitMark("arena"..i,out)
        recordUnitMark("arena"..i.."pet",out)
    end
    local numRaid=GetNumRaidMembers and GetNumRaidMembers() or 0
    if numRaid and numRaid>0 then
        for i=1,math.min(40,numRaid) do
            local u="raid"..i
            recordUnitMark(u,out)
            recordUnitMark(u.."target",out)
        end
    else
        local numParty=GetNumPartyMembers and GetNumPartyMembers() or 0
        for i=1,math.min(4,numParty) do
            local u="party"..i
            recordUnitMark(u,out)
            recordUnitMark(u.."target",out)
        end
    end
    Plates.marks=out
end
local function originalOwner(source)
    local vp=_G._VirtualPlates
    if vp and vp.Plates then for original,visual in pairs(vp.Plates) do if visual==source then return original end end end
    return source
end
local function restore(p)
    for object,alpha in pairs(p.originalAlpha) do object:SetAlpha(alpha) end
    if p.highlightTex and p.origHighlightTex then p.highlightTex:SetTexture(p.origHighlightTex) end
    p.view:Hide();QUI.Style.animated[p.body.bar]=nil
end
local function hideNative(p)
    for object in pairs(p.originalAlpha) do if object:GetAlpha()~=0 then object:SetAlpha(0) end end
    if p.highlightTex and p.highlightTex:GetTexture() then p.highlightTex:SetTexture(nil) end
end
function Plates.Layout(p)
    local cfg=QUI.db.nameplates
    p.view:SetScale(cfg.scale);p.view:SetSize(cfg.width,cfg.height)
    p.view:ClearAllPoints();p.view:SetPoint("CENTER",p.owner,"CENTER",0,cfg.offsetY)
    p.threatSignature=nil;p.hoverSignature=nil;p.appliedBorder=cfg.border
    p.body:Layout(cfg.width,cfg.height,cfg.border,math.max(8,cfg.fontSize-2))
    p.name:SetWidth(cfg.width+40);p.name:SetHeight(cfg.fontSize+3)
    QUI.Style.SetTextSize(p.name,cfg.fontSize)
    p.cast:Layout(cfg.width,cfg.castHeight,cfg.border,math.min(10,cfg.fontSize-1))
    p.cast:ClearAllPoints();p.cast:SetPoint("TOP",p.name,"BOTTOM",0,-3)
    p.castIconBox:SetSize(cfg.castHeight,cfg.castHeight)
    p.elite:SetSize(cfg.height*2.2,cfg.height*2.2)
end
function Plates.Update(p,instant)
    local cfg=QUI.db.nameplates
    if not cfg.enabled or (conflict() and not p.sample) then restore(p);return end
    if not p.source:IsVisible() or not p.health:IsShown() then p.view:Hide();return end
    p.view:Show();hideNative(p)
    local name=(p.regions[7]:GetText() or ""):gsub("|c%x%x%x%x%x%x%x%x",""):gsub("|r","")
    if p.lastName~=name then p.lastName=name;p.name:SetText(name);instant=true end
    local nr,ng,nb=p.regions[7]:GetTextColor()
    local lr,lg,lb=p.regions[8]:GetTextColor();p.body.label:SetTextColor(lr,lg,lb,1)
    local low,high=p.health:GetMinMaxValues()
    local percent=math.max(0,math.min(100,100*(p.health:GetValue()-low)/math.max(.001,high-low)))
    local r,g,b=p.health:GetStatusBarColor();r,g,b=QUI.Style.Soften(r,g,b)
    p.body.bar:SetColors({r*.45,g*.45,b*.45},{r,g,b});p.body.bar:SetValue(percent,instant)
    p.body.timer:SetText(cfg.healthText and math.floor(percent+.5).."%" or "")
    p.body.label:SetText(cfg.level and (p.regions[9]:IsShown() and "??" or p.regions[8]:GetText() or "") or "")
    if cfg.markers then
        if p.regions[10] and p.regions[10]:IsShown() then
            p.marker:SetTexCoord(p.regions[10]:GetTexCoord());p.marker:Show()
        else
            local idx=Plates.marks[name] or Plates.marks[shortName(name)]
            if idx and idx>=1 and idx<=8 and SetRaidTargetIconTexture then
                SetRaidTargetIconTexture(p.marker,idx);p.marker:Show()
            else
                p.marker:Hide()
            end
        end
    else p.marker:Hide() end
    if cfg.elite and p.regions[11]:IsShown() then p.elite:Show() else p.elite:Hide() end
    if cfg.casts and p.nativeCast:IsShown() then
        p.cast:Show();p.castIconBox:Show()
        local min,max=p.nativeCast:GetMinMaxValues()
        local fraction=math.max(0,math.min(100,100*(p.nativeCast:GetValue()-min)/math.max(.001,max-min)))
        local locked=p.regions[4]:IsShown()
        p.cast.bar:SetColors(locked and {.18,.20,.24} or {.35,.23,.07},locked and {.5,.54,.6} or {.94,.75,.34})
        p.cast.bar:SetValue(fraction,true)
        -- Legacy plates expose icon/progress/shield, not a reliable unit token
        -- or spell name. Never borrow another creature's target/mouseover cast.
        p.cast.label:SetText(locked and "Не прерывается" or "Применение")
        p.cast.timer:SetText("");p.castIcon:SetTexture(p.regions[5]:GetTexture())
    else p.cast:Hide();p.castIconBox:Hide() end
    local hovered=p.highlightTex and p.highlightTex:IsShown() and true or false
    p.body:SetHover(hovered)
    -- The client pulses its combat name/glow. Read them only as signals;
    -- keep our name neutral and debounce the quiet, fixed health-bar rim.
    local now=GetTime()
    if cfg.threat and ((nr>.5 and ng<.5) or p.regions[1]:IsShown()) then p.combatUntil=now+1 end
    local active=cfg.threat and p.combatUntil and now<p.combatUntil or false
    if p.threatSignature~=active or p.hoverSignature~=hovered then
        p.threatSignature=active;p.hoverSignature=hovered
        local accent=QUI.db.general.accent
        p.body.quiBorderTint=hovered and {accent[1],accent[2],accent[3]} or (active and {.68,.50,.28} or nil)
        QUI.Style.UnitShell(p.body,p.body:GetWidth(),p.body:GetHeight(),"right",p.appliedBorder+1)
    end
end
function Plates.Adopt(source,sample)
    if Plates.records[source] then return Plates.records[source] end
    local regions={source:GetRegions()}
    if #regions<11 or regions[7]:GetObjectType()~="FontString" or regions[8]:GetObjectType()~="FontString" then return end
    local bars={}
    for _,child in ipairs({source:GetChildren()}) do if child:GetObjectType()=="StatusBar" then bars[#bars+1]=child end end
    if #bars<2 then return end
    local healthTexture,castTexture=bars[1]:GetStatusBarTexture(),bars[2]:GetStatusBarTexture()
    if not healthTexture or not castTexture then return end
    local highlightTex=regions[6]
    for _,r in ipairs(regions) do
        if r:GetObjectType()=="Texture" and r.GetDrawLayer and r:GetDrawLayer()=="HIGHLIGHT" then
            highlightTex=r;break
        end
    end
    local p={source=source,owner=originalOwner(source),regions=regions,health=bars[1],nativeCast=bars[2],
        highlightTex=highlightTex,origHighlightTex=highlightTex and highlightTex:GetTexture() or nil,
        originalAlpha={},sample=sample}
    for _,object in ipairs(regions) do p.originalAlpha[object]=object:GetAlpha() end
    p.originalAlpha[healthTexture]=healthTexture:GetAlpha()
    p.originalAlpha[castTexture]=castTexture:GetAlpha()
    hideNative(p)
    p.view=CreateFrame("Frame",nil,p.owner);p.view:EnableMouse(false);p.view:SetFrameLevel(p.owner:GetFrameLevel()+4)
    p.body=QUI.Style.ProgressPanel(p.view);p.body:SetPoint("TOPLEFT",p.view,"TOPLEFT")
    p.name=QUI.Style.Text(p.body.over,12,"CENTER");p.name:SetPoint("TOP",p.body,"BOTTOM",0,-2);p.name:SetTextColor(.93,.92,.90,1)
    p.cast=QUI.Style.ProgressPanel(p.view)
    p.castIconBox=CreateFrame("Frame",nil,p.view);p.castIconBox:EnableMouse(false)
    p.castIconBox:SetPoint("RIGHT",p.cast,"LEFT",-4,0);QUI.Style.Shell(p.castIconBox,1,3)
    p.castIcon=p.castIconBox:CreateTexture(nil,"ARTWORK")
    p.castIcon:SetPoint("TOPLEFT",p.castIconBox,"TOPLEFT",1,-1);p.castIcon:SetPoint("BOTTOMRIGHT",p.castIconBox,"BOTTOMRIGHT",-1,1)
    p.castIcon:SetTexCoord(.07,.93,.07,.93)
    p.marker=p.body.over:CreateTexture(nil,"OVERLAY");p.marker:SetTexture("Interface\\TargetingFrame\\UI-RaidTargetingIcons")
    p.marker:SetSize(20,20);p.marker:SetPoint("BOTTOM",p.body,"TOP",0,4)
    p.elite=p.body.over:CreateTexture(nil,"OVERLAY");p.elite:SetTexture(QUI.media.."plate-dragon.tga")
    p.elite:SetPoint("CENTER",p.body,"RIGHT",3,2)
    Plates.records[source]=p
    local function shown()
        p.pendingShow=true;p.combatUntil=nil;p.lastName=nil
        Plates.Update(p,true)
    end
    source:HookScript("OnShow",shown)
    p.health:HookScript("OnShow",shown)
    local function hidden()
        p.view:Hide();p.pendingShow=nil;p.combatUntil=nil;QUI.Style.animated[p.body.bar]=nil
    end
    source:HookScript("OnHide",hidden)
    p.health:HookScript("OnHide",hidden)
    -- A pooled plate's C-side visuals may reset after OnShow. This child's
    -- update runs after the native bars, before drawing the visible plate.
    p.view:SetScript("OnUpdate",function()
        if QUI.db.nameplates.enabled and not conflict() then hideNative(p) end
    end)
    Plates.Layout(p);Plates.Update(p,true)
    return p
end
function Plates.Scan()
    if not WorldFrame or conflict() or not QUI.db.nameplates.enabled then return end
    for _,frame in ipairs({WorldFrame:GetChildren()}) do
        if not Plates.records[frame] then
            local region=frame:GetRegions()
            if region and region:GetObjectType()=="Texture" and region:GetTexture()==signature then Plates.Adopt(frame) end
        end
    end
end
function Plates.PreRender()
    if not QUI.ready or not QUI.db.nameplates.enabled or conflict() then return end
    local count=WorldFrame:GetNumChildren()
    if Plates.worldChildren~=count then
        Plates.worldChildren=count
        -- Retry on the next frame too if a client is still building children.
        Plates.scanFrames=2
    end
    if (Plates.scanFrames or 0)>0 then
        Plates.scanFrames=Plates.scanFrames-1;Plates.Scan()
    end
    for _,p in pairs(Plates.records) do
        if p.pendingShow and p.source:IsVisible() then
            p.pendingShow=nil;p.combatUntil=nil;Plates.Update(p,true)
        end
    end
end
function Plates.Refresh()
    if not Plates.runner then return end
    if not QUI.db.nameplates.enabled and Plates.sample then Plates.preview=false;Plates.sample:Hide() end
    Plates.Scan()
    for _,p in pairs(Plates.records) do Plates.Layout(p);Plates.Update(p,true) end
end
function Plates.SetPreview(enabled)
    Plates.preview=enabled and QUI.db.nameplates.enabled and not InCombatLockdown()
    if not Plates.preview then if Plates.sample then Plates.sample:Hide() end;return end
    if not Plates.sample then
        local source=CreateFrame("Frame","QurieUI335NameplateSample",UIParent);source:EnableMouse(false)
        source:SetSize(110,40);source:SetPoint("CENTER",UIParent,"CENTER",0,100)
        local regions={}
        for i=1,6 do regions[i]=source:CreateTexture(nil,"ARTWORK") end
        regions[1]:SetTexture(signature);regions[1]:Hide()
        for i=7,8 do regions[i]=source:CreateFontString(nil,"OVERLAY") end
        regions[7]:SetText("Неймплейт — образец");regions[8]:SetText("23")
        for i=9,11 do regions[i]=source:CreateTexture(nil,"OVERLAY") end
        regions[9]:Hide();SetRaidTargetIconTexture(regions[10],8)
        local health=CreateFrame("StatusBar",nil,source);health:SetStatusBarTexture(QUI.Style.white)
        health:SetMinMaxValues(0,100);health:SetValue(72);health:SetStatusBarColor(.85,.25,.18)
        local cast=CreateFrame("StatusBar",nil,source);cast:SetStatusBarTexture(QUI.Style.white)
        cast:SetMinMaxValues(0,100);cast:SetValue(65);cast:SetStatusBarColor(1,.7,0)
        regions[4]:Hide();regions[5]:SetTexture("Interface\\Icons\\Spell_Nature_Lightning")
        Plates.sample=source;Plates.Adopt(source,true)
    end
    if Plates.preview then Plates.sample:Show();Plates.Update(Plates.records[Plates.sample],true) else Plates.sample:Hide() end
end
function Plates.Build()
    -- Explicit user preference: independent plates, no VirtualPlates scaling.
    -- While its already-loaded wrapper exists, only read it as a data source;
    -- attach our visuals directly to its original native plate instead.
    if _G._VirtualPlates and type(DisableAddOn)=="function" then DisableAddOn("!!!_VirtualPlates") end
    WorldFrame:HookScript("OnUpdate",function() QUI.Call(Plates.PreRender) end)
    Plates.runner=CreateFrame("Frame")
    local scan,update,marks=0,0,0
    Plates.runner:SetScript("OnUpdate",function(_,elapsed)
        if not QUI.db.nameplates.enabled or conflict() then return end
        scan=scan+elapsed;update=update+elapsed;marks=marks+elapsed
        if scan>=.25 then scan=0;Plates.Scan() end
        if marks>=.20 then marks=0;Plates.RefreshMarks() end
        if update>=.05 then
            update=0;for _,p in pairs(Plates.records) do
                if p.source:IsVisible() then Plates.Update(p) end
            end
        end
    end)
    Plates.RefreshMarks()
end
QUI.On("RAID_TARGET_UPDATE",function()
    if QUI.ready and Plates.runner then
        Plates.RefreshMarks()
        for _,p in pairs(Plates.records) do if p.source:IsVisible() then Plates.Update(p) end end
    end
end)
QUI.On("PLAYER_TARGET_CHANGED",function() if QUI.ready and Plates.runner then Plates.RefreshMarks() end end)
QUI.On("PLAYER_FOCUS_CHANGED",function() if QUI.ready and Plates.runner then Plates.RefreshMarks() end end)
QUI.On("ARENA_OPPONENT_UPDATE",function() if QUI.ready and Plates.runner then Plates.RefreshMarks() end end)
QUI.On("ADDON_LOADED",function() if QUI.ready and Plates.runner then QUI.AfterCombat("plates-refresh",Plates.Refresh) end end)
QUI.On("PLAYER_REGEN_DISABLED",function() if Plates.sample then Plates.SetPreview(false) end end)
QUI.RegisterModule("Nameplates",Plates)
