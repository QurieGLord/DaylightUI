local _,DUI=...
local Skin={saved={},panels={},illustrations={},buttons={},tabs={},hooks={},geometry={}}
DUI.Talents=Skin
local function enabled(kind) local c=DUI.db.talents;return c.enabled and (kind=="talented" and c.talented or kind~="talented" and c.standard) end
local function save(object)
    if not object then return end
    local s=Skin.saved[object]
    if not s then
        s={alpha=object:GetAlpha()};Skin.saved[object]=s
        if object.GetFont then s.font={object:GetFont()} end
        if object.GetTexCoord then s.coords={object:GetTexCoord()} end
        if object.GetBackdrop then s.backdrop=object:GetBackdrop();s.bg={object:GetBackdropColor()};s.border={object:GetBackdropBorderColor()} end
        if object.GetFrameLevel then s.level=object:GetFrameLevel() end
        s.width,s.height=object:GetWidth(),object:GetHeight()
        if object.GetTexture then s.texture=object:GetTexture() end
        if object.GetVertexColor then s.vertex={object:GetVertexColor()} end
        if object.GetTextColor then s.textColor={object:GetTextColor()} end
        if object.IsMouseEnabled then s.mouse=object:IsMouseEnabled() end
        if object.GetHitRectInsets then s.hit={object:GetHitRectInsets()} end
        s.parent=object:GetParent();s.points={};for i=1,object:GetNumPoints() do s.points[i]={object:GetPoint(i)} end
    elseif object:GetObjectType()=="Frame" and s.parent~=object:GetParent() and not s.p then
        s.parent=object:GetParent();s.points={};for i=1,object:GetNumPoints() do s.points[i]={object:GetPoint(i)} end
        if s.l and s.parent then local p=Skin.saved[s.parent];s.level=(p and p.l and p.level or s.parent:GetFrameLevel())+1 end
    end
    return s
end
local function restore(object)
    local s=Skin.saved[object];if not s then return end
    if s.a then object:SetAlpha(s.alpha);s.a=nil end
    if s.f then object:SetFont(unpack(s.font));s.f=nil end
    if s.c then object:SetTexCoord(unpack(s.coords));s.c=nil end
    if s.p then object:SetParent(s.parent);object:ClearAllPoints();for _,p in ipairs(s.points) do object:SetPoint(unpack(p)) end;s.p=nil end
    if s.b then object:SetBackdrop(s.backdrop);object:SetBackdropColor(unpack(s.bg));object:SetBackdropBorderColor(unpack(s.border));s.b=nil end
    if s.l then
        if object:GetObjectType()=="Button" and object:GetParent() and object:GetParent().duiTalentedTree then s.level=object:GetParent():GetFrameLevel()+1 end
        object:SetFrameLevel(s.level);s.l=nil
    end
    if s.z then object:SetSize(s.width,s.height);s.z=nil end
    if s.t then object:SetTexture(s.texture);s.t=nil end
    if s.v then object:SetVertexColor(unpack(s.vertex));s.v=nil end
    if s.q then object:SetTextColor(unpack(s.textColor));s.q=nil end
    if s.m then object:EnableMouse(s.mouse);s.m=nil end
    if s.h then object:SetHitRectInsets(unpack(s.hit));s.h=nil end
end
local function alpha(object,n) if object then save(object).a=true;object:SetAlpha(n) end end
local function font(object,n)
    if object and object.GetFont then save(object).f=true;object:SetFont(DUI.Style.Font(),n,"") end
end
local function lift(frame)
    if frame:GetFrameLevel()<8 then save(frame).l=true;frame:SetFrameLevel(8) end
end
local function shell(frame,on,main)
    local p=Skin.panels[frame]
    if not p then
        p=CreateFrame("Frame",nil,frame);p.duiTalentsOwned=true;p:EnableMouse(false);p:SetAllPoints(frame)
        DUI.Style.Shell(p,function() return DUI.db.talents.border end,main and 8 or 5);Skin.panels[frame]=p
    end
    p.duiEnabled=on
    if on then
        lift(frame);p:SetFrameLevel(frame:GetFrameLevel()-1)
        p.duiBorderTint={.28,.28,.34,.18}
        p.duiBackground=DUI.Style.SurfaceColor(main and DUI.db.talents.opacity or .50,main and "shell" or "flat");p:Show();DUI.Style.Paint(p)
    else p:Hide();restore(frame) end
end
function Skin.Illustration(frame,regions,on)
    if not frame then return end
    local rec=Skin.illustrations[frame]
    if not on then
        if rec then
            rec.host:Hide()
            for region in pairs(rec.veils) do restore(region) end
        end
        return
    end
    if not rec then
        rec={host=CreateFrame("Frame",nil,frame),veils={}};Skin.illustrations[frame]=rec
        rec.host.duiTalentsOwned=true;rec.host:EnableMouse(false);rec.host:SetAllPoints(frame)
    end
    -- Original quarters and their UVs/anchors stay intact. A separate frame below
    -- the tree keeps the veil below Talented's BORDER branches and native text.
    rec.host:SetFrameLevel(math.max(0,frame:GetFrameLevel()-1));rec.host:Show()
    for _,region in ipairs(regions) do
        save(region).p=true;region:SetParent(rec.host);alpha(region,1)
        local veil=rec.veils[region]
        if not veil then
            veil=rec.host:CreateTexture(nil,"OVERLAY");veil:SetTexture("Interface\\Buttons\\WHITE8X8")
            veil:SetAllPoints(region);rec.veils[region]=veil
        end
        local db=DUI.Style.Theme().deepBg;veil:SetVertexColor(db[1],db[2],db[3]);veil:SetAlpha(1-DUI.db.talents.background)
        if frame.duiTalentedTree then
            -- Talented's four texture files contain atlas padding. A veil is
            -- solid, so drawing over that padding creates a dark tail outside
            -- the window. Clip only the veil, keeping the original artwork.
            local x=(region==frame.topright or region==frame.bottomright) and frame.topleft:GetWidth() or 0
            local y=(region==frame.bottomleft or region==frame.bottomright) and frame.topleft:GetHeight() or 0
            local w=math.min(region:GetWidth(),frame:GetWidth()-x);local h=math.min(region:GetHeight(),frame:GetHeight()-y)
            veil:ClearAllPoints();veil:SetPoint("TOPLEFT",frame,"TOPLEFT",x,-y);veil:SetSize(math.max(.01,w),math.max(.01,h))
            if w>0 and h>0 then veil:Show() else veil:Hide() end
        end
    end
end
local function control(button,on,label)
    if not button then return end
    if on then save(button) end
    local caption=button.GetFontString and button:GetFontString()
    if on and caption then save(caption) end
    DUI.Inventory.Control(button,on,label,false)
    if on then
        button.duiBorder=function() return DUI.db.talents.border end
        button.duiBorderTint={.28,.28,.34,.22};button.duiBackground=DUI.Style.SurfaceColor(.42,"button");button.duiCorner=3;DUI.Style.Paint(button)
        font(button.GetFontString and button:GetFontString(),DUI.db.talents.fontSize)
    else
        if button.GetFontString then restore(button:GetFontString()) end
    end
end
local function place(object,width,height,...)
    if not object then return end
    local s=save(object);Skin.geometry[object]=true;s.p=true
    object:ClearAllPoints();object:SetPoint(...)
    if width then s.z=true;object:SetSize(width,height) end
end
local function ink(object,r,g,b)
    if object then save(object).q=true;object:SetTextColor(r,g,b) end
end
function Skin.Scrollbar(on)
    local bar=_G.PlayerTalentFrameScrollFrameScrollBar
    if not bar then return end
    if not Skin.scrollTrack then
        Skin.scrollTrack=bar:CreateTexture(nil,"BACKGROUND");Skin.scrollTrack.duiOwned=true
        Skin.scrollTrack:SetTexture(DUI.Style.white);Skin.scrollTrack:SetPoint("TOP",bar,"TOP");Skin.scrollTrack:SetPoint("BOTTOM",bar,"BOTTOM");Skin.scrollTrack:SetWidth(2)
    end
    if on then
        local scroll=PlayerTalentFrameScrollFrame
        place(bar,10,scroll:GetHeight(),"TOPLEFT",scroll,"TOPRIGHT",5,0)
        -- Both ends follow the viewport; native value/wheel/drag scripts remain.
        bar:SetPoint("BOTTOMLEFT",scroll,"BOTTOMRIGHT",5,0)
        local thumb=bar:GetThumbTexture()
        if thumb then
            local s=save(thumb);s.t=true;s.c=true;s.v=true;s.z=true
            thumb:SetTexture(DUI.Style.white);thumb:SetTexCoord(0,1,0,1);thumb:SetVertexColor(.65,.62,.74,.65);thumb:SetSize(5,32)
        end
        Skin.scrollTrack:SetVertexColor(.7,.68,.8,.14);Skin.scrollTrack:Show()
    else
        restore(bar);restore(bar:GetThumbTexture());Skin.scrollTrack:Hide()
    end
    for _,suffix in ipairs({"ScrollUpButton","ScrollDownButton"}) do
        local button=_G["PlayerTalentFrameScrollFrameScrollBar"..suffix]
        if button then
            if on then save(button).m=true;button:EnableMouse(false);alpha(button,0) else restore(button) end
        end
    end
    for _,name in ipairs({"PlayerTalentFrameScrollFrameBackgroundTop","PlayerTalentFrameScrollFrameBackgroundBottom","PlayerTalentFrameScrollButtonOverlay"}) do
        if on then alpha(_G[name],0) else restore(_G[name]) end
    end
end
function Skin.NativeLayout(on)
    local root=PlayerTalentFrame
    if not on then
        for object in pairs(Skin.geometry) do restore(object) end
        if Skin.spent then Skin.spent:Hide() end
        Skin.Scrollbar(false);return
    end
    local preview=_G.PlayerTalentFramePreviewBar
    local status=_G.PlayerTalentFrameStatusFrame
    local activate=_G.PlayerTalentFrameActivateButton
    local top=(status and status:IsShown() or activate and activate:IsShown()) and 70 or 44
    local specs={}
    for i=1,8 do local tab=_G["PlayerSpecTab"..i];if tab and tab:IsShown() then specs[#specs+1]=tab end end
    if #specs>0 then top=top+36 end
    local extra=preview and preview:IsShown() and 28 or 0
    save(root).z=true;save(root).h=true;Skin.geometry[root]=true
    root:SetSize(336,top+418+extra);root:SetHitRectInsets(0,0,0,0)
    place(_G.PlayerTalentFrameScrollFrame,296,332,"TOP",root,"TOP",0,-top)
    place(_G.PlayerTalentFrameTitleText,nil,nil,"TOP",root,"TOP",0,-17)
    ink(_G.PlayerTalentFrameTitleText,.9,.89,.94)
    place(_G.PlayerTalentFrameCloseButton,22,22,"TOPRIGHT",root,"TOPRIGHT",-10,-9)
    local row=#specs>0 and 36 or 0
    for i,tab in ipairs(specs) do place(tab,28,28,"TOP",root,"TOP",(i-(#specs+1)/2)*34,-37) end
    place(status,296,20,"TOP",root,"TOP",0,-40-row)
    place(activate,nil,nil,"TOP",root,"TOP",0,-39-row)
    place(_G.PlayerTalentFramePointsBar,296,34,"TOP",root,"TOP",0,-top-338)
    place(preview,296,24,"TOP",root,"TOP",0,-top-374)
    local spent=_G.PlayerTalentFrameSpentPointsText
    local remaining=_G.PlayerTalentFrameTalentPointsText
    if spent then
        if not Skin.spent then Skin.spent=DUI.Style.Text(PlayerTalentFramePointsBar,11,"LEFT");Skin.spent:SetPoint("TOPLEFT",PlayerTalentFramePointsBar,"TOPLEFT");Skin.spent:SetSize(296,16) end
        local name=GetTalentTabInfo and GetTalentTabInfo(root.currentSelectedTab or 1,root.inspect,root.pet)
        Skin.spent:SetText(name and (name..": "..((root.pointsSpent or 0)+(root.previewPointsSpent or 0))) or spent:GetText())
        Skin.spent:SetFont(DUI.Style.Font(),DUI.db.talents.fontSize,"")
        local width=Skin.spent:GetStringWidth()
        if width>296 then Skin.spent:SetFont(DUI.Style.Font(),math.max(9,DUI.db.talents.fontSize*296/width),"") end
        Skin.spent:Show();alpha(spent,0)
    end
    place(remaining,296,16,"BOTTOMLEFT",_G.PlayerTalentFramePointsBar or root,"BOTTOMLEFT",0,0)
    ink(remaining,.73,.72,.8)
    local tabs,total={},0
    for i=1,4 do
        local tab=_G["PlayerTalentFrameTab"..i]
        if tab and tab:IsShown() then
            local text=tab:GetFontString();local width=text and text:GetStringWidth() or 40
            tabs[#tabs+1]={button=tab,text=text,width=width,id=i};total=total+width
        end
    end
    local count=#tabs;local factor=math.min(1,(312-math.max(0,count-1)*4-count*14)/math.max(1,total))
    local x=(root:GetWidth()-(total*factor+count*14+math.max(0,count-1)*4))/2
    local selected=PanelTemplates_GetSelectedTab and PanelTemplates_GetSelectedTab(root) or root.selectedTab or 1
    for _,entry in ipairs(tabs) do
        local width=entry.width*factor+14
        place(entry.button,width,24,"TOPLEFT",root,"TOPLEFT",x,-top-374-extra)
        place(entry.text,width-10,16,"CENTER",entry.button,"CENTER",0,1)
        if entry.text and factor<1 then entry.text:SetFont(DUI.Style.Font(),math.max(9,DUI.db.talents.fontSize*factor),"") end
        local active=entry.id==selected;local c=DUI.db.general.accent
        entry.button.duiBackground=DUI.Style.SurfaceColor(active and .55 or .25,"button")
        entry.button.duiBorderTint=active and {c[1],c[2],c[3],.38} or {.3,.3,.36,.1};DUI.Style.Paint(entry.button)
        ink(entry.text,active and .95 or .74,active and .93 or .73,active and 1 or .82)
        x=x+width+4
    end
    Skin.Scrollbar(true)
    DUI.Style.Paint(Skin.panels[root])
end
function Skin.Glyphs(on)
    local frame=_G.GlyphFrame
    if not frame then return end
    if not Skin.hooks[frame] then
        Skin.hooks[frame]=true
        frame:HookScript("OnShow",function() DUI.Call(Skin.Native) end)
        frame:HookScript("OnHide",function() DUI.Call(Skin.Native) end)
    end
    if frame:GetParent()~=PlayerTalentFrame then return end
    local visible=on and frame:IsShown()
    for _,object in pairs({_G.PlayerTalentFrameScrollFrame,_G.PlayerTalentFramePointsBar,_G.PlayerTalentFramePreviewBar,_G.PlayerTalentFrameTitleText}) do
        if visible then alpha(object,0)
        else local s=Skin.saved[object];if s and s.a then object:SetAlpha(s.alpha);s.a=nil end end
    end
    if not on then
        restore(frame);restore(_G.GlyphFrameBackground);restore(_G.GlyphFrameTitleText)
        for i=1,6 do restore(_G["GlyphFrameGlyph"..i]) end
        return
    end
    place(frame,PlayerTalentFrame:GetWidth(),PlayerTalentFrame:GetHeight(),"TOPLEFT",PlayerTalentFrame,"TOPLEFT")
    save(frame).l=true;frame:SetFrameLevel(PlayerTalentFrame:GetFrameLevel()+20)
    alpha(_G.GlyphFrameBackground,0)
    place(_G.GlyphFrameTitleText,nil,nil,"TOP",frame,"TOP",0,-17);font(_G.GlyphFrameTitleText,DUI.db.talents.fontSize)
    local positions={{0,112},{0,-112},{-95,55},{95,-55},{95,55},{-95,-55}}
    local scroll=_G.PlayerTalentFrameScrollFrame
    local offset
    if scroll then local _,_,_,_,y=scroll:GetPoint();offset=y end
    local center=PlayerTalentFrame:GetHeight()/2+(offset or -44)-166
    for i,p in ipairs(positions) do place(_G["GlyphFrameGlyph"..i],90,90,"CENTER",frame,"CENTER",p[1],p[2]+center) end
end
function Skin.Button(button,icon,slot,rank,rankBorder,on)
    if not button or not icon then return end
    local rec=Skin.buttons[button]
    if not rec then
        rec={art=DUI.ActionBars.CreateSurface(button)};Skin.buttons[button]=rec
        rec.art.host.duiTalentsOwned=true
        rec.over=CreateFrame("Frame",nil,button);rec.over.duiTalentsOwned=true;rec.over:EnableMouse(false);rec.over:SetAllPoints(button)
        rec.rim=rec.over:CreateTexture(nil,"OVERLAY");rec.rim:SetTexture(DUI.media.."action-checked.tga");rec.rim:SetAllPoints(button)
    end
    if not on then
        DUI.ActionBars.ShowSurface(rec.art,false,false,DUI.db.talents);rec.rim:Hide()
        for _,object in pairs({icon,slot,rank,rankBorder,button:GetNormalTexture(),button}) do restore(object) end
        return
    end
    local cfg=DUI.db.talents
    lift(button);DUI.ActionBars.LayoutSurface(rec.art,button,cfg.border)
    DUI.ActionBars.ShowSurface(rec.art,true,false,{showBorders=true,showBackground=true})
    rec.over:SetFrameLevel(button:GetFrameLevel()+5)
    local s=save(icon);s.p=true;s.c=true
    icon:ClearAllPoints();icon:SetPoint("TOPLEFT",button,"TOPLEFT",cfg.border+1,-cfg.border-1)
    icon:SetPoint("BOTTOMRIGHT",button,"BOTTOMRIGHT",-cfg.border-1,cfg.border+1);icon:SetTexCoord(.07,.93,.07,.93)
    alpha(button:GetNormalTexture(),0);alpha(slot,0);alpha(rankBorder,0)
    if slot then
        local r,g,b=slot:GetVertexColor();rec.rim:SetVertexColor(r,g,b);rec.rim:SetAlpha(.7);rec.rim:Show()
    else rec.rim:Hide() end
    if rank then
        save(rank).p=true;rank:SetParent(rec.over)
        rank:ClearAllPoints();rank:SetPoint("BOTTOMRIGHT",button,"BOTTOMRIGHT",1,-1)
        save(rank).f=true;rank:SetFont(DUI.Style.Font("number"),cfg.fontSize,"OUTLINE")
    end
end
function Skin.SpecTab(button,on)
    if not button then return end
    local native=button:GetNormalTexture();if not native then return end
    local rec=Skin.tabs[button]
    if not rec then
        rec={art=DUI.ActionBars.CreateSurface(button)};Skin.tabs[button]=rec;rec.art.host.duiTalentsOwned=true
        rec.over=CreateFrame("Frame",nil,button);rec.over.duiTalentsOwned=true;rec.over:EnableMouse(false);rec.over:SetAllPoints(button)
        rec.icon=rec.over:CreateTexture(nil,"ARTWORK");rec.icon:SetPoint("TOPLEFT",button,"TOPLEFT",2,-2);rec.icon:SetPoint("BOTTOMRIGHT",button,"BOTTOMRIGHT",-2,2)
        rec.icon:SetTexCoord(.07,.93,.07,.93)
        rec.selected=rec.over:CreateTexture(nil,"OVERLAY");rec.selected:SetTexture(DUI.media.."action-checked.tga");rec.selected:SetAllPoints(button)
    end
    local checked=button.GetCheckedTexture and button:GetCheckedTexture()
    local function backgrounds(restoreNative)
        for _,region in ipairs({button:GetRegions()}) do
            if region:GetObjectType()=="Texture" then
                local file=region:GetTexture()
                if type(file)=="string" and (file:find("SpellBook%-SkillLineTab") or file:find("UI%-TalentFrame%-SpecTab")) then
                    if restoreNative then restore(region) else alpha(region,0) end
                end
            end
        end
    end
    if not on then
        DUI.ActionBars.ShowSurface(rec.art,false,false,DUI.db.talents);rec.icon:Hide();rec.selected:Hide()
        restore(native);restore(checked);restore(button);backgrounds(true);return
    end
    lift(button);DUI.ActionBars.LayoutSurface(rec.art,button,DUI.db.talents.border)
    DUI.ActionBars.ShowSurface(rec.art,true,false,{showBorders=true,showBackground=true})
    rec.over:SetFrameLevel(button:GetFrameLevel()+3)
    rec.icon:SetTexture(native:GetTexture());rec.icon:Show();alpha(native,0);alpha(checked,0);backgrounds(false)
    if button.GetChecked and button:GetChecked() then local c=DUI.db.general.accent;rec.selected:SetVertexColor(c[1],c[2],c[3]);rec.selected:SetAlpha(.7);rec.selected:Show() else rec.selected:Hide() end
end
local function textRegions(frame,on)
    for _,region in ipairs({frame:GetRegions()}) do
        if region:GetObjectType()=="FontString" then if on then font(region,DUI.db.talents.fontSize) else restore(region) end end
    end
end
function Skin.Native()
    local root=_G.PlayerTalentFrame;if not root then return end
    if InCombatLockdown() and root:IsProtected() then DUI.AfterCombat("talents-native",Skin.Native);return end
    local on=enabled("standard");shell(root,on,true)
    for _,suffix in ipairs({"Portrait","TopLeft","TopRight","BottomLeft","BottomRight","ActiveSpecTabHighlight"}) do
        local region=_G["PlayerTalentFrame"..suffix];if on then alpha(region,0) else restore(region) end
    end
    if on then alpha(_G.PlayerTalentFrameActiveTalentGroupFrame,0) else restore(_G.PlayerTalentFrameActiveTalentGroupFrame) end
    local backgrounds={}
    for _,suffix in ipairs({"TopLeft","TopRight","BottomLeft","BottomRight"}) do backgrounds[#backgrounds+1]=_G["PlayerTalentFrameBackground"..suffix] end
    Skin.Illustration(_G.PlayerTalentFrameScrollFrame or root,backgrounds,on)
    textRegions(root,on)
    for _,name in ipairs({"PlayerTalentFrameActivateButton","PlayerTalentFrameResetButton","PlayerTalentFrameLearnButton",
        "PlayerTalentFrameTab1","PlayerTalentFrameTab2","PlayerTalentFrameTab3","PlayerTalentFrameTab4"}) do control(_G[name],on) end
    control(_G.PlayerTalentFrameCloseButton,on,"×")
    for i=1,8 do Skin.SpecTab(_G["PlayerSpecTab"..i],on) end
    for _,name in ipairs({"PlayerTalentFramePointsBar","PlayerTalentFramePreviewBar","PlayerTalentFrameStatusFrame","PlayerTalentFramePreviewBarFiller"}) do
        local frame=_G[name]
        if frame then
            for _,region in ipairs({frame:GetRegions()}) do
                if region:GetObjectType()=="Texture" then if on then alpha(region,0) else restore(region) end end
            end
            textRegions(frame,on)
        end
    end
    for i=1,MAX_NUM_TALENTS or 40 do
        local name="PlayerTalentFrameTalent"..i
        Skin.Button(_G[name],_G[name.."IconTexture"],_G[name.."Slot"],_G[name.."Rank"],_G[name.."RankBorder"],on)
    end
    if not on then restore(_G.PlayerTalentFrameSpentPointsText) end
    Skin.NativeLayout(on)
    Skin.Glyphs(on)
end
local function walk(frame,on,depth)
    if depth>7 or frame.duiTalentsOwned or frame.duiDecoration then return end
    if frame.texture and frame.type and frame.unlock then Skin.SpecTab(frame,on);return end
    if frame.texture and frame.slot and frame.rank then
        Skin.Button(frame,frame.texture,frame.slot,frame.rank,frame.rank.texture,on);return
    end
    if frame.topleft and frame.topright and frame.bottomleft and frame.bottomright then
        if on then save(frame) end
        shell(frame,on,false)
        Skin.Illustration(frame,{frame.topleft,frame.topright,frame.bottomleft,frame.bottomright},on)
        control(frame.clear,on,"×")
    end
    textRegions(frame,on)
    for _,child in ipairs({frame:GetChildren()}) do walk(child,on,depth+1) end
end
local function talentedConfig()
    local c=DUI.db.talents;return {enabled=enabled("talented"),border=c.border,fontSize=c.fontSize,opacity=c.opacity}
end
local ui=DUI.NativeSkin.New(talentedConfig,function() Skin.Request() end)
Skin.talentedUI=ui
local talentedGeometry={}
local function rememberLayout(o)
    local r=ui.saved[o];if not r or not r.active then return end
    if r.talentedPoints then
        local p={};for i=1,o:GetNumPoints() do p[i]={o:GetPoint(i)} end
        local same=#p==#r.talentedPoints
        for i,point in ipairs(p) do for j,v in ipairs(point) do if not r.talentedPoints[i] or r.talentedPoints[i][j]~=v then same=false end end end
        if not same then r.points=p end
    end
    if r.talentedSize then
        if o:GetWidth()~=r.talentedSize[1] then r.width=o:GetWidth() end
        if o:GetHeight()~=r.talentedSize[2] then r.height=o:GetHeight() end
    end
end
local function tsize(o,w,h)
    if not o then return end
    rememberLayout(o);ui:Size(o,w,h);ui.saved[o].talentedSize={w,h};talentedGeometry[o]=true
end
local function tplace(o,w,h,...)
    if not o then return end
    rememberLayout(o);ui:Place(o,w,h,...)
    local r=ui.saved[o];r.talentedPoints={};for i=1,o:GetNumPoints() do r.talentedPoints[i]={o:GetPoint(i)} end
    if w then r.talentedSize={w,h} end;talentedGeometry[o]=true
end
local function tpanel(frame,main)
    local p=ui:Panel(frame,main and 1 or .18)
    if main then DUI.Style.FinishPanel(p,{enabled=true,intensity=.45,headerHeight=72,glint=false}) end
    return p
end
local function tbutton(b)
    if not b then return end
    ui:Button(b)
    for _,key in ipairs({"left","middle","right"}) do ui:Alpha(b[key],0) end
    local rec=ui.controls[b]
    if not b.duiTalentedSoftHover then
        b.duiTalentedSoftHover=true
        b:HookScript("OnEnter",function() if enabled("talented") then rec.hover:SetVertexColor(.65,.69,.79,.055) end end)
    end
    ui:Font(b:GetFontString(),math.min(12,DUI.db.talents.fontSize))
end
local function tcheck(cb,width)
    if not cb then return end
    local checked=cb:GetCheckedTexture();ui:Decor(cb,checked);tpanel(cb)
    local v=cb:IsEnabled();local active=v and v~=0
    if checked then ui:Texture(checked,DUI.media.."ui-check.tga");ui:Coords(checked,0,1,0,1);local c=DUI.db.general.accent;ui:Vertex(checked,c[1],c[2],c[3],active and 1 or .35) end
    tplace(cb.label,width,18,"LEFT",cb,"RIGHT",7,0);ui:Font(cb.label);ui:Color(cb.label,active and .82 or .48,active and .84 or .50,active and .91 or .57,1)
end
local watchedTalented={}
local function twatch(frame)
    if watchedTalented[frame] then return end;watchedTalented[frame]=true
    frame:HookScript("OnShow",function() DUI.Call(Skin.Talented) end)
end
local function talentedTrees(root)
    local trees={}
    for _,child in ipairs({root:GetChildren()}) do
        if child.topleft and child.topright and child.bottomleft and child.bottomright then
            child.duiTalentedTree=true
            if child:IsShown() then trees[#trees+1]=child end
        end
    end
    table.sort(trees,function(a,b)
        if a.tab and b.tab then return a.tab<b.tab end
        local _,_,_,x=a:GetPoint();local _,_,_,y=b:GetPoint();return (x or 0)<(y or 0)
    end)
    return trees
end
function Skin.TalentedLayout(root,trees)
    if #trees==0 then return end
    local main=root.bactions~=nil;local contentWidth,height=0,0
    for _,tree in ipairs(trees) do contentWidth=contentWidth+tree:GetWidth();height=math.max(height,tree:GetHeight()) end
    contentWidth=contentWidth+(#trees-1)*8
    local width=math.max(contentWidth+32,main and 248 or 0);local narrow=main and #trees==1
    local top=main and (narrow and 108 or 76) or 32
    local counter=root.pointsleft and root.pointsleft.text
    ui:Font(counter)
    local counterWidth=counter and root.pointsleft:IsShown() and math.min(width-32,counter:GetStringWidth()) or 0
    local footer=main and ((width<400 and counterWidth>0) and 48 or 28) or 12
    tsize(root,width,top+height+footer)
    local x=(width-contentWidth)/2
    for _,tree in ipairs(trees) do tplace(tree,nil,nil,"TOPLEFT",root,"TOPLEFT",x,-top);x=x+tree:GetWidth()+8 end
    if main then
        local bw=narrow and (width-68)/2 or 104
        tplace(root.bactions,bw,24,"TOPLEFT",root,"TOPLEFT",16,-10);tbutton(root.bactions)
        tplace(root.bmode,bw,24,"TOPLEFT",root,"TOPLEFT",16+bw+8,-10);tbutton(root.bmode)
        tplace(root.bglyphs,narrow and bw or 88,24,"TOPLEFT",root,"TOPLEFT",narrow and 16 or 16+2*(bw+8),narrow and -42 or -10);tbutton(root.bglyphs)
        local nameY=narrow and 74 or 42;local nameWidth=narrow and width-32 or width-132
        if root.editname then
            ui:Backdrop(root.editname);ui:Decor(root.editname)
            tplace(root.editname,nameWidth,24,"TOPLEFT",root,"TOPLEFT",16,-nameY);ui:Font(root.editname);ui:Color(root.editname,.9,.92,.98,1);tpanel(root.editname)
        end
        tplace(root.targetname,nameWidth,20,"TOPLEFT",root,"TOPLEFT",16,-nameY-2);ui:Font(root.targetname);ui:Color(root.targetname,.87,.89,.96,1)
        tplace(root.points,88,18,"TOPRIGHT",root,"TOPRIGHT",-16,-45);ui:Font(root.points,math.min(11,DUI.db.talents.fontSize))
        local bottom=footer==48 and 25 or 5
        tplace(root.checkbox,18,18,"BOTTOMLEFT",root,"BOTTOMLEFT",16,bottom)
        tcheck(root.checkbox,math.max(40,width-75-(footer==48 and 0 or counterWidth)))
        tplace(root.bactivate,128,22,"BOTTOM",root,"BOTTOM",0,bottom-1);tbutton(root.bactivate)
        tplace(root.pointsleft,counterWidth>0 and counterWidth or 120,18,"BOTTOMRIGHT",root,"BOTTOMRIGHT",-16,5)
        tplace(counter,counterWidth>0 and counterWidth or 120,18,"CENTER",root.pointsleft,"CENTER",0,0)
    else
        local title=root.duiTalentedTitle
        if not title then title=root:CreateFontString(nil,"OVERLAY");root.duiTalentedTitle=title;ui.owned[title]=true end
        title:SetFont(DUI.Style.Font(),math.min(13,DUI.db.talents.fontSize+1),"")
        title:SetText(root.view and root.view.template and root.view.template.name or "Таланты")
        title:SetSize(width-64,18);title:ClearAllPoints();title:SetPoint("TOP",root,"TOP",0,-10);title:SetTextColor(.9,.92,.98,1);title:Show()
    end
    tplace(root.close,20,20,"TOPRIGHT",root,"TOPRIGHT",-8,-8);ui:Button(root.close,"ui-close.tga")
end
function Skin.TalentedGlyphs()
    local f=_G.TalentedGlyphs;if not f then return end
    twatch(f);ui:Backdrop(f);tpanel(f,true);tsize(f,352,430)
    ui:Save(f).i=true;f:SetHitRectInsets(0,0,0,0)
    ui:Alpha(f.background,0);ui:Alpha(f.portrait,0)
    tplace(f.title,288,20,"TOP",f,"TOP",0,-14);ui:Font(f.title,math.min(14,DUI.db.talents.fontSize+2));ui:Color(f.title,.92,.93,.99,1)
    tplace(f.close,20,20,"TOPRIGHT",f,"TOPRIGHT",-8,-8);ui:Button(f.close,"ui-close.tga")
    -- Keep the native socket objects, sizes, art, animations, IDs and groups.
    local positions={{0,112},{0,-112},{-94,56},{94,-56},{94,56},{-94,-56}}
    for i,p in ipairs(positions) do local glyph=f.glyphs and f.glyphs[i];tplace(glyph,nil,nil,"CENTER",f,"CENTER",p[1],p[2]) end
    tplace(f.glow,344,422,"TOPLEFT",f,"TOPLEFT",4,-4)
    tplace(f.checkbox,18,18,"BOTTOMLEFT",f,"BOTTOMLEFT",16,12);tcheck(f.checkbox,288)
end
function Skin.TalentedMenu()
    local t=_G.Talented
    local dropdown=t and (t.dropdown or _G.TalentedDropDown)
    if dropdown and DUI.Maps then DUI.Maps.RegisterMenu(dropdown,talentedConfig);DUI.Maps.Menus() end
end
local popupUI=DUI.NativeSkin.New(talentedConfig,function() Skin.Request() end)
Skin.talentedPopups=popupUI
local function popupText(frame,depth)
    if not frame or depth>6 or frame.duiLightPanel then return end
    for _,t in ipairs({frame:GetRegions()}) do
        if t:GetObjectType()=="FontString" then popupUI.shared[t]=true;popupUI:Font(t);popupUI:ReadableInline(t,{.88,.9,.96}) end
    end
    for _,child in ipairs({frame:GetChildren()}) do popupText(child,depth+1) end
end
function Skin.TalentedPopups()
    popupUI:Reset()
    if not enabled("talented") then return end
    for i=1,STATICPOPUP_NUMDIALOGS or 4 do
        local f=_G["StaticPopup"..i];local which=f and f.which
        if f and f:IsShown() and type(which)=="string" and which:find("TALENTED_",1,true)==1 then
            popupUI:Backdrop(f);popupUI:Panel(f);popupText(f,0)
            for j=1,3 do
                local b=f["button"..j] or _G[f:GetName().."Button"..j]
                if b then
                    local highlight=b:GetHighlightTexture();popupUI:Decor(b,highlight);popupUI:Highlight(highlight);popupUI:Panel(b,.18)
                end
            end
            for _,name in ipairs({"EditBox","WideEditBox"}) do
                local e=f[name=="EditBox" and "editBox" or "wideEditBox"] or _G[f:GetName()..name]
                if e then popupUI:Backdrop(e);popupUI:Decor(e);popupUI:Panel(e,.18);popupUI:Font(e) end
            end
        end
    end
end
function Skin.Talented()
    local t=_G.Talented;if not t then return end
    local on=enabled("talented");local roots={};local seen={}
    for _,root in pairs({t.base,t.altView,_G.TalentedFrame,_G.TalentedAltFrame}) do
        if root and root.GetObjectType and not seen[root] then roots[#roots+1]=root;seen[root]=true end
    end
    for _,root in ipairs(roots) do if InCombatLockdown() and root:IsProtected() then DUI.AfterCombat("talented-shell",Skin.Talented);return end end
    for _,root in ipairs(roots) do
        local trees=talentedTrees(root)
        twatch(root)
        for _,tree in ipairs(trees) do walk(tree,on,0) end
        if on then
            ui:Backdrop(root);tpanel(root,true);Skin.TalentedLayout(root,trees)
        elseif root.duiTalentedTitle then root.duiTalentedTitle:Hide() end
    end
    if not on then
        for object in pairs(talentedGeometry) do rememberLayout(object) end
        ui:Reset()
    else Skin.TalentedGlyphs() end
    Skin.TalentedMenu();Skin.TalentedPopups()
end
function Skin.Hook()
    if type(_G.StaticPopup_Show)=="function" and not Skin.hooks.StaticPopup_Show then
        Skin.hooks.StaticPopup_Show=true;hooksecurefunc("StaticPopup_Show",function() DUI.Call(Skin.TalentedPopups) end)
    end
    for _,name in ipairs({"TalentFrame_Update","PlayerTalentFrame_Update","PlayerTalentFrame_Refresh","PlayerTalentFrame_UpdateTabs","PlayerTalentFrame_UpdateControls","PlayerSpecTab_Update"}) do
        if type(_G[name])=="function" and not Skin.hooks[name] then Skin.hooks[name]=true;hooksecurefunc(name,function() DUI.Call(Skin.Native) end) end
    end
    local t=_G.Talented
    if t and not Skin.hooks[t] then
        Skin.hooks[t]=true
        for _,name in ipairs({"CreateBaseFrame","MakeAlternateView","MakeTalentFrame","MakeButton","UpdateView","SetMode","ToggleTalentFrame","ViewsReLayout","GetDropdownFrame","OpenTemplateMenu","OpenActionMenu","OpenLockMenu","CreateGlyphFrame","OpenGlyphFrame","ToggleGlyphFrame"}) do
            if type(t[name])=="function" then
                if name:find("Menu$") or name=="OpenGlyphFrame" or name=="ToggleGlyphFrame" or name=="ToggleTalentFrame" then
                    hooksecurefunc(t,name,function() DUI.Call(Skin.Talented);Skin.Request() end)
                else hooksecurefunc(t,name,Skin.Request) end
            end
        end
    end
    if t and t.TalentView and type(t.TalentView.__index)=="table" and not Skin.hooks[t.TalentView.__index] then
        local view=t.TalentView.__index;Skin.hooks[view]=true
        for _,name in ipairs({"SetClass","Update"}) do
            if type(view[name])=="function" then hooksecurefunc(view,name,function() DUI.Call(Skin.Talented);Skin.Request() end) end
        end
    end
end
function Skin.Refresh()
    Skin.Hook();Skin.Native();Skin.Talented()
end
function Skin.Request()
    if not Skin.runner then return end
    Skin.runner:SetScript("OnUpdate",function(self) self:SetScript("OnUpdate",nil);DUI.AfterCombat("talents-refresh",Skin.Refresh) end)
end
function Skin.Build() Skin.runner=CreateFrame("Frame");Skin.Hook() end
DUI.On("ADDON_LOADED",function(_,name)
    if DUI.ready and (name=="Blizzard_TalentUI" or name=="Blizzard_GlyphUI" or name=="Talented") then Skin.Refresh();Skin.Request() end
end)
DUI.RegisterModule("Talents",Skin)
