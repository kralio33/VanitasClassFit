#!/usr/bin/env python3
"""Import WoWSims Forever JSON; no dependencies. Run outside the game."""
import argparse, json, pathlib, urllib.request, datetime, math, hashlib
URL='https://raw.githubusercontent.com/wowsims/forever/master/assets/database/db.json'
ROOT=pathlib.Path(__file__).resolve().parents[1]
STAT={0:'str',1:'agi',2:'sta',3:'int',4:'heal',5:'sp',13:'spi',14:'ap',15:'rap',17:'hit',18:'crit',19:'haste',22:'defense',23:'block',24:'block',25:'dodge',26:'parry',27:'armor',28:'armor',31:'mp5',38:'armor'}
SLOTS={1:1,2:2,3:3,4:15,5:5,6:9,7:10,8:6,9:7,10:8,11:11,12:13,14:18}
CLASSES={1:'WARRIOR',2:'PALADIN',3:'HUNTER',4:'ROGUE',5:'PRIEST',7:'SHAMAN',8:'MAGE',9:'WARLOCK',11:'DRUID'}
def lua(x):
    if isinstance(x,str): return '"'+x.replace('\\','\\\\').replace('"','\\"').replace('\n','\\n').replace('\r','\\r')+'"'
    if isinstance(x,bool): return str(x).lower()
    if isinstance(x,(int,float)) and math.isfinite(x): return str(x)
    if isinstance(x,list): return '{'+','.join(map(lua,x))+'}'
    if isinstance(x,dict): return '{'+','.join('['+lua(k)+']='+lua(v) for k,v in sorted(x.items()) if v is not None)+'}'
    raise ValueError(f'Unsupported value {x!r}')
def convert(db):
    zones={z['id']:z.get('name',str(z['id'])) for z in db.get('zones',[]) if 'id' in z}
    npcs={z['id']:z.get('name',str(z['id'])) for z in db.get('npcs',[]) if 'id' in z}
    for i in db['items']:
        if i.get('quality',0)<2 or i.get('randomSuffixOptions') or not i.get('id'): continue
        if i.get('sources') and all('pvp' in x for x in i['sources']): continue
        t=i.get('type'); w=i.get('weaponType'); h=i.get('handType'); rt=i.get('rangedWeaponType'); slots=[]; ic=4; sub=i.get('armorType',0)
        if t==13:
            ic=2; sub={1:1 if h==4 else 0,2:15,3:13,4:5 if h==4 else 4,6:6,8:10,9:8 if h==4 else 7}.get(w)
            slots=[17] if h==3 else [16] if h in (1,4) else [16,17] if h==2 else []
            if w in (5,7): ic=4; sub=0 if w==5 else 6; slots=[17]
        elif t==14:
            ic=2; sub={1:2,2:18,3:3,4:16,5:19}.get(rt); slots=[18]
            if rt in (6,7,8): ic=4; sub={6:8,7:7,8:9}[rt]
        elif t in SLOTS: slots=[SLOTS[t]]
        if not slots or sub is None: continue
        opts=i.get('scalingOptions',{}); base=opts.get('0')
        if not isinstance(base,dict): continue
        stats={}
        for k,v in base.get('stats',{}).items():
            key=STAT.get(int(k))
            if key: stats[key]=stats.get(key,0)+v
        sources=[]
        for s in i.get('sources',[]):
            for kind,v in s.items():
                if not isinstance(v,dict): continue
                zone=zones.get(v.get('zoneId')); boss=v.get('npcName') or npcs.get(v.get('npcId')) or v.get('otherName'); name=v.get('name') or boss
                if kind=='drop' and v.get('difficulty')==1: kind='dungeon'
                sources.append({'kind':kind,'zone':zone,'boss':boss,'text':', '.join(str(x) for x in (name,zone) if x) or kind,'faction':v.get('faction')})
        allowed=i.get('classAllowlist') or i.get('classAllowList') or []
        if allowed and any(x not in CLASSES for x in allowed): continue
        yield {'id':i['id'],'name':i['name'],'level':i.get('reqLvl',0),'phase':i.get('phase',0),'slots':slots,'ic':ic,'sub':sub,'stats':stats,'dps':base.get('unroundedDps',0),'sources':sources,'classes':{CLASSES[x]:True for x in allowed} if allowed else None,'effect':bool(i.get('itemEffects')),'faction':i.get('factionRestriction'),'twohand':h==4}
def main():
    p=argparse.ArgumentParser(); p.add_argument('--input',type=pathlib.Path); p.add_argument('--output',type=pathlib.Path,default=ROOT/'VanitasClassFit/Data/BiSData.lua'); a=p.parse_args()
    if a.input: raw=a.input.read_bytes()
    else:
        with urllib.request.urlopen(URL,timeout=90) as r: raw=r.read()
    db=json.loads(raw)
    rows=sorted(convert(db), key=lambda row: row['id'])
    if len(rows)<1000 or len({r['id'] for r in rows})!=len(rows) or len({slot for r in rows for slot in r['slots']})<15: raise SystemExit('Import aborted: too few items; old database preserved')
    out=a.output; out.parent.mkdir(parents=True,exist_ok=True); tmp=out.with_suffix('.tmp')
    tmp.write_text('-- WoWSims Forever, MIT; see THIRD_PARTY.md\nVCFBiSData = {date='+lua(datetime.datetime.now(datetime.timezone.utc).date().isoformat())+',sha256='+lua(hashlib.sha256(raw).hexdigest())+',count='+str(len(rows))+',items={\n'+',\n'.join(map(lua,rows))+'\n}}\n',encoding='utf-8'); tmp.replace(out); print(f'{len(rows)} items imported into {out}')
if __name__=='__main__': main()
