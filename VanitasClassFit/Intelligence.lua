-- VCF Intelligence 2.0: independent heuristic coefficients, not simulation outputs.
-- Source and assumptions: INTELLIGENCE.md. Canonical secondary units: one percentage point.
VCF_Intelligence = {}
local E=VCF_Intelligence
E.version=VCF_IntelligenceProfiles.version
E.keys={'str','agi','sta','int','spi','ap','sp','heal','crit','hit','haste','defense','dodge','parry','block','mp5','armor','rap','expertise','arp','feralap','blockValue','sd','fire','frost','nature','shadow','arcane','holy','spellpen','physcrit','physhit'}
local function clamp(v,a,b) return math.max(a,math.min(b,v)) end
-- Priorities calibrated qualitatively against Forever sources, no copied simulator weights.
-- Separate coefficients for each role; all profiles remain heuristic.
local roleWeights=VCF_IntelligenceProfiles.roles
local overrides=VCF_IntelligenceProfiles.overrides
function E.profile(p)
 local w={}; for k,v in pairs(roleWeights[p.role] or {}) do w[k]=v end
 for k,v in pairs((overrides[p.class] or {})[p.spec] or {}) do w[k]=v end
 w.sd=p.role=='heal' and .10 or (w.sp or 0)
 local schools={MAGE={[1]={arcane=1,fire=.2,frost=.2},[2]={fire=1,arcane=.15},[3]={frost=1,arcane=.15}},WARLOCK={[1]={shadow=1,fire=.2},[2]={shadow=.85,fire=.6},[3]={fire=1,shadow=.75}},PRIEST={[3]={shadow=1}},SHAMAN={[1]={nature=1,fire=.3},[2]={nature=.8,fire=.3}},DRUID={[1]={arcane=.85,nature=1}},PALADIN={[2]={holy=1},[3]={holy=1}}}
 for _,k in ipairs({'arcane','fire','frost','shadow','nature','holy'}) do w[k]=(w.sd or 0)*(((schools[p.class] or {})[p.spec] or {})[k] or 0) end
 w.physcrit=(p.role=='melee' or p.role=='ranged' or p.role=='tank') and (w.crit or 0) or 0
 w.physhit=(p.role=='melee' or p.role=='ranged' or p.role=='tank') and (w.hit or 0) or 0
 w.spellpen=(p.role=='caster' or (p.role=='melee' and (p.class=='SHAMAN' or p.class=='PALADIN'))) and .15 or 0
 return w
end
function E.weight(p,k,level,mode)
 local w=p.w[k] or 0; level=clamp(tonumber(level) or 60,1,60); mode=mode or 'auto'
 if mode=='auto' then mode=level<60 and 'leveling' or 'raid' end
 if k=='hit' or k=='crit' or k=='haste' or k=='expertise' or k=='arp' or k=='dodge' or k=='parry' or k=='block' or k=='physcrit' or k=='physhit' then w=w*math.max(.25,level/60) end
 if mode=='leveling' or mode=='farm' then
  if p.role=='heal' and k=='sd' then w=mode=='farm' and .85 or .45 end
  if k=='sta' then w=w*(mode=='farm' and 1.35 or 1.5) end
  if k=='int' or k=='spi' or k=='mp5' then w=w*1.35 end
  if k=='hit' or k=='physhit' or k=='expertise' then w=w*.7 end
 elseif mode=='pvp' then
  if k=='sta' then w=w*2.7 end
  if k=='armor' or k=='dodge' then w=w*1.25 end
  if k=='hit' or k=='physhit' or k=='expertise' then w=w*.6 end
  if k=='spellpen' then w=w*6 end
 elseif mode=='dungeon' then
  if k=='sta' or k=='mp5' then w=w*1.2 end
 end
 return w
end
-- Comparison with current gear: cap only on verified percent input and explicit context.
function E.hitDelta(current,delta,cap,dual)
 if type(current)~='number' or type(delta)~='number' or type(cap)~='number' then return delta end
 local function useful(x) return math.min(cap,math.max(0,x))+(dual and .25*math.max(0,math.min(27,x)-cap) or 0) end
 return useful(current+delta)-useful(current)
end
function E.hitCap(p,level,mode,manual)
 if type(manual)=='number' then return manual end
 if level<60 or (mode~='raid' and mode~='auto') or p.role=='heal' then return nil end
 -- Hybrids retain spell-hit benefit beyond physical cap; no automatic hard cap.
 if (p.class=='SHAMAN' and p.spec==2) or (p.class=='PALADIN' and p.role~='heal') then return nil end
 return p.role=='caster' and 17 or 8
end
-- Rank by relative share of useful item attributes and the actual weapon role.
-- Normalize each stat by its best profile coefficient, but use comparable stat budgets.
local budget={crit=18,physcrit=18,hit=20,physhit=20,haste=17,expertise=18,arp=15,dodge=20,parry=20,block=10,armor=.025,mp5=1.8,defense=1.7,blockValue=.65}
function E.attributeScore(stats,p,level,mode,maxima,armorRelevant)
 local useful,total,parts=0,0,{}
 for _,k in ipairs(E.keys) do
  local n=stats[k] or 0; local m=maxima[k] or 0
  if n~=0 and m>0 and (k~='armor' or armorRelevant) then
   local b=math.abs(n)*(budget[k] or 1); local affinity=E.weight(p,k,level,mode)/m
   local v=b*affinity*(n<0 and -1 or 1); useful=useful+v; total=total+b
   if v>0 then parts[#parts+1]={k=k,v=v} end
  end
 end
 return useful,total,parts
end
function E.thresholdDelta(current,delta,cap,residual)
 if type(current)~='number' or type(delta)~='number' or type(cap)~='number' then return delta end
 local function value(x) return math.min(x,cap)+(residual or 0)*math.max(0,x-cap) end
 return value(current+delta)-value(current)
end
function E.weaponRole(p,sub,slot,level,orientation,speed)
 local ranged=sub==2 or sub==3 or sub==16 or sub==18
 local wand=sub==19
 local two=slot=='INVTYPE_2HWEAPON'
 if ranged then return p.class=='HUNTER' and 1 or .05,'ranged' end
 if wand then return (p.role=='caster' or p.role=='heal') and (level<40 and .95 or .65) or 0,'wand' end
 if p.role=='ranged' or p.role=='heal' or p.role=='caster' or p.class=='DRUID' then return 0,'statstick' end
 if orientation=='magic' and not (p.class=='PALADIN' or p.class=='SHAMAN') then return .08,'statstick' end
 local fit,reason=VCFWeaponFit.evaluate(p,{sub=sub,slot=slot,speed=speed},level)
 local v=clamp(fit/.6,0,1)
 if p.class=='SHAMAN' then if sub==15 then v=v*.48 elseif not two then v=v*.65 end end
 if p.class=='PALADIN' and p.spec==3 and not two then v=v*.48 end
 if p.class=='WARRIOR' and p.spec==1 and not two then v=v*.65 end
 if p.class=='WARRIOR' and p.spec==2 and two then v=v*.68 end
 if p.role=='tank' and two then v=v*.2 end
 return v,reason
end
function E.weaponPoints(p,item,level,mode,slot)
 if not item.dps or item.dps<=0 then return 0 end
 local affinity=E.weaponRole(p,item.sub,item.slot,level,item.orientation,item.speed)
 if p.role=='ranged' and slot==18 and item.sub~=19 then return item.dps*14 end
 if item.sub==19 and slot==18 then return item.dps*affinity*(level<40 and 4 or 1.2) end
 if slot==16 or slot==17 then return item.dps*affinity*(slot==16 and 7 or 3.5) end
 return 0
end
function E.confidence(record,spec)
 if not record or record.unknown or record.effects and #record.effects>0 or record.restricted or record.statSource=='tooltip' or record.stats.hitRatingUnknown or record.stats.secondaryUnknown or (record.ic==2 and not record.dps) then return 'low' end
 -- Even exact stats do not make heuristic coefficients a calibrated prediction.
 return spec and 'medium' or 'low'
end
