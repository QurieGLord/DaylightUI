local _,QUI=...
local Plates={records={},preview=false,marks={},knownPlayers={},inPvp=false}
QUI.Nameplates=Plates

local function conflict() return _G.TidyPlates or _G.KuiNameplates or _G.Plater end

local function shortName(n)
    if not n or n=="" then return "" end
    local s=n:gsub("|c%x%x%x%x%x%x%x%x",""):gsub("|r",""):gsub("^%s+",""):gsub("%s+$","")
    return s:match("^([^%-]+)") or s
end

-- Critical PvP totems / summoned threats that should stay visible & highlighted (RU + EN)
local PRIORITY_TOTEM_PATTERNS={
    "тотем целительного прилива","healing tide totem",
    "тотем прилива маны","mana tide totem",
    "тотем заземления","grounding totem",
    "тотем трепета","tremor totem",
    "тотем конденсации","capacitor totem",
    "тотем духовной связи","spirit link totem",
    "тотем порыва бури","stormlash totem",
    "тотем ветроступа","windwalk totem",
    "тотем каменного бастиона","stone bulwark totem",
    "ментальный демон","psyfiend",
    "знамя с черепом","skull banner",
    "издевательское знамя","mocking banner",
    "боевое знамя","demoralizing banner",
    "исчадие тьмы","shadowfiend",
    "подчинитель разума","mindbender",
}

local CYR_UP={
    ["А"]="а",["Б"]="б",["В"]="в",["Г"]="г",["Д"]="д",["Е"]="е",["Ё"]="ё",["Ж"]="ж",["З"]="з",["И"]="и",["Й"]="й",
    ["К"]="к",["Л"]="л",["М"]="м",["Н"]="н",["О"]="о",["П"]="п",["Р"]="р",["С"]="с",["Т"]="т",["У"]="у",["Ф"]="ф",
    ["Х"]="х",["Ц"]="ц",["Ч"]="ч",["Ш"]="ш",["Щ"]="щ",["Ъ"]="ъ",["Ы"]="ы",["Ь"]="ь",["Э"]="э",["Ю"]="ю",["Я"]="я",
}

local function lowerUtf8(s)
    if not s or s=="" then return "" end
    local low=s:lower()
    -- Lowercase UTF-8 Cyrillic uppercase bytes (2-byte sequences starting with 0xD0)
    return (low:gsub("\208[\128-\191]",function(ch) return CYR_UP[ch] or ch end))
end

local function isPriorityTotem(name)
    if not name or name=="" then return false end
    local low=lowerUtf8(name)
    for i=1,#PRIORITY_TOTEM_PATTERNS do
        if low:find(PRIORITY_TOTEM_PATTERNS[i],1,true) then return true end
    end
    return false
end

local function isAnyTotemOrMinionName(name)
    if not name or name=="" then return false end
    local low=lowerUtf8(name)
    if low:find("тотем",1,true) or low:find("totem",1,true) then return true end
    return false
end

local function isInPvpInstance()
    if not IsInInstance then return false end
    local _,inst=IsInInstance()
    return inst=="pvp" or inst=="arena"
end

-- === Smart PvP Tab-Target (Tab = enemy players only in BG/Arena; normal in open world) ===
local tabOwner
function Plates.ApplyPvpEnvironment()
    local cfg=QUI.db and QUI.db.nameplates
    if not cfg then return end
    local inPvp=isInPvpInstance()
    Plates.inPvp=inPvp

    if InCombatLockdown and InCombatLockdown() then
        QUI.AfterCombat("pvp-tab-cvar",Plates.ApplyPvpEnvironment)
        return
    end

    -- Smart PvP Tab binding (uses non-destructive override binding on TAB / SHIFT-TAB)
    if not tabOwner then
        tabOwner=CreateFrame("Frame","QurieUI548PvpTabOwner",UIParent)
    end
    if ClearOverrideBindings then ClearOverrideBindings(tabOwner) end
    if cfg.smartPvpTab and inPvp and SetOverrideBinding then
        SetOverrideBinding(tabOwner,false,"TAB","TARGETNEARESTENEMYPLAYER")
        SetOverrideBinding(tabOwner,false,"SHIFT-TAB","TARGETPREVIOUSENEMYPLAYER")
    end

    -- Nameplate CVars (class colors, stacking, and hiding clutter guardians in PvP)
    if SetCVar and cfg.enabled then
        pcall(SetCVar,"ShowClassColorInNameplate","1")
        if cfg.stacking~=nil then
            pcall(SetCVar,"nameplateMotion",cfg.stacking and "1" or "0")
        end
        if cfg.hideGuardians then
            local val=inPvp and "0" or "1"
            pcall(SetCVar,"nameplateShowEnemyGuardians",val)
            pcall(SetCVar,"nameplateShowEnemyMinus",val)
        else
            pcall(SetCVar,"nameplateShowEnemyGuardians","1")
        end
    end
end

local function recordUnitMark(unit,out,players)
    if not UnitExists(unit) then return end
    local nm=UnitName(unit)
    if nm and nm~="" then
        local sn=shortName(nm)
        if players and UnitIsPlayer and UnitIsPlayer(unit) then
            players[nm]=true;players[sn]=true
        end
        local idx=GetRaidTargetIndex(unit)
        if idx and idx>=1 and idx<=8 then
            out[nm]=idx;out[sn]=idx
        end
    end
end

function Plates.RefreshMarks()
    local out={}
    local players={}
    recordUnitMark("target",out,players)
    recordUnitMark("focus",out,players)
    recordUnitMark("mouseover",out,players)
    for i=1,5 do
        recordUnitMark("arena"..i,out,players)
        recordUnitMark("arena"..i.."pet",out,nil)
    end
    if Plates.inPvp and GetNumBattlefieldScores and GetBattlefieldScore then
        local scores=GetNumBattlefieldScores() or 0
        local now=GetTime()
        if RequestBattlefieldScoreData and (scores==0 or not Plates.lastScoreReq or (now-Plates.lastScoreReq)>=15) then
            Plates.lastScoreReq=now
            pcall(RequestBattlefieldScoreData)
        end
        for i=1,math.min(80,scores) do
            local nm=GetBattlefieldScore(i)
            if nm and nm~="" then
                players[nm]=true
                players[shortName(nm)]=true
            end
        end
    end
    local numRaid=GetNumGroupMembers and IsInRaid and IsInRaid() and GetNumGroupMembers() or (GetNumRaidMembers and GetNumRaidMembers() or 0)
    if numRaid and numRaid>0 then
        for i=1,math.min(40,numRaid) do
            local u="raid"..i
            recordUnitMark(u,out,players)
            recordUnitMark(u.."target",out,players)
        end
    else
        local numParty=GetNumSubgroupMembers and GetNumSubgroupMembers() or (GetNumPartyMembers and GetNumPartyMembers() or 0)
        for i=1,math.min(4,numParty) do
            local u="party"..i
            recordUnitMark(u,out,players)
            recordUnitMark(u.."target",out,players)
        end
    end
    Plates.marks=out
    Plates.knownPlayers=players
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

-- Classify nameplate role in PvP: "player" | "totem" | "minion"
local function classifyPlate(name,rawR,rawG,rawB,cfg)
    if cfg.priorityTotems and isPriorityTotem(name) then
        return "totem"
    end
    if not cfg.compactMinions then
        return "player"
    end
    if isAnyTotemOrMinionName(name) then
        return "minion"
    end
    if Plates.inPvp then
        if Plates.knownPlayers[name] or Plates.knownPlayers[shortName(name)] then
            return "player"
        end
        -- With ShowClassColorInNameplate=1 in MoP 5.4.8, all 11 player classes have unique class colors;
        -- enemy pets/guardians/summons/totems have pure red (1,0,0) and friendly pets pure green (0,1,0).
        local isNpcRed=(rawR>0.90 and rawG<0.12 and rawB<0.12)
        local isNpcGreen=(rawR<0.12 and rawG>0.90 and rawB<0.12)
        local isNpcYellow=(rawR>0.90 and rawG>0.85 and rawB<0.12)
        if isNpcRed or isNpcGreen or isNpcYellow then
            return "minion"
        end
    end
    return "player"
end

function Plates.Layout(p)
    local cfg=QUI.db.nameplates
    local anchor=p.health or p.owner
    p.view:SetScale(cfg.scale);p.view:SetSize(cfg.width,cfg.height)
    p.view:ClearAllPoints();p.view:SetPoint("CENTER",anchor,"CENTER",0,cfg.offsetY)
    p.stateSignature=nil;p.appliedBorder=cfg.border;p.appliedScale=cfg.scale
    p.body:Layout(cfg.width,cfg.height,cfg.border,math.max(8,cfg.fontSize-2))
    p.name:SetWidth(cfg.width+40);p.name:SetHeight(cfg.fontSize+3)
    QUI.Style.SetTextSize(p.name,cfg.fontSize)
    p.cast:Layout(cfg.width,cfg.castHeight,cfg.border,math.min(10,cfg.fontSize-1))
    p.cast:ClearAllPoints();p.cast:SetPoint("TOP",p.name,"BOTTOM",0,-3)
    p.castIconBox:SetSize(cfg.castHeight,cfg.castHeight)
    p.elite:SetSize(cfg.height*2.2,cfg.height*2.2)
    if p.targetL and p.targetR then
        p.targetL:SetSize(3,cfg.height+6);p.targetR:SetSize(3,cfg.height+6)
    end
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
    local rawR,rawG,rawB=p.health:GetStatusBarColor()
    local kind=p.sample and "player" or classifyPlate(name,rawR,rawG,rawB,cfg)

    -- Target detection in MoP 5.4.8: when a target exists, Blizzard sets target nameplate alpha to 1.0 and non-targets < 0.95
    local hasTarget=not p.sample and UnitExists("target") and true or false
    local srcAlpha=p.source.GetAlpha and p.source:GetAlpha() or 1
    local isTarget=hasTarget and (srcAlpha>=0.99)
    if isTarget and UnitName("target") then
        local tn=shortName(UnitName("target"))
        if tn~="" and shortName(name)~=tn then isTarget=false end
    end

    -- Apply dynamic scale, alpha, and frame level based on role (player / priority totem / minion) & target focus.
    -- Note: p.view inherits p.source alpha (Blizzard already dims non-targets to ~0.6 when a target exists).
    local scaleMult=1.0
    local viewAlpha=1.0
    local levelOffset=4
    if kind=="minion" then
        scaleMult=isTarget and 0.80 or 0.58
        viewAlpha=isTarget and 0.95 or (hasTarget and 0.62 or 0.48)
        levelOffset=isTarget and 12 or 1
    elseif kind=="totem" then
        scaleMult=isTarget and 1.00 or 0.84
        viewAlpha=1.0
        levelOffset=isTarget and 16 or 10
    elseif cfg.targetFocus and hasTarget then
        if isTarget then
            scaleMult=1.12
            viewAlpha=1.0
            levelOffset=16
        else
            scaleMult=0.94
            viewAlpha=0.96
            levelOffset=4
        end
    end

    local targetScale=cfg.scale*scaleMult
    if p.appliedScale~=targetScale then
        p.appliedScale=targetScale
        p.view:SetScale(targetScale)
    end
    p.view:SetAlpha(viewAlpha)
    local wantLevel=p.owner:GetFrameLevel()+levelOffset
    if p.view:GetFrameLevel()~=wantLevel then p.view:SetFrameLevel(wantLevel) end

    local r,g,b=QUI.Style.Soften(rawR,rawG,rawB)
    if kind=="totem" then
        r,g,b=0.98,0.62,0.16
    end
    p.body.bar:SetColors({r*.45,g*.45,b*.45},{r,g,b});p.body.bar:SetValue(percent,instant)

    -- Hide noisy % HP and level text on compact minions so the battlefield stays clean
    if kind=="minion" and not isTarget then
        p.body.timer:SetText("")
        p.body.label:SetText("")
    else
        p.body.timer:SetText(cfg.healthText and math.floor(percent+.5).."%" or "")
        local bossShown=p.bossIcon and p.bossIcon:IsShown()
        local levelStr=p.levelText and p.levelText:GetText() or ""
        p.body.label:SetText((cfg.level and kind~="totem") and (bossShown and "??" or levelStr) or "")
    end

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

    if cfg.elite and kind=="player" and p.eliteIcon and p.eliteIcon:IsShown() then p.elite:Show() else p.elite:Hide() end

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

    local showTargetMark=cfg.targetFocus and isTarget
    if p.targetL and p.targetR then
        if showTargetMark then
            local acc=QUI.db.general.accent
            p.targetL:SetVertexColor(acc[1],acc[2],acc[3],1);p.targetR:SetVertexColor(acc[1],acc[2],acc[3],1)
            p.targetL:Show();p.targetR:Show()
        else
            p.targetL:Hide();p.targetR:Hide()
        end
    end

    local sig=kind..(isTarget and "T" or "n")..(hovered and "H" or "n")..(active and "A" or "n")
    if p.stateSignature~=sig then
        p.stateSignature=sig
        local accent=QUI.db.general.accent
        if showTargetMark then
            p.body.quiBorderTint={1.0,0.96,0.88}
        elseif kind=="totem" then
            p.body.quiBorderTint={1.0,0.62,0.14}
        elseif hovered then
            p.body.quiBorderTint={accent[1],accent[2],accent[3]}
        elseif active then
            p.body.quiBorderTint={.68,.50,.28}
        else
            p.body.quiBorderTint=nil
        end
        QUI.Style.UnitShell(p.body,p.body:GetWidth(),p.body:GetHeight(),"right",p.appliedBorder+1)
    end
end

function Plates.Adopt(source,sample)
    if Plates.records[source] then return Plates.records[source] end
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
    -- Crisp side target-focus indicator bars
    p.targetL=p.body.over:CreateTexture(nil,"OVERLAY");p.targetL:SetTexture(QUI.Style.white)
    p.targetL:SetPoint("RIGHT",p.body,"LEFT",-4,0);p.targetL:Hide()
    p.targetR=p.body.over:CreateTexture(nil,"OVERLAY");p.targetR:SetTexture(QUI.Style.white)
    p.targetR:SetPoint("LEFT",p.body,"RIGHT",4,0);p.targetR:Hide()
    Plates.records[source]=p
    local function shown()
        p.pendingShow=true;p.combatUntil=nil;p.lastName=nil;p.stateSignature=nil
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
    Plates.ApplyPvpEnvironment()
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
        if marks>=.25 then marks=0;Plates.RefreshMarks() end
        if update>=.05 then
            update=0;for _,p in pairs(Plates.records) do
                if p.source:IsVisible() then Plates.Update(p) end
            end
        end
    end)
    Plates.ApplyPvpEnvironment()
    Plates.RefreshMarks()
end

QUI.On("PLAYER_ENTERING_WORLD",function() if QUI.ready and Plates.runner then Plates.ApplyPvpEnvironment();Plates.RefreshMarks() end end)
QUI.On("ZONE_CHANGED_NEW_AREA",function() if QUI.ready and Plates.runner then Plates.ApplyPvpEnvironment();Plates.RefreshMarks() end end)
QUI.On("UPDATE_BATTLEFIELD_SCORE",function() if QUI.ready and Plates.runner then Plates.RefreshMarks() end end)
QUI.On("RAID_TARGET_UPDATE",function()
    if QUI.ready and Plates.runner then
        Plates.RefreshMarks()
        for _,p in pairs(Plates.records) do if p.source:IsVisible() then Plates.Update(p) end end
    end
end)
QUI.On("PLAYER_TARGET_CHANGED",function()
    if QUI.ready and Plates.runner then
        Plates.RefreshMarks()
        for _,p in pairs(Plates.records) do if p.source:IsVisible() then Plates.Update(p) end end
    end
end)
QUI.On("PLAYER_FOCUS_CHANGED",function() if QUI.ready and Plates.runner then Plates.RefreshMarks() end end)
QUI.On("ARENA_OPPONENT_UPDATE",function() if QUI.ready and Plates.runner then Plates.RefreshMarks() end end)
QUI.On("ADDON_LOADED",function() if QUI.ready and Plates.runner then QUI.AfterCombat("plates-refresh",Plates.Refresh) end end)
QUI.On("PLAYER_REGEN_DISABLED",function() if Plates.sample then Plates.SetPreview(false) end end)
QUI.RegisterModule("Nameplates",Plates)
