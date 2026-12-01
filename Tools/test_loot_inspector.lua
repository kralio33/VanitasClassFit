-- Pure Lua smoke/regression test for modern Forever 1.60.1 loot rolls.
unpack=unpack or table.unpack
local frames={}
local methods={}
function methods:SetScript(event,fn) self[event]=fn end
function methods:RegisterEvent(event) self["reg_"..event]=true end
function methods:CreateFontString() return setmetatable({},{__index=function(_,k)return methods[k] or function() end end}) end
function methods:GetWidth() return self.width or 100 end
function methods:GetHeight() return self.height or 100 end
function methods:SetSize(w,h) self.width=w;self.height=h end
function methods:GetCenter() return 500,400 end
function methods:SetText(t) self.text=t end
function methods:Show() self.shown=true end
function methods:Hide() self.shown=false end
function methods:IsShown() return self.shown end
function CreateFrame(_,name) local f=setmetatable({shown=false},{__index=function(t,k)return methods[k] or function() end end}); frames[#frames+1]=f;if name then _G[name]=f end;return f end
UIParent=CreateFrame('Frame');UIParent:SetSize(1000,800)
GetLocale=function()return 'deDE' end
GetTime=function()return 100 end
time=function()return 1234567890 end
UnitName=function()return 'TestHunter' end
UnitClass=function()return 'Jäger','HUNTER' end
UnitLevel=function()return 60 end
GetNumGroupMembers=function()return 1 end
IsInRaid=function()return false end
VanitasClassFitDB={enabled=true,lootInspectorEnabled=true,lootInspectorHistory=true}
RAID_CLASS_COLORS={HUNTER={r=.6,g=.7,b=.2},MAGE={r=.2,g=.6,b=1}}
VCF_API={evaluateClass=function(link,cls)
 if cls=='MAGE' then return {status='unusable',score=0} end
 return {status='fit',score=90}
end}
Enum={EncounterLootDropRollState={NeedMainSpec=0,NeedOffSpec=1,Transmog=2,Greed=3,NoRoll=4,Pass=5}}
local started=false
local rolls={}
C_LootHistory={
 GetAllEncounterInfos=function()return started and {{encounterID=1}} or {} end,
 GetSortedDropsForEncounter=function()return {{lootListKey=100,itemHyperlink='|cff0070dd|Hitem:123|h[Testbow]|h|r'}} end,
 GetSortedInfoForDrop=function() return {lootListKey=100,itemHyperlink='|cff0070dd|Hitem:123|h[Testbow]|h|r',
 rollInfos=rolls} end,
}
dofile('VanitasClassFit/LootInspector.lua')
local listener
for _,f in ipairs(frames) do if f.reg_LOOT_HISTORY_UPDATE_DROP then listener=f end end
assert(listener and listener.OnEvent)
listener.OnEvent(listener,'PLAYER_ENTERING_WORLD')
started=true
rolls={{playerName='TestHunter',playerClass='HUNTER',state=0,roll=75},
 {playerName='TestMage',playerClass='MAGE',state=5}}
listener.OnEvent(listener,'LOOT_HISTORY_UPDATE_DROP',1,100)
assert(VCFLootInspector and VCFLootInspector:IsShown(),'inspector not shown')
assert(VCFLootInspector.body.text:find('TestHunter',1,true),'hunter missing')
assert(VCFLootInspector.body.text:find('TestMage',1,true),'mage missing')
assert(VCFLootInspector.body.text:find('Bedarf',1,true),'need missing')
assert(VCFLootInspector.body.text:find('Passen',1,true),'pass missing')
assert(VCFLootInspector.body.text:find('90/100',1,true),'score missing')
VanitasClassFitDB.lootInspectorEnabled=false
VCF_LootInspector.Refresh()
assert(not VCFLootInspector:IsShown(),'disabled inspector shown')
VanitasClassFitDB.lootInspectorEnabled=true
VCF_LootInspector.ToggleDemo()
assert(VCFLootInspector:IsShown(),'demo not visible')
VCF_LootInspector.ToggleDemo()
print('Loot Inspector mock tests passed')
