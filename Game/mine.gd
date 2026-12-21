extends RefCounted
const NAMES=["风化层","页岩层","晶洞层","地核层"]
const RED=["82424b","794039","684060","933633"]
const PURPLE=["483773","32487b","38606b","5e3274"]
const HARD=[2,5,12,26,56]
# kind: 0 rock, 1 iron, 2/3 regional, 4 water, 5 cobalt,
# 6 switch, 7 relic, 8 equipment cache, 9 sealed vault stone.
static func build(seed_value:int):
    var rng=RandomNumberGenerator.new()
    rng.seed=seed_value
    var crimson=rng.randi_range(0,1)==1
    var noise=FastNoiseLite.new()
    noise.seed=seed_value
    noise.frequency=.12
    var cells={}
    var borders={}
    var caves=[]
    var games=[0,1,2,3,4,5]
    var holes={}
    for layer in 4:
        var game=games.pop_at(rng.randi_range(0,games.size()-1))
        var side=1 if rng.randi_range(0,1) else -1
        var y=rng.randi_range([11,19,30,41][layer],[12,23,33,42][layer])
        var center=Vector2i(13+side*rng.randi_range(6,9),y)
        caves.append({"center":center,"item":game*3+rng.randi_range(0,2),"found":false,"taken":false})
        for dy in range(-2,3):
            var extent=2 if abs(dy)==2 else 4
            for dx in range(-extent,extent+1):
                holes[center+Vector2i(dx,dy)]=true
        var pocket=Vector2i(13-side*rng.randi_range(6,9),y)
        for dir in [Vector2i.ZERO,Vector2i.UP,Vector2i.DOWN,Vector2i.LEFT,Vector2i.RIGHT]:
            holes[pocket+dir]=true
    # Preserve 1400 solid cells. Allocate the remaining edge cuts to the ends.
    var trim=1600-holes.size()-1400
    for y in range(6,46):
        var left=-6
        var right=33
        var cut=mini(trim,[6,4,2,1][y-6] if y<10 else (3 if y==45 else 0))
        left+=cut
        right-=cut
        trim-=cut*2
        borders[y]=Vector2i(left,right)
    while trim>0:
        var y=rng.randi_range(10,44)
        var edge=borders[y]
        if edge.x< -4 and rng.randi_range(0,1):
            edge.x+=1
        elif edge.y>31:
            edge.y-=1
        else:
            continue
        trim-=1
        borders[y]=edge
    for y in range(6,46):
        var layer=band(y)
        for x in range(borders[y].x,borders[y].y+1):
            var p=Vector2i(x,y)
            if holes.has(p):
                continue
            var hardness=clampi(layer+roundi(noise.get_noise_2d(p.x+67,p.y)*1.7),0,4)
            var life=HARD[hardness]
            cells[p]=[life,0,-1 if crimson else 1,life,layer,hardness]
    # The stepped roof and floor also close the corners of the narrow upper
    # and lower rooms. Both three-tile-wide side openings remain excavatable.
    for cave in caves:
        for offset in shell():
            cells[cave.center+offset][1]=9
    # Keep a four-iron tutorial vein and the two optional world mechanics.
    for x in range(borders[6].x,borders[6].y+1):
        cells[Vector2i(x,6)][1]=9
    cells.erase(Vector2i(13,6))
    for y in range(7,11):
        cells[Vector2i(13,y)]=[2,1,-1 if crimson else 1,2,0,0]
    for pair in [[10 if crimson else 16,8,2 if crimson else 3],[6,37,6],[20,37,6],[13,43,7]]:
        cells[Vector2i(pair[0],pair[1])][1]=pair[2]
    for layer in 4:
        for side in [-1,1]:
            var options=[]
            for p in cells:
                if cells[p][4]==layer and cells[p][1]==0 and (p.x-13)*side>=3 and p.y>8:
                    options.append(p)
            cells[options[rng.randi_range(0,options.size()-1)]][1]=8
    var pool=[]
    for p in cells:
        if cells[p][1]==0 and p.y>=7 and p.y<45 and p.x>borders[p.y].x and p.x<borders[p.y].y:
            pool.append(p)
    var rim=[]
    for y in borders:
        rim.append(Vector2i(borders[y].x-1,y))
        rim.append(Vector2i(borders[y].y+1,y))
    for x in range(-6,34):
        rim.append(Vector2i(x,5))
        rim.append(Vector2i(x,46))
    var centers=spread(cells,pool,rim,rng,1,roundi(cells.size()*.010),[Vector2i(13,8)],[])
    # Apply the 10% reduction before growing connected veins.
    for i in floori((centers.size()-.001)*.1):
        var removed=centers.pop_at(rng.randi_range(1,centers.size()-1))
        cells[removed][1]=0
    for center in centers.slice(1):
        var size=roundi(1.5+(center.y-5)*rng.randf_range(.19,.21))
        var vein=[center]
        for attempt in 50:
            if vein.size()>=size: break
            var at=vein[rng.randi_range(0,vein.size()-1)]
            var start=rng.randi_range(0,3)
            for j in 4:
                var p=at+[Vector2i.LEFT,Vector2i.RIGHT,Vector2i.UP,Vector2i.DOWN][(start+j)%4]
                if cells.has(p) and cells[p][1]==0:
                    cells[p][1]=1
                    vein.append(p)
                    break
    var singles=roundi(cells.size()*.008)
    spread(cells,pool,rim,rng,4,singles,[],centers)
    spread(cells,pool,rim,rng,5,singles,[],centers)
    return [cells,borders,crimson,caves]

static func band(y):
    return int(y>=16)+int(y>=27)+int(y>=37)

# Repulsion between deposits and from the boundary, in tile coordinates.
# The rim is static, so reuse its contribution when a cell is visited again.
static func spread(cells,pool,rim,rng,kind,count,points,iron):
    var field={}
    var available=pool.filter(func(p): return cells[p][1]==0)
    while points.size()<count:
        var p=available.pop_at(rng.randi_range(0,available.size()-1))
        cells[p][1]=kind
        points.append(p)
    var order=range(1 if kind==1 else 0,count)
    var movement=Vector2.ZERO
    var average=Vector2.ZERO
    var quiet=0
    for iteration in 100:
        for j in range(order.size()-1,0,-1):
            var k=rng.randi_range(0,j)
            var temp=order[j]
            order[j]=order[k]
            order[k]=temp
        for i in order:
            var p=points[i]
            if not field.has(p):
                var edge=Vector2.ZERO
                for q in rim:
                    var d=Vector2(p-q)
                    var strength=.02*(500+2*(q.y-5)) if kind==1 else (22 if kind==4 else 20)
                    var push=strength/(d.length_squared()*d.length())
                    if push>=(.002 if kind==1 else .001):
                        edge+=d.normalized()*push
                field[p]=edge
            var force=field[p]
            for q in points:
                if p==q: continue
                var d=Vector2(p-q)
                var y=q.y-5
                var strength=20+5*roundi(y*.2)
                if kind==4: strength=30+roundi(y*.5)
                if kind==5: strength=100+2*y
                var push=strength/d.length_squared()
                if push>=(.02 if kind==1 else (.001 if kind==4 else .01)):
                    force+=d.normalized()*push
            for q in iron:
                var d=Vector2(p-q)
                var push=(5.0/d.length() if kind==4 else 10.0)/d.length_squared()
                if push>=.001: force+=d.normalized()*push
            if force.length()<=.2: continue
            var step=Vector2i(force.normalized().round())
            var dest=p+step
            if cells.has(dest) and cells[dest][1]==0:
                cells[p][1]=0
                cells[dest][1]=kind
                points[i]=dest
                movement+=Vector2(step)
        average=(average+movement)*.5
        if movement.distance_to(average)<1:
            quiet+=1
            if quiet>=5 and kind!=1: break
    return points

static func shell():
    var offsets=[]
    for side in [-1,1]:
        for x in range(-4,5):
            offsets.append(Vector2i(x,side*(3 if abs(x)<=2 else 2)))
    return offsets
