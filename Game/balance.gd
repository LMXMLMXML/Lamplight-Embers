extends RefCounted

const Roster=preload("res://roster.gd")
# Threat is allocated by rank. Species and formations vary within each budget.
const LIGHT=["buzz","spider","petal","whimsun","pooter"]
const LINE=["froggit","face","host","macfly","harpy","dance","vulture","lizard","seeker","pigron","gaze","wing"]
var selected=[]
var gathered=[0,0,0]
var modifier=1.0
var damage=0.0
var seed_value=0
var previous=[]
var key=[]
var preview=[]
var predicted=[0,0,0]
var base=15.0
var target=15.0
var spent=0
var limit=12
var spacing=2.5
var intensity=0.0
var stalled=0.0
var elapsed=0.0
var debt=0.0
var escalation=0
var penalty=0
var next_penalty=0

func interval(cycle):
    return 70.0 if cycle==0 else 70.0+15*pow(cycle,.7)-(14+cycle*2)

func weight(cycle,modules):
    var resources=.6*gathered[0]+1.2*gathered[1]+2.2*gathered[2]+8*modules
    return maxf(15,10+penalty+resources+roundf(cycle*(9+cycle*.15))+2*cycle)

func finish():
    if damage>200:
        modifier-=(damage-200)*.001
    elif damage<80:
        modifier+=.05+.1*(1-damage/80.0)
    else:
        modifier=lerpf(modifier,1,.5)
    modifier=clampf(modifier,.7,1.3)
    damage=0
    penalty=next_penalty
    next_penalty=0
    previous=selected.duplicate()
    key.clear()

func prepare(w):
    var cycle=(w.day-1)*5+w.wave_index-1
    var current=weight(cycle,w.caches+w.vault.owned.size())
    var signature=[cycle,current,modifier,w.crimson,seed_value]
    if key==signature: return
    key=signature
    base=current
    var rng=RandomNumberGenerator.new()
    rng.seed=seed_value+cycle*7919
    var counts=formation(cycle)
    var offset=[0,0,0]
    for k in cycle:
        var prior=formation(k)
        for r in 3: offset[r]+=ceili(prior[r]/7.0) if r==0 else prior[r]
    var pools=[LIGHT+Roster.Visitors.RANKS[0],LINE+Roster.Visitors.RANKS[1],Roster.Visitors.RANKS[2]]
    var groups=[]
    var groups_small=ceili(counts[0]/7.0)
    for j in groups_small:
        var count=int(counts[0]/groups_small)+int(j<counts[0]%groups_small)
        var species=pools[0][posmod((offset[0]+j)*7+seed_value,pools[0].size())]
        groups.append([species,count,0])
    for rank_id in [1,2]:
        var pool=pools[rank_id]
        for j in counts[rank_id]:
            var species=pool[posmod((offset[rank_id]+j)*7+seed_value,pool.size())]
            groups.append([species,1,rank_id])
    for n in range(groups.size()-1,0,-1):
        var idx=rng.randi_range(0,n)
        var tmp=groups[n]
        groups[n]=groups[idx]
        groups[idx]=tmp
    if w.wave_index==5: groups.append([Roster.NIGHT_LEAD[w.day-1],1,3])
    selected.clear()
    preview=[]
    predicted=[0,0,0]
    limit=6+int(cycle/4)
    spacing=minf(2.5,lerpf(2.55,1.47,cycle/34.0))
    var arrival=2.0
    var side=1 if rng.randi()%2 else -1
    spent=0
    for i in groups.size():
        var group=groups[i]
        var kind=group[0]
        var count=group[1]
        var rank_id=group[2]
        var slot=["pack","line","champion","sin"][rank_id]
        selected.append(kind)
        var life=durability(cycle,rank_id)
        if rank_id<3: spent+=roundi(life*10)*count
        if i and (i%2 or rng.randf()<.55): side=-side
        var offset_time=0.0
        for j in count:
            predicted[mini(2,rank_id)]+=1
            preview.append([arrival+offset_time,kind,side,26*rng.randi_range(-1,1),count,j,slot,i,life])
            if count>1: offset_time+=rng.randf_range(.115,.17)
        arrival+=spacing+offset_time*.5
    # The same regular forces precede a night duel. Never count its HP toward tomorrow.
    spent=roundi(spent/10.0)
    target=spent
    # Equipment and clear speed only move a small amount of pressure between lanes.
    # They cannot remove an escort, replace an elite, or lower the scheduled HP.
    var pressure=clampf((base*modifier-100)/600.0,0,1)
    limit+=roundi(pressure*2)

func formation(cycle):
    return [2+floori(cycle*1.35),1+int((cycle+1)/4),int(cycle/11)]

func durability(cycle,rank_id):
    return [snappedf(2.0+.085*cycle,.1),roundi(54+cycle*1.45),168+cycle*2,0][rank_id]

func heads(w):
    var count=0.0
    for m in w.swarm:
        if m.kind!="bolt" and m.health>0: count+=m.get("heads",1.0)
    return snappedf(count,.00001)

func begin():
    intensity=0
    elapsed=0
    stalled=0
    escalation=0
    debt=0
    damage=0

func monitor(w,dt):
    if w.wave_index==5 and w.combat.plan.is_empty() and w.swarm.any(func(m): return m.has("sin")): return
    elapsed+=dt
    if elapsed<12: return
    var active=ceili(heads(w))
    if active==0: return
    intensity=intensity*(1-dt*.5)-dt
    var threshold=50 if stalled>=12 else 20
    if intensity<=threshold:
        stalled+=dt
    elif intensity>=2*threshold:
        stalled=maxf(0,stalled-dt)
    if stalled<12 and debt==0: return
    debt+=dt
    if debt>=interval(w.waves_cleared)*.3 and next_penalty==0:
        next_penalty=40+ceili(.2*base)
    if stalled>=30+20*escalation and active<limit:
        var pool=[["spider","buzz","whimsun"],["vulture","froggit","pooter"],["harpy","host","macfly"],["lizard","gaze","seeker"]][mini(3,escalation)]
        for i in mini(2+escalation,limit-active):
            w.combat.add(w,pool[i%pool.size()],Vector2(10 if i%2 else 630,-46+i%4*16))
        escalation+=1
