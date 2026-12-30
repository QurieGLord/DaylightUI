local _,QUI=...
local P={saved={},panels={},controls={},tracks={},hooks={},watched={},info={},gladiusPanels={}}
QUI.PVP=P
local roots={"PVPParentFrame","PVPTeamDetails","BattlefieldFrame","ArenaFrame"}
local function enabled() return QUI.db.pvp.enabled end
local function save(o)
    local s=P.saved[o]
    if not s or not s.active then
        s={active=true,alpha=o:GetAlpha(),width=o:GetWidth(),height=o:GetHeight(),points={}};P.saved[o]=s
        for i=1,o:GetNumPoints() do s.points[i]={o:GetPoint(i)} end
        if o.GetFont then s.font={o:GetFont()};s.color={o:GetTextColor()} end
        if o.GetTexture then s.texture=o:GetTexture();s.coords={o:GetTexCoord()};s.vertex={o:GetVertexColor()} end
        if o.GetBackdrop then s.backdrop=o:GetBackdrop();s.bg={o:GetBackdropColor()};s.edge={o:GetBackdropBorderColor()} end
        if o.GetHitRectInsets then s.hit={o:GetHitRectInsets()} end
        if o.IsClampedToScreen then s.clamped=o:IsClampedToScreen() end
    end
    return s
end
local function alpha(o,n) if o then save(o).a=true;o:SetAlpha(n) end end
local function color(o,r,g,b,a) if o then save(o).c=true;o:SetTextColor(r,g,b,a or 1) end end
local function font(o,n,number)
    if o then save(o).f=true;o:SetFont(QUI.Style.Font(number and "number" or nil),n or QUI.db.pvp.fontSize,"") end
end
local function size(o,w,h) if o then save(o).z=true;o:SetSize(w,h) end end
local function width(o,w) if o then save(o).w=true;o:SetWidth(w) end end
local function place(o,w,h,...)
    if not o then return end
    save(o).p=true;o:ClearAllPoints();o:SetPoint(...)
    if w then size(o,w,h) end
end
local function backdrop(o) if o and o.GetBackdrop then save(o).b=true;o:SetBackdrop(nil) end end
local function decor(frame,except)
    if frame then for _,o in ipairs({frame:GetRegions()}) do if o:GetObjectType()=="Texture" and not o.quiPvpOwned and o~=except then alpha(o,0) end end end
end
local function config(factor) return function() return {border=QUI.db.pvp.border,opacity=QUI.db.pvp.opacity*(factor or 1)} end end
local function panel(frame,factor)
    if not frame then return end
    local p=P.panels[frame]
    if not p then p=QUI.Style.LightPanel(frame,config(factor));P.panels[frame]=p end
    p:Show();QUI.Style.PaintPanel(p);return p
end
local function numbers(o)
    if not o then return false end
    local name=o:GetName() or ""
    if name:sub(-4)=="Text" then name=name:sub(1,-5) end
    for _,ending in ipairs({"Points","Kills","Honor","Rating","Rank","Games","Wins","Loss","Amount","Played","Win"}) do
        if name:sub(-#ending)==ending then return true end
    end
end
local function dress(frame,depth)
    if not frame or depth>7 or frame.quiLightPanel or frame.quiPvpOwned or frame==_G.PVPDropDown then return end
    for _,o in ipairs({frame:GetRegions()}) do if o:GetObjectType()=="FontString" and not o.quiPvpOwned then font(o,nil,numbers(o)) end end
    for _,child in ipairs({frame:GetChildren()}) do dress(child,depth+1) end
end
local function state(button)
    if not enabled() then return end
    local r=P.controls[button];if not r then return end
    local value=not button.IsEnabled or button:IsEnabled()
    local on=value and value~=0
    if r.tab then on=(_G.PVPParentFrame.selectedTab or 1)==r.tab end
    if r.icon then r.icon:SetAlpha(on and 1 or .35) end
    local text=button.GetFontString and button:GetFontString()
    if text then
        font(text);color(text,on and .90 or .48,on and .89 or .47,on and .96 or .54)
        local available=math.max(8,button:GetWidth()-12);local measured=text:GetStringWidth()
        if measured>available then font(text,math.max(9,QUI.db.pvp.fontSize*available/measured)) end
    end
end
local function control(button,file,rotation)
    if not button then return end
    local r=P.controls[button]
    if not r then
        r={};P.controls[button]=r
        r.hover=button:CreateTexture(nil,"BACKGROUND");r.hover.quiPvpOwned=true;r.hover:SetTexture(QUI.Style.white);r.hover:SetAllPoints(button);r.hover:Hide()
        button:HookScript("OnEnter",function()
            if enabled() then state(button);local c=QUI.db.general.accent;r.hover:SetVertexColor(c[1],c[2],c[3],.12);r.hover:Show() end
        end)
        button:HookScript("OnLeave",function() r.hover:Hide();state(button) end)
        if button.Enable then hooksecurefunc(button,"Enable",function() state(button) end);hooksecurefunc(button,"Disable",function() state(button) end) end
    end
    decor(button);backdrop(button);panel(button,.16)
    if file then
        if not r.icon then r.icon=button:CreateTexture(nil,"OVERLAY");r.icon.quiPvpOwned=true;r.icon:SetPoint("CENTER",button,"CENTER") end
        r.icon:SetTexture(QUI.media..file);r.icon:SetSize(math.max(8,math.min(13,button:GetWidth()-4)),math.max(8,math.min(13,button:GetHeight()-4)))
        r.icon:SetRotation(rotation or 0);r.icon:SetVertexColor(.84,.83,.92,1);r.icon:Show()
    else
        local text=button.GetFontString and button:GetFontString()
        place(text,math.max(8,button:GetWidth()-12),math.max(16,button:GetHeight()-4),"CENTER",button,"CENTER",0,1)
    end
    state(button)
end
local function highlight(texture)
    if not texture then return end
    local s=save(texture);s.t=true;s.v=true
    texture:SetTexture(QUI.Style.white);local c=QUI.db.general.accent;texture:SetVertexColor(c[1],c[2],c[3],.16)
end
local function row(button,withStatus)
    if not button then return end
    highlight(button.GetHighlightTexture and button:GetHighlightTexture())
    local text=button.title
    if type(text)~="table" or not text.SetFont then text=button.GetFontString and button:GetFontString() end
    font(text);place(text,withStatus and button:GetWidth()-28 or button:GetWidth()-16,18,"LEFT",button,"LEFT",withStatus and 23 or 8,0)
    if withStatus and button.status then place(button.status,16,16,"LEFT",button,"LEFT",3,0) end
end
function P.InfoWidth(scroll)
    if not enabled() or not scroll then return end
    local bar=_G[scroll:GetName().."ScrollBar"]
    width(scroll,bar and bar:IsShown() and 304 or 319)
end
local function scrollbar(scroll)
    if not scroll or not scroll:GetName() then return end
    local name=scroll:GetName().."ScrollBar";local bar=_G[name];if not bar then return end
    local thumb=bar:GetThumbTexture()
    decor(scroll);decor(bar,thumb)
    place(bar,10,math.max(24,scroll:GetHeight()-24),"TOPLEFT",scroll,"TOPRIGHT",4,-12);bar:SetPoint("BOTTOMLEFT",scroll,"BOTTOMRIGHT",4,12)
    if thumb then
        local s=save(thumb);s.t=true;s.v=true;s.u=true
        thumb:SetTexture(QUI.Style.white);thumb:SetTexCoord(0,1,0,1);thumb:SetVertexColor(.65,.62,.74,.8);size(thumb,5,24)
    end
    local track=P.tracks[bar]
    if not track then
        track=bar:CreateTexture(nil,"BACKGROUND");track.quiPvpOwned=true;track:SetTexture(QUI.Style.white)
        track:SetPoint("TOP",bar,"TOP");track:SetPoint("BOTTOM",bar,"BOTTOM");track:SetWidth(2);P.tracks[bar]=track
    end
    track:SetVertexColor(.7,.68,.8,.12);track:Show()
    for i,suffix in ipairs({"ScrollUpButton","ScrollDownButton"}) do
        local b=_G[name..suffix];place(b,12,12,"CENTER",bar,i==1 and "TOP" or "BOTTOM",0,i==1 and 7 or -7)
        control(b,"ui-chevron.tga",i==1 and math.pi or 0)
    end
end
local function title(frame,native)
    if not frame then return end
    if native then place(native,300,20,"TOP",frame,"TOP",0,-15);font(native,QUI.db.pvp.fontSize+2);color(native,.92,.91,.97);return end
    for _,o in ipairs({frame:GetRegions()}) do
        if o:GetObjectType()=="FontString" and o:GetNumPoints()>0 then
            local point=o:GetPoint();if point=="TOP" then place(o,300,20,"TOP",frame,"TOP",0,-15);font(o,QUI.db.pvp.fontSize+2);color(o,.92,.91,.97) end
        end
    end
end
local function root(frame,key,label,w,h)
    if not frame then return end
    size(frame,w,h);save(frame).i=true;frame:SetHitRectInsets(0,0,0,0)
    QUI.Style.FinishPanel(panel(frame),{enabled=QUI.db.pvp.embellish,intensity=.8})
    if frame.IsClampedToScreen then save(frame).k=true;frame:SetClampedToScreen(true) end
    if not P.watched[frame] then
        P.watched[frame]=true
        frame:HookScript("OnShow",function() QUI.Call(P.Refresh) end)
        frame:HookScript("OnHide",function() for _,r in pairs(P.controls) do r.hover:Hide() end end)
        QUI.Movers.Register(key,frame,function() return QUI.db.pvp end,{label=label,position=true,restore=true,active=function() return enabled() and frame:IsVisible() end})
    end
end
local function close(button,frame)
    place(button,22,22,"TOPRIGHT",frame,"TOPRIGHT",-10,-9);control(button,"ui-close.tga")
end
local function joinRow(frame,prefix,y)
    local items={};local total=0
    for _,pair in ipairs({{"GroupJoinButton",136},{"JoinButton",109},{"CancelButton",75}}) do
        local b=_G[prefix..pair[1]];if b and b:IsShown() then items[#items+1]={b,pair[2]};total=total+pair[2] end
    end
    local space=328-math.max(0,#items-1)*4;local x=16
    local cancel=_G[prefix.."CancelButton"];local fixed=#items>1 and cancel and cancel:IsShown() and 75 or 0
    for _,item in ipairs(items) do
        local w=fixed>0 and (item[1]==cancel and fixed or (space-fixed)*item[2]/math.max(1,total-fixed)) or space*item[2]/math.max(1,total)
        place(item[1],w,24,"TOPLEFT",frame,"TOPLEFT",x,-y);control(item[1]);x=x+w+4
    end
end
local function info(scroll,owner,y,h)
    if not scroll then return end
    place(scroll,nil,nil,"TOPLEFT",owner,"TOPLEFT",24,-y);save(scroll).z=true;scroll:SetHeight(h)
    scrollbar(scroll);P.info[scroll]=true;P.InfoWidth(scroll)
    local bar=_G[scroll:GetName().."ScrollBar"]
    if bar and not P.watched[bar] then
        P.watched[bar]=true
        local function changed() P.InfoWidth(scroll);if enabled() then P.Request() end end
        bar:HookScript("OnShow",changed);bar:HookScript("OnHide",changed)
    end
    local child=_G[scroll:GetName().."ChildFrame"];if not child then return end
    local description=_G[child:GetName().."Description"]
    local available=math.max(50,scroll:GetWidth()-4)
    width(description,available);place(description,nil,nil,"TOPLEFT",child,"TOPLEFT",0,-10);color(description,.86,.85,.91)
    local rewards=_G[child:GetName().."RewardsInfo"]
    if rewards then
        width(rewards,304)
        place(rewards.title,nil,nil,"TOPLEFT",rewards,"TOPLEFT",0,-10);width(rewards.title,available);font(rewards.title,QUI.db.pvp.fontSize+1);color(rewards.title,.93,.92,.98)
        place(rewards.description,nil,nil,"TOPLEFT",rewards,"TOPLEFT",0,-34);width(rewards.description,available);color(rewards.description,.86,.85,.91)
        color(rewards.rewardsLabel,.86,.85,.91)
        for i,reward in ipairs({rewards.winReward,rewards.lossReward}) do
            for _,o in ipairs({reward:GetRegions()}) do
                if o:GetObjectType()=="Texture" and o~=reward.honorSymbol and o~=reward.arenaSymbol then alpha(o,0) end
            end
            place(reward,304,34,"TOPLEFT",i==1 and rewards.rewardsLabel or rewards.winReward,"BOTTOMLEFT",0,i==1 and -10 or -4)
            place(_G[reward:GetName().."Label"],68,18,"LEFT",reward,"LEFT",0,0)
            place(reward.honorSymbol,16,16,"LEFT",reward,"LEFT",80,0);place(reward.honorAmount,70,18,"LEFT",reward.honorSymbol,"RIGHT",4,0)
            place(reward.arenaSymbol,16,16,"LEFT",reward,"LEFT",180,0);place(reward.arenaAmount,88,18,"LEFT",reward.arenaSymbol,"RIGHT",4,0)
            font(reward.honorAmount,nil,true);font(reward.arenaAmount,nil,true)
        end
        size(rewards,304,math.max(200,134+(rewards.description and rewards.description:GetHeight() or 0)+(rewards.rewardsLabel and rewards.rewardsLabel:GetHeight() or 0)))
    end
    size(child,scroll:GetWidth(),rewards and rewards:IsShown() and rewards:GetHeight() or math.max(1,description and description:GetHeight()+20 or 1))
    if scroll.UpdateScrollChildRect then scroll:UpdateScrollChildRect() end
end
function P.Main()
    local parent=_G.PVPParentFrame;if not parent then return end
    root(parent,"pvp","PvP: арены и БГ",360,500);close(_G.PVPParentFrameCloseButton,parent)
    for _,frame in pairs({_G.PVPFrame,_G.PVPBattlegroundFrame}) do
        place(frame,360,500,"TOPLEFT",parent,"TOPLEFT",0,0);decor(frame,_G.PVPFrameBlackFilter)
    end
    title(_G.PVPFrame);title(_G.PVPBattlegroundFrame,_G.PVPBattlegroundFrameFrameLabel)
    for i=1,2 do
        local b=_G["PVPParentFrameTab"..i]
        place(b,i==1 and 120 or 202,24,"BOTTOMLEFT",parent,"BOTTOMLEFT",i==1 and 16 or 142,12);control(b)
        if b then
            P.controls[b].tab=i;state(b)
            if not P.controls[b].line then local l=b:CreateTexture(nil,"OVERLAY");l.quiPvpOwned=true;l:SetTexture(QUI.Style.white);l:SetPoint("BOTTOMLEFT",b,"BOTTOMLEFT",8,2);l:SetPoint("BOTTOMRIGHT",b,"BOTTOMRIGHT",-8,2);l:SetHeight(1);P.controls[b].line=l end
            local c=QUI.db.general.accent;P.controls[b].line:SetVertexColor(c[1],c[2],c[3],(parent.selectedTab or 1)==i and .7 or 0);P.controls[b].line:Show()
            if not P.watched[b] then P.watched[b]=true;b:HookScript("OnClick",P.Request) end
        end
    end
    local bg=_G.PVPBattlegroundFrame
    if bg then
        alpha(_G.PVPBattlegroundFramePortrait,0);alpha(_G.PVPBattlegroundFrameNameHeader,0)
        local scroll=_G.PVPBattlegroundFrameTypeScrollFrame
        local bar=scroll and _G[scroll:GetName().."ScrollBar"]
        local rowWidth=scroll and scroll:IsShown() and bar and bar:IsShown() and 308 or 328
        for i=1,5 do local b=_G["BattlegroundType"..i];place(b,rowWidth,22,"TOPLEFT",bg,"TOPLEFT",16,-76-(i-1)*24);row(b,true) end
        place(scroll,308,118,"TOPLEFT",bg,"TOPLEFT",16,-76);scrollbar(scroll)
        local image=_G.PVPBattlegroundFrameBGTex;place(image,328,208,"TOPLEFT",bg,"TOPLEFT",16,-210);alpha(image,QUI.db.pvp.artwork)
        info(_G.PVPBattlegroundFrameInfoScrollFrame,bg,210,208);joinRow(bg,"PVPBattlegroundFrame",432)
        local timer=_G.WintergraspTimer
        place(timer,22,22,"RIGHT",bg,"TOPRIGHT",-16,-48)
        if timer then
            place(timer.texture,22,22,"RIGHT",timer,"RIGHT",0,0);font(timer.text,math.min(11,QUI.db.pvp.fontSize))
            place(timer.text,290,18,"RIGHT",timer,"LEFT",-6,0)
        end
    end
end
function P.Teams()
    local frame=_G.PVPFrame;if not frame then return end
    alpha(_G.PVPFrameLine1,0)
    for i,prefix in ipairs({"PVPFrameHonor","PVPFrameArena"}) do
        local f=_G[prefix];place(f,156,24,"TOPLEFT",frame,"TOPLEFT",i==1 and 16 or 188,-44)
        place(_G[prefix.."Label"],64,18,"LEFT",f,"LEFT",0,0)
        place(_G[prefix.."Points"],62,18,"RIGHT",f,"RIGHT",-24,0)
        local icon=_G[prefix.."Icon"]
        place(icon,16,16,"LEFT",_G[prefix.."Points"],"RIGHT",5,-1)
        if icon then
            local file=icon:GetTexture();file=type(file)=="string" and file:lower() or ""
            if i==2 then save(icon).u=true;icon:SetTexCoord(0,1,1/32,31/32)
            elseif file:find("ui%-pvp%-horde") then save(icon).u=true;icon:SetTexCoord(0,40/64,0,40/64)
            elseif file:find("ui%-pvp%-alliance") then save(icon).u=true;icon:SetTexCoord(0,40/64,0,42/64) end
        end
        if f then save(f).i=true;f:SetHitRectInsets(0,0,0,0) end
    end
    local honor=_G.PVPHonor;place(honor,328,96,"TOPLEFT",frame,"TOPLEFT",16,-82)
    place(_G.PVPHonorKillsLabel,94,18,"TOPLEFT",honor,"TOPLEFT",104,0);place(_G.PVPHonorHonorLabel,110,18,"TOPLEFT",honor,"TOPLEFT",218,0)
    for i,day in ipairs({"Today","Yesterday","Lifetime"}) do
        local y=-24-(i-1)*22
        place(_G["PVPHonor"..day.."Label"],96,18,"TOPLEFT",honor,"TOPLEFT",0,y)
        place(_G["PVPHonor"..day.."Kills"],94,18,"TOPLEFT",honor,"TOPLEFT",104,y)
        place(_G["PVPHonor"..day.."Honor"],110,18,"TOPLEFT",honor,"TOPLEFT",218,y)
    end
    for i=1,3 do
        local name="PVPTeam"..i;local b=_G[name];local standard=_G[name.."Standard"];local data=_G[name.."Data"];local y=-190-(i-1)*84
        place(standard,42,70,"TOPLEFT",frame,"TOPLEFT",16,y);alpha(_G[name.."StandardBar"],0)
        local banner=_G[name.."StandardBanner"];local border=_G[name.."StandardBorder"]
        place(banner,34,68,"TOP",standard,"TOP",0,0);place(border,34,68,"CENTER",banner,"CENTER",0,0)
        place(_G[name.."StandardEmblem"],18,18,"CENTER",border,"CENTER",-4,13)
        place(b,282,74,"TOPLEFT",frame,"TOPLEFT",62,y);decor(b);panel(b,.22)
        local hl=_G[name.."Highlight"];backdrop(hl);place(hl,282,74,"TOPLEFT",b,"TOPLEFT",0,0)
        if hl then
            if not hl.quiPvpGlow then hl.quiPvpGlow=hl:CreateTexture(nil,"BACKGROUND");hl.quiPvpGlow.quiPvpOwned=true;hl.quiPvpGlow:SetTexture(QUI.Style.white);hl.quiPvpGlow:SetAllPoints(hl) end
            local c=QUI.db.general.accent;hl.quiPvpGlow:SetAlpha(1);hl.quiPvpGlow:SetVertexColor(c[1],c[2],c[3],.10)
        end
        place(_G[name.."TeamType"],260,20,"CENTER",b,"CENTER",0,0)
        place(data,282,74,"TOPLEFT",b,"TOPLEFT",0,0);decor(data)
        for _,f in ipairs({{"Name",154,18,10,-8},{"RatingLabel",52,18,176,-8},{"Rating",42,18,230,-8},{"TypeLabel",70,30,10,-32},
            {"GamesLabel",42,16,88,-32},{"Games",42,16,88,-51},{"WinLossLabel",62,16,138,-32},{"-",14,16,163,-51},{"Wins",22,16,141,-51},{"Loss",22,16,177,-51},
            {"PlayedLabel",64,16,208,-32},{"Played",64,16,208,-51}}) do
            local o=_G[name.."Data"..f[1]];place(o,f[2],f[3],"TOPLEFT",data,"TOPLEFT",f[4],f[5]);font(o,math.min(11,QUI.db.pvp.fontSize),numbers(o or b))
        end
    end
    local toggle=_G.PVPFrameToggleButton;place(toggle,180,22,"TOPRIGHT",frame,"TOPRIGHT",-16,-438);control(toggle)
    place(_G.PVPFrameOffSeason,328,246,"TOPLEFT",frame,"TOPLEFT",16,-186)
    place(_G.PVPFrameBlackFilter,328,246,"TOPLEFT",frame,"TOPLEFT",16,-186)
end
function P.TeamDetails()
    local frame=_G.PVPTeamDetails;if not frame then return end
    root(frame,"pvp-team","Состав команды арены",420,410);decor(frame);close(_G.PVPTeamDetailsCloseButton,frame)
    if not QUI.db.layout["pvp-team"] then place(frame,420,410,"TOPLEFT",_G.PVPParentFrame or _G.PVPFrame,"TOPRIGHT",12,0) end
    place(_G.PVPTeamDetailsName,280,20,"TOPLEFT",frame,"TOPLEFT",16,-18)
    place(_G.PVPTeamDetailsSize,70,18,"TOPRIGHT",frame,"TOPRIGHT",-48,-18)
    local fields={{"StatsType",110,36,16,-48},{"GamesLabel",60,16,136,-48},{"Games",60,16,136,-68},{"WinLossLabel",76,16,208,-48},
        {"Wins",22,16,218,-68},{"-",14,16,240,-68},{"Loss",22,16,254,-68},{"RankLabel",44,16,292,-48},{"Rank",44,16,292,-68},{"RatingLabel",60,16,344,-48},{"Rating",60,16,344,-68}}
    for _,f in ipairs(fields) do place(_G["PVPTeamDetails"..f[1]],f[2],f[3],"TOPLEFT",frame,"TOPLEFT",f[4],f[5]) end
    local widths={120,88,50,72,58};local columns={"Name","Class","Played","WinLoss","Rating"};local x=16
    for i,w in ipairs(widths) do
        local header=_G["PVPTeamDetailsFrameColumnHeader"..i];place(header,w,24,"TOPLEFT",frame,"TOPLEFT",x,-106);control(header);x=x+w
    end
    for i=1,10 do
        local name="PVPTeamDetailsButton"..i;local b=_G[name];place(b,388,22,"TOPLEFT",frame,"TOPLEFT",16,-134-(i-1)*22);row(b)
        local left=0
        for j,w in ipairs(widths) do
            local cell=_G[name..columns[j]];place(cell,w,18,"LEFT",b,"LEFT",left,0)
            if columns[j]~="WinLoss" then place(_G[name..columns[j].."Text"],w-6,18,"CENTER",cell,"CENTER",0,0) end
            left=left+w
        end
    end
    place(_G.PVPTeamDetailsAddTeamMember,150,24,"BOTTOMLEFT",frame,"BOTTOMLEFT",16,14);control(_G.PVPTeamDetailsAddTeamMember)
    place(_G.PVPTeamDetailsToggleButton,190,24,"BOTTOMRIGHT",frame,"BOTTOMRIGHT",-16,14);control(_G.PVPTeamDetailsToggleButton)
end
function P.NPC()
    local bg=_G.BattlefieldFrame
    if bg then
        root(bg,"pvp-battlemaster","Запись на БГ",360,470);decor(bg);title(bg,_G.BattlefieldFrameFrameLabel);close(_G.BattlefieldFrameCloseButton,bg)
        for _,image in ipairs({bg:GetRegions()}) do
            if image:GetObjectType()=="Texture" and type(image:GetTexture())=="string" and image:GetTexture():lower():find("pvprandombg",1,true) then
                place(image,328,214,"TOPLEFT",bg,"TOPLEFT",16,-200);alpha(image,QUI.db.pvp.artwork)
            end
        end
        place(_G.BattlefieldFrameNameHeader,328,18,"TOPLEFT",bg,"TOPLEFT",16,-44)
        local list=_G.BattlefieldListScrollFrame;local bar=list and _G[list:GetName().."ScrollBar"]
        local rowWidth=list and list:IsShown() and bar and bar:IsShown() and 308 or 328
        for i=1,5 do local b=_G["BattlefieldZone"..i];place(b,rowWidth,22,"TOPLEFT",bg,"TOPLEFT",16,-72-(i-1)*24);row(b,true) end
        place(_G.BattlefieldListScrollFrame,308,118,"TOPLEFT",bg,"TOPLEFT",16,-72);scrollbar(_G.BattlefieldListScrollFrame)
        info(_G.BattlefieldFrameInfoScrollFrame,bg,200,214);joinRow(bg,"BattlefieldFrame",430)
    end
    local arena=_G.ArenaFrame
    if arena then
        root(arena,"pvp-arena","Запись на арену",360,440);decor(arena);title(arena,_G.ArenaFrameFrameLabel);close(_G.ArenaFrameCloseButton,arena)
        place(_G.ArenaFrameNameHeader,328,18,"TOPLEFT",arena,"TOPLEFT",16,-44)
        place(_G.ArenaFrameNameHeader2,328,18,"TOPLEFT",arena,"TOPLEFT",16,-168)
        for i=1,6 do local b=_G["ArenaZone"..i];place(b,328,22,"TOPLEFT",arena,"TOPLEFT",16,-(i<=3 and 70+(i-1)*26 or 194+(i-4)*26));row(b) end
        place(_G.ArenaFrameZoneDescription,328,100,"TOPLEFT",arena,"TOPLEFT",16,-280);color(_G.ArenaFrameZoneDescription,.86,.85,.91)
        joinRow(arena,"ArenaFrame",400)
    end
end
local function skinGladiusBox(frame,isRoot)
    if not frame then return end
    local on=enabled() and QUI.db.pvp.gladius
    local p=P.gladiusPanels[frame]
    if not p then
        p=QUI.Style.LightPanel(frame,config(isRoot and 1 or .24))
        p.quiPvpOwned=true
        P.gladiusPanels[frame]=p
    end
    if not on then
        p.quiEnabled=false;p:Hide()
        return
    end
    backdrop(frame)
    p.quiEnabled=true;p:Show()
    QUI.Style.PaintPanel(p,config(isRoot and 1 or .24)())
    if isRoot then QUI.Style.FinishPanel(p,{enabled=QUI.db.pvp.embellish,intensity=.5,headerHeight=20,glint=false}) end
    for _,child in ipairs({frame:GetChildren()}) do
        if not child.quiPvpOwned and not child.quiLightPanel then
            if child:GetObjectType()=="StatusBar" then
                local tex=child:GetStatusBarTexture()
                if tex then local s=save(tex);s.t=true;tex:SetTexture(QUI.media.."bar-center.tga") end
            end
            for _,reg in ipairs({child:GetRegions()}) do
                if reg:GetObjectType()=="FontString" and not reg.quiPvpOwned then
                    local _,sz=reg:GetFont()
                    font(reg,math.max(9,math.min(14,sz or QUI.db.pvp.fontSize)))
                end
            end
        end
    end
end
function P.SkinGladius()
    if not _G.Gladius then return end
    if QUI.db.pvp.enabled and QUI.db.pvp.arena and QUI.db.pvp.arena.enabled then
        if QUI.Arena and QUI.Arena.SuppressExternalGladius then QUI.Arena.SuppressExternalGladius() end
        return
    end
    if _G.GladiusFrame then skinGladiusBox(_G.GladiusFrame,true) end
    for i=1,5 do
        local f=_G["GladiusButtonFrame"..i]
        if f then skinGladiusBox(f,false) end
        local pf=_G["GladiusPetButtonFrame"..i]
        if pf then skinGladiusBox(pf,false) end
    end
end
function P.Reset()
    for _,p in pairs(P.gladiusPanels) do p.quiEnabled=false;p:Hide() end
    for o,s in pairs(P.saved) do
        if s.active then
            s.active=false
            if s.a then o:SetAlpha(s.alpha) end
            if s.f then o:SetFont(unpack(s.font)) end
            if s.c then o:SetTextColor(unpack(s.color)) end
            if s.t then o:SetTexture(s.texture) end
            if s.v then o:SetVertexColor(unpack(s.vertex)) end
            if s.u then o:SetTexCoord(unpack(s.coords)) end
            if s.b then o:SetBackdrop(s.backdrop);o:SetBackdropColor(unpack(s.bg));o:SetBackdropBorderColor(unpack(s.edge)) end
            if s.p then o:ClearAllPoints();for _,a in ipairs(s.points) do o:SetPoint(unpack(a)) end end
            if s.z then o:SetSize(s.width,s.height) elseif s.w then o:SetWidth(s.width) end
            if s.i then o:SetHitRectInsets(unpack(s.hit)) end
            if s.k then o:SetClampedToScreen(s.clamped) end
        end
    end
    for _,p in pairs(P.panels) do p:Hide() end
    for _,r in pairs(P.controls) do r.hover:Hide();if r.icon then r.icon:Hide() end;if r.line then r.line:Hide() end end
    for _,t in pairs(P.tracks) do t:Hide() end
    for _,name in ipairs({"PVPTeam1Highlight","PVPTeam2Highlight","PVPTeam3Highlight"}) do local f=_G[name];if f and f.quiPvpGlow then f.quiPvpGlow:SetAlpha(0) end end
    for scroll in pairs(P.info) do
        local bar=_G[scroll:GetName().."ScrollBar"]
        if scroll.defaultWidth and bar then scroll:SetWidth(scroll.defaultWidth+(bar:IsShown() and 0 or bar:GetWidth()+7)) end
    end
end
function P.Hook()
    for _,name in ipairs({"PVPFrame_Update","PVPFrame_SetFaction","PVPTeam_Update","PVPHonor_Update","PVPTeamDetails_Update","PVPBattleground_UpdateBattlegrounds","PVPBattleground_UpdateInfo",
        "PVPBattleground_UpdateQueueStatus","PVPBattlegroundFrame_UpdateGroupAvailable","PVPBattleground_UpdateJoinButton","PVPFrame_SetJustBG","PVPQueue_UpdateRandomInfo","BattlefieldFrame_Update","ArenaFrame_Update"}) do
        if type(_G[name])=="function" and not P.hooks[name] then P.hooks[name]=true;hooksecurefunc(name,P.Request) end
    end
    local g=_G.Gladius
    if g and not P.hooks.Gladius then
        P.hooks.Gladius=true
        for _,method in ipairs({"CreateFrame","CreateButton","CreatePetButton","UpdateFrame","NewNonPetUnit"}) do
            if type(g[method])=="function" then hooksecurefunc(g,method,function() P.Request() end) end
        end
    end
end
function P.Refresh()
    for _,name in ipairs(roots) do local f=_G[name];if f and InCombatLockdown() and f:IsProtected() then QUI.AfterCombat("pvp-refresh",P.Refresh);return end end
    P.Hook();if not enabled() then P.Reset();return end
    for _,name in ipairs(roots) do dress(_G[name],0) end
    P.Main();P.Teams();P.TeamDetails();P.NPC();P.SkinGladius()
    for i,key in ipairs({"pvp","pvp-team","pvp-battlemaster","pvp-arena"}) do local f=_G[roots[i]];if f then QUI.Movers.Position(key,f) end end
end
function P.Request()
    if P.runner then P.runner:SetScript("OnUpdate",function(self) self:SetScript("OnUpdate",nil);QUI.Call(P.Refresh) end) end
end
function P.Build()
    P.runner=CreateFrame("Frame");P.Hook()
    QUI.On("ADDON_LOADED",function(_,name) if name=="Gladius" then P.Request() end end)
end
QUI.RegisterModule("PVP",P)

-- === INTEGRATED QUI GLADIUS (ARENA FRAMES) ===
do
local A = { frames = {}, dr = {}, trinkets = {}, test = false, testCount = 3, moverPreview = false, hiddenBlizz = false, built = false }
QUI.Arena = A

local IS_MOP = select(4, GetBuildInfo()) >= 40000
local MAX_ARENA = 5
local DR_RESET_TIME = 18

local POWER_COLORS = {
    [0] = {0.22, 0.56, 0.94}, -- Mana
    [1] = {0.88, 0.28, 0.28}, -- Rage
    [2] = {0.96, 0.54, 0.24}, -- Focus
    [3] = {0.95, 0.84, 0.28}, -- Energy
    [6] = {0.26, 0.80, 0.96}, -- Runic Power
}

local CLASS_RU = {
    WARRIOR = "Воин", PALADIN = "Паладин", HUNTER = "Охотник", ROGUE = "Разбойник",
    PRIEST = "Жрец", DEATHKNIGHT = "Рыцарь смерти", SHAMAN = "Шаман", MAGE = "Маг",
    WARLOCK = "Чернокнижник", MONK = "Монах", DRUID = "Друид",
}

-- Key PvP crowd control & immunity spells (shared WotLK 3.3.5a + MoP 5.4.8 IDs)
-- Priority: higher number wins on the class/spec icon overlay.
local CC_SPELLS = {
    -- Immunities (priority 5)
    [45438] = {prio = 5, cat = nil},      -- Ice Block
    [642]   = {prio = 5, cat = nil},      -- Divine Shield
    [19263] = {prio = 5, cat = nil},      -- Deterrence
    [31224] = {prio = 5, cat = nil},      -- Cloak of Shadows
    [48707] = {prio = 5, cat = nil},      -- Anti-Magic Shell
    [1022]  = {prio = 5, cat = nil},      -- Hand of Protection
    [122470]= {prio = 5, cat = nil},      -- Touch of Karma
    -- Cyclone / Banish (priority 4)
    [33786] = {prio = 4, cat = "cyclone"},-- Cyclone
    [710]   = {prio = 4, cat = "cyclone"},-- Banish
    -- Stuns (priority 3)
    [408]   = {prio = 3, cat = "stun"},   -- Kidney Shot
    [1833]  = {prio = 3, cat = "stun"},   -- Cheap Shot
    [853]   = {prio = 3, cat = "stun"},   -- Hammer of Justice
    [105593]= {prio = 3, cat = "stun"},   -- Fist of Justice
    [46968] = {prio = 3, cat = "stun"},   -- Shockwave
    [107570]= {prio = 3, cat = "stun"},   -- Storm Bolt
    [119381]= {prio = 3, cat = "stun"},   -- Leg Sweep
    [44572] = {prio = 3, cat = "stun"},   -- Deep Freeze
    [30283] = {prio = 3, cat = "stun"},   -- Shadowfury
    [5211]  = {prio = 3, cat = "stun"},   -- Mighty Bash
    [22570] = {prio = 3, cat = "stun"},   -- Maim
    [19577] = {prio = 3, cat = "stun"},   -- Intimidation
    [108194]= {prio = 3, cat = "stun"},   -- Asphyxiate
    [91800] = {prio = 3, cat = "stun"},   -- Gnaw
    [47481] = {prio = 3, cat = "stun"},   -- Gnaw (WotLK)
    [89766] = {prio = 3, cat = "stun"},   -- Axe Toss
    [118905]= {prio = 3, cat = "stun"},   -- Static Charge (Capacitor)
    -- Incaps / Polymorphs (priority 3)
    [118]   = {prio = 3, cat = "incap"},  -- Polymorph
    [28271] = {prio = 3, cat = "incap"},  -- Polymorph Turtle
    [28272] = {prio = 3, cat = "incap"},  -- Polymorph Pig
    [61305] = {prio = 3, cat = "incap"},  -- Polymorph Black Cat
    [51514] = {prio = 3, cat = "incap"},  -- Hex
    [3355]  = {prio = 3, cat = "incap"},  -- Freezing Trap
    [6770]  = {prio = 3, cat = "incap"},  -- Sap
    [1776]  = {prio = 3, cat = "incap"},  -- Gouge
    [20066] = {prio = 3, cat = "incap"},  -- Repentance
    [115078]= {prio = 3, cat = "incap"},  -- Paralysis
    [82691] = {prio = 3, cat = "incap"},  -- Ring of Frost
    [19503] = {prio = 3, cat = "incap"},  -- Scatter Shot
    [31661] = {prio = 3, cat = "incap"},  -- Dragon's Breath
    [99]    = {prio = 3, cat = "incap"},  -- Disorienting Roar
    [2637]  = {prio = 3, cat = "incap"},  -- Hibernate
    -- Fears / Blind (priority 3)
    [8122]  = {prio = 3, cat = "fear"},   -- Psychic Scream
    [5782]  = {prio = 3, cat = "fear"},   -- Fear
    [118699]= {prio = 3, cat = "fear"},   -- Fear (MoP)
    [5484]  = {prio = 3, cat = "fear"},   -- Howl of Terror
    [5246]  = {prio = 3, cat = "fear"},   -- Intimidating Shout
    [2094]  = {prio = 3, cat = "fear"},   -- Blind
    [6789]  = {prio = 3, cat = "fear"},   -- Mortal Coil
    [64044] = {prio = 3, cat = "fear"},   -- Psychic Horror
    -- Silences (priority 2)
    [15487] = {prio = 2, cat = "silence"},-- Silence
    [47476] = {prio = 2, cat = "silence"},-- Strangulate
    [81261] = {prio = 2, cat = "silence"},-- Solar Beam
    [1330]  = {prio = 2, cat = "silence"},-- Garrote - Silence
    [34490] = {prio = 2, cat = "silence"},-- Silencing Shot
    [55021] = {prio = 2, cat = "silence"},-- Improved Counterspell
    [116709]= {prio = 2, cat = "silence"},-- Spear Hand Strike Silence
    -- Roots (priority 1)
    [122]   = {prio = 1, cat = "root"},   -- Frost Nova
    [339]   = {prio = 1, cat = "root"},   -- Entangling Roots
    [33395] = {prio = 1, cat = "root"},   -- Freeze (Water Elemental)
    [64695] = {prio = 1, cat = "root"},   -- Earthgrab
    [116706]= {prio = 1, cat = "root"},   -- Disable Root
}

-- PvP Trinkets & racial CC breaks
local TRINKET_SPELLS = {
    [42292]  = 120, -- PvP Trinket
    [59752]  = 120, -- Every Man for Himself
    [7744]   = 120, -- Will of the Forsaken
    [137459] = 120, -- MoP PvP Trinket variant
}

local DR_STAGE_COLOR = {
    [1] = {0.96, 0.80, 0.26}, -- 1/2
    [2] = {0.96, 0.50, 0.18}, -- 1/4
    [3] = {0.94, 0.24, 0.30}, -- IMMUNE
}
local DR_STAGE_LABEL = { [1] = "1/2", [2] = "1/4", [3] = "IMM" }

local TEST_UNITS = {
    {
        name = "Громмаш", class = "WARRIOR", spec = "Оружие",
        icon = "Interface\\Icons\\Ability_Warrior_SavageBlow",
        hp = 0.86, maxHp = 485000, power = 0.62, powerType = 1,
        target = true, focus = false, trinketCd = 0,
        drs = { {icon = "Interface\\Icons\\Spell_Holy_SealOfMight", stage = 1, rem = 14} },
    },
    {
        name = "Джайна", class = "MAGE", spec = "Лёд",
        icon = "Interface\\Icons\\Spell_Frost_FrostBolt02",
        hp = 0.62, maxHp = 412000, power = 0.78, powerType = 0,
        target = false, focus = true, trinketCd = 84,
        cast = {name = "Превращение", icon = "Interface\\Icons\\Spell_Nature_Polymorph", dur = 1.6},
        drs = { {icon = "Interface\\Icons\\Spell_Shadow_PsychicScream", stage = 2, rem = 9} },
    },
    {
        name = IS_MOP and "Чэнь" or "Андуин",
        class = IS_MOP and "MONK" or "PRIEST",
        spec = IS_MOP and "Ткач туманов" or "Послушание",
        icon = IS_MOP and "Interface\\Icons\\spell_monk_mistweaver_spec" or "Interface\\Icons\\Spell_Holy_PowerWordShield",
        hp = 0.94, maxHp = 448000, power = 0.91, powerType = 0,
        target = false, focus = false, trinketCd = 0,
        cc = {icon = "Interface\\Icons\\Spell_Nature_EarthBind", rem = 4.8},
        drs = {
            {icon = "Interface\\Icons\\Ability_Rogue_KidneyShot", stage = 3, rem = 16},
            {icon = "Interface\\Icons\\Spell_Shadow_ImpPhaseShift", stage = 1, rem = 11},
        },
    },
    {
        name = "Сильвана", class = "HUNTER", spec = "Выживание",
        icon = "Interface\\Icons\\Ability_Hunter_Camouflage",
        hp = 0.74, maxHp = 430000, power = 0.55, powerType = 2,
        target = false, focus = false, trinketCd = 41,
        drs = {},
    },
    {
        name = "Гул'дан", class = "WARLOCK", spec = "Колдовство",
        icon = "Interface\\Icons\\Spell_Shadow_DeathCoil",
        hp = 0.51, maxHp = 465000, power = 0.82, powerType = 0,
        target = false, focus = false, trinketCd = 0,
        drs = { {icon = "Interface\\Icons\\Spell_Frost_ChainsOfIce", stage = 1, rem = 12} },
    },
}

local function cfg()
    return QUI.db and QUI.db.pvp and QUI.db.pvp.arena
end

local function isEnabled()
    local p = QUI.db and QUI.db.pvp
    local c = cfg()
    return p and p.enabled and c and c.enabled
end

local function inArena()
    if not IsInInstance then return false end
    local _, instType = IsInInstance()
    return instType == "arena"
end

local function fmtShort(n)
    if not n then return "0" end
    if n >= 1000000 then return string.format("%.1fM", n / 1000000) end
    if n >= 1000 then return string.format("%.0fk", n / 1000) end
    return tostring(math.floor(n))
end

local function fmtTime(sec)
    if not sec or sec <= 0 then return "" end
    if sec >= 60 then
        return string.format("%d:%02d", math.floor(sec / 60), math.floor(sec % 60))
    elseif sec >= 10 then
        return string.format("%d", math.floor(sec + 0.5))
    else
        return string.format("%.1f", sec)
    end
end

local function setClassIcon(tex, classFile, specIcon)
    if specIcon then
        tex:SetTexture(specIcon)
        tex:SetTexCoord(0.07, 0.93, 0.07, 0.93)
        return
    end
    local coords = classFile and CLASS_ICON_TCOORDS and CLASS_ICON_TCOORDS[classFile]
    if coords then
        tex:SetTexture("Interface\\GLUES\\CHARACTERCREATE\\UI-CHARACTERCREATE-CLASSES")
        tex:SetTexCoord(coords[1] + 0.015, coords[2] - 0.015, coords[3] + 0.015, coords[4] - 0.015)
    else
        tex:SetTexture("Interface\\Icons\\INV_Misc_QuestionMark")
        tex:SetTexCoord(0.07, 0.93, 0.07, 0.93)
    end
end

local function trinketTexture()
    local fac = UnitFactionGroup and UnitFactionGroup("player")
    return fac == "Horde" and "Interface\\Icons\\INV_Jewelry_TrinketPVP_01" or "Interface\\Icons\\INV_Jewelry_TrinketPVP_02"
end

local function suppressFrame(f)
    if not f then return end
    if not f.quiArenaHidden then
        f.quiArenaHidden = true
        if f.UnregisterAllEvents then pcall(f.UnregisterAllEvents, f) end
        f:HookScript("OnShow", function(self)
            if isEnabled() then
                self:SetAlpha(0)
                if not InCombatLockdown() then self:Hide() end
            end
        end)
    end
    f:SetAlpha(0)
    if not InCombatLockdown() then f:Hide() end
end

function A.SuppressExternalGladius()
    local g = _G.Gladius
    if g then
        if not g.quiDisabledByQUI then
            g.quiDisabledByQUI = true
            if type(g.Disable) == "function" then pcall(g.Disable, g) end
            if type(g.UnregisterAllEvents) == "function" then pcall(g.UnregisterAllEvents, g) end
            if type(g.HideFrame) == "function" then pcall(g.HideFrame, g) end
        end
        suppressFrame(g.background)
        suppressFrame(g.anchor)
        suppressFrame(_G.GladiusFrame)
        if type(g.buttons) == "table" then
            for _, b in pairs(g.buttons) do suppressFrame(b) end
        end
        for i = 1, 5 do
            suppressFrame(_G["GladiusButtonFramearena" .. i])
            suppressFrame(_G["GladiusButtonFrame" .. i])
            suppressFrame(_G["GladiusPetButtonFrame" .. i])
        end
    end
    local extMover = QUI.Movers and QUI.Movers.entries and QUI.Movers.entries["gladius-ext"]
    if extMover and extMover.handle then extMover.handle:Hide() end
end

local function hideBlizzArena()
    suppressFrame(_G.ArenaEnemyFrames)
    suppressFrame(_G.ArenaPrepFrames)
    for i = 1, 5 do
        suppressFrame(_G["ArenaEnemyFrame" .. i])
        suppressFrame(_G["ArenaPrepFrame" .. i])
        suppressFrame(_G["ArenaEnemyFrame" .. i .. "CastingBar"])
        suppressFrame(_G["ArenaEnemyFrame" .. i .. "PetFrame"])
    end
    A.SuppressExternalGladius()
end

local function makeBorderBox(parent, withShadow)
    local box = CreateFrame("Frame", nil, parent)
    if withShadow then
        local sh = box:CreateTexture(nil, "BACKGROUND")
        sh:SetTexture(QUI.Style.white)
        sh:SetPoint("TOPLEFT", box, "TOPLEFT", -2, 2)
        sh:SetPoint("BOTTOMRIGHT", box, "BOTTOMRIGHT", 2, -3)
        sh:SetVertexColor(0, 0, 0, 0.34)
        box.shadow = sh
    end
    local bg = box:CreateTexture(nil, "BORDER")
    bg:SetTexture(QUI.Style.white); bg:SetAllPoints(box)
    box.bg = bg
    local edges = {}
    for i, sp in ipairs({
        {"TOPLEFT", "TOPRIGHT", true},
        {"BOTTOMLEFT", "BOTTOMRIGHT", true},
        {"TOPLEFT", "BOTTOMLEFT", false},
        {"TOPRIGHT", "BOTTOMRIGHT", false},
    }) do
        local e = box:CreateTexture(nil, "OVERLAY")
        e:SetTexture(QUI.Style.white)
        e:SetPoint(sp[1], box, sp[1], 0, 0)
        e:SetPoint(sp[2], box, sp[2], 0, 0)
        if sp[3] then e:SetHeight(1) else e:SetWidth(1) end
        edges[i] = e
    end
    box.edges = edges
    return box
end

local function paintBox(box, bgCol, bgAlpha, edgeCol, edgeAlpha, thickness)
    if not box then return end
    local th = thickness or 1
    box.bg:SetVertexColor(bgCol[1], bgCol[2], bgCol[3], bgAlpha)
    for i = 1, 4 do
        if i <= 2 then box.edges[i]:SetHeight(th) else box.edges[i]:SetWidth(th) end
        box.edges[i]:SetVertexColor(edgeCol[1], edgeCol[2], edgeCol[3], edgeAlpha)
    end
end

local function createEnemyFrame(index)
    local unit = "arena" .. index
    local btn = CreateFrame("Button", "QurieUIArenaFrame" .. index, A.anchor, "SecureUnitButtonTemplate")
    btn.index = index
    btn.unit = unit
    btn:RegisterForClicks("AnyUp")
    btn:SetAttribute("unit", unit)
    btn:SetAttribute("type1", "target")
    btn:SetAttribute("type2", "focus")
    btn:EnableMouse(true)

    local baseFont = QUI.Style.Font()
    local numFont = QUI.Style.Font("number")

    -- Main QUI themed backdrop panel
    btn.panel = QUI.Style.LightPanel(btn, function()
        return { border = QUI.db.pvp.border, opacity = QUI.db.pvp.opacity }
    end)

    -- Left class/spec icon box + CC overlay + Focus badge
    local cBox = makeBorderBox(btn, true)
    local cIcon = cBox:CreateTexture(nil, "ARTWORK")
    cIcon:SetPoint("TOPLEFT", cBox, "TOPLEFT", 1, -1)
    cIcon:SetPoint("BOTTOMRIGHT", cBox, "BOTTOMRIGHT", -1, 1)
    cBox.icon = cIcon

    local ccShade = cBox:CreateTexture(nil, "OVERLAY")
    ccShade:SetTexture(QUI.Style.white)
    ccShade:SetAllPoints(cIcon)
    ccShade:SetVertexColor(0, 0, 0, 0.52)
    ccShade:Hide()
    cBox.ccShade = ccShade

    local ccTime = cBox:CreateFontString(nil, "OVERLAY")
    ccTime:SetFont(numFont, 15, "OUTLINE")
    ccTime:SetPoint("CENTER", cBox, "CENTER", 0, 0)
    ccTime:SetShadowOffset(1, -1)
    ccTime:SetShadowColor(0, 0, 0, 0.95)
    ccTime:Hide()
    cBox.ccTime = ccTime

    -- Focus badge cleanly tucked into bottom-left corner of spec icon (never overlaps name!)
    local focusBadge = CreateFrame("Frame", nil, cBox)
    focusBadge:SetSize(15, 14)
    focusBadge:SetPoint("BOTTOMLEFT", cBox, "BOTTOMLEFT", 2, 2)
    focusBadge:SetFrameLevel(cBox:GetFrameLevel() + 4)
    local fbBg = focusBadge:CreateTexture(nil, "BACKGROUND")
    fbBg:SetTexture(QUI.Style.white); fbBg:SetAllPoints(focusBadge)
    fbBg:SetVertexColor(0.08, 0.07, 0.09, 0.92)
    local focusTag = focusBadge:CreateFontString(nil, "OVERLAY")
    focusTag:SetFont(numFont, 9, "OUTLINE")
    focusTag:SetPoint("CENTER", focusBadge, "CENTER", 0, 0)
    focusTag:SetText("F")
    focusTag:SetTextColor(0.98, 0.82, 0.28, 1)
    focusBadge:Hide()
    btn.focusBadge = focusBadge
    btn.focusTag = focusTag
    btn.classBox = cBox

    -- Health bar with subtle QUI depth gradient + smooth value animation
    local hp = CreateFrame("StatusBar", nil, btn)
    hp:SetStatusBarTexture(QUI.media .. "bar-center.tga")
    QUI.Style.SmoothStatusBar(hp)
    hp:SetMinMaxValues(0, 1)
    hp:SetSmoothValue(1, true)
    local hpBg = hp:CreateTexture(nil, "BACKGROUND")
    hpBg:SetTexture(QUI.Style.white); hpBg:SetAllPoints(hp)
    hp.bg = hpBg
    local hpGrad = hp:CreateTexture(nil, "ARTWORK")
    hpGrad:SetTexture(QUI.Style.white)
    hpGrad:SetAllPoints(hp)
    if hpGrad.SetGradientAlpha then
        hpGrad:SetGradientAlpha("VERTICAL", 0, 0, 0, 0.28, 1, 0.97, 0.92, 0.09)
    else
        hpGrad:SetVertexColor(0, 0, 0, 0.14)
    end
    hp.grad = hpGrad
    local hpHi = hp:CreateTexture(nil, "OVERLAY")
    hpHi:SetTexture(QUI.Style.white)
    hpHi:SetPoint("TOPLEFT", hp, "TOPLEFT", 0, 0)
    hpHi:SetPoint("TOPRIGHT", hp, "TOPRIGHT", 0, 0)
    hpHi:SetHeight(1)
    hpHi:SetVertexColor(1, 0.97, 0.92, 0.18)
    hp.hi = hpHi
    local targetStrip = hp:CreateTexture(nil, "OVERLAY")
    targetStrip:SetTexture(QUI.Style.white)
    targetStrip:SetPoint("TOPLEFT", hp, "TOPLEFT", 0, 0)
    targetStrip:SetPoint("BOTTOMLEFT", hp, "BOTTOMLEFT", 0, 0)
    targetStrip:SetWidth(3)
    targetStrip:Hide()
    btn.targetStrip = targetStrip
    btn.hp = hp

    -- Power bar with smooth value animation
    local pow = CreateFrame("StatusBar", nil, btn)
    pow:SetStatusBarTexture(QUI.media .. "bar-center.tga")
    QUI.Style.SmoothStatusBar(pow)
    pow:SetMinMaxValues(0, 1)
    pow:SetSmoothValue(1, true)
    local powBg = pow:CreateTexture(nil, "BACKGROUND")
    powBg:SetTexture(QUI.Style.white); powBg:SetAllPoints(pow)
    pow.bg = powBg
    local powGrad = pow:CreateTexture(nil, "ARTWORK")
    powGrad:SetTexture(QUI.Style.white)
    powGrad:SetAllPoints(pow)
    if powGrad.SetGradientAlpha then
        powGrad:SetGradientAlpha("VERTICAL", 0, 0, 0, 0.25, 1, 1, 1, 0.08)
    else
        powGrad:SetVertexColor(0, 0, 0, 0.12)
    end
    btn.power = pow

    local sep = btn:CreateTexture(nil, "OVERLAY")
    sep:SetTexture(QUI.Style.white); sep:SetHeight(1)
    btn.sep = sep

    -- Text overlay frame (above bars)
    local txtHost = CreateFrame("Frame", nil, btn)
    txtHost:SetAllPoints(hp)
    txtHost:SetFrameLevel(hp:GetFrameLevel() + 3)

    local nameTxt = txtHost:CreateFontString(nil, "OVERLAY")
    nameTxt:SetFont(baseFont, 11, "")
    nameTxt:SetPoint("TOPLEFT", txtHost, "TOPLEFT", 7, -4)
    nameTxt:SetJustifyH("LEFT")
    if nameTxt.SetWordWrap then nameTxt:SetWordWrap(false) end
    nameTxt:SetShadowOffset(1, -1); nameTxt:SetShadowColor(0, 0, 0, 0.90)
    btn.nameText = nameTxt

    local pctTxt = txtHost:CreateFontString(nil, "OVERLAY")
    pctTxt:SetFont(numFont, 11, "")
    pctTxt:SetPoint("TOPRIGHT", txtHost, "TOPRIGHT", -7, -4)
    pctTxt:SetJustifyH("RIGHT")
    pctTxt:SetShadowOffset(1, -1); pctTxt:SetShadowColor(0, 0, 0, 0.90)
    btn.pctText = pctTxt

    local specTxt = txtHost:CreateFontString(nil, "OVERLAY")
    specTxt:SetFont(baseFont, 9, "")
    specTxt:SetPoint("BOTTOMLEFT", txtHost, "BOTTOMLEFT", 7, 3)
    specTxt:SetJustifyH("LEFT")
    if specTxt.SetWordWrap then specTxt:SetWordWrap(false) end
    specTxt:SetShadowOffset(1, -1); specTxt:SetShadowColor(0, 0, 0, 0.90)
    btn.specText = specTxt

    local hpTxt = txtHost:CreateFontString(nil, "OVERLAY")
    hpTxt:SetFont(numFont, 9, "")
    hpTxt:SetPoint("BOTTOMRIGHT", txtHost, "BOTTOMRIGHT", -7, 3)
    hpTxt:SetJustifyH("RIGHT")
    hpTxt:SetShadowOffset(1, -1); hpTxt:SetShadowColor(0, 0, 0, 0.90)
    btn.hpText = hpTxt

    -- Target / Focus highlight border
    local hiHost = CreateFrame("Frame", nil, btn)
    hiHost:SetAllPoints(btn)
    hiHost:SetFrameLevel(txtHost:GetFrameLevel() + 2)
    local tEdges = {}
    for i, sp in ipairs({
        {"TOPLEFT", "TOPRIGHT", true},
        {"BOTTOMLEFT", "BOTTOMRIGHT", true},
        {"TOPLEFT", "BOTTOMLEFT", false},
        {"TOPRIGHT", "BOTTOMRIGHT", false},
    }) do
        local e = hiHost:CreateTexture(nil, "OVERLAY")
        e:SetTexture(QUI.Style.white)
        e:SetPoint(sp[1], hiHost, sp[1], 0, 0)
        e:SetPoint(sp[2], hiHost, sp[2], 0, 0)
        e:Hide()
        tEdges[i] = e
    end
    btn.targetEdges = tEdges

    -- Raid target icon (Skull / Moon / etc.) docked crisply on top-center of arena frame
    local rMark = hiHost:CreateTexture(nil, "OVERLAY")
    rMark:SetTexture("Interface\\TargetingFrame\\UI-RaidTargetingIcons")
    rMark:SetSize(18, 18)
    rMark:SetPoint("CENTER", btn, "TOP", 0, 2)
    rMark:Hide()
    btn.raidMark = rMark

    -- PvP Trinket box on the right
    local tBox = makeBorderBox(btn, true)
    local tIcon = tBox:CreateTexture(nil, "ARTWORK")
    tIcon:SetPoint("TOPLEFT", tBox, "TOPLEFT", 1, -1)
    tIcon:SetPoint("BOTTOMRIGHT", tBox, "BOTTOMRIGHT", -1, 1)
    tIcon:SetTexture(trinketTexture())
    tIcon:SetTexCoord(0.08, 0.92, 0.08, 0.92)
    tBox.icon = tIcon

    local tReady = tBox:CreateTexture(nil, "OVERLAY")
    tReady:SetTexture(QUI.Style.white)
    tReady:SetPoint("BOTTOMLEFT", tBox, "BOTTOMLEFT", 1, 1)
    tReady:SetPoint("BOTTOMRIGHT", tBox, "BOTTOMRIGHT", -1, 1)
    tReady:SetHeight(2)
    tReady:SetVertexColor(0.28, 0.88, 0.56, 0.96)
    tBox.readyBar = tReady

    local tShade = tBox:CreateTexture(nil, "OVERLAY")
    tShade:SetTexture(QUI.Style.white)
    tShade:SetAllPoints(tIcon)
    tShade:SetVertexColor(0, 0, 0, 0.64)
    tShade:Hide()
    tBox.shade = tShade

    local tCd = CreateFrame("Cooldown", nil, tBox, "CooldownFrameTemplate")
    tCd:SetAllPoints(tIcon)
    tBox.cd = tCd

    local tTime = tBox:CreateFontString(nil, "OVERLAY")
    tTime:SetFont(numFont, 12, "OUTLINE")
    tTime:SetPoint("CENTER", tBox, "CENTER", 0, 0)
    tTime:SetShadowOffset(1, -1); tTime:SetShadowColor(0, 0, 0, 0.95)
    tTime:Hide()
    tBox.time = tTime
    btn.trinketBox = tBox

    -- 3 DR slots to the right of Trinket
    btn.drSlots = {}
    for d = 1, 3 do
        local dBox = makeBorderBox(btn, true)
        local dIcon = dBox:CreateTexture(nil, "ARTWORK")
        dIcon:SetPoint("TOPLEFT", dBox, "TOPLEFT", 1, -1)
        dIcon:SetPoint("BOTTOMRIGHT", dBox, "BOTTOMRIGHT", -1, 1)
        dIcon:SetTexCoord(0.08, 0.92, 0.08, 0.92)
        dBox.icon = dIcon

        local dShade = dBox:CreateTexture(nil, "OVERLAY")
        dShade:SetTexture(QUI.Style.white)
        dShade:SetAllPoints(dIcon)
        dShade:SetVertexColor(0, 0, 0, 0.34)
        dBox.shade = dShade

        local dPill = dBox:CreateTexture(nil, "OVERLAY")
        dPill:SetTexture(QUI.Style.white)
        dPill:SetPoint("BOTTOMLEFT", dBox, "BOTTOMLEFT", 1, 1)
        dPill:SetPoint("BOTTOMRIGHT", dBox, "BOTTOMRIGHT", -1, 1)
        dPill:SetHeight(10)
        dPill:SetVertexColor(0.06, 0.06, 0.08, 0.82)
        dBox.pill = dPill

        local dStage = dBox:CreateFontString(nil, "OVERLAY")
        dStage:SetFont(numFont, 8, "OUTLINE")
        dStage:SetPoint("BOTTOM", dBox, "BOTTOM", 0, 2)
        dStage:SetShadowOffset(1, -1); dStage:SetShadowColor(0, 0, 0, 0.95)
        dBox.stageText = dStage

        local dTime = dBox:CreateFontString(nil, "OVERLAY")
        dTime:SetFont(numFont, 10, "OUTLINE")
        dTime:SetPoint("TOP", dBox, "TOP", 0, -2)
        dTime:SetShadowOffset(1, -1); dTime:SetShadowColor(0, 0, 0, 0.95)
        dBox.timeText = dTime

        dBox:Hide()
        btn.drSlots[d] = dBox
    end

    -- Built-in enemy cast bar cleanly docked below the main frame
    local castHost = makeBorderBox(btn, true)
    local castIcon = castHost:CreateTexture(nil, "ARTWORK")
    castIcon:SetTexCoord(0.08, 0.92, 0.08, 0.92)
    castHost.icon = castIcon

    local castBar = CreateFrame("StatusBar", nil, castHost)
    castBar:SetStatusBarTexture(QUI.media .. "bar-center.tga")
    castBar:SetMinMaxValues(0, 1)
    castBar:SetValue(0)
    local castHi = castBar:CreateTexture(nil, "ARTWORK")
    castHi:SetTexture(QUI.Style.white)
    castHi:SetPoint("TOPLEFT", castBar, "TOPLEFT", 0, 0)
    castHi:SetPoint("TOPRIGHT", castBar, "TOPRIGHT", 0, 0)
    castHi:SetHeight(1)
    castHi:SetVertexColor(1, 0.98, 0.92, 0.22)
    castHost.bar = castBar

    local castName = castBar:CreateFontString(nil, "OVERLAY")
    castName:SetFont(baseFont, 9, "")
    castName:SetPoint("LEFT", castBar, "LEFT", 5, 0)
    castName:SetJustifyH("LEFT")
    if castName.SetWordWrap then castName:SetWordWrap(false) end
    castName:SetShadowOffset(1, -1); castName:SetShadowColor(0, 0, 0, 0.90)
    castHost.name = castName

    local castTime = castBar:CreateFontString(nil, "OVERLAY")
    castTime:SetFont(numFont, 9, "")
    castTime:SetPoint("RIGHT", castBar, "RIGHT", -5, 0)
    castTime:SetJustifyH("RIGHT")
    castTime:SetShadowOffset(1, -1); castTime:SetShadowColor(0, 0, 0, 0.90)
    castHost.time = castTime

    castHost:Hide()
    btn.cast = castHost

    btn:Hide()
    return btn
end

function A.Layout()
    local c = cfg()
    if not c or not A.anchor then return end
    local th = QUI.Style.Theme()
    local ec = QUI.Style.EdgeColor()
    local glass = QUI.Style.IsGlass()
    local w = c.width or 216
    local h = c.height or 46
    local ph = math.min(h - 20, c.powerHeight or 8)
    local ch = c.castHeight or 15
    local sp = c.spacing or 22
    local gap = 2
    local showClass = c.classIcon ~= false
    local showTrinket = c.trinket ~= false
    local iconW = showClass and h or 0
    local trinketW = showTrinket and h or 0
    local totalW = w + (showClass and (iconW + gap) or 0) + (showTrinket and (trinketW + gap) or 0)
    local step = h + sp

    A.anchor:SetScale(c.scale or 1)
    local visibleSlots = (A.test or A.moverPreview) and math.max(1, math.min(5, A.testCount or 3)) or 3
    A.anchor:SetSize(totalW, step * visibleSlots - math.max(0, sp - ch - 4))

    if A.testHeader then
        local acc = QUI.db.general.accent
        A.testHeader:SetFont(QUI.Style.Font(), 10, "")
        A.testHeader:SetTextColor(acc[1] * 0.55 + th.text[1] * 0.45, acc[2] * 0.55 + th.text[2] * 0.45, acc[3] * 0.55 + th.text[3] * 0.45, 0.95)
        A.testHeader:SetText("QUI Gladius • тест (" .. tostring(visibleSlots) .. " врага)")
        if A.test and not A.moverPreview then A.testHeader:Show() else A.testHeader:Hide() end
    end

    local fSize = QUI.db.pvp.fontSize or 11
    for i = 1, MAX_ARENA do
        local btn = A.frames[i]
        if btn then
            if not InCombatLockdown() then
                btn:ClearAllPoints()
                btn:SetPoint("TOPLEFT", A.anchor, "TOPLEFT", showClass and (iconW + gap) or 0, -(i - 1) * step)
                btn:SetSize(w, h)
            end
            QUI.Style.PaintPanel(btn.panel)

            -- HP & Power inside main block
            btn.hp:ClearAllPoints()
            btn.hp:SetPoint("TOPLEFT", btn, "TOPLEFT", 1, -1)
            btn.hp:SetPoint("TOPRIGHT", btn, "TOPRIGHT", -1, -1)
            btn.hp:SetHeight(math.max(14, h - ph - 3))
            btn.hp.bg:SetVertexColor(th.deepBg[1], th.deepBg[2], th.deepBg[3], glass and 0.65 or 0.92)

            btn.sep:ClearAllPoints()
            btn.sep:SetPoint("TOPLEFT", btn.hp, "BOTTOMLEFT", 0, 0)
            btn.sep:SetPoint("TOPRIGHT", btn.hp, "BOTTOMRIGHT", 0, 0)
            btn.sep:SetVertexColor(0, 0, 0, 0.78)

            btn.power:ClearAllPoints()
            btn.power:SetPoint("TOPLEFT", btn.sep, "BOTTOMLEFT", 0, 0)
            btn.power:SetPoint("BOTTOMRIGHT", btn, "BOTTOMRIGHT", -1, 1)
            btn.power.bg:SetVertexColor(th.deepBg[1], th.deepBg[2], th.deepBg[3], glass and 0.72 or 0.95)

            -- Fonts
            btn.nameText:SetFont(QUI.Style.Font(), fSize, "")
            btn.nameText:SetTextColor(0.98, 0.96, 0.93, 1)
            btn.nameText:SetWidth(math.max(60, w - 60))
            btn.nameText:SetHeight(fSize + 3)
            btn.pctText:SetFont(QUI.Style.Font("number"), fSize, "")
            btn.pctText:SetTextColor(0.98, 0.96, 0.93, 1)
            btn.specText:SetFont(QUI.Style.Font(), math.max(9, fSize - 2), "")
            btn.specText:SetTextColor(0.90, 0.87, 0.83, 0.92)
            btn.specText:SetWidth(math.max(60, w - 68))
            btn.specText:SetHeight(math.max(11, fSize))
            btn.hpText:SetFont(QUI.Style.Font("number"), math.max(9, fSize - 2), "")
            btn.hpText:SetTextColor(0.92, 0.89, 0.85, 0.90)
            btn.focusTag:SetFont(QUI.Style.Font("number"), 9, "OUTLINE")

            -- Class / Spec icon box on left
            if showClass then
                btn.classBox:ClearAllPoints()
                btn.classBox:SetPoint("TOPRIGHT", btn, "TOPLEFT", -gap, 0)
                btn.classBox:SetSize(h, h)
                paintBox(btn.classBox, th.deepBg, glass and 0.65 or 0.94, ec, glass and 0.55 or 0.82, 1)
                btn.classBox.ccTime:SetFont(QUI.Style.Font("number"), math.max(12, math.floor(h * 0.34)), "OUTLINE")
                btn.classBox:Show()
            else
                btn.classBox:Hide()
            end

            -- Trinket box on right
            if showTrinket then
                btn.trinketBox:ClearAllPoints()
                btn.trinketBox:SetPoint("TOPLEFT", btn, "TOPRIGHT", gap, 0)
                btn.trinketBox:SetSize(h, h)
                paintBox(btn.trinketBox, th.deepBg, glass and 0.65 or 0.94, ec, glass and 0.55 or 0.82, 1)
                btn.trinketBox.time:SetFont(QUI.Style.Font("number"), math.max(11, math.floor(h * 0.28)), "OUTLINE")
                btn.trinketBox:Show()
            else
                btn.trinketBox:Hide()
            end

            -- DR slots to the right of trinket (or main frame if trinket hidden)
            local drSize = math.min(28, math.max(24, math.floor(h * 0.60)))
            local drAnchor = showTrinket and btn.trinketBox or btn
            for d = 1, 3 do
                local dBox = btn.drSlots[d]
                dBox:ClearAllPoints()
                dBox:SetPoint("LEFT", drAnchor, "RIGHT", 5 + (d - 1) * (drSize + 4), 0)
                dBox:SetSize(drSize, drSize)
                dBox.timeText:SetFont(QUI.Style.Font("number"), 10, "OUTLINE")
                dBox.stageText:SetFont(QUI.Style.Font("number"), 8, "OUTLINE")
            end

            -- Castbar directly below main block
            btn.cast:ClearAllPoints()
            btn.cast:SetPoint("TOPLEFT", btn, "BOTTOMLEFT", 0, -2)
            btn.cast:SetSize(w, ch)
            paintBox(btn.cast, th.deepBg, glass and 0.72 or 0.95, ec, glass and 0.50 or 0.76, 1)
            btn.cast.icon:ClearAllPoints()
            btn.cast.icon:SetPoint("TOPLEFT", btn.cast, "TOPLEFT", 1, -1)
            btn.cast.icon:SetSize(ch - 2, ch - 2)
            btn.cast.bar:ClearAllPoints()
            btn.cast.bar:SetPoint("TOPLEFT", btn.cast, "TOPLEFT", ch, -1)
            btn.cast.bar:SetPoint("BOTTOMRIGHT", btn.cast, "BOTTOMRIGHT", -1, 1)
            btn.cast.name:SetFont(QUI.Style.Font(), math.max(9, fSize - 2), "")
            btn.cast.name:SetTextColor(0.97, 0.95, 0.92, 1)
            btn.cast.name:SetWidth(math.max(40, w - ch - 44))
            btn.cast.name:SetHeight(ch)
            btn.cast.time:SetFont(QUI.Style.Font("number"), math.max(9, fSize - 2), "")
            btn.cast.time:SetTextColor(0.97, 0.95, 0.92, 1)
        end
    end
end

local function updateHighlight(btn, isTarget, isFocus)
    local acc = QUI.db.general.accent
    local edges = btn.targetEdges
    if isTarget then
        for i = 1, 4 do
            if i <= 2 then edges[i]:SetHeight(2) else edges[i]:SetWidth(2) end
            edges[i]:SetVertexColor(acc[1], acc[2], acc[3], 0.98)
            edges[i]:Show()
        end
        if btn.targetStrip then
            btn.targetStrip:SetVertexColor(acc[1], acc[2], acc[3], 1)
            btn.targetStrip:Show()
        end
    elseif isFocus then
        for i = 1, 4 do
            if i <= 2 then edges[i]:SetHeight(1) else edges[i]:SetWidth(1) end
            edges[i]:SetVertexColor(0.98, 0.80, 0.26, 0.94)
            edges[i]:Show()
        end
        if btn.targetStrip then btn.targetStrip:Hide() end
    else
        for i = 1, 4 do edges[i]:Hide() end
        if btn.targetStrip then btn.targetStrip:Hide() end
    end
    if btn.focusBadge then
        if isFocus then btn.focusBadge:Show() else btn.focusBadge:Hide() end
    end
end

local function updateTrinketVisual(btn, expires, duration)
    local tBox = btn.trinketBox
    if not tBox then return end
    local now = GetTime()
    local rem = expires and (expires - now) or 0
    if rem > 0.2 then
        tBox.icon:SetDesaturated(true)
        tBox.icon:SetVertexColor(0.55, 0.55, 0.55, 1)
        tBox.shade:Show()
        tBox.readyBar:Hide()
        tBox.time:SetText(fmtTime(rem))
        tBox.time:SetTextColor(1, 0.88, 0.45, 1)
        tBox.time:Show()
    else
        tBox.icon:SetDesaturated(false)
        tBox.icon:SetVertexColor(1, 1, 1, 1)
        tBox.shade:Hide()
        tBox.readyBar:Show()
        tBox.time:Hide()
    end
end

local function updateDrVisuals(btn, drList)
    local c = cfg()
    local th = QUI.Style.Theme()
    local showDr = c and c.dr ~= false
    local now = GetTime()
    for d = 1, 3 do
        local slot = btn.drSlots[d]
        local entry = showDr and drList and drList[d]
        if entry and entry.expires and entry.expires > now then
            local rem = entry.expires - now
            local col = DR_STAGE_COLOR[math.min(3, entry.stage or 1)] or DR_STAGE_COLOR[1]
            slot.icon:SetTexture(entry.icon or "Interface\\Icons\\INV_Misc_QuestionMark")
            paintBox(slot, th.deepBg, 0.90, col, 0.95, 1)
            slot.timeText:SetText(string.format("%d", math.ceil(rem)))
            slot.timeText:SetTextColor(1, 1, 1, 1)
            slot.stageText:SetText(DR_STAGE_LABEL[math.min(3, entry.stage or 1)] or "")
            slot.stageText:SetTextColor(col[1], col[2], col[3], 1)
            slot:Show()
        else
            slot:Hide()
        end
    end
end

local function scanUnitCC(unit)
    local bestPrio, bestIcon, bestExp = 0, nil, 0
    local function scan(fn)
        for idx = 1, 40 do
            local name, _, icon, _, _, dur, exp, _, _, _, spellId = fn(unit, idx)
            if not name then break end
            local info = spellId and CC_SPELLS[spellId]
            if info and info.prio >= bestPrio and exp and exp > GetTime() then
                bestPrio, bestIcon, bestExp = info.prio, icon, exp
            end
        end
    end
    scan(UnitDebuff)
    scan(UnitBuff)
    return bestIcon, bestExp
end

local function updateUnitFrame(btn)
    local c = cfg()
    if not c or not isEnabled() then
        if not InCombatLockdown() then btn:Hide() end
        return
    end
    local i = btn.index
    local unit = btn.unit

    if A.test or A.moverPreview then
        local maxT = math.max(1, math.min(5, A.testCount or 3))
        local sample = i <= maxT and TEST_UNITS[i] or nil
        if not sample then
            if not InCombatLockdown() then btn:Hide() end
            return
        end
        if not InCombatLockdown() then btn:Show() end
        btn:SetAlpha(1)
        local cc = RAID_CLASS_COLORS and RAID_CLASS_COLORS[sample.class] or {r = 0.6, g = 0.6, b = 0.6}
        local r, g, b = QUI.Style.Soften(cc.r, cc.g, cc.b)
        btn.hp:SetMinMaxValues(0, 1)
        btn.hp:SetSmoothValue(sample.hp, true)
        btn.hp:SetStatusBarColor(r, g, b, 1)
        local pc = POWER_COLORS[sample.powerType] or POWER_COLORS[0]
        btn.power:SetMinMaxValues(0, 1)
        btn.power:SetSmoothValue(sample.power, true)
        btn.power:SetStatusBarColor(pc[1], pc[2], pc[3], 1)
        btn.nameText:SetText(sample.name)
        btn.pctText:SetText(string.format("%d%%", math.floor(sample.hp * 100 + 0.5)))
        btn.specText:SetText(sample.spec)
        btn.hpText:SetText(fmtShort(sample.maxHp * sample.hp))

        if sample.cc and c.ccOverlay ~= false then
            btn.classBox.icon:SetTexture(sample.cc.icon)
            btn.classBox.icon:SetTexCoord(0.07, 0.93, 0.07, 0.93)
            btn.classBox.ccShade:Show()
            btn.classBox.ccTime:SetText(fmtTime(sample.cc.rem))
            btn.classBox.ccTime:SetTextColor(1, 0.86, 0.35, 1)
            btn.classBox.ccTime:Show()
        else
            setClassIcon(btn.classBox.icon, sample.class, sample.icon)
            btn.classBox.ccShade:Hide()
            btn.classBox.ccTime:Hide()
        end

        updateHighlight(btn, sample.target, sample.focus)
        if btn.raidMark then
            local sampleMark = (i == 1 and 8) or (i == 2 and 5) or nil
            if sampleMark and SetRaidTargetIconTexture then
                SetRaidTargetIconTexture(btn.raidMark, sampleMark)
                btn.raidMark:Show()
            else
                btn.raidMark:Hide()
            end
        end
        local now = GetTime()
        updateTrinketVisual(btn, sample.trinketCd > 0 and (now + sample.trinketCd) or 0, 120)

        local drList = {}
        for _, d in ipairs(sample.drs or {}) do
            table.insert(drList, {icon = d.icon, stage = d.stage, expires = now + d.rem})
        end
        updateDrVisuals(btn, drList)

        if sample.cast and c.casts ~= false then
            local prog = (now % sample.cast.dur) / sample.cast.dur
            btn.cast.icon:SetTexture(sample.cast.icon)
            btn.cast.bar:SetMinMaxValues(0, 1)
            btn.cast.bar:SetValue(prog)
            local acc = QUI.db.general.accent
            btn.cast.bar:SetStatusBarColor(acc[1] * 0.6 + 0.38, acc[2] * 0.5 + 0.30, acc[3] * 0.4 + 0.14, 1)
            btn.cast.name:SetText(sample.cast.name)
            btn.cast.time:SetText(string.format("%.1f", sample.cast.dur * (1 - prog)))
            btn.cast:Show()
        else
            btn.cast:Hide()
        end
        return
    end

    -- Real Arena mode
    local exists = UnitExists(unit)
    local numOpps = GetNumArenaOpponents and GetNumArenaOpponents() or 0
    local numPrep = GetNumArenaOpponentSpecs and GetNumArenaOpponentSpecs() or 0
    local maxShown = math.max(numOpps, numPrep)

    if not inArena() or (not exists and i > maxShown) then
        if not InCombatLockdown() then btn:Hide() end
        return
    end
    if not InCombatLockdown() then btn:Show() end

    local specName, specIcon
    if GetArenaOpponentSpec and GetSpecializationInfoByID then
        local specID = GetArenaOpponentSpec(i)
        if specID and specID > 0 then
            local _, sName, _, sIcon = GetSpecializationInfoByID(specID)
            specName, specIcon = sName, sIcon
        end
    end

    if exists then
        btn:SetAlpha(1)
        local name = UnitName(unit) or ("Враг " .. i)
        local _, classFile = UnitClass(unit)
        local dead = UnitIsDeadOrGhost(unit)
        local hpVal = dead and 0 or (UnitHealth(unit) or 0)
        local hpMax = math.max(1, UnitHealthMax(unit) or 1)
        local powVal = UnitPower(unit) or 0
        local powMax = math.max(1, UnitPowerMax(unit) or 1)
        local powType = UnitPowerType(unit) or 0

        local cc = classFile and RAID_CLASS_COLORS and RAID_CLASS_COLORS[classFile] or {r = 0.6, g = 0.6, b = 0.6}
        local r, g, b = QUI.Style.Soften(cc.r, cc.g, cc.b)
        btn.hp:SetMinMaxValues(0, hpMax)
        btn.hp:SetSmoothValue(hpVal)
        btn.hp:SetStatusBarColor(r, g, b, dead and 0.35 or 1)

        local pc = POWER_COLORS[powType] or POWER_COLORS[0]
        btn.power:SetMinMaxValues(0, powMax)
        btn.power:SetSmoothValue(powVal)
        btn.power:SetStatusBarColor(pc[1], pc[2], pc[3], dead and 0.35 or 1)

        btn.nameText:SetText(name)
        btn.pctText:SetText(dead and "Мёртв" or string.format("%d%%", math.floor(hpVal / hpMax * 100 + 0.5)))
        btn.specText:SetText(specName or (classFile and CLASS_RU[classFile]) or "")
        btn.hpText:SetText(dead and "" or fmtShort(hpVal))

        local ccIcon, ccExp = nil, 0
        if c.ccOverlay ~= false and not dead then
            ccIcon, ccExp = scanUnitCC(unit)
        end
        if ccIcon and ccExp > GetTime() then
            btn.classBox.icon:SetTexture(ccIcon)
            btn.classBox.icon:SetTexCoord(0.07, 0.93, 0.07, 0.93)
            btn.classBox.ccShade:Show()
            btn.classBox.ccTime:SetText(fmtTime(ccExp - GetTime()))
            btn.classBox.ccTime:SetTextColor(1, 0.86, 0.35, 1)
            btn.classBox.ccTime:Show()
        else
            setClassIcon(btn.classBox.icon, classFile, specIcon)
            btn.classBox.ccShade:Hide()
            btn.classBox.ccTime:Hide()
        end

        updateHighlight(btn, UnitIsUnit("target", unit), UnitIsUnit("focus", unit))
        if btn.raidMark then
            local rIdx = GetRaidTargetIndex and GetRaidTargetIndex(unit)
            if rIdx and rIdx >= 1 and rIdx <= 8 and SetRaidTargetIconTexture then
                SetRaidTargetIconTexture(btn.raidMark, rIdx)
                btn.raidMark:Show()
            else
                btn.raidMark:Hide()
            end
        end

        local guid = UnitGUID(unit)
        btn.guid = guid
        local tk = guid and A.trinkets[guid]
        updateTrinketVisual(btn, tk and tk.expires, tk and tk.dur)

        local drList = {}
        local now = GetTime()
        local byCat = guid and A.dr[guid]
        if byCat then
            for cat, entry in pairs(byCat) do
                if entry.expires > now then
                    table.insert(drList, entry)
                else
                    byCat[cat] = nil
                end
            end
            table.sort(drList, function(a, b2) return a.expires > b2.expires end)
        end
        updateDrVisuals(btn, drList)

        -- Castbar update
        if c.casts ~= false then
            local cname, _, _, ctex, startMS, endMS, _, _, notInt = UnitCastingInfo(unit)
            local channeling = false
            if not cname then
                cname, _, _, ctex, startMS, endMS, _, notInt = UnitChannelInfo(unit)
                channeling = cname ~= nil
            end
            if cname and startMS and endMS and endMS > startMS then
                local nowS = GetTime()
                local sS, eS = startMS / 1000, endMS / 1000
                local dur = math.max(0.1, eS - sS)
                local val = channeling and math.max(0, eS - nowS) or math.max(0, nowS - sS)
                btn.cast.icon:SetTexture(ctex or "Interface\\Icons\\INV_Misc_QuestionMark")
                btn.cast.bar:SetMinMaxValues(0, dur)
                btn.cast.bar:SetValue(val)
                if notInt then
                    btn.cast.bar:SetStatusBarColor(0.58, 0.62, 0.70, 1)
                else
                    local acc = QUI.db.general.accent
                    btn.cast.bar:SetStatusBarColor(acc[1] * 0.55 + 0.42, acc[2] * 0.5 + 0.30, acc[3] * 0.4 + 0.14, 1)
                end
                btn.cast.name:SetText(cname)
                btn.cast.time:SetText(string.format("%.1f", math.max(0, eS - nowS)))
                btn.cast:Show()
            else
                btn.cast:Hide()
            end
        else
            btn.cast:Hide()
        end
    else
        -- Stealth / Prep state: enemy exists in bracket but not currently visible
        btn:SetAlpha(0.52)
        btn.hp:SetMinMaxValues(0, 1); btn.hp:SetValue(1)
        btn.hp:SetStatusBarColor(0.35, 0.34, 0.38, 1)
        btn.power:SetMinMaxValues(0, 1); btn.power:SetValue(1)
        btn.power:SetStatusBarColor(0.28, 0.34, 0.46, 1)
        btn.nameText:SetText("Враг " .. i)
        btn.pctText:SetText("")
        btn.specText:SetText(specName or "Незаметность")
        btn.hpText:SetText("")
        setClassIcon(btn.classBox.icon, nil, specIcon)
        btn.classBox.ccShade:Hide(); btn.classBox.ccTime:Hide()
        updateHighlight(btn, false, false)
        if btn.raidMark then btn.raidMark:Hide() end
        btn.cast:Hide()
        updateDrVisuals(btn, nil)
        updateTrinketVisual(btn, 0, 120)
    end
end

function A.UpdateAll()
    for i = 1, MAX_ARENA do
        if A.frames[i] then updateUnitFrame(A.frames[i]) end
    end
end

local function onCombatLog(...)
    if not isEnabled() or not inArena() then return end
    local subevent, srcGUID, destGUID, spellId
    if IS_MOP then
        subevent = select(2, ...)
        srcGUID  = select(4, ...)
        destGUID = select(8, ...)
        spellId  = select(12, ...)
    else
        subevent = select(2, ...)
        srcGUID  = select(3, ...)
        destGUID = select(6, ...)
        spellId  = select(9, ...)
    end
    if not spellId then return end

    if subevent == "SPELL_CAST_SUCCESS" and srcGUID and TRINKET_SPELLS[spellId] then
        local dur = TRINKET_SPELLS[spellId]
        local now = GetTime()
        A.trinkets[srcGUID] = { expires = now + dur, dur = dur }
        for i = 1, MAX_ARENA do
            local btn = A.frames[i]
            if btn and btn.guid == srcGUID and btn.trinketBox and btn.trinketBox.cd then
                btn.trinketBox.cd:SetCooldown(now, dur)
            end
        end
    elseif (subevent == "SPELL_AURA_APPLIED" or subevent == "SPELL_AURA_REFRESH" or subevent == "SPELL_AURA_REMOVED") and destGUID then
        local info = CC_SPELLS[spellId]
        if info and info.cat then
            local byCat = A.dr[destGUID]
            if not byCat then byCat = {}; A.dr[destGUID] = byCat end
            local now = GetTime()
            local cur = byCat[info.cat]
            local _, _, icon = GetSpellInfo(spellId)
            if subevent == "SPELL_AURA_REMOVED" then
                if cur then cur.expires = now + DR_RESET_TIME end
            else
                if not cur or cur.expires <= now then
                    cur = { stage = 1, icon = icon, expires = now + DR_RESET_TIME + 4 }
                    byCat[info.cat] = cur
                else
                    cur.stage = math.min(3, (cur.stage or 1) + 1)
                    cur.icon = icon or cur.icon
                    cur.expires = now + DR_RESET_TIME + 4
                end
            end
        end
    end
end

function A.SetTest(on, count)
    if on and not isEnabled() then
        QUI.Print("Включи «Оформлять окна PvP» и «Встроенный Gladius (QUI)» в /qui arena.")
        return
    end
    A.test = on and true or false
    if count then A.testCount = math.max(1, math.min(5, tonumber(count) or 3)) end
    A.Refresh()
    if QUI.Movers and QUI.Movers.unlocked then QUI.Movers.Refresh() end
    if QUI.Options and QUI.Options.RefreshTheme then QUI.Options.RefreshTheme() end
end

function A.OnMoverToggle(unlocked)
    A.moverPreview = unlocked and true or false
    A.Refresh()
end

function A.Refresh()
    if not A.built then return end
    if InCombatLockdown() then
        QUI.AfterCombat("arena-refresh", A.Refresh)
        return
    end
    if isEnabled() then
        hideBlizzArena()
        local unlocked = QUI.Movers and QUI.Movers.unlocked
        if A.test and not unlocked then
            A.anchor:SetFrameStrata("FULLSCREEN_DIALOG")
            A.anchor:SetFrameLevel(82)
        else
            A.anchor:SetFrameStrata("MEDIUM")
            A.anchor:SetFrameLevel(10)
        end
        QUI.Movers.Position("arena", A.anchor)
        A.Layout()
        A.UpdateAll()
        if A.test or A.moverPreview or inArena() then
            A.anchor:Show()
        else
            A.anchor:Hide()
        end
    else
        A.anchor:Hide()
        for i = 1, MAX_ARENA do
            if A.frames[i] then A.frames[i]:Hide() end
        end
    end
end

function A.Build()
    if A.built then return end
    A.built = true

    local anchor = CreateFrame("Frame", "QurieUIArenaAnchor", UIParent)
    anchor:SetFrameStrata("MEDIUM")
    anchor:SetFrameLevel(10)
    anchor:SetSize(312, 200)
    anchor:SetPoint("CENTER", UIParent, "CENTER", 320, 90)
    anchor:SetClampedToScreen(true)
    A.anchor = anchor

    local hdr = anchor:CreateFontString(nil, "OVERLAY")
    hdr:SetFont(QUI.Style.Font(), 10, "")
    hdr:SetPoint("BOTTOMLEFT", anchor, "TOPLEFT", 2, 5)
    hdr:SetShadowOffset(1, -1); hdr:SetShadowColor(0, 0, 0, 0.9)
    hdr:Hide()
    A.testHeader = hdr

    for i = 1, MAX_ARENA do
        A.frames[i] = createEnemyFrame(i)
    end

    QUI.Movers.Register("arena", anchor, function() return QUI.db.pvp.arena end, {
        label = "Арена (QUI Gladius)",
        position = true,
        restore = true,
        autoPosition = true,
        active = function() return isEnabled() end,
    })
    QUI.Style.RegisterHoverFade("arena", {
        hit = { anchor },
        targets = { anchor },
        keep = function() return A.test end,
        enabled = function() return isEnabled() and QUI.db and QUI.db.pvp and QUI.db.pvp.arena and QUI.db.pvp.arena.fadeOnHover end,
        showInCombat = function() return QUI.db and QUI.db.pvp and QUI.db.pvp.arena and QUI.db.pvp.arena.fadeInCombat end,
    })

    -- Always register /gladius slash commands for integrated QUI Gladius
    SLASH_QUIGLADIUS1 = "/gladius"
    SlashCmdList.QUIGLADIUS = function(msg)
        local cmd, arg = (msg or ""):match("^%s*(%S*)%s*(%S*)")
        cmd = (cmd or ""):lower()
        if cmd == "test" then
            local cnt = tonumber(arg)
            if cnt then A.SetTest(true, cnt) else A.SetTest(not A.test, 3) end
            QUI.Print("Gladius (QUI): тест " .. (A.test and ("включён (" .. (A.testCount or 3) .. " врага).") or "выключен."))
        elseif cmd == "hide" or cmd == "off" then
            A.SetTest(false)
            QUI.Print("Gladius (QUI): тест выключен.")
        elseif cmd == "unlock" then
            if not A.test then A.SetTest(true) end
            QUI.Movers.SetUnlocked(true)
        elseif cmd == "lock" then
            QUI.Movers.SetUnlocked(false)
        else
            if QUI.Options then
                QUI.Options.Open()
                QUI.Options.ShowSection("pvp")
            end
        end
    end

    local ev = CreateFrame("Frame")
    ev:RegisterEvent("ADDON_LOADED")
    ev:RegisterEvent("PLAYER_ENTERING_WORLD")
    ev:RegisterEvent("ARENA_OPPONENT_UPDATE")
    if IS_MOP then ev:RegisterEvent("ARENA_PREP_OPPONENT_SPECIALIZATIONS") end
    ev:RegisterEvent("UNIT_HEALTH")
    ev:RegisterEvent("UNIT_MAXHEALTH")
    ev:RegisterEvent("UNIT_POWER")
    ev:RegisterEvent("UNIT_MAXPOWER")
    ev:RegisterEvent("UNIT_AURA")
    ev:RegisterEvent("PLAYER_TARGET_CHANGED")
    ev:RegisterEvent("PLAYER_FOCUS_CHANGED")
    ev:RegisterEvent("RAID_TARGET_UPDATE")
    ev:RegisterEvent("COMBAT_LOG_EVENT_UNFILTERED")
    ev:SetScript("OnEvent", function(_, event, ...)
        if event == "ADDON_LOADED" then
            local name = ...
            if name == "Blizzard_ArenaUI" and isEnabled() then
                QUI.AfterCombat("arena-hide-blizz", hideBlizzArena)
            end
        elseif event == "PLAYER_ENTERING_WORLD" then
            A.dr = {}
            A.trinkets = {}
            QUI.Call(A.Refresh)
        elseif event == "COMBAT_LOG_EVENT_UNFILTERED" then
            QUI.Call(onCombatLog, ...)
        elseif event == "ARENA_OPPONENT_UPDATE" or event == "ARENA_PREP_OPPONENT_SPECIALIZATIONS" then
            if isEnabled() then
                if not InCombatLockdown() then hideBlizzArena() end
                QUI.Call(A.Refresh)
            end
        elseif isEnabled() and (A.test or A.moverPreview or inArena()) then
            QUI.Call(A.UpdateAll)
        end
    end)

    local acc = 0
    ev:SetScript("OnUpdate", function(_, elapsed)
        if not isEnabled() or (not A.test and not A.moverPreview and not inArena()) then return end
        acc = acc + elapsed
        if acc >= 0.08 then
            acc = 0
            QUI.Call(A.UpdateAll)
        end
    end)
    A.events = ev
end

QUI.RegisterModule("Arena", A)
end
