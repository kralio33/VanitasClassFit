-- Smoke test of the actual addon entry point with mocked UI/API.
unpack=unpack or table.unpack
local frames={}; local methods={}
function methods:SetScript(e,f) self[e]=f end
function methods:RegisterEvent(e) self["registered_"..e]=true end
function methods:CreateFontString() return setmetatable({}, {__index=function(t,k) return methods[k] or function() end end}) end
function methods:GetWidth() return 140 end
function methods:Show() self.shown=true end
function methods:Hide() self.shown=false end
function methods:SetShown(v) self.shown=v end
function methods:IsShown() return self.shown end
function methods:SetChecked(v) self.checked=v end
function methods:GetChecked() return self.checked end
function CreateFrame(_,name) local f=setmetatable({shown=true},{__index=function(t,k) return methods[k] or function() end end}); frames[#frames+1]=f; if name then _G[name]=f end; return f end
Minimap=CreateFrame('Frame'); UIParent=CreateFrame('Frame'); UISpecialFrames={}; SlashCmdList={}
GetLocale=function() return 'deDE' end; GetTime=function() return 1 end; UnitClass=function() return 'Schurke','ROGUE' end; UnitLevel=function() return 16 end
local count=0
C_Item={GetItemInfoInstant=function() return 1,nil,nil,'INVTYPE_WEAPON',nil,2,15 end,GetItemInfo=function() return 'Test',nil,3,21,16,nil,nil,nil,'INVTYPE_WEAPON',nil,nil,2,15 end,GetItemStats=function() count=count+1; return {ITEM_MOD_STRENGTH_SHORT=3,ITEM_MOD_AGILITY_SHORT=3} end}
RAID_CLASS_COLORS={}; Enum={TooltipDataType={Item=1}}; local cb
TooltipDataProcessor={AddTooltipPostCall=function(_,fn) cb=fn end}
VanitasClassFitDB={compare=false,loot=false,auto=false}
dofile('VanitasClassFit/WeaponFit.lua'); dofile('VanitasClassFit/Rotation.lua'); dofile('VanitasClassFit/VanitasClassFit.lua')
for _,f in ipairs(frames) do if rawget(f,'registered_ADDON_LOADED') then f.OnEvent(f,'ADDON_LOADED','VanitasClassFit') end end
assert(VCFMinimapButton and VCFMinimapButton:IsShown())
SlashCmdList.VANITASCLASSFIT('settings'); assert(VCFSettings and VCFSettings:IsShown())
SlashCmdList.VANITASCLASSFIT('minimap off'); assert(not VCFMinimapButton:IsShown())
SlashCmdList.VANITASCLASSFIT('minimap on'); assert(VCFMinimapButton:IsShown())
local tip={GetItem=function() return 'Test','item:1' end,AddLine=function() end,AddDoubleLine=function() end}
local data={id=1,lines={{leftText='Test'},{leftText='+3 Stärke'},{leftText='+3 Beweglichkeit'},{leftText='(13,89 Schaden pro Sekunde)'},{leftText='17 - 33 Schaden',rightText='Tempo 1,80'}}}
cb(tip,data); assert(count==1,count); cb(tip,data); assert(count==1,count)
SlashCmdList.VANITASCLASSFIT('tooltip details'); cb(tip,data); assert(count==2,count)
print('UI and tooltip cache smoke test passed')
