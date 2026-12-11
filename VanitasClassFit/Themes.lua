-- Shared visual tokens; no scoring or game actions.
local _, A = ...
local U = {}; VCF_UI=U
local function L(de,en) return GetLocale()=='deDE' and de or en end
U.L=L
U.media='Interface\\AddOns\\VanitasClassFit\\Media\\'
U.defaults={theme='dark',opacity=.96,modernTooltip=true,scoreBars=true,animatedPortrait=false,classBars=true,horizontal=false}
U.order={'dark','flat','classic'}
U.themes={
 dark={name='Vanitas Dark',bg={.055,.052,.075},surface={.09,.085,.12},edge={.25,.21,.33},accent={.77,.64,.93},muted={.69,.67,.76},track={.12,.115,.16}},
 flat={name='Modern Flat',bg={.055,.07,.085},surface={.085,.11,.14},edge={.22,.31,.39},accent={.43,.72,.92},muted={.67,.75,.81},track={.12,.17,.21}},
 classic={name='Classic Fantasy',bg={.105,.075,.045},surface={.16,.115,.065},edge={.39,.29,.15},accent={.87,.70,.41},muted={.78,.71,.58},track={.23,.17,.095}}
}
function U.Get()
 local db=VanitasClassFitDB or {}; local v=type(db.visual)=='table' and db.visual or {}
 if VanitasClassFitDB then VanitasClassFitDB.visual=v end
 for k,d in pairs(U.defaults) do if type(v[k])~=type(d) then v[k]=d end end
 if not U.themes[v.theme] then v.theme='dark' end
 if v.opacity~=v.opacity then v.opacity=.96 end
 v.opacity=math.max(.25,math.min(1,v.opacity)); return v
end
function U.Theme() return U.themes[U.Get().theme] end
function U.Tint(t,c,a) if t then t:SetColorTexture(c[1],c[2],c[3],a or 1) end end
function U.Text(t,c) if t then t:SetTextColor(c[1],c[2],c[3]) end end
function U.ScoreColor(score)
 if score>=70 then return .48,.83,.59 elseif score>=40 then return .91,.76,.43 end
 return .90,.48,.43
end
function U.ScoreTexture(score,ring)
 if type(score)~='number' or score~=score then return '' end
 local n=math.floor(math.max(0,math.min(100,score))/5)
 return '|T'..U.media..(ring and 'FitRing' or 'FitBar')..string.format('%02d',n)..(ring and ':42:42:0:0' or ':8:64:0:0')..'|t'
end
function U.ClassIcon(token,size)
 local c=CLASS_ICON_TCOORDS and CLASS_ICON_TCOORDS[token]
 if not c then return '' end
 return string.format('|TInterface\\GLUES\\CHARACTERCREATE\\UI-CHARACTERCREATE-CLASSES:%d:%d:0:0:256:256:%d:%d:%d:%d|t ',size or 14,size or 14,math.floor(c[1]*256+.5),math.floor(c[2]*256+.5),math.floor(c[3]*256+.5),math.floor(c[4]*256+.5))
end
function U.Panel(f)
 local p=U.Theme(); local v=U.Get()
 if f.SetBackdrop then
  f:SetBackdrop({bgFile='Interface\\Buttons\\WHITE8X8',edgeFile='Interface\\Buttons\\WHITE8X8',edgeSize=1})
  f:SetBackdropColor(p.bg[1],p.bg[2],p.bg[3],v.opacity); f:SetBackdropBorderColor(unpack(p.edge))
 end
end
function U.Apply()
 if InCombatLockdown and InCombatLockdown() then return false end
 if VCF_Party and VCF_Party.active then VCF_Party.Layout(); VCF_Party.Refresh(true); VCF_Party.RefreshLoot() end
 if U.RefreshTooltips then U.RefreshTooltips() end
 if U.settings and U.settings:IsShown() then U.UpdateSettings() end
 return true
end
function U.Set(k,value)
 if InCombatLockdown and InCombatLockdown() then print(L('VCF: Design außerhalb des Kampfes ändern.','VCF: Change design outside combat.')); return false end
 if U.defaults[k]==nil or type(value)~=type(U.defaults[k]) then return false end
 U.Get()[k]=value; U.Get(); U.Apply(); return true
end
