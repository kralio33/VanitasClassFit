-- Offline behavioral checks. The mock verifies anchors, visibility and data, not WoW rendering.
local dir=arg[1] or '.'; local A={}; local n=0
local function check(x,msg) assert(x,msg); n=n+1 end
local function loadAddon(name) assert(loadfile(dir..'/'..name))( 'VanitasClassFit',A) end
GetLocale=function()return 'enUS'end; GetTime=function()return 100 end
local combat=false; InCombatLockdown=function()return combat end
IsInGroup=function()return false end; IsInRaid=function()return false end
unpack=unpack or table.unpack
VanitasClassFitDB={}; CLASS_ICON_TCOORDS={HUNTER={.25,.5,.25,.5},WARRIOR={0,.25,0,.25},PRIEST={.5,.75,0,.25},SHAMAN={.25,.5,.5,.75}}
RAID_CLASS_COLORS={HUNTER={r=.67,g=.83,b=.45},WARRIOR={r=.78,g=.61,b=.43},PRIEST={r=1,g=1,b=1},SHAMAN={r=.1,g=.4,b=.8}}
local frame={}; frame.__index=frame
local function make()return setmetatable({shown=true,w=0,h=0,scripts={}},frame)end
function frame:SetSize(w,h) self.w,self.h=w,h end
function frame:SetWidth(w)self.w=w end; function frame:SetHeight(h)self.h=h end
function frame:GetWidth()return self.w end; function frame:GetHeight()return self.h end
function frame:SetPoint(...)self.point={...}end; function frame:ClearAllPoints()self.point=nil end
function frame:CreateTexture()return make()end; function frame:CreateFontString()return make()end
function frame:SetColorTexture(...)self.color={...}end; function frame:SetTextColor(...)self.textcolor={...}end
function frame:SetStatusBarColor(...)self.barColor={...}end; function frame:SetValue(v)self.value=v end
function frame:SetMinMaxValues(a,b)self.min,self.max=a,b end; function frame:SetText(s)self.text=s end
function frame:SetFormattedText(fmt,...)self.text=string.format(fmt,...)end
function frame:Show()self.shown=true end; function frame:Hide()self.shown=false end
function frame:SetShown(v)self.shown=v end; function frame:IsShown()return self.shown end
function frame:SetScript(k,v)self.scripts[k]=v end; function frame:GetFrameLevel()return 1 end
function frame:SetChecked(v)self.checked=v end; function frame:GetChecked()return self.checked end
function frame:SetUnit(u)self.modelUnit=u end; function frame:SetAttribute(k,v)self[k]=v end
function frame:SetAlpha(v)self.alpha=v end; function frame:SetScale(v)self.scale=v end
for _,k in ipairs({'SetJustifyH','SetWordWrap','SetFont','SetStatusBarTexture','SetAllPoints','RegisterForClicks','SetTexture','SetTexCoord','EnableMouse','SetMovable','SetClampedToScreen','RegisterForDrag','SetFrameLevel','SetBackdrop','SetBackdropColor','SetBackdropBorderColor','SetFrameStrata','RegisterEvent','UnregisterEvent','UnregisterAllEvents'}) do frame[k]=function()end end
CreateFrame=function()return make()end; UIParent=make(); UIParent:SetSize(1350,900); UISpecialFrames={}
RegisterStateDriver=function(f,k,v) f.driver=v end; UnregisterStateDriver=function()end
UnitExists=function()return true end; UnitGUID=function(u)return 'guid-'..u end; UnitName=function()return 'Test' end; UnitClass=function()return 'Hunter','HUNTER'end; UnitLevel=function()return 45 end
UnitIsConnected=function()return true end; UnitIsDeadOrGhost=function()return false end; UnitThreatSituation=function()return 3 end
UnitHealth=function()return 800 end; UnitHealthMax=function()return 1000 end; UnitPower=function()return 40 end; UnitPowerMax=function()return 100 end; UnitPowerType=function()return 0,'MANA'end
UnitIsUnit=function()return false end; UnitInRange=function()return true,true end; SetPortraitTexture=function()end
loadAddon('Themes.lua'); loadAddon('TooltipRenderer.lua'); loadAddon('PartyData.lua'); loadAddon('PartyFrames.lua'); loadAddon('PartyLoot.lua'); loadAddon('UISettings.lua')
local U=VCF_UI
check(U.Get().theme=='dark','default theme'); U.Get().theme='invalid'; check(U.Get().theme=='dark','invalid theme fallback')
U.Get().opacity=10; check(U.Get().opacity==1,'opacity upper clamp'); U.Get().opacity=-10; check(U.Get().opacity==.25,'opacity lower clamp')
check(U.ScoreTexture(94,false):find('FitBar18',1,true),'score bar matches floor'); check(U.ScoreTexture(100,true):find('FitRing20',1,true),'full ring'); check(U.ScoreTexture(0,true):find('FitRing00',1,true),'empty ring')
local lines={}; local tip={AddLine=function(_,...)lines[#lines+1]={...}end,AddDoubleLine=function(_,...)lines[#lines+1]={...}end}
U.OwnFit(tip,'BM',94,'HUNTER'); U.FitRow(tip,'Hunter',94,'HUNTER',.67,.83,.45); check(lines[#lines][2]:find('94/100',1,true),'exact score remains'); check(lines[#lines][2]:find('FitBar',1,true),'graphic ranking')
U.Get().scoreBars=false; U.FitRow(tip,'Hunter',94,'HUNTER',.67,.83,.45); check(lines[#lines][2]=='94/100','bars disabled'); U.Get().modernTooltip=false; U.FitRow(tip,'Hunter',94,'HUNTER',.67,.83,.45); check(lines[#lines][1]=='Hunter','legacy plain row'); U.Get().modernTooltip=true; U.Get().scoreBars=true
A.db={}; for k,v in pairs(A.defaults) do A.db[k]=v end; A.Peer=function()end; A.localData={spec='BM',xp=500,max=1000}; A.CreateFrames(); A.CreateLoot(); A.demo=true
VCF_LootInspector={Label=function(c)return c,'aaaaaa'end,Active=function()return {}end}; A.active=true
A.Layout(); local f=A.cards[1]; check(f.h==94,'regular height'); check(f.hp.point[4]==42*-1 or f.hp.point[5]==-42,'health anchor'); check(A.layoutColumns==1,'vertical default')
A.RefreshCard(f,true); check(f.hp.value==800 and f.power.value==40,'real values retained'); check(f.threat.shown,'threat visible'); check(f.type1=='target','secure targeting retained')
A.db.compact=true; A.db.xp=false; A.Layout(); check(f.h==60 and not f.xp.shown,'compact no XP'); check(f.power.h==10,'compact power bar'); A.db.xp=true; A.Layout(); check(f.h==72 and f.xp.shown,'compact XP')
A.db.buffs=true; A.db.cast=true; A.db.pet=true; A.db.showTarget=true; A.Layout(); check(f.h==138,'extras fit in layout'); check(f.auras[10].point[5]<0,'auras anchored')
A.db.buffs=false; A.db.cast=false; A.db.pet=false; A.db.showTarget=false; U.Get().horizontal=true; A.Layout(); check(A.layoutColumns==4,'horizontal columns'); check(f.loot.point[3]=='BOTTOMLEFT','horizontal loot below card'); check(A.cards[2].point[2]>A.cards[1].point[2],'horizontal positions')
UIParent:SetWidth(750); A.Layout(); check(A.layoutColumns==2,'wrap on small display'); check(A.cards[3].point[3]<A.cards[1].point[3],'wrapped rows')
U.Get().animatedPortrait=true; A.RefreshCard(f,true); check(f.model.shown and not f.portrait.shown,'3D model enabled'); U.Get().animatedPortrait=false; A.RefreshCard(f,true); check(not f.model.shown and f.portrait.shown,'2D restored')
combat=true; local old=U.Get().theme; check(not U.Set('theme','flat') and U.Get().theme==old,'combat blocks settings'); A.Layout(); check(A.layoutPending,'layout deferred in combat'); combat=false
A.RefreshLoot(); check(A.demoHeader.shown,'demo loot header visible'); check(A.previewCards[1].loot.meter.shown and A.previewCards[1].loot.meter.value==28,'demo loot score meter'); A.db.loot=false; A.RefreshLoot(); check(not A.demoHeader.shown and not A.previewCards[1].loot.shown,'loot hidden when disabled'); A.db.loot=true; A.Refresh=function()end; A.RefreshLoot=function()end; check(U.Set('theme','flat') and U.Theme().name=='Modern Flat','theme change'); U.ToggleSettings(); check(U.settings.shown,'settings opens'); U.ToggleSettings(); check(not U.settings.shown,'settings closes')
print(('PASS: %d UI assertions (mock client)'):format(n))
