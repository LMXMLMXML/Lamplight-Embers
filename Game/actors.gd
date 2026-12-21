extends Node2D
var game
var cache = {}
var gallery = []
func _ready():
    texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
    material = ShaderMaterial.new()
    material.shader = preload("res://creature.gdshader")
    set_palette(game.crimson)

func set_palette(red):
    var colors = ["160f22","552235","b54753","ff9466","ffe4b0"] if red else ["100f24","372451","8056ab","c397f5","eae5ff"]
    var names = ["ink","shadow","midtone","bright","sky"]
    for i in names.size():
        material.set_shader_parameter(names[i],Color(colors[i]))

# Isolate each atlas region so outline sampling cannot pick up the next frame.
var images = {}
func frame_texture(f,padding):
    var key = f[4]
    var region = Rect2i(f[0],f[1],f[2],f[3])
    if not images.has(key):
        var path = "res://art/"+key+".png"
        var img = load(path).get_image() if FileAccess.file_exists(path+".import") and ResourceLoader.exists(path) else Image.load_from_file(path)
        if img.is_compressed():
            img.decompress()
        img.convert(Image.FORMAT_RGBA8)
        images[key] = img
        cache[key] = {}
    if not cache[key].has(region):
        var padded = Image.create(region.size.x+2*padding,region.size.y+2*padding,false,Image.FORMAT_RGBA8)
        padded.blit_rect(images[key],region,Vector2i(padding,padding))
        cache[key][region]=ImageTexture.create_from_image(padded)
    return cache[key][region]

func _draw():
    if gallery.size():
        for m in gallery:
            render(m)
        return
    if game.mode!="siege" or game.frozen:
        return
    draw_set_transform(Vector2(-round(game.camera_x),-round(game.camera_y)))
    for m in game.swarm+game.combat.deaths:
        if m.has("role") and not m.hide and not m.has("sin"):
            render(m)
    for m in game.swarm:
        if m.get("style","")=="nerve" and m.health>0:
            var iris=frame_texture([0,0,34,34,"visitors/NPC_267"],4)
            var r=10.5 if m.launched else 9.5
            draw_texture_rect(iris,Rect2(m.pos-Vector2.ONE*r,Vector2.ONE*2*r),false,Color(1,.15 if m.launched else 0,.25))

func brain_poses(m,tex,center,size,scroll,mod):
    var brain=game.combat.Roster.Brain
    var open=m.enraged and m.health>0
    var lean=sin(m.age*4.2)*.06
    var beat=sin(m.anim_time*(12 if open else 7))
    var stretch=Vector2(1+beat*.025,1-beat*.024)
    if open and m.phase in ["warn","attack"] and gallery.is_empty():
        var u=clampf(m.time/brain.delay(m),0,1) if m.phase=="warn" else 1.0
        var dash=clampf(m.time/brain.dash_time(m),0,1) if m.phase=="attack" else 0.0
        var opacity=smoothstep(0,.2,u)*(.5+.12*beat)*(1-smoothstep(.54,.95,dash))
        var radius=brain.RANGE+9*smoothstep(0,1,u)-(brain.RANGE+9-brain.CONTACT)*dash*dash
        for lane in 3:
            if lane==m.lane: continue
            var p=brain.point(lane,radius)
            draw_set_transform(scroll+p,lean,stretch)
            draw_texture_rect(tex,Rect2(-center,size),false,Color(1,.06,0,opacity))
        if dash>0:
            stretch+=Vector2(-.08,.16)*dash
            lean+=(brain.MIRROR[m.lane]+PI*.5)*dash*.32
        else:
            stretch+=Vector2(.08,-.075)*u
    var p=m.pos
    if m.health<=0:
        p.y+=m.time*18
        lean+=m.time*m.side*1.2
    elif m.stun>0: p.x+=sin(m.age*62)
    elif m.phase!="attack": p.y+=sin(m.age*4.2)*2.1
    draw_set_transform(scroll+p,lean,stretch)
    draw_texture_rect(tex,Rect2(-center,size),false,mod)
    draw_set_transform(scroll)

func render(m):
    var clips = game.combat.clips[m.kind]
    var anim = m.state
    if m.stun>0 and m.health>0 and clips.has("hit"):
        anim = "hit"
    var clip = clips.get(anim,clips[game.combat.Roster.TYPES[m.kind][1]])
    var progress=m.time if m.health<=0 else m.anim_time
    var idx=int(progress*clip[0])
    if m.health>0 and m.phase=="attack" and anim=="cast" and game.combat.Roster.Visitors.TYPES.has(m.kind):
        # Follow the active part of the strike. Keep long airborne loops independent.
        var duration=m.get("strike_time",0.0)
        if duration: idx=mini(clip[1].size()-1,int(m.time*clip[1].size()/duration))
    var dead = m.health<=0
    var f = clip[1][mini(idx,clip[1].size()-1) if dead else idx%clip[1].size()]
    if m.kind=="host" and m.state=="cast" and m.time>.12:
        f = clip[1].back()
    var scale_px = game.combat.Roster.TYPES[m.kind][7]*game.combat.Roster.SIZE[m.rank]*m.get("pack_scale",1.0)
    if gallery.size() and m.kind in game.combat.Roster.Visitors.TYPES: scale_px=minf(scale_px,43.0/maxf(f[7],f[8]))
    var pad = ceili(2.0/scale_px)
    var tex = frame_texture(f,pad)
    var flip = m.side>0
    if m.kind in ["demon_eye","walker_z","bone_guard","stinger","demon","dog_guard","macfly","harpy","pigron","face","yeti","vulture"]:
        flip = not flip
    var alpha = clampf(1.0-m.time/.75,0,1) if dead else 1.0
    var warmth = clampf(1.0-m.pos.distance_to(game.BEACON)/215,0,1) if gallery.is_empty() else 0.0
    var profile = 1.0
    if m.kind in ["buzz","pooter","spider","devourer","crimera","face"]:
        profile = .1
    if m.kind in ["froggit","dance","whimsun"]:
        profile = .32
    if m.kind=="fishron":
        profile = .55
    if m.kind=="gaze":
        profile = .77
    if m.get("sin",0)==7: profile=.01
    var mod = Color(profile,clampf(m.glow/.07,0,1),warmth,alpha)
    var size = tex.get_size()*scale_px
    var center = (Vector2(f[5],f[6]-f[8]*.5)+Vector2.ONE*pad)*scale_px
    if m.role=="brain":
        var origin=Vector2.ZERO if gallery.size() else Vector2(-round(game.camera_x),-round(game.camera_y))
        brain_poses(m,tex,center,size,origin,mod)
        return
    if m.kind=="lizard":
        var scroll=Vector2.ZERO if gallery.size() else Vector2(-round(game.camera_x),-round(game.camera_y))
        var pos=m.pos+Vector2(0,-2*m.gape)
        draw_set_transform(pos.round()+scroll,m.side*(.25*m.gape+.09*m.leap))
        if flip:
            size.x=-size.x
        draw_texture_rect_region(tex,Rect2(-center.round(),size),Rect2(Vector2.ZERO,tex.get_size()),mod)
        draw_set_transform(scroll)
        return
    if m.kind=="fishron":
        var scroll = Vector2.ZERO if gallery.size() else Vector2(-round(game.camera_x),-round(game.camera_y))
        var tilt = -m.side*.46*smoothstep(.0,.52,m.time) if m.phase=="warn" else 0.0
        if m.phase=="attack":
            tilt = -m.side*.46
        if m.phase=="recover":
            tilt = -m.side*.46*(1.0-smoothstep(0,.3,m.time))
        draw_set_transform(m.pos.round()+scroll,tilt)
        if flip:
            size.x = -size.x
        draw_texture_rect_region(tex,Rect2(-center.round(),size),Rect2(Vector2.ZERO,tex.get_size()),mod)
        draw_set_transform(scroll)
        return
    if m.role=="fury":
        var scroll = Vector2.ZERO if gallery.size() else Vector2(-round(game.camera_x),-round(game.camera_y))
        draw_set_transform(m.pos.round()+scroll,(game.combat.HUB-m.pos).angle()-PI/2)
        draw_texture_rect_region(tex,Rect2(-center.round(),size),Rect2(Vector2.ZERO,tex.get_size()),mod)
        draw_set_transform(scroll)
        return
    if m.role=="strafe":
        var scroll = Vector2.ZERO if gallery.size() else Vector2(-round(game.camera_x),-round(game.camera_y))
        var pivot = m.pos.round()+scroll
        if dead:
            pivot.y += m.time*16
        draw_set_transform(pivot,-m.facing*PI/2)
        draw_texture_rect_region(tex,Rect2(-center.round(),size),Rect2(Vector2.ZERO,tex.get_size()),mod)
        draw_set_transform(scroll)
        return
    if flip:
        center.x = size.x-center.x
        size.x *= -1
    var pos = m.pos
    var step=m.age*10+m.offset_phase
    var wind=smoothstep(0,.57,m.time) if m.phase=="warn" else 0.0
    var launch=sin(PI*clampf(m.time/.45,0,1)) if m.phase=="attack" else 0.0
    var lean=0.0
    var scroll=Vector2.ZERO if gallery.size() else Vector2(-round(game.camera_x),-round(game.camera_y))
    if m.ground and gallery.is_empty():
        pos.y += m.radius*.86-f[8]*scale_px*.5
        if m.phase=="approach":
            pos.y-=absf(sin(step))*1.7
            lean=sin(step)*.058
        elif m.phase=="warn":
            pos.y+=wind*2
            lean=-wind*m.side*.10
        elif m.phase=="attack":
            lean=m.side*launch*.13
    else:
        if m.phase!="attack":
            pos+=Vector2(sin(step*.37)*1.7,sin(step*.57)*3)
            lean=sin(step*.56)*.072
        if m.role=="spin":
            lean=m.side*(m.age*3.8+TAU*smoothstep(0,.69,m.time)*int(m.phase=="attack"))
        elif m.kind!="oshiro":
            lean+=m.side*(launch*.30-wind*.12)
    if m.phase=="warn":
        pos.x+=m.side*3.2*wind
        if m.role in ["seek","zig","dash"]: pos.x+=sin(m.age*42)*1.5
    if dead:
        pos.y+=m.time*18
        lean+=m.time*m.side*1.35
    elif m.stun>0:
        pos.x+=sin(m.age*62)
    if m.kind in ["ghost_squid","halo_squid","cloud_jelly","jelly_blue","thorn_queen","kite_eye"]:
        draw_tendrils(m,pos,scale_px*f[8],mod)
    if m.kind in ["vulture_mask","nightmare"]:
        draw_wings(m,pos,mod)
    var scale_attack=Vector2.ONE
    if m.has("move") and not dead:
        var a=clampf(m.time/maxf(.01,m.strike_time),0,1)
        if m.phase=="warn":
            var windup=smoothstep(0,m.wind,m.time)
            if m.pattern in ["gel","frog","vault","spring","slam","crush","rat","wriggle","cleave"]:
                scale_attack+=Vector2(.15,-.22)*windup
                pos.y+=m.radius*.19*windup
            if m.pattern in ["fuse","heart","spit","boil","brood","ink","seed","pulse","maw","anger"]:
                scale_attack*=1+windup*(.10+.058*sin(m.age*28))
            if m.pattern in ["shield","claw","shamble","hook","revenge"]: lean-=m.side*.24*windup
        elif m.phase=="attack":
            if m.pattern in ["roll","violet","cap","gel","shamble","vault","shade"]:
                lean+=m.side*(TAU*a if m.pattern=="roll" else sin(a*TAU)*.34)
            if m.strike_time>0 and m.pattern in ["gel","frog","vault","dart","wriggle","seek","suck","flap"]:
                scale_attack+=Vector2(-.1,.17)*sin(PI*a)
            elif m.shots>0 and m.strike_time==0:
                var kick=1-smoothstep(.0,.16,m.time-m.volleys[m.shots-1].at)
                pos.x+=m.side*3*kick
                lean-=m.side*.15*kick
    draw_set_transform(scroll+pos,lean,scale_attack)
    draw_texture_rect_region(tex,Rect2(-center.round(),size),Rect2(Vector2.ZERO,tex.get_size()),mod)
    draw_set_transform(scroll)

func draw_tendrils(m,p,height,tint):
    var reach=height*(.55 if m.kind=="thorn_queen" else .46)
    for d in [-1,1]:
        for i in 2:
            var prev=p+Vector2(d*height*(.11+.07*i),height*.16)
            var t=m.age*4.8+i*1.8+m.offset_phase
            for n in 7:
                var a=t-n*.54
                var v=Vector2(d*(.32+sin(a)*.67),.85+.13*cos(a))
                var next=prev+v*reach/7
                draw_line(prev,next,Color("1d142e",tint.a),3.1-n*.21)
                draw_line(prev,next,Color("fc9f86" if game.crimson else "b88eff",tint.a),1.5-n*.095)
                prev=next

func draw_wings(m,p,tint):
    var t=m.age*(11 if m.kind=="vulture_mask" else 18)+m.offset_phase
    for d in [-1,1]:
        var root=p+Vector2(d*4,0)
        var joint=root+Vector2(d*m.radius*.97,sin(t)*m.radius*.85-5)
        var tip=joint+Vector2(d*m.radius*.67,sin(t-.92)*m.radius*.65)
        draw_colored_polygon(PackedVector2Array([root,joint,tip,joint+Vector2(-d*2,6),root+Vector2(0,4)]),Color("362042",tint.a))
        draw_line(root,joint,Color("d7a6ff",tint.a),1.3)
        draw_line(joint,tip,Color("c18de7",tint.a),1.2)
