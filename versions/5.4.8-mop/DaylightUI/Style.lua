local _, DUI = ...
local Style = { shells = {}, panels = {}, buttons = {}, texts = {}, textEntries = {}, animated = {} }
DUI.Style = Style
Style.white = "Interface\\Buttons\\WHITE8X8"
Style.fill = DUI.media .. "bar-plain.tga"
Style.back = DUI.media .. "bar-back.tga"
Style.fontNames = {fira = "Fira Sans", rubik = "Rubik", expressway = "Expressway", game = "Игровой"}
Style.fontOrder = {"fira", "rubik", "expressway", "game"}
Style.themeNames = {slate = "Графитовый", monokai = "Монокай", midnight = "Полночь", dark = "Тёмный"}
Style.themeOrder = {"slate", "monokai", "midnight", "dark"}
Style.accentPresets = {
    {name = "Аметист", color = {0.58, 0.50, 0.77}},
    {name = "Нефрит",  color = {0.16, 0.78, 0.56}},
    {name = "Небо",    color = {0.34, 0.68, 0.94}},
    {name = "Янтарь",  color = {0.92, 0.68, 0.28}},
    {name = "Рубин",   color = {0.88, 0.34, 0.42}},
}
Style.themes = {
    slate = {
        isSlate = true,
        panelBg = {0.165, 0.173, 0.192},
        shellBg = {0.155, 0.163, 0.182},
        buttonBg = {0.215, 0.225, 0.248},
        flatBg = {0.128, 0.135, 0.152},
        deepBg = {0.105, 0.112, 0.128},
        text = {0.93, 0.935, 0.96},
        muted = {0.68, 0.70, 0.76},
        disabled = {0.48, 0.50, 0.56},
        icon = {0.87, 0.88, 0.93},
        shadow = 0.55,
        unitBg = {{0.145, 0.153, 0.172}, {0.195, 0.205, 0.228}},
        unitOuter = {0.092, 0.098, 0.112},
        minOpacity = 0.55,
    },
    monokai = {
        isSlate = true,
        isWarm = true,
        panelBg = {0.176, 0.149, 0.133},
        shellBg = {0.153, 0.129, 0.114},
        buttonBg = {0.235, 0.200, 0.176},
        flatBg = {0.133, 0.112, 0.098},
        deepBg = {0.102, 0.086, 0.075},
        text = {0.973, 0.957, 0.918},
        muted = {0.753, 0.698, 0.635},
        disabled = {0.520, 0.470, 0.425},
        icon = {0.930, 0.895, 0.835},
        shadow = 0.56,
        unitBg = {{0.145, 0.122, 0.108}, {0.205, 0.175, 0.153}},
        unitOuter = {0.090, 0.075, 0.065},
        minOpacity = 0.55,
    },
    midnight = {
        isSlate = true,
        panelBg = {0.092, 0.102, 0.142},
        shellBg = {0.082, 0.092, 0.128},
        buttonBg = {0.135, 0.148, 0.198},
        flatBg = {0.072, 0.080, 0.114},
        deepBg = {0.052, 0.058, 0.086},
        text = {0.93, 0.94, 0.98},
        muted = {0.66, 0.70, 0.80},
        disabled = {0.46, 0.49, 0.58},
        icon = {0.86, 0.88, 0.96},
        shadow = 0.60,
        unitBg = {{0.078, 0.088, 0.125}, {0.122, 0.135, 0.185}},
        unitOuter = {0.048, 0.054, 0.080},
        minOpacity = 0.50,
    },
    dark = {
        isSlate = false,
        panelBg = {0.045, 0.05, 0.065},
        shellBg = {0.055, 0.055, 0.075},
        buttonBg = {0.075, 0.075, 0.10},
        flatBg = {0.045, 0.05, 0.065},
        deepBg = {0.035, 0.04, 0.055},
        text = {0.91, 0.91, 0.94},
        muted = {0.65, 0.69, 0.78},
        disabled = {0.48, 0.47, 0.54},
        icon = {0.84, 0.83, 0.92},
        shadow = 0.6,
        unitBg = {{0.045, 0.045, 0.06}, {0.075, 0.075, 0.095}},
        unitOuter = {0.035, 0.035, 0.045},
        minOpacity = 0,
    },
}

function Style.Theme()
    local key = DUI.db and DUI.db.general and DUI.db.general.theme or "slate"
    return Style.themes[key] or Style.themes.slate
end

function Style.SurfaceColor(opacity, kind)
    local th = Style.Theme()
    local rgb = kind == "flat" and th.flatBg or kind == "button" and th.buttonBg or kind == "shell" and th.shellBg or kind == "deep" and th.deepBg or th.panelBg
    local a = opacity or 0.92
    if th.isSlate then
        if kind == "chat" then
            a = math.min(0.95, math.max(0.25, a + 0.14))
        elseif kind == "flat" then
            a = math.min(0.96, math.max(0.35, a + 0.18))
        else
            a = math.min(0.97, math.max(th.minOpacity, a + 0.08))
        end
    end
    return {rgb[1], rgb[2], rgb[3], a}
end

function Style.Font(role)
    local key = role == "number" and DUI.db.general.numberFont or DUI.db.general.font
    local files = { fira = "FiraSans-Medium.ttf", rubik = "Rubik-Bold.ttf", expressway = "ExpresswayFree.ttf" }
    return key == "game" and STANDARD_TEXT_FONT or DUI.media .. "fonts\\" .. (files[key] or files.fira)
end

function Style.Pixel(frame)
    return 1 / math.max(0.01, frame:GetEffectiveScale())
end

function Style.Snap(value, frame)
    local pixel = Style.Pixel(frame)
    return math.floor(value / pixel + 0.5) * pixel
end

function Style.EdgeColor()
    local c=DUI.db.general.accent
    local th=Style.Theme()
    if th.isWarm then
        return {0.30+c[1]*0.22,0.25+c[2]*0.20,0.21+c[3]*0.18,1}
    end
    if th.isSlate then
        return {0.26+c[1]*0.20,0.27+c[2]*0.20,0.31+c[3]*0.20,1}
    end
    return {0.08+c[1]*0.24,0.08+c[2]*0.24,0.08+c[3]*0.24,1}
end

-- A translucent surface below native content, including level-1 windows.
-- Its outline contains edges only, so opacity is not backed by a solid shape.
function Style.PaintPanel(panel,cfg)
    cfg=cfg or panel.duiPanelConfig()
    DUI.ActionBars.LayoutSurface(panel.art,panel,cfg.border)
    local parent=panel:GetParent()
    if parent:GetFrameLevel()<2 and (not InCombatLockdown() or not parent:IsProtected()) then parent:SetFrameLevel(2) end
    local below=math.max(1,parent:GetFrameLevel()-1)
    panel:SetFrameLevel(below);panel.art.host:SetFrameLevel(math.max(0,below-1))
    DUI.ActionBars.ShowSurface(panel.art,true,false,{showBorders=true,showBackground=false})
    local w,h=panel:GetWidth(),panel:GetHeight();local c=math.min(3,w/2,h/2)
    local parts={{0,0,c,c,0,1,0,1},{w-c,0,c,c,1,0,0,1},{0,h-c,c,c,0,1,1,0},{w-c,h-c,c,c,1,0,1,0},
        {c,0,w-2*c,h},{0,c,c,h-2*c},{w-c,c,c,h-2*c}}
    local th=Style.Theme()
    local bg=th.panelBg
    local alpha=th.isSlate and math.min(0.97,math.max(0.20,cfg.opacity+0.08)) or cfg.opacity
    for i,p in ipairs(parts) do
        local fill=panel.fill[i]
        fill:ClearAllPoints();fill:SetPoint("TOPLEFT",panel,"TOPLEFT",p[1],-p[2]);fill:SetSize(math.max(.01,p[3]),math.max(.01,p[4]))
        fill:SetTexture(i<=4 and DUI.media.."ui-corner-3.tga" or Style.white)
        fill:SetTexCoord(p[5] or 0,p[6] or 1,p[7] or 0,p[8] or 1);fill:SetVertexColor(bg[1],bg[2],bg[3],alpha)
        if p[3]>0 and p[4]>0 then fill:Show() else fill:Hide() end
    end
    panel.duiResolvedBorder=cfg.border
    if panel.duiFinishOptions then Style.PaintFinish(panel,cfg) end
end
function Style.PaintFinish(panel,cfg)
    local options=panel.duiFinishOptions;local fx=panel.duiFinish
    if not fx then
        local host=panel.art and panel.art.host or (panel.duiRoundParts and panel.duiRoundParts[3] and panel.duiRoundParts[3].host)
        if not host then return end
        fx={};panel.duiFinish=fx
        for _,key in ipairs({"grain","header","footer","glintLeft","glintRight","badge","divider","glow","crest"}) do fx[key]=host:CreateTexture(nil,"BORDER");fx[key].duiOwned=true end
        fx.grain:SetTexture(DUI.media.."window-grain.tga");fx.grain:SetHorizTile(true);fx.grain:SetVertTile(true)
        for _,key in ipairs({"header","footer","glintLeft","glintRight","divider"}) do fx[key]:SetTexture(Style.white) end
        fx.glow:SetTexture(DUI.media.."crest-glow.tga")
    end
    cfg=cfg or (panel.duiPanelConfig and panel.duiPanelConfig()) or {opacity=1}
    if not options.enabled then for _,t in pairs(fx) do t:Hide() end;return end
    local w,h=panel:GetWidth(),panel:GetHeight();local strength=math.min(1,cfg.opacity/.76)*(options.intensity or 1)
    local accent=options.color or DUI.db.general.accent
    local function rect(t,x,y,width,height)
        t:ClearAllPoints();t:SetPoint("TOPLEFT",panel,"TOPLEFT",x,-y);t:SetSize(math.max(.01,width),math.max(.01,height));t:Show()
    end
    rect(fx.grain,5,5,w-10,h-10);fx.grain:SetTexCoord(0,math.max(.01,(w-10)/512),0,math.max(.01,(h-10)/64));fx.grain:SetVertexColor(.80,.82,.90,.035*strength)
    rect(fx.header,5,5,w-10,math.min(options.hero and h-10 or (options.headerHeight or 64),h-10))
    fx.header:SetGradientAlpha("VERTICAL",accent[1],accent[2],accent[3],0,accent[1],accent[2],accent[3],.11*strength)
    rect(fx.footer,5,math.max(5,h-46),w-10,math.min(41,h-10));fx.footer:SetGradientAlpha("VERTICAL",1,1,1,.025*strength,1,1,1,0)
    local length=math.min(84,(w-24)/2);local y=options.hero and h-3 or (options.glintY or 39)
    rect(fx.glintLeft,w/2-length,y,length,1);rect(fx.glintRight,w/2,y,length,1)
    fx.glintLeft:SetGradientAlpha("HORIZONTAL",accent[1],accent[2],accent[3],0,accent[1],accent[2],accent[3],.48*strength)
    fx.glintRight:SetGradientAlpha("HORIZONTAL",accent[1],accent[2],accent[3],.48*strength,accent[1],accent[2],accent[3],0)
    if options.glint==false then fx.glintLeft:Hide();fx.glintRight:Hide() end
    if options.badge then rect(fx.badge,16,15,18,18);fx.badge:SetTexture(DUI.media..options.badge);fx.badge:SetVertexColor(accent[1],accent[2],accent[3],.8) else fx.badge:Hide() end
    if options.divider then rect(fx.divider,options.divider,74,1,h-134);fx.divider:SetVertexColor(accent[1],accent[2],accent[3],.14*strength) else fx.divider:Hide() end
    if options.hero then
        local n=math.min(w-16,h-16)
        rect(fx.glow,(w-n)/2,(h-n)/2,n,n);fx.glow:SetVertexColor(accent[1],accent[2],accent[3],.18)
        if options.crest then rect(fx.crest,(w-n*.70)/2,(h-n*.70)/2,n*.70,n*.70);fx.crest:SetTexture(options.crest);fx.crest:SetVertexColor(1,1,1,.065) else fx.crest:Hide() end
    else fx.glow:Hide();fx.crest:Hide() end
end
function Style.FinishPanel(panel,options)
    if not panel then return end
    panel.duiFinishOptions=options
    if panel.duiLightPanel then Style.PaintFinish(panel) else Style.Paint(panel) end
end
function Style.LightPanel(owner,config)
    local panel=CreateFrame("Frame",nil,owner);panel.duiLightPanel=true;panel.duiPanelConfig=config
    panel:EnableMouse(false);panel:SetAllPoints(owner)
    panel.art=DUI.ActionBars.CreateSurface(panel);panel.art.host.duiLightPanel=true;panel.art.host:EnableMouse(false);panel.fill={}
    for i=1,7 do panel.fill[i]=panel.art.host:CreateTexture(nil,"BACKGROUND") end
    panel:HookScript("OnSizeChanged",function(self) if DUI.ready then DUI.Call(Style.PaintPanel,self) end end)
    table.insert(Style.panels,panel)
    return panel
end

function Style.Refresh()
    local general = DUI.db.general
    local th = Style.Theme()
    Style.font = Style.Font()
    for _, entry in ipairs(Style.texts) do
        entry.text:SetFont(Style.Font(entry.role), entry.size or general.fontSize, entry.flags or "")
        if not entry.preserveColor then
            entry.text:SetTextColor(th.text[1], th.text[2], th.text[3])
        end
        entry.text:SetShadowColor(0, 0, 0, th.shadow)
    end
    for _, frame in ipairs(Style.shells) do Style.Paint(frame) end
    for _, panel in ipairs(Style.panels) do if panel:IsShown() then Style.PaintPanel(panel) end end
    for _, btn in ipairs(Style.buttons) do Style.PaintButton(btn) end
    if DUI.Options and DUI.Options.RefreshTheme then DUI.Options.RefreshTheme() end
    if not general.smoothBars then
        for bar in pairs(Style.animated) do bar.displayValue = bar.value; bar:Draw() end
        Style.animated = {}
    end
end

function Style.Soften(r, g, b)
    local cfg = DUI.db.general
    local s, brightness = cfg.softness, cfg.brightness
    return (r * (1 - s) + s * 0.5) * brightness,
        (g * (1 - s) + s * 0.5) * brightness, (b * (1 - s) + s * 0.5) * brightness
end

function Style.Color(unit)
    if UnitIsPlayer(unit) then
        local _, class = UnitClass(unit)
        local c = RAID_CLASS_COLORS[class]
        if c then return Style.Soften(c.r, c.g, c.b) end
    end
    local reaction = UnitReaction(unit, "player") or 5
    if reaction <= 3 then return Style.Soften(1, 0.35, 0.28) end
    if reaction == 4 then return Style.Soften(1, 0.92, 0.4) end
    return Style.Soften(0.55, 0.95, 0.45)
end

function Style.DressText(text, size)
    local th = Style.Theme()
    text:SetFont(Style.font, size or DUI.db.general.fontSize, "")
    text:SetTextColor(th.text[1], th.text[2], th.text[3])
    text:SetShadowColor(0, 0, 0, th.shadow)
    text:SetShadowOffset(1, -1)
    local entry = {text = text, size = size}
    table.insert(Style.texts, entry)
    Style.textEntries[text] = entry
    return text
end

function Style.Text(parent, size, align)
    local text = Style.DressText(parent:CreateFontString(nil, "OVERLAY"), size)
    text:SetJustifyH(align or "LEFT")
    return text
end

function Style.HideRound(frame)
    for _, parts in ipairs(frame.duiRoundParts or {}) do for _, texture in ipairs(parts) do texture:Hide() end end
end

function Style.ShowRound(frame)
    for _,parts in ipairs(frame.duiRoundParts or {}) do
        for _,texture in ipairs(parts) do if texture.duiVisible then texture:Show() else texture:Hide() end end
    end
end

local function roundRect(frame, index, inset, radius, color)
    frame.duiRoundParts=frame.duiRoundParts or {}
    local parts=frame.duiRoundParts[index]
    if not parts then
        parts={}
        -- 3.3.5 must not rely on modern texture sublevels. Give each complete
        -- silhouette a separate frame below the original widget's content.
        local host=CreateFrame("Frame",nil,frame)
        host:EnableMouse(false);host.duiDecoration=index;parts.host=host
        for i=1,7 do
            local t=host:CreateTexture(nil,"BACKGROUND")
            t.duiOwned=true;parts[i]=t
        end
        frame.duiRoundParts[index]=parts
    end
    parts.host:SetFrameLevel(math.max(0,frame:GetFrameLevel()-4+index))
    parts.host:ClearAllPoints();parts.host:SetAllPoints(frame)
    local w,h=frame:GetWidth()-inset*2,frame:GetHeight()-inset*2
    local r=math.min(radius,w/2,h/2)
    if w<=0 or h<=0 then for _,t in ipairs(parts) do t:Hide() end;return end
    local n=math.max(1,math.min(16,math.floor(r/Style.Pixel(frame)+0.5)))
    local positions={{0,0,r,r,0,1,0,1},{w-r,0,r,r,1,0,0,1},
        {0,h-r,r,r,0,1,1,0},{w-r,h-r,r,r,1,0,1,0},
        {r,0,w-2*r,h},{0,r,r,h-2*r},{w-r,r,r,h-2*r}}
    for i,p in ipairs(positions) do
        local t=parts[i]
        t:ClearAllPoints();t:SetPoint("TOPLEFT",frame,"TOPLEFT",inset+p[1],-inset-p[2])
        t:SetSize(math.max(p[3],0.01),math.max(p[4],0.01))
        local file = i <= 4 and (DUI.media .. "ui-corner-" .. n .. ".tga") or Style.white
        if t.duiFile ~= file then t:SetTexture(file); t.duiFile = file end
        t:SetTexCoord(p[5] or 0,p[6] or 1,p[7] or 0,p[8] or 1)
        t:SetVertexColor(unpack(color))
        t.duiVisible=p[3]>0 and p[4]>0
        if t.duiVisible then t:Show() else t:Hide() end
    end
end

function Style.Paint(frame)
    if frame.duiAngular or frame.duiEnabled==false then Style.HideRound(frame);return end
    local cfg=DUI.db.general
    if frame:GetFrameLevel()<4 then frame:SetFrameLevel(4) end
    local border=type(frame.duiBorder)=="function" and frame.duiBorder() or frame.duiBorder or cfg.border
    border=math.max(Style.Pixel(frame),Style.Snap(border,frame))
    frame.duiResolvedBorder=border
    local radius=frame.duiCorner or 5
    local th=Style.Theme()
    local baseBg=frame.duiIsButton and th.buttonBg or th.shellBg
    local opacity=th.isSlate and math.min(0.97,math.max(th.minOpacity,cfg.opacity+0.04)) or cfg.opacity
    local background=type(frame.duiBackground)=="function" and frame.duiBackground() or frame.duiBackground or {baseBg[1],baseBg[2],baseBg[3],opacity}
    frame:SetBackdrop(nil)
    roundRect(frame,1,-2,radius+2,{0,0,0,cfg.shadow*0.4})
    roundRect(frame,2,0,radius,frame.duiBorderTint or Style.EdgeColor())
    roundRect(frame,3,border,math.max(0.01,radius-border),background)
    if frame.duiTextHost then frame.duiTextHost:SetFrameLevel(frame:GetFrameLevel()+1) end
    if frame.duiFinishOptions then Style.PaintFinish(frame,{opacity=background[4]}) end
end

function Style.LiftContent(frame)
    if frame:GetFrameLevel()<8 then frame:SetFrameLevel(8) end
end

function Style.BorderColor(frame,r,g,b,a)
    frame.duiBorderTint={r,g,b,a or 1};Style.Paint(frame)
end

function Style.SetTextSize(text, size, role)
    text:SetFont(Style.Font(role), size, "")
    if Style.textEntries[text] then
        Style.textEntries[text].size, Style.textEntries[text].role = size, role
    end
end

local gradients = {
    WARRIOR = {{0.35, 0.16, 0.08}, {0.90, 0.70, 0.45}},
    PALADIN = {{0.60, 0.12, 0.35}, {1, 0.72, 0.85}},
    HUNTER = {{0.22, 0.38, 0.10}, {0.75, 1, 0.45}},
    ROGUE = {{0.70, 0.40, 0}, {1, 0.95, 0.40}},
    PRIEST = {{0.45, 0.45, 0.50}, {0.98, 0.98, 1}},
    SHAMAN = {{0, 0.12, 0.40}, {0.25, 0.65, 1}},
    MAGE = {{0.02, 0.22, 0.50}, {0.60, 0.92, 1}},
    WARLOCK = {{0.22, 0.14, 0.42}, {0.78, 0.55, 0.95}},
    DRUID = {{0.55, 0.10, 0}, {1, 0.70, 0.20}},
    DEATHKNIGHT = {{0.35, 0.03, 0.08}, {1, 0.30, 0.35}},
    MONK = {{0.00, 0.42, 0.25}, {0.00, 1.00, 0.59}},
    friendly = {{0.10, 0.40, 0.12}, {0.55, 0.95, 0.45}},
    neutral = {{0.65, 0.42, 0}, {1, 0.92, 0.40}},
    hostile = {{0.42, 0.04, 0.04}, {1, 0.35, 0.28}},
}

function Style.Gradient(unit, sampleClass)
    local _, class = UnitClass(unit)
    local reaction = UnitReaction(unit, "player") or 5
    local key = sampleClass or (UnitIsPlayer(unit) and class) or
        (reaction <= 3 and "hostile" or reaction == 4 and "neutral" or "friendly")
    local pair = gradients[key] or gradients.friendly
    return {Style.Soften(unpack(pair[1]))}, {Style.Soften(unpack(pair[2]))}
end

local function blend(a, b, f)
    return a[1] + (b[1] - a[1]) * f, a[2] + (b[2] - a[2]) * f,
        a[3] + (b[3] - a[3]) * f
end

-- Two texture pieces make a slanted quad. No runtime masks or pixel strips.
function Style.Shape(parent, bar)
    local shape = CreateFrame("Frame", nil, parent)
    shape:EnableMouse(false)
    shape.center = shape:CreateTexture(nil, "ARTWORK")
    shape.center:SetTexture(bar and DUI.media .. "bar-center.tga" or Style.white)
    shape.cap = shape:CreateTexture(nil, "ARTWORK")
    shape.left = shape:CreateTexture(nil, "ARTWORK")
    shape.right = shape:CreateTexture(nil, "ARTWORK")
    shape.kind = bar and "bar" or "solid"
    return shape
end

local curveSizes = {8,10,12,16,20,24,28,32,40,48,56,64,80,96,128,160,192}
local drawA, drawB = {0, 0, 0}, {0, 0, 0}

function Style.DrawShape(shape, width, height, cut, side, lo, hi, alpha)
    local pixel = Style.Pixel(shape)
    width, height = math.max(Style.Snap(width, shape), pixel), math.max(Style.Snap(height, shape), pixel)
    cut = side and math.min(Style.Snap(cut, shape), width) or 0
    shape:SetSize(width, height)
    if DUI.db.general.rounded then
        local physical = height / pixel
        local size = curveSizes[1]
        for i = 2, #curveSizes do
            local n = curveSizes[i]
            if math.abs(n - physical) < math.abs(size - physical) then size = n end
        end
        local left = math.max(pixel, Style.Snap(height * 0.18 + (side == "left" and cut or 0), shape))
        local right = math.max(pixel, Style.Snap(height * 0.18 + (side == "right" and cut or 0), shape))
        if left + right > width then
            local ratio = width / (left + right)
            left, right = left * ratio, right * ratio
        end
        shape.cap:Hide()
        drawA[1], drawA[2], drawA[3] = blend(lo, hi, left / width)
        drawB[1], drawB[2], drawB[3] = blend(lo, hi, 1 - right / width)
        local function apply(tex, x, span, low, high, prefix)
            tex:ClearAllPoints()
            tex:SetPoint("TOPLEFT", shape, "TOPLEFT", x, 0)
            tex:SetSize(math.max(span, 0.01), height)
            if prefix then
                local file = DUI.media .. "curves\\" .. prefix .. "-" .. shape.kind .. "-" .. size .. ".tga"
                if tex.duiFile ~= file then tex:SetTexture(file); tex.duiFile = file end
            end
            tex:SetGradientAlpha("HORIZONTAL", low[1], low[2], low[3], alpha, high[1], high[2], high[3], alpha)
            if span > 0.01 then tex:Show() else tex:Hide() end
        end
        apply(shape.left, 0, left, lo, drawA, "left-" .. (side == "left" and "slant" or "round"))
        apply(shape.center, left, width - left - right, drawA, drawB)
        apply(shape.right, width - right, right, drawB, hi, "right-" .. (side == "right" and "slant" or "round"))
        return
    end
    shape.left:Hide()
    shape.right:Hide()
    local body = width - cut
    shape.center:ClearAllPoints()
    shape.cap:ClearAllPoints()
    shape.center:SetPoint("TOPLEFT", shape, "TOPLEFT", side == "left" and cut or 0, 0)
    shape.center:SetSize(math.max(body, 0.01), height)
    shape.cap:SetSize(math.max(cut, 0.01), height)
    shape.cap:SetPoint("TOPLEFT", shape, "TOPLEFT", side == "left" and 0 or body, 0)
    if cut > 0 then
        local size = math.max(1, math.min(48, math.floor(cut / pixel + 0.5)))
        local file = DUI.media .. "caps\\" .. side .. "-" .. shape.kind .. "-" .. size .. ".tga"
        if shape.cap.duiFile ~= file then shape.cap:SetTexture(file); shape.cap.duiFile = file end
        shape.cap:Show()
    else shape.cap:Hide() end
    if body > 0 then shape.center:Show() else shape.center:Hide() end
    local split = (side == "left" and cut or body) / width
    local r, g, b = blend(lo, hi, split)
    if side == "left" then
        shape.cap:SetGradientAlpha("HORIZONTAL", lo[1], lo[2], lo[3], alpha, r, g, b, alpha)
        shape.center:SetGradientAlpha("HORIZONTAL", r, g, b, alpha, hi[1], hi[2], hi[3], alpha)
    else
        shape.center:SetGradientAlpha("HORIZONTAL", lo[1], lo[2], lo[3], alpha, r, g, b, alpha)
        shape.cap:SetGradientAlpha("HORIZONTAL", r, g, b, alpha, hi[1], hi[2], hi[3], alpha)
    end
end

function Style.UnitShell(frame, width, height, side, border)
    frame.duiAngular = true
    Style.HideRound(frame)
    frame:SetBackdrop(nil)
    if frame.duiShadow then frame.duiShadow:Hide() end
    if not frame.layers then
        frame.layers = {}
        for i = 1, 4 do
            local layer = Style.Shape(frame)
            frame.layers[i] = layer
        end
    end
    local cut = side and height * 0.21 or 0
    local cfg = DUI.db.general
    local accent=cfg.accent
    local edge=frame.duiBorderTint or {.23+accent[1]*.10,.23+accent[2]*.10,.23+accent[3]*.10}
    local th = Style.Theme()
    local unitAlpha = th.isSlate and math.min(0.97, math.max(th.minOpacity, cfg.opacity + 0.04)) or cfg.opacity
    local specs = {
        {-3, -3, {0, 0, 0}, {0, 0, 0}, frame.duiNamePanel and 0 or cfg.shadow * 0.6},
        {0, 0, th.unitOuter, th.unitOuter, 1},
        {1, 1, edge, edge, 1},
        {border, border, th.unitBg[1], th.unitBg[2], unitAlpha},
    }
    for i, spec in ipairs(specs) do
        local layer, inset = frame.layers[i], spec[1]
        -- Explicit levels: sibling frames at equal levels do not provide a
        -- reliable paint order across a cold login and a UI reload.
        layer:SetFrameLevel(frame:GetFrameLevel() + (frame.duiNamePanel and 0 or 4) + i - 1)
        inset = Style.Snap(inset, frame)
        layer:ClearAllPoints()
        layer:SetPoint("TOPLEFT", frame, "TOPLEFT", inset, -inset)
        Style.DrawShape(layer, width - 2 * inset, height - 2 * inset,
            math.max(0, cut - inset * 0.15), side, spec[3], spec[4], spec[5])
    end
end

Style.animationFrame = CreateFrame("Frame")
Style.animationFrame:Hide()
Style.animationFrame:SetScript("OnUpdate", function(self, elapsed)
    local active = false
    local speed = 1 - math.exp(-math.min(elapsed, 0.1) / DUI.db.general.smoothTime)
    for bar in pairs(Style.animated) do
        if not bar:IsVisible() then
            bar.displayValue = bar.value
        else
            bar.displayValue = bar.displayValue + (bar.value - bar.displayValue) * speed
        end
        if math.abs(bar.value - bar.displayValue) < math.max(0.05, (bar.maximum - bar.minimum) * 0.0005) then
            bar.displayValue = bar.value
            Style.animated[bar] = nil
        else active = true end
        bar:Draw()
    end
    if not active then self:Hide() end
end)

function Style.AngledBar(parent)
    local bar = CreateFrame("Frame", nil, parent)
    bar:SetFrameLevel(parent:GetFrameLevel() + 8)
    bar.background = Style.Shape(bar)
    bar.background:SetFrameLevel(bar:GetFrameLevel())
    bar.background:SetPoint("TOPLEFT", bar, "TOPLEFT")
    bar.fill = Style.Shape(bar, true)
    bar.fill:SetFrameLevel(bar:GetFrameLevel() + 1)
    bar.fill:SetPoint("TOPLEFT", bar, "TOPLEFT")
    bar.low, bar.high, bar.minimum, bar.maximum, bar.value = {0.1, 0.3, 0.5}, {0.3, 0.7, 1}, 0, 1, 1
    function bar:Draw()
        if not self.fullWidth then return end
        local w, h, cut = self.fullWidth, self.fullHeight, self.cut or 0
        local fraction = math.max(0, math.min(1, ((self.displayValue or self.value) - self.minimum) / math.max(1, self.maximum - self.minimum)))
        if self.backgroundDirty then
            Style.DrawShape(self.background, w, h, cut, self.side,
                {self.low[1] * 0.22, self.low[2] * 0.22, self.low[3] * 0.22},
                {self.high[1] * 0.22, self.high[2] * 0.22, self.high[3] * 0.22}, 1)
            self.backgroundDirty=false
        end
        local fw = w * fraction
        if self.ghosts then
            -- Ghost layers sit between background and fill: only the part
            -- that extends past the live value stays visible, and it keeps
            -- the same slanted silhouette as the bar itself.
            local base = (self.displayValue or self.value) - self.minimum
            local range = math.max(1, self.maximum - self.minimum)
            local total = base
            for i, ghost in ipairs(self.ghosts) do
                total = total + math.max(0, self.ghostAmounts[i] or 0)
                local gf = math.max(0, math.min(1, total / range))
                if gf > fraction + 0.002 then
                    local gw = w * gf
                    ghost:ClearAllPoints()
                    ghost:SetPoint("TOPLEFT", self, "TOPLEFT", self.side == "left" and w - gw or 0, 0)
                    local c = self.ghostColors[i]
                    Style.DrawShape(ghost, gw, h, math.min(cut, gw), self.side, c, c, c[4])
                    ghost:Show()
                else ghost:Hide() end
            end
        end
        self.fill:ClearAllPoints()
        self.fill:SetPoint("TOPLEFT", self, "TOPLEFT", self.side == "left" and w - fw or 0, 0)
        if fraction <= 0 then self.fill:Hide(); return end
        self.fill:Show()
        local lo, hi = self.low, self.high
        if self.side == "left" then lo, hi = hi, lo end
        Style.DrawShape(self.fill, fw, h, math.min(cut, fw), self.side, lo, hi, 1)
    end
    function bar:Layout(width, height, side)
        width = math.max(Style.Pixel(self), Style.Snap(width, self))
        height = math.max(Style.Pixel(self), Style.Snap(height, self))
        self.fullWidth, self.fullHeight, self.side, self.cut = width, height, side, side and height * 0.21 or 0
        self.backgroundDirty=true
        self:SetSize(width, height)
        self:Draw()
    end
    function bar:SetMinMaxValues(lo, hi)
        if self.minimum ~= lo or self.maximum ~= hi then
            self.minimum, self.maximum = lo, hi
            self:Draw()
        end
    end
    function bar:SnapNext() self.snapNext = true end
    function bar:SetValue(value, instant)
        self.value = value
        if instant or self.snapNext or not self.initialized or not DUI.db.general.smoothBars then
            self.displayValue, self.initialized, self.snapNext = value, true, nil
            Style.animated[self] = nil
            self:Draw()
        elseif self.displayValue ~= value then
            Style.animated[self] = true
            Style.animationFrame:Show()
        end
    end
    function bar:SetColors(lo, hi)
        local same = true
        for i = 1, 3 do if self.low[i] ~= lo[i] or self.high[i] ~= hi[i] then same = false end end
        if not same then self.low, self.high = lo, hi; self.backgroundDirty=true; self:Draw() end
    end
    function bar:SetStatusBarColor(r, g, b)
        self:SetColors({r * 0.5, g * 0.5, b * 0.5}, {r, g, b})
    end
    -- Optional incoming-heal / absorb layers (amounts are added on top of
    -- the displayed value, so they follow the smoothing animation).
    function bar:EnableGhosts()
        if self.ghosts then return end
        local level = self:GetFrameLevel()
        self.ghosts, self.ghostAmounts = {}, {0, 0}
        self.ghostColors = {{0.42, 0.92, 0.55, 0.42}, {0.86, 0.92, 1.00, 0.36}}
        for i = 1, 2 do
            local ghost = Style.Shape(self, true)
            ghost:SetFrameLevel(level + 3 - i)
            ghost:Hide()
            self.ghosts[i] = ghost
        end
        self.fill:SetFrameLevel(level + 3)
    end
    function bar:SetGhosts(heal, absorb)
        if not self.ghosts then return end
        heal, absorb = heal or 0, absorb or 0
        if self.ghostAmounts[1] ~= heal or self.ghostAmounts[2] ~= absorb then
            self.ghostAmounts[1], self.ghostAmounts[2] = heal, absorb
            self:Draw()
        end
    end
    return bar
end

function Style.Shell(frame,border,corner)
    if border then frame.duiBorder=border end
    if corner then frame.duiCorner=corner end
    if frame.duiShell then Style.Paint(frame);return frame end
    frame.duiShell = true
    table.insert(Style.shells, frame)
    frame:HookScript("OnSizeChanged",function(self)
        if DUI.ready then
            if InCombatLockdown() and self:IsProtected() then
                DUI.AfterCombat("paint:"..tostring(self),function() Style.Paint(self) end)
            else DUI.Call(Style.Paint,self) end
        end
    end)
    Style.Paint(frame)
    return frame
end

function Style.Bar(parent)
    local bar = CreateFrame("StatusBar", nil, parent)
    bar:SetStatusBarTexture(Style.fill)
    bar:SetMinMaxValues(0, 1)
    bar:SetValue(1)
    local back = bar:CreateTexture(nil, "BACKGROUND")
    back:SetAllPoints(bar)
    back:SetTexture(Style.back)
    back:SetVertexColor(0.16, 0.16, 0.19, 0.8)
    bar.back = back
    return bar
end

function Style.PaintButton(button, hovered)
    if not button or not button.duiBtnBg then return end
    local th = Style.Theme()
    local bg = th.buttonBg
    local alpha = th.isSlate and 0.96 or math.max(0.88, DUI.db.general.opacity)
    if hovered then
        local c = DUI.db.general.accent
        button.duiBtnBg:SetVertexColor(
            math.min(1, bg[1] + 0.04),
            math.min(1, bg[2] + 0.04),
            math.min(1, bg[3] + 0.05),
            alpha
        )
        for _, e in ipairs(button.duiBtnEdges) do e:SetVertexColor(c[1], c[2], c[3], 1) end
    else
        button.duiBtnBg:SetVertexColor(bg[1], bg[2], bg[3], alpha)
        local ec = Style.EdgeColor()
        for _, e in ipairs(button.duiBtnEdges) do e:SetVertexColor(ec[1], ec[2], ec[3], ec[4] or 1) end
    end
end

function Style.Button(parent, label, width, callback)
    local button = CreateFrame("Button", nil, parent)
    button:EnableMouse(true)
    button:RegisterForClicks("LeftButtonUp")
    button:SetSize(width or 140, 28)

    local bg = button:CreateTexture(nil, "BACKGROUND")
    bg:SetAllPoints(button)
    bg:SetTexture(Style.white)
    button.duiBtnBg = bg

    local edges = {}
    local top = button:CreateTexture(nil, "BORDER")
    top:SetTexture(Style.white); top:SetPoint("TOPLEFT", button, "TOPLEFT", 0, 0); top:SetPoint("TOPRIGHT", button, "TOPRIGHT", 0, 0); top:SetHeight(1)
    local bot = button:CreateTexture(nil, "BORDER")
    bot:SetTexture(Style.white); bot:SetPoint("BOTTOMLEFT", button, "BOTTOMLEFT", 0, 0); bot:SetPoint("BOTTOMRIGHT", button, "BOTTOMRIGHT", 0, 0); bot:SetHeight(1)
    local left = button:CreateTexture(nil, "BORDER")
    left:SetTexture(Style.white); left:SetPoint("TOPLEFT", button, "TOPLEFT", 0, 0); left:SetPoint("BOTTOMLEFT", button, "BOTTOMLEFT", 0, 0); left:SetWidth(1)
    local right = button:CreateTexture(nil, "BORDER")
    right:SetTexture(Style.white); right:SetPoint("TOPRIGHT", button, "TOPRIGHT", 0, 0); right:SetPoint("BOTTOMRIGHT", button, "BOTTOMRIGHT", 0, 0); right:SetWidth(1)
    edges[1], edges[2], edges[3], edges[4] = top, bot, left, right
    button.duiBtnEdges = edges

    local text = Style.Text(button)
    text:SetPoint("CENTER", button, "CENTER", 0, 0)
    text:SetText(label)
    button.label = text

    table.insert(Style.buttons, button)
    Style.PaintButton(button, false)

    button:SetScript("OnClick", callback)
    button:SetScript("OnEnter", function(self) Style.PaintButton(self, true) end)
    button:SetScript("OnLeave", function(self) Style.PaintButton(self, false) end)
    return button
end

function Style.Number(value)
    if value >= 1000000 then return string.format("%.1fM", value / 1000000) end
    if value >= 1000 then return string.format("%.1fK", value / 1000) end
    return tostring(math.floor(value))
end

-- Shared lightweight progress geometry for casts and legacy nameplates.
function Style.ProgressPanel(parent)
    local panel=CreateFrame("Frame",nil,parent)
    panel.duiAngular=true;panel:EnableMouse(false)
    panel.bar=Style.AngledBar(panel);panel.bar:SetMinMaxValues(0,100)
    panel.over=CreateFrame("Frame",nil,panel);panel.over:EnableMouse(false)
    panel.over:SetAllPoints(panel);panel.over:SetFrameLevel(panel:GetFrameLevel()+12)
    panel.label=Style.Text(panel.over,11)
    if panel.label.SetWordWrap then panel.label:SetWordWrap(false) end
    panel.timer=Style.Text(panel.over,11,"RIGHT")
    if panel.timer.SetWordWrap then panel.timer:SetWordWrap(false) end
    panel.label:SetPoint("LEFT",panel,"LEFT",5,0)
    panel.timer:SetPoint("RIGHT",panel,"RIGHT",-5,0)
    function panel:Layout(width,height,border,fontSize)
        self:SetSize(width,height)
        Style.UnitShell(self,width,height,"right",border+1)
        self.bar:ClearAllPoints();self.bar:SetPoint("TOPLEFT",self,"TOPLEFT",border+1,-border-1)
        self.bar:SetFrameLevel(self:GetFrameLevel()+8)
        self.bar.background:SetFrameLevel(self:GetFrameLevel()+8)
        self.bar.fill:SetFrameLevel(self:GetFrameLevel()+9)
        self.bar:Layout(width-2*(border+1),height-2*(border+1),"right")
        self.over:SetFrameLevel(self:GetFrameLevel()+12)
        self.label:SetWidth(math.max(12,width-58));self.label:SetHeight(height)
        self.timer:SetWidth(42);self.timer:SetHeight(height)
        Style.SetTextSize(self.label,fontSize);Style.SetTextSize(self.timer,fontSize,"number")
    end
    return panel
end
