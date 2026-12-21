extends RefCounted

var art={}
const FILES=["door_02_treasureroomdoor","levelitem_001_itemaltar","grid_fireplace","monster_010_fly","grid_web","rocks_basement","effect_005_fire",
    "NPC_1","Tiles_71","Tiles_72","spr_ruinsdoor1_0","spr_flowey_1","spr_savepoint_1",
    "spr_vinespillar_0","spr_brokenpillar_0","vulturewarning","birdy","prison_L2","../macFly"]

func setup():
    for key in FILES:
        var path="res://art/vault/"+key+".png"
        art[key]=load(path) if ResourceLoader.exists(path) else ImageTexture.create_from_image(Image.load_from_file(path))

func piece(w,key,dest,src,tint=Color.WHITE):
    w.draw_texture_rect_region(art[key],Rect2(dest[0],dest[1],dest[2],dest[3]),Rect2(src[0],src[1],src[2],src[3]),tint)

func cellar(w,v,c,player):
    var t=w.elapsed
    var vacant=c.taken
    # Sample the same wall plane across all three bands of the cavity.
    for band in [Rect2(-60,-60,120,24),Rect2(-108,-36,216,72),Rect2(-60,36,120,24)]:
        w.draw_texture_rect_region(v.sprites[12],band,Rect2(band.position+Vector2(116,70),band.size),Color("bd9eaa"))
    for side in [-1,1]:
        for j in 5:
            var x=side*[10,30,50,72,96][j]
            var h=60 if j<3 else 36
            w.rect(x-10,-h,20,10,"28171c")
            w.rect(x-9,-h+1,19,6,"674137")
            w.rect(x-8,-h+1,17,1,"a36649")
            w.rect(x-10,h-6,20,6,"27151c")
            w.rect(x-9,h-6,19,3,"664035")
            w.rect(x-9,-h+10,20,5+j%3,"1b0d194f")
        for j in 7:
            w.rect(100 if side>0 else -108,j*10-35,8,9,"321b1b")
            w.rect(102 if side>0 else -107,j*10-34,5,7,"734335")
        piece(w,"grid_web",[side*86-14,-29,29,29],[0,0,52,52],Color("ddd1c591"))
        for j in 3:
            var x=side*(78+j*8)
            var y=20-6*(j%2)
            piece(w,"rocks_basement",[x-9,y-8,18,18],[32*((j+1)%3),0,32,32])
        var fire=Vector2(side*48,10)
        var pulse=1.5*sin(t*13+side)+sin(t*19)
        for n in 4:
            w.draw_circle(fire,24-n*5+pulse,Color("ff81291a"))
        piece(w,"grid_fireplace",[fire.x-13,6,26,24],[0,0,32,32])
        var frame=posmod(int(t*12)+side,6)
        piece(w,"effect_005_fire",[fire.x-14,-9,28,29],[frame*48,0,48,48])
        for j in 4:
            var z=fmod(t*16+j*7,27)
            w.rect(fire.x+sin(t*3+j)*5,5-z,1,2,"ffbf61")
    # Gilded lintel and the dark opening it reveals once the altar is emptied.
    piece(w,"door_02_treasureroomdoor",[-25,-60,50,37],[0,0,64,48])
    if vacant:
        w.draw_colored_polygon(PackedVector2Array([Vector2(-12,-46),Vector2(12,-46),Vector2(7,-28),Vector2(-7,-28)]),Color("150f18"))
    else:
        piece(w,"door_02_treasureroomdoor",[-6,-43,12,14],[88,114,16,18])
    for j in 6:
        var x=sin(j*48.6)*42
        w.rect(x,39+j%3*6,5+j,2,"351823")
        w.rect(x-3,41+j%3*6,2,2,"6d2125")
    for side in [-1,1]:
        var x=side*32
        w.rect(x-10,46,20,4,"332532")
        w.rect(x-7,44,13,4,"564555")
        w.rect(x-5,45,5,1,"b78d87")
        var phase=fposmod(t*.67+side*.19,1.0)
        if phase<.8:
            var y=-44+int(138*phase*phase)
            w.draw_circle(Vector2(x,y),3,Color("7495aa"))
            w.rect(x-1,y-2,2,2,"eefaff")
        else:
            var radius=2+(phase-.8)*28
            w.rect(x-radius,46,radius*2,1,"b4cdd6")
            w.rect(x+radius,43,1,2,"a2cdeb")
    w.rect(-20,34,40,6,"190d18a7")
    piece(w,"levelitem_001_itemaltar",[-18,14,36,31],[0,0,32,28])
    for j in 4:
        var side=1 if j%2 else -1
        var p=Vector2(side*(61+sin(t*2+j*5)*15),-9+cos(t*3+j*2)*12)
        p+=player.direction_to(p)*maxf(0,28-player.distance_to(p))*.53
        p=p.clamp(Vector2(-94,-27),Vector2(94,24)).round()
        piece(w,"monster_010_fly",[p.x-8,p.y-8,16,16],[posmod(int(t*15)+j,2)*32,0,32,32])

func peak(w,x,y,h,width):
    for dy in range(0,h,2):
        var span=1+int(width*dy/float(h))
        var ridge=int(sin(dy*.22+x)*dy*.09)
        w.rect(x-span,y+dy,span*2,2,"494a92")
        w.rect(x+ridge,y+dy,span-ridge,2,"7966ac")
        if dy<h*.32:
            w.rect(x-span,y+dy,span+ridge,2,"98b8ea")
            w.rect(x+ridge,y+dy,span-ridge,2,"ffcee2")
        elif dy<h*.54:
            w.rect(x-span+2,y+dy,maxi(1,int(span*.24)),2,"9bb7eb")

func pine(w,x,y,h):
    w.rect(x-1,y-h,3,h,"161f49")
    for j in 3:
        var r=3+2*j
        var top=y-h+j*6
        for n in r:
            w.rect(x-n,top+n*2,n*2+1,2,"1e295b")
            if n<3:
                w.rect(x-n,top+n*2,n+1,2,"86a4de")

func summit(w,v,c,player):
    var t=w.elapsed
    var drift=roundi(clampf(player.x*.045,-5,5))
    for y in range(-60,60,2):
        var edge=60 if y< -36 or y>=36 else 108
        var sky=Color("171d58").lerp(Color("a66aae"),clampf((y+60)/63.0,0,1))
        if y>0: sky=Color("a66aae").lerp(Color("ffac99"),y/60.0)
        w.rect(-edge,y,edge*2,2,sky)
    for j in 37:
        var y=-54+j*23%58
        var x=j*79%110-55 if y< -36 else j*79%202-101
        w.rect(x,y,1+int(j%4==0),1,Color("ffffff",.65+.31*sin(t*3+j)))
    var moon=Vector2(29-drift,-33)
    for n in 3:
        w.draw_circle(moon,19-3*n,Color("ffdfdf14"))
    w.draw_circle(moon,10,Color("fff6e5"))
    w.draw_circle(moon+Vector2(-4,-3),9,Color("735497"))
    for j in 6:
        var x=fmod(t*4+j*37,170)-87
        w.rect(x,-21+j*7,19,2,"fecada66")
        w.rect(x+5,-23+j*7,8,2,"fecada66")
    peak(w,-63-drift,-18,52,38)
    peak(w,60-drift,-13,48,41)
    peak(w,-21-drift,-35,70,39)
    peak(w,18-drift,-9,44,25)
    w.rect(-60,34,120,26,"42447e")
    for side in [-1,1]:
        for j in 3:
            pine(w,side*(69+j*14),30,25+j*9)
        for j in 6:
            var x=side*(65+j*8)
            var h=6+absi(j*13+side*3)%10
            w.rect(x-4,-36,8,h,"4a61a3")
            w.rect(x-2,-36,4,h+3,"91c0f5")
            w.rect(x-1,-33,2,h+4,"c1f6ff")
        for j in 5:
            var x=side*[10,30,50,72,96][j]
            var y=47 if j<3 else 24
            var half=10 if j<3 else 12
            w.rect(x-half,y,half*2,12,"30305c")
            w.rect(x-half,y,half*2,6,"8bafe6")
            w.rect(x-half,y-2+j%2,half*2,5,"e7fcff")
    # Summit pennant follows the same gusts as the drifting snow.
    w.rect(-48,-21,2,66,"202649")
    for j in 19:
        w.rect(-46+j,-20+round(sin(j*.32-t*6)*2),1,11-int(j*.5),"ff446b")
    w.rect(-49,-23,4,4,"ffcf84")
    w.rect(-40,21,3,26,"392945")
    w.rect(-54,14,32,19,"341f42")
    w.draw_texture_rect_region(v.sprites[14],Rect2(-53,15,30,16),Rect2(48,19,25,13))
    w.rect(-50,13,22,3,"ffffff")
    for j in 4:
        w.draw_circle(Vector2(39,36),19-4*j,Color("ff99552a"))
    w.rect(30,42,18,4,"663352")
    for j in 5:
        var h=7+int(3*sin(t*15+j*4))+6-abs(j-2)*3
        w.rect(32+j*3,42-h,3,h,"ff5933")
        w.rect(32+j*3,42-h*.55,3,h*.55,"ffce58")
    for j in 6:
        w.rect(39+sin(j*3+t*4)*6,37-fmod(t*17+j*5,24),2,2,"ffe391")
    var flight=clampf(1.0-player.distance_to(Vector2(-47,-25))/69,0,1)
    var bird=Vector2(-47+flight*34,-27-flight*17+sin(t*6)*flight*3).round()
    w.rect(bird.x-6,bird.y,10,5,"16214e")
    w.rect(bird.x-4,bird.y-2,8,6,"4399fa")
    w.rect(bird.x,bird.y-4,6,6,"63dafa")
    w.rect(bird.x+4,bird.y-3,2,2,"131936")
    w.rect(bird.x+6,bird.y,3,2,"ffb358")
    w.rect(bird.x-7,bird.y-1+round(flight*sin(t*20)*4),7,4,"3148b1")
    for j in 50:
        var x=fposmod(31*j+t*(8+j%5)+sin(t+j)*4,208)-104
        var lim=57 if absf(x)<57 else 33
        var y=fposmod(j*19+t*(12+j%7),lim*2)-lim
        w.rect(round(x),round(y),1+j%2,1+j%2,"f3fbffe0")
    w.rect(-25,22,50,8,"282446")
    w.rect(-20,30,40,9,"524682")
    w.rect(-15,39,30,7,"372d67")
    w.rect(-25,20,50,5,"a4d7fc")
    w.rect(-23,19,46,4,"edffff")
    for j in 3:
        w.rect(-10+j*9,30,3,5,"6bfff7")

# The middle five columns extend a tile above and below the two side shelves.
func backdrop(w,top,bottom):
    for y in range(-60,60,3):
        var half=60 if y< -36 or y>=36 else 108
        w.rect(-half,y,half*2,3,Color(top).lerp(Color(bottom),(y+60)/120.0))

func glow(w,p,r,color):
    for i in 4:
        w.draw_circle(p,r*(1.0-.2*i),Color(color,.068))

func cap(w,x,y,r,lit):
    var top=Color("428bff") if lit else Color("22487a")
    var rim=Color("8ffbff") if lit else Color("31639b")
    w.rect(x-r,y,r*2,6,"0f1843")
    w.rect(x-r+2,y+2,r*2-4,3,rim)
    for j in range(-r+4,r-2,5):
        w.rect(x+j,y+3,2,3,"26479b")
    for j in range(0,r,2):
        var h=roundi(sqrt(float(r*r-j*j))*.57)
        w.rect(x-r+j,y-h+1,2*r-2*j,h+1,top)
    for k in range(-r+5,r-2,8):
        w.rect(x+k,y-int(r*.33)+absi(k)%3,4,2,rim)
    w.rect(x-r*.4,y-int(r*.57),r*.7,2,rim)

func grove(w,c,player):
    var t=w.elapsed
    backdrop(w,"090f2e","114967")
    for j in 12:
        var x=-96+j*17
        var y=15-(j*17)%33
        w.rect(x-3,y,6,35-y,"173561")
        cap(w,x,y,10,false)
    for j in range(-9,9):
        var x=j*12
        var h=60 if x>=-60 and x<60 else 36
        var drop=(j*j*5+7)%13
        w.rect(x,-h,12,4+drop,"101a37")
        w.rect(x+2,-h+drop+2,3,6+drop,"193259")
        w.rect(x+2,-h+drop+7,2,2,"397bb8")
        w.rect(x,h-11,12,11,"142341")
        w.rect(x+1,h-8,8,4,"274167")
        w.rect(x,h-13,12,4,"2775bb")
        w.rect(x,h-14,12,2,"5bc7dd")
        if j%3!=0:
            piece(w,"Tiles_71",[x-1,h-27,14,14],[36+18*posmod(j,3),0,18,20])
    for stem in [[-85,-4,18],[-44,-23,14],[43,-28,15],[86,1,17]]:
        var x=stem[0]
        var y=stem[1]
        var foot=22 if abs(x)>60 else 46
        var near=clampf(1-player.distance_to(Vector2(x,y))/62,0,1)
        w.rect(x-5,y,10,foot-y,"111e49")
        for k in range(y,foot-4,11):
            piece(w,"Tiles_72",[x-4,k,8,mini(11,foot-k)],[18,18,15,16],Color("92cbff"))
        w.rect(x-4,y,2,foot-y,"66a2ba")
        glow(w,Vector2(x,y),18+near*9,"42dfff")
        cap(w,x,y,stem[2],true)
    for i in 33:
        var x=round(-99+(i*37)%195+sin(t*1.9+i)*5)
        var h=49 if absf(x)<58 else 30
        var y=h-fmod(i*17+t*(5+i%5),2*h)
        var p=Vector2(x,y)
        p+=player.direction_to(p)*maxf(0,17-player.distance_to(p))*.6
        w.rect(p.x,p.y,2,2,"a2fcff" if i%3 else "72da92")
    # A slime flattens on landing and hops away from the miner.
    var phase=fmod(t*.69+.2,1.0)
    var u=minf(1,phase*1.6)
    var leap=4*u*(1-u)
    var sx=37+sin(t*2)*4+8*clampf(1-player.distance_to(Vector2(37,38))/40,0,1)
    var sh=11+int(leap*6)
    piece(w,"NPC_1",[round(sx)-10,46-sh-round(leap*19),20,sh],[0,26 if leap>.2 else 0,32,26],Color("65eaff"))
    w.rect(-12,25,24,21,"214365")
    w.rect(-8,25,5,21,"bfedee")
    w.rect(2,25,3,21,"5897bc")
    cap(w,0,29,24,not c.taken)
    if c.taken:
        piece(w,"Tiles_71",[-8,2,16,16],[54,0,18,20])

func blossom(w,x,y,bright):
    w.rect(x,y,2,6,"486435")
    w.rect(x-3,y-1,7,3,"ffb01d" if bright else "b96322")
    w.rect(x-1,y-3,3,7,"ffe44e" if bright else "e49935")
    w.rect(x,y,2,2,"8f4916")

func ruins(w,v,c,player):
    var t=w.elapsed
    backdrop(w,"211236","64306a")
    for j in range(-6,6):
        var edge=60 if abs(j)>=4 else 108
        for x in range(-edge,edge,18):
            w.rect(x,j*10,mini(17,edge-x),9,"3b204d" if (x+j)%3 else "42235b")
            w.rect(x+1,j*10,mini(15,edge-x-1),1,"582d68")
    for side in [-1,1]:
        var x=side*37
        w.draw_texture_rect(art["spr_vinespillar_0"],Rect2(x-15,-56,30,52),false,Color("c5a0ea"))
        piece(w,"spr_ruinsdoor1_0",[side*80-19,-32,38,57],[0,0,40,60],Color("cf9cd8"))
        w.rect(side*80-2,3,4,20,"170a2d")
        piece(w,"spr_brokenpillar_0",[side*52-11,-4,22,35],[0,0,40,60],Color("cca6dc"))
        for j in 5:
            var drop=9+(j*13)%18
            var xx=side*(58+j*7)
            w.rect(xx,-36,1,drop,"132336")
            for k in range(3,drop,5):
                w.rect(xx-2,-36+k,4,3,"497048")
        for j in 9:
            var xx=side*(59+j*5)
            w.rect(xx-2,29,5,7,"28162d")
            blossom(w,xx,23+(j%3)*2,player.distance_to(Vector2(xx,22))<44)
    # Winged crest, light shaft and the bed of golden flowers.
    for side in [-1,1]:
        for j in 3:
            w.rect(side*(10+j*2)-5,-49-j*3,10,2,"d79ac6")
            w.rect(side*(4+j*2)-2,-39+j*3,4,2,"d79ac6")
    w.draw_colored_polygon(PackedVector2Array([Vector2(-9,-59),Vector2(9,-59),Vector2(40,52),Vector2(-40,52)]),Color("ffd09619"))
    var star=Vector2(0,-46)
    glow(w,star,14,"ffce45")
    w.draw_texture_rect(art["spr_savepoint_1"] if int(t*5)%2 else v.sprites[7],Rect2(-9,-55,18,18),false)
    w.rect(-60,49,120,11,"291224")
    for i in 40:
        var x=(i*31)%112-56
        blossom(w,x,43+i%11,c.taken or abs(x)<30)
    for i in 10:
        var x=sin(i*3.7+t*.7)*46
        var y=42-fmod(i*11+t*9,80)
        w.rect(x,y,1,2,"ffeb93")
    var near=clampf(1-player.distance_to(Vector2(-36,28))/54,0,1)
    var height=18+round(near*9)
    var flower=art["spr_flowey_1"] if int(t*3)%2 else v.sprites[8]
    w.draw_texture_rect(flower,Rect2(-48,42-height,24,height),false)
    w.rect(-18,24,36,25,"563164")
    w.rect(-15,26,30,22,"965786")
    for x in [-11,-4,3,10]:
        w.rect(x,29,3,17,"633973")
        w.rect(x-1,28,1,17,"d6949f")
    w.rect(-22,20,44,6,"e2948f")
    w.rect(-22,20,44,2,"ffe99a")
    for j in range(-18,20,6):
        blossom(w,j,20+j%3,true)
    if c.taken:
        w.draw_texture_rect(v.sprites[6],Rect2(-6,sin(t*3),12,12),false)

func drain(w,v,c,player):
    var t=w.elapsed
    backdrop(w,"304f5b","0c1d2a")
    for i in 11:
        var x=i*18-90
        var top=-31+(i*13)%21
        w.rect(x-8,top,16,31-top,"1e323e")
        for j in 3:
            w.rect(x-5+j*4,top+4,2,3,"ba9264" if i%4==0 else "355766")
    for j in 3:
        w.rect(-59,-58+j*9,118,8,"0c1b23")
        w.rect(-59,-57+j*9,118,2,"517076")
        for x in [-41,31]:
            w.rect(x,-58+j*9,6,8,"3d5059")
    for side in [-1,1]:
        w.rect(side*55-4,-60,8,94,"101f26")
        w.rect(side*55-3,-60,2,94,"6b7770")
        w.rect(side*51-5,-34,10,66,"294046")
        var pipe=Vector2(side*82,-5)
        w.draw_circle(pipe,23,Color("0e202a"))
        w.draw_circle(pipe,21,Color("577778"))
        w.draw_circle(pipe,18,Color("344548"))
        w.draw_circle(pipe,15,Color("08191f"))
        for i in 8:
            var pin=pipe+Vector2.from_angle(i*PI/4)*19
            w.rect(pin.x-1,pin.y-1,2,2,"9e9881")
        for i in 5:
            w.rect(pipe.x-9+i*4,2,2,26,"4c929a96")
            w.rect(pipe.x-9+i*4,fmod(t*75+i*5,20)+4,1,4,"a4e2df")
        for j in 10:
            var x=side*(13+j*10)
            var h=60 if abs(x)<60 else 36
            w.rect(x-5,-h,10,4+j%4,"203635")
            var length=3+j*13%21
            for k in range(0,length,3):
                var dx=round(sin(k*.19+t*1.6+j)*k*.13)
                w.rect(x+dx,-h+k,2,4,"508565")
                w.rect(x+dx-2,-h+k,4,2,"86aa64")
    w.draw_texture_rect(art["vulturewarning"],Rect2(-41,-24,16,21),false,Color("ffc887aa"))
    w.draw_texture_rect(art["birdy"],Rect2(20,-19,26,10),false)
    w.draw_texture_rect(v.sprites[11],Rect2(-14,-56,28,27),false)
    for j in 65:
        var x=j*73%210-105
        var y=fmod(t*(100+j%5*16)+j*41,56)-35
        w.rect(x,y,1,4+j%4,"c0e6ff62")
    var level=30 if c.taken else 24
    w.rect(-60,35,120,25,"0b2636")
    for x in range(-108,108,3):
        var bottom=60 if x>=-60 and x<60 else 36
        var wave=level+round(1.2*sin(t*4+x*.18)+sin(t*6-x*.09))
        w.rect(x,wave,3,bottom-wave,"22566a")
        w.rect(x,wave,3,2,"86c8c8")
        if bottom==60:
            w.rect(x,47,3,13,"173c51")
        if x%12==0:
            w.rect(x,wave+3,3,1,"5298a1")
    for side in [-1,1]:
        for j in 5:
            var k=fmod(t*2+j*.21,1)
            w.rect(82*side+j*4-8,level-1-5*sin(k*PI),2,2,"c7f4ea")
    w.rect(-43,18,86,6,"0f2025")
    w.rect(-43,18,86,2,"788a83")
    for x in [-40,-16,14,36]:
        w.rect(x,24,4,30,"142936")
        w.rect(x,24,1,22,"447380")
    for j in 8:
        w.rect(-10+sin(t*4+j*2)*6,27+j*4,12-j,2,"8adbbb73")
    # The little shelter dweller retreats towards the right drain.
    var fear=clampf(1-player.distance_to(Vector2(35,8))/58,0,1)
    var head=Vector2(35+round(fear*45),5+round(sin(t*3))-round(sin(fear*PI)*18)-fear*8).round()
    for j in range(12,0,-1):
        var point=head+Vector2(j*1.45,10+sin(t*4+j*.27)*2-j*.29)
        w.draw_circle(point.round(),4.5-j*.3,Color("a1c8bc"))
    w.rect(head.x-4,head.y+2,9,10,"c6e2d7")
    w.rect(head.x-5,head.y-7,3,6,"eaf6d9")
    w.rect(head.x+2,head.y-7,3,6,"eaf6d9")
    w.draw_circle(head,6,Color("e9f8e9"))
    for x in [-4,0]:
        w.rect(head.x+x,head.y-1,2,3,"13232b")
    if c.taken:
        w.draw_arc(Vector2(0,4),8,0,TAU,12,Color("aefada"),2)

func prison(w,c,player):
    var t=w.elapsed
    backdrop(w,"18152d","101724")
    var sheet="prison_L2"
    piece(w,sheet,[-59,-59,118,98],[860,141,144,122],Color("bed1f6"))
    for side in [-1,1]:
        var x=side*80
        piece(w,sheet,[x-26,-34,52,62],[718,407,94,97])
        piece(w,sheet,[side*38-12,-56,24,57],[376,182,48,116])
        for j in 8:
            var dx=side*(67+j*5)
            w.rect(dx-2,-36,5,2+j*7%5,"442d42")
        var pull=clampf(1-player.distance_to(Vector2(x,0))/60,0,1)
        var sway=(2+pull*5)*sin(t*1.9+side)
        for j in 7:
            w.draw_arc(Vector2(x+sway*j/7,-34+j*4),2,0,TAU,6,Color("b37d62"),1)
        piece(w,sheet,[x-10+round(sway),-11,21,40],[162,159,49,111])
        piece(w,sheet,[side*84-22,25,45,11],[296,823,99,24])
        for j in 4:
            var z=fmod(t*21+j*9,32)
            w.rect(side*47+sin(t*3+j)*5,16-z,2,2,"ffb840")
        glow(w,Vector2(side*47,3),16+sin(t*8),"ff6924")
        w.rect(side*47-4,7,8,4,"b77847")
        w.rect(side*47-2,10,4,8,"563d43")
        for j in 4:
            var h=round(8+sin(t*13+j*4)*3)
            w.rect(side*47-4+j*2,7-h,2,h,"ff541f")
            w.rect(side*47-4+j*2,7-h*.5,2,h*.5,"ffe082")
    piece(w,sheet,[-22,-59,44,31],[803,273,115,74])
    piece(w,sheet,[-57,27,25,26],[646,714,54,53])
    piece(w,sheet,[30,24,27,32],[645,769,52,42])
    for j in 3:
        piece(w,sheet,[-60+j*40,49,40,11],[296,823,99,24])
    w.rect(-19,21,38,27,"151429")
    w.rect(-15,23,30,25,"473451")
    w.rect(-23,19,46,6,"77445a")
    w.rect(-21,19,42,2,"ffc36a")
    var flame=Vector2(0,36)
    glow(w,flame,14,"06dbff")
    w.draw_circle(flame,7,Color("157fa1"))
    w.draw_circle(flame,5,Color("3aefff"))
    w.rect(-2,33,3,3,"dcffff")
    for j in 9:
        var angle=j*TAU/9+t
        var r=17 if c.taken else 30
        var p=Vector2(cos(angle)*r,sin(angle)*r*.7)
        w.draw_circle(p,2,Color("28d6ff"))
        w.rect(p.x-1,p.y-1,1,1,"edffff")
    var clip=w.combat.clips.macfly.travel
    var frame=clip[1][int(t*clip[0])%clip[1].size()]
    var bat=Vector2(80*sin(t*1.25),-19+sin(t*4)*5)
    bat+=player.direction_to(bat)*maxf(0,36-player.distance_to(bat))*.6
    bat=bat.clamp(Vector2(-91,-25),Vector2(91,14)).round()
    piece(w,"../macFly",[bat.x-12,bat.y-9,24,18],frame)
