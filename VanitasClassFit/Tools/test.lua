local dir=arg[1] or '.'
local function file(n) return dir..'/'..n end
GetLocale=function()return 'enUS'end
GetTime=function()return 100 end
UnitLevel=function()return 60 end
UnitClass=function()return 'Hunter','HUNTER'end
CreateFrame=function()return {RegisterEvent=function()end,SetScript=function()end}end
SlashCmdList={}; unpack=unpack or table.unpack
VanitasClassFitDB={auto=false,profile=1,intelligenceMode='raid',fight=60,enabled=true}
for _,n in ipairs({'IntelligenceProfiles.lua','Intelligence.lua','ItemEffects.lua','WeaponFit.lua','Rotation.lua'}) do dofile(file(n)) end
local f=assert(io.open(file('VanitasClassFit.lua')));local s=f:read('*a');f:close()
local T=assert(load(s..'\nreturn {readStats=readStats,itemStats=itemStats,itemRecord=itemRecord,rank=rank,profiles=profiles,compare=compare,snapshot=snapshot,eligible=eligible,selectedProfile=selectedProfile,invalidate=invalidate}'))()
local E=VCF_Intelligence
local n=0
local function check(b,desc) assert(b,desc);n=n+1 end
local function near(a,b) return type(a)=='number' and math.abs(a-b)<.00001 end
local function lines(...) local a={};for _,v in ipairs({...})do a[#a+1]={leftText=v}end;return a end
check(#T.profiles==28,'28 profiles')
local st=T.readStats(lines('+14 Critical Strike Rating','+10 Hit Rating','+1.5% Haste','+12 Agility','+1,5% Trefferchance','+44 Spell Power','Equip: Increases your chance to hit by 1%.'))
check(near(st.crit,1),'crit rating');check(near(st.hit,3.5),'hit normalization');check(near(st.haste,1.5),'haste percent');check(st.agi==12 and st.sp==44,'primary stats')
check(not next(T.readStats(lines('Use: Increases your Strength by 20 for 10 seconds.','Equip: Increases damage against Orcs by 20.','Chance on hit: +20 Strength'))),'conditional not passive')
check(near(E.hitDelta(7,3,8,false),1),'hit cap');check(near(E.hitDelta(10,-4,8,false),-2),'hit loss');check(near(E.hitDelta(8,4,8,true),1),'dual residual');check(near(E.thresholdDelta(438,5,440,.6),3.8),'defense threshold')
local eff=VCF_ItemEffects.parse('Use: Increases your Strength by 60 for 20 sec. (2 min cooldown)')
check(eff and near(VCF_ItemEffects.average(eff,60),20),'timed effect');check(not VCF_ItemEffects.parse('Use: Increases your Strength by 60 for 20 sec if target dies.'),'conditional use')
local items={
 [1155]={'Rod of the Sleepwalker',24,2,10,'INVTYPE_2HWEAPON',17.7,2.8,{spi=11,sp=32},'Equip: Sleep resistance increased by 5%.'},
 [7714]={'Hypnotic Blade',34,2,15,'INVTYPE_WEAPONMAINHAND',17.5,1.4,{int=8,spi=3,sp=44}},
 [7717]={'Ravager',37,2,1,'INVTYPE_2HWEAPON',37.3,3.5,{},'Chance on hit: Whirlwind.'},
 [13965]={"Blackhand's Breadth",0,4,0,'INVTYPE_TRINKET',nil,nil,{physcrit=1},'Use: Critical strike bonus against specified targets.'},
 [11815]={'Hand of Justice',53,4,0,'INVTYPE_TRINKET',nil,nil,{ap=12},'Equip: Chance to gain an extra melee attack.'},
 [20130]={'Diamond Flask',0,4,0,'INVTYPE_TRINKET',nil,nil,{},'Use: Conditional healing and strength.','Classes: Warrior'},
 [13039]={'Skull Splitting Crossbow',43,2,18,'INVTYPE_RANGEDRIGHT',25.2,2.6,{str=3,ap=14}},
 [7713]={'Illusionary Rod',34,2,10,'INVTYPE_2HWEAPON',25.7,3.4,{int=6,spi=7,sta=10,crit=1,sp=44}},
 [7720]={"Whitemane's Chapeau",39,4,1,'INVTYPE_HEAD',nil,nil,{armor=52,spi=12,int=10,sta=9,sd=7,heal=20},'Equip: Conditional resurrection effect.'},
 [7726]={'Aegis of the Scarlet Commander',39,4,6,'INVTYPE_SHIELD',nil,nil,{armor=1548,sta=8,str=7},'Equip: Holy damage on block.'},
 [6469]={'Venomstrike',19,2,2,'INVTYPE_RANGED',12.1,2.4,{},'Chance on hit: Nature damage.'},
 [12791]={'Barman Shanker',50,2,15,'INVTYPE_WEAPONMAINHAND',36.5,2.0,{},'Chance on hit: Conditional bleed.'},
}
local labels={spi='Spirit',sp='Spell Power',int='Intellect',sta='Stamina',str='Strength',ap='Attack Power',armor='Armor',sd='Spell Damage',heal='Healing',crit='Critical Strike Chance'}
local api={spi='ITEM_MOD_SPIRIT_SHORT',sp='ITEM_MOD_SPELL_POWER_SHORT',int='ITEM_MOD_INTELLECT_SHORT',sta='ITEM_MOD_STAMINA_SHORT',str='ITEM_MOD_STRENGTH_SHORT',ap='ITEM_MOD_ATTACK_POWER_SHORT',armor='RESISTANCE0_NAME',sd='ITEM_MOD_SPELL_DAMAGE_DONE_SHORT',heal='ITEM_MOD_HEALING_DONE_SHORT',crit='ITEM_MOD_CRIT_RATING_SHORT'}
local function get(link)return items[tonumber(link) or tonumber(tostring(link):match('item:(%d+)'))]end
local function itemlines(link)local i=get(link);local a=lines(i[1]);if i[6] then a[#a+1]={leftText='('..i[6]..' damage per second)',rightText='Speed '..i[7]} end;for k,v in pairs(i[8])do if k=='physcrit' then a[#a+1]={leftText='Equip: Improves your chance to get a critical strike with melee and ranged attacks by '..v..'%.'} else a[#a+1]={leftText='+'..v..(k=='crit' and '%' or '')..' '..labels[k]}end end;for j=9,10 do if i[j]then a[#a+1]={leftText=i[j]}end end;return a end
C_Item={GetItemInfo=function(link)local i=get(link);return i[1],link,3,50,i[2],'','',1,i[5],0,0,i[3],i[4],0,0,nil end,GetItemInfoInstant=function(link)local i=get(link);return tonumber(link) or tonumber(link:match('item:(%d+)')),'','',i[5],0,i[3],i[4]end,GetItemStats=function(link)local r={};for k,v in pairs(get(link)[8])do if api[k] then r[api[k]]=k=='crit' and v*14 or v end end;return r end}
C_TooltipInfo={GetHyperlink=function(link)return {lines=itemlines(link)}end}
local function eval(id,c,spec,level)return VCF_API.evaluateClass('item:'..id,c,level or 60,spec)end
local function score(id,c,spec)local r=eval(id,c,spec);return r.score or 0 end
for id,i in pairs(items) do local r=T.itemRecord('item:'..id,itemlines(id));check(r and r.ic==i[3] and r.sub==i[4],i[1]..' metadata');if i[6] then check(near(r.dps,i[6]) and near(r.speed,i[7]),i[1]..' weapon data')end end
check(score(1155,'MAGE',3)>score(1155,'HUNTER',1),'caster rod beats hunter');check(score(7714,'MAGE',2)>score(7714,'ROGUE',1),'caster dagger beats rogue');check(score(7717,'WARRIOR',1)>score(7717,'HUNTER',1),'ravager warrior');check(eval(7717,'MAGE',1).status=='unusable','mage axe unusable');check(score(13039,'HUNTER',1)>score(13039,'WARRIOR',1),'crossbow hunter');check(score(6469,'HUNTER',1)>score(6469,'ROGUE',1),'bow hunter');check(score(12791,'ROGUE',1)>score(12791,'SHAMAN',2),'physical dagger rogue');check(score(7713,'MAGE',1)>score(7713,'HUNTER',1),'illusionary rod');check(score(7720,'PRIEST',2)>score(7720,'WARRIOR',2),'healing hat');check(eval(7726,'MAGE',1).status=='unusable','shield mage');check(eval(20130,'PRIEST',2).status=='unusable','class restriction');check(eval(13039,'HUNTER',1,30).future,'future level');check(eval(7717,'WARRIOR',1).confidence=='low','unknown proc');check(score(13965,'ROGUE',1)>score(13965,'MAGE',1),'physical crit');check(score(11815,'ROGUE',1)>score(11815,'MAGE',1),'physical AP')
local a=T.itemStats('item:7714',itemlines(7714));check(a.sp==44 and a.int==8,'API no double count')
GetInventoryItemLink=function(_,slot) if slot==18 then return 'item:6469' end end
GetRangedHitModifier=function()return 8 end
local tip={AddLine=function()end,AddDoubleLine=function()end}
local c=T.compare(tip,'item:13039',itemlines(13039),true)
check(c and c.choices[1].delta>0,'better ranged weapon equipment comparison')
c=T.compare(tip,'item:6469',itemlines(6469),true)
check(c and near(c.choices[1].delta,0),'same weapon comparison')
check(c.choices[1].uncertain,'unknown proc comparison uncertainty')
local bear=T.profiles[28];check(bear.role=='tank' and bear.w.parry==0,'bear tank profile')
check(E.hitCap(T.profiles[7],60,'raid')==8 and E.hitCap(T.profiles[7],45,'leveling')==nil,'scenario hit cap')
check(E.weight(T.profiles[7],'sta',60,'pvp')>E.weight(T.profiles[7],'sta',60,'raid'),'pvp survival weighting')
local base=n;for i=1,500 do local st={agi=i%29,str=i%17,sp=i%53,crit=(i%8)/2,sta=i%41};local r=T.rank(st,4,0,'INVTYPE_FINGER',i%60+1);local last=2;for _,v in ipairs(r)do assert(v.score>=0 and v.score<=1 and v.score<=last,'rank bounds/order');last=v.score end;n=n+1 end
print(('PASS: %d explicit assertions; %d synthetic rank cases'):format(base,n-base))
