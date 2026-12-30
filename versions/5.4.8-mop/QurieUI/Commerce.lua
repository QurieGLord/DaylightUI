local _,QUI=...
local C={hooks={},watched={},items={}}
QUI.Commerce=C
local function config(kind)
    return function()
        local c=QUI.db.commerce
        return {enabled=c.enabled and c[kind],border=c.border,fontSize=c.fontSize,opacity=c.opacity}
    end
end
local merchant=QUI.NativeSkin.New(config("merchant"),function() C.Request() end)
local loot=QUI.NativeSkin.New(config("loot"),function() C.Request() end)
local auction=QUI.NativeSkin.New(config("auction"),function() C.Request() end)
C.merchant,C.loot,C.auction=merchant,loot,auction
local function place(ui,o,w,h,...)
    if not o then return end
    local r=ui.saved[o]
    if r and r.active and r.commercePoints then
        local current={};for i=1,o:GetNumPoints() do current[i]={o:GetPoint(i)} end
        local same=#current==#r.commercePoints
        for i,p in ipairs(current) do for j,v in ipairs(p) do if not r.commercePoints[i] or r.commercePoints[i][j]~=v then same=false end end end
        if not same then r.points=current end
    end
    ui:Place(o,w,h,...);r=ui.saved[o];r.commercePoints={};for i=1,o:GetNumPoints() do r.commercePoints[i]={o:GetPoint(i)} end
end
local function finish(p)
    QUI.Style.FinishPanel(p,{enabled=QUI.db.commerce.embellish,intensity=.55,headerHeight=40,glint=true,glintY=40})
end
local function watch(f,callback)
    if not f or C.watched[f] then return end
    C.watched[f]=true;f:HookScript("OnShow",function() QUI.Call(callback) end)
end
local function item(ui,b,quality)
    if not b or not b:GetName() then return end
    local name=b:GetName();local icon=_G[name.."IconTexture"];if not icon then return end
    local w,h=b:GetWidth(),b:GetHeight()
    ui:Panel(b,.18);ui:Place(icon,w-4,h-4,"TOPLEFT",b,"TOPLEFT",2,-2);ui:Coords(icon,.07,.93,.07,.93)
    ui:Alpha(b:GetNormalTexture(),0)
    for _,entry in ipairs({{"GetHighlightTexture","action-hover.tga"},{"GetPushedTexture","action-press.tga"}}) do
        local t=b[entry[1]] and b[entry[1]](b)
        if t then ui:Texture(t,QUI.media..entry[2]);ui:Coords(t,0,1,0,1);ui:Place(t,w,h,"TOPLEFT",b,"TOPLEFT",0,0) end
    end
    for _,suffix in ipairs({"Count","Stock"}) do
        local t=_G[name..suffix]
        if t then ui:Font(t,math.min(11,QUI.db.commerce.fontSize),true) end
    end
    local rec=C.items[b]
    if not rec then
        rec={ui=ui,rim=b:CreateTexture(nil,"OVERLAY")};C.items[b]=rec;ui.owned[rec.rim]=true
        rec.rim:SetTexture(QUI.media.."action-checked.tga");rec.rim:SetAllPoints(b)
    end
    local color=QUI.db.commerce.quality and quality and quality>1 and ITEM_QUALITY_COLORS[quality]
    if color then rec.rim:SetVertexColor(color.r,color.g,color.b,.65);rec.rim:Show() else rec.rim:Hide() end
end
local function reset(ui)
    ui:Reset();for _,r in pairs(C.items) do if r.ui==ui then r.rim:Hide() end end
end
local function close(ui,b,parent)
    place(ui,b,20,20,"TOPRIGHT",parent,"TOPRIGHT",-8,-7);ui:Button(b,"ui-close.tga")
end
local function register(key,f,ui,kind,label)
    if QUI.Movers.entries[key] then return end
    QUI.Movers.Register(key,f,config(kind),{label=label,position=true,restore=true,
        active=function() return config(kind)().enabled and f:IsShown() and (kind~="loot" or GetCVar("lootUnderMouse")~="1") end})
end
local function merchantRow(row)
    if not row then return end
    local name=row:GetName();local b=_G[name.."ItemButton"]
    merchant:Alpha(_G[name.."SlotTexture"],0);merchant:Alpha(_G[name.."NameFrame"],0)
    local surface=merchant:Panel(row,.20)
    if not b or not b:IsShown() or not _G[name.."Name"] or (_G[name.."Name"]:GetText() or "")=="" then surface:Hide() end
    place(merchant,b,34,34,"TOPLEFT",row,"TOPLEFT",2,-3)
    local quality=b and b.link and select(3,GetItemInfo(b.link));item(merchant,b,quality)
    local text=_G[name.."Name"]
    place(merchant,text,148,26,"TOPLEFT",row,"TOPLEFT",42,-2);merchant:Font(text,math.min(12,QUI.db.commerce.fontSize))
    local icon=b and _G[b:GetName().."IconTexture"]
    if text and icon then
        local th=QUI.Style.Theme()
        local r,g,blue=icon:GetVertexColor()
        if r>(g or 0)*1.5 and r>(blue or 0)*1.5 then merchant:Color(text,.94,.45,.41,1)
        elseif math.max(r,g,blue)<.6 then merchant:Color(text,th.disabled[1],th.disabled[2],th.disabled[3],1)
        else merchant:Color(text,th.text[1],th.text[2],th.text[3],1) end
    end
    -- Native money/token children retain their icons, amounts and relative
    -- token layout. Only the price line's origin changes with the new row.
    local money=_G[name.."MoneyFrame"];local alt=_G[name.."AltCurrencyFrame"]
    place(merchant,money,nil,nil,"BOTTOMLEFT",row,"BOTTOMLEFT",42,5)
    if alt and alt:IsShown() then
        if money and money:IsShown() then place(merchant,alt,nil,nil,"LEFT",money,"RIGHT",-14,0)
        else place(merchant,alt,nil,nil,"BOTTOMLEFT",row,"BOTTOMLEFT",42,5) end
    end
end
function C.Merchant()
    local f=_G.MerchantFrame;if not f then return end
    watch(f,C.Merchant)
    if InCombatLockdown() and f:IsProtected() then QUI.AfterCombat("commerce-merchant",C.Merchant);return end
    if not config("merchant")().enabled then reset(merchant);return end
    merchant:Size(f,428,466);merchant:Save(f).i=true;f:SetHitRectInsets(0,0,0,0)
    merchant:Save(f).k=true;f:SetClampedToScreen(true)
    local th=QUI.Style.Theme()
    merchant:StripChrome(f);local p=merchant:Panel(f);finish(p)
    merchant:Dress(f,0);close(merchant,_G.MerchantFrameCloseButton,f)
    place(merchant,_G.MerchantNameText,330,20,"TOP",f,"TOP",0,-11);merchant:Font(_G.MerchantNameText,QUI.db.commerce.fontSize+2);merchant:Color(_G.MerchantNameText,th.text[1],th.text[2],th.text[3],1)
    for i=1,2 do
        local b=_G["MerchantFrameTab"..i];place(merchant,b,106,24,"TOPLEFT",f,"TOPLEFT",16+(i-1)*112,-46);merchant:Button(b)
        merchant:SetButtonActive(b,(f.selectedTab or 1)==i)
    end
    local lootFilter=_G.MerchantFrameLootFilter
    if lootFilter then
        place(merchant,lootFilter,148,22,"TOPRIGHT",f,"TOPRIGHT",-16,-47)
        merchant:DropDown(lootFilter,148,22)
    end
    for i=1,12 do
        local row=_G["MerchantItem"..i]
        place(merchant,row,192,48,"TOPLEFT",f,"TOPLEFT",16+((i-1)%2)*204,-78-math.floor((i-1)/2)*54);merchantRow(row)
    end
    place(merchant,_G.MerchantBuyBackItem,192,48,"TOPLEFT",f,"TOPLEFT",220,-366);merchantRow(_G.MerchantBuyBackItem)
    place(merchant,_G.MerchantRepairText,180,16,"TOPLEFT",f,"TOPLEFT",16,-360)
    for i,name in ipairs({"MerchantRepairItemButton","MerchantRepairAllButton","MerchantGuildBankRepairButton"}) do
        local b=_G[name];place(merchant,b,26,26,"TOPLEFT",f,"TOPLEFT",16+(i-1)*34,-382)
        -- Repair glyphs carry meaning; remove only button state chrome.
        if b then
            local normal=b:GetNormalTexture();merchant:Alpha(normal,0)
            local bp=merchant:Panel(b,.22);if bp then bp.quiIsButton=true;QUI.Style.PaintPanel(bp) end
            local highlight=b:GetHighlightTexture();merchant:Highlight(highlight)
        end
    end
    local hasExtra=_G.MerchantExtraCurrencyBg and _G.MerchantExtraCurrencyBg:IsShown()
    if not hasExtra then place(merchant,_G.MerchantMoneyFrame,nil,nil,"BOTTOMLEFT",f,"BOTTOMLEFT",16,14) end
    place(merchant,_G.MerchantPageText,74,18,"TOP",f,"TOP",0,-424)
    for i,name in ipairs({"MerchantPrevPageButton","MerchantNextPageButton"}) do
        local b=_G[name];place(merchant,b,22,22,"TOPLEFT",f,"TOPLEFT",i==1 and 152 or 254,-422);merchant:Button(b,"ui-chevron.tga",i==1 and -math.pi/2 or math.pi/2)
        if b then for _,r in ipairs({b:GetRegions()}) do if r:GetObjectType()=="FontString" then merchant:Alpha(r,0) end end end
    end
    register("merchant",f,merchant,"merchant","Торговец");QUI.Movers.Position("merchant",f)
end
function C.Loot()
    local f=_G.LootFrame;if not f then return end
    watch(f,C.Loot)
    if InCombatLockdown() and f:IsProtected() then QUI.AfterCombat("commerce-loot",C.Loot);return end
    if not config("loot")().enabled then
        reset(loot);if C.lootTitle then C.lootTitle:Hide();C.lootEmpty:Hide() end;return
    end
    local last=0;for i=1,LOOTFRAME_NUMBUTTONS or 4 do local b=_G["LootButton"..i];if b and b:IsShown() then last=i end end
    local paging=(_G.LootFrameUpButton and LootFrameUpButton:IsShown()) or (_G.LootFrameDownButton and LootFrameDownButton:IsShown())
    local h=last>0 and 38+last*41+(paging and 32 or 12) or 84
    local cursor=GetCVar("lootUnderMouse")=="1";local x,y=cursor and 12 or 0,cursor and 42 or 0
    -- Keep the original icon at 24,-80 in cursor mode: Blizzard places that
    -- icon under the pointer. The skin never moves the native cursor anchor.
    loot:Size(f,cursor and 256 or 228,cursor and 256 or h)
    loot:Save(f).i=true;f:SetHitRectInsets(x,cursor and 16 or 0,y,cursor and math.max(0,256-y-h) or 0)
    loot:StripChrome(f)
    for _,r in ipairs({f:GetRegions()}) do if r:GetObjectType()=="FontString" then loot:Alpha(r,0) end end
    local p=loot:Panel(f);p:ClearAllPoints();p:SetPoint("TOPLEFT",f,"TOPLEFT",x,-y);p:SetSize(228,h);QUI.Style.PaintPanel(p);finish(p)
    if not C.lootTitle then
        C.lootTitle=f:CreateFontString(nil,"OVERLAY");C.lootEmpty=f:CreateFontString(nil,"OVERLAY")
        loot.owned[C.lootTitle]=true;loot.owned[C.lootEmpty]=true
        C.lootTitle:SetPoint("TOP",p,"TOP",0,-12);C.lootEmpty:SetPoint("CENTER",p,"CENTER",0,-10)
    end
    local th=QUI.Style.Theme()
    C.lootTitle:SetFont(QUI.Style.Font(),QUI.db.commerce.fontSize+2,"");C.lootTitle:SetText("Добыча");C.lootTitle:SetTextColor(th.text[1],th.text[2],th.text[3],1);C.lootTitle:Show()
    C.lootEmpty:SetFont(QUI.Style.Font(),QUI.db.commerce.fontSize,"");C.lootEmpty:SetText("Нет добычи");C.lootEmpty:SetTextColor(th.muted[1],th.muted[2],th.muted[3],1)
    if last==0 then C.lootEmpty:Show() else C.lootEmpty:Hide() end
    close(loot,_G.LootFrameCloseButton or _G.LootCloseButton,p);loot:Alpha(_G.LootFramePrev,0);loot:Alpha(_G.LootFrameNext,0)
    for i=1,LOOTFRAME_NUMBUTTONS or 4 do
        local b=_G["LootButton"..i]
        if b then
            place(loot,b,37,37,"TOPLEFT",f,"TOPLEFT",x+12,-y-38-(i-1)*41);item(loot,b,b.quality)
            local row=loot.panels[b];if row then row:ClearAllPoints();row:SetPoint("TOPLEFT",b,"TOPLEFT",-2,1);row:SetSize(208,39);QUI.Style.PaintPanel(row) end
            loot:Save(b).i=true;b:SetHitRectInsets(2,-171,0,0)
            loot:Alpha(_G[b:GetName().."NameFrame"],0)
            local text=_G[b:GetName().."Text"];place(loot,text,151,36,"LEFT",b,"RIGHT",8,0);loot:Font(text)
        end
    end
    for i,name in ipairs({"LootFrameUpButton","LootFrameDownButton"}) do
        local b=_G[name];place(loot,b,20,20,"BOTTOM",p,"BOTTOM",i==1 and -15 or 15,6);loot:Button(b,"ui-chevron.tga",i==1 and -math.pi/2 or math.pi/2)
    end
    register("loot",f,loot,"loot","Добыча");if not cursor then QUI.Movers.Position("loot",f) end
end
function C.Auction()
    local f=_G.AuctionFrame;if not f then return end
    watch(f,C.Auction)
    if InCombatLockdown() and f:IsProtected() then QUI.AfterCombat("commerce-auction",C.Auction);return end
    if not config("auction")().enabled then reset(auction);return end
    auction:StripChrome(f)
    local p=auction:Panel(f)
    QUI.Style.FinishPanel(p,{enabled=QUI.db.commerce.embellish,intensity=.55,headerHeight=40,glint=true,glintY=40})
    auction:Dress(f,0)
    if _G.AuctionFrameCloseButton and _G.AuctionFrameCloseButton:GetFrameLevel() < f:GetFrameLevel() + 8 then
        _G.AuctionFrameCloseButton:SetFrameLevel(f:GetFrameLevel() + 8)
    end
    close(auction,_G.AuctionFrameCloseButton,f)
    local activeTab=f.selectedTab or (PanelTemplates_GetSelectedTab and PanelTemplates_GetSelectedTab(f)) or 1
    local tabX=12
    for i=1,8 do
        local tab=_G["AuctionFrameTab"..i]
        if tab and tab:IsShown() then
            local fs=tab.GetFontString and tab:GetFontString()
            local w=math.max(76,(fs and fs:GetStringWidth() or 60)+22)
            place(auction,tab,w,24,"TOPLEFT",f,"BOTTOMLEFT",tabX,-2)
            auction:Button(tab);auction:SetButtonActive(tab,i==activeTab)
            tabX=tabX+w+4
        end
    end
    for _,name in ipairs({"BrowseName","BrowseMinLevel","BrowseMaxLevel","BrowseBidPriceGold","BrowseBidPriceSilver","BrowseBidPriceCopper",
        "StartPriceGold","StartPriceSilver","StartPriceCopper","BuyoutPriceGold","BuyoutPriceSilver","BuyoutPriceCopper"}) do
        local eb=_G[name]
        if eb then auction:Decor(eb);auction:Backdrop(eb);auction:FlatPanel(eb,.24);auction:Font(eb,QUI.db.commerce.fontSize) end
    end
    if _G.BrowseDropDown then auction:DropDown(_G.BrowseDropDown) end
    for _,name in ipairs({"BrowseSearchButton","BrowseResetButton","BrowseBidButton","BrowseBuyoutButton","BrowseCloseButton",
        "BidBidButton","BidBuyoutButton","BidCloseButton","AuctionsCreateAuctionButton","AuctionsCancelAuctionButton","AuctionsCloseButton"}) do
        local b=_G[name];if b then auction:Button(b) end
    end
    for _,name in ipairs({"BrowseScrollFrame","BidScrollFrame","AuctionsScrollFrame","BrowseFilterScrollFrame"}) do
        local sf=_G[name];if sf then auction:Scrollbar(sf) end
    end
    -- Auctionator 3.1.5 panel integration
    local atr=_G.Atr_Main_Panel
    if atr then
        watch(atr,C.Auction)
        auction:Decor(atr);auction:Backdrop(atr);auction:Dress(atr,0)
        for _,name in ipairs({"Atr_Search_Button","Atr_Adv_Search_Button","Atr_FullScanButton","Atr_CreateAuctionButton",
            "Atr_Buy1_Button","Atr_Back_Button","Atr_Close_Button","Atr_CancelSelectionButton","Atr_CheckActiveButton"}) do
            local b=_G[name];if b then auction:Button(b) end
        end
        for _,name in ipairs({"Atr_Search_Box","Atr_StackPriceGold","Atr_StackPriceSilver","Atr_StackPriceCopper",
            "Atr_ItemPriceGold","Atr_ItemPriceSilver","Atr_ItemPriceCopper","Atr_Batch_NumAuctions","Atr_Batch_Stacksize"}) do
            local eb=_G[name]
            if eb then auction:Decor(eb);auction:Backdrop(eb);auction:FlatPanel(eb,.25);auction:Font(eb,QUI.db.commerce.fontSize) end
        end
        if _G.AuctionatorScrollFrame then auction:Scrollbar(_G.AuctionatorScrollFrame) end
    end
    register("auction",f,auction,"auction","Аукцион");QUI.Movers.Position("auction",f)
end
function C.Hook()
    for _,name in ipairs({"MerchantFrame_Update","MerchantFrame_UpdateMerchantInfo","MerchantFrame_UpdateBuybackInfo","MerchantFrame_UpdateAltCurrency","MerchantFrame_UpdateRepairButtons","MerchantFrame_UpdateCanRepairAll"}) do
        if type(_G[name])=="function" and not C.hooks[name] then C.hooks[name]=true;hooksecurefunc(name,function() QUI.Call(C.Merchant) end) end
    end
    for _,name in ipairs({"LootFrame_Update","LootFrame_UpdateButton","LootFrame_Show","LootFrame_OnEvent"}) do
        if type(_G[name])=="function" and not C.hooks[name] then C.hooks[name]=true;hooksecurefunc(name,function() QUI.Call(C.Loot) end) end
    end
    for _,name in ipairs({"AuctionFrameTab_OnClick","Atr_AuctionFrameTab_OnClick","Atr_OnAuctionHouseShow"}) do
        if type(_G[name])=="function" and not C.hooks[name] then C.hooks[name]=true;hooksecurefunc(name,function() C.Request() end) end
    end
end
function C.Refresh() C.Hook();C.Merchant();C.Loot();C.Auction() end
function C.Request() if C.runner then C.runner:SetScript("OnUpdate",function(self) self:SetScript("OnUpdate",nil);QUI.Call(C.Refresh) end) end end
function C.Build()
    C.runner=CreateFrame("Frame");C.Hook()
    QUI.On("ADDON_LOADED",function(_,name) if name=="Blizzard_AuctionUI" or name=="Auctionator" then C.Request() end end)
end
QUI.RegisterModule("Commerce",C)
