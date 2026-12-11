local _, A=...
local function defaults()
    VanitasClassFitDB=VanitasClassFitDB or {}
    VanitasClassFitDB.party=type(VanitasClassFitDB.party)=='table' and VanitasClassFitDB.party or {}
    A.db=VanitasClassFitDB.party
    if VanitasClassFitDB.partyEnabled==nil then VanitasClassFitDB.partyEnabled=false end
    for k,v in pairs(A.defaults) do if type(A.db[k])~=type(v) then A.db[k]=v end end
    if A.db.scale~=A.db.scale then A.db.scale=1 end; A.db.scale=math.max(.65,math.min(1.5,A.db.scale)); A.db.hold=math.max(3,math.min(60,A.db.hold==A.db.hold and A.db.hold or 12)); if A.db.x~=A.db.x or A.db.y~=A.db.y then A.db.x,A.db.y=32,-180 end
end
local function busy()
    if InCombatLockdown() then A.Print(A.L('Bitte außerhalb des Kampfes ändern.','Change settings outside combat.')); return true end
end
-- Optional, reversible suppression of the standard party frame only. Never touch raids.
function A.ApplyBlizzard()
    if InCombatLockdown() then A.blizzPending=true; return end
    A.blizzPending=false
    local f=PartyFrame
    if not f then return end
    if not A.blizzHooked then
        A.blizzHooked=true
        f:HookScript('OnShow',function(self)
            if A.active and A.db.replace and IsInGroup() and not IsInRaid() and not InCombatLockdown() then self:Hide(); A.blizzHidden=true end
        end)
    end
    if A.active and A.db.replace and IsInGroup() and not IsInRaid() then
        if f:IsShown() then f:Hide(); A.blizzHidden=true end
    elseif A.blizzHidden then
        A.blizzHidden=false
        if IsInGroup() and not IsInRaid() then f:Show() end
    end
end
function A.Refresh(identity)
    if not A.active or not A.cards then return end
    for i=0,4 do local f=A.cards[i]; if f:IsShown() and A.Plain(A.Call(UnitExists,f.unit)) then A.RefreshCard(f,identity) end end
end
local function updateSettings()
    if A.options then
        VCF_UI.Panel(A.options)
        for k,b in pairs(A.options.checks) do b:SetChecked(A.db[k]) end
        A.options.scaleText:SetText(('%.0f%%'):format(A.db.scale*100))
        A.options.demo:SetText(A.demo and A.L('Vorschau beenden','Close preview') or A.L('Vorschau (solo)','Preview (solo)'))
    end
end
function A.Change(key,value)
    if busy() then updateSettings(); return end
    A.db[key]=value
    if A.active then A.Layout(); A.ApplyBlizzard(); A.Refresh(true); A.RefreshLoot() end
    if VCF_LootInspector then VCF_LootInspector.ApplySettings() end
    if key=='share' and A.active then A.Send(true) end
    updateSettings()
end
local function button(parent,label,x,y,w,fn)
    local b=CreateFrame('Button',nil,parent,'UIPanelButtonTemplate'); b:SetSize(w,25); b:SetPoint('TOPLEFT',x,-y); b:SetText(label); b:SetScript('OnClick',fn); return b
end
function A.ToggleOptions()
    if not A.db then defaults() end
    if not A.options then
        local f=CreateFrame('Frame','VanitasPartyFramesOptions',UIParent,'BackdropTemplate'); A.options=f
        f:SetSize(440,610); f:SetPoint('CENTER'); f:SetFrameStrata('DIALOG'); f:SetClampedToScreen(true); f:EnableMouse(true)
        f:SetBackdrop({bgFile='Interface\\Buttons\\WHITE8X8',edgeFile='Interface\\Buttons\\WHITE8X8',edgeSize=1}); f:SetBackdropColor(.055,.067,.082,.98); f:SetBackdropBorderColor(.65,.50,.29,1); VCF_UI.Panel(f)
        local title=f:CreateFontString(nil,'OVERLAY','GameFontNormalLarge'); title:SetPoint('TOPLEFT',16,-15); title:SetText('VanitasClassFit · Party Frames'); title:SetTextColor(.91,.76,.48)
        local close=CreateFrame('Button',nil,f,'UIPanelCloseButton'); close:SetPoint('TOPRIGHT',-3,-3); close:SetScript('OnClick',function() f:Hide() end)
        local checks={{'locked',A.L('Position sperren','Lock position')},{'showPlayer',A.L('Eigenes Porträt in Gruppe','Show player in party')},{'portrait',A.L('Charakterporträts statt Klassenicons','Character portraits instead of class icons')},{'xp',A.L('XP-Balken anzeigen','Show XP bar')},{'share',A.L('Eigene XP und Talente mit Gruppe teilen','Share my XP and talents with party')},{'replace',A.L('Blizzard-Gruppenrahmen ausblenden*','Hide Blizzard party frames*')},{'loot',A.L('Loot-Entscheidungen neben Gruppenmitgliedern','Loot decisions beside party members')},{'compact',A.L('Kompaktmodus','Compact mode')},{'buffs',A.L('Buffs / Debuffs anzeigen','Show buffs / debuffs')},{'cast',A.L('Zauberbalken anzeigen','Show cast bars')},{'pet',A.L('Begleiter-Leben anzeigen','Show pet health')},{'showTarget',A.L('Ziel des Gruppenmitglieds anzeigen','Show party member target')}}
        f.checks={}
        for i,v in ipairs(checks) do local key,label=v[1],v[2]; local b=CreateFrame('CheckButton',nil,f,'UICheckButtonTemplate'); b:SetSize(25,25); b:SetPoint('TOPLEFT',14,-42-(i-1)*29); local t=b:CreateFontString(nil,'OVERLAY','GameFontHighlight'); t:SetPoint('LEFT',b,'RIGHT',5,0); t:SetText(label); b:SetScript('OnClick',function(self) A.Change(key,self:GetChecked() and true or false) end); f.checks[key]=b end
        local note=f:CreateFontString(nil,'OVERLAY','GameFontNormalSmall'); note:SetPoint('TOPLEFT',16,-395); note:SetWidth(405); note:SetJustifyH('LEFT'); note:SetText(A.L('* Optional: nur Standard-Gruppenrahmen, keine Schlachtzüge. Bei UI-Konflikten deaktivieren.','* Optional: standard party frames only, not raids. Disable if UI conflicts occur.'))
        local st=f:CreateFontString(nil,'OVERLAY','GameFontHighlight'); st:SetPoint('TOPLEFT',16,-440); st:SetText(A.L('Größe','Scale'))
        button(f,'−',90,430,36,function() A.Change('scale',math.max(.65,A.db.scale-.05)) end)
        f.scaleText=f:CreateFontString(nil,'OVERLAY','GameFontHighlight'); f.scaleText:SetPoint('TOPLEFT',143,-437)
        button(f,'+',205,430,36,function() A.Change('scale',math.min(1.5,A.db.scale+.05)) end)
        button(f,A.L('Position zurücksetzen','Reset position'),16,470,170,function() if not busy() then A.db.x,A.db.y=32,-180; if A.active then A.Layout() end end end)
        f.demo=button(f,'Preview',194,470,174,function() A.Slash('demo') end)
        button(f,A.L('Modul an / aus','Toggle module'),16,501,170,function() A.Slash(A.active and 'off' or 'on') end)
        button(f,A.L('Loot-Anzeige: Zeit','Loot display: time'),194,501,174,function() local n=A.db.hold; A.Change('hold',n==8 and 12 or n==12 and 20 or 8); A.Print(tostring(A.db.hold)..' s') end)
        button(f,A.L('UI-Design öffnen','Open UI design'),16,535,352,function() VCF_UI.ToggleSettings() end)
        local tip=f:CreateFontString(nil,'OVERLAY','GameFontNormalSmall'); tip:SetPoint('TOPLEFT',16,-570); tip:SetText(A.L('Entsperren und Titelleiste ziehen.  /vcf party','Unlock and drag the title bar.  /vcf party'))
        f:Hide()
    end
    VCF_UI.Panel(A.options); updateSettings(); A.options:SetShown(not A.options:IsShown())
end
function A.Slash(msg)
    local cmd,arg=msg:lower():match('^%s*(%S*)%s*(.-)%s*$')
    if cmd=='' or cmd=='options' then A.ToggleOptions()
    elseif cmd=='on' or cmd=='off' then if busy() then return end; VanitasClassFitDB.partyEnabled=cmd=='on'; A.ApplyModules(); if VCF_LootInspector then VCF_LootInspector.ApplySettings() end; updateSettings()
    elseif cmd=='demo' then if not busy() then if not A.active then VanitasClassFitDB.partyEnabled=true; A.ApplyModules() end; if not A.active then A.Print(A.L('VCF zuerst aktivieren.','Enable VCF first.')); return end; if IsInGroup() then A.Print(A.L('Vorschau nur ohne Gruppe.','Preview only while solo.')); return end; A.demo=not A.demo; A.UpdatePreview(); A.RefreshLoot(); updateSettings() end
    elseif cmd=='lock' then A.Change('locked',true)
    elseif cmd=='unlock' then A.Change('locked',false)
    elseif cmd=='share' and (arg=='on' or arg=='off') then A.Change('share',arg=='on')
    elseif cmd=='replace' and (arg=='on' or arg=='off') then A.Change('replace',arg=='on')
    elseif cmd=='scale' and tonumber(arg) then A.Change('scale',math.max(.65,math.min(1.5,tonumber(arg))))
    elseif cmd=='reset' then if not busy() then A.db.x,A.db.y,A.db.scale=32,-180,1; if A.active then A.Layout() end; updateSettings() end
    else A.Print('/vcf party | on/off | demo | lock | unlock | share on/off | replace on/off | scale 0.65–1.5 | reset') end
end
local event=CreateFrame('Frame')
local boot=CreateFrame('Frame'); boot:RegisterEvent('PLAYER_LOGIN')
local function tick()
    if not A.active then return end
    local t=GetTime(); if t-(A.lastIdentity or 0)>=1 then
        A.lastIdentity=t; if t-(A.lastTalent or 0)>=5 or not A.localData then A.lastTalent=t; A.localData=A.LocalData() else A.localData.xp,A.localData.max=A.XP(); A.localData.level=A.Number(A.Call(UnitLevel,'player')) end; A.Refresh(true); A.Send(false); A.RefreshLoot()
    else A.Refresh(false) end
end
local names={'GROUP_ROSTER_UPDATE','PLAYER_ENTERING_WORLD','PLAYER_REGEN_DISABLED','PLAYER_XP_UPDATE','PLAYER_LEVEL_UP','TRAIT_CONFIG_UPDATED','PLAYER_TALENT_UPDATE','CHAT_MSG_ADDON','UNIT_PORTRAIT_UPDATE','PLAYER_TARGET_CHANGED'}
function A.ApplyModules()
    if not A.db then defaults() end
    local enabled=VanitasClassFitDB.enabled~=false and VanitasClassFitDB.partyEnabled==true
    if InCombatLockdown() then A.modulePending=true; event:RegisterEvent('PLAYER_REGEN_ENABLED'); return end
    A.modulePending=false
    if enabled and not A.active then
        A.active=true; A.SyncInit()
        if not A.root then A.CreateFrames(); A.CreateLoot() end
        A.Layout(); A.ApplyBlizzard(); A.localData=A.LocalData(); A.Refresh(true)
        for _,e in ipairs(names) do pcall(event.RegisterEvent,event,e) end
        event:RegisterEvent('PLAYER_REGEN_ENABLED'); A.ticker=C_Timer.NewTicker(.2,tick)
    elseif not enabled and A.active then
        A.active=false; A.demo=false; A.peers={}; A.lastSend=nil; A.lastPayload=nil
        if A.ticker then A.ticker:Cancel(); A.ticker=nil end
        event:UnregisterAllEvents(); UnregisterStateDriver(A.root,'visibility'); A.root:Hide(); A.preview:Hide()
        for _,f in pairs(A.cards) do UnregisterStateDriver(f,'visibility'); f:Hide() end
        A.ApplyBlizzard(); A.RefreshLoot()
    elseif not enabled then event:UnregisterAllEvents() end
end
boot:SetScript('OnEvent',function(self) self:UnregisterAllEvents(); defaults(); A.ApplyModules() end)
event:SetScript('OnEvent',function(_,e,...)
    if e=='PLAYER_REGEN_ENABLED' and A.modulePending then A.ApplyModules(); if VCF_LootInspector then VCF_LootInspector.ApplySettings() end end
    if not A.active then return end
    if e=='CHAT_MSG_ADDON' then A.Receive(...); return end
    if e=='PLAYER_REGEN_ENABLED' then if A.layoutPending then A.Layout() end; A.ApplyBlizzard(); A.UpdatePreview()
    elseif e=='PLAYER_REGEN_DISABLED' then A.UpdatePreview()
    elseif e=='GROUP_ROSTER_UPDATE' or e=='PLAYER_ENTERING_WORLD' then A.Prune(); A.ApplyBlizzard(); A.UpdatePreview(); A.Send(true)
    else A.lastIdentity=0; A.lastTalent=0 end
    A.RefreshLoot()
end)
