-- Pure deterministic single-target Hunter scenario. No game actions.
VanitasClassFitRotation = {}
function VanitasClassFitRotation.simulate(s)
 local duration=s.duration or 60
 local t, gcd, shot, arc, sting, shared = 0,0,0,0,0,0
 local mana=s.mana or 0
 local auto, skills, pet, casts=0,0,0,{}
 local phys=(1-(s.armor or 0))*s.hit*(1+s.crit)
 local magic=s.hit
 local busy=0
 local focus,petGCD,petDamage=100,0,0
 local petCD={}
 local function cast(k,a,damage,lock)
  mana=mana-a.cost; gcd=t+math.max(1.5,lock or 0); casts[k]=(casts[k] or 0)+1
  skills=skills+damage; busy=t+(lock or 0)
 end
 while t<duration do
  focus=math.min(100,focus+.5) -- assumed 5 focus/sec
  if t>=petGCD then for i,a in ipairs(s.petAbilities or {}) do
   if t>=(petCD[i] or 0) and focus>=a.cost then
    focus=focus-a.cost; petCD[i]=t+a.cd; petGCD=t+1.5; petDamage=petDamage+a.damage; break
   end
  end end
  mana=math.min(s.mana,mana+(s.regen or 0)*.1)
  if t+1e-6>=shot and t+1e-6>=busy then auto=auto+s.shot*phys; shot=t+s.speed end
  if t+1e-6>=gcd then
   local a=s.abilities.sting
   if a and t>=sting and mana>=a.cost and duration-t>=3 then
    cast('sting',a,(a.damage+.25*s.rap)*math.min(5,math.floor((duration-t)/3))/5*magic); sting=t+15
   else
    a=s.abilities.aimed
    if a and t>=shared and mana>=a.cost and t+2<duration then
     cast('aimed',a,(s.shot+a.damage)*phys*(s.barrage or 1),2); shared=t+8; shot=math.max(shot,t+2)
    else
     a=s.abilities.arcane
     if a and t>=arc and mana>=a.cost then cast('arcane',a,(a.damage+.15*s.rap)*magic*(1+s.crit*.5)); arc=t+(s.arcCD or 6) end
    end
   end
  end
  t=t+.1
 end
 pet=((s.petDPS or 0)*duration+petDamage)*(1-(s.armor or 0))*(s.petUptime or 1)
 return {auto=auto/duration,skills=skills/duration,pet=pet/duration,total=(auto+skills+pet)/duration,casts=casts,mana=mana}
end
