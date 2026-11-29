-- Independent ranking engine; optional read-only adapter to installed ForeverBiS.
VCFBiS={}
local B=VCFBiS
local slotAlias={Head=1,Neck=2,Shoulder=3,Shoulders=3,Chest=5,Wrist=9,Hands=10,Waist=6,Legs=7,Feet=8,Finger=11,Trinket=13,Back=15,['Main Hand']=16,['Off Hand']=17,Ranged=18,Relic=18,['Two-hand weapon']=16}
local routeNames={WARRIOR={'arms','fury','protection'},PALADIN={'holy','protection','retribution'},HUNTER={'beast-mastery','marksmanship','survival'},ROGUE={'assassination','combat','subtlety'},PRIEST={'discipline','holy','shadow'},SHAMAN={'elemental','enhancement','restoration'},MAGE={'arcane','fire','frost'},WARLOCK={'affliction','demonology','destruction'},DRUID={'balance','feral','restoration','guardian'}}
local function normalized(s) return tostring(s):lower():gsub('[^a-z]','') end
local function external(p,idx,level)
 local source=ForeverBiSData and ForeverBiSData.schema==3 and ForeverBiSData.sources and ForeverBiSData.sources.leveling
 if not source or not source.lists then return end
 local desired=(routeNames[p.class] or {})[idx]; if not desired then return end
 local route
 for k,v in pairs(source.lists) do local c,s=k:match('^([^/]+)/(.+)$'); if c==p.class:lower() and (normalized(s)==normalized(desired) or normalized(v.label)==normalized(desired)) then route=v; break end end
 if not route then return end
 local phase; local n=0
 for _,v in ipairs(source.phases or {}) do if v.level and v.level<=level and v.level>n and route.phases[v.id] then phase=route.phases[v.id]; n=v.level end end
 if not phase then return end
 local rows={}; local faction=UnitFactionGroup and UnitFactionGroup('player')
 for _,s in ipairs(phase.slots or {}) do local slot=slotAlias[s.slot]; if slot then
  rows[slot]=rows[slot] or {}; for rank,i in ipairs(s.items or {}) do if i.id and (not i.source or not i.source.faction or i.source.faction==faction) then rows[slot][#rows[slot]+1]={id=i.id,name=i.name,rank=rank,slot=slot,source=i.source} end end
 end end
 return rows,'ForeverBiS (lokal), Level '..n
end
function B.list(p,idx,level,eligible,weighted,weaponValue)
 local db=VCFBiSData; local mode=VanitasClassFitDB.bisPhase or 1
 if not db or not db.items or #db.items==0 then return external(p,idx,level) end
 local rows={}; local faction=UnitFactionGroup and UnitFactionGroup('player'); local fid=faction=='Horde' and 2 or faction=='Alliance' and 1 or 0
 for _,i in ipairs(db.items) do if i.level<=level and i.phase<=mode and (not i.faction or i.faction==0 or i.faction==fid) then
  local source; local allowed=#i.sources==0
  for _,s in ipairs(i.sources) do if not s.faction or s.faction==0 or s.faction==fid then allowed=true; if not source or s.kind=='drop' then source=s end end end
  if allowed and (not i.classes or i.classes[p.class]) then for _,slot in ipairs(i.slots) do
   if (slot~=17 or i.ic~=2 or p.class=='ROGUE' or p.class=='WARRIOR' or p.class=='HUNTER' or p.class=='SHAMAN') and eligible(p,i.ic,i.sub,slot==15 and 'INVTYPE_CLOAK' or '',level,i.classes) then
    local score=weighted(i.stats,p)+weaponValue(i,p,slot)
    if score>0 then rows[slot]=rows[slot] or {}; rows[slot][#rows[slot]+1]={id=i.id,name=i.name,score=score,source=source,effect=i.effect} end
   end
  end end
 end end
 for slot,r in pairs(rows) do table.sort(r,function(a,b) if a.score==b.score then return a.id<b.id end return a.score>b.score end); for n,i in ipairs(r) do i.rank=n; i.total=#r; i.slot=slot; i.best=r[1] end end
 return rows,'WoWSims / VCF-Score, Level '..level..', Phase <= '..mode..' / '..(db.date or '?')
end
function B.find(rows,id,slot)
 if not rows or not id then return end
 if slot==12 then slot=11 elseif slot==14 then slot=13 end
 local best
 for s,r in pairs(rows) do if not slot or s==slot then for _,i in ipairs(r) do if i.id==id and (not best or i.rank<best.rank) then best=i end end end end
 return best
end
local itemIndex, indexedDB
function B.getItem(id)
 local db=VCFBiSData
 if not db or not db.items then return end
 if indexedDB~=db then itemIndex={}; for _,i in ipairs(db.items) do itemIndex[i.id]=i end; indexedDB=db end
 return itemIndex[id]
end
function B.id(link) return type(link)=='number' and link or type(link)=='string' and tonumber(link:match('item:(%d+)')) or nil end
