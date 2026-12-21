extends RefCounted

var contained=preload("res://contained.gd").new()
const VIOLET=["7d48d4","a494cc","f174ff","45288a","7f51c7","241733","6e38a9","e1acff"]

func prepare():
    contained.prepare()

func poly(w,pts,c):
    w.draw_colored_polygon(PackedVector2Array(pts),Color(c))

func love(w,m,p,diameter):
    contained.draw(w,m,p,diameter)

func envy(w,m,p,clone=false):
    var t=m.age
    var tier=m.tier
    var dir=1 if p.x<324 else -1
    var scale=.68 if clone else 1.09
    var reach=sin(PI*minf(1,m.time/m.duration[1])) if m.phase=="attack" else 0.0
    var ink=Color("190d35")
    var violet=Color("9854eb")
    var lit=Color("e9c3ff")
    w.draw_set_transform(p,0,Vector2.ONE*scale)
    for d in [-1,1]:
        for k in 2+tier:
            var base=Vector2(d*7,5-k*3)
            var joint=Vector2(d*(27+k*5+reach*13),17-k*14+sin(4*t+k)*7)
            var tip=joint+Vector2(d*(17+11*reach),12+8*cos(t*4+k)+k*2)
            w.draw_line(base,joint,ink,10)
            w.draw_line(base,joint,violet,3)
            w.draw_line(joint,tip,ink,7)
            w.draw_line(joint,tip,Color("7838bc"),2)
            w.draw_circle(joint,4,ink)
            w.draw_circle(joint,2,lit)
            poly(w,[tip+Vector2(-4*d,-3),tip+Vector2(d*5,2),tip+Vector2(-d*6,16+reach*6)],"cf99ff")
        var horn=Vector2(13*d,-24)
        poly(w,[horn+Vector2(-8*d,1),horn+Vector2(12*d,-23),horn+Vector2(6*d,5)],"21103f")
        w.draw_line(horn,horn+Vector2(11*d,-20),violet,2)
    var saved=w.hero.colors
    w.hero.colors=saved.duplicate()
    for i in 8: w.hero.colors[i]=saved[i].lerp(Color(VIOLET[i]),.84)
    w.hero.avatar(w,p,1.28*scale,dir)
    w.hero.colors=saved
    w.draw_set_transform(p,0,Vector2.ONE*scale)
    w.draw_line(Vector2(-7,-15),Vector2(11,-13),ink,6)
    w.draw_line(Vector2(-5,-15),Vector2(8,-13),lit,1.6)
    w.draw_circle(Vector2(5*dir,-14),2.6,Color("fb60ff"))
    for j in 6:
        var a=Vector2(-9+j*3.5,-8+absf(j-2.5))
        poly(w,[a,a+Vector2(3,0),a+Vector2(1,3+j%2)],"e6b0ff")
    w.draw_set_transform(Vector2.ZERO)
    if reach>0 and not clone: w.hero.drill(w,p+Vector2(13*dir,1),Vector2(dir,.45).normalized(),t,1,w.drill)

