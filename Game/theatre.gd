extends RefCounted

# A single proscenium for gallery, story and film. Insert shots use more negative space.
const INSERT=[18,19,22,11,26,28]
const FULL=[1,3,5,6,13,14,17,27,29]
const BLACK="07060b"
const BRONZE="746374"
const SHADOW="312832"

func area(index,film):
    var h=261 if film else 242
    if index in INSERT: h=213 if film else 202
    if index in FULL: h=271 if film else 250
    var b=roundi(h*402.0/224)
    return Rect2(floori((640-b)*.5),floori(((299 if film else 280)-h)*.5),b,h)

func jewel(w,at,s,col):
    var pts=PackedVector2Array([at+Vector2(0,-s),at+Vector2(s*.72,0),at+Vector2(0,s),at+Vector2(-s*.72,0)])
    w.draw_colored_polygon(pts,Color(col))

func stroke(w,x,y,dx,dy,points,col,width=.75):
    var path=PackedVector2Array()
    for p in points: path.append(Vector2(x+dx*p[0],y+dy*p[1]))
    w.draw_polyline(path,Color(col),width,true)

func mount(w,film,tint):
    w.rect(0,0,640,360,BLACK)
    var base=351 if film else 327
    for n in [0,1]:
        w.draw_rect(Rect2(7+n*3,7+n*3,626-n*6,base-5-n*6),Color(BRONZE if n==0 else SHADOW),false,.65)
    for sign_x in [-1,1]:
        var x=7 if sign_x==1 else 633
        for sign_y in [-1,1]:
            var y=7 if sign_y==1 else base+2
            stroke(w,x,y,sign_x,sign_y,[[0,35],[5,24],[5,12],[12,5],[24,5],[35,0]],BRONZE)
            stroke(w,x,y,sign_x,sign_y,[[9,25],[9,16],[16,9],[25,9]],SHADOW)
            stroke(w,x,y,sign_x,sign_y,[[1,1],[8,1],[18,11],[25,13],[31,11],[29,8]],BRONZE)
            stroke(w,x,y,sign_x,sign_y,[[1,1],[1,8],[11,18],[13,25],[11,31],[8,29]],BRONZE)
            jewel(w,Vector2(x+sign_x*6,y+sign_y*6),2.6,tint)
            jewel(w,Vector2(x+sign_x*15,y+sign_y*15),2,BRONZE)
            for i in 3:
                w.draw_circle(Vector2(x+sign_x*(42+i*4),y+sign_y*3),1-i*.2,Color(BRONZE))

func rails(w,frame,tint,chapter,local,progress):
    var center=frame.get_center().y
    for side in [0,1]:
        var x=roundi(frame.position.x*.5)+4
        if side: x=640-x
        for sy in [-1,1]:
            var y=center+sy*62
            w.rect(x,minf(y,y+sy*27),1,27,SHADOW)
            jewel(w,Vector2(x,y+sy*30),2.2,BRONZE)
            jewel(w,Vector2(x,y+sy*40),1.2,tint)
        if side:
            for i in 10:
                var at=Vector2(x,center-49.5+i*11)
                jewel(w,at,4.3 if i==local else 2.6,tint if i<=local else "544552")
                if i>local: jewel(w,at,1.5,BLACK)
        else:
            for j in 2: w.ui.label(w,x-13,center+3+(j*24-12),["裂隙","断线","天亮"][chapter][j],17,tint,26)
            for sy in [-1,1]:
                stroke(w,x,center,1,sy,[[-7,35],[0,40],[7,35]],BRONZE)
                jewel(w,Vector2(x,center+sy*34),2,tint)
    if progress>0:
        w.rect(frame.position.x,frame.end.y+2,frame.size.x*progress,1,Color(tint,.62))

func atmosphere(w,d,index,box):
    var t=d.timer
    if index in [0,18,1,2,19,4,5,20]:
        for i in 39:
            var x=fposmod(i*71.95-t*(12+i%7),box.size.x-7)+4
            var y=fposmod(i*17.3+t*(99+i%8*7),box.size.y-18)+2
            var p=box.position+Vector2(x,y)
            w.draw_line(p,p+Vector2(-1.7,9+i%7),Color("fcdafa36"),.72,true)
    if index in [22,8,27,15,29]:
        for i in 22:
            var x=fposmod(i*83.13+4*sin(t*.6+i),box.size.x-12)+6
            var y=fposmod(i*29.67-t*(2+i%4),box.size.y-10)+5
            var light=.13+.28*(.5+.5*sin(t*1.7+i))
            w.draw_circle(box.position+Vector2(x,y),.5+i%4*.24,Color("ffe3bc",light))
    if index in [4,28]:
        for beat in [.16,1.45]:
            var a=t-beat
            if a>=0 and a<.5:
                w.draw_rect(box.grow(1),Color("ffccdb",.6*(1-a*2)),false,1.2)
    if index in [25,14,13] and t<.49:
        w.draw_rect(box,Color(1,.95,.98,(.42 if index!=13 else .19)*(1-t/.49)))

func picture(w,d,index,frame,region,tint,film):
    var t=d.timer
    var quiet=w.ui.prefs[9]
    var reveal=smoothstep(0.0,.18 if index in [3,6,7,13,25] else .43,t)
    w.draw_texture_rect_region(d.sheet,frame,region,Color(1,1,1,reveal))
    if not quiet: atmosphere(w,d,index,frame)
    if index==0 and t<1.12 and not quiet:
        var h=frame.size.y*.5*(1-smoothstep(.12,1.1,t))
        w.rect(frame.position.x,frame.position.y,frame.size.x,h,BLACK)
        w.rect(frame.position.x,frame.end.y-h,frame.size.x,h,BLACK)
    w.draw_rect(frame.grow(1),Color("534352"),false,.72)
    for sx in [-1,1]:
        for sy in [-1,1]:
            var p=frame.get_center()-frame.size*Vector2(sx,sy)*.5
            stroke(w,p.x,p.y,sx,sy,[[-3,13],[-3,2],[2,-3],[13,-3]],tint,.84)

func caption(w,d,words,tint,film):
    var top=282 if film else 262
    var sizes=[18,16] if w.ui.prefs[12] else [16,14]
    var a=d.timer
    for i in 2:
        var text=words[i]
        var sz=sizes[i]
        while sz>11 and w.font.get_string_size(text,HORIZONTAL_ALIGNMENT_LEFT,-1,sz).x>555: sz-=1
        var c=Color(tint if i else "fff4ef")
        c.a=smoothstep(.1+.65*i,.43+.65*i,a)
        w.draw_string(w.font,Vector2(0,top+27+i*24),text,HORIZONTAL_ALIGNMENT_CENTER,640,sz,c)
    for s in [-1,1]:
        var x=320+s*278
        jewel(w,Vector2(x,top+33),3,BRONZE)
        for j in [-1,1]:
            w.rect(x-6,top+33+j*8,12,1,SHADOW)

