local _,QUI=...
local Kit={}
QUI.NativeSkin=Kit
local function parentOf(o) return o:GetParent() end
local function equal(a,b)
    if not a or not b or #a~=#b then return false end
    for i=1,#a do if a[i]~=b[i] then return false end end
    return true
end
function Kit.New(config,request)
    local S={saved={},panels={},controls={},tracks={},owned={},shared={}}
    local function moved(o,r,parent,known)
        if not known then parent=o:GetParent() end
        if r.parent==parent then return end
        r.parent=parent;r.points={};for i=1,o:GetNumPoints() do r.points[i]={o:GetPoint(i)} end
        if r.appliedSize then
            if o:GetWidth()~=r.appliedSize[1] then r.width=o:GetWidth() end
            if o:GetHeight()~=r.appliedSize[2] then r.height=o:GetHeight() end
        end
    end
    function S:Save(o)
        local r=self.saved[o]
        if not r or not r.active then
            r={active=true,parent=o:GetParent(),alpha=o:GetAlpha(),width=o:GetWidth(),height=o:GetHeight(),points={}};self.saved[o]=r
            for i=1,o:GetNumPoints() do r.points[i]={o:GetPoint(i)} end
            if o.GetFont then r.font={o:GetFont()};r.color={o:GetTextColor()} end
            if o.GetTexture then r.texture=o:GetTexture();r.coords={o:GetTexCoord()};r.vertex={o:GetVertexColor()} end
            if o.GetBackdrop then r.backdrop=o:GetBackdrop();r.bg={o:GetBackdropColor()};r.edge={o:GetBackdropBorderColor()} end
            if o.GetHitRectInsets then r.hit={o:GetHitRectInsets()} end
            if o.IsClampedToScreen then r.clamped=o:IsClampedToScreen() end
        else moved(o,r) end
        return r
    end
    function S:Alpha(o,n) if type(o)=="table" then self:Save(o).a=true;o:SetAlpha(n) end end
    function S:Font(o,n,number)
        if not o then return end
        local r=self:Save(o);local current={o:GetFont()}
        if r.f and self.shared[o] and not equal(current,r.appliedFont) then r.font=current end
        local flags=current[3] or ""
        if flags~="OUTLINE" and flags~="THICKOUTLINE" then flags="" end
        r.f=true;o:SetFont(QUI.Style.Font(number and "number" or nil),n or config().fontSize,flags);r.appliedFont={o:GetFont()}
    end
    function S:NativeColor(o)
        local r=self.saved[o];local current={o:GetTextColor()}
        if r and r.active and r.c and equal(current,r.appliedColor) then return unpack(r.color) end
        return unpack(current)
    end
    function S:Color(o,...)
        if not o then return end
        local r=self:Save(o);local current={o:GetTextColor()}
        if r.c and self.shared[o] and not equal(current,r.appliedColor) then r.color=current end
        r.c=true;o:SetTextColor(...);r.appliedColor={o:GetTextColor()}
    end
    function S:ReadableInline(o,rgb)
        if not o then return end
        local r=self:Save(o);local current=o:GetText() or ""
        local source=r.appliedText==current and r.originalText or current
        local hex=string.format("ff%02x%02x%02x",math.floor(rgb[1]*255+.5),math.floor(rgb[2]*255+.5),math.floor(rgb[3]*255+.5))
        local display=source:gsub("|c(%x%x%x%x%x%x%x%x)",function(code)
            local red=tonumber(code:sub(3,4),16);local green=tonumber(code:sub(5,6),16);local blue=tonumber(code:sub(7,8),16)
            return "|c"..(math.max(red,green,blue)<110 and hex or code)
        end)
        if display~=source then
            r.originalText=source;r.appliedText=display;r.d=true;o:SetText(display)
        elseif r.d then r.originalText=source;r.appliedText=current end
    end
    function S:Texture(o,file) if o then self:Save(o).t=true;o:SetTexture(file) end end
    function S:Coords(o,...) if o then self:Save(o).u=true;o:SetTexCoord(...) end end
    function S:Vertex(o,...) if o then self:Save(o).v=true;o:SetVertexColor(...) end end
    function S:Size(o,w,h) if o then local r=self:Save(o);r.z=true;o:SetSize(w,h);r.appliedSize={w,h} end end
    function S:Layer(o,strata,level)
        local r=self:Save(o)
        if not r.l then r.strata=o:GetFrameStrata();r.level=o:GetFrameLevel() end
        r.l=true;o:SetFrameStrata(strata);o:SetFrameLevel(level)
        if self.panels[o] then QUI.Style.PaintPanel(self.panels[o]) end
    end
    function S:Width(o,w) if o then local r=self:Save(o);r.w=true;o:SetWidth(w);r.appliedWidth=w end end
    function S:Place(o,w,h,...)
        if not o then return end
        self:Save(o).p=true;o:ClearAllPoints();o:SetPoint(...);if w then self:Size(o,w,h) end
    end
    function S:Backdrop(o) if type(o)=="table" and o.GetBackdrop then self:Save(o).b=true;o:SetBackdrop(nil) end end
    function S:Decor(frame,except)
        if type(frame)=="table" and frame.GetRegions then for _,o in ipairs({frame:GetRegions()}) do if o:GetObjectType()=="Texture" and not self.owned[o] and o~=except then self:Alpha(o,0) end end end
    end
    function S:StripChrome(frame)
        if type(frame)~="table" then return end
        self:Decor(frame);self:Backdrop(frame)
        local name=frame:GetName()
        for _,key in ipairs({"Bg","TopTileStreaks","TitleBg","Portrait","portrait","PortraitFrame","portraitFrame",
            "TopLeftCorner","topLeftCorner","TopRightCorner","BottomLeftCorner","BottomRightCorner",
            "BotLeftCorner","BotRightCorner","TopBorder","topBorderBar","BottomBorder","LeftBorder","leftBorderBar",
            "RightBorder","BtnCornerLeft","BtnCornerRight","ButtonBottomBorder","InsetBg","bg"}) do
            local o=frame[key] or (name and _G[name..key])
            if type(o)=="table" and not self.owned[o] then self:Alpha(o,0) end
        end
        for _,key in ipairs({"Inset","LeftInset","RightInset","InsetRight","BottomInset","MoneyInset","MoneyBg",
            "MoneyFrameInset","MoneyFrameBorder","ExtraCurrencyInset","ExtraCurrencyBg","RoleInset","SideInset"}) do
            local child=frame[key] or (name and _G[name..key])
            if type(child)=="table" and not self.owned[child] and child.GetRegions then
                self:Decor(child);self:Backdrop(child)
            end
        end
        for _,child in ipairs({frame:GetChildren()}) do
            if not self.owned[child] and not child.quiLightPanel then
                local cname=child:GetName()
                if cname and (cname:find("Inset$") or cname:find("InsetRight$") or cname:find("MoneyBg$") or cname:find("CurrencyBg$")) then
                    self:Decor(child);self:Backdrop(child)
                end
            end
        end
    end
    function S:Panel(frame,factor)
        if not frame then return end
        local p=self.panels[frame]
        if not p then
            p=QUI.Style.LightPanel(frame,function() local c=config();return {border=c.border,opacity=c.opacity*(factor or 1)} end)
            self.panels[frame]=p;self.owned[p]=true
        end
        p:Show();QUI.Style.PaintPanel(p);return p
    end
    function S:FlatPanel(frame,factor)
        if not frame then return end
        local bg=self.tracks[frame]
        if not bg then
            bg=frame:CreateTexture(nil,"BACKGROUND");bg:SetAllPoints(frame);bg:SetTexture(QUI.Style.white)
            self.owned[bg]=true;self.tracks[frame]=bg
        end
        local c=config();local col=QUI.Style.SurfaceColor(c.opacity*(factor or 1),"flat")
        bg:SetVertexColor(col[1],col[2],col[3],col[4]);bg:Show();return bg
    end
    function S:Highlight(t)
        if t then self:Texture(t,QUI.Style.white);self:Coords(t,0,1,0,1);local c=QUI.db.general.accent;self:Vertex(t,c[1],c[2],c[3],.15) end
    end
    function S:ButtonState(b)
        if not config().enabled then return end
        local r=self.controls[b];if not r then return end
        local value=not b.IsEnabled or b:IsEnabled();local on=value and value~=0
        if r.icon then r.icon:SetAlpha(on and 1 or .35) end
        local t=b.GetFontString and b:GetFontString()
        if t then
            local th=QUI.Style.Theme()
            local col
            if r.isTab then
                col=r.activeTab and th.text or (on and th.muted or th.disabled)
            else
                col=r.activeColor or (on and th.text or th.disabled)
            end
            self:Font(t);self:Color(t,col[1],col[2],col[3],1)
            local measured=t:GetStringWidth();local limit=math.max(8,b:GetWidth()-12)
            if measured>limit then self:Font(t,math.max(9,config().fontSize*limit/measured)) end
        end
        if r.activeBar then
            if r.activeTab then
                local c=QUI.db.general.accent
                r.activeBar:SetVertexColor(c[1],c[2],c[3],0.95)
                r.activeBar:Show()
            else
                r.activeBar:Hide()
            end
        end
    end
    function S:SetButtonActive(b,active)
        local r=self.controls[b];if not r then return end
        r.isTab=true
        r.activeTab=active and true or false
        local bp=self.panels[b]
        if bp then
            bp.quiIsTab=true
            bp.quiTabActive=r.activeTab
            QUI.Style.PaintPanel(bp)
        end
        if not r.activeBar then
            local bar=b:CreateTexture(nil,"OVERLAY")
            bar:SetTexture(QUI.Style.white)
            bar:SetPoint("BOTTOMLEFT",b,"BOTTOMLEFT",6,0)
            bar:SetPoint("BOTTOMRIGHT",b,"BOTTOMRIGHT",-6,0)
            bar:SetHeight(2)
            self.owned[bar]=true
            r.activeBar=bar
        end
        self:ButtonState(b)
    end
    function S:Button(b,file,rotation)
        if not b then return end
        local r=self.controls[b]
        if not r then
            r={};self.controls[b]=r
            r.hover=b:CreateTexture(nil,"BACKGROUND");self.owned[r.hover]=true;r.hover:SetTexture(QUI.Style.white);r.hover:SetAllPoints(b);r.hover:Hide()
            b:HookScript("OnEnter",function()
                if config().enabled then
                    self:ButtonState(b)
                    local bp=self.panels[b]
                    if bp then bp.quiHoverBorder=true;QUI.Style.PaintPanel(bp) end
                    if not bp or (not bp.quiGhost and not bp.quiIsTab) then
                        local c=QUI.db.general.accent
                        r.hover:SetVertexColor(c[1],c[2],c[3],.08);r.hover:Show()
                    end
                    if r.icon then r.icon:SetVertexColor(1,1,1,1) end
                end
            end)
            b:HookScript("OnLeave",function()
                r.hover:Hide();self:ButtonState(b)
                local bp=self.panels[b]
                if bp and bp.quiHoverBorder then bp.quiHoverBorder=false;QUI.Style.PaintPanel(bp) end
                if r.icon then
                    local th=QUI.Style.Theme()
                    r.icon:SetVertexColor(th.icon[1],th.icon[2],th.icon[3],0.85)
                end
            end)
            if b.Enable then hooksecurefunc(b,"Enable",function() self:ButtonState(b) end);hooksecurefunc(b,"Disable",function() self:ButtonState(b) end) end
        end
        self:Decor(b);self:Backdrop(b)
        local p=self:Panel(b,.22)
        if p then
            p.quiIsButton=true
            p.quiGhost=(file~=nil)
            p.quiIsClose=(file=="ui-close.tga")
            QUI.Style.PaintPanel(p)
        end
        if file then
            if not r.icon then r.icon=b:CreateTexture(nil,"OVERLAY");self.owned[r.icon]=true;r.icon:SetPoint("CENTER",b,"CENTER") end
            local th=QUI.Style.Theme()
            r.icon:SetTexture(QUI.media..file);r.icon:SetSize(11,11);r.icon:SetRotation(rotation or 0);r.icon:SetVertexColor(th.icon[1],th.icon[2],th.icon[3],0.85);r.icon:Show()
        else self:Place(b.GetFontString and b:GetFontString(),math.max(8,b:GetWidth()-12),18,"CENTER",b,"CENTER",0,0) end
        self:ButtonState(b)
    end
    function S:Scrollbar(scroll,insetX)
        if not scroll or not scroll:GetName() then return end
        local name=scroll:GetName().."ScrollBar";local bar=_G[name];if not bar then return end
        local thumb=bar:GetThumbTexture();self:Decor(scroll);self:Decor(bar,thumb)
        local ox=insetX or 4
        self:Place(bar,8,math.max(24,scroll:GetHeight()-8),"TOPLEFT",scroll,"TOPRIGHT",ox,-4);bar:SetPoint("BOTTOMLEFT",scroll,"BOTTOMRIGHT",ox,4)
        if thumb then
            local c=QUI.db.general.accent
            local th=QUI.Style.Theme()
            self:Texture(thumb,QUI.Style.white);self:Coords(thumb,0,1,0,1)
            self:Vertex(thumb,th.muted[1]*0.65+c[1]*0.35,th.muted[2]*0.65+c[2]*0.35,th.muted[3]*0.65+c[3]*0.35,.72);self:Size(thumb,4,28)
        end
        if not self.tracks[bar] then local t=bar:CreateTexture(nil,"BACKGROUND");self.owned[t]=true;t:SetTexture(QUI.Style.white);t:SetPoint("TOP",bar,"TOP");t:SetPoint("BOTTOM",bar,"BOTTOM");t:SetWidth(1);self.tracks[bar]=t end
        local th=QUI.Style.Theme()
        local minV,maxV=0,0
        if bar.GetMinMaxValues then minV,maxV=bar:GetMinMaxValues() end
        local scrollable=(maxV or 0)>(minV or 0)+0.5 and bar:IsShown()
        if scrollable then
            self.tracks[bar]:SetVertexColor(th.muted[1],th.muted[2],th.muted[3],.12);self.tracks[bar]:Show()
        else
            self.tracks[bar]:Hide()
        end
        for _,suffix in ipairs({"ScrollUpButton","ScrollDownButton"}) do
            local b=_G[name..suffix]
            if b then
                self:Alpha(b,0)
                if b.EnableMouse then b:EnableMouse(false) end
            end
        end
    end
    function S:DropDown(dd,w,h)
        if not dd then return end
        local name=dd:GetName()
        local statusIcon=name and _G[name.."Status"]
        self:Decor(dd,statusIcon)
        self:Backdrop(dd)
        for _,suf in ipairs({"Left","Middle","Right","ButtonDisabledTexture"}) do
            local t=(name and _G[name..suf]) or dd[suf]
            if type(t)=="table" then self:Alpha(t,0) end
        end
        if w then self:Size(dd,w,h or 22) end
        local dp=self:Panel(dd,.12)
        if dp then dp.quiIsInput=true;dp.quiInputUnderline=true;QUI.Style.PaintPanel(dp) end
        if type(statusIcon)=="table" then
            self:Place(statusIcon,14,14,"LEFT",dd,"LEFT",6,0)
            self:Alpha(statusIcon,1)
        end
        local btn=(name and _G[name.."Button"]) or dd.Button
        if type(btn)=="table" then
            self:Place(btn,18,18,"RIGHT",dd,"RIGHT",-2,0)
            self:Button(btn,"ui-chevron.tga",0)
            local r=self:Save(btn);r.i=true
            btn:SetHitRectInsets(-math.max(0,(w or dd:GetWidth())-22),0,-2,-2)
        end
        local txt=(name and _G[name.."Text"]) or dd.Text
        if type(txt)=="table" then
            local th=QUI.Style.Theme()
            self:Font(txt,config().fontSize)
            self:Color(txt,th.text[1],th.text[2],th.text[3],1)
            self:Save(txt).p=true
            txt:ClearAllPoints()
            txt:SetPoint("LEFT",dd,"LEFT",type(statusIcon)=="table" and 24 or 8,0)
            if type(btn)=="table" then txt:SetPoint("RIGHT",btn,"LEFT",-4,0) else txt:SetPoint("RIGHT",dd,"RIGHT",-22,0) end
            txt:SetJustifyH("LEFT")
            if txt.SetWordWrap then txt:SetWordWrap(false) end
        end
    end
    function S:CheckBox(cb,sz)
        if not cb then return end
        local s=sz or 16
        local checked=cb.GetCheckedTexture and cb:GetCheckedTexture()
        self:Decor(cb,checked);self:Backdrop(cb)
        if cb.GetNormalTexture then self:Alpha(cb:GetNormalTexture(),0) end
        if cb.GetPushedTexture then self:Alpha(cb:GetPushedTexture(),0) end
        if cb.GetDisabledTexture then self:Alpha(cb:GetDisabledTexture(),0) end
        self:Size(cb,s,s)
        local cp=self:Panel(cb,.12)
        if cp then cp.quiIsInput=true;cp.quiInputUnderline=false;QUI.Style.PaintPanel(cp) end
        if checked then
            local c=QUI.db.general.accent
            self:Texture(checked,QUI.media.."ui-check.tga");self:Coords(checked,0,1,0,1)
            self:Place(checked,math.max(8,s-4),math.max(8,s-4),"CENTER",cb,"CENTER",0,0)
            self:Vertex(checked,c[1],c[2],c[3],1);self:Alpha(checked,1)
        end
        local hl=cb.GetHighlightTexture and cb:GetHighlightTexture()
        if hl then self:Highlight(hl) end
    end
    function S:Dress(frame,depth)
        if not frame or depth>7 or self.owned[frame] or frame.quiLightPanel then return end
        for _,o in ipairs({frame:GetRegions()}) do if o:GetObjectType()=="FontString" and not self.owned[o] then self:Font(o,nil,(o:GetName() or ""):find("Count$")) end end
        for _,child in ipairs({frame:GetChildren()}) do self:Dress(child,depth+1) end
    end
    function S:Restore(o)
        local r=self.saved[o]
        if r and r.active then
            -- Legacy buttons may release/recreate their regions while Lua
            -- still holds the old wrapper. Never restore a released object.
            local ok,parent=pcall(parentOf,o)
            if not ok then
                if tostring(parent):find("non-framescript object",1,true) then
                    self.saved[o]=nil;self.shared[o]=nil;return false
                end
                error(parent)
            end
            moved(o,r,parent,true)
            r.active=false
            if r.a then o:SetAlpha(r.alpha) end
            if r.f and (not self.shared[o] or equal({o:GetFont()},r.appliedFont)) then o:SetFont(unpack(r.font)) end
            if r.c and (not self.shared[o] or equal({o:GetTextColor()},r.appliedColor)) then o:SetTextColor(unpack(r.color)) end
            if r.d and o:GetText()==r.appliedText then o:SetText(r.originalText) end
            if r.t then o:SetTexture(r.texture) end;if r.v then o:SetVertexColor(unpack(r.vertex)) end;if r.u then o:SetTexCoord(unpack(r.coords)) end
            if r.b then
                o:SetBackdrop(r.backdrop)
                if r.backdrop and r.bg and #r.bg>=3 then o:SetBackdropColor(unpack(r.bg)) end
                if r.backdrop and r.edge and #r.edge>=3 then o:SetBackdropBorderColor(unpack(r.edge)) end
            end
            if r.p then o:ClearAllPoints();for _,p in ipairs(r.points) do o:SetPoint(unpack(p)) end end
            if r.z then o:SetSize(r.width,r.height) elseif r.w and (not self.shared[o] or o:GetWidth()==r.appliedWidth) then o:SetWidth(r.width) end
            if r.l then o:SetFrameStrata(r.strata);o:SetFrameLevel(r.level) end
            if r.i then o:SetHitRectInsets(unpack(r.hit)) end;if r.k then o:SetClampedToScreen(r.clamped) end
        end
        if self.panels[o] then self.panels[o]:Hide() end
        local c=self.controls[o];if c then c.hover:Hide();if c.icon then c.icon:Hide() end;if c.activeBar then c.activeBar:Hide() end end
    end
    function S:Reset()
        for o in pairs(self.saved) do self:Restore(o) end
        for _,p in pairs(self.panels) do p:Hide() end
        for _,r in pairs(self.controls) do r.hover:Hide();if r.icon then r.icon:Hide() end;if r.activeBar then r.activeBar:Hide() end end
        for _,t in pairs(self.tracks) do t:Hide() end
    end
    return S
end
