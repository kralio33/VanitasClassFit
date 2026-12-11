local _, A=...
local U=VCF_UI
local W,H=316,94
local function baseHeight() return (A.db.compact and 72 or H)-(A.db.xp and 0 or 12) end
local function height() return baseHeight()+(A.db.cast and 15 or 0)+(A.db.pet and 14 or 0)+(A.db.showTarget and 14 or 0)+(A.db.buffs and 23 or 0) end
local tex='Interface\\Buttons\\WHITE8X8'
local function block(f,layer,x,y,w,h,r,g,b,a)
    local t=f:CreateTexture(nil,layer); t:SetColorTexture(r,g,b,a or 1); t:SetSize(w,h); t:SetPoint('TOPLEFT',x,-y); return t
end
local function text(f,x,y,w,size,color)
    local t=f:CreateFontString(nil,'OVERLAY','GameFontNormal'); t:SetPoint('TOPLEFT',x,-y); t:SetWidth(w); t:SetJustifyH('LEFT'); t:SetWordWrap(false)
    if STANDARD_TEXT_FONT then pcall(t.SetFont,t,STANDARD_TEXT_FONT,size,'') end; t:SetTextColor(unpack(color or {1,1,1})); return t
end
local function bar(f,x,y,w,h,r,g,b)
    local s=CreateFrame('StatusBar',nil,f); s:SetSize(w,h); s:SetPoint('TOPLEFT',x,-y); s:SetStatusBarTexture(tex); s:SetStatusBarColor(r,g,b); s:SetMinMaxValues(0,1); s:SetValue(0)
    local bg=s:CreateTexture(nil,'BACKGROUND'); bg:SetAllPoints(); bg:SetColorTexture(.09,.11,.14,1); s.track=bg
    local label=s:CreateFontString(nil,'OVERLAY','GameFontNormalSmall'); label:SetPoint('CENTER'); if STANDARD_TEXT_FONT then pcall(label.SetFont,label,STANDARD_TEXT_FONT,10,'OUTLINE') end; label:SetTextColor(1,1,1)
    s.label=label; return s
end
local function safeText(f,fmt,...)
    if not pcall(f.SetFormattedText,f,fmt,...) then f:SetText('—') end
end
local function readBar(s,cur,max,percent)
    -- Protected numbers only go to Blizzard display widgets. Never calculate with them.
    local plainMax=A.Number(max)
    if plainMax==0 then s:SetMinMaxValues(0,1); s:SetValue(0); s.label:SetText('—'); return end
    if not pcall(s.SetMinMaxValues,s,0,max) or not pcall(s.SetValue,s,cur) then
        s:SetMinMaxValues(0,1); s:SetValue(0); s.label:SetText('—'); return
    end
    local secret=issecretvalue and issecretvalue(percent)
    if not secret and type(percent)~='number' then percent=nil end
    if secret or percent~=nil then
        safeText(s.label,'%.0f / %.0f  (%.0f%%)',cur,max,percent)
    else safeText(s.label,'%.0f / %.0f',cur,max) end
end
local function percent(fn,unit,cur,max,powerType,isPower)
    if fn and CurveConstants and CurveConstants.ScaleTo100 then
        if isPower then return A.Call(fn,unit,powerType,false,CurveConstants.ScaleTo100) end
        return A.Call(fn,unit,false,CurveConstants.ScaleTo100)
    end
    cur,max=A.Number(cur),A.Number(max)
    if cur and max and max>0 then return cur/max*100 end
end
local function xpBar(f,d,unit)
    local s=f.xp
    if not A.db.xp then s:SetAlpha(0); return end
    s:SetAlpha(1)
    if d and d.xp and d.max then
        s:SetMinMaxValues(0,d.max); s:SetValue(d.xp); s.label:SetFormattedText('XP  %.1f%%  •  %s %d',d.xp/d.max*100,A.L('noch','left'),d.max-d.xp)
    else
        s:SetMinMaxValues(0,1); s:SetValue(0)
        s.label:SetText(unit=='player' and A.L('XP nicht verfügbar','XP unavailable') or A.L('XP: kein Datenaustausch','XP: not shared'))
    end
end
local function powerColor(token)
    local c=token and PowerBarColor and PowerBarColor[token]
    if c and c.r then return c.r,c.g,c.b end
    return .28,.49,.87
end
function A.MakeCard(parent,unit,preview)
    local f
    if preview then f=CreateFrame('Button',nil,parent) else f=CreateFrame('Button','VCFParty_'..unit,parent,'SecureUnitButtonTemplate') end
    f.unit=unit; f:SetSize(W,H)
    if not preview then
        f:SetAttribute('unit',unit); f:SetAttribute('type1','target'); f:RegisterForClicks('AnyUp')
        -- No addon-driven targeting, only the user's secure left click.
    end
    f.background=block(f,'BACKGROUND',0,0,W,H,.055,.067,.082,.97)
    f.edge=block(f,'BORDER',0,0,W,1,.25,.21,.33); f.bottom=block(f,'BORDER',0,H-1,W,1,.25,.21,.33)
    f.right=block(f,'BORDER',W-1,0,1,H,.25,.21,.33)
    f.accent=block(f,'BORDER',0,0,3,H,.8,.67,.40)
    f.portraitBG=block(f,'BORDER',10,10,57,57,.22,.24,.28)
    f.portrait=f:CreateTexture(nil,'ARTWORK'); f.portrait:SetSize(53,53); f.portrait:SetPoint('TOPLEFT',12,-12)
    f.level=text(f,10,69,57,13,{.94,.83,.57}); f.level:SetJustifyH('CENTER')
    f.name=text(f,76,8,232,15)
    f.detail=text(f,76,26,232,11,{.77,.80,.85})
    f.hp=bar(f,76,43,232,17,.24,.65,.38)
    f.power=bar(f,76,63,232,12,.23,.44,.84)
    f.xp=bar(f,76,78,232,13,.48,.29,.72)
    f.cast=bar(f,10,99,298,13,.75,.49,.16); f.cast:Hide()
    f.pet=bar(f,10,114,298,12,.28,.58,.42); f.pet:Hide()
    f.target=text(f,10,128,298,10,{.82,.82,.82}); f.target:Hide()
    f.auras={}
    for i=1,10 do local t=f:CreateTexture(nil,'ARTWORK'); t:SetSize(18,18); t:Hide(); f.auras[i]=t end
    f.highlight=block(f,'OVERLAY',0,0,W,2,.95,.79,.43); f.highlight:Hide()
    f.threat=block(f,'OVERLAY',W-3,0,3,H,.95,.28,.22); f.threat:Hide()
    f.auraEdges={}; for i=1,10 do local t=block(f,'BORDER',0,0,20,20,.25,.21,.33); t:Hide(); f.auraEdges[i]=t end
    if not preview then local ok,m=pcall(CreateFrame,'PlayerModel',nil,f); if ok and m then f.model=m; m:EnableMouse(false); m:Hide() end end
    if not preview then
        f:SetScript('OnEnter',function(self)
            if not A.Plain(A.Call(UnitExists,self.unit)) then return end
            GameTooltip:SetOwner(self,'ANCHOR_RIGHT'); GameTooltip:SetText(A.String(A.Call(UnitName,self.unit)) or A.L('Gruppenmitglied','Party member'))
            local d=self.unit=='player' and A.localData or A.Peer(self.unit)
            if d and d.spec then GameTooltip:AddLine(A.L('Talentfokus: ','Talent focus: ')..d.spec,1,.85,.55,true) end
            if d and d.points then GameTooltip:AddLine(A.L('Verteilte Talentpunkte: ','Spent talent points: ')..d.points) end
            if d and d.xp and d.max then GameTooltip:AddLine(('XP: %d / %d'):format(d.xp,d.max),.8,.65,1); GameTooltip:AddLine(A.L('Bis zur nächsten Stufe: ','To next level: ')..(d.max-d.xp)) end
            if self.unit~='player' and not d then GameTooltip:AddLine(A.L('XP und Talentfokus benötigen Freigabe im Addon des Mitglieds.','XP and talent focus require sharing in the member’s addon.'),.7,.7,.7,true) end
            GameTooltip:AddLine(A.L('Linksklick: Ziel auswählen','Left click: select target'),.5,.8,.6); GameTooltip:Show()
        end)
        f:SetScript('OnLeave',function(self) if GameTooltip:IsOwned(self) then GameTooltip:Hide() end end)
    end
    return f
end
local function anchor(widget,f,x,y,w,h)
    widget:ClearAllPoints(); widget:SetPoint('TOPLEFT',f,'TOPLEFT',x,-y); if w then widget:SetWidth(w) end; if h then widget:SetHeight(h) end
end
function A.CardLayout(f)
    local compact=A.db.compact; local base=baseHeight(); local h=height(); local v,p=U.Get(),U.Theme()
    f:SetHeight(h); f.accent:SetHeight(h); f.background:SetHeight(h); f.right:SetHeight(h); f.threat:SetHeight(h)
    anchor(f.bottom,f,0,h-1,W,1)
    U.Tint(f.background,p.bg,v.opacity); U.Tint(f.edge,p.edge); U.Tint(f.bottom,p.edge); U.Tint(f.right,p.edge); U.Tint(f.portraitBG,p.edge)
    U.Tint(f.highlight,p.accent); U.Text(f.detail,p.muted); U.Text(f.level,p.accent)
    for _,bar in ipairs({f.hp,f.power,f.xp,f.cast,f.pet}) do U.Tint(bar.track,p.track) end
    local portrait=compact and 40 or 56; if not A.db.xp then portrait=portrait-6 end
    anchor(f.portraitBG,f,10,8,portrait,portrait)
    anchor(f.portrait,f,12,10,portrait-4,portrait-4)
    if f.model then anchor(f.model,f,12,10,portrait-4,portrait-4); if not (v.animatedPortrait and A.db.portrait) then f.model:Hide(); f.modelUnit=nil; f.portrait:Show() end end
    anchor(f.level,f,10,portrait+11,portrait,13)
    local x=compact and 58 or 76; local w=W-x-9
    anchor(f.name,f,x,compact and 4 or 7,w,15); anchor(f.detail,f,x,compact and 20 or 25,w,12)
    anchor(f.hp,f,x,compact and 34 or 42,w,compact and 13 or 17)
    anchor(f.power,f,x,compact and 49 or 62,w,compact and 10 or 11)
    anchor(f.xp,f,x,compact and 61 or 76,w,compact and 9 or 10)
    f.xp:SetShown(A.db.xp)
    local y=base
    anchor(f.cast,f,10,y,298,13); if A.db.cast then y=y+15 else f.cast:Hide() end
    anchor(f.pet,f,10,y,298,12); if A.db.pet then y=y+14 else f.pet:Hide() end
    anchor(f.target,f,10,y,298,13); if A.db.showTarget then y=y+14 else f.target:Hide() end
    for i,t in ipairs(f.auras) do anchor(f.auraEdges[i],f,9+(i-1)*21,y-1,20,20); anchor(t,f,10+(i-1)*21,y,18,18); if not A.db.buffs then t:Hide(); f.auraEdges[i]:Hide() end end
end
local function extras(f,identity)
    local u=f.unit
    if A.db.cast then
        local name,_,_,start,finish=A.Call(UnitCastingInfo,u); local channel=false
        if not A.String(name) then name,_,_,start,finish=A.Call(UnitChannelInfo,u); channel=true end
        name,start,finish=A.String(name),A.Number(start),A.Number(finish)
        if name and start and finish and finish>start then
            local value=math.max(0,math.min(finish-start,GetTime()*1000-start)); if channel then value=finish-start-value end
            f.cast:SetMinMaxValues(0,finish-start); f.cast:SetValue(value); f.cast.label:SetText(name)
        else f.cast:SetMinMaxValues(0,1); f.cast:SetValue(0); f.cast.label:SetText(A.L('Kein sichtbarer Zauber','No visible cast')) end
        f.cast:Show()
    end
    if A.db.pet then
        local pet=u=='player' and 'pet' or u:gsub('party','partypet')
        if A.Plain(A.Call(UnitExists,pet)) then
            local cur,max=A.Call(UnitHealth,pet),A.Call(UnitHealthMax,pet); readBar(f.pet,cur,max,percent(UnitHealthPercent,pet,cur,max))
        else f.pet:SetMinMaxValues(0,1); f.pet:SetValue(0); f.pet.label:SetText(A.L('Kein Begleiter','No pet')) end
        f.pet:Show()
    end
    if identity and A.db.showTarget then f.target:SetText(A.L('Ziel: ','Target: ')..(A.String(A.Call(UnitName,u..'target')) or '—')); f.target:Show() end
    if identity and A.db.buffs then
        local idx=0
        for _,filter in ipairs({'HARMFUL','HELPFUL'}) do
            for i=1,5 do
                local aura=C_UnitAuras and A.Plain(A.Call(C_UnitAuras.GetAuraDataByIndex,u,i,filter))
                if type(aura)~='table' then break end
                local icon=A.Plain(aura.icon)
                if type(icon)=='number' or type(icon)=='string' then idx=idx+1; local t=f.auras[idx]; t:SetTexture(icon); t:SetTexCoord(.07,.93,.07,.93); t:Show(); local edge=f.auraEdges[idx]; U.Tint(edge,filter=='HARMFUL' and { .85,.26,.23 } or U.Theme().edge); edge:Show() end
            end
        end
        for i=idx+1,#f.auras do f.auras[i]:Hide(); f.auraEdges[i]:Hide() end
    end
end
function A.RefreshCard(f,identity)
    local u=f.unit
    if not A.Plain(A.Call(UnitExists,u)) then return end
    if identity then
        local name=A.String(A.Call(UnitName,u)); local class,token=A.Call(UnitClass,u); class,token=A.String(class),A.String(token)
        local level=A.Number(A.Call(UnitLevel,u)); local r,g,b=A.ClassColor(token)
        local leader=A.Plain(A.Call(UnitIsGroupLeader,u)); local role=A.String(A.Call(UnitGroupRolesAssigned,u))
        local roles={TANK=A.L('Tank','Tank'),HEALER=A.L('Heiler','Healer'),DAMAGER='DD'}
        f.name:SetText((leader and '★ ' or '')..(name or '—')); f.name:SetTextColor(r,g,b); f.accent:SetColorTexture(r,g,b,1)
        if U.Get().classBars then f.hp:SetStatusBarColor(r*.72,g*.72,b*.72) else f.hp:SetStatusBarColor(.22,.62,.40) end
        f.level:SetText(level and level>0 and ('Lv. '..level) or 'Lv. ?')
        local d=u=='player' and A.localData or A.Peer(u)
        local spec=d and d.spec
        local detail=(class or '?')..' · '..(spec or A.L('Talent: —','Talent: —'))
        if roles[role] then detail=detail..' · '..roles[role] end
        f.detail:SetText(detail)
        if A.db.portrait then
            if not pcall(SetPortraitTexture,f.portrait,u) then f.portrait:SetTexture('Interface\\Icons\\INV_Misc_QuestionMark') end
        elseif token and CLASS_ICON_TCOORDS and CLASS_ICON_TCOORDS[token] then
            f.portrait:SetTexture('Interface\\GLUES\\CHARACTERCREATE\\UI-CHARACTERCREATE-CLASSES'); f.portrait:SetTexCoord(unpack(CLASS_ICON_TCOORDS[token]))
        else f.portrait:SetTexture('Interface\\Icons\\INV_Misc_QuestionMark'); f.portrait:SetTexCoord(0,1,0,1) end
        if A.db.portrait then f.portrait:SetTexCoord(0,1,0,1) end
        if f.model then
            local guid=A.String(A.Call(UnitGUID,u)); local want=U.Get().animatedPortrait and A.db.portrait and guid
            if want then
                if f.modelUnit~=guid then local ok=pcall(f.model.SetUnit,f.model,u); if ok then f.modelUnit=guid; f.model:Show(); f.portrait:Hide() else f.model:Hide(); f.portrait:Show() end end
            else f.model:Hide(); f.modelUnit=nil; f.portrait:Show() end
        end
        xpBar(f,d,u)
    end
    local connected=A.Plain(A.Call(UnitIsConnected,u)); local dead=A.Plain(A.Call(UnitIsDeadOrGhost,u)); local range,checked=A.Call(UnitInRange,u); range,checked=A.Plain(range),A.Plain(checked)
    local hp,hm=A.Call(UnitHealth,u),A.Call(UnitHealthMax,u)
    readBar(f.hp,hp,hm,percent(UnitHealthPercent,u,hp,hm))
    local pt,token=A.Call(UnitPowerType,u); pt,token=A.Number(pt),A.String(token)
    local p,pm=A.Call(UnitPower,u),A.Call(UnitPowerMax,u)
    local r,g,b=powerColor(token); f.power:SetStatusBarColor(r,g,b)
    readBar(f.power,p,pm,percent(UnitPowerPercent,u,p,pm,pt,true))
    if connected==false then f.hp.label:SetText(A.L('Offline','Offline')); f.power.label:SetText('—')
    elseif dead==true then f.hp.label:SetText(A.L('Tot / Geist','Dead / ghost')) end
    -- Only non-protected booleans drive display decisions.
    f:SetAlpha(connected==false and .45 or (dead==true and .62 or (checked and range==false and .62 or 1)))
    local threat=A.Number(A.Call(UnitThreatSituation,u)); f.threat:SetShown(threat~=nil and threat>=2 and connected~=false and dead~=true)
    local target=A.Plain(A.Call(UnitIsUnit,u,'target')); f.highlight:SetShown(target==true)
    extras(f,identity)
end
function A.PreviewCard(f,i)
    local examples={{'Kra Jin','HUNTER',A.L('Jäger · Tierherrschaft','Hunter · Beast Mastery'),45,2140,2480,1370,1950,62}, {'Morgath','WARRIOR',A.L('Krieger · Schutz · Tank','Warrior · Protection · Tank'),44,2890,3100,68,100,38},{'Nyxara','PRIEST',A.L('Priester · Heilig · Heiler','Priest · Holy · Healer'),45,1750,1900,2450,3000,79},{'Tharok','SHAMAN',A.L('Schamane · Verstärkung','Shaman · Enhancement'),43,1550,2200,980,1800,26}}
    local d=examples[i]; local r,g,b=A.ClassColor(d[2]); f.name:SetText(d[1]); f.name:SetTextColor(r,g,b); f.accent:SetColorTexture(r,g,b,1); f.detail:SetText(d[3]); f.level:SetText('Lv. '..d[4]);
    f.portrait:SetTexture('Interface\\GLUES\\CHARACTERCREATE\\UI-CHARACTERCREATE-CLASSES'); if CLASS_ICON_TCOORDS and CLASS_ICON_TCOORDS[d[2]] then f.portrait:SetTexCoord(unpack(CLASS_ICON_TCOORDS[d[2]])) end
    if U.Get().classBars then f.hp:SetStatusBarColor(r*.72,g*.72,b*.72) else f.hp:SetStatusBarColor(.22,.62,.40) end; f.threat:SetShown(i==2); f.highlight:SetShown(i==1);
    readBar(f.hp,d[5],d[6],d[5]/d[6]*100); readBar(f.power,d[7],d[8],d[7]/d[8]*100); if d[2]=='WARRIOR' then f.power:SetStatusBarColor(.8,.19,.19) end
    xpBar(f,{xp=d[9]*1000,max=100000},'preview')
    if A.db.cast then f.cast:SetMinMaxValues(0,1); f.cast:SetValue(.6); f.cast.label:SetText(A.L('Beispielzauber','Sample cast')); f.cast:Show() end
    if A.db.pet then f.pet:SetMinMaxValues(0,1); f.pet:SetValue(.8); f.pet.label:SetText(A.L('Begleiter 80%','Pet 80%')); f.pet:Show() end
    if A.db.showTarget then f.target:SetText(A.L('Ziel: Beispielgegner','Target: Sample enemy')); f.target:Show() end
    if A.db.buffs then for j=1,3 do f.auras[j]:SetTexture('Interface\\Icons\\INV_Misc_QuestionMark'); f.auras[j]:Show(); U.Tint(f.auraEdges[j],j==1 and {.85,.26,.23} or U.Theme().edge); f.auraEdges[j]:Show() end end
end
function A.CreateFrames()
    A.root=CreateFrame('Frame','VCFPartyRoot',UIParent); A.root:SetSize(W,24+5*(H+5)); A.root:SetMovable(true); A.root:SetClampedToScreen(true)
    local grip=CreateFrame('Button',nil,A.root); grip:SetSize(W,22); grip:SetPoint('TOPLEFT'); grip:RegisterForDrag('LeftButton'); grip:EnableMouse(true)
    grip.bg=block(grip,'BACKGROUND',0,0,W,22,.08,.095,.12,.97); grip.title=text(grip,8,4,270,11,{.90,.75,.47}); grip.title:SetText('VANITAS  /  '..A.L('GRUPPE','PARTY')); grip.hint=text(grip,274,4,34,11); grip.hint:SetText('UI  +')
    grip:SetScript('OnDragStart',function() if not A.db.locked and not InCombatLockdown() then A.root:StartMoving() end end)
    grip:SetScript('OnDragStop',function() if InCombatLockdown() then return end; A.root:StopMovingOrSizing(); A.SavePosition() end)
    grip:SetScript('OnClick',function() A.ToggleOptions() end)
    A.grip=grip; A.cards={}
    for i=0,4 do local unit=i==0 and 'player' or 'party'..i; A.cards[i]=A.MakeCard(A.root,unit,false) end
    A.preview=CreateFrame('Frame',nil,UIParent); A.preview:SetSize(W,24+4*(H+5)); A.preview:Hide()
    local t=text(A.preview,3,2,W-6,13,{.95,.77,.45}); A.previewTitle=t; t:SetText(A.L('VORSCHAU · Beispieldaten','PREVIEW · sample data'))
    A.previewCards={}; for i=1,4 do local f=A.MakeCard(A.preview,'preview'..i,true); f:SetPoint('TOPLEFT',0,-24-(i-1)*(H+5)); A.previewCards[i]=f end
end
function A.Layout()
    if InCombatLockdown() then A.layoutPending=true; return end
    A.layoutPending=false
    A.root:ClearAllPoints(); A.root:SetPoint('TOPLEFT',UIParent,'TOPLEFT',A.db.x,A.db.y); A.root:SetScale(A.db.scale)
    local h=height(); local v,p=U.Get(),U.Theme(); local count=A.db.showPlayer and 5 or 4
    -- Horizontal mode wraps on smaller UI resolutions; loot is below each card.
    local available=UIParent:GetWidth()/A.db.scale
    local cols=v.horizontal and math.max(1,math.min(5,math.floor((available-16)/(W+8)))) or 1
    cols=math.min(cols,count); A.layoutColumns=cols
    local gap=cols>1 and A.db.loot and 74 or 7
    local step=h+gap; local width=cols*(W+8)-8
    A.root:SetSize(width,26+math.ceil(count/cols)*step); A.grip:SetSize(width,22); A.grip.bg:SetWidth(width)
    U.Tint(A.grip.bg,p.surface,v.opacity); U.Text(A.grip.title,p.accent); U.Text(A.grip.hint,p.muted); U.Text(A.previewTitle,p.accent)
    local pc=math.min(cols,4); A.preview:SetSize(pc*(W+8)-8,26+math.ceil(4/pc)*step)
    local function place(f,index,n,parent)
        A.CardLayout(f); f:ClearAllPoints(); f:SetPoint('TOPLEFT',(index%n)*(W+8),-26-math.floor(index/n)*step)
        if f.loot then f.loot:ClearAllPoints(); if cols>1 then f.loot:SetPoint('TOPLEFT',f,'BOTTOMLEFT',0,-3) else f.loot:SetPoint('TOPLEFT',f,'TOPRIGHT',5,-1) end end
    end
    for i,f in ipairs(A.previewCards) do place(f,i-1,pc,A.preview) end
    A.preview:ClearAllPoints(); A.preview:SetPoint('TOPLEFT',UIParent,'TOPLEFT',A.db.x,A.db.y); A.preview:SetScale(A.db.scale)
    for i=0,4 do
        local f=A.cards[i]; local row=i-1+(A.db.showPlayer and 1 or 0); if i==0 then row=0 end
        place(f,row,cols,A.root)
        local condition=i==0 and (A.db.showPlayer and '[group:raid] hide; [group:party] show; hide' or 'hide') or ('[group:raid] hide; [@party'..i..',exists] show; hide')
        RegisterStateDriver(f,'visibility',condition)
    end
    RegisterStateDriver(A.root,'visibility','[group:raid] hide; [group:party] show; hide')
    for _,pair in ipairs({{A.lootHeader,A.root},{A.demoHeader,A.preview}}) do local f,parent=pair[1],pair[2]; if f then f:ClearAllPoints(); if cols>1 then f:SetPoint('BOTTOMLEFT',parent,'TOPLEFT',0,4) else f:SetPoint('BOTTOMLEFT',parent,'TOPRIGHT',5,-20) end end end
    A.grip:SetAlpha(A.db.locked and .75 or 1)
    A.UpdatePreview()
end
function A.SavePosition()
    local scale=A.root:GetEffectiveScale()/UIParent:GetEffectiveScale()
    local left,top=A.root:GetLeft(),A.root:GetTop()
    if left and top then A.db.x=left*scale/A.db.scale; A.db.y=(top*scale-UIParent:GetHeight())/A.db.scale end
    -- SetPoint offsets are measured in the child coordinate system.
    A.Layout()
end
function A.UpdatePreview()
    A.preview:SetShown(A.demo and not IsInGroup() and not InCombatLockdown() or false)
    if A.preview:IsShown() then for i,f in ipairs(A.previewCards) do A.PreviewCard(f,i) end end
end
