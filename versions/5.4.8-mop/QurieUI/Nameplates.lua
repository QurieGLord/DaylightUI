local _,QUI=...
local Plates={records={},preview=false,marks={}}
QUI.Nameplates=Plates
local function conflict() return _G.TidyPlates or _G.KuiNameplates or _G.Plater end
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
    local numRaid=GetNumGroupMembers and IsInRaid and IsInRaid() and GetNumGroupMembers() or (GetNumRaidMembers and GetNumRaidMembers() or 0)
    if numRaid and numRaid>0 then
        for i=1,math.min(40,numRaid) do
            local u="raid"..i
            recordUnitMark(u,out)
            recordUnitMark(u.."target",out)
        end
    else
        local numParty=GetNumSubgroupMembers and GetNumSubgroupMembers() or (GetNumPartyMembers and GetNumPartyMembers() or 0)
        for i=1,math.min(4,numParty) do
            local u="party"..i
            recordUnitMark(u,out)
            recordUnitMark(u.."target",out)
        end
    end
    Plates.marks=out
end
local function scanTextureRoles(p)
    local containers={p.barFrame,p.nameFrame,p.source}
    for _,frame in ipairs(containers) do
        if frame and frame.GetRegions then
            for _,r in ipairs({frame:GetRegions()}) do
                if r and r.GetObjectType and r:GetObjectType()=="Texture" then
                    local tex=tostring(r:GetTexture() or ""):lower()
                    if tex~="" then
                        if tex:find("raidtargetingicons",1,true) then
                            p.raidIcon=r;p.raidIconConfirmed=true
                        elseif tex:find("targetingframe%-skull") or tex:find("ui%-targetingframe%-skull") then
                            p.bossIcon=r
                        elseif tex:find("elite") or tex:find("rare") or tex:find("dragon") then
                            p.eliteIcon=r
                        elseif tex:find("targetingframe%-flash") then
                            p.threatGlow=r
                        end
                    end
                end
            end
        end
    end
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
    local anchor=p.health or p.owner
    p.view:SetScale(cfg.scale);p.view:SetSize(cfg.width,cfg.height)
    p.view:ClearAllPoints();p.view:SetPoint("CENTER",anchor,"CENTER",0,cfg.offsetY)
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
    local rawName=p.nameText and p.nameText:GetText() or ""
    local name=rawName:gsub("|c%x%x%x%x%x%x%x%x",""):gsub("|r","")
    if p.lastName~=name then p.lastName=name;p.name:SetText(name);instant=true end
    if p.levelText and p.levelText.GetTextColor then
        local lr,lg,lb=p.levelText:GetTextColor();p.body.label:SetTextColor(lr,lg,lb,1)
    end
    local low,high=p.health:GetMinMaxValues()
    local percent=math.max(0,math.min(100,100*(p.health:GetValue()-low)/math.max(.001,high-low)))
    local r,g,b=p.health:GetStatusBarColor();r,g,b=QUI.Style.Soften(r,g,b)
    p.body.bar:SetColors({r*.45,g*.45,b*.45},{r,g,b});p.body.bar:SetValue(percent,instant)
    p.body.timer:SetText(cfg.healthText and math.floor(percent+.5).."%" or "")
    local bossShown=p.bossIcon and p.bossIcon:IsShown()
    local levelStr=p.levelText and p.levelText:GetText() or ""
    p.body.label:SetText(cfg.level and (bossShown and "??" or levelStr) or "")
    if cfg.markers then
        if not p.raidIconConfirmed then scanTextureRoles(p) end
        local nativeMark=p.raidIcon and p.raidIcon:IsShown() and tostring(p.raidIcon:GetTexture() or ""):lower():find("raidtargetingicons",1,true)
        if nativeMark then
            p.marker:SetTexCoord(p.raidIcon:GetTexCoord());p.marker:Show()
        else
            local idx=Plates.marks[name] or Plates.marks[shortName(name)]
            if idx and idx>=1 and idx<=8 and SetRaidTargetIconTexture then
                SetRaidTargetIconTexture(p.marker,idx);p.marker:Show()
            else
                p.marker:Hide()
            end
        end
    else p.marker:Hide() end
    if cfg.elite and p.eliteIcon and p.eliteIcon:IsShown() then p.elite:Show() else p.elite:Hide() end
    if cfg.casts and p.nativeCast and p.nativeCast:IsShown() then
        p.cast:Show();p.castIconBox:Show()
        local min,max=p.nativeCast:GetMinMaxValues()
        local fraction=math.max(0,math.min(100,100*(p.nativeCast:GetValue()-min)/math.max(.001,max-min)))
        local locked=p.castShield and p.castShield:IsShown()
        p.cast.bar:SetColors(locked and {.18,.20,.24} or {.35,.23,.07},locked and {.5,.54,.6} or {.94,.75,.34})
        p.cast.bar:SetValue(fraction,true)
        local spellName=p.castName and p.castName:GetText()
        if spellName and spellName~="" then p.cast.label:SetText(spellName)
        else p.cast.label:SetText(locked and "Не прерывается" or "Применение") end
        p.cast.timer:SetText("")
        if p.castIconTex then p.castIcon:SetTexture(p.castIconTex:GetTexture()) end
    else p.cast:Hide();p.castIconBox:Hide() end
    local hovered=p.highlightTex and p.highlightTex:IsShown() and true or false
    p.body:SetHover(hovered)
    local now=GetTime()
    local threatShown=p.threatGlow and p.threatGlow:IsShown()
    if cfg.threat and threatShown then p.combatUntil=now+1 end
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
    -- MoP 5.4.8 nameplate hierarchy:
    -- source (NamePlateN) -> barFrame, nameFrame
    -- barFrame -> healthBar, castBar; regions: threatGlow, healthBorder, highlight, levelText, bossIcon, raidIcon, eliteIcon
    -- castBar -> regions: castBarTexture, castBorder, castShield, castIcon, castName (FontString)
    -- nameFrame -> regions: nameText
    local barFrame,nameFrame=source:GetChildren()
    if not barFrame or not nameFrame then return end
    local bars={}
    for _,child in ipairs({barFrame:GetChildren()}) do
        if child:GetObjectType()=="StatusBar" then bars[#bars+1]=child end
    end
    local health,cast=bars[1],bars[2]
    if not health then return end
    local healthTexture=health:GetStatusBarTexture()
    if not healthTexture then return end
    local nameText=nameFrame:GetRegions()
    if not nameText or nameText:GetObjectType()~="FontString" then return end
    local barRegions={barFrame:GetRegions()}
    local function asType(o,kind) return o and o.GetObjectType and o:GetObjectType()==kind and o or nil end
    local threatGlow=asType(barRegions[1],"Texture")
    local highlightTex
    for _,r in ipairs(barRegions) do
        if r:GetObjectType()=="Texture" and r.GetDrawLayer and r:GetDrawLayer()=="HIGHLIGHT" then
            highlightTex=r;break
        end
    end
    if not highlightTex then highlightTex=asType(barRegions[3],"Texture") end
    local levelText=asType(barRegions[4],"FontString")
    local bossIcon=asType(barRegions[5],"Texture")
    local raidIcon=asType(barRegions[6],"Texture")
    local eliteIcon=asType(barRegions[7],"Texture")
    if not levelText then
        for _,r in ipairs(barRegions) do if r:GetObjectType()=="FontString" then levelText=r;break end end
    end
    local castShield,castIconTex,castName
    local castRegions=cast and {cast:GetRegions()} or {}
    local castTexture=cast and cast.GetStatusBarTexture and cast:GetStatusBarTexture()
    for _,r in ipairs(castRegions) do
        local otype=r:GetObjectType()
        if otype=="FontString" then
            castName=r
        elseif otype=="Texture" and r~=castTexture then
            local tex=tostring(r:GetTexture() or "")
            if tex:find("Shield") or tex:find("NoInterrupt") then castShield=r
            elseif not tex:find("Border") and not tex:find("Flash") and not tex:find("Spark") and not tex:find("Overlay") and not tex:find("WHITE8X8") then
                castIconTex=r
            end
        end
    end
    if not castShield then castShield=asType(castRegions[3],"Texture") end
    if not castIconTex then castIconTex=asType(castRegions[4],"Texture") end
    local p={source=source,owner=source,barFrame=barFrame,nameFrame=nameFrame,health=health,nativeCast=cast,nameText=nameText,
        threatGlow=threatGlow,highlightTex=highlightTex,origHighlightTex=highlightTex and highlightTex:GetTexture() or nil,
        levelText=levelText,bossIcon=bossIcon,raidIcon=raidIcon,eliteIcon=eliteIcon,
        castShield=castShield,castIconTex=castIconTex,castName=castName,originalAlpha={},sample=sample}
    scanTextureRoles(p)
    for _,object in ipairs(barRegions) do p.originalAlpha[object]=object:GetAlpha() end
    for _,object in ipairs(castRegions) do p.originalAlpha[object]=object:GetAlpha() end
    for _,object in ipairs({nameFrame:GetRegions()}) do p.originalAlpha[object]=object:GetAlpha() end
    p.originalAlpha[healthTexture]=healthTexture:GetAlpha()
    if castTexture then p.originalAlpha[castTexture]=castTexture:GetAlpha() end
    hideNative(p)
    p.view=CreateFrame("Frame",nil,p.owner);p.view:EnableMouse(false);p.view:SetFrameLevel(p.owner:GetFrameLevel()+4)
    p.body=QUI.Style.ProgressPanel(p.view);p.body:SetPoint("TOPLEFT",p.view,"TOPLEFT")
    p.name=QUI.Style.Text(p.body.over,12,"CENTER");p.name:SetPoint("TOP",p.body,"BOTTOM",0,-2);p.name:SetTextColor(.93,.92,.90,1)
    if p.name.SetWordWrap then p.name:SetWordWrap(false) end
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
        p.view:Hide();p.pendingShow=nil;p.combatUntil=nil;p.body:SetHover(false);QUI.Style.animated[p.body.bar]=nil
    end
    source:HookScript("OnHide",hidden)
    p.health:HookScript("OnHide",hidden)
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
            local name=frame:GetName()
            if name and name:match("^NamePlate%d+$") then Plates.Adopt(frame) end
        end
    end
end
function Plates.PreRender()
    if not QUI.ready or not QUI.db.nameplates.enabled or conflict() then return end
    local count=WorldFrame:GetNumChildren()
    if Plates.worldChildren~=count then
        Plates.worldChildren=count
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
        local source=CreateFrame("Frame","QurieUI548NameplateSample",UIParent);source:EnableMouse(false)
        source:SetSize(110,40);source:SetPoint("CENTER",UIParent,"CENTER",0,100)
        local barFrame=CreateFrame("Frame",nil,source);barFrame:SetAllPoints(source)
        local nameFrame=CreateFrame("Frame",nil,source);nameFrame:SetAllPoints(source)
        local threat=barFrame:CreateTexture(nil,"ARTWORK");threat:Hide()
        barFrame:CreateTexture(nil,"ARTWORK")
        local hl=barFrame:CreateTexture(nil,"HIGHLIGHT");hl:Hide()
        local levelText=barFrame:CreateFontString(nil,"OVERLAY");levelText:SetText("90")
        local boss=barFrame:CreateTexture(nil,"OVERLAY");boss:Hide()
        local raid=barFrame:CreateTexture(nil,"OVERLAY");SetRaidTargetIconTexture(raid,8)
        local elite=barFrame:CreateTexture(nil,"OVERLAY")
        local nameText=nameFrame:CreateFontString(nil,"OVERLAY");nameText:SetText("Неймплейт — образец")
        local health=CreateFrame("StatusBar",nil,barFrame);health:SetAllPoints(barFrame);health:SetStatusBarTexture(QUI.Style.white)
        health:SetMinMaxValues(0,100);health:SetValue(72);health:SetStatusBarColor(.85,.25,.18)
        local cast=CreateFrame("StatusBar",nil,barFrame);cast:SetStatusBarTexture(QUI.Style.white)
        cast:SetMinMaxValues(0,100);cast:SetValue(65);cast:SetStatusBarColor(1,.7,0)
        cast:CreateTexture(nil,"ARTWORK")
        local shield=cast:CreateTexture(nil,"OVERLAY");shield:Hide()
        local icon=cast:CreateTexture(nil,"OVERLAY");icon:SetTexture("Interface\\Icons\\Spell_Nature_Lightning")
        Plates.sample=source;Plates.Adopt(source,true)
    end
    if Plates.preview then Plates.sample:Show();Plates.Update(Plates.records[Plates.sample],true) else Plates.sample:Hide() end
end
function Plates.Build()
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
