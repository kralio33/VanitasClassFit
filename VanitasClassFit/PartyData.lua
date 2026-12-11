local _, A = ...
VCF_Party=A
A.VERSION = '2.0.0-alpha.2'
A.defaults = {x=32,y=-180,scale=1,locked=true,showPlayer=false,replace=false,share=false,portrait=true,xp=true,loot=true,compact=false,buffs=false,cast=false,pet=false,showTarget=false,hold=12}
A.de = GetLocale() == 'deDE'
function A.L(de,en) if A.de then return de else return en end end
function A.Plain(v)
    if issecretvalue and issecretvalue(v) then return nil end
    return v
end
function A.Call(fn,...)
    if type(fn) ~= 'function' then return nil end
    local ok,a,b,c,d,e,f,g = pcall(fn,...)
    if ok then return a,b,c,d,e,f,g end
end
function A.Number(v) v=A.Plain(v); if type(v)=='number' and v==v and v>=0 and v<1e10 then return v end end
function A.String(v) v=A.Plain(v); if type(v)=='string' then return v end end
function A.Identity(unit)
    local name,realm=A.Call(UnitFullName,unit)
    name,realm=A.String(name),A.String(realm)
    if not name or name=='' then return nil end
    if not realm or realm=='' then realm=A.String(A.Call(GetNormalizedRealmName)) end
    if not realm or realm=='' then return nil end
    return (name..'-'..realm:gsub('%s','')):lower()
end
function A.XP()
    local xp,max=A.Number(A.Call(UnitXP,'player')),A.Number(A.Call(UnitXPMax,'player'))
    if xp and max and max>0 and xp<=max then return xp,max end
end
function A.Focus(groups)
    local best, highest, tied, total = nil,0,false,0
    for _,g in ipairs(groups) do
        local n=A.Number(g.points)
        if n and n==math.floor(n) then
            total=total+n
            if n>highest then best,highest,tied=g.name,n,false elseif n==highest and n>0 then tied=true end
        end
    end
    if highest==0 then return A.L('Keine Talente','No talents'),total end
    if tied then return A.L('Gemischt','Mixed'),total end
    return best,total
end
function A.TalentFocus()
    local T,S=C_Traits,C_SpecializationInfo
    if not T then return nil end
    local config
    if S then
        local group=A.Number(A.Call(S.GetActiveSpecGroup))
        if group then config=A.Number(A.Call(S.GetCombatConfigIDForSpecGroup,group)) end
    end
    if not config and C_ClassTalents then config=A.Number(A.Call(C_ClassTalents.GetActiveConfigID)) end
    if not config then return nil end
    local info=A.Plain(A.Call(T.GetConfigInfo,config))
    if type(info)~='table' or type(info.treeIDs)~='table' then return nil end
    local tree=A.Number(info.treeIDs[1]); if not tree then return nil end
    local display=A.Plain(A.Call(T.GetGroupDisplayInfoByTreeID,tree))
    if type(display)~='table' then return nil end
    local ids,names={},{}
    for _,g in ipairs(display) do
        local id,name=A.Number(g.groupID),A.String(g.displayName)
        if id and name and name~='' then ids[#ids+1]=id; names[id]=name end
    end
    if #ids~=3 then return nil end -- avoid guessing on non-class or legacy trees
    local currency=A.Plain(A.Call(T.GetGroupCurrencyInfo,config,ids))
    if type(currency)~='table' then return nil end
    local groups,seen={},{}
    for _,g in ipairs(currency) do
        local id=A.Number(g.traitNodeGroupID)
        local c=type(g.currencyInfos)=='table' and g.currencyInfos[1]
        local spent=c and A.Number(c.spent)
        if id and names[id] and spent and not seen[id] then
            seen[id]=true; groups[#groups+1]={name=names[id],points=spent}
        end
    end
    if #groups~=3 then return nil end
    return A.Focus(groups)
end
function A.LocalData()
    local xp,max=A.XP()
    local spec,points,index=A.Call(VCF_API and VCF_API.talentFocus)
    if not spec and not points then spec,points=A.Call(A.TalentFocus) end
    return {level=A.Number(A.Call(UnitLevel,'player')),xp=xp,max=max,spec=A.String(spec),points=A.Number(points),index=A.Number(index)}
end
function A.ClassColor(token)
    local c=token and RAID_CLASS_COLORS and RAID_CLASS_COLORS[token]
    if c then return c.r,c.g,c.b end
    return .78,.75,.68
end
function A.Print(msg) print('|cFFD7B477Vanitas Party Frames:|r '..msg) end
