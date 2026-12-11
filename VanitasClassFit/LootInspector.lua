-- VanitasClassFit Loot Inspector v0.8.0
-- Read-only. Never changes the Blizzard roll selection or announces accusations.
-- The local client's LootHistory API determines which other players' decisions are visible.
VCF_LootInspector = {}
local LI=VCF_LootInspector
local de=GetLocale and GetLocale()=='deDE'
local function L(a,b) return de and a or b end
local function call(fn,...)
 if type(fn)~='function' then return nil end
 local ok,a,b,c,d,e=pcall(fn,...)
 if ok then return a,b,c,d,e end
end
local function color(code,text) return '|cff'..code..tostring(text or '?')..'|r' end
local function now() return (GetTime and GetTime()) or 0 end
local function nameClass(name)
 if not name or not UnitName then return nil end
 local count=(GetNumGroupMembers and GetNumGroupMembers()) or 0
 if count==0 then count=1 end
 local prefix=IsInRaid and IsInRaid() and 'raid' or 'party'
 for i=1,count do
  local unit=(i==count and prefix=='party') and 'player' or prefix..i
  local n=UnitName(unit)
  if n==name or (n and name:match('^[^-]+')==n:match('^[^-]+')) then
   return select(2,UnitClass(unit)),UnitLevel(unit)
  end
 end
 local n=UnitName('player')
 if n==name then return select(2,UnitClass('player')),UnitLevel('player') end
end
local entries={}
local order={}
local display
local historyOpen=false
local demo=false
local session={}
local lastPersist={}
local ignored={}
local lastTick=0
local seen={}
local tracking=false
local function options() return VanitasClassFitDB or {} end
local function partyMode() return VCF_Party and VCF_Party.LootVisible and VCF_Party.LootVisible() end
local function wanted() local d=options(); return d.enabled~=false and (d.lootInspectorEnabled~=false or (d.partyEnabled and (not d.party or d.party.loot~=false))) end
local function hold() return math.max(3,math.min(60,tonumber(options().party and options().party.hold) or 12)) end
local function label(state)
 if state=='need' then return L('Bedarf','Need'),'8ddf77'
 elseif state=='needoff' then return L('Bedarf (Off)','Need (off)'),'8ddf77'
 elseif state=='transmog' then return L('Transmog','Transmog'),'d99bf5'
 elseif state=='greed' then return L('Gier','Greed'),'e5bb65'
 elseif state=='pass' then return L('Passen','Pass'),'a8a6a0'
 elseif state=='disenchant' then return L('Entzaubern','Disenchant'),'d99bf5'
 else return L('Offen','Pending'),'888888' end
end
local function stateFromValue(v)
 if type(v)=='string' then
  local s=v:lower()
  if s:find('need') or s:find('bedarf') then return 'need' end
  if s:find('greed') or s:find('gier') then return 'greed' end
  if s:find('pass') or s:find('passen') then return 'pass' end
  if s:find('disenchant') then return 'disenchant' end
 elseif type(v)=='number' then
  -- Legacy rollType: 0 pass, 1 need, 2 greed, 3 disenchant.
  if v==0 then return 'pass' elseif v==1 then return 'need'
  elseif v==2 then return 'greed' elseif v==3 then return 'disenchant' end
 end
 return 'pending'
end
local function stateFromModern(v)
 if type(v)=='string' then return stateFromValue(v) end
 local e=Enum and Enum.EncounterLootDropRollState
 if type(e)=='table' then
  if v==nil then return 'pending' end
  if v==e.NeedMainSpec then return 'need' end
  if v==e.NeedOffSpec then return 'needoff' end
  if v==e.Greed then return 'greed' end
  if v==e.Pass then return 'pass' end
  if v==e.Transmog then return 'transmog' end
  if v==e.Disenchant then return 'disenchant' end
 end
 -- Never guess at numeric modern enum mappings.
 return 'pending'
end
local function normalizePlayer(info,modern)
 if type(info)~='table' then return nil end
 local name=info.playerName or info.name
 if type(name)~='string' or name=='' then return nil end
 local cls=info.playerClass or info.class
 local lvl=info.level
 if not cls or not lvl then local c,l=nameClass(name); cls=cls or c; lvl=lvl or l end
 return {name=name,guid=info.playerGUID,class=cls,level=lvl,choice=modern and stateFromModern(info.state or info.rollState) or stateFromValue(info.rollType or info.state),roll=info.roll or info.rollNumber,winner=info.isWinner or false}
end
local function add(id,link,duration)
 if not id then return end
 if not entries[id] then
  entries[id]={id=id,link=link,players={},created=now(),untilTime=now()+math.max(15,tonumber(duration) or 65),finished=false}
  order[#order+1]=id
 elseif link then entries[id].link=link end
end
local function historyItem(item)
 if not item or not item.link or lastPersist[item.id] then return end
 lastPersist[item.id]=true
 if item.winner then session[item.winner]=(session[item.winner] or 0)+1 end
 if not options().lootInspectorHistory then return end
 local users={}
 for _,p in pairs(item.players) do
  users[#users+1]={name=p.name,class=p.class,choice=p.choice,roll=p.roll,winner=p.winner}
 end
 table.sort(users,function(a,b)return (a.name or '')<(b.name or '') end)
 local h=options().lootInspectorLog
 if type(h)~='table' then h={}; options().lootInspectorLog=h end
 table.insert(h,1,{item=item.link,players=users,at=(time and time()) or 0})
 while #h>30 do table.remove(h) end
end
local function modernRead()
 local api=C_LootHistory
 if not api or type(api.GetAllEncounterInfos)~='function' or type(api.GetSortedDropsForEncounter)~='function' then return end
 local encounters=call(api.GetAllEncounterInfos)
 if type(encounters)~='table' then return end
 local counted=0
 for _,encounter in ipairs(encounters) do
  if counted>=10 then break end
  local encID=encounter.encounterID
  if encID then
   local drops=call(api.GetSortedDropsForEncounter,encID)
   if type(drops)=='table' then
    for _,drop in ipairs(drops) do
     local key=drop.lootListID or drop.lootListKey
     if key then
      local full=call(api.GetSortedInfoForDrop,encID,key) or drop
      local link=full.itemHyperlink or full.itemLink or drop.itemHyperlink
      local id='new:'..tostring(encID)..':'..tostring(key)
      -- Only track new events after logging in, not a backlog of old encounters.
      if LI.ready and not entries[id] then ignored[id]=true end
      if not ignored[id] and (entries[id] or not seen[id]) then
       local isNew=not entries[id]
       seen[id]=true
       add(id,link,65)
       local candidates={}
       for oldID,old in pairs(entries) do if oldID:match('^roll:') and old.link and old.link==link and old.untilTime>now() then candidates[#candidates+1]=old end end
       if isNew and #candidates==1 then
        local provisional=candidates[1]; local expiry=provisional.untilTime; provisional.untilTime=0
        local item=entries[id]; for n,v in pairs(provisional.players) do item.players[n]=v end
        item.untilTime=expiry
       end
       local item=entries[id]
       if link then item.link=link end
       item.finished=full.allPassed or full.winner~=nil or false
       if full.winner and full.winner.playerName then item.winner=full.winner.playerName end
       local rolls=full.rollInfos or full.rolls or full.players or full.playerRolls
       if type(rolls)=='table' then
        local people={}
        for _,raw in pairs(rolls) do
         local p=normalizePlayer(raw,true)
         if p then people[p.name]=p end
        end
        for name,p in pairs(people) do local old=item.players[name]; if old then if p.choice=='pending' then p.choice=old.choice end; p.roll=p.roll or old.roll end; item.players[name]=p end
       end
       if item.finished then if not item.finishedAt then item.finishedAt=now(); item.untilTime=now()+hold() end; historyItem(item) end
      end
     end
    end
   end
  end
  counted=counted+1
 end
 LI.ready=false
end
local function legacyRead()
 local api=C_LootHistory
 if not api or type(api.GetNumItems)~='function' or type(api.GetItem)~='function' then return end
 local n=call(api.GetNumItems)
 if type(n)~='number' then return end
 for i=1,math.min(30,n) do
  local rollID,link,numPlayers,isDone,winnerIdx=call(api.GetItem,i)
  local id=rollID and ('roll:'..tostring(rollID)) or ('old:'..i..':'..tostring(link))
  if LI.ready and not entries[id] then ignored[id]=true end
  if (rollID or link) and not ignored[id] and (entries[id] or not seen[id]) then
   seen[id]=true
   add(id,link,65)
   local item=entries[id]
   item.finished=item.finished or isDone or false
   if type(api.GetPlayerInfo)=='function' and type(numPlayers)=='number' then
    for j=1,math.min(numPlayers,40) do
     local name,cls,choice,roll,isWinner=call(api.GetPlayerInfo,i,j)
     if name then
      local _,lvl=nameClass(name)
      local old=item.players[name]; local state=stateFromValue(choice); if state=='pending' and old then state=old.choice end
      item.players[name]={name=name,class=cls,level=lvl,choice=state,roll=roll or (old and old.roll),winner=isWinner}
      if isWinner or (winnerIdx and winnerIdx==j) then item.winner=name; item.finished=true; item.players[name].winner=true end
     end
    end
   end
   if item.finished then if not item.finishedAt then item.finishedAt=now(); item.untilTime=now()+hold() end; historyItem(item) end
  end
 end
 LI.ready=false
end
local function readRolls()
 if demo then return end
 if not C_LootHistory then return end
 local ok,err=pcall(function()
  if type(C_LootHistory.GetSortedDropsForEncounter)=='function' then modernRead()
  else legacyRead() end
 end)
 if not ok and options().debug and print then print('VCF LootInspector: '..tostring(err)) end
end
local function evaluate(item,p)
 if not item.link or not p.class or not VCF_API or not VCF_API.evaluateClass then return nil end
 local ok,result=pcall(VCF_API.evaluateClass,item.link,p.class,p.level)
 if ok then return result end
end
local function className(p)
 local c=p.class and RAID_CLASS_COLORS and RAID_CLASS_COLORS[p.class]
 local hex=c and (c.colorStr or string.format('ff%02x%02x%02x',math.floor(c.r*255),math.floor(c.g*255),math.floor(c.b*255))) or 'ffffffff'
 return '|c'..hex..(p.name or '?')..'|r'
end
local function rowsFor(item)
 local lines={}
 local members={}
 for _,p in pairs(item.players) do members[#members+1]=p end
 table.sort(members,function(a,b)return (a.name or '')<(b.name or '') end)
 local maxRows=math.min(40,#members)
 for i=1,maxRows do
  local p=members[i]
  local labelText,labelColor=label(p.choice)
  local fit=(p.choice=='need' or p.choice=='needoff') and evaluate(item,p) or nil
  local summary=''
  if fit then
   if fit.status=='unusable' then summary=color('f16c66',L('Nicht nutzbar','Unusable'))
   elseif fit.status=='fit' and type(fit.score)=='number' then
    local threshold=tonumber(options().lootInspectorThreshold) or 40
    local c=fit.score<threshold and 'e67f5e' or fit.score>=80 and '7cc987' or 'e9bd73'
    summary=color(c,tostring(fit.score)..'/100'..(fit.confidence=='low' and '?' or '')..(fit.future and ' (Lv)' or ''))
    if options().lootInspectorWarnings~=false and fit.confidence=='medium' and not fit.future and fit.score<threshold then summary=summary..color('e67f5e',' !') end
   else summary=color('aaaaaa','?') end
  end
  lines[#lines+1]=className(p)..'   '..color(labelColor,labelText)..'   '..(p.roll and tostring(p.roll)..'   ' or '')..summary..(p.winner and color('f8d774',' *') or '')
 end
 if #lines==0 then lines[1]=color('aaa9a1',L('Noch keine Würfelentscheidungen sichtbar','No roll decisions visible yet')) end
 return lines
end
local function createPanel()
 if display then return end
 display=CreateFrame('Frame','VCFLootInspector',UIParent,'BackdropTemplate')
 display:SetSize(345,185)
 display:SetFrameStrata('DIALOG')
 display:SetMovable(true)
 display:EnableMouse(true)
 display:RegisterForDrag('LeftButton')
 display:SetScript('OnDragStart',function(self) self:StartMoving() end)
 display:SetScript('OnDragStop',function(self)
  self:StopMovingOrSizing()
  local x,y=self:GetCenter()
  if x and y then options().lootInspectorX=x-UIParent:GetWidth()/2; options().lootInspectorY=y-UIParent:GetHeight()/2 end
 end)
 display:SetBackdrop({bgFile='Interface\\Buttons\\WHITE8X8',edgeFile='Interface\\Tooltips\\UI-Tooltip-Border',edgeSize=12})
 display:SetBackdropColor(.045,.055,.08,.92)
 display:SetBackdropBorderColor(.57,.48,.29,1)
 display:SetScript('OnEnter',function(self)
  if not GameTooltip or not GameTooltip.SetOwner then return end
  GameTooltip:SetOwner(self,'ANCHOR_RIGHT')
  GameTooltip:AddLine(L('VCF: Warum passt Bedarf?','VCF: Why does Need fit?'))
  local count=0
  for _,id in ipairs(order) do
   local item=entries[id]
   if item and item.link and item.untilTime>now() then
    for _,p in pairs(item.players) do
     if p.choice=='need' and count<12 then
      local fit=evaluate(item,p)
      local reason=(fit and fit.reason and fit.reason~='') and fit.reason or L('Keine zusätzlichen Werte','No detailed data')
      GameTooltip:AddLine(p.name..': '..reason,.7,.8,.9,true)
      count=count+1
     end
    end
   end
  end
  GameTooltip:Show()
 end)
 display:SetScript('OnLeave',function() if GameTooltip then GameTooltip:Hide() end end)
 local title=display:CreateFontString(nil,'OVERLAY','GameFontNormal')
 title:SetPoint('TOPLEFT',12,-10)
 title:SetText(color('e2bf7b','Vanitas Loot Inspector'))
 local close=CreateFrame('Button',nil,display,'UIPanelCloseButton')
 close:SetPoint('TOPRIGHT',2,2)
 close:SetScript('OnClick',function() display:Hide(); if historyOpen then historyOpen=false; return end; options().lootInspectorEnabled=false; if LI.ApplySettings then LI.ApplySettings() end end)
 display.body=display:CreateFontString(nil,'OVERLAY','GameFontHighlightSmall')
 display.body:SetPoint('TOPLEFT',12,-35)
 display.body:SetWidth(320)
 display.body:SetJustifyH('LEFT')
 display.body:SetJustifyV('TOP')
 display:Hide()
end
local function relocate()
 if not display then return end
 display:ClearAllPoints()
 local db=options()
 if db.lootInspectorX then display:SetPoint('CENTER',UIParent,'CENTER',db.lootInspectorX,db.lootInspectorY or 0)
 else
  local target
  -- Anchor to the native group-roll frame if the client exposes it.
  for i=1,4 do
   local f=_G['GroupLootFrame'..i]
   if f and f.IsShown and f:IsShown() then target=f; break end
  end
  if target then display:SetPoint('BOTTOM',target,'TOP',0,8)
  else display:SetPoint('CENTER',UIParent,'CENTER',250,110) end
 end
 display:SetScale(math.max(.65,math.min(1.5,tonumber(db.lootInspectorScale) or 1)))
end
function LI.Refresh()
 if historyOpen then if options().enabled==false then historyOpen=false; if display then display:Hide() end end; return end
 if not options().enabled or options().lootInspectorEnabled==false or (partyMode() and not demo) then if display then display:Hide() end; return end
 local show={}
 for _,id in ipairs(order) do
  local item=entries[id]
  if item and item.untilTime>now() and item.link then show[#show+1]=item end
 end
 if #show==0 then if display then display:Hide() end; return end
 table.sort(show,function(a,b)return a.created>b.created end)
 createPanel()
 relocate()
 local lines={}
 for i=1,math.min(3,#show) do
  local item=show[i]
  lines[#lines+1]=item.link
  for _,s in ipairs(rowsFor(item)) do lines[#lines+1]=s end
  if item.winner then lines[#lines+1]=color('dfc174',L('Gewinner: ','Winner: ')..item.winner) end
  if i<#show and i<3 then lines[#lines+1]=' ' end
 end
 if #show>3 then lines[#lines+1]=color('aaaaaa','+'..(#show-3)..L(' weitere Würfe',' more rolls')) end
 display.body:SetText(table.concat(lines,'\n'))
 display:SetHeight(math.min(590,math.max(90,58+#lines*15)))
 display:Show()
end
function LI.ToggleDemo()
 historyOpen=false
 demo=not demo
 if demo then
  entries={}; order={}
  local player=(UnitName and UnitName('player')) or 'Player'
  local cls=UnitClass and select(2,UnitClass('player')) or 'HUNTER'
  local testLink='item:19019'
  if GetInventoryItemLink then testLink=GetInventoryItemLink('player',16) or testLink end
  add('test',testLink,900)
  entries.test.players={[player]={name=player,class=cls,level=UnitLevel and UnitLevel('player') or 60,choice='need',roll=87},
   ['TestMage']={name='TestMage',class='MAGE',level=60,choice='need',roll=54},
   ['TestWarrior']={name='TestWarrior',class='WARRIOR',level=60,choice='greed',roll=20},
   ['TestPriest']={name='TestPriest',class='PRIEST',level=60,choice='pass'}}
 else entries={}; order={}; readRolls() end
 LI.Refresh()
 if print then print('VCF Loot Inspector: '..(demo and L('Testmodus aktiv','Demo enabled') or L('Testmodus beendet','Demo disabled'))) end
end
function LI.ShowHistory()
 historyOpen=true
 createPanel()
 display:ClearAllPoints()
 display:SetPoint('CENTER',UIParent,'CENTER')
 local lines={L('Letzte Lootentscheidungen (nur lokal)','Recent loot decisions (local only)'),L('Gewonnene Rolls seit Gebietseintritt:','Won rolls since entering world:')}
 local wins={}; for n,v in pairs(session) do wins[#wins+1]=n..': '..v end; table.sort(wins); lines[#lines+1]=#wins>0 and table.concat(wins,', ') or '—'; lines[#lines+1]=' '
 for i,entry in ipairs(options().lootInspectorLog or {}) do
  if i>12 then break end
  lines[#lines+1]=entry.item or '?'
  for _,p in ipairs(entry.players or {}) do
   local state=label(p.choice)
   lines[#lines+1]=(p.name or '?')..' - '..state..(p.winner and ' *' or '')
  end
  lines[#lines+1]=' '
 end
 if #lines==4 then lines[#lines+1]=L('Noch keine Einträge','No entries yet') end
 display.body:SetText(table.concat(lines,'\n'))
 display:SetHeight(math.min(590,math.max(100,50+#lines*14)))
 display:Show()
end
function LI.Active()
 local out={}
 if not wanted() then return out end
 for _,id in ipairs(order) do local item=entries[id]; if item and item.link and item.untilTime>now() then out[#out+1]=item end end
 table.sort(out,function(a,b) if a.created==b.created then return a.id<b.id end return a.created>b.created end)
 return out
end
function LI.Player(item,unit)
 if not item then return nil end
 local guid=call(UnitGUID,unit)
 if issecretvalue and issecretvalue(guid) then guid=nil end
 local name,realm=call(UnitFullName,unit)
 if (issecretvalue and (issecretvalue(name) or issecretvalue(realm))) or type(name)~='string' then return nil end
 local normalized=realm and realm~='' and realm or call(GetNormalizedRealmName)
 local full=normalized and (name..'-'..normalized:gsub('%s','')):lower()
 local matches={}
 for _,p in pairs(item.players) do
  local pguid=p.guid; if issecretvalue and issecretvalue(pguid) then pguid=nil end
  if guid and pguid and guid==pguid then return p end
  if not (guid and pguid) and type(p.name)=='string' then
   local n=p.name:gsub('%s',''):lower()
   if full and n==full then return p end
   if n==name:gsub('%s',''):lower() then matches[#matches+1]=p end
  end
 end
 if #matches~=1 then return nil end
 local count=0
 for i=0,4 do local u=i==0 and 'player' or 'party'..i; local n=call(UnitName,u); if not (issecretvalue and issecretvalue(n)) and n==name then count=count+1 end end
 if count==1 then return matches[1] end
end
LI.Label=label
-- Chat fallback only for unambiguous active item links and exact localized messages.
-- Never infer a decision from arbitrary chat or from a duplicate identical item.
local function patternFor(fmt)
 if type(fmt)~='string' then return end
 local chunks,order={},{}; local i,seq=1,0
 while i<=#fmt do
  local a,b,pos,kind=fmt:find('%%(%d+)%$([sd])',i)
  local c,d,k=fmt:find('%%([sd])',i)
  if c and (not a or c<a) then a,b,pos,kind=c,d,nil,k end
  if not a then chunks[#chunks+1]=fmt:sub(i):gsub('([^%w])','%%%1'); break end
  chunks[#chunks+1]=fmt:sub(i,a-1):gsub('([^%w])','%%%1'); seq=seq+1
  order[#order+1]={index=tonumber(pos) or seq,kind=kind}; chunks[#chunks+1]=kind=='d' and '(%d+)' or '(.-)'; i=b+1
 end
 return '^'..table.concat(chunks)..'$',order
end
local templates={
 {'LOOT_ROLL_NEED','need'}, {'LOOT_ROLL_GREED','greed'}, {'LOOT_ROLL_PASSED','pass'}, {'LOOT_ROLL_DISENCHANT','disenchant'},
 {'LOOT_ROLL_NEED_SELF','need',true}, {'LOOT_ROLL_GREED_SELF','greed',true}, {'LOOT_ROLL_PASSED_SELF','pass',true}, {'LOOT_ROLL_DISENCHANT_SELF','disenchant',true},
 {'LOOT_ROLL_ROLLED_NEED','need',false,true}, {'LOOT_ROLL_ROLLED_GREED','greed',false,true}, {'LOOT_ROLL_ROLLED_DE','disenchant',false,true},
}
local function canonicalLink(s) return type(s)=='string' and (s:match('|H(item:[^|]+)|h') or s:match('^(item:[^|]+)$')) or nil end
local function readChat(msg)
 if (issecretvalue and issecretvalue(msg)) or type(msg)~='string' then return end
 local link=canonicalLink(msg); if not link then return end
 local item,count=nil,0
 for _,id in ipairs(order) do local x=entries[id]; if x and x.untilTime>now() and canonicalLink(x.link)==link then item=x; count=count+1 end end
 if count~=1 then return end
 for _,t in ipairs(templates) do
  local fmt=_G[t[1]]; local pat,fields=patternFor(fmt)
  if pat then
   local matches={msg:match(pat)}
   if #matches>0 then
    local name,roll
    if t[3] then name=call(UnitName,'player') end
    for i,v in ipairs(matches) do
     if fields[i].kind=='s' and not canonicalLink(v) and not t[3] then name=v:match('|Hplayer:([^:|]+)') or v:gsub('|c%x%x%x%x%x%x%x%x',''):gsub('|r','')
     elseif fields[i].kind=='d' and t[4] and fields[i].index==1 and not (fmt:find('lootHistory:',1,true)) then roll=tonumber(v) end
    end
    if name and #name>0 and #name<100 then
     local class,level=nameClass(name); if not class then return end
     local p=item.players[name] or {name=name,class=class,level=level}; item.players[name]=p
     if not p.choice or p.choice=='pending' then p.choice=t[2] end
     if roll and roll>=1 and roll<=100 then p.roll=p.roll or roll end
    end
    return
   end
  end
 end
end
local events=CreateFrame('Frame')
local eventNames={'CHAT_MSG_LOOT','START_LOOT_ROLL','CANCEL_LOOT_ROLL','LOOT_HISTORY_UPDATE_DROP','LOOT_HISTORY_UPDATE_ENCOUNTER','LOOT_HISTORY_ROLL_CHANGED','LOOT_HISTORY_ROLL_COMPLETE','LOOT_HISTORY_CLEAR_HISTORY','GROUP_ROSTER_UPDATE','PLAYER_ENTERING_WORLD'}
local function clear() entries={}; order={}; lastPersist={}; ignored={}; seen={} end
local function tick(_,elapsed)
 lastTick=lastTick+(elapsed or 0)
 if lastTick<1.5 then return end
 lastTick=0
 if demo then return end
 if next(entries) then
  readRolls()
  local fresh={}
  for _,id in ipairs(order) do local item=entries[id]; if item and item.untilTime>now() then fresh[#fresh+1]=id else entries[id]=nil end end
  order=fresh
  LI.Refresh()
 end
end
function LI.ApplySettings()
 if wanted() and not tracking then
  tracking=true; clear(); LI.ready=true; readRolls()
  for _,name in ipairs(eventNames) do pcall(events.RegisterEvent,events,name) end
  events:SetScript('OnUpdate',tick)
 elseif not wanted() and tracking then
  tracking=false; events:UnregisterAllEvents(); events:SetScript('OnUpdate',nil); clear(); demo=false
 end
 LI.Refresh()
end
local boot=CreateFrame('Frame'); boot:RegisterEvent('PLAYER_LOGIN'); boot:SetScript('OnEvent',function(self) self:UnregisterAllEvents(); LI.ApplySettings() end)
events:SetScript('OnEvent',function(_,event,id,ms)
 if demo then return end
 if event=='CHAT_MSG_LOOT' then pcall(readChat,id); LI.Refresh(); return end
 if event=='PLAYER_ENTERING_WORLD' then clear(); session={}; LI.ready=true
 elseif event=='LOOT_HISTORY_CLEAR_HISTORY' then clear()
 elseif event=='START_LOOT_ROLL' and id then
  local link=call(GetLootRollItemLink,id); local key='roll:'..tostring(id); ignored[key]=nil; seen[key]=true
  add(key,link,tonumber(ms) and ms/1000+3 or 65)
 elseif event=='CANCEL_LOOT_ROLL' and id then
  local item=entries['roll:'..tostring(id)]; if item and not item.finished then item.untilTime=math.min(item.untilTime,now()+hold()) end
 end
 readRolls()
 LI.Refresh()
end)
