local _,DUI=...
local N={hooks={},watched={},gossipRows={},trainerRows={},autoText={}}
DUI.NPC=N
local function config(kind)
    return function() local c=DUI.db.npc;return {enabled=c.enabled and c[kind],border=c.border,fontSize=c.fontSize,opacity=c.opacity} end
end
local gossip=DUI.NativeSkin.New(config("gossip"),function() N.Request() end)
local trainer=DUI.NativeSkin.New(config("trainer"),function() N.Request() end)
N.gossip,N.trainer=gossip,trainer
local function capture(ui,o)
    local r=ui.saved[o];if not r or not r.active then return end
    if r.npcPoints then
        local p={};for i=1,o:GetNumPoints() do p[i]={o:GetPoint(i)} end
        local same=#p==#r.npcPoints
        for i,point in ipairs(p) do for j,v in ipairs(point) do if not r.npcPoints[i] or r.npcPoints[i][j]~=v then same=false end end end
        if not same then r.points=p end
    end
    if r.npcSize then
        if o:GetWidth()~=r.npcSize[1] then r.width=o:GetWidth() end
        if o:GetHeight()~=r.npcSize[2] then r.height=o:GetHeight() end
    end
end
local function place(ui,o,w,h,...)
    if not o then return end
    capture(ui,o);ui:Place(o,w,h,...)
    local r=ui.saved[o];r.npcPoints={};for i=1,o:GetNumPoints() do r.npcPoints[i]={o:GetPoint(i)} end
    if w then r.npcSize={o:GetWidth(),o:GetHeight()} end
end
local function auto(ui,o,w,...)
    if not o then return end
    N.autoText[o]=ui;place(ui,o,w,0,...)
end
local function reset(ui,rows)
    for o in pairs(ui.saved) do capture(ui,o) end
    ui:Reset();for o,owner in pairs(N.autoText) do if owner==ui then o:SetHeight(0) end end
    for b,r in pairs(rows or {}) do
        if r.glyph then r.glyph:Hide() end
        if ui==gossip and b:IsShown() and type(_G.GossipResize)=="function" then GossipResize(b) end
    end
end
local function root(ui,f,kind,label,w,h,badge)
    ui:Size(f,w,h);ui:StripChrome(f);ui:Save(f).i=true;f:SetHitRectInsets(0,0,0,0)
    ui:Save(f).k=true;f:SetClampedToScreen(true)
    local p=ui:Panel(f);DUI.Style.FinishPanel(p,{enabled=DUI.db.npc.embellish,intensity=.55,headerHeight=44,glint=false,badge=badge})
    if not N.watched[f] then
        N.watched[f]=true;f:HookScript("OnShow",function() DUI.Call(kind=="gossip" and N.Gossip or N.Trainer) end)
        DUI.Movers.Register("npc-"..kind,f,config(kind),{label=label,position=true,restore=true,active=function() return config(kind)().enabled and f:IsShown() end})
    end
    DUI.Movers.Position("npc-"..kind,f)
end
local function heading(ui,t,f)
    place(ui,t,300,20,"TOP",f,"TOP",0,-14);ui:Font(t,math.min(14,DUI.db.npc.fontSize+2));ui:Color(t,.94,.93,.99,1)
end
local function close(ui,b,f) place(ui,b,20,20,"TOPRIGHT",f,"TOPRIGHT",-8,-8);ui:Button(b,"ui-close.tga") end
function N.GossipRow(b)
    if not b or not config("gossip")().enabled then return end
    local t=b:GetFontString();if not t then return end
    local icon=_G[b:GetName().."GossipIcon"];local red,green,blue=1,1,1
    if icon then red,green,blue=icon:GetVertexColor() end
    local muted=math.max(red,green,blue)<.8;local rgb=muted and {.69,.72,.79} or {.91,.92,.97}
    gossip.shared[t]=true;gossip:Font(t,math.min(14,DUI.db.npc.fontSize));gossip:ReadableInline(t,rgb);gossip:Color(t,rgb[1],rgb[2],rgb[3],1)
    gossip:Width(t,286);place(gossip,t,nil,nil,"LEFT",b,"LEFT",24,0)
    gossip:Size(b,312,math.max(20,t:GetHeight()+8));place(gossip,icon,16,16,"LEFT",b,"LEFT",3,0)
    gossip:Highlight(b:GetHighlightTexture())
    if not N.gossipRows[b] then
        N.gossipRows[b]={}
        for _,event in ipairs({"OnEnter","OnLeave","OnMouseDown","OnMouseUp"}) do b:HookScript(event,function(self) N.GossipRow(self) end) end
    end
end
function N.Gossip()
    local f=_G.GossipFrame;if not f then return end
    if InCombatLockdown() and f:IsProtected() then DUI.AfterCombat("npc-gossip",N.Gossip);return end
    if not config("gossip")().enabled then reset(gossip,N.gossipRows);return end
    root(gossip,f,"gossip","Диалог с NPC",360,470,"ui-chat.tga")
    gossip:Decor(_G.GossipFrameGreetingPanel);gossip:Decor(_G.GossipNpcNameFrame);gossip:Alpha(_G.GossipFramePortrait,0)
    heading(gossip,_G.GossipFrameNpcNameText,f);close(gossip,_G.GossipFrameCloseButton,f)
    local friend=_G.NPCFriendshipStatusBar
    local scrollTop=-54
    if friend and friend:IsShown() then
        gossip:Decor(friend,friend:GetStatusBarTexture());gossip:FlatPanel(friend,.22)
        place(gossip,friend,260,12,"TOP",f,"TOP",0,-42)
        scrollTop=-64
    end
    local scroll=_G.GossipGreetingScrollFrame;local child=_G.GossipGreetingScrollChildFrame
    place(gossip,scroll,312,410+scrollTop,"TOPLEFT",f,"TOPLEFT",16,scrollTop);gossip:Scrollbar(scroll)
    gossip:Width(child,312);auto(gossip,_G.GossipGreetingText,296,"TOPLEFT",child,"TOPLEFT",8,-8)
    gossip:Font(_G.GossipGreetingText);gossip:ReadableInline(_G.GossipGreetingText,{.86,.87,.93});gossip:Color(_G.GossipGreetingText,.86,.87,.93,1)
    for i=1,NUMGOSSIPBUTTONS or 32 do
        local b=_G["GossipTitleButton"..i]
        if b then
            if b:IsShown() then N.GossipRow(b) elseif i<(f.buttonIndex or 1) then gossip:Size(b,312,8) end
            if i==1 then place(gossip,b,nil,nil,"TOPLEFT",_G.GossipGreetingText,"BOTTOMLEFT",-8,-12)
            else place(gossip,b,nil,nil,"TOPLEFT",_G["GossipTitleButton"..(i-1)],"BOTTOMLEFT",0,-3) end
        end
    end
    gossip:Size(_G.GossipSpacerFrame,5,10)
    local goodbye=_G.GossipFrameGreetingGoodbyeButton;place(gossip,goodbye,88,24,"BOTTOMRIGHT",f,"BOTTOMRIGHT",-16,12);gossip:Button(goodbye)
    N.QueueMeasure()
end
local colors={header={.88,.88,.95},available={.57,.82,.64},unavailable={.94,.44,.40},used={.57,.59,.67}}
function N.TrainerRow(b)
    if not b or not config("trainer")().enabled then return end
    local name=b:GetName();local t=b:GetFontString() or _G[name.."Text"];local sub=_G[name.."SubText"]
    local kind,expanded;local id=b:GetID()
    if id and id>0 and _G.ClassTrainerFrame and ClassTrainerFrame:IsShown() and type(GetTrainerServiceInfo)=="function" then local _,_,k,e=GetTrainerServiceInfo(id);kind,expanded=k,e end
    local rgb=colors[kind] or colors.header
    if _G.ClassTrainerFrame and ClassTrainerFrame.selectedService==id and kind~="header" then rgb={.94,.94,.99} end
    for _,o in ipairs({t,sub}) do if o then trainer.shared[o]=true;trainer:Font(o,math.min(12,DUI.db.npc.fontSize));trainer:Color(o,rgb[1],rgb[2],rgb[3],1) end end
    local subWidth=sub and sub:IsShown() and math.min(110,math.max(28,sub:GetStringWidth()+4)) or 0
    place(trainer,t,312-subWidth,16,"LEFT",b,"LEFT",20,0);place(trainer,sub,math.max(1,subWidth),16,"RIGHT",b,"RIGHT",-4,0)
    trainer:Alpha(b:GetNormalTexture(),0);trainer:Alpha(b:GetDisabledTexture(),0)
    local highlight=b:GetHighlightTexture();trainer:Highlight(highlight);place(trainer,highlight,344,16,"TOPLEFT",b,"TOPLEFT",0,0)
    local r=N.trainerRows[b]
    if not r then
        r={glyph=b:CreateTexture(nil,"OVERLAY")};N.trainerRows[b]=r;trainer.owned[r.glyph]=true
        r.glyph:SetTexture(DUI.media.."ui-chevron.tga");r.glyph:SetSize(10,10);r.glyph:SetPoint("LEFT",b,"LEFT",3,0)
        b:HookScript("OnEnter",function(self) N.TrainerRow(self) end);b:HookScript("OnLeave",function(self) N.TrainerRow(self) end)
    end
    if kind=="header" then r.glyph:SetRotation(expanded and 0 or -math.pi/2);r.glyph:SetVertexColor(.8,.82,.91,1);r.glyph:Show() else r.glyph:Hide() end
end
function N.Filter()
    local f=_G.ClassTrainerFrameFilterDropDown;if not f or not config("trainer")().enabled then return end
    place(trainer,f,156,22,"TOPRIGHT",ClassTrainerFrame,"TOPRIGHT",-16,-30);trainer:Decor(f)
    local t=_G.ClassTrainerFrameFilterDropDownText;place(trainer,t,120,18,"LEFT",f,"LEFT",8,0);trainer:Font(t,math.min(12,DUI.db.npc.fontSize));trainer:Color(t,.91,.92,.97,1)
    local b=_G.ClassTrainerFrameFilterDropDownButton;place(trainer,b,156,22,"TOPLEFT",f,"TOPLEFT",0,0);trainer:Button(b,"ui-chevron.tga")
    local p=trainer:Panel(f,.25);p:ClearAllPoints();p:SetAllPoints(f);DUI.Style.PaintPanel(p)
    if b then
        trainer:Save(b).i=true;b:SetHitRectInsets(0,0,0,0);trainer.panels[b]:Hide()
        for _,method in ipairs({"GetNormalTexture","GetPushedTexture","GetHighlightTexture","GetDisabledTexture"}) do local o=b[method] and b[method](b);if o then trainer:Texture(o,nil) end end
        if not b.duiNpcHover then b.duiNpcHover=true;b:HookScript("OnEnter",function() if config("trainer")().enabled then trainer.controls[b].hover:SetVertexColor(.65,.69,.79,.055) end end) end
        local icon=trainer.controls[b].icon;icon:ClearAllPoints();icon:SetPoint("RIGHT",b,"RIGHT",-8,0)
    end
    if DUI.Maps and DUI.Maps.RegisterMenu then DUI.Maps.RegisterMenu(f,config("trainer"),f) end
end
function N.Trainer()
    local f=_G.ClassTrainerFrame;if not f then return end
    if InCombatLockdown() and f:IsProtected() then DUI.AfterCombat("npc-trainer",N.Trainer);return end
    if not config("trainer")().enabled then reset(trainer,N.trainerRows);return end
    -- MoP 5.4.8 ClassTrainerFrame uses HybridScrollFrame (ClassTrainerScrollFrame)
    trainer:StripChrome(f)
    if _G.ClassTrainerFrameInset then trainer:Panel(_G.ClassTrainerFrameInset,.12) end
    local p=trainer:Panel(f)
    DUI.Style.FinishPanel(p,{enabled=DUI.db.npc.embellish,intensity=.55,badge="ui-section-character.tga",headerHeight=44,glint=false})
    trainer:Dress(f,0)
    heading(trainer,_G.ClassTrainerFrameTitleText,f)
    close(trainer,_G.ClassTrainerFrameCloseButton,f)
    if _G.ClassTrainerStatusBar then
        local sb=_G.ClassTrainerStatusBar
        trainer:Decor(sb,sb:GetStatusBarTexture());trainer:FlatPanel(sb,.20)
        if sb:GetStatusBarTexture() then trainer:Texture(sb:GetStatusBarTexture(),DUI.media.."bar-center.tga") end
    end
    N.Filter()
    local scroll=_G.ClassTrainerScrollFrame
    if scroll then
        trainer:Scrollbar(scroll)
        for _,b in ipairs(scroll.buttons or {}) do
            trainer:Decor(b,b.icon);trainer:Panel(b,.14)
            if b.icon then trainer:Coords(b.icon,.07,.93,.07,.93);trainer:Alpha(b.icon,1) end
            if b.lock then trainer:Alpha(b.lock,1) end
            if b.selectedTex then trainer:Highlight(b.selectedTex);trainer:Alpha(b.selectedTex,1) end
        end
    end
    if _G.ClassTrainerTrainButton then trainer:Button(_G.ClassTrainerTrainButton) end
    local step=_G.ClassTrainerFrameSkillStepButton
    if step then
        trainer:Decor(step,step.icon);trainer:Panel(step,.18)
        if step.icon then trainer:Coords(step.icon,.07,.93,.07,.93);trainer:Alpha(step.icon,1) end
    end
    if not DUI.Movers.entries["npc-trainer"] then
        DUI.Movers.Register("npc-trainer",f,config("trainer"),{label="Учитель",position=true,restore=true,active=function() return config("trainer")().enabled and f:IsShown() end})
    end
    DUI.Movers.Position("npc-trainer",f)
end
local function measure(ui,scroll,child,objects)
    if not scroll or not child or not child:IsVisible() or not child.GetTop then return end
    local scale=child:GetEffectiveScale();local top=child:GetTop();if not top then return end
    local height=scroll:GetHeight()
    for _,o in ipairs(objects) do
        if o and o:IsShown() and o.GetBottom then local bottom=o:GetBottom();if bottom then height=math.max(height,(top*scale-bottom*(o.GetEffectiveScale and o:GetEffectiveScale() or o:GetParent():GetEffectiveScale()))/scale+12) end end
    end
    ui:Size(child,ui==gossip and 312 or 344,height)
    if scroll.UpdateScrollChildRect then scroll:UpdateScrollChildRect() end
end
function N.Measure()
    if config("gossip")().enabled then
        local objects={_G.GossipGreetingText};for i=1,NUMGOSSIPBUTTONS or 32 do if _G["GossipTitleButton"..i] then objects[#objects+1]=_G["GossipTitleButton"..i] end end
        if _G.GossipSpacerFrame then objects[#objects+1]=GossipSpacerFrame end
        measure(gossip,_G.GossipGreetingScrollFrame,_G.GossipGreetingScrollChildFrame,objects)
    end
end
function N.QueueMeasure() if N.measure then N.measure:SetScript("OnUpdate",function(self) self:SetScript("OnUpdate",nil);DUI.Call(N.Measure) end) end end
function N.Hook()
    for _,name in ipairs({"GossipFrameUpdate","GossipFrameAvailableQuestsUpdate","GossipFrameActiveQuestsUpdate","GossipFrameOptionsUpdate"}) do if type(_G[name])=="function" and not N.hooks[name] then N.hooks[name]=true;hooksecurefunc(name,function() DUI.Call(N.Gossip) end) end end
    if type(_G.GossipResize)=="function" and not N.hooks.GossipResize then N.hooks.GossipResize=true;hooksecurefunc("GossipResize",function(b) if b and (b:GetName() or ""):find("GossipTitleButton",1,true)==1 then DUI.Call(N.GossipRow,b) end end) end
    for _,name in ipairs({"ClassTrainerFrame_Update","ClassTrainer_SetSelection"}) do if type(_G[name])=="function" and not N.hooks[name] then N.hooks[name]=true;hooksecurefunc(name,function() DUI.Call(N.Trainer) end) end end
    if type(_G.ClassTrainerFrameFilterDropDown_OnLoad)=="function" and not N.hooks.ClassTrainerFrameFilterDropDown_OnLoad then N.hooks.ClassTrainerFrameFilterDropDown_OnLoad=true;hooksecurefunc("ClassTrainerFrameFilterDropDown_OnLoad",function() DUI.Call(N.Filter) end) end
    if type(_G.UIDropDownMenu_Initialize)=="function" and not N.hooks.UIDropDownMenu_Initialize then N.hooks.UIDropDownMenu_Initialize=true;hooksecurefunc("UIDropDownMenu_Initialize",function(f) if f==_G.ClassTrainerFrameFilterDropDown then DUI.Call(N.Filter) end end) end
    if type(_G.ToggleDropDownMenu)=="function" and not N.hooks.ToggleDropDownMenu then N.hooks.ToggleDropDownMenu=true;hooksecurefunc("ToggleDropDownMenu",function() if UIDROPDOWNMENU_OPEN_MENU==_G.ClassTrainerFrameFilterDropDown and config("trainer")().enabled then N.Filter();if DUI.Maps then DUI.Maps.Menus() end end end) end
end
function N.Refresh() N.Hook();N.Gossip();N.Trainer() end
function N.Request() if N.runner then N.runner:SetScript("OnUpdate",function(self) self:SetScript("OnUpdate",nil);DUI.Call(N.Refresh) end) end end
function N.Build()
    N.runner=CreateFrame("Frame");N.measure=CreateFrame("Frame");N.Hook()
    DUI.On("ADDON_LOADED",function(_,name) if name=="Blizzard_TrainerUI" then DUI.Call(N.Refresh) end end)
end
DUI.RegisterModule("NPC",N)
