-- Independent effect parser; no speculative proc rates. Item IDs are qualitative hints only.
VCF_ItemEffects={}
local E=VCF_ItemEffects
local known={
 [1155]={de='Schlafresistenz: situationsabhängig, nicht bewertet',en='Sleep resistance: situational, unscored'},
 [7717]={de='Flächenwirbel bei Nahkampftreffern; Rate und Kontrollverlust offen',en='Melee-triggered AoE; proc rate and loss of control unscored'},
 [11815]={de='Zusatzangriff bei Nahkampftreffern; Gegnerbonus situationsabhängig',en='Extra melee attack; creature-specific bonus is situational'},
 [13965]={de='Physische Krit-Chance; Benutzen-Effekt zielabhängig',en='Physical critical chance; target-specific use effect'},
 [20130]={de='Heilung mit bedingtem Stärkebonus; Kampfverlauf entscheidend',en='Healing with conditional Strength bonus; encounter dependent'},
}
function E.note(id,de) local r=known[tonumber(id)]; return r and (de and r.de or r.en) end
local function num(v) return tonumber(((v or ''):gsub(',','.'))) end
local statNames={['strength']='str',['agility']='agi',['stamina']='sta',['intellect']='int',['spirit']='spi',['attack power']='ap',['ranged attack power']='rap',['spell power']='sp',['spell damage']='sd',['healing power']='heal',['haste']='haste',['critical strike chance']='crit',['hit chance']='hit',['stärke']='str',['beweglichkeit']='agi',['ausdauer']='sta',['intelligenz']='int',['willenskraft']='spi',['angriffskraft']='ap',['fernkampfangriffskraft']='rap',['distanzangriffskraft']='rap',['zaubermacht']='sp',['zauberschaden']='sd',['heilung']='heal',['tempo']='haste',['kritische trefferchance']='crit',['trefferchance']='hit'}
local percentage={hit=true,crit=true,haste=true}
-- Only accept a single unconditional stat buff with explicit duration and cooldown.
function E.parse(line)
 if type(line)~='string' then return end
 local s=line:gsub('|c%x%x%x%x%x%x%x%x',''):gsub('|r',''):gsub('Ä','ä'):gsub('Ö','ö'):gsub('Ü','ü'):lower()
 if not (s:find('^use:') or s:find('^benutzen:')) then return end
 if s:find(' if ',1,true) or s:find(' wenn ',1,true) or s:find('against ',1,true) or s:find('gegen ',1,true) or s:find('your target',1,true) or s:find('euer ziel',1,true) or s:find(' chance ',1,true) then return end
 local stat,value,pct,duration,unit,cd,cdunit=s:match('^use:%s*increases your (.-) by ([%d.,]+)(%%?) for ([%d.,]+) (%a+)%.?%s*%(([%d.,]+) (%a+) cooldown%)%.?$')
 if not stat then stat,value,pct,duration,unit,cd,cdunit=s:match('^benutzen:%s*erhöht eure[nms]? (.-) um ([%d.,]+)(%%?) für ([%d.,]+) (%a+)%.?%s*%(([%d.,]+) (%a+) abklingzeit%)%.?$') end
 local k=statNames[stat or '']; local n,dt,ct=num(value),num(duration),num(cd)
 if not k or not n or not dt or not ct or n<=0 or dt<=0 or ct<=0 or (percentage[k] and pct~='%') then return end
 local function seconds(v,u) if u=='min' or u=='minute' or u=='minutes' or u=='minuten' then return v*60 elseif u=='sec' or u=='second' or u=='seconds' or u=='sek' or u=='sekunden' then return v end end
 dt,ct=seconds(dt,unit),seconds(ct,cdunit)
 if not dt or not ct or dt>ct or ct>3600 then return end
 return {stat=k,value=n,duration=dt,cooldown=ct}
end
function E.average(effect,fight)
 if not effect then return 0 end
 fight=math.max(1,math.min(300,tonumber(fight) or 60))
 if effect.cooldown<=0 or effect.duration<=0 or effect.duration>effect.cooldown then return 0 end
 local total=0
 for t=0,fight-.00001,effect.cooldown do total=total+math.min(effect.duration,fight-t) end
 return effect.value*math.min(1,total/fight)
end
function E.stats(effects,fight)
 local out={}
 for _,effect in ipairs(effects or {}) do out[effect.stat]=(out[effect.stat] or 0)+E.average(effect,fight) end
 return out
end
