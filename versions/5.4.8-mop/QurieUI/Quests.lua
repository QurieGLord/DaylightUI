local _,QUI=...
local Q={hooks={},watched={},rows={},sharedNodes={},greetings={},bgs={}}
QUI.Quests=Q
local ui=QUI.NativeSkin.New(function() return QUI.db.quests end,function() Q.Request() end)
Q.skin=ui
local rootNames={"QuestLogFrame","QuestLogDetailFrame","QuestFrame"}
local infoNames={"QuestInfoTitleHeader","QuestInfoDescriptionHeader","QuestInfoObjectivesHeader","QuestInfoRewardsHeader","QuestInfoDescriptionText","QuestInfoObjectivesText","QuestInfoRewardText","QuestInfoGroupSize",
    "QuestInfoObjectivesFrame","QuestInfoRequiredMoneyFrame","QuestInfoTimerFrame","QuestInfoRewardsFrame","QuestInfoReputationsFrame","QuestInfoFadingFrame"}
local function enabled() return QUI.db.quests.enabled end
local function target(o)
    local p=o
    for i=1,16 do
        if not p then return end
        for _,name in ipairs(rootNames) do if enabled() and p==_G[name] then return p end end
        if QUI.db.maps.enabled and p==_G.WorldMapFrame then return p end
        p=p.GetParent and p:GetParent()
    end
end
local function ensureBg(key,parent)
    local bg=Q.bgs[key]
    if not bg then
        bg=CreateFrame("Frame",nil,parent);bg:EnableMouse(false);ui.owned[bg]=true;Q.bgs[key]=bg
    end
    if bg:GetParent()~=parent then bg:SetParent(parent) end
    return bg
end
local function root(frame,key,label,w,h)
    if not frame then return end
    ui:Size(frame,w,h);local p=ui:Panel(frame);ui:StripChrome(frame)
    QUI.Style.FinishPanel(p,{enabled=QUI.db.quests.embellish,headerHeight=38,glint=true,glintY=38,intensity=.55})
    if frame.GetHitRectInsets then ui:Save(frame).i=true;frame:SetHitRectInsets(0,0,0,0) end
    if frame.IsClampedToScreen then ui:Save(frame).k=true;frame:SetClampedToScreen(true) end
    if not Q.watched[frame] then
        Q.watched[frame]=true
        frame:HookScript("OnShow",function() QUI.Call(Q.Refresh) end)
        frame:HookScript("OnHide",function() for _,r in pairs(ui.controls) do r.hover:Hide() end end)
        QUI.Movers.Register(key,frame,function() return QUI.db.quests end,{label=label,position=true,restore=true,active=function() return enabled() and frame:IsVisible() end})
    end
    QUI.Movers.Position(key,frame)
end
function Q.Greeting(button)
    if not enabled() or not button then return end
    local caption=button:GetFontString();if not caption then return end
    local icon=_G[button:GetName().."QuestIcon"];local r,g,b=1,1,1
    if icon then r,g,b=icon:GetVertexColor() end
    local muted=math.max(r,g,b)<.8
    local rgb=muted and {.72,.74,.81} or {.93,.92,.98}
    ui:Font(caption);ui:ReadableInline(caption,rgb);ui:Color(caption,rgb[1],rgb[2],rgb[3],1)
end
local function close(b,owner)
    if b and owner and b:GetFrameLevel() < owner:GetFrameLevel() + 8 then b:SetFrameLevel(owner:GetFrameLevel() + 8) end
    ui:Place(b,20,20,"TOPRIGHT",owner,"TOPRIGHT",-9,-9);ui:Button(b,"ui-close.tga")
end
local function heading(t,owner)
    local th=QUI.Style.Theme()
    if t then ui:Place(t,math.max(180,(owner:GetWidth() or 360)-80),20,"TOP",owner,"TOP",0,-10);ui:Font(t,QUI.db.quests.fontSize+2);ui:Color(t,th.text[1],th.text[2],th.text[3],1);t:SetJustifyH("CENTER") end
end
local function infoConfig(o) return target(o)==_G.WorldMapFrame and QUI.db.maps or QUI.db.quests end
local function text(o,title)
    if not o then return end
    local cfg=infoConfig(o)
    local th=QUI.Style.Theme();local c=QUI.db.general.accent
    ui:Font(o,cfg.fontSize+(title and 1 or 0),(o:GetName() or ""):find("Amount$") or (o:GetName() or ""):find("Count$"))
    local r,g,b=ui:NativeColor(o)
    if title then
        ui:Color(o,c[1]*0.42+th.text[1]*0.58,c[2]*0.42+th.text[2]*0.58,c[3]*0.42+th.text[3]*0.58,1)
    elseif math.max(r or 0,g or 0,b or 0)<.35 then
        ui:Color(o,th.text[1],th.text[2],th.text[3],1)
    end
end
local function reward(button)
    if not button then return end
    local name=button:GetName();local icon=name and _G[name.."IconTexture"]
    if not icon then return end
    -- LargeItemButtonTemplate has an icon on the left and a text area on the right.
    -- Keep all reward IDs/types, tooltip scripts, texture data, counts and red tints.
    ui:Decor(button,icon);ui:Panel(button,.20);ui:Alpha(_G[name.."NameFrame"],0)
    ui:Place(icon,34,34,"LEFT",button,"LEFT",4,0);ui:Coords(icon,.07,.93,.07,.93);ui:Alpha(icon,1)
    local label=_G[name.."Name"];ui:Place(label,98,36,"LEFT",button,"LEFT",44,0);text(label)
    local count=_G[name.."Count"];ui:Font(count,math.min(12,infoConfig(button).fontSize),true)
end
function Q.Shared()
    local seen={}
    local function visit(o,depth)
        if not o or seen[o] or depth>10 or ui.owned[o] or o.quiLightPanel then return end
        seen[o]=true;ui.shared[o]=true;Q.sharedNodes[o]=true
        if not target(o) then ui:Restore(o)
        elseif o:GetObjectType()=="FontString" then
            local name=o:GetName() or ""
            if name:match("^QuestInfoObjective%d+$") then
                local r,g,b=ui:NativeColor(o);ui:Font(o,infoConfig(o).fontSize)
                if r and r>.1 and r<.3 and g==r and b==r then ui:Color(o,.56,.76,.61,1) else ui:Color(o,.88,.87,.94,1) end
            elseif name=="QuestInfoRequiredMoneyText" then
                local r=ui:NativeColor(o);ui:Font(o,infoConfig(o).fontSize)
                if r and r<.1 then ui:Color(o,.95,.42,.34,1) else ui:Color(o,.86,.85,.91,1) end
            else text(o,name:find("Header$")~=nil) end
        elseif (o:GetName() or ""):match("^QuestInfoItem%d+$") then reward(o) end
        if o.GetRegions then for _,r in ipairs({o:GetRegions()}) do visit(r,depth+1) end end
        if o.GetChildren then for _,child in ipairs({o:GetChildren()}) do visit(child,depth+1) end end
    end
    for _,name in ipairs(infoNames) do visit(_G[name],0) end
    local highlight=_G.QuestInfoItemHighlight
    if highlight then
        ui.shared[highlight]=true;Q.sharedNodes[highlight]=true
        if target(highlight) then
            ui:Decor(highlight)
            if not Q.choiceRim then
                Q.choiceRim=CreateFrame("Frame",nil,highlight);ui.owned[Q.choiceRim]=true;Q.choiceRim:EnableMouse(false);Q.choiceRim.lines={}
                for i=1,4 do local t=Q.choiceRim:CreateTexture(nil,"OVERLAY");t:SetTexture(QUI.Style.white);Q.choiceRim.lines[i]=t end
            end
            local _,item=highlight:GetPoint()
            if item and item.GetObjectType and item:GetObjectType()=="Button" and target(item) then
                Q.choiceRim:ClearAllPoints();Q.choiceRim:SetAllPoints(item);Q.choiceRim:SetFrameLevel(math.max(highlight:GetFrameLevel()+1,item:GetFrameLevel()+3))
                local c=QUI.db.general.accent;local stroke=QUI.Style.Snap(infoConfig(item).border,item)
                local w,h=item:GetWidth(),item:GetHeight()
                local pieces={{1,-1,w-2,stroke},{1,-h+1+stroke,w-2,stroke},{1,-1-stroke,stroke,h-2-stroke*2},{w-1-stroke,-1-stroke,stroke,h-2-stroke*2}}
                for i,p in ipairs(pieces) do local t=Q.choiceRim.lines[i];t:ClearAllPoints();t:SetPoint("TOPLEFT",item,"TOPLEFT",p[1],p[2]);t:SetSize(math.max(.01,p[3]),math.max(.01,p[4]));t:SetVertexColor(c[1],c[2],c[3],.75) end
                Q.choiceRim:Show()
            else Q.choiceRim:Hide() end
        else
            ui:Restore(highlight);for _,r in ipairs({highlight:GetRegions()}) do if not ui.owned[r] then ui:Restore(r) end end
            if Q.choiceRim then Q.choiceRim:Hide() end
        end
    end
end
function Q.Journal()
    local th=QUI.Style.Theme()
    local f=_G.QuestLogFrame
    if f then
        root(f,"quest-log","Журнал заданий",708,480);heading(_G.QuestLogTitleText,f);close(_G.QuestLogFrameCloseButton,f)
        local leftBg=ensureBg("logLeft",f)
        leftBg:ClearAllPoints();leftBg:SetPoint("TOPLEFT",f,"TOPLEFT",14,-74);leftBg:SetPoint("BOTTOMLEFT",f,"BOTTOMLEFT",14,44);leftBg:SetWidth(326)
        leftBg:SetFrameLevel(f:GetFrameLevel()+1);leftBg:Show();ui:Panel(leftBg,.12)

        local rightBg=ensureBg("logRight",f)
        rightBg:ClearAllPoints();rightBg:SetPoint("TOPLEFT",leftBg,"TOPRIGHT",8,0);rightBg:SetPoint("BOTTOMRIGHT",f,"BOTTOMRIGHT",-14,44)
        rightBg:SetFrameLevel(f:GetFrameLevel()+1);rightBg:Show();ui:Panel(rightBg,.12)

        ui:Place(_G.QuestLogFrameCancelButton,96,24,"BOTTOMRIGHT",f,"BOTTOMRIGHT",-14,12);ui:Button(_G.QuestLogFrameCancelButton)
        ui:Place(_G.EmptyQuestLogFrame,300,348,"TOPLEFT",leftBg,"TOPLEFT",6,-6);ui:Decor(_G.EmptyQuestLogFrame)
        local list=_G.QuestLogScrollFrame
        ui:Place(list,300,350,"TOPLEFT",leftBg,"TOPLEFT",6,-6);ui:Scrollbar(list,3)
        for _,b in ipairs(list and list.buttons or {}) do
            local r=Q.rows[b]
            if not r then r={};Q.rows[b]=r;r.expand=b:CreateTexture(nil,"OVERLAY");ui.owned[r.expand]=true;r.expand:SetTexture(QUI.media.."ui-chevron.tga");r.expand:SetSize(10,10);r.expand:SetPoint("LEFT",b,"LEFT",4,0) end
            ui:Width(b,296);local normal=b:GetNormalTexture();local file=normal and normal:GetTexture()
            if b.isHeader then
                r.expand:SetRotation(type(file)=="string" and file:lower():find("plusbutton",1,true) and -math.pi/2 or 0)
                r.expand:SetVertexColor(th.icon[1],th.icon[2],th.icon[3],1);r.expand:Show()
            else r.expand:Hide() end
            ui:Alpha(normal,0);ui:Alpha(b:GetHighlightTexture(),0)
            local caption=b.normalText or b:GetFontString();ui:Font(caption,math.min(12,QUI.db.quests.fontSize));ui:Font(b.tag,math.min(11,QUI.db.quests.fontSize));ui:Font(b.groupMates,math.min(11,QUI.db.quests.fontSize))
            local group=b.groupMates and b.groupMates:IsShown() and b.groupMates:GetStringWidth()+4 or 0
            local tag=b.tag and b.tag:IsShown() and b.tag:GetStringWidth()+4 or 0
            local checked=b.check and b.check:IsShown() and 18 or 0
            local left=b.isHeader and 20 or 8+group
            ui:Place(caption,math.max(30,296-left-tag-checked-6),16,"LEFT",b,"LEFT",left,0)
            if b.check then ui:Texture(b.check,QUI.media.."ui-check.tga") end
        end
        ui:Texture(_G.QuestLogSkillHighlight,QUI.Style.white);local c=QUI.db.general.accent;ui:Vertex(_G.QuestLogSkillHighlight,c[1],c[2],c[3],.20);ui:Alpha(_G.QuestLogSkillHighlight,1)
        ui:Place(_G.QuestLogCount,500,20,"TOPLEFT",f,"TOPLEFT",16,-46);ui:Decor(_G.QuestLogCount)
        ui:Place(_G.QuestLogQuestCount,210,18,"LEFT",_G.QuestLogCount or f,"LEFT",0,0)
        ui:Place(_G.QuestLogDailyQuestCount,260,18,"LEFT",_G.QuestLogCount or f,"LEFT",216,0)
        if _G.QuestLogQuestCount then ui:Color(_G.QuestLogQuestCount,th.muted[1],th.muted[2],th.muted[3],1) end
        if _G.QuestLogDailyQuestCount then ui:Color(_G.QuestLogDailyQuestCount,th.muted[1],th.muted[2],th.muted[3],1) end
    end
    local detached=_G.QuestLogDetailFrame
    if detached then
        root(detached,"quest-detail","Описание задания",364,480);heading(_G.QuestLogDetailTitleText,detached);close(_G.QuestLogDetailFrameCloseButton,detached)
        if _G.QuestLogDetailInset then ui:Decor(_G.QuestLogDetailInset);ui:Backdrop(_G.QuestLogDetailInset) end
        local detBg=ensureBg("detBg",detached)
        detBg:ClearAllPoints();detBg:SetPoint("TOPLEFT",detached,"TOPLEFT",14,-48);detBg:SetPoint("BOTTOMRIGHT",detached,"BOTTOMRIGHT",-14,44)
        detBg:SetFrameLevel(detached:GetFrameLevel()+1);detBg:Show();ui:Panel(detBg,.12)
    end
    if _G.QuestLogFrameCompleteButton then ui:Button(_G.QuestLogFrameCompleteButton) end
    local scroll=_G.QuestLogDetailScrollFrame
    if scroll then
        local parent=scroll:GetParent();local attached=parent==f
        if attached and Q.bgs.logRight then ui:Place(scroll,320,350,"TOPLEFT",Q.bgs.logRight,"TOPLEFT",6,-6)
        elseif parent==detached and Q.bgs.detBg then ui:Place(scroll,310,376,"TOPLEFT",Q.bgs.detBg,"TOPLEFT",6,-6) end
        ui:Scrollbar(scroll,3)
    end
    local controls=_G.QuestLogControlPanel
    if controls then
        local owner=controls:GetParent()
        if owner==f or owner==detached then
            ui:Place(controls,326,24,"BOTTOMLEFT",owner,"BOTTOMLEFT",14,12)
            for _,entry in ipairs({{"AbandonButton",114,0},{"PushQuestButton",96,118},{"TrackButton",108,218}}) do
                local b=_G["QuestLogFrame"..entry[1]];ui:Place(b,entry[2],24,"LEFT",controls,"LEFT",entry[3],0);ui:Button(b)
            end
        end
    end
    local map=_G.QuestLogFrameShowMapButton
    if map and target(map) then
        ui:Place(map,116,22,"TOPRIGHT",map:GetParent(),"TOPRIGHT",-14,-45)
        if map.text then ui:Alpha(map.text,1) end
        ui:Button(map)
    end
end
function Q.NPC()
    local f=_G.QuestFrame;if not f then return end
    root(f,"quest-npc","Задания у NPC",364,480);ui:Alpha(_G.QuestFramePortrait,0);close(_G.QuestFrameCloseButton,f)
    local npcBg=ensureBg("npcBg",f)
    npcBg:ClearAllPoints();npcBg:SetPoint("TOPLEFT",f,"TOPLEFT",14,-48);npcBg:SetPoint("BOTTOMRIGHT",f,"BOTTOMRIGHT",-14,46)
    npcBg:SetFrameLevel(f:GetFrameLevel()+1);npcBg:Show();ui:Panel(npcBg,.12)
    local th=QUI.Style.Theme()
    ui:Place(_G.QuestNpcNameFrame,280,20,"TOP",f,"TOP",0,-10)
    if _G.QuestFrameNpcNameText then
        ui:Place(_G.QuestFrameNpcNameText,280,20,"CENTER",_G.QuestNpcNameFrame or f,"CENTER",0,0)
        ui:Font(_G.QuestFrameNpcNameText,QUI.db.quests.fontSize+2)
        ui:Color(_G.QuestFrameNpcNameText,th.text[1],th.text[2],th.text[3],1)
    end
    for _,mode in ipairs({"Greeting","Detail","Progress","Reward"}) do
        local p=_G["QuestFrame"..mode.."Panel"];ui:Place(p,364,480,"TOPLEFT",f,"TOPLEFT",0,0);ui:Decor(p)
        local scroll=_G["Quest"..mode.."ScrollFrame"];ui:Place(scroll,310,374,"TOPLEFT",npcBg,"TOPLEFT",6,-6);ui:Scrollbar(scroll,3)
    end
    local btnW=164
    for _,entry in ipairs({{"AcceptButton","BOTTOMLEFT",14},{"DeclineButton","BOTTOMRIGHT",-14},{"CompleteButton","BOTTOMLEFT",14},{"GoodbyeButton","BOTTOMRIGHT",-14},{"CompleteQuestButton","BOTTOMLEFT",14},{"CancelButton","BOTTOMRIGHT",-14}}) do
        local b=_G["QuestFrame"..entry[1]];ui:Place(b,btnW,24,entry[2],f,entry[2],entry[3],12);ui:Button(b)
    end
    ui:Place(_G.QuestFrameGreetingGoodbyeButton,btnW,24,"BOTTOMRIGHT",f,"BOTTOMRIGHT",-14,12);ui:Button(_G.QuestFrameGreetingGoodbyeButton)
    for _,name in ipairs({"GreetingText","CurrentQuestsText","AvailableQuestsText","QuestProgressTitleText","QuestProgressText","QuestProgressRequiredItemsText"}) do text(_G[name],name=="QuestProgressTitleText" or name=="CurrentQuestsText" or name=="AvailableQuestsText") end
    local money=_G.QuestProgressRequiredMoneyText
    if money then local r=ui:NativeColor(money);ui:Font(money);if r and r<.1 then ui:Color(money,.95,.42,.34,1) else ui:Color(money,.86,.85,.91,1) end end
    ui:Alpha(_G.QuestGreetingFrameHorizontalBreak,0)
    for i=1,32 do
        local b=_G["QuestTitleButton"..i]
        if b then
            Q.Greeting(b)
            if not Q.greetings[b] then
                Q.greetings[b]=true
                b:HookScript("OnEnter",function(self) Q.Greeting(self) end)
                b:HookScript("OnLeave",function(self) Q.Greeting(self) end)
            end
            ui:Highlight(b:GetHighlightTexture()) -- keep the quest status icon and its live tint
        end
    end
    for i=1,6 do reward(_G["QuestProgressItem"..i]) end
    if _G.QuestNPCModel then
        ui:StripChrome(_G.QuestNPCModel);ui:Panel(_G.QuestNPCModel,.85)
        if _G.QuestNPCModelTextFrame then ui:StripChrome(_G.QuestNPCModelTextFrame);ui:Panel(_G.QuestNPCModelTextFrame,.85) end
    end
end
local function contentHeight(child)
    local top=child.GetTop and child:GetTop();if not top then return end
    local scale=child:GetEffectiveScale();top=top*scale;local height=0
    local function visit(o,depth)
        if depth>10 or ui.owned[o] or o.quiLightPanel or not o:IsShown() then return end
        local bottom=o.GetBottom and o:GetBottom()
        if bottom then
            local s=o.GetEffectiveScale and o:GetEffectiveScale() or o:GetParent():GetEffectiveScale()
            height=math.max(height,(top-bottom*s)/scale)
        end
        if o.GetRegions then for _,r in ipairs({o:GetRegions()}) do if r:GetObjectType()=="FontString" then visit(r,depth+1) end end end
        if o.GetChildren then for _,c in ipairs({o:GetChildren()}) do visit(c,depth+1) end end
    end
    for _,r in ipairs({child:GetRegions()}) do if r:GetObjectType()=="FontString" then visit(r,0) end end
    for _,c in ipairs({child:GetChildren()}) do visit(c,0) end
    return height+10
end
function Q.Measure()
    if not enabled() then return end
    for _,prefix in ipairs({"QuestLogDetail","QuestGreeting","QuestDetail","QuestProgress","QuestReward"}) do
        local scroll=_G[prefix.."ScrollFrame"];local child=_G[prefix.."ScrollChildFrame"]
        if scroll and child and child:IsVisible() and target(child) then
            local h=contentHeight(child)
            if h then ui:Size(child,300,math.max(scroll:GetHeight(),h)) end
            if scroll.UpdateScrollChildRect then scroll:UpdateScrollChildRect() end
        end
    end
end
function Q.Hook()
    for _,name in ipairs({"QuestLog_Update","QuestLog_UpdateQuestDetails","QuestLog_UpdateQuestCount","QuestLogDetailFrame_AttachToQuestLog","QuestLogDetailFrame_DetachFromQuestLog","QuestLogControlPanel_UpdatePosition","QuestLogShowMapPOI_UpdatePosition",
        "QuestFrameGreetingPanel_OnShow","QuestFrameDetailPanel_OnShow","QuestFrameProgressPanel_OnShow","QuestFrameRewardPanel_OnShow","QuestFrameProgressItems_Update","QuestFrame_SetMaterial"}) do
        if type(_G[name])=="function" and not Q.hooks[name] then Q.hooks[name]=true;hooksecurefunc(name,Q.Request) end
    end
    for _,name in ipairs({"QuestInfo_Display","QuestInfoItem_OnClick"}) do
        if type(_G[name])=="function" and not Q.hooks[name] then Q.hooks[name]=true;hooksecurefunc(name,Q.Request) end
    end
end
function Q.Refresh()
    for _,name in ipairs(rootNames) do local f=_G[name];if f and InCombatLockdown() and f:IsProtected() then QUI.AfterCombat("quests-refresh",Q.Refresh);return end end
    Q.Hook()
    if not enabled() then
        ui:Reset();for _,r in pairs(Q.rows) do r.expand:Hide() end;for _,bg in pairs(Q.bgs) do bg:Hide() end;if Q.choiceRim then Q.choiceRim:Hide() end
        local scroll=_G.QuestLogDetailScrollFrame;local bar=_G.QuestLogDetailScrollFrameScrollBar
        if scroll and bar then
            -- Blizzard changes only this anchor when it attaches/detaches the
            -- shared scrollbar; its parent remains the same ScrollFrame.
            bar:SetPoint("TOPLEFT",scroll,"TOPRIGHT",6,scroll:GetParent()==_G.QuestLogFrame and -13 or -16)
        end
        Q.Shared();return
    end
    for _,name in ipairs(rootNames) do ui:Dress(_G[name],0) end
    Q.Journal();Q.NPC();Q.Shared()
    if Q.measure then Q.measure:SetScript("OnUpdate",function(self) self:SetScript("OnUpdate",nil);QUI.Call(Q.Measure) end) end
end
function Q.Request() if Q.runner then Q.runner:SetScript("OnUpdate",function(self) self:SetScript("OnUpdate",nil);QUI.Call(Q.Refresh) end) end end
function Q.Build() Q.runner=CreateFrame("Frame");Q.measure=CreateFrame("Frame");Q.Hook() end
QUI.RegisterModule("Quests",Q)
