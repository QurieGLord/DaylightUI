local _,DUI=...
local Inv={saved={},windows={},items={},controls={},sortButtons={},hooks={}}
DUI.Inventory=Inv
local function enabled(kind)
    local cfg=DUI.db.inventory
    return cfg.enabled and (kind=="bagnon" and cfg.bagnon or kind~="bagnon" and cfg.standard)
end
local function save(object)
    if not object then return end
    local state=Inv.saved[object]
    if not state then
        state={};Inv.saved[object]=state
        state.points={};for i=1,object:GetNumPoints() do state.points[i]={object:GetPoint(i)} end
        state.width,state.height,state.alpha=object:GetWidth(),object:GetHeight(),object:GetAlpha()
        if object.GetFont then state.font={object:GetFont()} end
        if object.GetTexCoord then state.coords={object:GetTexCoord()} end
        if object.GetBackdrop then state.backdrop=object:GetBackdrop();state.bg={object:GetBackdropColor()};state.border={object:GetBackdropBorderColor()} end
        if object.GetFrameLevel then state.level=object:GetFrameLevel() end
        if object.GetTexture then state.texture=object:GetTexture();state.vertex={object:GetVertexColor()} end
    end
    return state
end
local function restore(object)
    local s=Inv.saved[object];if not s then return end
    if s.alphaChanged then object:SetAlpha(s.alpha);s.alphaChanged=nil end
    if s.pointsChanged then
        if not s.pointsParent or object:GetParent()==s.pointsParent then object:ClearAllPoints();for _,point in ipairs(s.points) do object:SetPoint(unpack(point)) end end
        s.pointsChanged=nil
    end
    if s.sizeChanged then object:SetSize(s.width,s.height);s.sizeChanged=nil end
    if s.coordsChanged then object:SetTexCoord(unpack(s.coords));s.coordsChanged=nil end
    if s.fontChanged then object:SetFont(unpack(s.font));s.fontChanged=nil end
    if s.levelChanged then object:SetFrameLevel(s.level);s.levelChanged=nil end
    if s.backdropChanged then object:SetBackdrop(s.backdrop);object:SetBackdropColor(unpack(s.bg));object:SetBackdropBorderColor(unpack(s.border));s.backdropChanged=nil end
    if s.textureChanged then object:SetTexture(s.texture);object:SetVertexColor(unpack(s.vertex));s.textureChanged=nil end
end
local function alpha(object,value)
    if object then save(object).alphaChanged=true;object:SetAlpha(value) end
end
local function point(object,...)
    if object then local s=save(object);if not s.pointsChanged then s.pointsParent=object:GetParent() end;s.pointsChanged=true;object:ClearAllPoints();object:SetPoint(...) end
end
local function size(object,w,h)
    if object then save(object).sizeChanged=true;object:SetSize(w,h) end
end
local function font(object,n)
    if object and object.GetFont then save(object).fontChanged=true;object:SetFont(DUI.Style.Font(),n,"") end
end
local function inset(object,owner,n)
    if object then point(object,"TOPLEFT",owner,"TOPLEFT",n,-n);object:SetPoint("BOTTOMRIGHT",owner,"BOTTOMRIGHT",-n,n) end
end
local function level(frame,n)
    if frame:GetFrameLevel()~=n then save(frame).levelChanged=true;frame:SetFrameLevel(n) end
end
local function texture(button,method) return button[method] and button[method](button) end
local function states(button,on)
    for _,entry in ipairs({{"GetNormalTexture"},{"GetPushedTexture","press"},{"GetHighlightTexture","hover"},{"GetCheckedTexture","checked"}}) do
        local t=texture(button,entry[1])
        if t then
            if not on then restore(t)
            elseif not entry[2] then alpha(t,0)
            else
                local s=save(t);s.textureChanged=true;s.coordsChanged=true
                t:SetTexture(DUI.media.."action-"..entry[2]..".tga");t:SetTexCoord(0,1,0,1)
                local c=DUI.db.general.accent
                t:SetVertexColor(entry[2]=="checked" and c[1] or 1,entry[2]=="checked" and c[2] or 1,entry[2]=="checked" and c[3] or 1)
                alpha(t,entry[2]=="checked" and .65 or 1);inset(t,button,1)
            end
        end
    end
end
local function data(button,kind)
    if type(button.GetInfo)=="function" then return button:GetInfo() end
    if type(button.GetItemSlotInfo)=="function" then return button:GetItemSlotInfo() end
    if kind=="bankbag" then
        local slot=button.GetInventorySlot and button:GetInventorySlot()
        local link=slot and GetInventoryItemLink("player",slot)
        return nil,nil,nil,link and select(3,GetItemInfo(link)),nil,nil,link
    end
    if kind=="bagnonbag" then
        local icon=_G[button:GetName().."IconTexture"]
        return icon and icon:GetTexture(),nil,nil,nil,nil,nil,button.hasItem
    end
    return GetContainerItemInfo(kind=="bank" and -1 or button:GetParent():GetID(),button:GetID())
end
function Inv.Quality(rec,filled,quality)
    local cfg=DUI.db.inventory
    alpha(rec.border,0)
    local color=cfg.quality and filled and quality and quality>1 and ITEM_QUALITY_COLORS[quality]
    if cfg.quality and filled and rec.quest and rec.quest:IsShown() then color={r=1,g=.82,b=.18} end
    if color then rec.rim:SetVertexColor(color.r,color.g,color.b);rec.rim:SetAlpha(.8);rec.rim:Show() else rec.rim:Hide() end
end
function Inv.SkinItem(button,kind)
    if not button or not button:GetName() then return end
    local isBagnon=kind=="bagnon" or kind=="bagnonbag" or type(button.GetInfo)=="function" or type(button.GetItemSlotInfo)=="function"
    local cfg=DUI.db.inventory
    if InCombatLockdown() and button:IsProtected() then
        DUI.AfterCombat("inventory-item:"..tostring(button),function() Inv.SkinItem(button,kind) end);return
    end
    local rec=Inv.items[button]
    local name=button:GetName();local icon=_G[name.."IconTexture"]
    if not icon then return end
    if not rec then
        rec={icon=icon,kind=kind,normal=texture(button,"GetNormalTexture"),quest=_G[name.."IconQuestTexture"],border=button.border or _G[name.."Border"],count=_G[name.."Count"]}
        Inv.items[button]=rec
    end
    rec.kind=kind;rec.bagnon=isBagnon;rec.border=button.border or rec.border
    local on=enabled(isBagnon and "bagnon" or "standard")
    if not on then
        if rec.art then DUI.ActionBars.ShowSurface(rec.art,false,false,cfg);rec.rim:Hide();rec.text:Hide() end
        for _,object in pairs({rec.icon,rec.normal,rec.quest,rec.border,rec.count,button,_G[name.."Cooldown"]}) do restore(object) end
        states(button,false);return
    end
    if not button:IsVisible() then return end
    if not rec.art then
        rec.art=DUI.ActionBars.CreateSurface(button)
        rec.rim=rec.art.host:CreateTexture(nil,"OVERLAY");rec.rim:SetTexture(DUI.media.."action-checked.tga");rec.rim:SetAllPoints(button)
        rec.labels=CreateFrame("Frame",nil,button);rec.labels:EnableMouse(false);rec.labels:SetAllPoints(button)
        rec.text=rec.labels:CreateFontString(nil,"OVERLAY");rec.text:SetPoint("BOTTOMRIGHT",button,"BOTTOMRIGHT",-2,2);rec.text:SetJustifyH("RIGHT")
    end
    level(button,math.max(8,button:GetFrameLevel()))
    DUI.ActionBars.LayoutSurface(rec.art,button,cfg.itemBorder)
    rec.labels:SetFrameLevel(button:GetFrameLevel()+5)
    local image,count,_,quality,_,_,link=data(button,kind)
    local filled=button.hasItem or link or image
    alpha(icon,filled and save(icon).alpha or 0)
    DUI.ActionBars.ShowSurface(rec.art,true,not filled,cfg)
    inset(icon,button,cfg.itemBorder+1);save(icon).coordsChanged=true;icon:SetTexCoord(.07,.93,.07,.93)
    if rec.quest then inset(rec.quest,button,0) end
    alpha(rec.border,0);alpha(rec.count,0);states(button,true)
    Inv.Quality(rec,filled,quality)
    rec.text:SetFont(DUI.Style.Font("number"),cfg.fontSize,"OUTLINE");rec.text:SetTextColor(1,1,1,1)
    rec.text:SetShadowColor(0,0,0,1);rec.text:SetShadowOffset(1,-1)
    local text=count and count>1 and tostring(count) or ""
    if rec.count and rec.count:IsShown() and (not count or count>1) then text=rec.count:GetText() or text end
    rec.text:SetText(text);rec.text:Show()
    inset(_G[name.."Cooldown"],button,cfg.itemBorder+1)
end
function Inv.Control(button,on,label,iconic,iconFile)
    if not button then return end
    local rec=Inv.controls[button]
    if not rec then rec={};Inv.controls[button]=rec end
    button.duiEnabled=on
    if not on then
        DUI.Style.HideRound(button);if rec.label then rec.label:Hide() end;if rec.icon then rec.icon:Hide() end
        for _,region in ipairs({button:GetRegions()}) do if not region.duiOwned then restore(region) end end
        restore(button);states(button,false);return
    end
    level(button,math.max(8,button:GetFrameLevel()))
    if label then
        for _,region in ipairs({button:GetRegions()}) do if region:GetObjectType()=="Texture" and not region.duiOwned then alpha(region,0) end end
        if not rec.label then rec.label=DUI.Style.Text(button,15,"CENTER");rec.label.duiOwned=true;rec.label:SetPoint("CENTER",button,"CENTER") end
        rec.label:SetText(label);rec.label:Show();size(button,22,22)
    elseif iconFile then
        states(button,true)
        for _,region in ipairs({button:GetRegions()}) do
            if region:GetObjectType()=="Texture" and not region.duiOwned and region~=texture(button,"GetPushedTexture") and region~=texture(button,"GetHighlightTexture") and region~=texture(button,"GetCheckedTexture") then alpha(region,0) end
        end
        if not rec.icon then
            rec.icon=button:CreateTexture(nil,"OVERLAY");rec.icon.duiOwned=true;rec.icon:SetSize(13,13);rec.icon:SetPoint("CENTER",button,"CENTER")
        end
        rec.icon:SetTexture(DUI.media..iconFile);rec.icon:SetVertexColor(.90,.89,.94,1);rec.icon:Show()
    elseif iconic==false then
        for _,region in ipairs({button:GetRegions()}) do if region:GetObjectType()=="Texture" and not region.duiOwned then alpha(region,0) end end
    else
        states(button,true)
        local normal=texture(button,"GetNormalTexture");alpha(normal,0)
        for _,region in ipairs({button:GetRegions()}) do
            if region:GetObjectType()=="Texture" and region~=normal and region~=texture(button,"GetPushedTexture") and region~=texture(button,"GetHighlightTexture") and region~=texture(button,"GetCheckedTexture") and not region.duiOwned then inset(region,button,2) end
        end
    end
    DUI.Style.Shell(button,function() return DUI.db.inventory.border end,4)
    font(button.GetFontString and button:GetFontString(),DUI.db.inventory.fontSize)
end
local function fonts(frame,depth,on)
    if not frame then return end
    for _,region in ipairs({frame:GetRegions()}) do if region:GetObjectType()=="FontString" then if on==false then restore(region) else font(region,DUI.db.inventory.fontSize) end end end
    if depth>0 then for _,child in ipairs({frame:GetChildren()}) do if not child.duiDecoration then fonts(child,depth-1,on) end end end
end
local function panel(frame,kind,bank)
    local rec=Inv.windows[frame]
    if not rec then
        rec={kind=kind};Inv.windows[frame]=rec
        rec.panel=CreateFrame("Frame",nil,frame);rec.panel:EnableMouse(false)
        if bank and not DUI.isMoP then rec.panel:SetPoint("TOPLEFT",frame,"TOPLEFT",12,-12);rec.panel:SetPoint("BOTTOMRIGHT",frame,"BOTTOMRIGHT",-30,70)
        else rec.panel:SetAllPoints(frame) end
        DUI.Style.Shell(rec.panel,function() return DUI.db.inventory.border end,7)
    end
    local on=enabled(kind)
    rec.panel.duiEnabled=on
    if on then
        level(frame,math.max(8,frame:GetFrameLevel()));rec.panel:SetFrameLevel(frame:GetFrameLevel()-1)
        rec.panel.duiBackground=DUI.Style.SurfaceColor(DUI.db.inventory.opacity,"shell");rec.panel:Show();DUI.Style.Paint(rec.panel)
        DUI.Style.FinishPanel(rec.panel,{enabled=DUI.db.inventory.embellish,intensity=.55,headerHeight=32,glint=false})
        if kind=="bagnon" then save(frame).backdropChanged=true;frame:SetBackdrop(nil) end
    else rec.panel:Hide();restore(frame) end
    return rec,on
end
function Inv.SortMode(frame,rec)
    if rec.kind=="bagnon" then
        local id=frame.frameID
        if id~="inventory" and id~="bank" then return nil end
        local settings=frame.GetSettings and frame:GetSettings()
        local player=settings and settings.GetPlayerFilter and settings:GetPlayerFilter()
        if player and player~=UnitName("player") then return nil end
        return id=="bank" and "bank" or "inventory"
    end
    if rec.bank then return "bank" end
    local id=frame:GetID();if id==-2 then return nil end
    return id>4 and "bank" or "inventory"
end
function Inv.UpdateSortButtons()
    if not DUI.db then return end
    for button,info in pairs(Inv.sortButtons) do
        local supported=info.rec.kind=="bagnon" and (info.frame.frameID=="inventory" or info.frame.frameID=="bank") or info.rec.kind~="bagnon" and (info.rec.bank or info.frame:GetID()~=-2)
        local on=enabled(info.rec.kind) and DUI.db.inventory.sortButton and supported
        if on then
            button:Show();local mode=Inv.SortMode(info.frame,info.rec)
            local available=mode and (mode~="bank" or DUI.InventorySort.AtBank())
            button:SetAlpha(available and 1 or .4)
            local c=DUI.db.general.accent
            button.icon:SetVertexColor(DUI.InventorySort.running and c[1] or .9,DUI.InventorySort.running and c[2] or .9,DUI.InventorySort.running and c[3] or .94,1)
        else button:Hide() end
    end
end
local function sortButton(frame,rec)
    if not rec.sort then
        local b=DUI.Style.Button(frame,"",20,function()
            if DUI.InventorySort.running then DUI.InventorySort.Stop("Сортировка остановлена.");return end
            local mode=Inv.SortMode(frame,rec)
            if not mode then DUI.Print("Сортировка доступна для текущего персонажа, в инвентаре или у банкира.");return end
            DUI.InventorySort.Start(mode)
        end)
        b:SetSize(20,20);b.icon=b:CreateTexture(nil,"OVERLAY");b.icon:SetTexture(DUI.media.."ui-sort.tga");b.icon:SetSize(14,14);b.icon:SetPoint("CENTER",b,"CENTER")
        b:HookScript("OnEnter",function(self)
            GameTooltip:SetOwner(self,"ANCHOR_LEFT")
            local mode=Inv.SortMode(frame,rec)
            GameTooltip:SetText(DUI.InventorySort.running and "Остановить сортировку" or not mode and "Сортировка недоступна в сохранённом просмотре" or mode=="bank" and "Сортировать банк" or "Сортировать инвентарь")
            GameTooltip:Show()
        end)
        b:HookScript("OnLeave",function() GameTooltip:Hide() end)
        rec.sort=b;Inv.sortButtons[b]={frame=frame,rec=rec}
    end
    rec.sort:SetFrameLevel(frame:GetFrameLevel()+6);DUI.Style.PaintButton(rec.sort)
    rec.sort:ClearAllPoints();rec.sort:SetPoint("TOPRIGHT",rec.panel,"TOPRIGHT",rec.kind=="bagnon" and -60 or -34,-8)
end
function Inv.CenterContainer(frame)
    local first=_G[frame:GetName().."Item1"]
    if not first or first:GetParent()~=frame or not frame.size or frame.size<1 then return end
    local anchor,relative,relativePoint,x,y=first:GetPoint(1)
    if anchor~="BOTTOMRIGHT" and anchor~="TOPRIGHT" then return end
    local columns=math.min(NUM_CONTAINER_COLUMNS or 4,frame.size)
    local width=columns*first:GetWidth()+(columns-1)*5
    local pad=math.max(0,(frame:GetWidth()-width)/2)
    point(first,anchor,relative,relativePoint,-pad,y)
end
function Inv.SkinContainer(frame)
    if not frame or not frame:GetName() then return end
    if InCombatLockdown() and frame:IsProtected() then DUI.AfterCombat("inventory-window:"..tostring(frame),function() Inv.SkinContainer(frame) end);return end
    local rec,on=panel(frame,"standard")
    local name=frame:GetName()
    for _,suffix in ipairs({"BackgroundTop","BackgroundMiddle1","BackgroundMiddle2","BackgroundBottom","Background1Slot"}) do
        local object=_G[name..suffix];if on then alpha(object,0) else restore(object) end
    end
    local portrait,title,portraitButton,close,money=_G[name.."Portrait"],_G[name.."Name"],_G[name.."PortraitButton"],_G[name.."CloseButton"],_G[name.."MoneyFrame"]
    Inv.Control(close,on,"×")
    if on then
        point(portrait,"TOPLEFT",frame,"TOPLEFT",12,-10);size(portrait,20,20)
        point(portraitButton,"TOPLEFT",frame,"TOPLEFT",12,-10);size(portraitButton,20,20)
        point(title,"TOPLEFT",frame,"TOPLEFT",40,-13);size(title,math.max(12,frame:GetWidth()-104),16);font(title,DUI.db.inventory.fontSize)
        point(close,"TOPRIGHT",frame,"TOPRIGHT",-6,-6)
        if frame:GetID()==0 then point(money,"BOTTOMRIGHT",frame,"BOTTOMRIGHT",-12,8) end
        fonts(money,2)
    else for _,object in pairs({portrait,title,portraitButton,money}) do restore(object) end;fonts(money,2,false) end
    if on then Inv.CenterContainer(frame) end
    for i=1,MAX_CONTAINER_ITEMS or 36 do Inv.SkinItem(_G[name.."Item"..i],"container") end
    if on then
        local id=frame:GetID();local key="container_bag_"..id
        DUI.Movers.Register(key,frame,function() return {enabled=enabled("standard")} end,{label=id==-2 and "Связка ключей" or "Сумка "..id,position=true,
            restore=true,active=function() return frame:IsShown() and frame:GetID()==id end})
        DUI.Movers.Position(key,frame)
    end
    local search=_G.BagItemSearchBox
    if search and frame:GetID()==0 then
        if on then
            for _,suf in ipairs({"Left","Middle","Right"}) do alpha(_G["BagItemSearchBox"..suf],0) end
            search.duiEnabled=true;DUI.Style.Shell(search,function() return DUI.db.inventory.border end,4);font(search,DUI.db.inventory.fontSize)
        else search.duiEnabled=false;DUI.Style.HideRound(search);restore(search) end
    end
    sortButton(frame,rec);Inv.UpdateSortButtons()
end
function Inv.SkinBank()
    if not BankFrame then return end
    local rec,on=panel(BankFrame,"standard",true);rec.bank=true
    for _,region in ipairs({BankFrame:GetRegions()}) do
        if region:GetObjectType()=="Texture" then if on then alpha(region,0) else restore(region) end
        elseif on and region:GetObjectType()=="FontString" then font(region,DUI.db.inventory.fontSize) else restore(region) end
    end
    for _,cname in ipairs({"BankFrameMoneyFrameInset","BankFrameMoneyFrameBorder","BankPortraitTexture"}) do
        local o=_G[cname]
        if o then
            if o.GetRegions then
                for _,r in ipairs({o:GetRegions()}) do if r:GetObjectType()=="Texture" then if on then alpha(r,0) else restore(r) end end end
            elseif on then alpha(o,0) else restore(o) end
        end
    end
    local bankClose=_G.BankFrameCloseButton or _G.BankCloseButton
    Inv.Control(bankClose,on,"×");Inv.Control(BankFramePurchaseButton,on,nil,false)
    local bankSearch=_G.BankItemSearchBox
    if bankSearch then
        if on then
            for _,suf in ipairs({"Left","Middle","Right"}) do alpha(_G["BankItemSearchBox"..suf],0) end
            bankSearch.duiEnabled=true;DUI.Style.Shell(bankSearch,function() return DUI.db.inventory.border end,4);font(bankSearch,DUI.db.inventory.fontSize)
        else bankSearch.duiEnabled=false;DUI.Style.HideRound(bankSearch);restore(bankSearch) end
    end
    if on then
        point(bankClose,"TOPRIGHT",rec.panel,"TOPRIGHT",-6,-6)
        point(BankFrameTitleText,"TOPLEFT",rec.panel,"TOPLEFT",14,-8);font(BankFrameTitleText,DUI.db.inventory.fontSize+1)
        fonts(BankFramePurchaseInfo,2);fonts(BankFrameMoneyFrame,2)
        DUI.Movers.Position("bank_window",BankFrame)
    else restore(BankFrameTitleText);fonts(BankFramePurchaseInfo,2,false);fonts(BankFrameMoneyFrame,2,false) end
    for i=1,28 do Inv.SkinItem(_G["BankFrameItem"..i],"bank") end
    for i=1,7 do Inv.SkinItem(_G["BankFrameBag"..i],"bankbag") end
    sortButton(BankFrame,rec);Inv.UpdateSortButtons()
end
function Inv.SkinBagnon(frame)
    if not frame or not frame.frameID or frame.frameID=="guildbank" then return end
    local rec,on=panel(frame,"bagnon")
    sortButton(frame,rec)
    Inv.Control(frame.closeButton,on,"×")
    Inv.Control(frame.searchToggle,on,nil,nil,"ui-search.tga")
    Inv.Control(frame.bagToggle,on,nil,nil,"ui-section-bags.tga")
    Inv.Control(frame.optionsToggle,on,nil,nil,"ui-options.tga")
    Inv.Control(frame.playerSelector,on,nil,nil,"ui-section-character.tga")
    if on then
        if frame.titleFrame then
            local native=frame.titleFrame:GetFontString()
            font(native,DUI.db.inventory.fontSize+1);alpha(native,0)
            if not rec.titleText then
                rec.titleText=DUI.Style.Text(frame.titleFrame,DUI.db.inventory.fontSize+1,"LEFT");rec.titleText:SetAllPoints(frame.titleFrame)
            end
            rec.titleText:SetText((native:GetText() or ""):gsub("|c%x%x%x%x%x%x%x%x",""):gsub("|r",""))
            DUI.Style.SetTextSize(rec.titleText,DUI.db.inventory.fontSize+1);rec.titleText:Show()
        end
        if frame.searchFrame then
            save(frame.searchFrame).backdropChanged=true;frame.searchFrame.duiEnabled=true
            DUI.Style.Shell(frame.searchFrame,function() return DUI.db.inventory.border end,4);font(frame.searchFrame,DUI.db.inventory.fontSize)
        end
        fonts(frame.moneyFrame,2)
        -- Reserve one icon in the existing header; Bagnon's search/title
        -- callbacks and layout remain the owners of all other controls.
        if frame.titleFrame and DUI.db.inventory.sortButton and (frame.frameID=="inventory" or frame.frameID=="bank") then
            local s=save(frame.titleFrame);s.pointsChanged=true;frame.titleFrame:ClearAllPoints()
            for _,anchor in ipairs(s.points) do
                if anchor[1]:find("RIGHT") then frame.titleFrame:SetPoint("RIGHT",rec.sort,"LEFT",-4,0)
                else frame.titleFrame:SetPoint(unpack(anchor)) end
            end
        elseif frame.titleFrame then restore(frame.titleFrame) end
        if frame.closeButton then point(frame.closeButton,"TOPRIGHT",frame,"TOPRIGHT",-6,-6) end
        if frame.optionsToggle then point(frame.optionsToggle,"TOPRIGHT",frame,"TOPRIGHT",-34,-8) end
        local key="bagnon_"..frame.frameID
        DUI.Movers.Register(key,frame,function() return {enabled=enabled("bagnon")} end,{label="Bagnon: "..frame.frameID,position=true,
            restore=true,active=function() return frame:IsShown() end,onMoved=function() if frame.SavePosition then frame:SavePosition() end end})
        DUI.Movers.Position(key,frame)
        if frame.titleFrame and not rec.titleHook then
            rec.titleHook=true;frame.titleFrame:HookScript("OnMouseUp",function()
                local stored=DUI.db.layout[key]
                if stored and not DUI.Movers.unlocked then
                    local x,y=frame:GetCenter();local px,py=UIParent:GetCenter();local ratio=frame:GetEffectiveScale()/UIParent:GetEffectiveScale()
                    if x and px then stored.x,stored.y=x*ratio-px,y*ratio-py end
                end
            end)
        end
    else
        if rec.titleText then rec.titleText:Hide() end
        if frame.titleFrame then restore(frame.titleFrame);restore(frame.titleFrame:GetFontString()) end
        if frame.searchFrame then frame.searchFrame.duiEnabled=false;DUI.Style.HideRound(frame.searchFrame);restore(frame.searchFrame) end
        fonts(frame.moneyFrame,2,false)
    end
    local slots=frame.itemFrame and frame.itemFrame.itemSlots
    if slots then for _,row in pairs(slots) do
        if row.GetObjectType then Inv.SkinItem(row,"bagnon") else for _,button in pairs(row) do Inv.SkinItem(button,"bagnon") end end
    end end
    if frame.bagFrame then for _,button in ipairs({frame.bagFrame:GetChildren()}) do if button:GetName() and button:GetName():match("^BagnonBag") then Inv.SkinItem(button,"bagnonbag") end end end
    sortButton(frame,rec);Inv.UpdateSortButtons()
end
function Inv.Reposition()
    for frame,rec in pairs(Inv.windows) do
        if enabled(rec.kind) and frame:IsShown() then
            local key=rec.kind=="bagnon" and "bagnon_"..frame.frameID or rec.bank and "bank_window" or "container_bag_"..frame:GetID()
            DUI.Movers.Position(key,frame)
        end
    end
end
function Inv.HookBagnon()
    local b=_G.Bagnon
    if not b or not b.Frame or not b.ItemSlot or Inv.hooks[b] then return end
    Inv.hooks[b]=true
    for _,method in ipairs({"New","UpdateLook","Layout","UpdateBackdrop","UpdateBackdropBorder"}) do
        if type(b.Frame[method])=="function" then
            local key=method
            hooksecurefunc(b.Frame,method,function(frame)
                if key=="Layout" and frame.frameID and frame.titleFrame and frame:IsVisible() then
                    local rec=Inv.windows[frame]
                    if rec then
                        local s=Inv.saved[frame.titleFrame]
                        if s then
                            local usesSort=false
                            local fresh={}
                            for i=1,frame.titleFrame:GetNumPoints() do
                                local pt={frame.titleFrame:GetPoint(i)}
                                if pt[2]==rec.sort then usesSort=true end
                                fresh[i]=pt
                            end
                            if not usesSort then s.points=fresh end
                        end
                    end
                    if not Inv.refreshing and not (InCombatLockdown() and frame:IsProtected()) then DUI.Call(Inv.SkinBagnon,frame) end
                end
                Inv.Request()
            end)
        end
    end
    if b.TitleFrame and type(b.TitleFrame.UpdateText)=="function" then
        hooksecurefunc(b.TitleFrame,"UpdateText",function(title)
            local frame=title:GetParent();local rec=Inv.windows[frame]
            if rec and rec.titleText and enabled("bagnon") then
                rec.titleText:SetText((title:GetFontString():GetText() or ""):gsub("|c%x%x%x%x%x%x%x%x",""):gsub("|r",""));alpha(title:GetFontString(),0)
            end
        end)
    end
    for _,method in ipairs({"New","Update","UpdateBorder","SetBorderQuality","SetBorderColor","HideBorder"}) do
        if type(b.ItemSlot[method])=="function" then
            local key=method
            hooksecurefunc(b.ItemSlot,method,function(button,quality)
                local rec=Inv.items[button]
                if (key=="SetBorderQuality" or key=="UpdateBorder" or key=="SetBorderColor" or key=="HideBorder") and rec and rec.art and enabled("bagnon") then
                    rec.border=button.border or rec.border
                    local q=type(quality)=="number" and quality or nil
                    if not q and type(button.GetInfo)=="function" then
                        local _,_,_,itemQ=button:GetInfo()
                        q=itemQ
                    end
                    Inv.Quality(rec,button.hasItem or q~=nil,q)
                elseif button.GetName and button:GetName() then DUI.Call(Inv.SkinItem,button,"bagnon") else Inv.Request() end
            end)
        end
    end
end
function Inv.Refresh()
    Inv.HookBagnon()
    for i=1,NUM_CONTAINER_FRAMES or 13 do local f=_G["ContainerFrame"..i];if f and (f:IsShown() or Inv.windows[f]) then Inv.SkinContainer(f) end end
    if BankFrame and (BankFrame:IsShown() or Inv.windows[BankFrame]) then Inv.SkinBank() end
    if _G.Bagnon and Bagnon.frames then for _,f in pairs(Bagnon.frames) do Inv.SkinBagnon(f) end end
    for button,rec in pairs(Inv.items) do Inv.SkinItem(button,rec.kind) end
end
function Inv.Request()
    if not Inv.runner or Inv.refreshing then return end
    Inv.runner:SetScript("OnUpdate",function(self)
        self:SetScript("OnUpdate",nil)
        DUI.AfterCombat("inventory-refresh",function() Inv.refreshing=true;local ok,err=pcall(Inv.Refresh);Inv.refreshing=false;if not ok then error(err) end end)
    end)
end
function Inv.Build()
    Inv.runner=CreateFrame("Frame")
    for _,name in ipairs({"ContainerFrame_GenerateFrame","ContainerFrame_Update","BankFrameItemButton_Update","UpdateBagSlotStatus"}) do
        if type(_G[name])=="function" then
            local fn=name
            hooksecurefunc(name,function(frame)
                if fn=="ContainerFrame_Update" and frame and Inv.windows[frame] then
                    for i=1,frame.size or 0 do DUI.Call(Inv.SkinItem,_G[frame:GetName().."Item"..i],"container") end
                elseif (fn=="ContainerFrame_Update" or fn=="ContainerFrame_GenerateFrame") and frame then DUI.Call(Inv.SkinContainer,frame)
                elseif fn=="BankFrameItemButton_Update" and frame then DUI.Call(Inv.SkinItem,frame,frame.isBag and "bankbag" or "bank")
                else Inv.Request() end
            end)
        end
    end
    if type(updateContainerFrameAnchors)=="function" then hooksecurefunc("updateContainerFrameAnchors",function() DUI.AfterCombat("inventory-position",Inv.Reposition) end) end
    for i=1,NUM_CONTAINER_FRAMES or 13 do local f=_G["ContainerFrame"..i];if f then f:HookScript("OnShow",function(self) DUI.Call(Inv.SkinContainer,self) end) end end
    if BankFrame then
        BankFrame:HookScript("OnShow",function() DUI.Call(Inv.SkinBank) end)
        DUI.Movers.Register("bank_window",BankFrame,function() return {enabled=enabled("standard")} end,{label="Банк",position=true,restore=true,active=function() return BankFrame:IsShown() end})
    end
    Inv.HookBagnon()
end
DUI.On("ADDON_LOADED",function() if DUI.ready then Inv.Request() end end)
DUI.On("BANKFRAME_OPENED",Inv.Request)
DUI.On("BANKFRAME_CLOSED",function() Inv.UpdateSortButtons() end)
DUI.RegisterModule("Inventory",Inv)
