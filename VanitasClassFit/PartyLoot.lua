local _,A=...
local U=VCF_UI
local function L(a,b) return A.L(a,b) end
local function text(parent,x,y,w,font)
 local t=parent:CreateFontString(nil,'OVERLAY',font or 'GameFontHighlightSmall'); t:SetPoint('TOPLEFT',x,-y); t:SetWidth(w); t:SetJustifyH('LEFT'); t:SetWordWrap(false); return t
end
local function panel(parent,w,h)
 local f=CreateFrame('Frame',nil,parent); f:SetSize(w,h)
 local bg=f:CreateTexture(nil,'BACKGROUND'); bg:SetAllPoints(); f.bg=bg
 local line=f:CreateTexture(nil,'BORDER'); line:SetPoint('TOPLEFT'); line:SetPoint('TOPRIGHT'); line:SetHeight(1); f.line=line
 U.Tint(bg,U.Theme().surface,U.Get().opacity); U.Tint(line,U.Theme().edge)
 return f
end
local function button(f,label,x,fn)
 local b=CreateFrame('Button',nil,f,'UIPanelButtonTemplate'); b:SetSize(22,20); b:SetPoint('TOPLEFT',x,-3); b:SetText(label); b:SetScript('OnClick',fn); return b
end
local demoItems={
 {id='demo1',link='|cff0070dd'..L('Verheerer','Ravager')..'|r',untilTime=0,players={},sample=true},
 {id='demo2',link='|cff0070dd'..L('Hypnotische Klinge','Hypnotic Blade')..'|r',untilTime=0,players={},sample=true},
 {id='demo3',link='|cff0070dd'..L('Dreiecksschild','Triune Amulet')..'|r',untilTime=0,players={},sample=true}}
local demoScores={{28,96,0,79},{34,28,95,71},{0,90,0,75}}
local demoChoices={{'greed','need','need','pass'},{'pass','greed','need','need'},{'pass','need','pass','greed'}}
function A.LootVisible()
 return A.active and A.db and A.db.loot and A.root and A.root:IsShown() and not IsInRaid() and IsInGroup()
end
local function selection(preview,delta)
 local list=preview and demoItems or (VCF_LootInspector and VCF_LootInspector.Active() or {})
 local key=preview and 'demoSelection' or 'rollSelection'; local index=1
 for i,item in ipairs(list) do if item.id==A[key] then index=i; break end end
 if delta and #list>0 then index=((index-1+delta)%#list)+1 end
 local item=list[index]; A[key]=item and item.id or nil
 return item,index,#list
end
local function header(parent,preview)
 local f=panel(parent,230,44); f:SetPoint('BOTTOMLEFT',parent,'TOPRIGHT',5,-20); f:SetFrameLevel(parent:GetFrameLevel()+5)
 f.icon=f:CreateTexture(nil,'ARTWORK'); f.icon:SetSize(28,28); f.icon:SetPoint('TOPLEFT',5,-7)
 f.name=text(f,39,5,140,'GameFontNormal'); f.detail=text(f,39,24,140)
 button(f,'<',180,function() selection(preview,-1); A.RefreshLoot() end); button(f,'>',204,function() selection(preview,1); A.RefreshLoot() end)
 f:EnableMouse(true); f:SetScript('OnEnter',function(self) if self.item and not self.item.sample then GameTooltip:SetOwner(self,'ANCHOR_RIGHT'); A.Call(GameTooltip.SetHyperlink,GameTooltip,self.item.link); GameTooltip:Show() end end)
 f:SetScript('OnLeave',function(self) if GameTooltip:IsOwned(self) then GameTooltip:Hide() end end)
 f:Hide(); return f
end
local function side(card,parent)
 local f=panel(parent,214,65); f:SetPoint('TOPLEFT',card,'TOPRIGHT',5,-1); f:SetFrameLevel(parent:GetFrameLevel()+6)
 f.choice=text(f,8,7,198,'GameFontNormal'); f.fit=text(f,8,26,198); f.reason=text(f,8,43,198); f.reason:SetWordWrap(false)
 f.meter=CreateFrame('StatusBar',nil,f); f.meter:SetSize(198,4); f.meter:SetPoint('BOTTOMLEFT',8,5); f.meter:SetStatusBarTexture('Interface\\Buttons\\WHITE8X8'); f.meter:SetMinMaxValues(0,100); f.meter:SetValue(0); f.track=f.meter:CreateTexture(nil,'BACKGROUND'); f.track:SetAllPoints(); U.Tint(f.track,U.Theme().track)
 f:EnableMouse(true); f:SetScript('OnEnter',function(self)
  GameTooltip:SetOwner(self,'ANCHOR_RIGHT'); GameTooltip:AddLine('Vanitas Class Fit'); GameTooltip:AddLine(self.info or '—',.9,.9,.9,true); GameTooltip:AddLine(L('Eignung, kein Beweis für ein Upgrade oder unberechtigten Bedarf.','Suitability, not proof of an upgrade or improper Need.'),.7,.7,.7,true); GameTooltip:Show()
 end); f:SetScript('OnLeave',function(self) if GameTooltip:IsOwned(self) then GameTooltip:Hide() end end)
 f:Hide(); return f
end
function A.CreateLoot()
 A.lootHeader=header(A.root,false); A.demoHeader=header(A.preview,true)
 for _,f in pairs(A.cards) do f.loot=side(f,A.root) end
 for _,f in ipairs(A.previewCards) do f.loot=side(f,A.preview) end
end
local function updateHeader(f,item,index,count)
 f:SetShown(item~=nil); f.item=item; if not item then return end
 U.Tint(f.bg,U.Theme().surface,U.Get().opacity); U.Tint(f.line,U.Theme().accent); U.Text(f.detail,U.Theme().muted)
 local icon=not item.sample and C_Item and A.Call(C_Item.GetItemIconByID,item.link)
 f.icon:SetTexture(icon or 'Interface\\Icons\\INV_Misc_QuestionMark')
 f.name:SetText(item.link)
 f.detail:SetText((item.sample and L('Beispiel','Sample') or item.finished and L('Abgeschlossen','Finished') or (math.max(0,math.ceil(item.untilTime-GetTime()))..' s'))..'   ·   '..index..' / '..count)
end
local function updateSide(f,card,item,i,index,group)
 if not item or not card:IsShown() then f:Hide(); return end
 local li=VCF_LootInspector; local p,fit,d,rankValue,upgrade
 U.Tint(f.bg,U.Theme().surface,U.Get().opacity); U.Tint(f.line,U.Theme().edge); U.Tint(f.track,U.Theme().track); U.Text(f.reason,U.Theme().muted)
 if item.sample then
  p={choice=demoChoices[index][i],roll=({56,87,92,nil})[i]}; if p.choice=='pass' then p.roll=nil end
  local sc=demoScores[index][i]; fit={status=sc==0 and 'unusable' or 'fit',score=sc,reason=L('Fiktiver Beispielwert','Fictional example'),specialized=true}
 else
  p=li and A.Call(li.Player,item,card.unit); d=card.unit=='player' and A.localData or A.Peer(card.unit)
  local _,class=A.Call(UnitClass,card.unit); class=A.String(class)
  local level=A.Number(A.Call(UnitLevel,card.unit))
  if group and group[card.unit] then fit=group[card.unit].fit; rankValue=group[card.unit].rank elseif class and level and VCF_API then fit=A.Call(VCF_API.evaluateClass,item.link,class,level,d and d.index) end
  if fit and fit.status=='fit' and VCF_API.evaluateUpgrade then upgrade=A.Call(VCF_API.evaluateUpgrade,item.link,card.unit,class,level,d and d.index) end
 end
 local choice,hex=li.Label(p and p.choice or 'pending'); if not p then choice,hex=L('Nicht sichtbar','Not visible'),'888888' end; local roll=p and A.Number(p.roll)
 local winner=p and (p.winner or (item.winner and p.name==item.winner))
 f.choice:SetText('|cff'..hex..choice..'|r'..(roll and (' · '..roll) or '')..(winner and '  |cffffd777*|r' or ''))
 local summary,reason,clr='—',L('Eignung nicht verfügbar','Fit unavailable'),'aaaaaa'
 if fit then
  if fit.status=='unusable' then summary=L('Nicht nutzbar','Unusable'); clr='ef7474'; reason=fit.reason or summary
  elseif fit.status=='fit' and type(fit.score)=='number' then
   summary=fit.score..'/100'..(fit.confidence=='low' and '?' or '')..(fit.future and ' (Lv)' or '')..' '..(fit.specialized and 'Spec' or L('Klasse','Class')); clr=fit.score>=70 and '78d493' or fit.score>=40 and 'e4c378' or 'ea9770'; reason=(fit.profile and fit.profile..' · ' or '')..(fit.reason or '')
  elseif fit.status=='notgear' then summary=L('Keine Ausrüstung','Not equipment'); reason=summary end
 end
 if rankValue and fit and fit.status=='fit' then summary=summary..' #'..rankValue end
 local db=VanitasClassFitDB or {}; local warning=p and (p.choice=='need' or p.choice=='needoff') and fit and (fit.status=='unusable' or (fit.status=='fit' and fit.confidence=='medium' and not fit.future and fit.score<(tonumber(db.lootInspectorThreshold) or 40))) and db.lootInspectorWarnings~=false
 local n=fit and fit.status=='fit' and type(fit.score)=='number' and fit.score; f.meter:SetShown(not not (n and U.Get().scoreBars)); if n then f.meter:SetValue(n); f.meter:SetStatusBarColor(U.ScoreColor(n)) end
 f.fit:SetText('|cff'..clr..summary..(warning and ' !' or '')..'|r'); f.reason:SetText(reason); f.info=choice..' · '..summary..'\n'..reason
 if upgrade and type(upgrade.delta)=='number' then
  local delta=string.format('%+.1f',upgrade.delta)..(upgrade.uncertain and '?' or '')..L(' Pkt.',' pts')
  f.reason:SetText((upgrade.kind=='slot' and L('Slot: ','Slot: ') or L('Upgrade: ','Upgrade: '))..delta)
  f.info=f.info..'\n'..(upgrade.kind=='slot' and L('Teilwert des sichtbaren Ausrüstungsplatzes (keine Setboni): ','Partial visible-slot score (no set bonuses): ') or L('Eigener Ausrüstungsvergleich: ','Own equipment comparison: '))..delta
 end
 if not p then f.info=f.info..'\n'..L('Noch keine Entscheidung vom Client sichtbar.','No decision exposed by the client yet.') end
 f:Show()
end
function A.GroupFits(link)
 local map,list={},{}
 if not A.active or not IsInGroup() or IsInRaid() then return map,list end
 for i=0,4 do
  local u=i==0 and 'player' or 'party'..i
  if A.Plain(A.Call(UnitExists,u)) then
   local _,class=A.Call(UnitClass,u); class=A.String(class); local level=A.Number(A.Call(UnitLevel,u)); local d=u=='player' and A.localData or A.Peer(u)
   local fit=class and level and A.Call(VCF_API.evaluateClass,link,class,level,d and d.index)
   local row={unit=u,name=A.String(A.Call(UnitName,u)) or '?',fit=fit,class=class}; map[u]=row; list[#list+1]=row
  end
 end
 local function score(r) return r.fit and r.fit.status=='fit' and r.fit.score or -1 end
 table.sort(list,function(a,b) if score(a)==score(b) then return a.unit<b.unit end return score(a)>score(b) end)
 local last,rank
 for i,r in ipairs(list) do local n=score(r); if n>=0 then if n~=last then rank=i end; r.rank=rank; last=n end end
 return map,list
end
function A.AddGroupTooltip(tooltip,link)
 if not A.active or not A.db.loot then return end
 local _,list=A.GroupFits(link); if #list<2 then return end
 U.Header(tooltip,L('GRUPPEN-FIT · KEIN UPGRADE-RANKING','PARTY FIT · NOT UPGRADE RANKING'))
 for _,r in ipairs(list) do
  local f=r.fit; local score=f and f.status=='fit' and (f.score..'/100 '..(f.specialized and 'Spec' or L('Klasse','Class'))) or f and f.status=='unusable' and L('Nicht nutzbar','Unusable') or '—'
  local a,b,c=A.ClassColor(r.class); if U.Get().modernTooltip and U.Get().scoreBars and f and f.status=='fit' and type(f.score)=='number' then score=U.ScoreTexture(f.score,false)..'  '..score end; tooltip:AddDoubleLine((r.rank and r.rank..'. ' or '')..r.name,score,a,b,c,.85,.85,.85)
 end
end
function A.RefreshLoot()
 if not A.lootHeader then return end
 local real,index,n=selection(false); if not A.LootVisible() then real=nil end
 local demo,di,dn=selection(true); if not (A.active and A.db.loot and A.preview:IsShown()) then demo=nil end
 updateHeader(A.lootHeader,real,index,n); updateHeader(A.demoHeader,demo,di,dn)
 local group=real and A.GroupFits(real.link)
 for i,f in pairs(A.cards) do updateSide(f.loot,f,real,i,index,group) end
 for i,f in ipairs(A.previewCards) do updateSide(f.loot,f,demo,i,di) end
end
