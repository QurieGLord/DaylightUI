local _,QUI=...
local C={saved={},panels={},controls={},slots={},tracks={},hooks={},watched={}}
QUI.Character=C
local pages={"PaperDollFrame","PetPaperDollFrame","ReputationFrame","TokenFrame"}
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
    local minV,maxV=0,0
    if b.GetMinMaxValues then minV,maxV=b:GetMinMaxValues() end
    if (maxV or 0)>(minV or 0)+0.5 and b:IsShown() then
        C.tracks[b]:SetVertexColor(th.muted[1],th.muted[2],th.muted[3],.12);C.tracks[b]:Show()
    else
        C.tracks[b]:Hide()
    end
    for _,suffix in ipairs({"ScrollUpButton","ScrollDownButton"}) do
        local arrow=_G[name..suffix]
        if arrow then alpha(arrow,0);if arrow.EnableMouse then arrow:EnableMouse(false) end end
    end
end
local function close(b,owner)
    if b and owner and b:GetFrameLevel() < owner:GetFrameLevel() + 8 then b:SetFrameLevel(owner:GetFrameLevel() + 8) end
    place(b,20,20,"TOPRIGHT",owner,"TOPRIGHT",-9,-8);control(b,"ui-close.tga")
end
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
            -- Subtle engraved watermark inside QUI's dark recessed well instead of raw grey Blizzard slot art.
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
    if name then
        for _,suf in ipairs({"Frame","IconBorder","Stock"}) do
            local o=_G[name..suf]
            if o and o.GetObjectType and o:GetObjectType()=="Texture" then alpha(o,0) end
        end
    end
    local cooldown=name and _G[name.."Cooldown"]
    if cooldown then place(cooldown,nil,nil,"TOPLEFT",b,"TOPLEFT",inset,-inset);cooldown:SetPoint("BOTTOMRIGHT",b,"BOTTOMRIGHT",-inset,inset) end
    if b.ignoreTexture then place(b.ignoreTexture,nil,nil,"TOPLEFT",b,"TOPLEFT",inset,-inset);b.ignoreTexture:SetPoint("BOTTOMRIGHT",b,"BOTTOMRIGHT",-inset,inset) end
    if b.popoutButton then control(b.popoutButton,"ui-chevron.tga",-math.pi/2) end
end
function C.Main()
    local root=_G.CharacterFrame;if not root then return end
    save(root).i=true;root:SetHitRectInsets(0,0,0,0);watch(root,"character","Персонаж")
    decor(root)
    for _,k in ipairs({"Bg","TopTileStreaks","TitleBg","PortraitFrame","TopLeftCorner","TopRightCorner","BottomLeftCorner","BottomRightCorner","BotLeftCorner","BotRightCorner","TopBorder","BottomBorder","LeftBorder","RightBorder","BtnCornerLeft","BtnCornerRight","ButtonBottomBorder"}) do
        local o=root[k] or _G["CharacterFrame"..k];if o then alpha(o,0) end
    end
    if _G.CharacterFrameInset then decor(_G.CharacterFrameInset);backdrop(_G.CharacterFrameInset) end
    if _G.CharacterFrameInsetRight then
        decor(_G.CharacterFrameInsetRight);backdrop(_G.CharacterFrameInsetRight)
        save(_G.CharacterFrameInsetRight).p=true
        _G.CharacterFrameInsetRight:ClearAllPoints()
        _G.CharacterFrameInsetRight:SetPoint("TOPRIGHT",root,"TOPRIGHT",-12,-88)
        _G.CharacterFrameInsetRight:SetPoint("BOTTOMRIGHT",root,"BOTTOMRIGHT",-12,12)
        _G.CharacterFrameInsetRight:SetWidth(190)
        panel(_G.CharacterFrameInsetRight,.12)
    end
    local isPaper = (_G.PaperDollFrame and _G.PaperDollFrame:IsShown())
    local hh = isPaper and 48 or 38
    QUI.Style.FinishPanel(C.panels[root],{enabled=QUI.db.character.embellish,headerHeight=hh,glint=true,glintY=hh})
    alpha(_G.CharacterFramePortrait,0);alpha(_G.CharacterFramePortraitFrame,0);close(_G.CharacterFrameCloseButton,root)
    local th=QUI.Style.Theme()
    local title=_G.CharacterFrameTitleText or _G.CharacterNameText
    if title then
        font(title,QUI.db.character.fontSize+2)
        color(title,th.text[1],th.text[2],th.text[3],1)
        place(title,math.max(160,root:GetWidth()-110),18,"TOP",root,"TOP",0,isPaper and -7 or -11)
        title:SetJustifyH("CENTER")
    end
    if _G.CharacterLevelText then
        font(_G.CharacterLevelText,math.max(10,QUI.db.character.fontSize-1))
        place(_G.CharacterLevelText,math.max(200,root:GetWidth()-110),16,"TOP",root,"TOP",0,-26)
        _G.CharacterLevelText:SetJustifyH("CENTER")
    end
    for _,name in ipairs(pages) do local f=_G[name];if f then decor(f) end end
    local tabs,total={},0
    for i=1,5 do local b=_G["CharacterFrameTab"..i];if b and b:IsShown() then local t=b:GetFontString();font(t);local w=t and t:GetStringWidth() or 40;tabs[#tabs+1]={b,w,i};total=total+w end end
    local count=#tabs;local barW=math.max(240,root:GetWidth()-24)
    local factor=math.min(1,(barW-math.max(0,count-1)*4-count*12)/math.max(1,total));local x=12
    for _,entry in ipairs(tabs) do
        local b,w,id=entry[1],entry[2]*factor+12,entry[3];place(b,w,24,"BOTTOMLEFT",root,"BOTTOMLEFT",x,-26);control(b);C.controls[b].tab=id;state(b)
        local bp=C.panels[b];if bp then bp.quiIsTab=true;bp.quiTabActive=(root.selectedTab==id);QUI.Style.PaintPanel(bp) end
        local r=C.controls[b]
        if not r.line then r.line=b:CreateTexture(nil,"OVERLAY");r.line.quiCharacterOwned=true;r.line:SetTexture(QUI.Style.white);r.line:SetPoint("BOTTOMLEFT",b,"BOTTOMLEFT",6,0);r.line:SetPoint("BOTTOMRIGHT",b,"BOTTOMRIGHT",-6,0);r.line:SetHeight(2);b:HookScript("OnClick",C.Request) end
        local c=QUI.db.general.accent;r.line:SetVertexColor(c[1],c[2],c[3],root.selectedTab==id and .95 or 0);r.line:Show();x=x+w+4
    end
end
function C.Paper()
    local f=_G.PaperDollFrame;if not f then return end
    if _G.CharacterModelFrame then
        decor(_G.CharacterModelFrame)
        for _,suffix in ipairs({"BackgroundTopLeft","BackgroundTopRight","BackgroundBotLeft","BackgroundBotRight","BackgroundOverlay"}) do
            alpha(_G["CharacterModelFrame"..suffix],0)
        end
        for _,suffix in ipairs({"Top","Bottom","Left","Right","TopLeft","TopRight","BottomLeft","BottomRight"}) do
            alpha(_G["PaperDollInnerBorder"..suffix],0)
        end
        local modelPanel=panel(_G.CharacterModelFrame,.35)
        local _,class=UnitClass("player");local c=RAID_CLASS_COLORS[class] or {r=.58,g=.50,b=.77}
        QUI.Style.FinishPanel(modelPanel,{enabled=QUI.db.character.embellish,hero=true,color={c.r*.7+.12,c.g*.7+.12,c.b*.7+.12},crest=class and QUI.media.."class\\"..class:lower().."-round.tga" or nil})
    end
    if _G.CharacterStatsPane then
        decor(_G.CharacterStatsPane)
        local insetR = _G.CharacterFrameInsetRight
        local paneW = 166
        if insetR then
            local sb = _G.CharacterStatsPaneScrollBar
            local minV, maxV = 0, 0
            if sb and sb.GetMinMaxValues then minV, maxV = sb:GetMinMaxValues() end
            local needScroll = sb and sb:IsShown() and (maxV or 0) > (minV or 0) + 0.5
            local iw = insetR:GetWidth()
            if not iw or iw < 120 then iw = 190 end
            paneW = needScroll and (iw - 24) or (iw - 16)
            place(_G.CharacterStatsPane, paneW, math.max(200, insetR:GetHeight() - 16), "TOPLEFT", insetR, "TOPLEFT", 8, -8)
        end
        if _G.CharacterStatsPaneScrollChild then width(_G.CharacterStatsPaneScrollChild, paneW) end
        scrollbar(_G.CharacterStatsPaneScrollBar and _G.CharacterStatsPane, 4)
        local c=QUI.db.general.accent
        local th=QUI.Style.Theme()
        local hr,hg,hb = c[1]*0.42+th.text[1]*0.58, c[2]*0.42+th.text[2]*0.58, c[3]*0.42+th.text[3]*0.58
        for i=1,7 do
            local cat=_G["CharacterStatsPaneCategory"..i]
            if cat then
                -- Use scroll-safe direct-texture card (NEVER a child LightPanel that can cover NameText & Stat1 inside a ScrollFrame!)
                if C.panels[cat] then C.panels[cat]:Hide() end
                decor(cat);backdrop(cat)
                width(cat, paneW)
                QUI.Style.PaintCard(cat, { insetX = 0, insetY = 2 })
                for _,k in ipairs({"BgTop","BgMiddle","BgBottom","BgMinimized","TitleBackground"}) do
                    local bg=cat[k] or _G["CharacterStatsPaneCategory"..i..k]
                    if bg then alpha(bg,0) end
                end
                local title=cat.NameText or _G["CharacterStatsPaneCategory"..i.."NameText"]
                if title then font(title,QUI.db.character.fontSize);color(title,hr,hg,hb,1) end
                if not cat.quiCatLine then
                    local ln=cat:CreateTexture(nil,"OVERLAY");ln.quiCharacterOwned=true;ln:SetTexture(QUI.Style.white)
                    ln:SetPoint("TOPLEFT",cat,"TOPLEFT",8,-21);ln:SetPoint("TOPRIGHT",cat,"TOPRIGHT",-8,-21);ln:SetHeight(1)
                    cat.quiCatLine=ln
                end
                cat.quiCatLine:SetVertexColor(c[1],c[2],c[3],0.30);cat.quiCatLine:Show()
                for _,ch in ipairs({cat:GetChildren()}) do
                    if not ch.quiLightPanel and not ch.quiCharacterOwned then
                        local cname = ch:GetName() or ""
                        local isStat = ch.Label ~= nil or ch.Value ~= nil or ch.stat ~= nil or ch.Bg ~= nil
                            or (cname ~= "" and (_G[cname.."Label"] ~= nil or _G[cname.."StatText"] ~= nil or cname:find("Stat", 1, true) ~= nil))
                        if isStat then
                            if ch:GetFrameLevel() < cat:GetFrameLevel() + 2 then ch:SetFrameLevel(cat:GetFrameLevel() + 2) end
                            width(ch, math.max(120, paneW - 10))
                            if ch.Bg then texture(ch.Bg,QUI.Style.white);vertex(ch.Bg,1,1,1,0.035) end
                            local lbl = ch.Label or (cname ~= "" and _G[cname.."Label"])
                            local val = ch.Value or (cname ~= "" and _G[cname.."StatText"])
                            if lbl then font(lbl, math.max(10, QUI.db.character.fontSize - 1)) end
                            if val then font(val, math.max(10, QUI.db.character.fontSize - 1), true) end
                        else
                            decor(ch);backdrop(ch)
                            if ch.GetNormalTexture then alpha(ch:GetNormalTexture(),0) end
                            if ch.GetPushedTexture then alpha(ch:GetPushedTexture(),0) end
                        end
                    end
                end
            end
        end
    end
    local root=_G.CharacterFrame
    if _G.PaperDollSidebarTabs then
        decor(_G.PaperDollSidebarTabs)
        if _G.PaperDollSidebarTabs.DecorLeft then alpha(_G.PaperDollSidebarTabs.DecorLeft,0) end
        if _G.PaperDollSidebarTabs.DecorRight then alpha(_G.PaperDollSidebarTabs.DecorRight,0) end
    end
    local insetR = _G.CharacterFrameInsetRight
    local tabW = 60
    local gap = 5
    for i=1,3 do
        local st=_G["PaperDollSidebarTab"..i]
        if st then
            decor(st,st.Icon);backdrop(st)
            if st.TabBg then alpha(st.TabBg,0) end
            if st.Hider then alpha(st.Hider,0) end
            if st.Highlight then highlight(st.Highlight) end
            if insetR and root then
                place(st, tabW, 26, "BOTTOMLEFT", insetR, "TOPLEFT", (i - 1) * (tabW + gap), 6)
            end
            local isActive = (st.Hider and not st.Hider:IsShown()) or (_G.PaperDollFrame and _G.PaperDollFrame.currentSideBar == i)
            local sp = panel(st,.22)
            if sp then sp.quiIsTab=true; sp.quiTabActive=isActive; QUI.Style.PaintPanel(sp) end
            if not st.quiSideBarLine then
                local ln = st:CreateTexture(nil, "OVERLAY"); ln.quiCharacterOwned = true; ln:SetTexture(QUI.Style.white)
                ln:SetPoint("BOTTOMLEFT", st, "BOTTOMLEFT", 6, 0); ln:SetPoint("BOTTOMRIGHT", st, "BOTTOMRIGHT", -6, 0); ln:SetHeight(2)
                st.quiSideBarLine = ln
            end
            local c = QUI.db.general.accent
            if isActive then st.quiSideBarLine:SetVertexColor(c[1], c[2], c[3], 0.95); st.quiSideBarLine:Show()
            else st.quiSideBarLine:Hide() end
            if st.Icon then
                place(st.Icon, 18, 18, "CENTER", st, "CENTER", 0, 1)
                if i > 1 then coords(st.Icon, .08, .92, .08, .92) end
                alpha(st.Icon, isActive and 1 or 0.72)
            end
        end
    end
    for _,paneName in ipairs({"PaperDollTitlesPane","PaperDollEquipmentManagerPane"}) do
        local pane=_G[paneName]
        if pane then
            decor(pane)
            if insetR then place(pane, math.max(150, insetR:GetWidth() - 24), math.max(200, insetR:GetHeight() - 16), "TOPLEFT", insetR, "TOPLEFT", 8, -8) end
            scrollbar(pane, 4)
        end
    end
    for _,btnName in ipairs({"PaperDollEquipmentManagerPaneEquipSet","PaperDollEquipmentManagerPaneSaveSet"}) do control(_G[btnName]) end
    if _G.PaperDollItemsFrame then decor(_G.PaperDollItemsFrame) end
    if _G.CharacterFrameExpandButton and root and _G.CharacterFrameCloseButton then
        if _G.CharacterFrameExpandButton:GetFrameLevel() < root:GetFrameLevel() + 8 then
            _G.CharacterFrameExpandButton:SetFrameLevel(root:GetFrameLevel() + 8)
        end
        place(_G.CharacterFrameExpandButton, 20, 20, "RIGHT", _G.CharacterFrameCloseButton, "LEFT", -6, 0)
        control(_G.CharacterFrameExpandButton,"ui-chevron.tga",_G.CharacterFrame and _G.CharacterFrame.Expanded and -math.pi/2 or math.pi/2)
        local ep = C.panels[_G.CharacterFrameExpandButton]
        if ep then ep.quiShowChrome = true; QUI.Style.PaintPanel(ep) end
    end
    for _,list in ipairs({leftSlots,rightSlots}) do
        for _,part in ipairs(list) do
            local b=_G["Character"..part.."Slot"]
            if b then
                C.Slot(b,_G[b:GetName().."IconTexture"],true)
                if b.popoutButton then control(b.popoutButton,"ui-chevron.tga",-math.pi/2) end
            end
        end
    end
    for _,part in ipairs({"MainHand","SecondaryHand"}) do
        local b=_G["Character"..part.."Slot"]
        if b then C.Slot(b,_G[b:GetName().."IconTexture"],true) end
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
    local th=QUI.Style.Theme()
    if not C.repBg then
        local bg=CreateFrame("Frame",nil,f);bg.quiCharacterOwned=true;bg:EnableMouse(false);C.repBg=bg
    end
    C.repBg:ClearAllPoints()
    C.repBg:SetPoint("TOPLEFT",f,"TOPLEFT",14,-66)
    C.repBg:SetPoint("BOTTOMRIGHT",f,"BOTTOMRIGHT",-14,14)
    C.repBg:SetFrameLevel(f:GetFrameLevel()+1)
    C.repBg:Show();panel(C.repBg,.12)

    if _G.ReputationFrameFactionLabel then
        font(_G.ReputationFrameFactionLabel,QUI.db.character.fontSize)
        color(_G.ReputationFrameFactionLabel,th.muted[1],th.muted[2],th.muted[3],1)
        place(_G.ReputationFrameFactionLabel,170,18,"TOPLEFT",f,"TOPLEFT",22,-44)
        _G.ReputationFrameFactionLabel:SetJustifyH("LEFT")
    end
    if _G.ReputationFrameStandingLabel then
        font(_G.ReputationFrameStandingLabel,QUI.db.character.fontSize)
        color(_G.ReputationFrameStandingLabel,th.muted[1],th.muted[2],th.muted[3],1)
        place(_G.ReputationFrameStandingLabel,108,18,"TOPRIGHT",f,"TOPRIGHT",-36,-44)
        _G.ReputationFrameStandingLabel:SetJustifyH("CENTER")
    end
    local scrollW = math.max(240, f:GetWidth() - 52)
    local scrollH = math.max(280, f:GetHeight() - 88)
    place(_G.ReputationListScrollFrame,scrollW,scrollH,"TOPLEFT",C.repBg,"TOPLEFT",4,-4)
    scrollbar(_G.ReputationListScrollFrame,3)
    for i=1,15 do
        local name="ReputationBar"..i;local row=_G[name];local status=_G[name.."ReputationBar"]
        if row then
            save(row).p=true;row:SetPoint("TOPRIGHT",C.repBg,"TOPRIGHT",-22,-6-(i-1)*21)
            highlight(row:GetHighlightTexture())
        end
        if status then
            size(status,108,14)
            bar(status)
            panel(status,.12)
            local stText=_G[name.."ReputationBarFactionStanding"]
            if stText then
                font(stText,math.max(9,QUI.db.character.fontSize-1))
                color(stText,th.text[1],th.text[2],th.text[3],1)
                place(stText,104,14,"CENTER",status,"CENTER",0,0)
                stText:SetJustifyH("CENTER")
            end
        end
        for _,suffix in ipairs({"Background","LeftLine","BottomLine","ReputationBarLeftTexture","ReputationBarRightTexture"}) do alpha(_G[name..suffix],0) end
        local b=_G[name.."ExpandOrCollapseButton"];control(b,"ui-chevron.tga",row and row.isCollapsed and -math.pi/2 or 0)
        for n=1,2 do
            local t=_G[name.."ReputationBarAtWarHighlight"..n]
            texture(t,QUI.Style.white);coords(t,0,1,0,1);vertex(t,.85,.25,.22,.5)
            place(t,status and status:GetWidth() or 108,1,n==1 and "BOTTOMLEFT" or "TOPLEFT",status,n==1 and "BOTTOMLEFT" or "TOPLEFT",0,n==1 and -1 or 1)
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
    alpha(_G.PetModelFrameShadowOverlay,0)
    place(_G.CompanionModelFrame,288,160,"TOPLEFT",_G.PetPaperDollFrameCompanionFrame or f,"TOPLEFT",36,-90)
    place(_G.PetAttributesFrame,230,78,"TOPLEFT",f,"TOPLEFT",65,-320)
    place(_G.PetPaperDollFrameExpBar,312,10,"BOTTOMLEFT",f,"BOTTOMLEFT",24,90);bar(_G.PetPaperDollFrameExpBar)
    if _G.PetPaperDollFrameExpBar then decor(_G.PetPaperDollFrameExpBar,_G.PetPaperDollFrameExpBar:GetStatusBarTexture()) end
    alpha(_G.PetPaperDollXPBar1,0)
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
    local flyout=_G.EquipmentFlyoutFrame or _G.PaperDollFrameItemFlyout
    if flyout then
        decor(flyout);if flyout.buttonFrame then decor(flyout.buttonFrame);panel(flyout.buttonFrame,.6) end
        for _,b in pairs(flyout.buttons or {}) do local name=b:GetName();C.Slot(b,name and _G[name.."IconTexture"] or b.icon) end
    end
    local token=_G.TokenFrame
    if token then
        local th=QUI.Style.Theme();local c=QUI.db.general.accent
        local hr,hg,hb=c[1]*0.45+th.text[1]*0.55,c[2]*0.45+th.text[2]*0.55,c[3]*0.45+th.text[3]*0.55
        if not C.tokenBg then
            local bg=CreateFrame("Frame",nil,token);bg.quiCharacterOwned=true;bg:EnableMouse(false);C.tokenBg=bg
        end
        C.tokenBg:ClearAllPoints()
        C.tokenBg:SetPoint("TOPLEFT",token,"TOPLEFT",14,-48)
        C.tokenBg:SetPoint("BOTTOMRIGHT",token,"BOTTOMRIGHT",-14,14)
        C.tokenBg:SetFrameLevel(token:GetFrameLevel()+1)
        C.tokenBg:Show();panel(C.tokenBg,.12)

        local container=_G.TokenFrameContainer
        local contW=math.max(240,token:GetWidth()-48)
        local contH=math.max(280,token:GetHeight()-70)
        place(container,contW,contH,"TOPLEFT",C.tokenBg,"TOPLEFT",4,-4);scrollbar(container,3)
        for _,b in ipairs(container and container.buttons or {}) do
            width(b,contW-2)
            alpha(b.categoryLeft,0);alpha(b.categoryMiddle,0);alpha(b.categoryRight,0)
            highlight(b.highlight);font(b.name);font(b.count,nil,true)
            local isHeader=b.isHeader or (b.expandIcon and b.expandIcon:IsShown())
            if b.stripe then
                if isHeader then alpha(b.stripe,0)
                else texture(b.stripe,QUI.Style.white);vertex(b.stripe,1,1,1,1);alpha(b.stripe,0.04) end
            end
            if not b.quiHdrBg then
                local hbg=b:CreateTexture(nil,"BACKGROUND");hbg.quiCharacterOwned=true;hbg:SetTexture(QUI.Style.white);hbg:SetAllPoints(b);b.quiHdrBg=hbg
                local hln=b:CreateTexture(nil,"OVERLAY");hln.quiCharacterOwned=true;hln:SetTexture(QUI.Style.white)
                hln:SetPoint("BOTTOMLEFT",b,"BOTTOMLEFT",6,0);hln:SetPoint("BOTTOMRIGHT",b,"BOTTOMRIGHT",-6,0);hln:SetHeight(1);b.quiHdrLine=hln
            end
            if isHeader then
                b.quiHdrBg:SetVertexColor(th.deepBg[1],th.deepBg[2],th.deepBg[3],0.75);b.quiHdrBg:Show()
                b.quiHdrLine:SetVertexColor(c[1],c[2],c[3],0.26);b.quiHdrLine:Show()
                if b.expandIcon then
                    texture(b.expandIcon,QUI.media.."ui-chevron.tga");coords(b.expandIcon,0,1,0,1)
                    place(b.expandIcon,10,10,"LEFT",b,"LEFT",8,0)
                    vertex(b.expandIcon,th.icon[1],th.icon[2],th.icon[3],1)
                    save(b.expandIcon).r=true;b.expandIcon:SetRotation(b.isExpanded and 0 or -math.pi/2)
                end
                place(b.name,math.max(80,b:GetWidth()-34),18,"LEFT",b,"LEFT",24,0)
                place(b:GetFontString(),math.max(80,b:GetWidth()-34),18,"LEFT",b,"LEFT",24,0)
                color(b.name,hr,hg,hb,1);color(b:GetFontString(),hr,hg,hb,1)
            else
                b.quiHdrBg:Hide();b.quiHdrLine:Hide()
                local cnt=tonumber(b.count and b.count:GetText()) or 0
                local tc=cnt>0 and th.text or th.muted
                place(b.name,math.max(80,b:GetWidth()-96),18,"LEFT",b,"LEFT",12,0)
                color(b.name,tc[1],tc[2],tc[3],1)
                if b.count then
                    place(b.count,56,18,"RIGHT",b,"RIGHT",-32,0)
                    b.count:SetJustifyH("RIGHT")
                    color(b.count,tc[1],tc[2],tc[3],1)
                end
                if b.icon then
                    place(b.icon,16,16,"RIGHT",b,"RIGHT",-8,0)
                    coords(b.icon,.07,.93,.07,.93);alpha(b.icon,1)
                end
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
        if s.b then
            o:SetBackdrop(s.backdrop)
            if s.backdrop and s.bg and #s.bg>=3 then o:SetBackdropColor(unpack(s.bg)) end
            if s.backdrop and s.edge and #s.edge>=3 then o:SetBackdropBorderColor(unpack(s.edge)) end
        end
        if s.p then o:ClearAllPoints();for _,p in ipairs(s.points) do o:SetPoint(unpack(p)) end end
        if s.z then o:SetSize(s.width,s.height) elseif s.w then o:SetWidth(s.width) end
        if s.i then o:SetHitRectInsets(unpack(s.hit)) end;if s.k then o:SetClampedToScreen(s.clamped) end
        if s.m then o:EnableMouse(s.mouse) end;if s.r then o:SetRotation(0) end
    end end
    for _,p in pairs(C.panels) do p:Hide() end
    for _,r in pairs(C.controls) do r.hover:Hide();if r.icon then r.icon:Hide() end;if r.line then r.line:Hide() end end
    for _,r in pairs(C.slots) do QUI.ActionBars.ShowSurface(r.art,false,false,QUI.db.character);r.over:Hide() end
    for _,t in pairs(C.tracks) do t:Hide() end
    if C.repBg then C.repBg:Hide() end
    if C.tokenBg then C.tokenBg:Hide() end
    for i=1,7 do
        local cat=_G["CharacterStatsPaneCategory"..i]
        if cat then
            QUI.Style.HideCard(cat)
            if cat.quiCatLine then cat.quiCatLine:Hide() end
        end
    end
    for i=1,3 do
        local st=_G["PaperDollSidebarTab"..i]
        if st and st.quiSideBarLine then st.quiSideBarLine:Hide() end
    end
end
function C.Hook()
    for _,name in ipairs({"CharacterFrame_ShowSubFrame","CharacterFrame_TabBoundsCheck","CharacterFrame_Expand","CharacterFrame_Collapse","PaperDollFrame_UpdateStats","PaperDollFrame_SetSidebar","PaperDollFrame_UpdateSidebarTabs","PaperDollItemSlotButton_Update","EquipmentFlyout_Show","PaperDollFrameItemFlyout_Show",
        "ReputationFrame_Update","PetPaperDollFrame_Update","PetPaperDollFrame_UpdateTabs","PetPaperDollFrame_UpdateIsAvailable","TokenFrame_Update","TokenFrame_UpdatePopup"}) do
        if type(_G[name])=="function" and not C.hooks[name] then C.hooks[name]=true;hooksecurefunc(name,C.Request) end
    end
end
function C.Refresh()
    if InCombatLockdown() then QUI.AfterCombat("character-refresh",C.Refresh);return end -- Companion buttons use SecureFrameTemplate.
    C.Hook();if not enabled() then C.Reset();return end
    dress(_G.CharacterFrame,0);C.Main();C.Paper();C.Reputation();C.Pet();C.Extras()
end
function C.Request() if C.runner then C.runner:SetScript("OnUpdate",function(self) self:SetScript("OnUpdate",nil);QUI.Call(C.Refresh) end) end end
function C.Build() C.runner=CreateFrame("Frame");C.Hook() end
QUI.On("ADDON_LOADED",function(_,name) if QUI.ready and name=="Blizzard_TokenUI" then C.Hook();C.Request() end end)
QUI.RegisterModule("Character",C)
