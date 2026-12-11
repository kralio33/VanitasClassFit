-- Visual settings are separate from class-fit calculation and party privacy.
local U=VCF_UI
local L=U.L
local function text(f,x,y,w,font)
 local t=f:CreateFontString(nil,'OVERLAY',font or 'GameFontHighlight'); t:SetPoint('TOPLEFT',x,-y); t:SetWidth(w); t:SetJustifyH('LEFT'); return t
end
local function button(f,label,x,y,w,fn)
 local b=CreateFrame('Button',nil,f,'UIPanelButtonTemplate'); b:SetSize(w,25); b:SetPoint('TOPLEFT',x,-y); b:SetText(label); b:SetScript('OnClick',fn); return b
end
function U.UpdateSettings()
 local f=U.settings; if not f then return end
 local v,p=U.Get(),U.Theme(); U.Panel(f); U.Text(f.title,p.accent); U.Text(f.subtitle,p.muted); U.Text(f.note,p.muted)
 f.theme:SetText(p.name); f.opacity:SetText(string.format('%.0f%%',v.opacity*100)); f.scale:SetText(string.format('%.0f%%',((VCF_Party and VCF_Party.db and VCF_Party.db.scale) or 1)*100))
 for k,b in pairs(f.checks) do b:SetChecked(v[k]) end
end
function U.ToggleSettings()
 if not U.settings then
  local f=CreateFrame('Frame','VCFVisualSettings',UIParent,'BackdropTemplate'); U.settings=f
  f:SetSize(428,498); f:SetPoint('CENTER'); f:SetFrameStrata('DIALOG'); f:SetClampedToScreen(true); f:EnableMouse(true); f:SetMovable(true); f:RegisterForDrag('LeftButton'); f:SetScript('OnDragStart',f.StartMoving); f:SetScript('OnDragStop',f.StopMovingOrSizing)
  f.title=text(f,18,16,365,'GameFontNormalLarge'); f.title:SetText('VANITAS / UI DESIGN')
  f.subtitle=text(f,18,42,390,'GameFontHighlightSmall'); f.subtitle:SetText(L('Designprofile · Gruppenframes · Item-Tooltips','Themes · party frames · item tooltips'))
  local close=CreateFrame('Button',nil,f,'UIPanelCloseButton'); close:SetPoint('TOPRIGHT',-2,-2)
  f.theme=button(f,'Theme',18,72,392,function() local v=U.Get(); local i=1; for j,k in ipairs(U.order) do if k==v.theme then i=j end end; U.Set('theme',U.order[i%#U.order+1]) end)
  f.checks={}
  local checks={{'modernTooltip',L('Moderner Item-Tooltip','Modern item tooltip')},{'scoreBars',L('Fit-Ring und grafische Bewertungsskalen','Fit ring and graphical score bars')},{'classBars',L('Lebensbalken in Klassenfarben','Class-colored health bars')},{'animatedPortrait',L('3D-Charakterporträts (wenn Client unterstützt)','3D character portraits (when client supports)')},{'horizontal',L('Horizontale Gruppenanordnung (mit Umbruch)','Horizontal party layout (wraps if needed)')}}
  for i,v in ipairs(checks) do
   local k,label=v[1],v[2]; local b=CreateFrame('CheckButton',nil,f,'UICheckButtonTemplate'); b:SetSize(25,25); b:SetPoint('TOPLEFT',16,-110-(i-1)*29); local t=b:CreateFontString(nil,'OVERLAY','GameFontHighlight'); t:SetPoint('LEFT',b,'RIGHT',5,0); t:SetText(label); b:SetScript('OnClick',function(self) U.Set(k,not not self:GetChecked()); U.UpdateSettings() end); f.checks[k]=b
  end
  local op=text(f,20,270,180); op:SetText(L('Gruppen-Hintergrund','Party background'))
  button(f,'−',226,263,34,function() U.Set('opacity',U.Get().opacity-.05) end); f.opacity=text(f,272,270,66); button(f,'+',364,263,34,function() U.Set('opacity',U.Get().opacity+.05) end)
  local sc=text(f,20,304,180); sc:SetText(L('Gruppen-Skalierung','Party scale'))
  local function scale(delta) local a=VCF_Party; if a and a.db then a.Change('scale',math.max(.65,math.min(1.5,a.db.scale+delta))); U.UpdateSettings() end end
  button(f,'−',226,297,34,function() scale(-.05) end); f.scale=text(f,272,304,66); button(f,'+',364,297,34,function() scale(.05) end)
  button(f,L('Gruppenvorschau','Party preview'),18,337,190,function() if VCF_Party then VCF_Party.Slash('demo') end end)
  button(f,L('Gruppenoptionen','Party options'),220,337,190,function() if VCF_Party then VCF_Party.ToggleOptions() end end)
  local example=button(f,L('Tooltip-Vorschau (Maus darüber)','Tooltip preview (hover)'),18,371,392,function() end)
  example:SetScript('OnEnter',function(self)
   GameTooltip:SetOwner(self,'ANCHOR_RIGHT'); GameTooltip:SetText(L('Beispiel: Bogen der Schattenjagd','Sample: Shadowhunt Bow'),.35,.61,1); GameTooltip:AddLine(L('Fiktives Item · keine echten Werte','Fictional item · no real values'),.7,.7,.7)
   local lines={}; local t={AddLine=function(_,...) lines[#lines+1]={false,...} end,AddDoubleLine=function(_,...) lines[#lines+1]={true,...} end}
   U.OwnFit(t,L('Jäger · Tierherrschaft','Hunter · Beast Mastery'),94,'HUNTER'); U.Header(t,L('KLASSENEIGNUNG','CLASS FIT')); U.FitRow(t,L('Jäger','Hunter'),94,'HUNTER',.67,.83,.45); U.FitRow(t,L('Schurke','Rogue'),48,'ROGUE',1,.96,.41); U.Header(t,L('DEINE AUSRÜSTUNG','YOUR EQUIPMENT')); t:AddDoubleLine(L('Punkte','Score'),'+18.4',.85,.85,.85,.48,.83,.59); U.RenderTooltip(GameTooltip,lines,false); GameTooltip:Show()
  end); example:SetScript('OnLeave',function(self) if GameTooltip:IsOwned(self) then GameTooltip:Hide() end end)
  button(f,L('Design zurücksetzen','Reset design'),18,405,392,function() if InCombatLockdown and InCombatLockdown() then return end; local v=U.Get(); for k,d in pairs(U.defaults) do v[k]=d end; U.Apply() end)
  f.note=text(f,18,444,392,'GameFontHighlightSmall'); f.note:SetText(L('Änderungen nur außerhalb des Kampfes. XP und Talentdaten anderer Spieler bleiben optional. Native Item-Daten bleiben unverändert.','Change outside combat. Peer XP and talent data remain opt-in. Native item information stays unchanged.'))
  if UISpecialFrames then table.insert(UISpecialFrames,'VCFVisualSettings') end
  f:Hide()
 end
 U.UpdateSettings(); U.settings:SetShown(not U.settings:IsShown())
end
