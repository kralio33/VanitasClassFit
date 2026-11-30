dofile('VanitasClassFit/WeaponFit.lua')
local W=VCFWeaponFit
local dagger={sub=15,slot='INVTYPE_WEAPON',speed=1.8}
local rogue={class='ROGUE',role='melee',spec=1}
local shaman={class='SHAMAN',role='melee',spec=2}
assert(W.evaluate(rogue,dagger,16,16)>W.evaluate(shaman,dagger,16,16))
local slow={sub=5,slot='INVTYPE_2HWEAPON',speed=3.5}
assert(W.evaluate(shaman,slow,40,16)>W.evaluate(shaman,dagger,40,16))
assert(W.evaluate({class='WARRIOR',role='tank'},dagger,40,16)>W.evaluate({class='WARRIOR',role='tank'},slow,40,16))
assert(W.evaluate(rogue,{sub=15,slot='INVTYPE_WEAPON',speed=1.5},40,17)>W.evaluate(rogue,{sub=15,slot='INVTYPE_WEAPON',speed=2.8},40,17))
assert(W.evaluate({class='HUNTER',role='ranged'},{sub=2,slot='INVTYPE_RANGED'},40,18)>W.evaluate({class='ROGUE',role='melee'},{sub=2,slot='INVTYPE_RANGED'},40,18))
-- Load full rank implementation with minimal frame mocks; use debug upvalues in test only.
GetLocale=function() return 'deDE' end
CreateFrame=function() return {RegisterEvent=function() end,SetScript=function() end} end
SlashCmdList={}
dofile('VanitasClassFit/VanitasClassFit.lua')
-- test actual local rank via source extraction (no runtime exports)
local f=assert(io.open('VanitasClassFit/VanitasClassFit.lua')); local source=f:read('*a'); f:close()
local prefix=assert(source:match('^(.-)local statNames='))
local rank=assert((loadstring or load)(prefix..'\nreturn rank'))()
local rows=rank({str=3,agi=3},2,15,'INVTYPE_WEAPON',16,nil,13.89,1.8)
assert(rows[1].p.class=='ROGUE',rows[1].p.class)
local magic=rank({int=11,spi=10},2,10,'INVTYPE_2HWEAPON',24,nil,23.75,2.8)
local top={}; for i=1,3 do top[magic[i].p.class]=true end
assert(top.MAGE and top.PRIEST and top.DRUID)
for _,row in ipairs(magic) do assert(row.p.class~='WARRIOR') end
print('Weapon fit: 8 checks passed (including Tail Spike and Rod of the Sleepwalker)')
