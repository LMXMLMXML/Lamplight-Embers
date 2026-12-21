extends RefCounted

# Default containment rig from templer_transform. Coordinates are y-up until draw.
const BASE="res://art/love/contained"
const PERIOD=4.0
const CLOSED="head/open eyes_closed"
const HALF="head/open eyes_half"
const MOUTH="open mouth"
const SMILE="smile 2"
var material:CanvasTexture
var bones=[]
var pose:Array[Transform2D]=[]
var uvs=PackedVector2Array()
var links=PackedInt32Array()
var influence=PackedInt32Array()
var local=PackedVector2Array()
var weights=PackedFloat32Array()
var positions=PackedVector2Array()
var groups=[]
var variants=[]
var blink={}

func atlas():
    var lines=FileAccess.get_file_as_string(BASE+".txt").replace("\r","").split("\n")
    var result={}
    for i in lines.size():
        if not lines[i].begins_with("  rotate:"): continue
        var xy=lines[i+1].get_slice(":",1).split_floats(",")
        var size=lines[i+2].get_slice(":",1).split_floats(",")
        result[lines[i-1]]=[Vector2(xy[0],xy[1]),Vector2(size[0],size[1]),lines[i].ends_with("true")]
    return result

func prepare():
    if material: return
    var path=BASE+".png"
    var img=load(path).get_image() if ResourceLoader.exists(path) else Image.load_from_file(path)
    if img.is_compressed(): img.decompress()
    material=CanvasTexture.new()
    material.diffuse_texture=ImageTexture.create_from_image(img)
    material.texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR
    var data=JSON.parse_string(FileAccess.get_file_as_string(BASE+".json"))
    var anim=data.animations["0_default"]
    blink=anim.slots
    var indices={}
    for b in data.bones:
        indices[b.name]=bones.size()
        var tracks={}
        for kind in anim.bones.get(b.name,{}):
            var keys=anim.bones[b.name][kind]
            if b.name!="root" and keys.size()==2 and keys[0].get("curve","")=="stepped": continue
            tracks[kind]=keys
        bones.append([indices.get(b.get("parent",""),-1),Vector2(b.get("x",0),b.get("y",0)),b.get("rotation",0),tracks])
    pose.resize(bones.size())
    var regions=atlas()
    for slot in data.slots:
        var key=slot.name
        if not data.skins.default.has(key): continue
        var name=slot.get("attachment",key)
        var mesh=data.skins.default[key][name]
        var region=regions[name]
        var first=uvs.size()
        var v=mesh.vertices
        var k=0
        for j in range(0,mesh.uvs.size(),2):
            var uv=Vector2(mesh.uvs[j],mesh.uvs[j+1])*region[1]
            # The packed atlas rotates 16 regions a quarter turn.
            if region[2]: uv=Vector2(uv.y,region[1].x-uv.x)
            uvs.append((region[0]+uv)/Vector2(img.get_size()))
            var n=int(v[k])
            k+=1
            links.append(n)
            for b in n:
                influence.append(int(v[k]))
                local.append(Vector2(v[k+1],v[k+2]))
                weights.append(v[k+3])
                k+=4
        assert(k==v.size())
        var triangles=PackedInt32Array()
        for vertex in mesh.triangles: triangles.append(first+int(vertex))
        groups.append([key,triangles])
    positions.resize(uvs.size())
    # The three eyelid states and two mouth shapes share the same skinned vertices.
    for flags in 6:
        var triangles=PackedInt32Array()
        for group in groups:
            if group[0]==HALF and flags%3!=1: continue
            if group[0]==CLOSED and flags%3!=2: continue
            if group[0]==MOUTH and flags>=3: continue
            if group[0]==SMILE and flags<3: continue
            triangles.append_array(group[1])
        variants.append(triangles)

func sample(keys,t,channel,initial):
    var i=0
    while i+1<keys.size() and t>=keys[i+1].time: i+=1
    var a=keys[i]
    var x=a.get(channel,initial)
    if i+1==keys.size() or a.get("curve","")=="stepped": return x
    var b=keys[i+1]
    return lerpf(x,b.get(channel,initial),clampf((t-a.time)/(b.time-a.time),0,1))

func frame(t,angles,stretch):
    for i in bones.size():
        var b=bones[i]
        var tracks=b[3]
        var offset=b[1]
        var rotation=b[2]+angles.get(i,0.0)
        var s=stretch.get(i,Vector2.ONE)
        var shear=Vector2.ZERO
        if tracks.has("translate"):
            offset+=Vector2(sample(tracks.translate,t,"x",0),sample(tracks.translate,t,"y",0))
        if tracks.has("rotate"): rotation+=sample(tracks.rotate,t,"angle",0)
        if tracks.has("scale"):
            s*=Vector2(sample(tracks.scale,t,"x",1),sample(tracks.scale,t,"y",1))
        if tracks.has("shear"):
            shear=Vector2(sample(tracks.shear,t,"x",0),sample(tracks.shear,t,"y",0))
        var x=Vector2.from_angle(deg_to_rad(rotation+shear.x))*s.x
        var y=Vector2.from_angle(deg_to_rad(rotation+90+shear.y))*s.y
        var xf=Transform2D(x,y,offset)
        pose[i]=pose[b[0]]*xf if b[0]>=0 else xf
    var k=0
    for j in links.size():
        var v=Vector2.ZERO
        for n in links[j]:
            v+=(pose[influence[k]]*local[k])*weights[k]
            k+=1
        positions[j]=v

func attached(slot,t):
    var active=false
    for cue in blink[slot].attachment:
        if cue.time>t: break
        active=cue.name!=null
    return active

func render(w,p,scale,t,angles,stretch,smile,shade=Color.WHITE):
    prepare()
    t=fposmod(t,PERIOD)
    frame(t,angles,stretch)
    var state=2 if attached(CLOSED,t) else (1 if attached(HALF,t) else 0)
    if smile: state+=3
    w.draw_set_transform(p+Vector2(0,202*scale),0,Vector2(scale,-scale))
    RenderingServer.canvas_item_add_triangle_array(w.get_canvas_item(),variants[state],positions,PackedColorArray([shade]),uvs,PackedInt32Array(),PackedFloat32Array(),material.get_rid())
    w.draw_set_transform(Vector2.ZERO)

# Pose offsets from the containment loop. Shoulder and elbow angles are relative
# to their own parents. The long hair follows the head with a small lag.
#          waist  head   hanging arm   raised arm   hair spread   pool
const CAST=[
    [ -4,   -8,      -7,  -9,       7,  -9,        3,   .04], # 引梦
    [  7,    5,     -38, -21,       5, -15,       11,   .10], # 绕指
    [-13,   11,      16,  11,      -5,  11,        4,  -.13], # 追逐
    [  8,  -16,      -9, -12,      14, -21,        8,   .07], # 魅影
    [ -3,   -4,     -29, -32,      16, -66,       16,   .06], # 交缠
    [ -9,    9,      10,  -8,       4, -43,        3,   .18], # 拥吻
    [  2,    5,     -52, -39,      22, -75,       18,   .12], # 花房
    [  5,  -11,      -6, -10,      -6,   9,       -3,   .23], # 沉梦
    [  0,    9,     -49, -52,      26, -98,       15,   .18]  # 永不醒来
]

func draw(w,m,p,diameter):
    var id=3*m.tier+m.step
    var move=CAST[id]
    var prep=0.0
    var release=0.0
    var beat=0.0
    var drift=0.0
    if m.phase=="warn":
        prep=smoothstep(.1,1,m.time/m.duration[0])
    elif m.phase=="attack":
        var u=clampf(m.time/m.duration[1],0,1)
        prep=1-smoothstep(0,.29,u)
        var reach=smoothstep(0,.27,u)*(1-smoothstep(.76,1,u))
        beat=sin(PI*u)*cos(TAU*(m.beats.size()+1)*u)
        release=reach*(.92+.08*beat)
        drift=sin(u*TAU)*reach
        if m.interrupted:
            release*=.36
            drift*=.32
    var lean=move[0]*release+3*prep
    if id in [2,5]: lean*=-m.dir
    var spread=move[6]*release-2*prep
    var angles={
        3:lean, 4:move[1]*release-5*prep, 44:-.68*lean-4*drift,
        22:move[2]*release+3*prep,
        23:move[3]*release+beat*6, 24:drift*10,
        27:move[4]*release+prep*2,
        28:move[5]*release+beat*4, 29:drift*8,
        45:-spread*.55, 46:-spread, 47:-spread-4*drift,
        48:spread*.55, 49:spread, 50:spread, 52:spread+4*drift
    }
    var stretch={
        3:Vector2(1-.06*prep+.04*release,1+.04*prep),
        5:Vector2(1-.03*release,1+move[7]*release+.05*prep)
    }
    var scale=(.243+.015*m.tier)*diameter/(88+12*m.tier)
    # Keep the crest clear of the subtitle strip at the apex of the orbit.
    p.y+=11.5*smoothstep(0.0,1.0,clampf((129.0-p.y)/32.0,0,1))
    render(w,p,scale,m.age,angles,stretch,release>.5 and id in [0,3,7])

func apparition(w,m,p,u):
    var alpha=.6*sin(PI*u)
    render(w,p,.18,m.age+.4,{4:-5.0},{5:Vector2(1,.83+.3*u)},false,Color(1,.8,.65,alpha))

# Give the amber shots a translucent rim and preserve the six-pixel hit radius.
func projectile(w,b):
    var p=b.pos
    var v=b.dir
    var wing=v.orthogonal()
    var rim=Color("6d2b3a")
    var glass=Color("fff1c2")
    var c=b.color
    for j in range(1,5):
        var q=p-v*(4+j*3)+wing*(sin(b.time*19-j*.78)*j*.6)
        w.draw_circle(q,3.7-.63*j,Color(c,.72-.13*j))
    match b.shape:
        "heart":
            for i in 2:
                var ink=rim if i==0 else c
                for side in [-1,1]:
                    w.draw_circle(p+Vector2(side*2.7,-1.6),4.2-i,ink)
                var r=6.2-i
                w.draw_colored_polygon(PackedVector2Array([p+Vector2(-r,0),p+Vector2(0,r+.7),p+Vector2(r,0)]),ink)
        "flower":
            for j in 5:
                var tip=p+Vector2.from_angle(b.time*4+j*TAU/5)*4
                w.draw_circle(tip,3.7,rim)
                w.draw_circle(tip,3,c)
            w.draw_circle(p,3,glass)
        _:
            w.draw_line(p,p-v*6,rim,7)
            w.draw_circle(p,6.2,rim)
            w.draw_line(p,p-v*6,c,5)
            w.draw_circle(p,5.3,c)
            w.draw_arc(p,4.3,.42,1.74,8,Color("ee6046"),1.35)
    w.draw_circle(p-Vector2(2.6,2.4),1.3,glass)

func thread(w,m,p,q,u):
    var lane=PackedVector2Array()
    var side=p.direction_to(q).orthogonal()
    var strength=sin(PI*u)
    for j in 25:
        var a=j/24.0
        var bend=sin(a*PI)*sin(a*TAU*1.6-m.age*8)*(4+7*strength)
        lane.append(p.lerp(q,a)+side*bend)
    w.draw_polyline(lane,Color("6c2239",1-u),5+strength*3,true)
    w.draw_polyline(lane,Color(m.color,1-u*u),2+strength*3,true)
    w.draw_polyline(lane,Color("ffe2b5",1-u),1,true)
    for j in range(4,24,6):
        var drip=lane[j]+Vector2(0,4+(j%5)*strength)
        w.draw_line(lane[j],drip,Color(m.color,1-u),2)
        w.draw_circle(drip,2,Color(m.color,1-u))
