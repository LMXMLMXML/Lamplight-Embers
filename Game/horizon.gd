extends RefCounted

static var coast
static var sky

func texture(path):
    return load(path) if ResourceLoader.exists(path) else ImageTexture.create_from_image(Image.load_from_file(path))

func beam(w,p,end,opacity):
    var reach=end-p
    var wing=reach.orthogonal()
    for i in 4:
        var a=wing*(.105-i*.024)
        w.draw_colored_polygon(PackedVector2Array([p+wing.normalized()*2,end+a,end-a,p-wing.normalized()*2]),Color(1,.79,.39,opacity*(1.0-i*.13)))

func draw(w,t,dim=false):
    if not coast: coast=texture("res://art/headland.png")
    var tint=Color("ffd7c2") if w.crimson else Color("e7ecff")
    w.draw_texture_rect(coast,Rect2(0,0,640,360),false,tint)
    var p=Vector2(527,103)
    var sweep=cos(t*.52)
    if absf(sweep)>.02: beam(w,p,p+Vector2(sweep*218,absf(sweep)*12),.074)
    for i in 7: w.draw_circle(p,42-i*5+sin(t*2)*1.8,Color("ffad4b0c"))
    for i in 28:
        var x=round(416+sin(i*6.5+t)*(9+i*.76))
        w.rect(x,245+(i*17)%65,i%9+1,1,Color(1,.72,.42,.27+.19*sin(t*3+i)))
    if not w.ui.prefs[4]:
        for i in 36:
            var x=round(342+i*131%297+sin(t+i)*7)
            var y=round(341-fposmod(i*47+t*(4+i%6),171))
            w.rect(x,y,1+i%2,1+i%2,Color(1,.7,.32,.39+.36*sin(i+t)))
    if dim:
        w.rect(0,0,640,360,"060b1da8")
    else:
        for i in 92: w.rect(i*4,0,4,360,Color(.021,.034,.082,.74*(1-smoothstep(.62,1,i/92.0))))

func landscape(w,slot,amount):
    if amount<=0: return
    var size=sky.get_size()/2
    var src=Rect2(Vector2(slot%2,int(slot/2))*size,size).grow(-3)
    var tint=Color("ffdfd8") if slot<2 and w.crimson else Color.WHITE
    tint.a=amount
    w.draw_texture_rect_region(sky,Rect2(round(w.camera_x),-151,640,295),src,tint)

func surface(w):
    if w.camera_y>146: return
    if not sky: sky=texture("res://art/tides.png")
    var pos=round(w.camera_x)
    var t=w.elapsed
    var rise=clampf(-w.camera_y/144,0,1)
    var night=1.0 if w.is_night() and w.wave_index==5 else 0.0
    if w.practice_index>=0: night=1
    var sunset=[0,.06,.34,.81,1.0][w.wave_index-1]
    if night>0 and w.practice_index<0: night=smoothstep(0,1,maxf(rise,1.0-w.clock/maxf(.1,w.battle_span())))
    if night<1:
        if sunset<1: landscape(w,0,1)
        landscape(w,1,sunset)
    if night>0:
        landscape(w,3 if w.crimson else 2,night)
        for i in 81:
            var x=pos+(i*367)%640
            var y=-138+(i*i*3+i*13)%201
            w.rect(x,y,1,1,Color(.98,.89,.95,night*(.53+.35*sin(t*1.3+i))))
    var sun=Vector2(pos+418+sin(w.wave_index*.69)*31,lerpf(67,(-78+w.wave_index*26) if night<.5 else -38,rise))
    var c=Color("ffeab6") if night<.5 else Color("ffc2a6" if w.crimson else "e6deff")
    for j in 8: w.draw_circle(sun,46-j*4,Color(c,.037))
    w.draw_circle(sun,15,c)
    if night>.5:
        w.draw_circle(sun+Vector2(5,-4),13,Color("48132f" if w.crimson else "37216b"))
    if not w.ui.prefs[4]:
        for i in 27:
            var x=fposmod(i*151+t*(3+i%4),640)
            var y=140-fposmod(i*73+t*(5+i%8),147)
            w.rect(pos+round(x+sin(t+i)*3),round(y),1+i%2,1,Color(c,.4+.35*sin(i+t)))
    # Foreground rampart, buried base cables and a brick lighthouse.
    for i in range(-10,44):
        var x=i*20
        var h=2+posmod(i*17,5)
        w.rect(x,144-h,20,h,"26223a")
        w.rect(x+5,143-h,11,2,"40334a")
        if i%4==0: w.rect(x+3,140,3,2,"ffa068")
    for j in 14:
        var y=89+j*4
        var half=13+floori(j*.66)
        w.rect(324-half,y,half*2,4,"18192b")
        w.rect(326-half,y,half+3,3,"854454" if j%2 else "713c48")
        w.rect(328-half,y,half-5,3,"b76a53" if j%2 else "a65549")
        w.rect(335-half+j%3*3,y,1,3,"642c41")
        w.rect(331,y,half-9,3,"30223a")
    for y in [95,108]:
        w.rect(320,y,7,10,"15162a")
        w.rect(321,y+1,4,7,"ee874a")
        w.rect(322,y+1,2,6,"ffe384")
    w.rect(314,122,20,22,"14192b")
    w.rect(312,121,24,2,"ffb765")
    w.rect(296,139,56,5,"181828")
    w.rect(304,137,40,2,"684452")
    for i in 7: w.rect(301+i*3,65-i*3,46-i*6,3,"2d2132" if i%2 else "68353b")
    w.rect(323,40,2,9,"241c32")
    w.rect(322,39,4,3,"ffc677")
    w.rect(307,67,34,18,"301e30")
    for i in 4:
        w.rect(309+i*8,69,6,15,"ffd679")
        w.rect(310+i*8,72,4,11,"fff6c1")
    w.rect(297,84,54,5,"14142a")
    w.rect(297,84,54,1,"c06a50")
    for x in [298,304,344,350]:
        w.rect(x,78,1,7,"14142a")
    w.rect(298,78,10,1,"14142a")
    w.rect(341,78,10,1,"14142a")
    for i in 9: w.draw_circle(w.BEACON,42-i*4,Color("ffbb3b12"))
    if w.mode=="mine" or w.returning():
        var reach=cos(t*.7)*105
        if absf(reach)>2: beam(w,w.BEACON,w.BEACON+Vector2(reach,-4),.056)
        w.draw_arc(w.combat.HUB,w.combat.R,-PI,0,64,Color("95d9efa8"),1.5)
        for side in [-1,1]:
            w.rect(320+side*93,136,8,8,"486177")
            w.rect(321+side*93,136,6,2,"a2f5ec")
