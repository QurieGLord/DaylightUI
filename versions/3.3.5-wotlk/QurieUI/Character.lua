local _,QUI=...
local C={saved={},panels={},controls={},slots={},tracks={},hooks={},watched={}}
QUI.Character=C
local pages={"PaperDollFrame","PetPaperDollFrame","ReputationFrame","SkillFrame","TokenFrame"}
local leftSlots={"Head","Neck","Shoulder","Back","Chest","Shirt","Tabard","Wrist"}
local rightSlots={"Hands","Waist","Legs","Feet","Finger0","Finger1","Trinket0","Trinket1"}
local function enabled() return QUI.db.character.enabled end
local function save(o)
    local s=C.saved[o]
    if not s or not s.active then
        s={active=true,alpha=o:GetAlpha(),width=o:GetWidth(),height=o:GetHeight(),points={}};C.saved[o]=s
        for i=1,o:GetNumPoints() do s.points[i]={o:GetPoint(i)} end
        if o.GetFont then s.font={o:GetFont()};s.color={o:GetTextColor()} end
        if o.GetTexture then s.texture=o:GetTexture();s.coords={o:GetTexCoord()};s.vertex={o:GetVertexColor()} end
        if o.GetBackdrop then s.backdrop=o:GetBackdrop();s.bg={o:GetBackdropColor()};s.edge={o:GetBackdropBorderColor()} end
        if o.GetHitRectInsets then s.hit={o:GetHitRectInsets()} end
        if o.IsClampedToScreen then s.clamped=o:IsClampedToScreen() end
        if o.IsMouseEnabled then s.mouse=o:IsMouseEnabled() end
    end
    return s
end
local function alpha(o,n) if type(o)=="table" then save(o).a=true;o:SetAlpha(n) end end
local function font(o,n,number)
    if o then
        local target=n or QUI.db.character.fontSize;local h=o:GetHeight()
        if not n and h>0 and h<target then target=math.max(8,h-1) end
        save(o).f=true;o:SetFont(QUI.Style.Font(number and "number" or nil),target,"")
    end
end
local function texture(o,path) if o then save(o).t=true;o:SetTexture(path) end end
local function vertex(o,...) if o then save(o).v=true;o:SetVertexColor(...) end end
local function coords(o,...) if o then save(o).u=true;o:SetTexCoord(...) end end
local function color(o,...) if o then save(o).c=true;o:SetTextColor(...) end end
local function size(o,w,h) if o then save(o).z=true;o:SetSize(w,h) end end
local function width(o,w) if o then save(o).w=true;o:SetWidth(w) end end
local function place(o,w,h,...)
    if not o then return end
    save(o).p=true;o:ClearAllPoints();o:SetPoint(...);if w then size(o,w,h) end
end
local function backdrop(o) if o and o.GetBackdrop then save(o).b=true;o:SetBackdrop(nil) end end
local function decor(frame,except)
    if frame then for _,o in ipairs({frame:GetRegions()}) do if o:GetObjectType()=="Texture" and not o.quiCharacterOwned and o~=except then alpha(o,0) end end end
end
local function panel(frame,factor)
    if not frame then return end
    local p=C.panels[frame]
    if not p then p=QUI.Style.LightPanel(frame,function() return {border=QUI.db.character.border,opacity=QUI.db.character.opacity*(factor or 1)} end);C.panels[frame]=p end
    p:Show();QUI.Style.PaintPanel(p);return p
end
local function numeric(name)
    return name:find("Stat%d*Text$") or name:find("Stat%d*StatText$") or name:find("SkillRank$") or name:find("Count$") or name:find("Amount$") or name:find("ResText%d+$") or name:find("ExpBarText$")
end
local function dress(frame,depth)
    if not frame or depth>7 or frame.quiLightPanel or frame.quiCharacterOwned then return end
    for _,o in ipairs({frame:GetRegions()}) do if o:GetObjectType()=="FontString" then font(o,nil,numeric(o:GetName() or "")) end end
    for _,child in ipairs({frame:GetChildren()}) do dress(child,depth+1) end
end
local function state(b)
    if not enabled() then return end
    local r=C.controls[b];if not r then return end
    local th=QUI.Style.Theme()
    local value=not b.IsEnabled or b:IsEnabled();local on=value and value~=0
    local isTab=r.tab~=nil or r.subtab~=nil
    if r.tab then on=CharacterFrame.selectedTab==r.tab end
    if r.subtab then on=_G.PetPaperDollFrame.selectedTab==r.subtab end
    if r.icon then r.icon:SetAlpha(on and 1 or .35) end
    local t=b.GetFontString and b:GetFontString()
    if t then
        local col=isTab and (on and th.text or th.muted) or (on and th.text or th.disabled)
        font(t);color(t,col[1],col[2],col[3],1)
        local limit=math.max(8,b:GetWidth()-(r.left and 24 or 12));local measured=t:GetStringWidth()
        if measured>limit then font(t,math.max(9,QUI.db.character.fontSize*limit/measured)) end
    end
end
local function control(b,file,rotation,left)
    if not b then return end
    local r=C.controls[b]
    if not r then
        r={};C.controls[b]=r
        r.hover=b:CreateTexture(nil,"BACKGROUND");r.hover.quiCharacterOwned=true;r.hover:SetTexture(QUI.Style.white);r.hover:SetAllPoints(b);r.hover:Hide()
        b:HookScript("OnEnter",function()
            if enabled() then
                state(b)
                local bp=C.panels[b];if bp then bp.quiHoverBorder=true;QUI.Style.PaintPanel(bp) end
                if not bp or (not bp.quiGhost and not bp.quiIsTab) then
                    local c=QUI.db.general.accent;r.hover:SetVertexColor(c[1],c[2],c[3],.08);r.hover:Show()
                end
                if r.icon then r.icon:SetVertexColor(1,1,1,1) end
            end
        end)
        b:HookScript("OnLeave",function()
            r.hover:Hide();state(b)
            local bp=C.panels[b];if bp and bp.quiHoverBorder then bp.quiHoverBorder=false;QUI.Style.PaintPanel(bp) end
            if r.icon then local th=QUI.Style.Theme();r.icon:SetVertexColor(th.icon[1],th.icon[2],th.icon[3],0.85) end
        end)
        if b.Enable then hooksecurefunc(b,"Enable",function() state(b) end);hooksecurefunc(b,"Disable",function() state(b) end) end
    end
    r.left=left;decor(b);backdrop(b)
    local bp=panel(b,.22)
    if bp then
        bp.quiIsButton=true
        bp.quiGhost=(file~=nil)
        bp.quiIsClose=(file=="ui-close.tga")
        QUI.Style.PaintPanel(bp)
    end
    if file then
        local th=QUI.Style.Theme()
        if not r.icon then r.icon=b:CreateTexture(nil,"OVERLAY");r.icon.quiCharacterOwned=true end
        r.icon:ClearAllPoints();r.icon:SetPoint(left and "LEFT" or "CENTER",b,left and "LEFT" or "CENTER",left and 4 or 0,0)
        r.icon:SetTexture(QUI.media..file);r.icon:SetSize(11,11);r.icon:SetRotation(rotation or 0);r.icon:SetVertexColor(th.icon[1],th.icon[2],th.icon[3],0.85);r.icon:Show()
    else
        local t=b.GetFontString and b:GetFontString();place(t,math.max(8,b:GetWidth()-12),18,"CENTER",b,"CENTER",0,0)
    end
    state(b)
end
local function highlight(t)
    if t then texture(t,QUI.Style.white);coords(t,0,1,0,1);local c=QUI.db.general.accent;vertex(t,c[1],c[2],c[3],.14) end
end
local function check(b)
    if not b then return end
    local t=b.GetCheckedTexture and b:GetCheckedTexture();decor(b,t)
    local cp=panel(b,.12);if cp then cp.quiIsInput=true;QUI.Style.PaintPanel(cp) end
    if t then texture(t,QUI.media.."ui-check.tga");coords(t,0,1,0,1);local c=QUI.db.general.accent;vertex(t,c[1],c[2],c[3],1) end
end
local function scrollbar(scroll,insetX)
    if not scroll or not scroll:GetName() then return end
    local name=scroll:GetName().."ScrollBar";local b=_G[name];if not b then return end
    local thumb=b:GetThumbTexture();decor(scroll);decor(b,thumb)
    local ox=insetX or 4
    place(b,8,math.max(24,scroll:GetHeight()-8),"TOPLEFT",scroll,"TOPRIGHT",ox,-4);b:SetPoint("BOTTOMLEFT",scroll,"BOTTOMRIGHT",ox,4)
    if thumb then
        local c=QUI.db.general.accent;local th=QUI.Style.Theme()
        texture(thumb,QUI.Style.white);coords(thumb,0,1,0,1)
        vertex(thumb,th.muted[1]*0.65+c[1]*0.35,th.muted[2]*0.65+c[2]*0.35,th.muted[3]*0.65+c[3]*0.35,.72);size(thumb,4,28)
    end
    if not C.tracks[b] then
        local t=b:CreateTexture(nil,"BACKGROUND");t.quiCharacterOwned=true;t:SetTexture(QUI.Style.white);t:SetPoint("TOP",b,"TOP");t:SetPoint("BOTTOM",b,"BOTTOM");t:SetWidth(1);C.tracks[b]=t
    end
    local th=QUI.Style.Theme()
    C.tracks[b]:SetVertexColor(th.muted[1],th.muted[2],th.muted[3],.12);C.tracks[b]:Show()
    for _,suffix in ipairs({"ScrollUpButton","ScrollDownButton"}) do
        local arrow=_G[name..suffix]
        if arrow then alpha(arrow,0);if arrow.EnableMouse then arrow:EnableMouse(false) end end
    end
end
local function close(b,owner) place(b,22,22,"TOPRIGHT",owner,"TOPRIGHT",-9,-8);control(b,"ui-close.tga") end
local function watch(frame,key,label)
    if not frame then return end
    panel(frame);backdrop(frame)
    if frame.IsClampedToScreen then save(frame).k=true;frame:SetClampedToScreen(true) end
    if not C.watched[frame] then
        C.watched[frame]=true;frame:HookScript("OnShow",C.Request)
        if key then QUI.Movers.Register(key,frame,function() return QUI.db.character end,{label=label,position=true,restore=true,active=function() return enabled() and frame:IsVisible() end}) end
    end
    if key then QUI.Movers.Position(key,frame) end
end
local function bar(b)
    if b and b.GetStatusBarTexture then texture(b:GetStatusBarTexture(),QUI.media.."bar-center.tga") end
end
function C.Slot(b,icon,equipped)
    if not b or not icon then return end
    local r=C.slots[b]
    if not r then
        r={art=QUI.ActionBars.CreateSurface(b)};C.slots[b]=r;r.art.host.quiCharacterOwned=true
        r.over=CreateFrame("Frame",nil,b);r.over.quiCharacterOwned=true;r.over:EnableMouse(false);r.over:SetAllPoints(b)
        r.rim=r.over:CreateTexture(nil,"OVERLAY");r.rim:SetTexture(QUI.media.."action-checked.tga");r.rim:SetAllPoints(b)
    end
    local hasItem=true
    if equipped then
        local slotId=b:GetID()
        hasItem=(GetInventoryItemID and GetInventoryItemID("player",slotId)~=nil)
            or (GetInventoryItemLink and GetInventoryItemLink("player",slotId)~=nil)
    end
    QUI.ActionBars.LayoutSurface(r.art,b,QUI.db.character.border)
    QUI.ActionBars.ShowSurface(r.art,true,not hasItem,{showBorders=true,showBackground=true})
    r.over:SetFrameLevel(b:GetFrameLevel()+4);r.over:Show()
    local inset=QUI.db.character.border+1
    place(icon,nil,nil,"TOPLEFT",b,"TOPLEFT",inset,-inset);icon:SetPoint("BOTTOMRIGHT",b,"BOTTOMRIGHT",-inset,inset);coords(icon,.07,.93,.07,.93)
    if equipped then
        if icon.SetDesaturated then icon:SetDesaturated(not hasItem) end
        if hasItem then
            vertex(icon,1,1,1,1)
        else
            vertex(icon,.58,.56,.62,.20)
        end
    end
    if b:GetNormalTexture()~=icon then alpha(b:GetNormalTexture(),0) end
    highlight(b:GetHighlightTexture())
    local checked=b.GetCheckedTexture and b:GetCheckedTexture()
    if checked then
        texture(checked,QUI.media.."action-checked.tga");coords(checked,0,1,0,1)
        place(checked,nil,nil,"TOPLEFT",b,"TOPLEFT",0,0);checked:SetPoint("BOTTOMRIGHT",b,"BOTTOMRIGHT",0,0)
        local c=QUI.db.general.accent;vertex(checked,c[1],c[2],c[3],.75)
    end
    local quality
    if equipped and GetInventoryItemQuality then quality=GetInventoryItemQuality("player",b:GetID()) end
    if equipped and not quality and GetInventoryItemLink and GetItemInfo then
        local link=GetInventoryItemLink("player",b:GetID());if link then local _,_,q=GetItemInfo(link);quality=q end
    end
    local q=quality and ITEM_QUALITY_COLORS[quality]
    if q and QUI.db.character.quality then r.rim:SetVertexColor(q.r,q.g,q.b,.75);r.rim:Show() else r.rim:Hide() end
    local name=b:GetName()
    local keepTex = { [icon]=true }
    if checked then keepTex[checked]=true end
    if b:GetHighlightTexture() then keepTex[b:GetHighlightTexture()]=true end
    if b.ignoreTexture then keepTex[b.ignoreTexture]=true end
    if b.IconOverlay then keepTex[b.IconOverlay]=true end
    for _,reg in ipairs({b:GetRegions()}) do
        if reg:GetObjectType()=="Texture" and not reg.quiCharacterOwned and not keepTex[reg] then alpha(reg,0) end
    end
    local cooldown=name and _G[name.."Cooldown"]
    if cooldown then place(cooldown,nil,nil,"TOPLEFT",b,"TOPLEFT",inset,-inset);cooldown:SetPoint("BOTTOMRIGHT",b,"BOTTOMRIGHT",-inset,inset) end
    if b.ignoreTexture then place(b.ignoreTexture,nil,nil,"TOPLEFT",b,"TOPLEFT",inset,-inset);b.ignoreTexture:SetPoint("BOTTOMRIGHT",b,"BOTTOMRIGHT",-inset,inset) end
    if b.popoutButton then control(b.popoutButton,"ui-chevron.tga",-math.pi/2) end
end
function C.Main()
    local root=_G.CharacterFrame;if not root then return end
    size(root,360,500);save(root).i=true;root:SetHitRectInsets(0,0,0,0);watch(root,"character","Персонаж")
    QUI.Style.FinishPanel(C.panels[root],{enabled=QUI.db.character.embellish,headerHeight=36,glint=true,glintY=36})
    alpha(_G.CharacterFramePortrait,0);close(_G.CharacterFrameCloseButton,root)
    place(_G.CharacterNameFrame,300,20,"TOP",root,"TOP",0,-14);place(_G.CharacterNameText,300,20,"CENTER",_G.CharacterNameFrame or root,"CENTER",0,0);font(_G.CharacterNameText,QUI.db.character.fontSize+2)
    for _,name in ipairs(pages) do local f=_G[name];if f then place(f,360,500,"TOPLEFT",root,"TOPLEFT",0,0);decor(f) end end
    local tabs,total={},0
    for i=1,5 do local b=_G["CharacterFrameTab"..i];if b and b:IsShown() then local t=b:GetFontString();font(t);local w=t and t:GetStringWidth() or 40;tabs[#tabs+1]={b,w,i};total=total+w end end
    local count=#tabs;local factor=math.min(1,(328-math.max(0,count-1)*4-count*12)/math.max(1,total));local x=(360-(total*factor+count*12+math.max(0,count-1)*4))/2
    for _,entry in ipairs(tabs) do
        local b,w,id=entry[1],entry[2]*factor+12,entry[3];place(b,w,24,"BOTTOMLEFT",root,"BOTTOMLEFT",x,12);control(b);C.controls[b].tab=id;state(b)
        local bp=C.panels[b];if bp then bp.quiIsTab=true;bp.quiTabActive=(root.selectedTab==id);QUI.Style.PaintPanel(bp) end
        local r=C.controls[b]
        if not r.line then r.line=b:CreateTexture(nil,"OVERLAY");r.line.quiCharacterOwned=true;r.line:SetTexture(QUI.Style.white);r.line:SetPoint("BOTTOMLEFT",b,"BOTTOMLEFT",6,0);r.line:SetPoint("BOTTOMRIGHT",b,"BOTTOMRIGHT",-6,0);r.line:SetHeight(2);b:HookScript("OnClick",C.Request) end
        local c=QUI.db.general.accent;r.line:SetVertexColor(c[1],c[2],c[3],root.selectedTab==id and .95 or 0);r.line:Show();x=x+w+4
    end
end
function C.Paper()
    local f=_G.PaperDollFrame;if not f then return end
    place(_G.CharacterLevelText,300,16,"TOP",f,"TOP",0,-38)
    place(_G.CharacterGuildText,300,14,"TOP",f,"TOP",0,-78)
    place(_G.PlayerTitleFrame,220,20,"TOP",f,"TOP",0,-56);decor(_G.PlayerTitleFrame);control(_G.PlayerTitleFrameButton,"ui-chevron.tga")
    place(_G.CharacterModelFrame,233,215,"TOPLEFT",f,"TOPLEFT",63,-96);local modelPanel=panel(_G.CharacterModelFrame,.12)
    local _,class=UnitClass("player");local c=RAID_CLASS_COLORS[class] or {r=.58,g=.50,b=.77}
    QUI.Style.FinishPanel(modelPanel,{enabled=QUI.db.character.embellish,hero=true,color={c.r*.7+.12,c.g*.7+.12,c.b*.7+.12},crest=class and QUI.media.."class\\"..class:lower().."-round.tga" or nil})
    place(_G.CharacterAttributesFrame,230,78,"TOPLEFT",f,"TOPLEFT",65,-316);decor(_G.CharacterAttributesFrame);panel(_G.CharacterAttributesFrame,.10)
    for col,list in ipairs({leftSlots,rightSlots}) do
        for i,part in ipairs(list) do
            local b=_G["Character"..part.."Slot"];place(b,34,34,"TOPLEFT",f,"TOPLEFT",col==1 and 18 or 308,-96-(i-1)*40);C.Slot(b,b and _G[b:GetName().."IconTexture"],true)
            if b and b.popoutButton then place(b.popoutButton,12,24,col==1 and "LEFT" or "RIGHT",b,col==1 and "RIGHT" or "LEFT",col==1 and 2 or -2,0);control(b.popoutButton,"ui-chevron.tga",col==1 and -math.pi/2 or math.pi/2) end
        end
    end
    for i,part in ipairs({"MainHand","SecondaryHand","Ranged"}) do local b=_G["Character"..part.."Slot"];place(b,34,34,"TOPLEFT",f,"TOPLEFT",123+(i-1)*40,-414);C.Slot(b,b and _G[b:GetName().."IconTexture"],true) end
    local ammo=_G.CharacterAmmoSlot;place(ammo,27,27,"LEFT",_G.CharacterRangedSlot or f,"RIGHT",15,0);C.Slot(ammo,_G.CharacterAmmoSlotIconTexture,true)
    place(_G.GearManagerToggleButton,22,22,"TOPRIGHT",f,"TOPRIGHT",-16,-40);control(_G.GearManagerToggleButton,"ui-options.tga")
    for _,side in ipairs({"Left","Right"}) do
        local name="PlayerStatFrame"..side.."DropDown";decor(_G[name]);control(_G[name.."Button"],"ui-chevron.tga")
    end
    for _,name in ipairs({"CharacterModelFrameRotateLeftButton","CharacterModelFrameRotateRightButton"}) do control(_G[name],"ui-chevron.tga",name:find("Left") and -math.pi/2 or math.pi/2) end
end
function C.Skills()
    local f=_G.SkillFrame;if not f then return end
    decor(_G.SkillFrameExpandButtonFrame)
    place(_G.SkillFrameCollapseAllButton,160,22,"TOPLEFT",f,"TOPLEFT",16,-44);control(_G.SkillFrameCollapseAllButton,"ui-chevron.tga",_G.SkillFrameCollapseAllButton and SkillFrameCollapseAllButton.isExpanded and 0 or -math.pi/2,true)
    for i=1,12 do
        local b=_G["SkillRankFrame"..i];local header=_G["SkillTypeLabel"..i];local y=-76-(i-1)*21
        place(header,308,20,"TOPLEFT",f,"TOPLEFT",16,y);control(header,"ui-chevron.tga",header and header.isExpanded and 0 or -math.pi/2,true)
        place(b,308,18,"TOPLEFT",f,"TOPLEFT",16,y);bar(b)
        local border=_G["SkillRankFrame"..i.."Border"];place(border,308,20,"CENTER",b,"CENTER",0,0)
        if border then alpha(border:GetNormalTexture(),0);highlight(border:GetHighlightTexture());save(border).i=true;border:SetHitRectInsets(0,0,0,0) end
        local name="SkillRankFrame"..i
        texture(_G[name.."Background"],QUI.media.."action-well.tga");texture(_G[name.."FillBar"],QUI.media.."bar-center.tga")
        place(_G[name.."SkillName"],196,18,"LEFT",b,"LEFT",6,0);place(_G[name.."SkillRank"],94,18,"RIGHT",b,"RIGHT",-6,0);font(_G[name.."SkillRank"],nil,true)
    end
    place(_G.SkillListScrollFrame,308,252,"TOPLEFT",f,"TOPLEFT",16,-76);scrollbar(_G.SkillListScrollFrame)
    local scroll=_G.SkillDetailScrollFrame;place(scroll,304,78,"TOPLEFT",f,"TOPLEFT",20,-348);scrollbar(scroll)
    local child=_G.SkillDetailScrollChildFrame;local description=_G.SkillDetailDescriptionText;local cost=_G.SkillDetailCostText
    place(_G.SkillDetailStatusBar,256,18,"TOPLEFT",child,"TOPLEFT",0,0);bar(_G.SkillDetailStatusBar);alpha(_G.SkillDetailStatusBarBorder,0)
    place(_G.SkillDetailStatusBarUnlearnButton,22,22,"TOPRIGHT",child,"TOPRIGHT",-4,0);control(_G.SkillDetailStatusBarUnlearnButton,"ui-close.tga")
    for _,side in ipairs({"Left","Right"}) do control(_G["SkillDetailStatusBar"..side.."Arrow"],"ui-chevron.tga",side=="Left" and math.pi/2 or -math.pi/2) end
    texture(_G.SkillDetailStatusBarBackground,QUI.media.."action-well.tga");texture(_G.SkillDetailStatusBarFillBar,QUI.media.."bar-center.tga")
    local top=cost and cost:IsShown() and 56 or 28
    place(cost,288,18,"TOPLEFT",child,"TOPLEFT",0,-28)
    place(description,nil,nil,"TOPLEFT",child,"TOPLEFT",0,-top);width(description,288)
    if child then size(child,304,math.max(50,top+(description and description:GetHeight() or 0)+12)) end
    if scroll and scroll.UpdateScrollChildRect then scroll:UpdateScrollChildRect() end
    place(_G.SkillFrameAcceptButton,156,22,"BOTTOMLEFT",f,"BOTTOMLEFT",16,44);control(_G.SkillFrameAcceptButton)
    place(_G.SkillFrameCancelButton,156,22,"BOTTOMRIGHT",f,"BOTTOMRIGHT",-16,44);control(_G.SkillFrameCancelButton)
end
function C.Reputation()
    local f=_G.ReputationFrame;if not f then return end
    place(_G.ReputationFrameFactionLabel,190,18,"TOPLEFT",f,"TOPLEFT",16,-50)
    place(_G.ReputationFrameStandingLabel,100,18,"TOPRIGHT",f,"TOPRIGHT",-36,-50)
    place(_G.ReputationListScrollFrame,308,360,"TOPLEFT",f,"TOPLEFT",16,-76);scrollbar(_G.ReputationListScrollFrame)
    for i=1,15 do
        local name="ReputationBar"..i;local row=_G[name];local status=_G[name.."ReputationBar"]
        if row then save(row).p=true;row:SetPoint("TOPRIGHT",f,"TOPRIGHT",-36,-78-(i-1)*24);highlight(row:GetHighlightTexture()) end
        if status then
            bar(status)
            panel(status,.26)
        end
        for _,suffix in ipairs({"Background","LeftLine","BottomLine","ReputationBarLeftTexture","ReputationBarRightTexture"}) do alpha(_G[name..suffix],0) end
        local b=_G[name.."ExpandOrCollapseButton"];control(b,"ui-chevron.tga",row and row.isCollapsed and -math.pi/2 or 0)
        for n=1,2 do
            local t=_G[name.."ReputationBarAtWarHighlight"..n]
            texture(t,QUI.Style.white);coords(t,0,1,0,1);vertex(t,.85,.25,.22,.5)
            place(t,status and status:GetWidth() or 100,1,n==1 and "BOTTOMLEFT" or "TOPLEFT",status,n==1 and "BOTTOMLEFT" or "TOPLEFT",0,n==1 and -1 or 1)
        end
    end
    local detail=_G.ReputationDetailFrame
    if detail then
        watch(detail,"character-reputation","Сведения о репутации");decor(detail);width(detail,260)
        if not QUI.db.layout["character-reputation"] then place(detail,nil,nil,"TOPLEFT",f,"TOPRIGHT",12,-28) end
        width(_G.ReputationDetailFactionName,208);width(_G.ReputationDetailFactionDescription,220)
        close(_G.ReputationDetailCloseButton,detail)
        for _,name in ipairs({"ReputationDetailAtWarCheckBox","ReputationDetailInactiveCheckBox","ReputationDetailMainScreenCheckBox"}) do check(_G[name]) end
    end
end
function C.Pet()
    local f=_G.PetPaperDollFrame;if not f then return end
    decor(_G.PetPaperDollFramePetFrame);decor(_G.PetPaperDollFrameCompanionFrame)
    place(_G.PetNameText,300,20,"TOP",f,"TOP",0,-14);font(_G.PetNameText,QUI.db.character.fontSize+2)
    decor(_G.PetAttributesFrame);panel(_G.PetAttributesFrame,.10)
    for _,name in ipairs({"PetModelFrameRotateLeftButton","PetModelFrameRotateRightButton","CompanionModelFrameRotateLeftButton","CompanionModelFrameRotateRightButton","CompanionPrevPageButton","CompanionNextPageButton"}) do control(_G[name],"ui-chevron.tga",(name:find("Left") or name:find("Prev")) and math.pi/2 or -math.pi/2) end
    place(_G.PetModelFrame,318,224,"TOPLEFT",f,"TOPLEFT",21,-78)
    place(_G.CompanionModelFrame,288,160,"TOPLEFT",_G.PetPaperDollFrameCompanionFrame or f,"TOPLEFT",36,-90)
    place(_G.PetAttributesFrame,230,78,"TOPLEFT",f,"TOPLEFT",65,-320)
    place(_G.PetPaperDollFrameExpBar,312,10,"BOTTOMLEFT",f,"BOTTOMLEFT",24,90);bar(_G.PetPaperDollFrameExpBar);alpha(_G.PetPaperDollXPBar1,0)
    place(_G.PetPaperDollCloseButton,120,22,"BOTTOMRIGHT",f,"BOTTOMRIGHT",-16,44);control(_G.PetPaperDollCloseButton)
    local tabs={};for i=1,3 do local b=_G["PetPaperDollFrameTab"..i];if b and b:IsShown() then tabs[#tabs+1]={b,i} end end
    local step=(328-math.max(0,#tabs-1)*4)/math.max(1,#tabs)
    for i,t in ipairs(tabs) do place(t[1],step,24,"TOPLEFT",f,"TOPLEFT",16+(i-1)*(step+4),-44);control(t[1]);C.controls[t[1]].subtab=t[2];state(t[1]) end
    for i=1,12 do
        local b=_G["CompanionButton"..i]
        if b then C.Slot(b,b:GetNormalTexture() or b:GetDisabledTexture());highlight(_G["CompanionButton"..i.."ActiveTexture"]) end
    end
    control(_G.CompanionSummonButton)
end
function C.Extras()
    for _,name in ipairs({"PlayerTitlePickerFrame","GearManagerDialog","GearManagerDialogPopup","TokenFramePopup"}) do
        local f=_G[name];if f then watch(f);decor(f);dress(f,0);close(_G[name.."CloseButton"] or _G[name.."Close"],f) end
    end
    for _,name in ipairs({"GearManagerDialogDeleteSet","GearManagerDialogEquipSet","GearManagerDialogSaveSet","GearManagerDialogPopupCancel","GearManagerDialogPopupOkay","TokenFrameCancelButton"}) do control(_G[name]) end
    for _,name in ipairs({"PlayerTitlePickerScrollFrame","GearManagerDialogPopupScrollFrame"}) do scrollbar(_G[name]) end
    for _,b in ipairs(_G.PlayerTitlePickerScrollFrame and PlayerTitlePickerScrollFrame.buttons or {}) do
        highlight(b:GetHighlightTexture());font(b.text or b:GetFontString());texture(b.check,QUI.media.."ui-check.tga")
    end
    local edit=_G.GearManagerDialogPopupEditBox;if edit then decor(edit);backdrop(edit);panel(edit,.15);font(edit) end
    for _,prefix in ipairs({"GearSetButton","GearManagerDialogPopupButton"}) do for i=1,80 do local b=_G[prefix..i];if b then C.Slot(b,b.icon or _G[prefix..i.."Icon"] or b:GetNormalTexture()) end end end
    local flyout=_G.PaperDollFrameItemFlyout
    if flyout then
        decor(flyout);if flyout.buttonFrame then decor(flyout.buttonFrame);panel(flyout.buttonFrame,.6) end
        for _,b in pairs(flyout.buttons or {}) do local name=b:GetName();C.Slot(b,name and _G[name.."IconTexture"] or b.icon) end
    end
    local token=_G.TokenFrame
    if token then
        local container=_G.TokenFrameContainer;place(container,308,348,"TOPLEFT",token,"TOPLEFT",16,-76);scrollbar(container,3)
        local th=QUI.Style.Theme();local c=QUI.db.general.accent
        local hr,hg,hb=c[1]*0.45+th.text[1]*0.55,c[2]*0.45+th.text[2]*0.55,c[3]*0.45+th.text[3]*0.55
        for _,b in ipairs(container and container.buttons or {}) do
            width(b,304)
            alpha(b.categoryLeft,0);alpha(b.categoryMiddle,0);alpha(b.categoryRight,0);highlight(b.highlight);font(b.name);font(b.count,nil,true)
            local isHeader=b.isHeader or (b.expandIcon and b.expandIcon:IsShown())
            if b.stripe then
                if isHeader then alpha(b.stripe,0) else texture(b.stripe,QUI.Style.white);vertex(b.stripe,1,1,1,1);alpha(b.stripe,0.04) end
            end
            if isHeader then
                if b.expandIcon then
                    texture(b.expandIcon,QUI.media.."ui-chevron.tga");coords(b.expandIcon,0,1,0,1)
                    place(b.expandIcon,10,10,"LEFT",b,"LEFT",8,0)
                    save(b.expandIcon).r=true;b.expandIcon:SetRotation(b.isExpanded and 0 or -math.pi/2)
                end
                place(b.name,math.max(80,b:GetWidth()-34),18,"LEFT",b,"LEFT",24,0)
                place(b:GetFontString(),math.max(80,b:GetWidth()-34),18,"LEFT",b,"LEFT",24,0)
                color(b.name,hr,hg,hb,1);color(b:GetFontString(),hr,hg,hb,1)
            else
                local cnt=tonumber(b.count and b.count:GetText()) or 0
                local tc=cnt>0 and th.text or th.muted
                place(b.name,math.max(80,b:GetWidth()-120),18,"LEFT",b,"LEFT",12,0)
                color(b.name,tc[1],tc[2],tc[3],1)
                if b.count then place(b.count,60,18,"RIGHT",b,"RIGHT",-34,0);color(b.count,tc[1],tc[2],tc[3],1) end
                if b.icon then coords(b.icon,.07,.93,.07,.93);alpha(b.icon,1) end
            end
        end
        place(_G.TokenFrameMoneyFrame,nil,nil,"BOTTOMLEFT",token,"BOTTOMLEFT",16,52)
        place(_G.TokenFrameCancelButton,100,22,"BOTTOMRIGHT",token,"BOTTOMRIGHT",-16,44)
        control(_G.TokenFrameCancelButton)
        for _,name in ipairs({"TokenFramePopupInactiveCheckBox","TokenFramePopupBackpackCheckBox"}) do check(_G[name]) end
        for _,b in ipairs({token:GetChildren()}) do
            local t=b.GetNormalTexture and b:GetNormalTexture();local file=t and t:GetTexture()
            if not b:GetName() and type(file)=="string" and file:lower():find("ui%-panel%-minimizebutton") then alpha(b,0);save(b).m=true;b:EnableMouse(false) end
        end
    end
end
function C.Reset()
    for o,s in pairs(C.saved) do if s.active then
        s.active=false
        if s.a then o:SetAlpha(s.alpha) end;if s.f then o:SetFont(unpack(s.font)) end;if s.c then o:SetTextColor(unpack(s.color)) end
        if s.t then o:SetTexture(s.texture) end;if s.v then o:SetVertexColor(unpack(s.vertex)) end;if s.u then o:SetTexCoord(unpack(s.coords)) end
        if s.b then o:SetBackdrop(s.backdrop);o:SetBackdropColor(unpack(s.bg));o:SetBackdropBorderColor(unpack(s.edge)) end
        if s.p then o:ClearAllPoints();for _,p in ipairs(s.points) do o:SetPoint(unpack(p)) end end
        if s.z then o:SetSize(s.width,s.height) elseif s.w then o:SetWidth(s.width) end
        if s.i then o:SetHitRectInsets(unpack(s.hit)) end;if s.k then o:SetClampedToScreen(s.clamped) end
        if s.m then o:EnableMouse(s.mouse) end;if s.r then o:SetRotation(0) end
    end end
    for _,p in pairs(C.panels) do p:Hide() end
    for _,r in pairs(C.controls) do r.hover:Hide();if r.icon then r.icon:Hide() end;if r.line then r.line:Hide() end end
    for _,r in pairs(C.slots) do QUI.ActionBars.ShowSurface(r.art,false,false,QUI.db.character);r.over:Hide() end
    for _,t in pairs(C.tracks) do t:Hide() end
end
function C.Hook()
    for _,name in ipairs({"CharacterFrame_ShowSubFrame","CharacterFrame_TabBoundsCheck","PaperDollFrame_UpdateStats","PaperDollItemSlotButton_Update","PaperDollFrameItemFlyout_Show","PlayerTitleFrame_UpdateTitles","PlayerTitlePickerScrollFrame_Update",
        "SkillFrame_UpdateSkills","SkillDetailFrame_SetStatusBar","ReputationFrame_Update","PetPaperDollFrame_Update","PetPaperDollFrame_UpdateTabs","PetPaperDollFrame_UpdateIsAvailable","PetPaperDollFrame_UpdateCompanions","GearManagerDialog_Update","GearManagerDialogPopup_Update","TokenFrame_Update","TokenFrame_UpdatePopup"}) do
        if type(_G[name])=="function" and not C.hooks[name] then C.hooks[name]=true;hooksecurefunc(name,C.Request) end
    end
end
function C.Refresh()
    if InCombatLockdown() then QUI.AfterCombat("character-refresh",C.Refresh);return end -- Companion buttons use SecureFrameTemplate.
    C.Hook();if not enabled() then C.Reset();return end
    dress(_G.CharacterFrame,0);C.Main();C.Paper();C.Skills();C.Reputation();C.Pet();C.Extras()
end
function C.Request() if C.runner then C.runner:SetScript("OnUpdate",function(self) self:SetScript("OnUpdate",nil);QUI.Call(C.Refresh) end) end end
function C.Build() C.runner=CreateFrame("Frame");C.Hook() end
QUI.On("ADDON_LOADED",function(_,name) if QUI.ready and name=="Blizzard_TokenUI" then C.Hook();C.Request() end end)
QUI.RegisterModule("Character",C)
