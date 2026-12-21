extends RefCounted
const HOME = 324.0
const FLOOR_Y = 143.0
const STEP = 22.0

static func init(m):
    m.stride=0.0
    m.run=0.0
    m.crouch=0.0
    m.leap=0.0
    m.gape=0.0
    m.drag=0.0
    m.spit=true
    m.base_y=128.0
    m.pos.y=m.base_y

static func phase(m,name):
    m.phase=name
    m.time=0.0

static func update(c,w,m,dt):
    var old=m.pos.x
    var stop=HOME+m.side*(194 if m.spit else 157)
    var t=m.time
    match m.phase:
        "approach":
            m.pos.x=move_toward(m.pos.x,stop,dt*61)
            m.leap=move_toward(m.leap,0,dt*4)
            m.gape=move_toward(m.gape,0,dt*4)
            m.crouch=move_toward(m.crouch,0,dt*4)
            if absf(m.pos.x-stop)<.01:
                phase(m,"warn")
        "warn":
            m.crouch=smoothstep(0,.55,t)
            m.gape=smoothstep(.22,.71,t)
            if t>=.78:
                m.origin=m.pos
                phase(m,"attack")
        "attack":
            if m.spit:
                m.crouch=1.0-smoothstep(0,.2,t)
                m.gape=1.0-smoothstep(.14,.44,t)
                if t>=.1 and t-dt<.1:
                    c.add(w,"bolt",m.pos+Vector2(-m.side*14,-4),9)
                    var b=w.swarm.back()
                    b.impact=32
                    b.style="acid"
                    b.flight=1.05
                    b.radius=7
                if t>.5:
                    m.spit=false
                    phase(m,"approach")
            else:
                var u=clampf(t/.36,0,1)
                m.pos.x=lerpf(m.origin.x,HOME+m.side*105.0,smoothstep(0,1,u))
                m.leap=sin(PI*u)
                m.crouch=1.0-smoothstep(0,.13,t)
                m.gape=1.0-smoothstep(.23,.35,t)
                if u>=1:
                    c.damage(w,m)
                    w.burst(m.pos+Vector2(-m.side*12,0),"ffad71")
                    m.origin=m.pos
                    phase(m,"recover")
        "recover":
            m.crouch=sin(minf(t/.3,1)*PI)*.62
            if t>.28:
                m.spit=true
                m.cycle+=1
                phase(m,"approach")
    var dx=m.pos.x-old
    if m.phase=="approach" or m.phase=="warn":
        m.stride-=m.side*dx/STEP
    var walking=absf(dx)>.001 and m.phase=="approach"
    m.run=move_toward(m.run,1.0 if walking else 0.0,dt*10)
    m.drag=lerpf(m.drag,clampf(-m.side*dx/maxf(.001,dt)*.045,-4,9),1.0-exp(-12*dt))
    m.pos.y=m.base_y+2.5*m.crouch-13*m.leap-absf(sin(TAU*m.stride))*m.run

static func leg(canvas,hip,forward,step,weight,lift,far,red,front,alpha):
    # The foot spends half a stride planted, then swings back to the next contact.
    var u=fposmod(step,1.0)
    var x=(.25-u)*STEP if u<.5 else (smoothstep(.5,1.0,u)-.5)*STEP*.5
    var raise_by=sin((u-.5)*TAU)*4.5 if u>.5 else 0.0
    var base=4 if front else -4
    var toe=Vector2(hip.x+forward*(base+x*weight),FLOOR_Y-1-int(far)*2-raise_by*weight-lift*12).round()
    var joint=hip.lerp(toe,.5)+Vector2(forward*(-4 if front else 5),-2)
    var points=PackedVector2Array([hip,joint.round(),toe,toe+Vector2(forward*3,0)])
    canvas.draw_polyline(points,Color(Color("130e21"),alpha),4)
    var col=Color("b94456" if red else "9056ac").darkened(.42 if far else .06)
    canvas.draw_polyline(points,Color(col,alpha),2)

static func draw_body(canvas,m,red,offset=Vector2.ZERO):
    var alpha=clampf(1.0-m.time/.75,0,1) if m.health<=0 else 1.0
    var ink=Color(Color("160e21"),alpha)
    var skin=Color(Color("99354a" if red else "693e92"),alpha)
    var rim=Color(Color("ff8960" if red else "cb93ed"),alpha)
    var p=m.pos+offset
    var trail=[]
    for i in 25:
        var u=i/24.0
        var delay=m.drag*minf(u*3,1)
        var y=p.y+1+u*4+u*u*5+sin(m.stride*TAU-u*5)*m.run*1.7*u
        y+=sin(m.anim_time*3-u*6)*1.5*u+5*m.leap*u
        trail.append(Vector2(p.x+m.side*(7+u*62+delay),minf(y,p.y+11)).round())
    for far in [true,false]:
        for front in [true,false]:
            var hip=trail[3 if front else 11]
            var foot_phase=m.stride+(.5 if front==far else 0)
            leg(canvas,hip,-m.side,foot_phase,m.run,m.leap,far,red,front,alpha)
        if not far:
            break
        canvas.draw_polyline(PackedVector2Array(trail.slice(17)),ink,4)
        canvas.draw_polyline(PackedVector2Array(trail.slice(17)),skin,2)
        for outline in [true,false]:
            for i in range(21,-1,-1):
                var r=round(6.0+1.1*sin(i*.25)) if i<=11 else maxf(1,round(6.0*(24-i)/13))
                canvas.draw_circle(trail[i],r+int(outline),ink if outline else skin)
        for i in range(2,19,2):
            var h=7 if i<=10 else maxf(2,round(6.0*(24-i)/13))
            canvas.draw_rect(Rect2(trail[i]-Vector2(1,h),Vector2(3,2)),rim)
    var hinge=p+Vector2(4*m.side,2)
    var jaw=hinge+Vector2(-m.side*17,1+m.gape*5)
    canvas.draw_line(hinge,jaw,ink,5)
    canvas.draw_line(hinge,jaw,skin,3)
    if m.spit and m.gape>.25:
        canvas.draw_circle(jaw-Vector2(0,3),m.gape*3.5,Color("adf477"))
