-- Heuristic weapon fit, not a verified Forever combat simulator.
VCFWeaponFit={}
function VCFWeaponFit.evaluate(p,item,level,slot)
 local c,r,i=p.class,p.role,p.spec or 1
 local sub,speed=item.sub,item.speed
 local ranged=sub==2 or sub==3 or sub==16 or sub==18 or sub==19
 local two=item.slot=='INVTYPE_2HWEAPON'
 local off=slot==17 or item.slot=='INVTYPE_WEAPONOFFHAND'
 local a,b,d,reason=.7,.7,.7,'generic'
 if ranged then
  if c=='HUNTER' then a,b,d=1,.85,1; reason='ranged'
  elseif sub==19 and (r=='caster' or r=='heal') then a,b,d=1,.8,.9; reason='wand'
  else a,b,d=.25,.5,.2; reason='statstick' end
 elseif r=='caster' or r=='heal' or c=='HUNTER' or c=='DRUID' then
  a,b,d=.8,.8,.8; reason='statstick'
 elseif c=='ROGUE' then
  if sub==15 and i~=2 then a,b,d=1,.95,1; reason='dagger'
  elseif sub==15 then a,b,d=.8,.8,.8; reason='dagger'
  else a,b,d=.9,.8,.85; reason='melee' end
  if speed then b=off and math.max(.35,1-math.abs(speed-1.5)*.5) or math.max(.4,1-math.abs(speed-(sub==15 and 1.8 or 2.7))*.4) end
 elseif c=='SHAMAN' then
  a=two and 1 or sub==15 and .48 or .85; d=two and .95 or sub==15 and .45 or .8
  b=speed and math.max(.25,1-math.abs(speed-(two and 3.5 or 2.6))*.45) or .7; reason='slow'
  -- Forever two-handed axes/maces are baseline; no Classic Era talent gate.
 elseif c=='WARRIOR' or c=='PALADIN' then
  if r=='tank' then a,b,d=two and .25 or .95,.85,two and .3 or .95; reason='tank'; if speed then b=math.max(.4,1-math.abs(speed-1.7)*.4) end
  else a=two and 1 or sub==15 and .6 or .85; d=a; b=speed and math.max(.3,1-math.abs(speed-(two and 3.5 or 2.7))*.4) or .7; reason='slow' end
 end
 -- Recognized weapon specialization talents, only on the actual character profile.
 -- A name match is a qualitative bonus, not a simulation of a proc or talent coefficient.
 local talentTypes={ [0]={'axe specialization','axtspezialisierung'},[1]={'axe specialization','axtspezialisierung'},[4]={'mace specialization','streitkolbenspezialisierung'},[5]={'mace specialization','streitkolbenspezialisierung'},[7]={'sword specialization','schwertspezialisierung'},[8]={'sword specialization','schwertspezialisierung'},[15]={'dagger specialization','dolchspezialisierung'},[13]={'fist weapon specialization','faustwaffenspezialisierung'} }
 if reason~='statstick' and reason~='ranged' and talentTypes[sub] then
  for _,t in ipairs(p.talents or {}) do
   local name=(t.name or ''):lower()
   for _,match in ipairs(talentTypes[sub]) do if name==match and (t.rank or 0)>0 then d=math.min(1,d+.03*math.min(5,t.rank)) end end
  end
 end
 -- Only weapon suitability, attributes remain independent. Unknown speed is neutral/uncertain.
 return .25*a+.15*b+.20*d,reason,a,b,d
end
