local _,DUI=...
local P={saved={},panels={},controls={},tracks={},hooks={},watched={},info={},gladiusPanels={}}
DUI.PVP=P
local roots={"PVPParentFrame","PVPTeamDetails","BattlefieldFrame","ArenaFrame"}
local function enabled() return DUI.db.pvp.enabled end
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
    if o then save(o).f=true;o:SetFont(DUI.Style.Font(number and "number" or nil),n or DUI.db.pvp.fontSize,"") end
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
    if frame then for _,o in ipairs({frame:GetRegions()}) do if o:GetObjectType()=="Texture" and not o.duiPvpOwned and o~=except then alpha(o,0) end end end
end
local function config(factor) return function() return {border=DUI.db.pvp.border,opacity=DUI.db.pvp.opacity*(factor or 1)} end end
local function panel(frame,factor)
    if not frame then return end
    local p=P.panels[frame]
    if not p then p=DUI.Style.LightPanel(frame,config(factor));P.panels[frame]=p end
    p:Show();DUI.Style.PaintPanel(p);return p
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
    if not frame or depth>7 or frame.duiLightPanel or frame.duiPvpOwned or frame==_G.PVPDropDown then return end
    for _,o in ipairs({frame:GetRegions()}) do if o:GetObjectType()=="FontString" and not o.duiPvpOwned then font(o,nil,numbers(o)) end end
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
        if measured>available then font(text,math.max(9,DUI.db.pvp.fontSize*available/measured)) end
    end
end
local function control(button,file,rotation)
    if not button then return end
    local r=P.controls[button]
    if not r then
        r={};P.controls[button]=r
        r.hover=button:CreateTexture(nil,"BACKGROUND");r.hover.duiPvpOwned=true;r.hover:SetTexture(DUI.Style.white);r.hover:SetAllPoints(button);r.hover:Hide()
        button:HookScript("OnEnter",function()
            if enabled() then state(button);local c=DUI.db.general.accent;r.hover:SetVertexColor(c[1],c[2],c[3],.12);r.hover:Show() end
        end)
        button:HookScript("OnLeave",function() r.hover:Hide();state(button) end)
        if button.Enable then hooksecurefunc(button,"Enable",function() state(button) end);hooksecurefunc(button,"Disable",function() state(button) end) end
    end
    decor(button);backdrop(button);panel(button,.16)
    if file then
        if not r.icon then r.icon=button:CreateTexture(nil,"OVERLAY");r.icon.duiPvpOwned=true;r.icon:SetPoint("CENTER",button,"CENTER") end
        r.icon:SetTexture(DUI.media..file);r.icon:SetSize(math.max(8,math.min(13,button:GetWidth()-4)),math.max(8,math.min(13,button:GetHeight()-4)))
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
    texture:SetTexture(DUI.Style.white);local c=DUI.db.general.accent;texture:SetVertexColor(c[1],c[2],c[3],.16)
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
        thumb:SetTexture(DUI.Style.white);thumb:SetTexCoord(0,1,0,1);thumb:SetVertexColor(.65,.62,.74,.8);size(thumb,5,24)
    end
    local track=P.tracks[bar]
    if not track then
        track=bar:CreateTexture(nil,"BACKGROUND");track.duiPvpOwned=true;track:SetTexture(DUI.Style.white)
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
    if native then place(native,300,20,"TOP",frame,"TOP",0,-15);font(native,DUI.db.pvp.fontSize+2);color(native,.92,.91,.97);return end
    for _,o in ipairs({frame:GetRegions()}) do
        if o:GetObjectType()=="FontString" and o:GetNumPoints()>0 then
            local point=o:GetPoint();if point=="TOP" then place(o,300,20,"TOP",frame,"TOP",0,-15);font(o,DUI.db.pvp.fontSize+2);color(o,.92,.91,.97) end
        end
    end
end
local function root(frame,key,label,w,h)
    if not frame then return end
    size(frame,w,h);save(frame).i=true;frame:SetHitRectInsets(0,0,0,0)
    DUI.Style.FinishPanel(panel(frame),{enabled=DUI.db.pvp.embellish,intensity=.8})
    if frame.IsClampedToScreen then save(frame).k=true;frame:SetClampedToScreen(true) end
    if not P.watched[frame] then
        P.watched[frame]=true
        frame:HookScript("OnShow",function() DUI.Call(P.Refresh) end)
        frame:HookScript("OnHide",function() for _,r in pairs(P.controls) do r.hover:Hide() end end)
        DUI.Movers.Register(key,frame,function() return DUI.db.pvp end,{label=label,position=true,restore=true,active=function() return enabled() and frame:IsVisible() end})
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
        place(rewards.title,nil,nil,"TOPLEFT",rewards,"TOPLEFT",0,-10);width(rewards.title,available);font(rewards.title,DUI.db.pvp.fontSize+1);color(rewards.title,.93,.92,.98)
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
            if not P.controls[b].line then local l=b:CreateTexture(nil,"OVERLAY");l.duiPvpOwned=true;l:SetTexture(DUI.Style.white);l:SetPoint("BOTTOMLEFT",b,"BOTTOMLEFT",8,2);l:SetPoint("BOTTOMRIGHT",b,"BOTTOMRIGHT",-8,2);l:SetHeight(1);P.controls[b].line=l end
            local c=DUI.db.general.accent;P.controls[b].line:SetVertexColor(c[1],c[2],c[3],(parent.selectedTab or 1)==i and .7 or 0);P.controls[b].line:Show()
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
        local image=_G.PVPBattlegroundFrameBGTex;place(image,328,208,"TOPLEFT",bg,"TOPLEFT",16,-210);alpha(image,DUI.db.pvp.artwork)
        info(_G.PVPBattlegroundFrameInfoScrollFrame,bg,210,208);joinRow(bg,"PVPBattlegroundFrame",432)
        local timer=_G.WintergraspTimer
        place(timer,22,22,"RIGHT",bg,"TOPRIGHT",-16,-48)
        if timer then
            place(timer.texture,22,22,"RIGHT",timer,"RIGHT",0,0);font(timer.text,math.min(11,DUI.db.pvp.fontSize))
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
            if not hl.duiPvpGlow then hl.duiPvpGlow=hl:CreateTexture(nil,"BACKGROUND");hl.duiPvpGlow.duiPvpOwned=true;hl.duiPvpGlow:SetTexture(DUI.Style.white);hl.duiPvpGlow:SetAllPoints(hl) end
            local c=DUI.db.general.accent;hl.duiPvpGlow:SetAlpha(1);hl.duiPvpGlow:SetVertexColor(c[1],c[2],c[3],.10)
        end
        place(_G[name.."TeamType"],260,20,"CENTER",b,"CENTER",0,0)
        place(data,282,74,"TOPLEFT",b,"TOPLEFT",0,0);decor(data)
        for _,f in ipairs({{"Name",154,18,10,-8},{"RatingLabel",52,18,176,-8},{"Rating",42,18,230,-8},{"TypeLabel",70,30,10,-32},
            {"GamesLabel",42,16,88,-32},{"Games",42,16,88,-51},{"WinLossLabel",62,16,138,-32},{"-",14,16,163,-51},{"Wins",22,16,141,-51},{"Loss",22,16,177,-51},
            {"PlayedLabel",64,16,208,-32},{"Played",64,16,208,-51}}) do
            local o=_G[name.."Data"..f[1]];place(o,f[2],f[3],"TOPLEFT",data,"TOPLEFT",f[4],f[5]);font(o,math.min(11,DUI.db.pvp.fontSize),numbers(o or b))
        end
    end
    local toggle=_G.PVPFrameToggleButton;place(toggle,180,22,"TOPRIGHT",frame,"TOPRIGHT",-16,-438);control(toggle)
    place(_G.PVPFrameOffSeason,328,246,"TOPLEFT",frame,"TOPLEFT",16,-186)
    place(_G.PVPFrameBlackFilter,328,246,"TOPLEFT",frame,"TOPLEFT",16,-186)
end
function P.TeamDetails()
    local frame=_G.PVPTeamDetails;if not frame then return end
    root(frame,"pvp-team","Состав команды арены",420,410);decor(frame);close(_G.PVPTeamDetailsCloseButton,frame)
    if not DUI.db.layout["pvp-team"] then place(frame,420,410,"TOPLEFT",_G.PVPParentFrame or _G.PVPFrame,"TOPRIGHT",12,0) end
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
                place(image,328,214,"TOPLEFT",bg,"TOPLEFT",16,-200);alpha(image,DUI.db.pvp.artwork)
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
    local on=enabled() and DUI.db.pvp.gladius
    local p=P.gladiusPanels[frame]
    if not p then
        p=DUI.Style.LightPanel(frame,config(isRoot and 1 or .24))
        p.duiPvpOwned=true
        P.gladiusPanels[frame]=p
    end
    if not on then
        p.duiEnabled=false;p:Hide()
        return
    end
    backdrop(frame)
    p.duiEnabled=true;p:Show()
    DUI.Style.PaintPanel(p,config(isRoot and 1 or .24)())
    if isRoot then DUI.Style.FinishPanel(p,{enabled=DUI.db.pvp.embellish,intensity=.5,headerHeight=20,glint=false}) end
    for _,child in ipairs({frame:GetChildren()}) do
        if not child.duiPvpOwned and not child.duiLightPanel then
            if child:GetObjectType()=="StatusBar" then
                local tex=child:GetStatusBarTexture()
                if tex then local s=save(tex);s.t=true;tex:SetTexture(DUI.media.."bar-center.tga") end
            end
            for _,reg in ipairs({child:GetRegions()}) do
                if reg:GetObjectType()=="FontString" and not reg.duiPvpOwned then
                    local _,sz=reg:GetFont()
                    font(reg,math.max(9,math.min(14,sz or DUI.db.pvp.fontSize)))
                end
            end
        end
    end
end
function P.SkinGladius()
    if not _G.Gladius then return end
    if _G.GladiusFrame then skinGladiusBox(_G.GladiusFrame,true) end
    for i=1,5 do
        local f=_G["GladiusButtonFrame"..i]
        if f then skinGladiusBox(f,false) end
        local pf=_G["GladiusPetButtonFrame"..i]
        if pf then skinGladiusBox(pf,false) end
    end
end
function P.Reset()
    for _,p in pairs(P.gladiusPanels) do p.duiEnabled=false;p:Hide() end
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
    for _,name in ipairs({"PVPTeam1Highlight","PVPTeam2Highlight","PVPTeam3Highlight"}) do local f=_G[name];if f and f.duiPvpGlow then f.duiPvpGlow:SetAlpha(0) end end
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
    for _,name in ipairs(roots) do local f=_G[name];if f and InCombatLockdown() and f:IsProtected() then DUI.AfterCombat("pvp-refresh",P.Refresh);return end end
    P.Hook();if not enabled() then P.Reset();return end
    for _,name in ipairs(roots) do dress(_G[name],0) end
    P.Main();P.Teams();P.TeamDetails();P.NPC();P.SkinGladius()
    for i,key in ipairs({"pvp","pvp-team","pvp-battlemaster","pvp-arena"}) do local f=_G[roots[i]];if f then DUI.Movers.Position(key,f) end end
end
function P.Request()
    if P.runner then P.runner:SetScript("OnUpdate",function(self) self:SetScript("OnUpdate",nil);DUI.Call(P.Refresh) end) end
end
function P.Build()
    P.runner=CreateFrame("Frame");P.Hook()
    DUI.On("ADDON_LOADED",function(_,name) if name=="Gladius" then P.Request() end end)
end
DUI.RegisterModule("PVP",P)
