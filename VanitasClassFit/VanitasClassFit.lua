local de = GetLocale() == 'deDE'
local function L(a,b) return de and a or b end
local profiles = {}
-- Profiles are backed by the common Intelligence module, not simulation results.
local E=VCF_Intelligence
local keys=E.keys
local function mode() return VanitasClassFitDB and VanitasClassFitDB.intelligenceMode or "auto" end
local function P(c,d,e,role)
 local spec=1; for _,p in ipairs(profiles) do if p.class==c then spec=spec+1 end end
 local p={class=c,name=L(d,e),role=role,spec=spec}; p.w=E.profile(p); profiles[#profiles+1]=p
end
P('WARRIOR','Waffen','Arms','melee')
P('WARRIOR','Furor','Fury','melee')
P('WARRIOR','Schutz','Protection','tank')
P('PALADIN','Heilig','Holy','heal')
P('PALADIN','Schutz','Protection','tank')
P('PALADIN','Vergeltung','Retribution','melee')
P('HUNTER','Tierherrschaft','Beast Mastery','ranged')
P('HUNTER','Treffsicherheit','Marksmanship','ranged')
P('HUNTER','Überleben','Survival','ranged')
P('ROGUE','Meucheln','Assassination','melee')
P('ROGUE','Kampf','Combat','melee')
P('ROGUE','Täuschung','Subtlety','melee')
P('PRIEST','Disziplin','Discipline','heal')
P('PRIEST','Heilig','Holy','heal')
P('PRIEST','Schatten','Shadow','caster')
P('SHAMAN','Elementar','Elemental','caster')
P('SHAMAN','Verstärkung','Enhancement','melee')
P('SHAMAN','Wiederherstellung','Restoration','heal')
P('MAGE','Arkan','Arcane','caster')
P('MAGE','Feuer','Fire','caster')
P('MAGE','Frost','Frost','caster')
P('WARLOCK','Gebrechen','Affliction','caster')
P('WARLOCK','Dämonologie','Demonology','caster')
P('WARLOCK','Zerstörung','Destruction','caster')
P('DRUID','Gleichgewicht','Balance','caster')
P('DRUID','Wilder Kampf','Feral','melee')
P('DRUID','Wiederherstellung','Restoration','heal')
-- Additional bear role within Feral.
P('DRUID','Wilder Kampf (Bär)','Feral (Bear)','tank')
local armor={WARRIOR=4,PALADIN=4,HUNTER=3,ROGUE=2,PRIEST=1,SHAMAN=3,MAGE=1,WARLOCK=1,DRUID=2}
local weapons={WARRIOR='0 1 2 3 4 5 6 7 8 10 13 15 16 18',PALADIN='0 1 4 5 6 7 8',HUNTER='0 1 2 3 6 7 8 10 13 15 16 18',ROGUE='0 2 3 4 7 13 15 16 18',PRIEST='4 10 15 19',SHAMAN='0 1 4 5 10 13 15',MAGE='7 10 15 19',WARLOCK='7 10 15 19',DRUID='4 5 10 13 15'}
local shields={WARRIOR=true,PALADIN=true,SHAMAN=true}
local names={WARRIOR='Krieger',PALADIN='Paladin',HUNTER='Jäger',ROGUE='Schurke',PRIEST='Priester',SHAMAN='Schamane',MAGE='Magier',WARLOCK='Hexenmeister',DRUID='Druide'}
local aliases={str={'stärke','strength'},agi={'beweglichkeit','agility'},sta={'ausdauer','stamina'},int={'intelligenz','intellect'},spi={'willenskraft','spirit'},ap={'angriffskraft','attack power'},rap={'distanzangriffskraft','fernkampfangriffskraft','ranged attack power'},sp={'zaubermacht','spell power'},sd={'zauberschaden','spell damage'},heal={'heilung','healing','healing power','heilzaubermacht'},crit={'kritische trefferwertung','kritische trefferchance','kritischer treffer','kritische treffer','critical strike rating','critical strike chance','critical strike','crit rating','crit chance','crit'},hit={'trefferwertung','trefferchance','hit rating','hit chance','hit'},haste={'tempowertung','tempo','haste rating','haste'},defense={'verteidigung','verteidigungswertung','defense','defense rating','defense skill'},dodge={'ausweichen','ausweichwertung','ausweichchance','dodge','dodge rating','dodge chance'},parry={'parieren','parierwertung','parierchance','parry','parry rating','parry chance'},block={'blockwertung','block chance','block rating','blockchance'},blockValue={'blockwert','block value'},expertise={'waffenkunde','waffenkundewertung','expertise','expertise rating'},arp={'rüstungsdurchschlag','rüstungsdurchschlagwertung','armor penetration','armor penetration rating'},feralap={'feral attack power'},mp5={'mana pro 5 sekunden','mana every 5 sec','mana every 5 seconds','mana per 5 sec','mana per 5 seconds','mp5'},armor={'rüstung','armor','bonus armor'},fire={'feuerschaden','fire spell damage','fire damage'},frost={'frostschaden','frost spell damage','frost damage'},nature={'naturschaden','nature spell damage','nature damage'},shadow={'schattenschaden','shadow spell damage','shadow damage'},arcane={'arkanschaden','arcane spell damage','arcane damage'},holy={'heiligschaden','holy spell damage','holy damage'},spellpen={'zauberdurchschlag','spell penetration'}}
local function clean(s) return (s or ''):gsub('|c%x%x%x%x%x%x%x%x',''):gsub('|r',''):gsub('Ä','ä'):gsub('Ö','ö'):gsub('Ü','ü'):lower() end
local secondary={physcrit=true,physhit=true,hit=true,crit=true,haste=true,dodge=true,parry=true,block=true,expertise=true,arp=true}
local ratingScale={physcrit=14,physhit=10,hit=10,crit=14,haste=10,dodge=12,parry=15,block=5,expertise=10,arp=10}
local byAlias={}; for k,words in pairs(aliases) do for _,word in ipairs(words) do byAlias[word]=k end end
local function trim(s) return (s:gsub('^%s+',''):gsub('%s+$',''):gsub('[%.!]$','')) end
local function number(s) return tonumber(((s or ''):gsub(',','.'))) end
local function readStats(lines)
 local stats={}
 local function add(k,n,pct)
  if not k or not n or n==0 then return end
  if secondary[k] and not pct then n=n/ratingScale[k] end
  stats[k]=(stats[k] or 0)+n
 end
 for _,line in ipairs(lines or {}) do
  local s=trim(clean(line.leftText or ''))
  local raw=s:gsub('^equip:%s*',''):gsub('^anlegen:%s*','')
  local n,pct,label=raw:match('^([+-]?[%d]+[.,]?%d*)(%%?)%s+(.+)$')
  if not n then label,n,pct=raw:match('^(.+)%s+([+-][%d]+[.,]?%d*)(%%?)$') end
  local k=label and byAlias[trim(label)]
  if k then add(k,number(n),pct=='%')
  else
   -- These are passive global attributes only; conditional/ability/target-specific lines are unscored.
   local forbidden=raw:find('chance on hit',1,true) or raw:find('chance bei treffer',1,true) or raw:find('^use:') or raw:find('^benutzen:') or raw:find('against ',1,true) or raw:find('gegen ',1,true) or raw:find('against you',1,true) or raw:find('your pet',1,true) or raw:find('eures begleiters',1,true) or raw:find('when ',1,true) or raw:find('while ',1,true) or raw:find('wenn ',1,true) or raw:find('solange ',1,true) or raw:find('proc',1,true) or raw:find('chance to trigger',1,true) or raw:find('for %d+ sec') or raw:find('für %d+ sek') or raw:find('reduces ',1,true) or raw:find('verringert ',1,true)
   if not forbidden then
    local h,d=raw:match('^increases healing done by spells and effects by up to (%d+) and damage done by spells and effects by up to (%d+)$')
    if not h then h,d=raw:match('^erhöht durch zauber und effekte verursachte heilung um bis zu (%d+) und schaden um bis zu (%d+)$') end
    if h and d then add('heal',number(h)); add('sd',number(d))
    else
     local value=raw:match('^increases damage and healing done by magical spells and effects by up to ([%d.,]+)$') or raw:match('^increases damage and healing done by spells and effects by up to ([%d.,]+)$') or raw:match('^erhöht durch zauber und effekte verursachten schaden und heilung um bis zu ([%d.,]+)$') or raw:match('^erhöht durch magische zauber und effekte verursachten schaden und heilung um bis zu ([%d.,]+)$')
     if value then add('sp',number(value))
     else
      local patterns={
       {'hit','^improves your chance to hit by ([%d.,]+)%%$'},{'hit','^increases your chance to hit by ([%d.,]+)%%$'},{'hit','^erhöht eure trefferchance um ([%d.,]+)%%$'},{'hit','^erhöht eure chance zu treffen um ([%d.,]+)%%$'},
       {'physcrit','^improves your chance to get a critical strike with melee and ranged attacks by ([%d.,]+)%%$'},{'physhit','^improves your chance to hit with melee and ranged attacks by ([%d.,]+)%%$'},{'crit','^improves your chance to get a critical strike by ([%d.,]+)%%$'},{'crit','^increases your chance to get a critical strike by ([%d.,]+)%%$'},{'crit','^erhöht eure kritische trefferchance um ([%d.,]+)%%$'},
       {'dodge','^increases your chance to dodge by ([%d.,]+)%%$'},{'parry','^increases your chance to parry by ([%d.,]+)%%$'},{'block','^increases your chance to block by ([%d.,]+)%%$'},
       {'sd','^increases damage done by magical spells and effects by up to ([%d.,]+)$'},{'heal','^increases healing done by spells and effects by up to ([%d.,]+)$'},
       {'mp5','^restores ([%d.,]+) mana per 5 sec$'},{'mp5','^restores ([%d.,]+) mana every 5 sec$'},{'mp5','^stellt alle 5 sekunden ([%d.,]+) mana wieder her$'},
      }
      local matched=false
      for _,v in ipairs(patterns) do local x=raw:match(v[2]); if x then add(v[1],number(x),secondary[v[1]]); matched=true; break end end
      if not matched then
       local stat,num,percent=raw:match('^increases (.-) by ([%d.,]+)(%%?)$')
       if not stat then stat,num,percent=raw:match('^erhöht (.-) um ([%d.,]+)(%%?)$') end
       if stat then stat=stat:gsub('^your ',''):gsub('^eure[nms]? ',''); add(byAlias[stat],number(num),percent=='%') end
      end
     end
    end
   end
  end
 end
 return stats
end
-- Structured stats take precedence over localized tooltip text, never sum both.
local apiKeys={ITEM_MOD_STRENGTH_SHORT='str',ITEM_MOD_AGILITY_SHORT='agi',ITEM_MOD_STAMINA_SHORT='sta',ITEM_MOD_INTELLECT_SHORT='int',ITEM_MOD_SPIRIT_SHORT='spi',ITEM_MOD_ATTACK_POWER_SHORT='ap',ITEM_MOD_RANGED_ATTACK_POWER_SHORT='rap',ITEM_MOD_SPELL_POWER_SHORT='sp',ITEM_MOD_SPELL_DAMAGE_DONE_SHORT='sd',ITEM_MOD_HEALING_DONE_SHORT='heal',ITEM_MOD_CRIT_RATING_SHORT='crit',ITEM_MOD_HIT_RATING_SHORT='hit',ITEM_MOD_HASTE_RATING_SHORT='haste',ITEM_MOD_DEFENSE_SKILL_RATING_SHORT='defense',ITEM_MOD_DODGE_RATING_SHORT='dodge',ITEM_MOD_PARRY_RATING_SHORT='parry',ITEM_MOD_BLOCK_RATING_SHORT='block',ITEM_MOD_MANA_REGENERATION_SHORT='mp5',ITEM_MOD_EXPERTISE_RATING_SHORT='expertise',ITEM_MOD_ARMOR_PENETRATION_RATING_SHORT='arp',ITEM_MOD_BLOCK_VALUE_SHORT='blockValue',ITEM_MOD_FERAL_ATTACK_POWER_SHORT='feralap',ITEM_MOD_SPELL_PENETRATION_SHORT='spellpen',ITEM_MOD_FIRE_DAMAGE_SHORT='fire',ITEM_MOD_FROST_DAMAGE_SHORT='frost',ITEM_MOD_NATURE_DAMAGE_SHORT='nature',ITEM_MOD_SHADOW_DAMAGE_SHORT='shadow',ITEM_MOD_ARCANE_DAMAGE_SHORT='arcane',ITEM_MOD_HOLY_DAMAGE_SHORT='holy',ITEM_MOD_EXTRA_ARMOR_SHORT='armor',RESISTANCE0_NAME='armor'}
local function itemStats(link,lines)
 local stats=readStats(lines); local source='tooltip'
 local api=C_Item and C_Item.GetItemStats or GetItemStats
 if type(api)=='function' then
  local ok,raw=pcall(api,type(link)=='number' and ('item:'..link) or link)
  if ok and type(raw)=='table' then
   local mapped={}
   for k,v in pairs(raw) do local dest=apiKeys[k]; if dest and type(v)=='number' and not (issecretvalue and issecretvalue(v)) then mapped[dest]=math.max(mapped[dest] or v,v) end end
   if next(mapped) then
    -- Spell power may be exposed through two legacy API keys; use a single combined stat.
    if stats.sp or mapped.sp then
     local shared=stats.sp or mapped.sp; mapped.sp=shared
     if mapped.sd==shared and not stats.sd then mapped.sd=nil end
     if mapped.heal==shared and not stats.heal then mapped.heal=nil end
    elseif mapped.sd and mapped.heal and mapped.sd==mapped.heal and not stats.sd and not stats.heal then mapped.sp=mapped.sd; mapped.sd=nil; mapped.heal=nil end
    for k,v in pairs(mapped) do
     if not secondary[k] then stats[k]=v
     elseif (k=='crit' and stats.physcrit) or (k=='hit' and stats.physhit) then -- explicit school/type restriction wins
     elseif stats[k]==nil then stats[k]=v/ratingScale[k]
     elseif math.abs(stats[k]-v/ratingScale[k])>.11 and math.abs(stats[k]-v)>.11 then stats.secondaryUnknown=1; if k=='hit' then stats.hitRatingUnknown=1 end end
    end
    source='API + tooltip'
   end
  end
 end
 if stats.heal and not stats.sd and not stats.sp then stats.sd=stats.heal/3 end
 return stats,source
end
local function orientation(st)
 local magic=(st.int or 0)+(st.spi or 0)+(st.sp or 0)+(st.sd or 0)+(st.heal or 0)+(st.fire or 0)+(st.frost or 0)+(st.nature or 0)+(st.shadow or 0)+(st.arcane or 0)+(st.holy or 0)+(st.mp5 or 0)*2
 local physical=(st.str or 0)+(st.agi or 0)+(st.ap or 0)*.5+(st.rap or 0)*.5
 local tank=(st.defense or 0)+10*((st.dodge or 0)+(st.parry or 0)+(st.block or 0))+(st.blockValue or 0)*.5
 if magic>0 and magic>=2*physical and magic>tank then return 'magic' end
 if tank>0 and tank>=magic+physical then return 'tank' end
 if physical>0 and physical>=2*magic then return 'physical' end
 return 'mixed'
end
local function orientationLabel(o)
 return ({magic=L('Zauber / Heilung','Caster / healing'),physical=L('Physischer Kampf','Physical combat'),tank=L('Tank','Tank'),mixed=L('Gemischt / neutral','Mixed / neutral')})[o]
end
local function roleFactor(p,o)
 if o=='magic' and p.role~='heal' and p.role~='caster' then if p.class=='PALADIN' or (p.class=='SHAMAN' and p.spec==2) then return .8 end; return p.role=='ranged' and .45 or .35 end
 if o=='physical' and (p.role=='heal' or p.role=='caster') then return .35 end
 return 1
end
local function adjustedWeight(p,k,level)
 local w=p.w[k] or 0
 if level<40 and (p.role=='caster' or p.role=='heal') and (k=='int' or k=='spi') then w=w*1.2 end
 return w
end
local function eligible(p,ic,sub,slot,level,required)
 if required and next(required) and not required[p.class] then return false end
 if ic==4 then
  if slot=='INVTYPE_CLOAK' then return true end
  if sub>=1 and sub<=4 then
   local max=armor[p.class]; if (p.class=='HUNTER' or p.class=='SHAMAN' or p.class=='WARRIOR' or p.class=='PALADIN') and level<40 then max=max-1 end
   if sub>max then return false end
  elseif sub==6 then if not shields[p.class] then return false end
  elseif sub==7 then return p.class=='PALADIN'
  elseif sub==8 then return p.class=='DRUID'
  elseif sub==9 then return p.class=='SHAMAN' end
 elseif ic==2 then
  if not (' '..(weapons[p.class] or '')..' '):find(' '..sub..' ',1,true) then return false end
 end
 return true
end
local function rank(stats,ic,sub,slot,level,required,dps,speed,onlyClass,onlySpec,actualProfile)
 local result,best={},{}; local o=orientation(stats); local maxima={}; local m=mode()
 for _,p in ipairs(profiles) do for _,k in ipairs(keys) do maxima[k]=math.max(maxima[k] or 0,E.weight(p,k,level,m)) end end
 for _,p in ipairs(actualProfile and {actualProfile} or profiles) do
  if eligible(p,ic,sub,slot,level,required) and (not onlyClass or p.class==onlyClass) and (not onlySpec or p.spec==onlySpec or (p.class=='DRUID' and onlySpec==2 and p.spec==4)) then
   local hasNonArmor=false; for _,k in ipairs(keys) do if k~='armor' and (stats[k] or 0)>0 then hasNonArmor=true; break end end
   local armorRelevant=ic==4 and (sub==6 or (stats.defense or 0)>0 or (stats.dodge or 0)>0 or (stats.parry or 0)>0 or (stats.block or 0)>0 or not hasNonArmor)
   local score,total,contributions=E.attributeScore(stats,p,level,m,maxima,armorRelevant)
   local weaponReason
   if ic==2 then
    local affinity; affinity,weaponReason=E.weaponRole(p,sub,slot,level,o,speed)
    if dps and dps>0 then
     local ranged=sub==2 or sub==3 or sub==16 or sub==18 or sub==19
     local v=dps*(ranged and 5 or 2.2)
     -- A caster stat stick's irrelevant melee DPS must not drown its magic stats.
     if not ranged and o=='magic' then v=v*.12 end
     total=total+v; score=score+v*affinity
    end
   end
   if total>0 then
    score=score/total*roleFactor(p,o)
    if ic==4 and sub>=1 and sub<=4 and slot~='INVTYPE_CLOAK' then
     local max=armor[p.class]; if level<40 and max>=3 then max=max-1 end
     if sub<max then score=score*(p.role=='tank' and .6 or (p.role=='heal' or p.role=='caster') and .97 or .85) end
    end
    score=math.max(0,math.min(1,score)); table.sort(contributions,function(a,b) return a.v>b.v end)
    if not best[p.class] or score>best[p.class].score then best[p.class]={p=p,score=score,contributions=contributions,weaponReason=weaponReason} end
   end
  end
 end
 for _,r in pairs(best) do result[#result+1]=r end
 table.sort(result,function(a,b) if a.score==b.score then return a.p.class<b.p.class end return a.score>b.score end)
 return result
end
local statNames={sd=L('Zauberschaden','Spell damage'),expertise=L('Waffenkunde','Expertise'),arp=L('Rüstungsdurchschlag','Armor penetration'),blockValue=L('Blockwert','Block value'),physcrit=L('Physischer Krit','Physical crit'),physhit=L('Physischer Treffer','Physical hit'),spellpen=L('Zauberdurchschlag','Spell penetration'),feralap=L('Gestalt-AP','Feral AP'),fire=L('Feuer','Fire'),frost=L('Frost','Frost'),nature=L('Natur','Nature'),shadow=L('Schatten','Shadow'),arcane=L('Arkan','Arcane'),holy=L('Heilig','Holy'),str=L('Stärke','Strength'),agi=L('Beweglichkeit','Agility'),sta=L('Ausdauer','Stamina'),int=L('Intelligenz','Intellect'),spi=L('Willenskraft','Spirit'),ap=L('Angriffskraft','Attack power'),rap=L('Distanzangriffskraft','Ranged AP'),sp=L('Zaubermacht','Spell power'),heal=L('Heilung','Healing'),mp5='MP5',crit=L('Krit','Crit'),hit=L('Treffer','Hit'),haste=L('Tempo','Haste'),defense=L('Verteidigung','Defense'),dodge=L('Ausweichen','Dodge'),parry=L('Parieren','Parry'),block=L('Blocken','Block'),armor=L('Rüstung','Armor')}
-- Equipment comparison: simulate slot replacements and set thresholds, never equip items.
local slotMap={INVTYPE_HEAD={1},INVTYPE_NECK={2},INVTYPE_SHOULDER={3},INVTYPE_CHEST={5},INVTYPE_ROBE={5},INVTYPE_WAIST={6},INVTYPE_LEGS={7},INVTYPE_FEET={8},INVTYPE_WRIST={9},INVTYPE_HAND={10},INVTYPE_FINGER={11,12},INVTYPE_TRINKET={13,14},INVTYPE_CLOAK={15},INVTYPE_WEAPON={16,17},INVTYPE_WEAPONMAINHAND={16},INVTYPE_WEAPONOFFHAND={17},INVTYPE_2HWEAPON={16},INVTYPE_SHIELD={17},INVTYPE_HOLDABLE={17},INVTYPE_RANGED={18},INVTYPE_RANGEDRIGHT={18},INVTYPE_THROWN={18},INVTYPE_RELIC={18}}
local function bonusParts(s)
 local n,t=s:match('^%s*%((%d+)%)%s*[Ss]et%s*:%s*(.+)')
 if not n then n,t=s:match('^%s*%((%d+)%)%s*[Ss]etbonus%s*:%s*(.+)') end
 if not n then n,t=s:match('^%s*(%d+)%s*%-%s*[Tt]eile%s*:%s*(.+)') end
 if not n then n,t=s:match('^%s*(%d+)%s*[Pp]iece%s*:%s*(.+)') end
 return tonumber(n),t
end
local function itemRecord(link,lines)
 local _,_,_,_,_,_,_,_,slot,_,_,ic,sub,_,_,setID=C_Item.GetItemInfo(link)
 if not slot or not ic or not sub or not lines or #lines==0 then return nil end
 local base, bonuses, setName={}, {}, nil
 local effects={}; local inSet=false; local unknown=false; local required=nil; local unique=false; local restricted=false
 for i,line in ipairs(lines) do
  local raw=(line.leftText or ''):gsub('|c%x%x%x%x%x%x%x%x',''):gsub('|r','')
  local s=clean(raw)
  if s:find('unique%-equipped') or s:find('einzigartig anlegbar',1,true) or s:find('einzigartig angelegt',1,true) then unique=true end
  if (s:find('^requires ') and not s:find('^requires level')) or (s:find('^erfordert ') and not s:find('^erfordert stufe')) then restricted=true end
  local name=raw:match('^%s*(.-)%s*%(%d+/%d+%)%s*$')
  local n,t=bonusParts(raw)
  if name and name~='' then setName=name; inSet=true
  elseif n then inSet=true; bonuses[n]=t
  elseif not inSet then
   if s:find('^klassen:') or s:find('^classes:') then
    required={}; for c,nm in pairs(names) do if s:find(clean(nm),1,true) or s:find(c:lower(),1,true) then required[c]=true end end
   end
   if i>1 then base[#base+1]=line end
   if s:find('chance on hit',1,true) or s:find('chance bei treffer',1,true) or s:find('^use:') or s:find('^benutzen:') or s:find('^equip:') or s:find('^anlegen:') then
    local effect=VCF_ItemEffects.parse(raw); if effect then effects[#effects+1]=effect
    elseif not next(readStats({line})) or s:find('chance on hit',1,true) or s:find('chance bei treffer',1,true) or s:find('^use:') or s:find('^benutzen:') then unknown=true end
   end
  end
 end
 local dps, speed, pendingSpeed
 for _,line in ipairs(base) do
  local s=clean(line.leftText or '')
  local right=clean(line.rightText or '')
  local sp=(right..' '..s):match('tempo%s*([%d]+[.,]?%d*)') or (right..' '..s):match('speed%s*([%d]+[.,]?%d*)')
  if not sp and pendingSpeed then sp=right:match('^%s*([%d]+[.,]?%d*)%s*$') or s:match('^%s*([%d]+[.,]?%d*)%s*$') end
  pendingSpeed=(right:match('^%s*tempo%s*$') or right:match('^%s*speed%s*$') or s:match('^%s*tempo%s*$') or s:match('^%s*speed%s*$')) and true or false
  if sp then speed=tonumber((sp:gsub(',','.'))) end
  local v=s:match('([%d]+[.,]?%d*)%s*schaden pro sekunde') or s:match('([%d]+[.,]?%d*)%s*damage per second')
  if v then dps=tonumber((v:gsub(',','.'))) end
 end
 local stats,statSource=itemStats(link,base)
 local id=C_Item.GetItemInfoInstant(link); local effectNote=VCF_ItemEffects.note(id,de)
 local effectStats=VCF_ItemEffects.stats(effects,VanitasClassFitDB and VanitasClassFitDB.fight)
 local fitStats={}; for k,v in pairs(stats) do fitStats[k]=v end; for k,v in pairs(effectStats) do fitStats[k]=(fitStats[k] or 0)+v end
 if required and not next(required) then restricted=true end
 return {link=link,slot=slot,ic=ic,sub=sub,stats=stats,fitStats=fitStats,effects=effects,effectStats=effectStats,effectNote=effectNote,statSource=statSource,orientation=orientation(fitStats),set=(setID and setID>0 and 'id:'..setID) or (setName and 'name:'..setName),setName=setName,bonuses=bonuses,unknown=unknown,required=required,dps=dps,speed=speed,unique=unique,restricted=restricted}
end
-- Shared, cached class-fit adapter for the read-only Loot Inspector.
-- Scores mean item/class suitability, NOT an equipment upgrade or loot entitlement.
VCF_API = VCF_API or {}
local inspectorStatLabels={str=L('Stärke','Strength'),agi=L('Beweglichkeit','Agility'),int=L('Intelligenz','Intellect'),spi=L('Willenskraft','Spirit'),sta=L('Ausdauer','Stamina'),ap=L('Angriffskraft','Attack power'),rap=L('Fernkampfangriffskraft','Ranged AP'),sp=L('Zaubermacht','Spell power'),heal=L('Heilung','Healing'),crit=L('Kritisch','Critical strike'),hit=L('Treffer','Hit'),haste=L('Tempo','Haste'),defense=L('Verteidigung','Defense'),dodge=L('Ausweichen','Dodge'),parry=L('Parieren','Parry'),block=L('Block','Block'),mp5='MP5',armor=L('Rüstung','Armor')}
local inspectorFitCache,inspectorFitCount={},0
function VCF_API.evaluateClass(link,class,level,spec)
 if not link or not class or not armor[class] then return {status='unknown'} end
 if type(spec)~='number' or spec<1 or spec>(class=='DRUID' and 4 or 3) or spec%1~=0 then spec=nil end
 local _,_,_,slot,_,ic,sub=C_Item.GetItemInfoInstant(link)
 if not slot or not ic or not sub then return {status='unknown'} end
 if ic~=2 and ic~=4 then return {status='notgear'} end
 if slot=='' or slot=='INVTYPE_NON_EQUIP_IGNORE' then return {status='notgear'} end
 local safeLevel=math.max(1,tonumber(level) or tonumber(UnitLevel('player')) or 60)
 local cacheKey=tostring(link)..'/'..class..'/'..safeLevel..'/'..tostring(spec or 0)..'/'..mode()..'/'..tostring(VanitasClassFitDB and VanitasClassFitDB.fight or 60)
 local cached=inspectorFitCache[cacheKey]; if cached and GetTime()-cached.time<10 then return cached.result end
 local data=C_TooltipInfo and C_TooltipInfo.GetHyperlink and C_TooltipInfo.GetHyperlink(link)
 local lines=data and data.lines
 if not lines or #lines==0 then return {status='unknown'} end
 local record=itemRecord(link,lines)
 local required=record and record.required
 local _,_,_,_,minLevel=C_Item.GetItemInfo(link)
 local allowed=false; local currentAllowed=false; local evaluationLevel=math.max(safeLevel,minLevel or safeLevel)
 if ic==4 and safeLevel<40 and ((sub==3 and (class=='HUNTER' or class=='SHAMAN')) or (sub==4 and (class=='WARRIOR' or class=='PALADIN'))) then evaluationLevel=math.max(evaluationLevel,40) end
 for _,profile in ipairs(profiles) do
  if profile.class==class then if eligible(profile,ic,sub,slot,safeLevel,required) then currentAllowed=true end; if eligible(profile,ic,sub,slot,evaluationLevel,required) then allowed=true end end
 end
 local result
 if not allowed then
  result={status='unusable',score=0,reason=L('Klasse kann diese Ausrüstungsart nicht nutzen','Class cannot use this equipment type')}
 elseif not record then
  result={status='unknown'}
 elseif not next(record.fitStats) and not record.dps then
  result={status='unknown'}
 else
  local classRows=rank(record.fitStats,ic,sub,slot,evaluationLevel,required,record.dps,record.speed,class,nil)
  local rows=spec and rank(record.fitStats,ic,sub,slot,evaluationLevel,required,record.dps,record.speed,class,spec) or classRows
  local best
  for _,row in ipairs(rows) do if row.p.class==class then best=row; break end end
  if best then
   local reasons={}
   for i=1,math.min(2,#best.contributions) do reasons[#reasons+1]=inspectorStatLabels[best.contributions[i].k] or best.contributions[i].k end
   result={status='fit',score=math.floor(math.max(0,math.min(1,best.score))*100+.5),reason=table.concat(reasons,', '),profile=best.p.name,specialized=spec~=nil,confidence=E.confidence(record,spec and not (class=='DRUID' and spec==2)),future=not currentAllowed or (minLevel and minLevel>safeLevel) or false,classScore=classRows[1] and math.floor(classRows[1].score*100+.5) or nil, specScore=spec and math.floor(best.score*100+.5) or nil}
  else
   result={status='unknown'}
  end
 end
 if inspectorFitCount>=160 then inspectorFitCache={}; inspectorFitCount=0 end
 inspectorFitCache[cacheKey]={result=result,time=GetTime()}; inspectorFitCount=inspectorFitCount+1
 return result
end
-- Read-only Forever trait adapter. No talent purchases or configuration writes.
local function safe(fn,...)
 if type(fn)~='function' then return nil end
 local ok,a,b,c,d,e,f,g,h=pcall(fn,...); if ok then
  if issecretvalue then if issecretvalue(a) then a=nil end; if issecretvalue(b) then b=nil end; if issecretvalue(c) then c=nil end; if issecretvalue(d) then d=nil end; if issecretvalue(e) then e=nil end; if issecretvalue(f) then f=nil end; if issecretvalue(g) then g=nil end; if issecretvalue(h) then h=nil end end
  return a,b,c,d,e,f,g,h
 end
end
local talentDiagnostic='not read'
local function readTalents()
 local function fail(reason) talentDiagnostic=reason; return nil end
 if not C_Traits or not C_ClassTalents then return fail('Trait API missing') end
 local config=safe(C_ClassTalents.GetActiveConfigID)
 local info=config and safe(C_Traits.GetConfigInfo,config)
 if not info or not info.treeIDs then return fail('Active config unavailable: '..tostring(config)) end
 local points,talents={0,0,0},{}
 local found=false
 for _,tree in ipairs(info.treeIDs) do
  local groups=safe(C_Traits.GetGroupDisplayInfoByTreeID,tree)
  if type(groups)=='table' and #groups==3 then
   table.sort(groups,function(a,b) return (a.orderIndex or 0)<(b.orderIndex or 0) end)
   local map,ids={},{}
   for i,g in ipairs(groups) do ids[i]=g.groupID; map[g.groupID]=i end
   local nodes=safe(C_Traits.GetTreeNodes,tree)
   if type(nodes)~='table' or #nodes==0 then return fail('No tree nodes: '..tree) end
   local unmatched=0
   for _,id in ipairs(nodes) do
    local n=safe(C_Traits.GetNodeInfo,config,id)
    if n then
     local r=n.ranksPurchased or n.activeRank or n.currentRank or 0
     local pane
     for _,g in ipairs(n.groupIDs or {}) do if map[g] then pane=map[g] end end
     if r>0 and pane then
      points[pane]=points[pane]+r
      local entry=n.activeEntry and n.activeEntry.entryID or (n.entryIDs and n.entryIDs[1])
      local e=entry and safe(C_Traits.GetEntryInfo,config,entry)
      local d=e and safe(C_Traits.GetDefinitionInfo,e.definitionID)
      local spell=d and d.spellID
      local name=d and d.overrideName
      if not name or name=='' then name=spell and C_Spell and safe(C_Spell.GetSpellName,spell) end
      talents[#talents+1]={name=name or tostring(spell or id),rank=r,pane=pane,spellID=spell}
     elseif r>0 then unmatched=unmatched+r end
    end
   end
   local currency=safe(C_Traits.GetGroupCurrencyInfo,config,ids)
   local check={0,0,0}
   if type(currency)=='table' then
    for _,g in pairs(currency) do local i=map[g.traitNodeGroupID]; if i then for _,c in ipairs(g.currencyInfos or {}) do check[i]=check[i]+(c.spent or 0) end end end
    if table.concat(check,',')~=table.concat(points,',') then return fail('Group/node points differ: '..table.concat(check,'/')..' vs '..table.concat(points,'/')) end
   end
   talentDiagnostic='config='..config..' tree='..tree..' groups='..table.concat(ids,',')..' unmatched ranks='..unmatched
   found=true; break
  end
 end
 if not found then return fail('No tree with three display groups') end
 return points,talents
end
function VCF_API.talentFocus()
 local ok,points=pcall(readTalents); if not ok or not points then return nil end
 local total=points[1]+points[2]+points[3]; local main=1; local tie=false
 for i=2,3 do if points[i]>points[main] then main=i end end
 for i=1,3 do if i~=main and points[i]==points[main] then tie=true end end
 if total==0 or tie then return nil,total end
 local _,class=UnitClass('player')
 for _,p in ipairs(profiles) do if p.class==class and p.spec==main then return p.name,total,main end end
end
-- Explicit, conservative heuristics for named talents; not verified Forever formulas.
local talentRules={
 HUNTER={['lightning reflexes']={'agi',.03},['blitzartige reflexe']={'agi',.03}},
 MAGE={['arcane mind']={'int',.02},['arkaner geist']={'int',.02}},
 DRUID={['heart of the wild']={'sta',.02},['herz der wildnis']={'sta',.02}}
}
local cacheEpoch,displayEpoch=0,0
local function invalidate() cacheEpoch=cacheEpoch+1; displayEpoch=displayEpoch+1 end
local function selectedProfileRaw()
 local _,class=UnitClass('player'); local list={}
 for _,p in ipairs(profiles) do if p.class==class then list[#list+1]=p end end
 local idx=tonumber(VanitasClassFitDB.profile) or 1
 if not list[idx] then idx=1 end
 local base=list[idx]
 if not base then return nil,list end
 if VanitasClassFitDB.auto==false then return base,list,idx end
 local ok,points,talents=pcall(readTalents)
 if not ok or not points then
  local fallback={class=base.class,spec=base.spec,name=base.name,role=base.role,w=base.w,status=L('Talentdaten nicht verfügbar – manuelles Ersatzprofil','Talent data unavailable – manual fallback')}
  return fallback,list,idx
 end
 local total=points[1]+points[2]+points[3]; local main=1
 for i=2,3 do if points[i]>points[main] then main=i end end
 local tied=false; for i=1,3 do if i~=main and points[i]==points[main] then tied=true end end
 if total==0 or tied then main=idx end
 if class=='DRUID' and main==2 and GetShapeshiftFormID and safe(GetShapeshiftFormID)==5 then main=4 end
 local w={}; for _,k in ipairs(keys) do
  w[k]=(total>0 and list[main] or base).w[k] or 0
 end
 if total==0 then for _,k in ipairs(keys) do w[k]=base.w[k] end end
 local adjustments=0
 for _,t in ipairs(talents) do
  local rule=(talentRules[class] or {})[clean(t.name)]
  if rule then w[rule[1]]=(w[rule[1]] or 0)*(1+rule[2]*t.rank); adjustments=adjustments+1 end
  if class=='HUNTER' and (clean(t.name)=='careful aim' or clean(t.name)=='sorgfältiges zielen') then w.int=(w.int or 0)+.2*math.min(5,t.rank); adjustments=adjustments+1 end
 end
 local p={class=class,spec=total>0 and main or idx,name=total>0 and list[main].name or base.name,role=total>0 and list[main].role or base.role,w=w,uncertainProfile=tied or total==0,points=points,talents=talents,adjustments=adjustments,status=(tied and L('Gemischte Talente – Ersatzprofil','Mixed talents – fallback profile') or L('Automatik','Automatic'))..' '..table.concat(points,' / ')}
 return p,list,main
end
local profileCache,profileEpoch,profileTime
local function selectedProfile()
 local now=GetTime()
 if profileEpoch~=cacheEpoch or not profileTime or now-profileTime>5 then profileCache={selectedProfileRaw()}; profileEpoch=cacheEpoch; profileTime=now end
 return unpack(profileCache or {})
end
local function weighted(stats,p)
 local v=0; for _,k in ipairs(keys) do v=v+(stats[k] or 0)*E.weight(p,k,p.level or UnitLevel('player') or 1,mode()) end; return v
end
local function weaponValue(item,p,slot)
 return E.weaponPoints(p,item,p.level or UnitLevel('player') or 1,mode(),slot)
end
local function snapshot(gear,p,definitions)
 local score,counts,active,unknown=0,{}, {},false
 local hit,hitUnknown=0,false
 for slot,item in pairs(gear) do
  score=score+weighted(item.stats,p)+weighted(item.effectStats or {},p)+weaponValue(item,p,slot)
  hit=hit+(item.stats.hit or 0)+(p.role~='caster' and p.role~='heal' and (item.stats.physhit or 0) or 0); hitUnknown=hitUnknown or item.stats.hitRatingUnknown~=nil
  if item.set then counts[item.set]=(counts[item.set] or 0)+1 end
 end
 for id,count in pairs(counts) do
  local def=definitions[id]
  if not def or not next(def.bonuses) then unknown=true end
  for n,t in pairs(def and def.bonuses or {}) do if count>=n then
   local stats=readStats({{leftText=t}})
   -- Only simple passive numeric bonuses are safe to score; everything else is shown separately.
   local s=clean(t); local simple=next(stats) and not (s:find('chance',1,true) or s:find('wahrscheinlichkeit',1,true) or s:find('when ',1,true) or s:find('wenn ',1,true) or s:find('sekunden',1,true) or s:find('seconds',1,true) or s:find('cooldown',1,true) or s:find('abklingzeit',1,true) or s:find('ability',1,true) or s:find('fähigkeit',1,true))
   -- Accept only a numeric stat phrase, not ability-specific modifiers.
   local exact=false
   for k,words in pairs(aliases) do for _,word in ipairs(words) do
    local a=s:gsub('[%.!]$',''):gsub('^%s+',''):gsub('%s+$','')
    if a==word..' +'..(stats[k] or '') or a=='+'..(stats[k] or '')..' '..word or a=='increases '..word..' by '..(stats[k] or '') or a=='erhöht '..word..' um '..(stats[k] or '') then exact=true end
   end end
   simple=simple and exact
   local key=id..':'..n; active[key]={name=def.name or id,n=n,text=t,known=not not simple}
   if simple then if stats.heal and not stats.sd and not stats.sp then stats.sd=stats.heal/3 end; score=score+weighted(stats,p); hit=hit+(stats.hit or 0); hitUnknown=hitUnknown or stats.hitRatingUnknown~=nil end
  end end
 end
 return score,active,unknown,hit,hitUnknown
end
-- Raw autoattack model, not rotation DPS. No target mitigation or pet damage.
local function autoDPS(gear,active,p)
 if p.class~='HUNTER' and p.class~='WARRIOR' and p.class~='ROGUE' then return nil end
 if p.role~='ranged' and p.role~='melee' and p.role~='tank' then return nil end
 local ranged=p.role=='ranged'
 local main=gear[ranged and 18 or 16]
 if not main or not main.dps then return nil end
 local stats={}
 local function add(t) for k,v in pairs(t) do stats[k]=(stats[k] or 0)+v end end
 for _,item in pairs(gear) do add(item.stats) end
 for _,v in pairs(active) do if v.known then add(readStats({{leftText=v.text}})) end end
 local ap=(stats.ap or 0)
 if ranged then ap=ap+(stats.rap or 0)+2*(stats.agi or 0)
 elseif p.class=='WARRIOR' then ap=ap+2*(stats.str or 0)
 elseif p.class=='ROGUE' then ap=ap+(stats.str or 0)+(stats.agi or 0) end
 local off=not ranged and gear[17] and gear[17].ic==2 and gear[17]
 if off and not off.dps then return nil end
 return main.dps+ap/14+(off and .5*(off.dps+ap/14) or 0)
end
-- Rank IDs are classic IDs; only confirmed known ranks are used.
local shotRanks={
 arcane={{3044,20,25},{14281,26,35},{14282,39,50},{14283,65,80},{14284,94,105},{14285,134,135},{14286,175,160},{14287,217,190}},
 sting={{1978,10,15},{13549,30,30},{13550,60,50},{13551,110,80},{13552,170,115},{13553,240,150},{13554,330,190},{13555,450,230},{25295,555,250}},
 aimed={{19434,20,75},{20900,34,115},{20901,55,160},{20902,89,210},{20903,125,260},{20904,166,310}}}
local function known(id)
 return safe(IsSpellKnown,id) or safe(C_SpellBook and C_SpellBook.IsSpellKnown,id)
end
local function combatStats(gear,active)
 local out={}; local function add(t) for k,v in pairs(t) do out[k]=(out[k] or 0)+v end end
 for _,i in pairs(gear) do add(i.stats) end
 for _,v in pairs(active) do if v.known then add(readStats({{leftText=v.text}})) end end
 return out
end
local petRanks={
 [17253]={9,35,10},[17255]={13,35,10},[17256]={20,35,10},[17257]={28,35,10},[17258]={37,35,10},[17259]={49,35,10},[17260]={63,35,10},[17261]={85,35,10},
 [16827]={5,25,1.5},[16828]={9,25,1.5},[16829]={13,25,1.5},[16830]={17,25,1.5},[16831]={23,25,1.5},[16832]={28,25,1.5},[3010]={37,25,1.5},[3009]={49,25,1.5}}
local function rotationContext(gear,active,p)
 if p.class~='HUNTER' or not gear[18] or not gear[18].dps then return end
 local speed,lo,hi=safe(UnitRangedDamage,'player')
 local ap,a,b=safe(UnitRangedAttackPower,'player')
 local mana=safe(UnitPowerMax,'player',0)
 if type(speed)~='number' or speed<=0 or type(lo)~='number' or type(hi)~='number' or type(ap)~='number' or type(mana)~='number' or mana<=0 then return end
 local db=VanitasClassFitDB; local abilities={}; local count=0
 for k,ranks in pairs(shotRanks) do for i=#ranks,1,-1 do local r=ranks[i]; if known(r[1]) then abilities[k]={damage=r[2],cost=r[3]}; count=count+1; break end end end
 local petDPS=0; local petAbilities={}; local petPartial=false; local petActive=safe(UnitExists,'pet') and not safe(UnitIsDeadOrGhost,'pet')
 if petActive then
  local pl,ph=safe(UnitDamage,'pet'); local ps=safe(UnitAttackSpeed,'pet')
  if type(pl)=='number' and type(ph)=='number' and type(ps)=='number' and ps>0 then petDPS=(pl+ph)/2/ps else petPartial=true end
  local seen={}
  for i=1,(NUM_PET_ACTION_SLOTS or 10) do
   local name,_,_,_,allowed,enabled,id=safe(GetPetActionInfo,i)
   if enabled and id and petRanks[id] and not seen[id] then
    seen[id]=true; local r=petRanks[id]; petAbilities[#petAbilities+1]={damage=r[1],cost=r[2],cd=r[3]}
   end
  end
  table.sort(petAbilities,function(a,b) return a.cd>b.cd end)
  -- Optional explicit measured additional pet ability DPS (before mitigation).
  petDPS=petDPS+(db.petExtra or 0)
 end
 local _,regen=safe(GetManaRegen)
 local barrage,arcCD=1,6
 for _,t in ipairs(p.talents or {}) do local n=clean(t.name); if n=='barrage' or n=='sperrfeuer' then barrage=1+({.03,.07,.10})[math.min(3,t.rank)] elseif n=='improved arcane shot' or n=='verbesserter arkaner schuss' then arcCD=6-.3*math.min(5,t.rank) end end
 return {stats=combatStats(gear,active),weapon=gear[18],speed=speed,shot=(lo+hi)/2,rap=ap+(a or 0)+(b or 0),mana=mana,regen=type(regen)=='number' and regen or 0,crit=(safe(GetRangedCritChance) or 0)/100,hit=(safe(GetRangedHitModifier) or 0)/100,abilities=abilities,count=count,petDPS=petDPS,petAbilities=petAbilities,petActive=petActive,petPartial=petPartial,barrage=barrage,arcCD=arcCD}
end
local simulationCache,simulationCount={},0
local function memoSimulation(scenario)
 local parts={}
 local function walk(t,prefix)
  local k={}; for key in pairs(t) do k[#k+1]=key end
  table.sort(k,function(a,b) return tostring(a)<tostring(b) end)
  for _,key in ipairs(k) do local v=t[key]; local name=prefix..'/'..tostring(key); if type(v)=='table' then walk(v,name) else parts[#parts+1]=name..'='..tostring(v) end end
 end
 walk(scenario,''); local key=table.concat(parts,';')
 if simulationCache[key] then return simulationCache[key] end
 local result=VanitasClassFitRotation.simulate(scenario)
 if simulationCount>=96 then simulationCache={}; simulationCount=0 end
 simulationCache[key]=result; simulationCount=simulationCount+1
 return result
end
local function rotationDPS(ctx,gear,active)
 if not ctx or not gear[18] or not gear[18].dps then return end
 local st=combatStats(gear,active); local function delta(k) return (st[k] or 0)-(ctx.stats[k] or 0) end
 local w=gear[18]; local db=VanitasClassFitDB
 if w~=ctx.weapon and (not w.speed or not ctx.weapon.speed) then return end
 local baseSpeed=ctx.weapon.speed or ctx.speed
 local newBase=w.speed or baseSpeed
 local speed=ctx.speed*newBase/baseSpeed
 local rapDelta=delta('ap')+delta('rap')+2*delta('agi')
 local raw=ctx.shot/baseSpeed+(w.dps-ctx.weapon.dps)+rapDelta/14
 local result=memoSimulation({duration=db.fight or 60,shot=math.max(0,raw*newBase),speed=speed,rap=math.max(0,ctx.rap+rapDelta),mana=math.max(0,ctx.mana+15*delta('int')),regen=math.max(0,ctx.regen+delta('mp5')/5),crit=math.max(0,math.min(1,ctx.crit)),hit=math.max(0,math.min(1,.95+ctx.hit)),armor=(db.targetArmor or 20)/100,abilities=ctx.abilities,petDPS=ctx.petDPS,petAbilities=ctx.petAbilities,petUptime=(db.petUptime or 100)/100,barrage=ctx.barrage,arcCD=ctx.arcCD})
 return result
end
local function dpsText(delta)
 return string.format('%+.2f DPS',delta)
end
local gearCache,gearEpoch,gearTime
local function readGear()
 local gear,defs={},{}
 local now=GetTime()
 if gearCache and gearEpoch==cacheEpoch and now-gearTime<5 then
  gear=gearCache.gear
  for id,d in pairs(gearCache.defs) do local b={}; for n,t in pairs(d.bonuses) do b[n]=t end; defs[id]={name=d.name,bonuses=b} end
 end
 local function register(item)
  if not item.set then return end
  local d=defs[item.set] or {name=item.setName,bonuses={}}; defs[item.set]=d
  d.name=d.name or item.setName
  for n,t in pairs(item.bonuses) do d.bonuses[n]=t end
 end
 if not next(gear) then
 for slot=1,18 do if slot~=4 then
  local equipped=GetInventoryItemLink('player',slot)
  if equipped then
   local data=C_TooltipInfo.GetInventoryItem and C_TooltipInfo.GetInventoryItem('player',slot) or C_TooltipInfo.GetHyperlink(equipped)
   local item=data and itemRecord(equipped,data.lines)
   if not item then return nil end
   gear[slot]=item; register(item)
  end
 end end
 local copy={}; for id,d in pairs(defs) do local b={}; for n,t in pairs(d.bonuses) do b[n]=t end; copy[id]={name=d.name,bonuses=b} end
 gearCache={gear=gear,defs=copy}; gearEpoch=cacheEpoch; gearTime=now
 end
 return gear,defs,register
end
local slotNames={ [1]=L('Kopf','Head'),[2]=L('Hals','Neck'),[3]=L('Schultern','Shoulders'),[5]=L('Brust','Chest'),[6]=L('Taille','Waist'),[7]=L('Beine','Legs'),[8]=L('Füße','Feet'),[9]=L('Handgelenke','Wrists'),[10]=L('Hände','Hands'),[11]=L('Ring 1','Ring 1'),[12]=L('Ring 2','Ring 2'),[13]=L('Schmuck 1','Trinket 1'),[14]=L('Schmuck 2','Trinket 2'),[15]=L('Umhang','Cloak'),[16]=L('Waffenhand','Main hand'),[17]=L('Nebenhand','Off hand'),[18]=L('Fernkampf / Relikt','Ranged / Relic')}
local function tooltipDetailed()
 return VanitasClassFitDB.tooltipDetails==true or (type(IsShiftKeyDown)=='function' and IsShiftKeyDown())
end
local function compare(tooltip,link,lines,skipDPS,record)
 local detailed=tooltipDetailed()
 if not C_TooltipInfo then return end
 local p=selectedProfile(); if not p then return end
 local candidate=record or itemRecord(link,lines); if not candidate or not slotMap[candidate.slot] then return end
 if VCF_UI then VCF_UI.Header(tooltip,L('DEINE AUSRÜSTUNG','YOUR EQUIPMENT')) else tooltip:AddLine(' '); tooltip:AddLine(L('Deine Ausrüstung','Your equipment'),.75,.85,1) end
 tooltip:AddLine(p.name..(p.points and (' / '..table.concat(p.points,' / ')) or ''),.75,.75,.75)
 if p.status and (not p.points or detailed) then tooltip:AddLine(p.status,.75,.75,.75,true) end
 if detailed and p.adjustments then tooltip:AddLine(L('Einzeltalent-Regeln (heuristisch): ','Individual talent rules (heuristic): ')..p.adjustments,.65,.65,.65) end
 local level=UnitLevel('player') or 1
 local _,_,_,_,minLevel=C_Item.GetItemInfo(link)
 if not eligible(p,candidate.ic,candidate.sub,candidate.slot,level,candidate.required) or (minLevel and minLevel>level) then tooltip:AddLine(L('Derzeit nicht tragbar','Not currently eligible'),1,.4,.4); return {ineligible=true} end
 local gear,defs,register=readGear()
 if not gear then tooltip:AddLine(L('Ausrüstungsdaten fehlen','Equipment data missing'),1,.7,.2); return end
 register(candidate)
 local before,oldActive,oldUnknown,oldHit,oldHitUnknown=snapshot(gear,p,defs)
 local oldDPS=autoDPS(gear,oldActive,p)
 local ctx=not skipDPS and VanitasClassFitDB.dps~=false and VanitasClassFitDB.experimentalRotation==true and rotationContext(gear,oldActive,p)
 local oldRot=rotationDPS(ctx,gear,oldActive)
 if p.class=='HUNTER' and VanitasClassFitDB.experimentalRotation==true and VanitasClassFitDB.dps~=false and not oldRot then tooltip:AddLine(L('Rotationsdaten fehlen (Client-API / Waffe)','Rotation data missing (client API / weapon)'),1,.7,.2) end
 local cap=VanitasClassFitDB.hitcapDisabled~=true and E.hitCap(p,level,mode(),tonumber(VanitasClassFitDB.hitcap))
 local hitFn=p.role=='ranged' and GetRangedHitModifier or p.role=='caster' and GetSpellHitModifier or GetHitModifier
 local currentHit=cap and safe(hitFn); if issecretvalue and issecretvalue(currentHit) then currentHit=nil end
 if detailed and cap then tooltip:AddLine(L('Hit-Ziel (Szenario): ','Hit target (scenario): ')..cap..'% '..(type(currentHit)=='number' and not oldHitUnknown and string.format('(%.1f%%)',currentHit) or L('(nicht sicher lesbar)','(unavailable)')),.7,.7,.7) end
 local activeList={}; for _,v in pairs(oldActive) do activeList[#activeList+1]=v end
 table.sort(activeList,function(a,b) if a.name==b.name then return a.n<b.n end; return a.name<b.name end)
 if detailed then for _,v in ipairs(activeList) do tooltip:AddLine(L('Aktiv: ','Active: ')..v.name..' ('..v.n..')',.5,.8,.5,true) end end
 if oldUnknown then tooltip:AddLine(L('Setdaten teilweise unbekannt','Some set data unavailable'),1,.7,.2) end
 local choices={}
 for _,slot in ipairs(slotMap[candidate.slot]) do
  -- A generic one-hand weapon may only be placed offhand with dual wield.
  local dual=safe(CanDualWield)
  if not dual and C_SpellBook and C_SpellBook.IsSpellKnown then dual=safe(C_SpellBook.IsSpellKnown,674) end
  if p.class=='SHAMAN' then dual=false end
  if (slot~=17 or not (gear[16] and gear[16].slot=='INVTYPE_2HWEAPON')) and (slot~=17 or (candidate.slot~='INVTYPE_WEAPON' and candidate.slot~='INVTYPE_WEAPONOFFHAND') or dual) then
   local afterGear={}; for k,v in pairs(gear) do afterGear[k]=v end
   afterGear[slot]=candidate
   if candidate.slot=='INVTYPE_2HWEAPON' then afterGear[17]=nil end
   
   local after,newActive,newUnknown,newHit,newHitUnknown=snapshot(afterGear,p,defs)
   if cap and type(currentHit)=='number' and not oldHitUnknown and not newHitUnknown and not oldUnknown and not newUnknown then
    local deltaHit=newHit-oldHit
    local w=E.weight(p,'hit',level,mode()); local dual=afterGear[17] and afterGear[17].ic==2 and p.role=='melee'
    after=after-deltaHit*w+E.hitDelta(currentHit,deltaHit,cap,dual)*w
   end
   local changes,uncertain={},(VanitasClassFitDB.auto~=false and (not p.points or p.uncertainProfile)) or oldUnknown or newUnknown or candidate.unknown or candidate.restricted or candidate.stats.secondaryUnknown~=nil or #candidate.effects>0 or (cap and newHit~=oldHit and (type(currentHit)~='number' or oldHitUnknown or newHitUnknown))
   for k,v in pairs(oldActive) do if not newActive[k] then changes[#changes+1]={lost=true,v=v}; if not v.known then uncertain=true end end end
   for k,v in pairs(newActive) do if not oldActive[k] then changes[#changes+1]={lost=false,v=v}; if not v.known then uncertain=true end end end
   for k,v in pairs(gear) do if afterGear[k]~=v and (v.unknown or v.stats.secondaryUnknown or #v.effects>0) then uncertain=true end end
   if candidate.unique then for k,v in pairs(afterGear) do if k~=slot and C_Item.GetItemInfoInstant(v.link)==C_Item.GetItemInfoInstant(candidate.link) then uncertain=true end end end
   
   -- Expertise / defense thresholds apply to raid scenarios only and readable current stats.
   if level>=60 and (mode()=='auto' or mode()=='raid') then
    local oldStats,newStats=combatStats(gear,oldActive),combatStats(afterGear,newActive)
    local dx=(newStats.expertise or 0)-(oldStats.expertise or 0)
    if dx~=0 and (p.role=='melee' or p.role=='tank') then
     local actual=safe(GetExpertisePercent); local limit=p.role=='tank' and 14 or 6.5
     if type(actual)=='number' then local w=E.weight(p,'expertise',level,mode()); after=after-dx*w+E.thresholdDelta(actual,dx,limit,0)*w else uncertain=true end
    end
    local dd=(newStats.defense or 0)-(oldStats.defense or 0)
    if dd~=0 and p.role=='tank' then
     local base,mod=safe(UnitDefense,'player'); if type(base)=='number' and type(mod)=='number' then local w=E.weight(p,'defense',level,mode()); after=after-dd*w+E.thresholdDelta(base+mod,dd,440,.6)*w else uncertain=true end
    end
   end
   local newDPS=autoDPS(afterGear,newActive,p)
   choices[#choices+1]={roleMismatch=roleFactor(p,candidate.orientation)<1 or (candidate.ic==2 and (p.role=="melee" or p.role=="tank") and VCFWeaponFit.evaluate(p,candidate,level,slot)<.32),slot=slot,delta=after-before,changes=changes,uncertain=uncertain,gear=afterGear,rotation=rotationDPS(ctx,afterGear,newActive),dpsDelta=oldDPS and newDPS and newDPS-oldDPS}
  end
 end
 if #choices==0 then tooltip:AddLine(L('Kein direkt nutzbarer Platz (Waffenkombination prüfen)','No valid direct slot (check weapon combination)'),1,.7,.2); return end
 table.sort(choices,function(a,b) return a.delta>b.delta end)
 for i,c in ipairs(choices) do
  local old=gear[c.slot]; local name=old and (C_Item.GetItemInfo(old.link)) or L('Leerer Platz','Empty slot')
  local color=c.delta>0 and {r=.3,g=1,b=.3} or c.delta<0 and {r=1,g=.35,b=.35} or {r=.8,g=.8,b=.8}
  local slotName=slotNames[c.slot] or tostring(c.slot)
  local r=c.rotation; local d=oldRot and r and (r.total-oldRot.total)
  local function deltaColor(value) return value>.005 and .3 or value<-.005 and 1 or .8, value>.005 and 1 or value<-.005 and .35 or .8, value>.005 and .3 or value<-.005 and .35 or .8 end
  if i>1 and not detailed then
   local value=string.format('%+.1f',c.delta)..L(' Pkt.',' pts')
   if d then value=value..string.format(' / %+.1f DPS',d) elseif VanitasClassFitDB.dps~=false and c.dpsDelta then value=value..' / '..dpsText(c.dpsDelta) end
   tooltip:AddDoubleLine(L('Alternative: ','Alternative: ')..slotName,value,.7,.7,.7,color.r,color.g,color.b)
  else
   if i>1 then tooltip:AddLine(' ') end
   tooltip:AddDoubleLine(i==1 and L('Bester Platz (Punkte)','Best slot (score)') or L('Alternative','Alternative'),slotName,.75,.85,1,.9,.9,.9)
   if detailed then tooltip:AddLine(L('Ersetzt: ','Replaces: ')..(name or '?'),.75,.75,.75,true) end
   tooltip:AddDoubleLine(L('Punkte','Score'),string.format('%+.1f',c.delta),.9,.9,.9,color.r,color.g,color.b)
   if VanitasClassFitDB.dps~=false and c.dpsDelta and (detailed or not d) then
    local dr,dg,db=deltaColor(c.dpsDelta); tooltip:AddDoubleLine(L('Autoangriff (Roh-DPS)','Autoattack (raw DPS)'),dpsText(c.dpsDelta),.8,.8,.8,dr,dg,db)
   end
   if d then
    local dr,dg,db=deltaColor(d); tooltip:AddDoubleLine(L('DPS (experimentelles Altmodell)','DPS (experimental legacy model)'),string.format('%+.1f DPS',d),.9,.9,.9,dr,dg,db)
    tooltip:AddDoubleLine(L('Gesamt-DPS','Total DPS'),string.format('%.1f > %.1f',oldRot.total,r.total),.7,.7,.7,.85,.85,.85)
    if detailed then tooltip:AddDoubleLine(L('Auto / Fähigkeiten','Auto / abilities'),string.format('%.1f / %.1f',r.auto,r.skills),.7,.7,.7,.8,.8,.8) end
    if ctx and ctx.petActive and (i==1 or (choices[1].rotation and math.abs(r.pet-choices[1].rotation.pet)>.005)) then
     tooltip:AddDoubleLine(L('Davon Pet-DPS','Of which pet DPS'),string.format('%.1f',r.pet),.7,.7,.7,.8,.8,.8)
    end
   elseif ctx then tooltip:AddLine(L('Rotation: Waffentempo fehlt','Rotation: weapon speed missing'),1,.7,.2) end
  end
  for k,v in pairs(gear) do if k~=c.slot and not c.gear[k] then tooltip:AddLine(L('Entfernt zusätzlich: ','Also removes: ')..(C_Item.GetItemInfo(v.link) or '?'),1,.6,.2,true) end end
  table.sort(c.changes,function(a,b) if a.lost~=b.lost then return a.lost end; return a.v.n<b.v.n end)
  for _,change in ipairs(c.changes) do local v=change.v
   tooltip:AddLine((change.lost and L('Setbonus verloren: ','Set bonus lost: ') or L('Setbonus gewonnen: ','Set bonus gained: '))..v.name..' ('..v.n..')',change.lost and 1 or .3,change.lost and .35 or 1,.3,true)
   if detailed or not v.known then tooltip:AddLine(v.text..(v.known and '' or L(' [nicht bewertet]',' [unscored]')),.8,.8,.8,true) end
  end
  if c.uncertain then tooltip:AddLine(L('Gesamturteil offen: nicht alle Effekte bewertbar','Overall result uncertain: unscored effects'),1,.7,.2,true)
  elseif detailed or not VanitasClassFitDB.loot then tooltip:AddLine(c.delta>0 and L('Tendenz: Verbesserung','Estimated upgrade') or c.delta<0 and L('Tendenz: Verschlechterung','Estimated downgrade') or L('Tendenz: gleichwertig','Estimated equivalent'),color.r,color.g,color.b) end
 end
 if ctx and ctx.petPartial then tooltip:AddLine(L('Pet-Autoangriffsdaten fehlen','Pet autoattack data unavailable'),1,.7,.2) end
 if ctx and detailed then tooltip:AddLine(L('Szenario: ','Scenario: ')..(VanitasClassFitDB.fight or 60)..'s; '..ctx.count..L(' erkannte Schussarten.',' detected shot types.')..(ctx.petActive and L(' Pet-Skills modelliert.',' Pet skills modeled.') or ''),.6,.6,.6,true) end
 if VanitasClassFitDB.dps~=false then
  if ctx and detailed then tooltip:AddLine(L('DPS: Modell; weitere Effekte fehlen.','DPS: model; other effects missing.')..(ctx.petActive and L(' Pet-Skalierung fehlt.',' Pet scaling missing.') or ''),.65,.65,.65,true) end
  if detailed and (oldDPS or oldRot) then tooltip:AddLine(L('Punkte getrennt von DPS; Modell nicht vollständig.','Points separate from DPS; model incomplete.'),.6,.6,.6,true) end
 end
 return {choices=choices,before=before}
end

local silent={AddLine=function() end,AddDoubleLine=function() end}
-- Conservative upgrade adapter. Self uses the full existing gear comparison.
-- For peers only compare a visible, unambiguous single armor/accessory slot;
-- no guessing at empty slots, weapon combinations, set bonuses or unknown effects.
local upgradeCache={}
function VCF_API.evaluateUpgrade(link,unit,class,level,spec)
 if not link or not unit or not class or not level then return nil end
 local id=UnitGUID and safe(UnitGUID,unit); if issecretvalue and issecretvalue(id) then return nil end
 if not id then return nil end
 local key=tostring(link)..'/'..id..'/'..tostring(spec or 0)..'/'..cacheEpoch
 local old=upgradeCache[key]; if old and GetTime()-old.t<5 then return old.r end
 local data=C_TooltipInfo and safe(C_TooltipInfo.GetHyperlink,link)
 if not data or not data.lines then return nil end
 local r
 if unit=='player' then
  local result=safe(compare,silent,link,data.lines,true)
  local c=result and result.choices and result.choices[1]
  if c then r={delta=c.delta,uncertain=c.uncertain,kind='self'} end
 elseif spec and GetInventoryItemLink then
  local candidate=itemRecord(link,data.lines); local profile
  for _,p in ipairs(profiles) do if p.class==class and p.spec==spec then profile=p; break end end
  local slots=candidate and slotMap[candidate.slot]
  if profile then local copy={}; for k,v in pairs(profile) do copy[k]=v end; copy.level=level; profile=copy end
  if profile and candidate and #candidate.effects==0 and candidate.ic==4 and slots and #slots==1 and slots[1]~=17 and slots[1]~=18 and not candidate.set and not candidate.unknown and not candidate.restricted and not candidate.unique and eligible(profile,candidate.ic,candidate.sub,candidate.slot,level,candidate.required) then
   local _,_,_,_,minLevel=C_Item.GetItemInfo(link)
   local equipped=safe(GetInventoryItemLink,unit,slots[1]); if issecretvalue and issecretvalue(equipped) then equipped=nil end
   if type(equipped)=='string' and (not minLevel or level>=minLevel) then
    local current=safe(C_TooltipInfo.GetHyperlink,equipped); local item=current and itemRecord(equipped,current.lines)
    if item and #item.effects==0 and not item.set and not item.unknown and not item.restricted and not item.unique and next(item.stats) and next(candidate.stats) then
     r={delta=weighted(candidate.stats,profile)-weighted(item.stats,profile),uncertain=true,kind='slot'}
    end
   end
  end
 end
 local n=0; for _ in pairs(upgradeCache) do n=n+1 end; if n>=100 then upgradeCache={} end
 upgradeCache[key]={t=GetTime(),r=r}; return r
end
local function advice(result,canNeed)
 if not result then return L('Prüfen – Daten fehlen','Review – data missing'),1,.75,.2 end
 if result.ineligible then return L('Gier / Passen – derzeit nicht tragbar','Greed / Pass – currently ineligible'),.7,.7,.7 end
 local c=result.choices and result.choices[1]
 if not c then return L('Prüfen – kein direkter Platz','Review – no direct slot'),1,.75,.2 end
 if c.uncertain then return L('Prüfen – unvollständige Bewertungsdaten','Review – incomplete evaluation data'),1,.75,.2 end
 if c.delta>.05 then
  if c.roleMismatch then return L('Prüfen – Upgrade, andere Rollen bevorzugen','Review – upgrade, prioritize other roles'),1,.75,.2 end
  if canNeed==false then return L('Upgrade – Bedarf nicht verfügbar','Upgrade – Need unavailable'),1,.75,.2 end
  return L('Upgrade-Tendenz – Bedarf prüfen','Estimated upgrade – consider Need'),.3,1,.3
 end
 return L('Gier / Passen – kein Upgrade','Greed / Pass – no upgrade'),.75,.75,.75
end
local function analyze(tooltip,link,lines,record)
 if not VanitasClassFitDB.compare and not VanitasClassFitDB.loot then return end
 local r=compare(VanitasClassFitDB.compare and tooltip or silent,link,lines,false,record)
 if VanitasClassFitDB.loot then
  local label,a,b,c=advice(r)
  if VCF_UI then VCF_UI.Header(tooltip,L('LOOT-EMPFEHLUNG','LOOT ADVICE')) else tooltip:AddLine(' '); tooltip:AddLine(L('Loot-Empfehlung','Loot recommendation'),.75,.85,1) end; tooltip:AddLine(label,a,b,c,true)
 end
end
-- Read-only loot monitor, independent of Blizzard roll-frame layout.
local lootFrame,gearFrame
local rolls={}
local function panel(name,title,w,h)
 local f=CreateFrame('Frame',name,UIParent,'BackdropTemplate')
 f:SetSize(w,h); f:SetPoint('CENTER'); f:SetFrameStrata('DIALOG'); f:EnableMouse(true); f:SetMovable(true); f:RegisterForDrag('LeftButton'); f:SetScript('OnDragStart',f.StartMoving); f:SetScript('OnDragStop',f.StopMovingOrSizing)
 f:SetBackdrop({bgFile='Interface\\Buttons\\WHITE8X8',edgeFile='Interface\\Tooltips\\UI-Tooltip-Border',edgeSize=14}); f:SetBackdropColor(.045,.06,.09,.97); f:SetBackdropBorderColor(.4,.5,.65,1)
 local t=f:CreateFontString(nil,'OVERLAY','GameFontNormalLarge'); t:SetPoint('TOPLEFT',15,-13); t:SetText(title)
 local close=CreateFrame('Button',nil,f,'UIPanelCloseButton'); close:SetPoint('TOPRIGHT',-2,-2)
 local scroll=CreateFrame('ScrollFrame',nil,f,'UIPanelScrollFrameTemplate'); scroll:SetPoint('TOPLEFT',15,-42); scroll:SetPoint('BOTTOMRIGHT',-32,15); local child=CreateFrame('Frame',nil,scroll); child:SetSize(w-50,1); scroll:SetScrollChild(child); local text=child:CreateFontString(nil,'OVERLAY','GameFontHighlightSmall'); text:SetPoint('TOPLEFT'); text:SetWidth(w-50); text:SetJustifyH('LEFT'); text:SetJustifyV('TOP'); f.body={SetText=function(_,v) text:SetText(v); child:SetHeight(math.max(1,text:GetStringHeight()+10)) end}; f:Hide(); return f
end
local function refreshLoot()
 if not VanitasClassFitDB or not VanitasClassFitDB.enabled or not VanitasClassFitDB.loot then if lootFrame then lootFrame:Hide() end; return end
 local lines={}; local ids={}; for id in pairs(rolls) do ids[#ids+1]=id end; table.sort(ids)
 for _,id in ipairs(ids) do
  local link=safe(GetLootRollItemLink,id)
  local data=link and C_TooltipInfo and safe(C_TooltipInfo.GetHyperlink,link)
  local result=data and safe(compare,silent,link,data.lines,true)
  local _,name,_,_,_,canNeed=safe(GetLootRollItemInfo,id)
  local label,r,g,b=advice(result,canNeed)
  local color=string.format('|cff%02x%02x%02x',math.floor(r*255),math.floor(g*255),math.floor(b*255))
  local choice=result and result.choices and result.choices[1]
  lines[#lines+1]=(link or name or '?')..'\n'..color..label..'|r'..(choice and string.format(' (%+.1f)',choice.delta) or '')
 end
 if #lines==0 then if lootFrame then lootFrame:Hide() end; return end
 if not lootFrame then lootFrame=panel('VCFLootAdvisor','VanitasClassFit - Loot Advisor',410,180); lootFrame:ClearAllPoints(); lootFrame:SetPoint('CENTER',UIParent,'CENTER',310,120) end
 lootFrame:SetHeight(math.min(550,85+#lines*40)); lootFrame.body:SetText(table.concat(lines,'\n\n')..'\n\n'..L('Nur Empfehlung – Gruppenregeln beachten.','Advice only – respect group rules.')); lootFrame:Show()
end
local function refreshGear()
 if not gearFrame then gearFrame=panel('VCFGearAnalyzer','VanitasClassFit - Equipment Analyzer',690,565) end
 local p=selectedProfile(); local gear,defs=readGear()
 if not p or not gear then gearFrame.body:SetText(L('Ausrüstungsdaten fehlen. Erneut öffnen.','Equipment data missing. Reopen.')); return end
 local score,active,unknown=snapshot(gear,p,defs); local level=UnitLevel('player') or 1
 local rows,priorities={},{}
 local upgrades={}; local scanned=0; local missing=0
 if C_Container and C_TooltipInfo then
  local seen={}
  for bag=0,(NUM_BAG_SLOTS or 4) do
   for i=1,(safe(C_Container.GetContainerNumSlots,bag) or 0) do
    local link=safe(C_Container.GetContainerItemLink,bag,i)
    if link and not seen[link] then
     seen[link]=true
     local _,_,_,loc,_,ic=safe(C_Item.GetItemInfoInstant,link)
     if (ic==2 or ic==4) and slotMap[loc] then
      scanned=scanned+1
      local data=safe(C_TooltipInfo.GetHyperlink,link)
      local result=data and safe(compare,silent,link,data.lines,true)
      if not result then missing=missing+1 end
      for _,c in ipairs(result and result.choices or {}) do
       if not c.uncertain and not c.roleMismatch and c.delta>.05 and (not upgrades[c.slot] or c.delta>upgrades[c.slot].delta) then upgrades[c.slot]={delta=c.delta,link=link} end
      end
     end
    end
   end
  end
 end
 local optional17=gear[16] and gear[16].slot=='INVTYPE_2HWEAPON'
 for slot=1,18 do if slotNames[slot] then
  local item=gear[slot]; local itemLevel,req,name,quality
  if item then local n,_,q,il,rl=C_Item.GetItemInfo(item.link); name,quality,itemLevel,req=n,q,il,rl end
  local v=item and weighted(item.stats,p)+weighted(item.effectStats or {},p)+weaponValue(item,p,slot) or 0
  -- Required level is only a rough age signal; item level is shown, not compared across slots.
  local gap=item and req and req>0 and math.max(0,level-req) or nil
  local flag=L('Unklar','Unknown'); local color='aaaaaa'
  if item and item.unknown then flag=L('Effekt prüfen','Review effect'); color='ffcc55'
  elseif item and gap then
   if gap>=10 then flag=L('Älter','Older'); color='ff7777'; priorities[#priorities+1]={slot=slot,gap=gap}
   elseif gap>=5 then flag=L('Prüfen','Review'); color='ffcc55'; priorities[#priorities+1]={slot=slot,gap=gap}
   else flag=L('Levelnah','Near level'); color='77dd88' end
  elseif not item then
   if slot==17 or slot==18 then flag=L('Optional / abhängig','Optional / dependent')
   else flag=L('Leer','Empty'); color='ff7777'; priorities[#priorities+1]={slot=slot,gap=1000} end
  end
  if upgrades[slot] then flag=string.format(L('Taschen-Upgrade +%.1f','Bag upgrade +%.1f'),upgrades[slot].delta)..' '..(C_Item.GetItemInfo(upgrades[slot].link) or '?'); color='77dd88'; priorities[#priorities+1]={slot=slot,gap=2000+upgrades[slot].delta} end
  if optional17 and slot==17 and not item then flag=L('Zweihandwaffe','Two-handed weapon') end
  rows[#rows+1]=string.format('%s: %s  -  %s  -  %.1f  -  |cff%s%s|r',slotNames[slot],name or '—',itemLevel and ('iLvl '..itemLevel) or '—',v,color,flag)
 end end
 table.sort(priorities,function(a,b) if a.gap==b.gap then return a.slot<b.slot end return a.gap>b.gap end)
 local top={}; local marked={}; for _,v in ipairs(priorities) do if not marked[v.slot] and #top<3 then marked[v.slot]=true; top[#top+1]=slotNames[v.slot] end end
 local sets={}; for _,v in pairs(active) do sets[#sets+1]=v.name..' ('..v.n..')'..(v.known and '' or '*') end; table.sort(sets)
 gearFrame.body:SetText(p.name..' / '..(p.status or L('Manuell','Manual'))..' / '..L('Gesamtpunkte: ','Total points: ')..string.format('%.1f',score)..'\n\n'..table.concat(rows,'\n')..'\n\n'..L('Zuerst prüfen: ','Review first: ')..(#top>0 and table.concat(top,', ') or '—')..'\n'..L('Aktive Setboni: ','Active sets: ')..(#sets>0 and table.concat(sets,', ') or '—')..(unknown and L(' (Setdaten fehlen)',' (set data missing)') or '')..'\n'..L('Taschen: ','Bags: ')..scanned..L(' geprüft, ',' checked, ')..missing..L(' fehlende Daten',' missing data')..'\n'..L('* Effekt nicht bewertet. Alter = Mindeststufenabstand, keine Rangliste.','* Effect unscored. Age = required-level gap, not a ranking.'))
end
local settingsFrame,minimapButton
local function positionMinimap()
 local angle=math.rad(VanitasClassFitDB.minimapAngle or 225)
 local radius=Minimap:GetWidth()/2+8
 minimapButton:ClearAllPoints(); minimapButton:SetPoint('CENTER',Minimap,'CENTER',math.cos(angle)*radius,math.sin(angle)*radius)
end
local function showSettings()
 if not settingsFrame then
  local f=CreateFrame('Frame','VCFSettings',UIParent,'BackdropTemplate'); settingsFrame=f
  f:SetSize(440,620); f:SetPoint('CENTER'); f:SetFrameStrata('DIALOG'); f:EnableMouse(true); f:SetMovable(true); f:RegisterForDrag('LeftButton'); f:SetScript('OnDragStart',f.StartMoving); f:SetScript('OnDragStop',f.StopMovingOrSizing)
  f:SetBackdrop({bgFile='Interface\\Buttons\\WHITE8X8',edgeFile='Interface\\Tooltips\\UI-Tooltip-Border',edgeSize=14}); f:SetBackdropColor(.045,.06,.09,.98)
  local title=f:CreateFontString(nil,'OVERLAY','GameFontNormalLarge'); title:SetPoint('TOPLEFT',16,-16); title:SetText('VanitasClassFit 2.0.0 alpha 2')
  local close=CreateFrame('Button',nil,f,'UIPanelCloseButton'); close:SetPoint('TOPRIGHT')
  local checks={{'enabled',L('Addon aktiv','Addon enabled'),true},{'compare',L('Ausrüstungsvergleich','Equipment comparison'),true},{'loot',L('Loot-Empfehlung','Loot advice'),true},{'dps',L('DPS-Prognose','DPS estimate'),true},{'auto',L('Automatische Talenterkennung','Automatic talents'),true},{'tooltipDetails',L('Tooltip immer detailliert','Always detailed tooltip'),false},{'minimapHidden',L('Minimap-Symbol ausblenden','Hide minimap icon'),false},{'lootInspectorEnabled',L('Live Loot Inspector','Live Loot Inspector'),true},{'lootInspectorWarnings',L('Bedarfswarnungen im Inspector','Need warnings in inspector'),true},{'lootInspectorHistory',L('Lootverlauf speichern (letzte 30)','Save loot history (last 30)'),true},{'partyEnabled',L('Erweiterte Gruppenanzeige','Enhanced party frames'),false}}
  f.checks={}
  for i,o in ipairs(checks) do local k,label,default=o[1],o[2],o[3]; local b=CreateFrame('CheckButton',nil,f,'UICheckButtonTemplate'); b:SetPoint('TOPLEFT',18,-38-i*29); local text=b:CreateFontString(nil,'OVERLAY','GameFontHighlight'); text:SetPoint('LEFT',b,'RIGHT',4,0); text:SetText(label); b:SetScript('OnClick',function(self) VanitasClassFitDB[k]=not not self:GetChecked(); invalidate(); if minimapButton then minimapButton:SetShown(not VanitasClassFitDB.minimapHidden) end; refreshLoot(); if VCF_Party then VCF_Party.ApplyModules() end; if VCF_LootInspector then VCF_LootInspector.ApplySettings() end; showSettings() end); f.checks[#f.checks+1]={b=b,k=k,default=default} end
  local function button(label,x,y,fn) local b=CreateFrame('Button',nil,f,'UIPanelButtonTemplate'); b:SetSize(195,25); b:SetPoint('TOPLEFT',x,y); b:SetText(label); b:SetScript('OnClick',fn); return b end
  button(L('Ausrüstung analysieren','Analyze gear'),18,-388,function() refreshGear(); gearFrame:Show() end)
  button(L('Talentprofil wechseln','Cycle talent profile'),225,-388,function() local _,list=selectedProfile(); if #list==0 then return end; VanitasClassFitDB.profile=(tonumber(VanitasClassFitDB.profile) or 1)%#list+1; VanitasClassFitDB.auto=false; invalidate(); showSettings() end)
  button(L('Kampfzeit wechseln','Cycle fight duration'),18,-421,function() local n=VanitasClassFitDB.fight or 60; VanitasClassFitDB.fight=n==30 and 60 or n==60 and 180 or 30; invalidate(); showSettings() end)
  button(L('Top 3 / alle Klassen','Top 3 / all classes'),225,-421,function() VanitasClassFitDB.count=VanitasClassFitDB.count==3 and 9 or 3; invalidate(); showSettings() end)
  button(L('Gruppenanzeige einstellen','Party frame settings'),18,-454,function() if VCF_Party then VCF_Party.ToggleOptions() end end)
  button(L('Lootverlauf öffnen','Open loot history'),225,-454,function() if VCF_LootInspector then VCF_LootInspector.ShowHistory() end end)
  button(L('Spielprofil wechseln','Cycle play mode'),18,-487,function() local modes={'auto','leveling','dungeon','raid','farm','pvp'}; local index=1; for i,v in ipairs(modes) do if v==mode() then index=i end end; VanitasClassFitDB.intelligenceMode=modes[index%#modes+1]; invalidate(); showSettings() end)
  button(L('UI-Design einstellen','UI design settings'),225,-487,function() if VCF_UI then VCF_UI.ToggleSettings() end end)
  f.status=f:CreateFontString(nil,'OVERLAY','GameFontHighlightSmall'); f.status:SetPoint('TOPLEFT',18,-525); f.status:SetWidth(400); f.status:SetJustifyH('LEFT')
  if UISpecialFrames then table.insert(UISpecialFrames,'VCFSettings') end
 end
 for _,o in ipairs(settingsFrame.checks) do local v=VanitasClassFitDB[o.k]; if v==nil then v=o.default end; o.b:SetChecked(v) end
 local p=selectedProfile(); settingsFrame.status:SetText((p and p.name or '?')..' / '..(VanitasClassFitDB.fight or 60)..'s / '..VanitasClassFitDB.count..L(' Klassen (Details)',' classes (details)')..'\n'..L('Intelligence-Profil: ','Intelligence mode: ')..mode()..' / '..E.version..'\n'..L('Bewertungen sind Modellwerte, keine BiS-Liste.','Scores are models, not a BiS list.'))
 if VCF_UI then VCF_UI.Panel(settingsFrame) end
 settingsFrame:Show()
end
local function initMinimap()
 if not Minimap then return end
 local b=CreateFrame('Button','VCFMinimapButton',Minimap); minimapButton=b; b:SetSize(32,32); b:SetFrameStrata('MEDIUM'); b:SetNormalTexture('Interface\\AddOns\\VanitasClassFit\\Media\\MinimapIcon'); b:SetHighlightTexture('Interface\\Minimap\\UI-Minimap-ZoomButton-Highlight'); b:RegisterForClicks('LeftButtonUp','RightButtonUp'); b:RegisterForDrag('LeftButton'); b:SetScript('OnClick',function(_,key) if key=='RightButton' then refreshGear(); gearFrame:Show() elseif settingsFrame and settingsFrame:IsShown() then settingsFrame:Hide() else showSettings() end end)
 b:SetScript('OnDragStart',function(self) self:SetScript('OnUpdate',function() local x,y=GetCursorPosition(); local scale=Minimap:GetEffectiveScale(); local mx,my=Minimap:GetCenter(); local dx,dy=x/scale-mx,y/scale-my; local a=math.atan2 and math.atan2(dy,dx) or math.atan(dy/(dx==0 and .0001 or dx))+(dx<0 and math.pi or 0); VanitasClassFitDB.minimapAngle=math.deg(a); positionMinimap() end) end)
 b:SetScript('OnDragStop',function(self) self:SetScript('OnUpdate',nil) end)
 b:SetScript('OnEnter',function(self) GameTooltip:SetOwner(self,'ANCHOR_LEFT'); GameTooltip:AddLine('VanitasClassFit'); GameTooltip:AddLine(L('Links: Einstellungen / Rechts: Ausrüstung','Left: settings / Right: gear')); GameTooltip:Show() end); b:SetScript('OnLeave',function() GameTooltip:Hide() end)
 positionMinimap(); b:SetShown(not VanitasClassFitDB.minimapHidden)
end
local events=CreateFrame('Frame')
local refreshPending=false
for _,e in ipairs({'START_LOOT_ROLL','CANCEL_LOOT_ROLL','PLAYER_EQUIPMENT_CHANGED','PLAYER_LEVEL_UP','PLAYER_TALENT_UPDATE','TRAIT_CONFIG_UPDATED','TRAIT_CONFIG_LIST_UPDATED','ACTIVE_TALENT_GROUP_CHANGED','PLAYER_SPECIALIZATION_CHANGED','GET_ITEM_INFO_RECEIVED','PLAYER_ENTERING_WORLD','BAG_UPDATE_DELAYED','UNIT_PET','PLAYER_REGEN_ENABLED','SPELLS_CHANGED','UNIT_AURA'}) do pcall(events.RegisterEvent,events,e) end
events:SetScript('OnEvent',function(_,e,id,ms)
 if not VanitasClassFitDB then return end
 if e=='UNIT_AURA' and id~='player' and id~='pet' then return end
 if e=='UNIT_PET' and id~='player' then return end
 if e=='UNIT_AURA' then displayEpoch=displayEpoch+1; return end
 if e~='GET_ITEM_INFO_RECEIVED' or not gearCache then invalidate() else displayEpoch=displayEpoch+1 end
 if e=='START_LOOT_ROLL' and id then rolls[id]=true; if C_Timer and C_Timer.After and type(ms)=='number' then C_Timer.After(ms/1000+1,function() rolls[id]=nil; refreshLoot() end) end
 elseif e=='CANCEL_LOOT_ROLL' then if id then rolls[id]=nil end
 elseif e=='PLAYER_ENTERING_WORLD' then rolls={} end
 if refreshPending then return end
 refreshPending=true
 C_Timer.After(.25,function()
  refreshPending=false
  local ok,err=pcall(function() if next(rolls) or lootFrame then refreshLoot() end; if gearFrame and gearFrame:IsShown() and not (InCombatLockdown and InCombatLockdown()) then refreshGear() end end)
  if not ok and VanitasClassFitDB.debug then print('VCF: '..tostring(err)) end
 end)
end)
local function process(tooltip,data)
 if not VanitasClassFitDB or not VanitasClassFitDB.enabled or not data or not data.id then return end
 local link=data.hyperlink or data.id
 if tooltip.GetItem then local _,l=tooltip:GetItem(); if l then link=l end end
 local _,_,_,slot,_,ic,sub=C_Item.GetItemInfoInstant(link)
 if not ic or not sub or (ic~=2 and ic~=4) or slot=='' or slot=='INVTYPE_NON_EQUIP_IGNORE' or slot=='INVTYPE_BODY' or slot=='INVTYPE_TABARD' then return end
 local _,_,_,_,minLevel=C_Item.GetItemInfo(link)
 local level=UnitLevel('player') or 1
 if minLevel and minLevel>level then tooltip:AddLine(L('Mindestlevel: ','Required level: ')..minLevel..L(' – zukünftige Ausrüstung',' – future equipment'),1,.7,.2) end
 local lines=data.lines
 if not lines or #lines==0 then return end
 local required
 for _,line in ipairs(lines) do
  local s=clean(line.leftText or '')
  if s:find('^klassen:') or s:find('^classes:') then
   required={}; for c,n in pairs(names) do if s:find(clean(n),1,true) or s:find(c:lower(),1,true) then required[c]=true end end
  end
 end
 local record=itemRecord(link,lines)
 local stats=record and record.fitStats or readStats(lines)
 if not next(stats) and not (record and record.dps) then analyze(tooltip,link,lines,record); return end
 local rows=rank(stats,ic,sub,slot,math.max(level,minLevel or level),required,record and record.dps,record and record.speed)
 local own=selectedProfile(); if own and eligible(own,ic,sub,slot,math.max(level,minLevel or level),required) then
  local ownRows=rank(stats,ic,sub,slot,math.max(level,minLevel or level),required,record and record.dps,record and record.speed,nil,nil,own)
  if ownRows[1] then if VCF_UI then VCF_UI.OwnFit(tooltip,own.name,ownRows[1].score*100,own.class) else tooltip:AddDoubleLine(L('Deine Spezialisierung: ','Your specialization: ')..own.name,string.format('%.0f/100',ownRows[1].score*100),.8,.85,1,.85,.85,.85) end end
 end
 tooltip:AddLine(L('Item-Ausrichtung: ','Item focus: ')..orientationLabel(orientation(stats)),.7,.7,.7)
 if VCF_UI then VCF_UI.Header(tooltip,L('KLASSENEIGNUNG · BESTE ROLLE','CLASS FIT · BEST ROLE')) else tooltip:AddLine(L('Klasseneignung (beste Rolle)','Class suitability (best role)'),.75,.85,1) end
 if #rows==0 then tooltip:AddLine(L('Keine auswertbaren Werte','No supported stats'),.65,.65,.65); analyze(tooltip,link,lines,record); return end
 for i=1,math.min(tooltipDetailed() and VanitasClassFitDB.count or math.min(3,VanitasClassFitDB.count),#rows) do
  local r=rows[i]; local c=r.p.class; local color=RAID_CLASS_COLORS[c] or {r=1,g=1,b=1}
  local label=(de and names[c]) or (LOCALIZED_CLASS_NAMES_MALE and LOCALIZED_CLASS_NAMES_MALE[c]) or c
  if VCF_UI then VCF_UI.FitRow(tooltip,i..'. '..label..' · '..r.p.name,r.score*100,c,color.r,color.g,color.b) else tooltip:AddDoubleLine(i..'. '..label..' - '..r.p.name,string.format('%.0f/100',r.score*100),color.r,color.g,color.b,.8,.8,.8) end
  if tooltipDetailed() then local why={}; for j=1,math.min(2,#r.contributions) do why[#why+1]=statNames[r.contributions[j].k] end; if r.weaponReason then why[#why+1]=({dagger=L('Dolch-Synergie','Dagger synergy'),slow=L('Langsame Waffe bevorzugt','Slow weapon preferred'),tank=L('Tank-Waffenprofil','Tank weapon profile'),statstick=L('Attributwaffe','Stat stick'),ranged=L('Fernkampfwaffe','Ranged weapon'),wand=L('Zauberstab','Wand'),melee=L('Nahkampf','Melee')})[r.weaponReason] or r.weaponReason end; if #why>0 then tooltip:AddLine('   '..table.concat(why,' / '),.65,.65,.65) end end
 end
 if tooltipDetailed() then local parts={}; for _,k in ipairs(keys) do if stats[k] then parts[#parts+1]=(statNames[k] or k)..': '..string.format('%.2f',stats[k])..(secondary[k] and '%' or '') end end; tooltip:AddLine((record and record.statSource or 'tooltip')..': '..table.concat(parts,', '),.65,.65,.65,true) end
 tooltip:AddLine(L('Fit: Modellwert, kein Upgrade / keine Wahrscheinlichkeit','Fit: model score, not upgrade / probability'),.6,.6,.6,true)
 if record and record.effectNote then tooltip:AddLine(record.effectNote,.8,.7,.45,true) end
 if record and #record.effects>0 then tooltip:AddLine(L('Zeitbonus: Modell mit angenommenem Einsatz bei Kampfbeginn','Timed bonus: model assumes activation at combat start'),.8,.7,.45,true) end
 if record then tooltip:AddLine(L('Datenqualität: ','Data quality: ')..(E.confidence(record,true)=='low' and L('gering – Teilinformationen','low – partial data') or L('mittel – Modell','medium – model')), .8,.7,.45,true) end
 analyze(tooltip,link,lines,record)
 if tooltipDetailed() and VCF_Party and VCF_Party.AddGroupTooltip then pcall(VCF_Party.AddGroupTooltip,tooltip,link) end
end
local displayedTooltips=setmetatable({}, {__mode='k'})
local tipCache,tipCount,tipEpoch={},0,-1
local function cachedTooltip(t,d)
 if tipEpoch~=displayEpoch then tipCache={}; tipCount=0; tipEpoch=displayEpoch end
 local _,link=t:GetItem(); link=link or d.hyperlink or d.id
 local parts={tostring(link),tostring(tooltipDetailed())}
 for _,l in ipairs(d.lines or {}) do parts[#parts+1]=(l.leftText or '')..'\031'..(l.rightText or '') end
 local key=table.concat(parts,'\030'); local now=GetTime()
 local old=tipCache[key]; if old and now-old.time<3 then return old.lines end
 local lines={}
 local buffer={AddLine=function(_,...) lines[#lines+1]={false,...} end,AddDoubleLine=function(_,...) lines[#lines+1]={true,...} end,GetItem=function() return t:GetItem() end}
 process(buffer,d)
 if tipCount>=128 then tipCache={}; tipCount=0 end
 tipCache[key]={time=now,lines=lines}; tipCount=tipCount+1
 return lines
end
if VCF_UI then function VCF_UI.RefreshTooltips()
 tipCache={}; tipCount=0; tipEpoch=-1
 for t in pairs(displayedTooltips) do if t:IsShown() and type(t.RefreshData)=='function' and not (t.IsForbidden and t:IsForbidden()) then pcall(t.RefreshData,t) end end
end end
local processingTooltip=false
local f=CreateFrame('Frame'); f:RegisterEvent('ADDON_LOADED'); f:SetScript('OnEvent',function(self,event,name)
 if name~='VanitasClassFit' then return end
 VanitasClassFitDB=VanitasClassFitDB or {}; if VanitasClassFitDB.enabled==nil then VanitasClassFitDB.enabled=true end
 if VanitasClassFitDB.auto==nil then VanitasClassFitDB.auto=true end
 if VanitasClassFitDB.loot==nil then VanitasClassFitDB.loot=true end
 if VanitasClassFitDB.compare==nil then VanitasClassFitDB.compare=true end
 if VanitasClassFitDB.lootInspectorEnabled==nil then VanitasClassFitDB.lootInspectorEnabled=true end
 if VanitasClassFitDB.lootInspectorWarnings==nil then VanitasClassFitDB.lootInspectorWarnings=true end
 if VanitasClassFitDB.lootInspectorHistory==nil then VanitasClassFitDB.lootInspectorHistory=true end
 VanitasClassFitDB.count=math.max(1,math.min(9,tonumber(VanitasClassFitDB.count) or 3))
 initMinimap()
 if TooltipDataProcessor and Enum and Enum.TooltipDataType then
  TooltipDataProcessor.AddTooltipPostCall(Enum.TooltipDataType.Item,function(t,d)
   if not t or (t.IsForbidden and t:IsForbidden()) or not t.AddDoubleLine then return end
   if processingTooltip or not d or not t.GetItem then return end
   processingTooltip=true
   local ok,lines=pcall(cachedTooltip,t,d); local err=lines
   processingTooltip=false
   if not ok then if VanitasClassFitDB and VanitasClassFitDB.debug then print('VanitasClassFit: '..tostring(err)) end; return end
   if #lines==0 then displayedTooltips[t]=nil; return end
   displayedTooltips[t]=true
   VCF_UI.RenderTooltip(t,lines,tooltipDetailed())
  end)
 else print('VanitasClassFit: Tooltip API unavailable') end
 self:UnregisterEvent('ADDON_LOADED')
 self:RegisterEvent('MODIFIER_STATE_CHANGED')
 self:SetScript('OnEvent',function(_,_,key)
  if key~='LSHIFT' and key~='RSHIFT' then return end
  for t in pairs(displayedTooltips) do
   if t:IsShown() and type(t.RefreshData)=='function' and not (t.IsForbidden and t:IsForbidden()) then pcall(t.RefreshData,t) end
  end
 end)
end)
SLASH_VANITASCLASSFIT1='/vcf'
SlashCmdList.VANITASCLASSFIT=function(msg)
 msg=msg:lower():match('^%s*(.-)%s*$'); invalidate()
 if msg=='' or msg=='settings' or msg=='config' then showSettings(); return end
 if msg=='ui' or msg=='design' then if VCF_UI then VCF_UI.ToggleSettings() end; return end
 if msg=='party' or msg:match('^party ') then if VCF_Party then VCF_Party.Slash(msg:sub(6)) end; return end
 if msg=='loottest' then if VCF_LootInspector then VCF_LootInspector.ToggleDemo() end; return end
 if msg=='lootinspect history' then if VCF_LootInspector then VCF_LootInspector.ShowHistory() end; return end
 if msg=='lootinspect on' or msg=='lootinspect off' then VanitasClassFitDB.lootInspectorEnabled=msg=='lootinspect on'; if VCF_LootInspector then VCF_LootInspector.ApplySettings() end; return end
 if msg:match('^lootinspect scale ') then
  local n=tonumber(msg:match('([%d%.]+)'..'$'))
  if not n then return end
  VanitasClassFitDB.lootInspectorScale=math.max(.65,math.min(1.5,n))
  if VCF_LootInspector then VCF_LootInspector.Refresh() end
  return
 end
 if msg:match('^lootinspect threshold ') then
  local n=tonumber(msg:match('(%d+)'..'$'))
  if not n then return end
  VanitasClassFitDB.lootInspectorThreshold=math.max(1,math.min(79,n))
  if VCF_LootInspector then VCF_LootInspector.Refresh() end
  return
 end
 if msg=='minimap on' or msg=='minimap off' then
  VanitasClassFitDB.minimapHidden=msg=='minimap off'
  if minimapButton then minimapButton:SetShown(not VanitasClassFitDB.minimapHidden) end
  return
 end
 if msg=='on' or msg=='off' then VanitasClassFitDB.enabled=msg=='on'; refreshLoot(); if VCF_Party then VCF_Party.ApplyModules() end; if VCF_LootInspector then VCF_LootInspector.ApplySettings() end
 elseif msg:match('^bis') or msg=='dungeons' then print(L('BiS vorübergehend entfernt.','BiS temporarily removed.')); return
 elseif msg=='gear' then refreshGear(); gearFrame:Show(); return
 elseif msg=='loot on' or msg=='loot off' then VanitasClassFitDB.loot=msg=='loot on'; refreshLoot()
 elseif msg=='tooltip compact' or msg=='tooltip details' then VanitasClassFitDB.tooltipDetails=msg=='tooltip details'
 elseif msg=='all' then VanitasClassFitDB.count=9
 elseif msg=='top3' then VanitasClassFitDB.count=3
 elseif msg=='compare on' or msg=='compare off' then VanitasClassFitDB.compare=msg=='compare on'
 elseif msg=='auto' or msg=='profile auto' then VanitasClassFitDB.auto=true
 elseif msg=='dps on' or msg=='dps off' then VanitasClassFitDB.dps=msg=='dps on'
 elseif msg=='rotation on' or msg=='rotation off' then VanitasClassFitDB.experimentalRotation=msg=='rotation on'
 elseif msg=='rotation' then
  if not VanitasClassFitDB.experimentalRotation then print(L('Altmodell deaktiviert. Optional: /vcf rotation on','Legacy model disabled. Opt in: /vcf rotation on')); return end
  local p=selectedProfile(); local g,defs=readGear(); if not p or not g then print('VCF: Daten fehlen'); return end
  local _,act=snapshot(g,p,defs); local ctx=rotationContext(g,act,p); local r=rotationDPS(ctx,g,act)
  if not r then print('VCF: Rotationsdaten fehlen / nur Hunter'); return end
  print(string.format('VCF: DPS %.1f (Auto %.1f / Skills %.1f / Pet %.1f)',r.total,r.auto,r.skills,r.pet))
  for k,v in pairs(r.casts) do print(k..': '..v) end; print('Mana: '..math.floor(r.mana)..'; erkannte Skills: '..ctx.count..'; Pet-Skills: '..#ctx.petAbilities); return
 elseif msg:match('^fight %d+$') then VanitasClassFitDB.fight=math.max(10,math.min(300,tonumber(msg:match('%d+'))))
 elseif msg:match('^petextra %d+%.?%d*$') then VanitasClassFitDB.petExtra=math.min(10000,tonumber(msg:match('[%d.]+')))
 elseif msg:match('^petuptime %d+$') then VanitasClassFitDB.petUptime=math.min(100,tonumber(msg:match('%d+')))
 elseif msg:match('^targetarmor %d+$') then VanitasClassFitDB.targetArmor=math.min(90,tonumber(msg:match('%d+')))
 elseif msg=='talents' or msg=='talentdebug' then
  local ok,points,talents=pcall(readTalents); if not ok or not points then print(L('Talentdaten nicht verfügbar: ','Talent data unavailable: ')..(ok and talentDiagnostic or tostring(points))); return end
  print('VCF: '..talentDiagnostic)
  print('VanitasClassFit: '..table.concat(points,' / ')); for _,t in ipairs(talents) do print(t.pane..': '..t.name..' ('..t.rank..')') end; return
 elseif msg=='mode' then print('VCF mode: '..mode()..' (auto, leveling, dungeon, raid, farm, pvp)'); return
 elseif msg:match('^mode ') then local m=msg:sub(6); if ({auto=true,leveling=true,dungeon=true,raid=true,farm=true,pvp=true})[m] then VanitasClassFitDB.intelligenceMode=m else print('VCF: invalid mode'); return end
 elseif msg=='hitcap auto' then VanitasClassFitDB.hitcap=nil; VanitasClassFitDB.hitcapDisabled=false
 elseif msg=='hitcap off' then VanitasClassFitDB.hitcap=nil; VanitasClassFitDB.hitcapDisabled=true
 elseif msg:match('^hitcap %d+%.?%d*$') then local n=tonumber(msg:match('[%d.]+')); if n and n<=30 then VanitasClassFitDB.hitcap=n; VanitasClassFitDB.hitcapDisabled=false else print('Hitcap: 0-30'); return end
 elseif msg=='profile' or msg:match('^profile %d+$') then
  local _,list=selectedProfile(); local n=tonumber(msg:match('%d+')); if n and list[n] then VanitasClassFitDB.profile=n; VanitasClassFitDB.auto=false; invalidate() end
  for i,p in ipairs(list) do print('/vcf profile '..i..' - '..p.name..(p==selectedProfile() and ' *' or '')) end; return
 elseif msg=='debug' then VanitasClassFitDB.debug=not VanitasClassFitDB.debug
 else print('/vcf on | off | all | top3 | compare on/off | profile [1-4] | auto | talents | mode [auto/leveling/dungeon/raid/farm/pvp] | hitcap [percent/auto/off] | gear | loot on/off | lootinspect on/off/history/scale [0.65-1.5]/threshold [1-79] | loottest | dps on/off | rotation [on/off] | fight [10-300] | petextra [DPS] | petuptime [0-100] | targetarmor [0-90] | talentdebug | tooltip compact/details | settings | minimap on/off | debug'); return end
 print('VanitasClassFit: '..msg)
end
