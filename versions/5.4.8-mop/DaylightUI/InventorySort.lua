local _,DUI=...
local Sort={running=false,bankOpen=false}
DUI.InventorySort=Sort
local function cursorBusy()
    return GetCursorInfo()~=nil or (SpellIsTargeting and SpellIsTargeting()) or (SpellCanTargetItem and SpellCanTargetItem())
end
function Sort.AtBank()
    return Sort.bankOpen or (BankFrame and BankFrame:IsShown()) or false
end
local function item(bag,slot)
    local texture,count,locked,quality,_,_,link=GetContainerItemInfo(bag,slot)
    link=link or GetContainerItemLink(bag,slot)
    local row={bag=bag,slot=slot,locked=locked,count=count or 0,link=link}
    if link and not texture then return nil,"cache" end
    if texture then
        if not link then return nil,"cache" end
        if link:find("|Hbattlepet:",1,true) then
            local _,_,petQ=link:match("|Hbattlepet:(%d+):(%d+):(%d+)")
            local petName=link:match("%[(.-)%]") or "BattlePet"
            row.name=petName;row.class="BattlePet";row.subclass="";row.quality=tonumber(petQ) or quality or 1;row.stack=1
            return row
        end
        local name,_,q,_,_,class,subclass,stack=GetItemInfo(link)
        if not name or not stack then return nil,"cache" end
        row.name=name;row.class=class or "";row.subclass=subclass or "";row.quality=quality or q or 0;row.stack=stack
    end
    return row
end
local function same(a,b) return (a.link or "")== (b.link or "") and a.count==b.count end
local function ordered(a,b)
    if a.class~=b.class then return a.class<b.class end
    if a.subclass~=b.subclass then return a.subclass<b.subclass end
    if a.quality~=b.quality then return a.quality>b.quality end
    if a.name~=b.name then return a.name<b.name end
    if a.link~=b.link then return a.link<b.link end
    if a.count~=b.count then return a.count>b.count end
    if a.bag~=b.bag then return a.bag<b.bag end
    return a.slot<b.slot
end
function Sort.Snapshot(mode)
    local groups,signature={},{}
    local bags=mode=="bank" and {-1,5,6,7,8,9,10,11} or {0,1,2,3,4}
    for _,bag in ipairs(bags) do
        local size=GetContainerNumSlots(bag) or 0
        if size>0 then
            local _,family=GetContainerNumFreeSlots(bag);family=family or 0
            signature[#signature+1]=bag..":"..size..":"..family
            local group=groups[family] or {};groups[family]=group
            for slot=1,size do
                local row,err=item(bag,slot);if not row then return nil,err end
                group[#group+1]=row
            end
        end
    end
    return groups,table.concat(signature,";")
end
function Sort.Plan(groups)
    local keys={};for family in pairs(groups) do keys[#keys+1]=family end;table.sort(keys)
    -- Let the server finish an earlier move before picking another item up.
    for _,group in pairs(groups) do for _,row in ipairs(group) do if row.locked then return nil,"locked" end end end
    for _,family in ipairs(keys) do
        local group=groups[family]
        for i,dest in ipairs(group) do
            if dest.link and dest.count<dest.stack then
                for j=i+1,#group do
                    local src=group[j]
                    if src.link==dest.link then return {src=src,dest=dest,amount=math.min(src.count,dest.stack-dest.count)} end
                end
            end
        end
        local desired={};for _,row in ipairs(group) do if row.link then desired[#desired+1]=row end end
        table.sort(desired,ordered)
        for i,want in ipairs(desired) do
            if not same(group[i],want) then
                for j=i+1,#group do if same(group[j],want) then return {src=group[j],dest=group[i]} end end
            end
        end
    end
end
function Sort.Stop(message)
    Sort.running=false;Sort.pending=nil
    if Sort.runner then Sort.runner:Hide() end
    if DUI.Inventory then DUI.Inventory.UpdateSortButtons() end
    if message then DUI.Print(message) end
end
local function expected(move)
    if move.amount then
        return {link=move.src.count>move.amount and move.src.link or nil,count=move.src.count-move.amount},
            {link=move.dest.link,count=move.dest.count+move.amount}
    end
    return {link=move.dest.link,count=move.dest.count},{link=move.src.link,count=move.src.count}
end
function Sort.Tick()
    if not Sort.running then return end
    if InCombatLockdown() then Sort.Stop("Сортировка остановлена: начался бой.");return end
    if Sort.mode=="bank" and not Sort.AtBank() then Sort.Stop("Сортировка банка остановлена.");return end
    if cursorBusy() then Sort.Stop("Сортировка остановлена: курсор занят.");return end
    local now=GetTime()
    if now>Sort.deadline then Sort.Stop("Сортировка остановлена: ожидание ответа сервера.");return end
    if Sort.pending then
        local pending=Sort.pending
        local src=item(pending.move.src.bag,pending.move.src.slot)
        local dest=item(pending.move.dest.bag,pending.move.dest.slot)
        if not src or not dest or src.locked or dest.locked or not same(src,pending.src) or not same(dest,pending.dest) then
            if now-pending.time>8 then Sort.Stop("Содержимое сумок изменилось или сервер не подтвердил перенос. Повтори сортировку.") end
            return
        end
        Sort.pending=nil;Sort.progress=now
    end
    local groups,signature=Sort.Snapshot(Sort.mode)
    if not groups then if now-Sort.progress>8 then Sort.Stop("Подожди загрузки предметов и повтори сортировку.") end;return end
    if signature~=Sort.signature then Sort.Stop("Состав сумок изменился. Повтори сортировку.");return end
    local move,wait=Sort.Plan(groups)
    if wait then if now-Sort.progress>8 then Sort.Stop("Некоторые предметы заняты. Повтори сортировку позже.") end;return end
    if not move then Sort.Stop("Сортировка завершена.");return end
    if move.amount and move.amount<move.src.count then SplitContainerItem(move.src.bag,move.src.slot,move.amount)
    else PickupContainerItem(move.src.bag,move.src.slot) end
    if GetCursorInfo()~="item" then Sort.Stop("Не удалось взять предмет для сортировки.");return end
    PickupContainerItem(move.dest.bag,move.dest.slot)
    if GetCursorInfo() then
        -- Cancel only our own pickup; never touch a cursor that was occupied
        -- before this atomic move. ClearCursor returns the item to its origin.
        ClearCursor();Sort.Stop("Перенос не выполнен. Сортировка остановлена.");return
    end
    local src,dest=expected(move)
    Sort.pending={move=move,src=src,dest=dest,time=now}
end
function Sort.Start(mode)
    if Sort.running then Sort.Stop("Сортировка остановлена.");return false end
    if InCombatLockdown() then DUI.Print("Сортировка доступна вне боя.");return false end
    if cursorBusy() then DUI.Print("Освободи курсор перед сортировкой.");return false end
    if mode=="bank" and not Sort.AtBank() then DUI.Print("Для сортировки банка подойди к банкиру.");return false end
    mode=mode=="bank" and "bank" or "inventory"
    local groups,signature=Sort.Snapshot(mode)
    if not groups then DUI.Print("Подожди загрузки предметов и повтори сортировку.");return false end
    Sort.running=true;Sort.mode=mode;Sort.signature=signature;Sort.progress=GetTime();Sort.deadline=GetTime()+120
    Sort.runner:Show();if DUI.Inventory then DUI.Inventory.UpdateSortButtons() end
    return true
end
function Sort.Build()
    Sort.runner=CreateFrame("Frame");Sort.runner:Hide()
    local elapsed=0
    Sort.runner:SetScript("OnUpdate",function(_,dt)
        elapsed=elapsed+dt;if elapsed<.12 then return end;elapsed=0
        if not DUI.Call(Sort.Tick) then Sort.Stop("Сортировка остановлена из-за ошибки.") end
    end)
end
DUI.On("BANKFRAME_OPENED",function() Sort.bankOpen=true end)
DUI.On("BANKFRAME_CLOSED",function() Sort.bankOpen=false;if Sort.running and Sort.mode=="bank" then Sort.Stop() end end)
DUI.On("PLAYER_REGEN_DISABLED",function() if Sort.running then Sort.Stop("Сортировка остановлена: начался бой.") end end)
DUI.On("PLAYER_LEAVING_WORLD",function() Sort.Stop() end)
DUI.RegisterModule("InventorySort",Sort)
