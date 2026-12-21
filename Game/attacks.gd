extends RefCounted
# Name, journal, pattern, warning, contact time (0 for ranged), count, spacing, total volley damage, release sound.
const BOOK={
    "devourer":["蚀魂横冲","紫环收拢前瞄准同一高度，贴近就震开。","void",2.4,0,0,0,0,"phaser_03"],
    "crimera":["血翼爆冲","血翼拉满后直线自爆，提前封住水平线。","saw",2.4,0,0,0,0,"sting_02"],
    "lizard":["酸液伏击","第一口是酸，第二口才是牙。等它起跳。","acid",.78,0,0,0,0,"liz_bite"],
    "fishron":["潮汐连袭","突进后吐出三颗气泡，留蓄力贯穿。","bubble",.65,0,0,0,0,"DiverDive"],
    "crimson_brain":["心室幻象","扫落护眼，金环亮起时蓄力打真身。","nerve",1,0,0,0,0,"SHIFTERSHOT_01"],
    "froggit":["蛙跃","看脚下的落点，别跟着起跳的高度走。","frog",.67,.55,0,0,0,"Tick_Jump_01"],
    "whimsun":["蝶粉交错","两枚蝶粉交叉时，一发能穿过两枚。","moth",.72,0,2,.17,36,"FlyerHit"],
    "duke":["孵化蜂团","抢在第二次孵化前，先打掉母体。","brood",.9,0,2,.19,30,"SplitSound"],
    "buzz":["蜂群绕刺","小苍蝇先绕圈再扎进来，近身用震荡。","buzz",.48,.47,0,0,0,"sting_01"],
    "macfly":["折翼突刺","它先后撤再直刺，提前架好激光。","dart",.74,.36,0,0,0,"DiverDive"],
    "seeker":["蓄势追撞","盯住发光的冲刺线，撞完会停顿。","seek",1.1,.38,0,0,0,"SHIFTERSHOT_01"],
    "harpy":["飞羽扇射","扇射之后是从天而降的羽雨。","feather",1.05,0,3,.16,42,"STING_SHOOT_02"],
    "pigron":["幽影穿袭","虚化时别浪费蓄力，等它在标记处现身。","phase",.86,.82,0,0,0,"phaser_03"],
    "eye_lord":["血瞳召唤","撞击后召来恶魔眼，张口后会加速。","fang",1.12,.54,0,0,0,"phaser_01"],
    "yeti":["冰岩投掷","抛岩后会跃起砸下，留震荡等它落地。","ice",.94,0,1,0,49,"Beast_jump_01"],
    "face":["血爪冲撞","弓身之后一口气扑到塔下。","claw",.55,.46,0,0,0,"breederLand"],
    "vulture":["掠地俯冲","先盘旋后斜掠，枪口往侧面移。","talon",.83,.64,0,0,0,"DiverDive"],
    "pooter":["血弹点射","血弹由慢变快，尽早射掉吐弹蝇。","spit",.62,0,1,0,25,"FastShot_01"],
    "spider":["贴地飞扑","沿地面疾跑，起跳的瞬间最容易拦。","spring",.44,.32,0,0,0,"Tick_Jump_03"],
    "host":["骨盖三连","骨盖掀起时防御最低，趁机蓄力射击。","skull",.82,0,3,.16,60,"Worm_Burrow"],
    "dance":["切分音","跳过第三拍的空隙，别急着交震荡。","note",.78,0,4,.19,52,"Drum_03"],
    "petal":["花瓣散爆","花瓣收束时会爆开，提前震散蜂群。","petal",.6,.44,0,0,0,"MassShootSound_short"],
    "gaze":["五重眼波","五道光环从两端向中间依次合拢。","ring",1.05,0,5,.16,70,"STING_SHOOT_01"],
    "gel":["弹跳压击","连续两次弹跳，第二次紧贴地面。","gel",.48,.57,0,0,0,"Tick_Jump_01"],
    "demon_eye":["回旋撞击","它先侧翻再压低入射角。","roll",.68,.62,0,0,0,"DiverDive"],
    "walker_z":["蹒跚扑咬","第一步是虚晃，第二步会扑上来。","shamble",.75,.63,0,0,0,"Beast_hit_01"],
    "bone_guard":["骨盾撞击","盾牌落下时会露出破绽，瞄准胸口。","shield",.76,.51,0,0,0,"inshield"],
    "stinger":["蜂刺速射","三根毒针逐渐提速，会几乎同时抵达。","needle",.71,0,3,.12,33,"STING_SHOOT_01"],
    "cavern_bat":["振翅急降","两次扇翅后急坠，盯住下方的落点。","flap",.45,.5,0,0,0,"Diver_Flap"],
    "jelly_blue":["电触双闪","两簇电流沿折线逼近，别追电弧。","spark",.8,0,2,.2,20,"phaser_01"],
    "demon":["恶魔镰阵","悬停的镰刀会加速，残血时反向出镰。","scythe",1.04,0,4,.22,60,"SHIFTERSHOT_01"],
    "violet_bat":["紫翼折返","先向外躲再折返，只在最后一折撞塔。","violet",.51,.56,0,0,0,"phaser_03"],
    "wall_crawler":["蛛丝荡击","蛛丝挂在上方，落点在穹顶侧面。","swing",.8,.78,0,0,0,"Tick_Jump_03"],
    "crimson_axe":["旋斧劈落","先悬起再下劈，贴近时震开。","axe",.83,.67,0,0,0,"DiverDive"],
    "thorn_queen":["种荚齐射","第一轮是种荚，下一轮小心藤鞭。","seed",.98,0,5,.16,65,"MassShootSound_short"],
    "horf":["蓄血重弹","血球先膨胀再射出，普通激光也能拦。","heart",.84,0,1,0,25,"FastShot_03"],
    "clotty":["十字血爆","血块分出四滴，再向穹顶汇合。","cross",.78,0,4,.04,28,"SplitSound"],
    "sucker":["吸血俯冲","它沿螺旋靠近，最后一段直刺。","suck",.5,.53,0,0,0,"sting_02"],
    "trite":["蓄足高跳","它能跳过低位火力，瞄准落点。","vault",.75,.73,0,0,0,"Tick_Jump_03"],
    "boil":["脓泡喷溅","一高一低两道血弧，注意第二滴。","boil",.84,0,2,.18,22,"Worm_Spit"],
    "boomfly":["引信自爆","闪烁加快时即将引爆，尽量远处击杀。","fuse",.89,.48,0,0,0,"SplitSound"],
    "maggot":["蠕行突进","收缩两次后滑行，朝地面扫射。","wriggle",.55,.49,0,0,0,"Worm_Burrow"],
    "maw":["张口蛇行","左右摇摆时蓄力，直冲时松开。","maw",.73,.64,0,0,0,"Worm_Emerge"],
    "leech":["钻吸","贴地钻行，露头时会连续吸取三次。","leech",.78,.84,0,0,0,"Worm_Burrow"],
    "icecap":["冰帽飞旋","冰帽越过最高点后会向下坠落。","cap",.81,0,1,0,24,"FastShot_03"],
    "jerry":["拖拍投掷","开盖后还会等一拍才扔出第二颗。","pause",.96,0,2,.51,24,"Drum_03"],
    "loox":["双眼对视","两只眼球反向绕行，最后同时抵达。","iris",.8,0,2,.04,26,"phaser_01"],
    "dog_guard":["交叉双斧","第一轮投双斧，下一轮跳起劈下。","bone",.91,0,2,.23,46,"STING_SHOOT_02"],
    "muffet":["蛛网茶会","蛛群沿丝线逼近，第二轮改走斜线。","web",1.05,0,4,.17,56,"Tick_Jump_03"],
    "napsta":["泪雨","落泪前会出现三条轨迹，注意风向。","tear",.96,0,3,.22,42,"Worm_Spit"],
    "cleaner":["泡沫节拍","泡泡依次上浮，再随节拍下落。","foam",.82,0,4,.22,40,"FastShot_01"],
    "vegetoid":["菜叶抛投","叶片边旋转边下落，两条弧线高度不同。","leaf",.65,0,2,.1,24,"SplitSound"],
    "kite_eye":["聚瞳脉冲","两束脉冲先分开再并拢。","pulse",.99,0,2,.25,32,"SHIFTERSHOT_01"],
    "ghost_squid":["墨迹潜流","墨团交错前进，看清黑色的实心部分。","ink",.89,0,3,.21,33,"Worm_Spit"],
    "halo_squid":["光轮散射","光轮先展开再坠落，残血时改成螺旋。","halo",1.08,0,5,.13,60,"phaser_01"],
    "vulture_mask":["折翼抓击","面具先横移，随后向下钩抓。","hook",.93,.63,0,0,0,"DiverDive"],
    "oshiro":["怨影疾驰","沿亮线横穿，第二轮会突然换边。","anger",1.17,.41,0,0,0,"Beast_roar_03"],
    "nightmare":["暗翼折线","它会沿两段折线突进。","shade",.6,.5,0,0,0,"phaser_03"],
    "cloud_jelly":["云团放电","云团悬停后向下放出电火花。","cloud",.87,0,2,.21,22,"phaser_01"],
    "starfish":["星刃切割","旋刃沿弧线扫过，靠近后才有伤害。","star",.77,.62,0,0,0,"DiverDive"],
    "crypt_demon":["震地重砸","落地裂波能被拦截，下一轮会改为猛扑。","quake",1.03,0,2,.16,50,"Beast_jump_01"],
    "eye_fly":["双束眼弹","眼弹瞄准后沿两条直线射出。","ray",.66,0,2,.12,18,"FastShot_03"],
    "bomber":["定时投弹","炸弹悬停后加速，普通激光可以引爆。","bomb",.98,0,1,0,30,"SplitSound"],
    "hammer_fly":["重锤坠击","先悬停再垂直落锤，看准金色落点。","hammer",1.02,.61,0,0,0,"Beast_jump_01"],
    "mushroom":["孢子地刺","孢子低飞后长出尖刺，第二枚稍慢。","spore",.85,0,2,.28,38,"Worm_Emerge"],
    "sewer_rat":["窜行啃咬","贴地急停，再向前咬一口。","rat",.47,.4,0,0,0,"Tick_Jump_01"],
    "worm":["钻地爆裂","钻进浅土后从标记处冒出，临近时自爆。","burrow",.68,.73,0,0,0,"Worm_Die"]
}
const HUB=Vector2(324,142)
const Shot=preload("res://ordnance.gd")
const SPECIAL=["bite","brain","strafe","tide"]
const ALTS={
    "yeti":["雪崩扑击","slam",.88,.64,0,0,0,"Beast_jump_01"],
    "harpy":["垂直羽雨","rain",1.02,0,4,.18,52,"STING_SHOOT_02"],
    "crypt_demon":["墓穴猛扑","crush",.84,.59,0,0,0,"Beast_roar_01"],
    "dog_guard":["卫犬跳劈","cleave",.84,.56,0,0,0,"DiverDive"],
    "thorn_queen":["荆棘鞭打","vine",.91,.72,0,0,0,"Worm_Emerge"],
    "muffet":["斜线蛛群","silk",.84,0,4,.11,56,"Tick_Jump_03"],
    "halo_squid":["逆旋星环","spiral",.88,0,6,.1,60,"phaser_03"],
    "demon":["逆月镰阵","crescent",.85,0,5,.13,60,"SHIFTERSHOT_01"],
    "eye_lord":["血口突袭","jaw",.43,.31,0,0,0,"DiverDive"],
    "oshiro":["怨影回冲","revenge",.84,.37,0,0,0,"SHIFTERSHOT_01"],
    "duke":["毒蝇喷吐","hive",.83,0,3,.19,36,"MassShootSound_short"]
}
static func select(m):
    var a=BOOK[m.kind]
    var alt=m.enraged if m.kind=="eye_lord" else m.cycle%2==1
    if m.kind in ["thorn_queen","demon","halo_squid","crypt_demon","dog_guard","duke","muffet"] and m.health<=.5*m.max_hp:
        alt=m.cycle%3!=2
    m.move=[a[0]]+a.slice(2)
    if alt and ALTS.has(m.kind): m.move=ALTS[m.kind]
    m.pattern=m.move[1]
    m.shots=0
    m.wind=m.move[2]
    m.strike_time=m.move[3]
    m.strike_start=m.pos
    m.strike_end=HUB+HUB.direction_to(m.pos)*(93+m.radius*.55)
    if m.pattern in ["anger","revenge"]:
        m.strike_end=Vector2(HUB.x+m.side*97,m.pos.y)
        if m.pattern=="revenge": m.wind+=.23
    if m.pattern in ["hook","talon","roll","hammer","vine"]:
        m.strike_end=HUB+Vector2(m.side*.68,-.7332)*(93+m.radius*.55)
    m.volleys=[]
    for i in m.move[4]:
        m.volleys.append(Shot.plan(m,i))


static func path(m,u):
    var a=m.strike_start
    var b=m.strike_end
    var s=m.side
    var v=smoothstep(0,1,u)
    var h=sin(PI*u)
    var z=sin(TAU*u)
    var p=a.lerp(b,v)
    match m.pattern:
        "frog": p.y-=h*44
        "gel": p.y-=absf(z)*(34-23*u)
        "vault": p=a.lerp(b,u)-Vector2(0,87*h)
        "spring": p=a.lerp(b,u*u)-Vector2(0,14*h)
        "dart": p=a.lerp(b,u*u*u)+Vector2(13*s,-5)*h
        "seek": p=a.lerp(b,u*u)+Vector2(s*8,16)*sin(TAU*u)*h
        "phase": p=a.lerp(b,u)-Vector2(0,h*43)
        "fang": p=a.lerp(b,u*u)+Vector2(s*22*h,0)
        "jaw": p=a.lerp(b,u*u)
        "claw": p.y-=16*sin(PI*pow(u,2))
        "shamble": p=a.lerp(b,.31*smoothstep(0,.25,u)+.69*smoothstep(.53,1,u))-Vector2(0,absf(z)*7)
        "talon": p=a.lerp(b,u*u)+Vector2(s*43*h,-20*h)
        "hook": p=a.lerp(b,u)+Vector2(-s*32*h,-sin(PI*u*u)*38)
        "buzz": p+=Vector2(13*z*s,cos(TAU*u)*14)*h
        "suck": p+=Vector2.from_angle(u*TAU*1.5)*h*18
        "petal": p+=Vector2(s*14,21)*h
        "fuse": p=a.lerp(b,smoothstep(.32,1,u))+Vector2(2*s*sin(40*u)*h,0)
        "roll": p+=Vector2(s*24*z,36*h)
        "shield": p=a.lerp(b,smoothstep(.24,.96,u))+Vector2(s*7*h,-3*h)
        "flap": p+=Vector2(0,-22*absf(z)*(1-u))
        "violet": p+=Vector2(s*20*h,-16*z)
        "swing": p=a.lerp(b,sin(u*PI*.5))-Vector2(0,58*h)
        "axe": p+=Vector2(s*32*h,-54*sin(PI*u*u))
        "wriggle": p+=Vector2(s*7*sin(u*4*PI)*h,-4*h)
        "maw": p+=Vector2(s*8,-23)*sin(PI*u*3)*h
        "leech": p=a.lerp(b,smoothstep(0,.55,u))+Vector2(0,4*sin(PI*u*5)*h)
        "anger","revenge": p=a.lerp(b,pow(u,2.5))
        "shade": p=a.lerp(b,u)+Vector2(s*13,-24)*(1-absf(2*u-1))
        "star": p=a.lerp(b,u)+Vector2(-22*s,15)*h
        "hammer": p=a.lerp(Vector2(b.x,a.y-25),smoothstep(0,.52,u)).lerp(b,smoothstep(.53,1,u))
        "rat": p=a.lerp(b,.52*smoothstep(0,.34,u)+.48*smoothstep(.67,1,u))
        "burrow": p=a.lerp(b,u)+Vector2(0,16*h)
        "slam": p.y-=74*sin(PI*u*u)
        "crush": p+=Vector2(-s*16*h,-62*h)
        "cleave": p.y-=39*sin(PI*sqrt(u))
        "vine": p+=Vector2(35*s,z*38)*h
    return p

static func attack(c,w,m):
    if m.strike_time<=0:
        var count=m.move[4]
        var t=m.time
        if m.pattern=="quake":
            m.pos=m.origin-Vector2(0,48*sin(PI*clampf(t/.46,0,1)))
            t-=.36
        if m.pattern=="brood":
            if t>=.15 and m.shots==0:
                for s in [-1,1]: c.add(w,"buzz",m.pos+Vector2(s*24,10))
                m.shots=count
        else:
            while m.shots<count and t>=m.volleys[m.shots].at:
                Shot.launch(c,w,m,m.volleys[m.shots])
                m.shots+=1
        if m.shots==count and t>=m.volleys.back().at+.3:
            if m.has("pack_index"): m.health=0
            else: c.Roster.recover(m)
        return
    var u=clampf(m.time/m.strike_time,0,1)
    m.pos=path(m,u)
    m.hide=m.pattern in ["phase","burrow"] and u>.14 and u<.57
    if m.pattern=="leech":
        while m.shots<3 and u>=.55+.22*m.shots:
            var dmg=m.impact
            m.impact=int(dmg/3)+int(m.shots<dmg%3)
            c.damage(w,m)
            m.impact=dmg
            m.shots+=1
    if u<1: return
    if m.pattern!="leech": c.damage(w,m)
    w.burst(m.pos,Shot.tint(m.pattern))
    if m.pattern=="fang": c.add(w,"demon_eye",m.origin-Vector2(0,14))
    if m.role in ["swarm","burst"] or m.has("pack_index") or m.pattern=="burrow":
        m.health=0
        return
    c.Roster.recover(m)

static func cue(w,m):
    if m.phase not in ["warn","attack"] or not m.has("move"): return
    var hazard=m.phase=="warn"
    var t=m.time
    var ink=Color(Shot.tint(m.pattern))
    var u=clampf(t/m.wind,0,1) if hazard else 1.0
    if m.rank==2: display(w,m,u)
    if hazard:
        w.draw_arc(m.pos,m.radius+5,-PI/2,TAU*u-PI/2,28,ink,1.7)
    if m.strike_time==0:
        if m.pattern=="brood":
            for s in [-1,1]:
                w.draw_arc(m.pos+Vector2(s*24,10),4+u*6,0,TAU,15,ink,1.4)
            return
        for i in range(m.shots,m.volleys.size()):
            var b=m.volleys[i]
            if i==0 or i==m.volleys.size()-1 or b.pattern in ["rain","tear","cloud","halo","web","silk"]:
                Shot.guide(w,b,u)
        if hazard and m.pattern in ["heart","bomb","spit","ice","cap","hive","scythe","crescent","seed","iris","bone"]:
            Shot.glyph(w,m.pattern,m.pos+Vector2(-m.side*(m.radius+6),-6),Vector2(-m.side,0),t,.35+.7*u)
        return
    if hazard or m.hide:
        for i in range(0,18,2):
            w.draw_line(path(m,i/18.0),path(m,(i+1)/18.0),Color(ink,.6),1.2)
        w.draw_arc(m.strike_end,8-4*u,0,TAU,14,ink,1.25)
    var p=m.pos
    var r=m.radius
    if m.pattern in ["swing","vine"]:
        var root=m.strike_start-Vector2(m.side*34,83)
        w.draw_line(root,p,ink,2 if m.pattern=="vine" else 1)
        if m.pattern=="vine":
            for i in 7:
                var q=root.lerp(p,i/7.0)
                w.draw_line(q,q+Vector2(6*(-1 if i%2 else 1),-3),ink,3)
    if m.pattern in ["fuse","petal","buzz","suck","roll","flap"]:
        for j in 6:
            var d=Vector2.from_angle(j*TAU/6+t*6)
            var petal=m.pattern=="petal"
            w.draw_line(p+d*(r+1),p+d*(r+3+u*(7 if petal else 4)),ink,2.6 if petal else 1.4)
    if m.pattern in ["axe","star","violet","phase","maw","shade","hook","talon","anger","revenge","hammer","dart","seek"]:
        for j in [-1,1]:
            var a=t*10+PI*j*.5
            w.draw_arc(p,r+6,a,a+1.9,15,ink,1.5)
    if hazard and m.pattern in ["claw","shamble","cleave","jaw","fang","leech","shield"]:
        for j in [-1,0,1]:
            var a=p+Vector2(-m.side*(r+5),j*6)
            w.draw_line(a,a+Vector2(-m.side*u*9,-5),ink,2)
    if not hazard:
        var v=clampf(t/m.strike_time,0,1)
        for i in 3:
            var a=path(m,maxf(0,v-.06*(i+1)))
            w.draw_line(a,path(m,maxf(0,v-.06*i)),Color(ink,.39-i*.1),6-i*1.5)
        if m.ground:
            for j in 5:
                w.draw_circle(Vector2(p.x+m.side*(8+j*4),140-absf(sin(t*10+j))*6),1.8-j*.24,ink)


# Elite silhouettes telegraph the next move even through a busy formation.
static func display(w,m,u):
    var k=m.pattern
    var p=m.pos
    var s=m.side
    var t=m.age
    var striking=m.phase=="attack"
    var heat=Color(Shot.tint(k))
    var pale=Color("ffebc0")
    match k:
        "seed","vine":
            for side in [-1,1]:
                var root=m.strike_start+Vector2(s*53,side*44)
                var prev=root
                for i in range(1,14):
                    var f=i/13.0
                    var next=root.lerp(p,f)+Vector2(s*12,sin(5*f+t*4)*19)*sin(f*PI)
                    w.draw_line(prev,next,Color("381733"),5)
                    w.draw_line(prev,next,Color("8db048"),2)
                    if i%2: w.draw_line(prev,prev+Vector2(4,-6*side),heat,1.6)
                    prev=next
            for i in 8:
                var d=Vector2.from_angle(t*.52+i*PI/4)
                var a=d.orthogonal()*7
                var tip=p+d*(26+u*10+sin(t*5+i)*3)
                var mid=p+d*21
                w.draw_colored_polygon(PackedVector2Array([p,mid+a,tip,mid-a]),Color("b42357"))
                w.draw_line(mid+a,tip,Color("ff97a5"),1.4)
        "silk","web":
            for j in range(-2,3):
                var anchor=p+Vector2(s*43,26*j)
                var mid=p+Vector2(-s*42,24*j+5*sin(t*5+j))
                var edge=HUB+Vector2(s*82,-72+j*16)
                w.draw_polyline(PackedVector2Array([anchor,mid,edge]),Color("ffb1f6",.22+u*.26),1)
                if j%2==0:
                    w.draw_line(anchor-Vector2(0,16),anchor+Vector2(0,16),Color("dfa2f866"),1)
        "halo","spiral":
            for i in 2:
                var radius=28+u*10+i*7
                for j in 4:
                    var angle=t*(1-2*i)+PI*.5*j
                    w.draw_arc(p,radius,angle,angle+1,14,Color("ffd6ffba"),1.4)
                    w.draw_circle(p+Vector2.from_angle(angle)*radius,2,heat)
        "scythe","crescent":
            for i in range(m.shots,m.move[4]):
                var dir=Vector2.from_angle(i*TAU/m.move[4]+t*(1 if k=="scythe" else -1))
                Shot.glyph(w,k,p+dir*(29+8*u),dir,t,.7)
        "bone","cleave":
            for side in [-1,1]:
                if k=="bone" and side+1<2*m.shots: continue
                var d=Vector2.UP.rotated(side*(.52+.55*u+(1.16*sin(PI*clampf(m.time/.56,0,1)) if striking else 0)))
                var tip=p+d*36
                w.draw_line(p,tip,pale,2)
                w.draw_arc(tip,8,d.angle()-1.3,d.angle()+1.3,12,heat,4)
        "anger","revenge":
            for j in range(-3,4):
                var q=p+Vector2(s*(26+fposmod(j*43+t*158,46)),j*7)
                w.draw_line(q,q+Vector2(s*(17+21*u),0),Color("ff668888"),1.7)
        "quake","crush","slam":
            var at=m.strike_start if k=="quake" else m.strike_end
            var color=Color("ff8962" if k!="slam" else "a2f5ff")
            for j in range(-4,5):
                var v=Vector2(at.x+j*7,141)
                var h=5+u*(12-absf(j)*2)+3*sin(t*20+j)
                w.draw_line(v,v+Vector2(0,-h),Color(color,.68),2.5)
                w.draw_line(v,v+Vector2(0,-h*.55),pale,1.5)
        "fang","jaw":
            for i in 3:
                var a=t*3+i*TAU/3
                w.draw_arc(p,m.radius+7,a,a+1.5,18,heat,2)
                if k=="jaw":
                    var tip=p+Vector2.from_angle(a)*(m.radius+8)
                    w.draw_line(tip,tip+tip.direction_to(HUB)*9,pale,2.5)

