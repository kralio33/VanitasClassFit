local _, A = ...
A.prefix='VCFParty2'
A.peers={}
local function clean(s)
    s=A.String(s) or ''
    s=s:gsub('[%c|;]','')
    if #s>100 then return '' end
    return s
end
function A.Encode(d)
    return table.concat({'2',d.level or 0,d.xp or -1,d.max or -1,d.points or -1,d.index or 0,clean(d.spec)},';')
end
function A.Decode(msg)
    msg=A.Plain(msg); if type(msg)~='string' or #msg>240 then return nil end
    local l,x,m,p,i,s=msg:match('^2;(%d+);(-?%d+);(-?%d+);(-?%d+);(%d+);([^;]*)$')
    i=tonumber(i)
    l,x,m,p=tonumber(l),tonumber(x),tonumber(m),tonumber(p)
    if not i or i>3 or not l or l<1 or l>255 or not x or not m or not p or p< -1 or p>1000 or #s>100 or s~=clean(s) then return nil end
    if not ((x==-1 and m==-1) or (x>=0 and m>0 and x<=m and m<1e10)) then return nil end
    return {level=l,xp=x>=0 and x or nil,max=m>0 and m or nil,points=p>=0 and p or nil,spec=s~='' and s or nil,index=i>0 and i or nil}
end
function A.Channel()
    if LE_PARTY_CATEGORY_INSTANCE and IsInGroup(LE_PARTY_CATEGORY_INSTANCE) and not IsInRaid(LE_PARTY_CATEGORY_INSTANCE) then return 'INSTANCE_CHAT' end
    if IsInGroup() and not IsInRaid() then return 'PARTY' end
end
function A.SyncInit()
    if C_ChatInfo then
        local ok=A.Call(C_ChatInfo.RegisterAddonMessagePrefix,A.prefix)
        A.syncOK=ok~=nil and ok~=false
    end
end
function A.Send(force)
    if not A.db or not A.db.share or not A.syncOK then return end
    local channel=A.Channel(); if not channel then return end
    local now=GetTime()
    if A.lastSend and now-A.lastSend<2 then return end
    local d=A.localData or A.LocalData(); if not d.level or d.level<1 then return end
    local msg=A.Encode(d)
    if not force and msg==A.lastPayload and now-(A.lastSend or 0)<15 then return end
    A.lastSend,A.lastPayload=now,msg
    A.Call(C_ChatInfo.SendAddonMessage,A.prefix,msg,channel)
end
function A.Receive(prefix,msg,channel,sender)
    prefix,channel=A.Plain(prefix),A.Plain(channel); if prefix~=A.prefix or channel~=A.Channel() then return end
    sender=A.String(sender); if not sender then return end
    if not sender:find('-',1,true) then
        local realm=A.String(A.Call(GetNormalizedRealmName)); if not realm then return end
        sender=sender..'-'..realm
    end
    sender=sender:gsub('%s',''):lower()
    local unit
    for i=1,4 do local u='party'..i; if A.Identity(u)==sender then unit=u; break end end
    if not unit then return end
    local d=A.Decode(msg); if not d then return end
    local l=A.Number(A.Call(UnitLevel,unit)); if l and l>0 and d.level~=l then return end
    d.time=GetTime(); A.peers[sender]=d
end
function A.Peer(unit)
    local id=A.Identity(unit); if not id then return nil end
    local d=A.peers[id]
    if not d or GetTime()-d.time>45 then return nil end
    local l=A.Number(A.Call(UnitLevel,unit))
    if l and l>0 and l~=d.level then return nil end
    return d
end
function A.Prune()
    local keep={}
    for i=1,4 do local id=A.Identity('party'..i); if id and A.peers[id] then keep[id]=A.peers[id] end end
    A.peers=keep
end
