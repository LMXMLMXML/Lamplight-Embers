extends RefCounted
const PATH="user://dream.cfg"
const SINS=["暴食","贪婪","懒惰","嫉妒","暴怒","色欲","傲慢"]
const TITLES=["吞灯者","拾荒王","沉眠者","镜中潮","燃目","迷梦","无面之王"]
const RADIO=["跟着我的声音。看见那盏灯了吗？","你总抢第二只手柄。今天怎么这么安静？","困了就数数灯。数到七，我还在。","你还记得吗？下雨那晚，我们打到天亮。","慢一点。像以前那样，跟着我数拍子。","等你回来，冰箱里还有最后一罐汽水。","最后一次。这回换我等你过关。"]
const MEMO=["星星贴纸歪了。她总说这样才好认。","背面有道划痕，像我们用过的那张游戏卡。","字迹很熟悉。最后一笔总是往上翘。","听久了，雨声里似乎有人在轻轻数拍子。","她说，摔下去也别松开方向键。","握柄缠了两圈胶布，刚好垫住我的旧伤。"]
const NOTES=["她说会飞的不一定会拐弯。那次我没信。","第一次见到它时，她把手柄塞给了我。","等它落地。那张便签上只有这四个字。","它振翅的声音，像她放在桌边的小风扇。","她把这一关的地图画在了外卖小票上。","上次她躲过了整群。我只躲过了第一只。","听见振翅再转身。她总比我快半拍。","那晚她学它张嘴，把汽水笑洒了。","等它冲过来，再让开。我记得她这么喊。","她在纸上画过三道弧线，正好是羽毛的轨迹。","数冲刺，别盯着泡泡。杯底还压着这行字。","消失的时候，我能在屏幕上看见她的倒影。","她给这只眼睛画过一副圆眼镜。","她说它落地之前，先看地上的影子。","它每靠近一步，旁边那只手就攥得更紧。","以前我们打赌，它总会从左边来。","她能跟着它吐弹的节拍敲桌子。","我一直没告诉她，我其实很怕蜘蛛。","等它掀盖。她用笔把这三个字圈了两次。","她给它配过一段跑调的鼓点。","她说别追花瓣，留心中间那一点。","她教我从光圈的缝隙里看下一圈。"]
var page=-1
var timer=0.0
var rounds=0
var sheet
const Folio=preload("res://folio.gd")
const LENGTH=Folio.LENGTH
var book_art=Folio.new()
var persistent=false
var seen=[]
var book=false
var cursor=0
var ended=false
var gallery=false
var replay=false
var chapters=1
var save_enabled=false
var config=ConfigFile.new()

func setup():
    persistent=true
    save_enabled=true
    if config.load(PATH)==OK:
        rounds=config.get_value("run","count",0)
        seen=config.get_value("run","seen",[])
        chapters=1 | (int(config.get_value("run","chapters",1)) & 7)

func save():
    if persistent and save_enabled:
        config.set_value("run","chapters",chapters)
        config.set_value("run","count",rounds)
        config.set_value("run","seen",seen)
        config.save(PATH)

func begin(w,n):
    if page<0:
        if not gallery and not replay:
            if n==0: rounds+=1
            chapters|=1<<int(n/LENGTH)
            save()
        w.sound.enter_comic()
        w.music.stop_all()
    var index=Folio.ORDER[n]
    sheet=book_art.texture(index)
    w.texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR
    page=n
    timer=0
    if index in [4,28]: w.sound.fx("Toggle",-14)
    if index==7: w.sound.fx("shatter",-6)
    if index==25: w.sound.fx("thunder",-7)
    if index==11:
        w.sound.fx("pulse",-8)
    if index==13: w.sound.fx("sfx_laser",-6)
    if index==15: w.sound.fx("pulse",-20)
    w.queue_redraw()

func tick(w,dt):
    if page>=0 and (book_art.clean or w.ui.page=="settings"): return
    if page>=0 and book_art.art(self) in [4,28] and timer<1.45 and timer+dt>=1.45: w.sound.fx("Toggle",-14)
    timer+=dt
    var sec=book_art.duration(w)
    if replay:
        if sec and timer>=sec and page%LENGTH<LENGTH-1: begin(w,page+1)
        return
    if gallery:
        if sec and timer>=sec and page<Folio.ORDER.size()-1: begin(w,page+1)
        return
    if not persistent or w.practice_index>=0 or ended: return
    if page<0 and w.mode in ["lost","won"]:
        begin(w,LENGTH if w.mode=="lost" else 2*LENGTH)
    elif page>=0 and sec and timer>=sec:
        if page%LENGTH!=LENGTH-1: begin(w,page+1)
        elif page==2*LENGTH-1:
            ended=true
            retry(w)

func retry(w):
    w.get_tree().set_meta("retry_primary",w.gear.primary)
    w.get_tree().reload_current_scene()

func input(w,e):
    var k=e.keycode if e is InputEventKey and e.pressed and not e.echo else 0
    var click=e is InputEventMouseButton and e.pressed and e.button_index==MOUSE_BUTTON_LEFT
    if page>=0:
        if w.ui.page=="settings":
            var original=w.ui.prefs[8]
            w.ui.input(w,e)
            if original!=w.ui.prefs[8]:
                book_art.autoplay=-1
                timer=minf(timer,1.6)
            return true
        if k==KEY_F2:
            w.ui.open(w,"settings")
            w.ui.tab=2
            return true
        var pos=e.position if click else Vector2(-1,-1)
        if k==KEY_H or (not book_art.clean and Folio.CLEAN.has_point(pos)) or (book_art.clean and (click or k in [KEY_ESCAPE,KEY_SPACE,KEY_ENTER])):
            book_art.clean=not book_art.clean
            return true
        if k==KEY_A or (not book_art.clean and Folio.AUTO.has_point(pos)):
            book_art.toggle(w)
            if book_art.duration(w)>0: timer=minf(timer,1.6)
            return true
        var skip=k==KEY_ESCAPE or (not book_art.clean and Folio.EXIT.has_point(pos))
        if gallery and k in [KEY_1,KEY_2,KEY_3]:
            begin(w,(k-KEY_1)*LENGTH)
            return true
        if k==KEY_LEFT and page>0 and (gallery or page%LENGTH!=0):
            begin(w,page-1)
            return true
        if replay:
            if skip or ((click or k in [KEY_RIGHT,KEY_ENTER,KEY_SPACE]) and page%LENGTH==LENGTH-1):
                var chapter=int(page/LENGTH)
                book_art.autoplay=-1
                book_art.clean=false
                w.texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST
                page=-1
                replay=false
                w.ui.open(w,"album")
                w.ui.row=chapter
            elif click or k in [KEY_RIGHT,KEY_ENTER,KEY_SPACE]:
                begin(w,page+1)
            return true
        if gallery:
            if skip: w.get_tree().quit()
            elif click or k in [KEY_RIGHT,KEY_ENTER,KEY_SPACE]:
                if page==Folio.ORDER.size()-1: w.get_tree().quit()
                else: begin(w,page+1)
            return true
        if (timer<.16 and not skip) or not (click or k in [KEY_SPACE,KEY_ENTER,KEY_ESCAPE,KEY_R,KEY_RIGHT]): return true
        if not skip and timer<1.45 and k!=KEY_RIGHT and not Folio.NEXT.has_point(pos):
            timer=1.46
            return true
        if not skip and page%LENGTH!=LENGTH-1:
            begin(w,page+1)
            return true
        w.texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST
        book_art.clean=false
        if page<LENGTH:
            page=-1
            w.tell("她说，沿塔心向下钻，按住 E 把矿带回来。")
        elif page<2*LENGTH:
            ended=true
            retry(w)
        else:
            page=-1
            ended=true
        return true
    if book:
        if k in [KEY_ESCAPE,KEY_J]:
            book=false
            w.frozen=false
        elif k in [KEY_LEFT,KEY_RIGHT,KEY_UP,KEY_DOWN]:
            cursor=posmod(cursor+(-1 if k in [KEY_LEFT,KEY_UP] else 1),w.combat.Roster.TYPES.size())
        return true
    if k==KEY_J and not w.frozen and not w.shop and not w.gear.panel and not w.vault.book and w.mode in ["mine","siege"]:
        book=true
        w.frozen=true
        return true
    return false

func draw(w):
    book_art.draw(w,self)
    if w.ui.page=="settings": w.ui.menu(w)

func journal(w):
    var types=w.combat.Roster.TYPES
    var kind=types.keys()[cursor]
    var known=seen.has(kind)
    w.rect(0,0,640,360,"080d1eea")
    w.ui.panel(w,75,57,490,246,"121c32","475574")
    w.ui.label(w,100,94,"双人笔记    /    怪物图鉴",19,w.ui.GOLD)
    w.words(457,93,"%02d / %d"%[cursor+1,types.size()])
    w.rect(100,112,440,1,"43506a")
    w.ui.label(w,100,150,types[kind][0] if known else "尚未遭遇",18,w.ui.BLUE)
    if known:
        var clip=w.combat.clips[kind][types[kind][1]]
        var frame=clip[1][int(timer*clip[0])%clip[1].size()]
        var tex=w.actors.frame_texture(frame,2)
        var size=tex.get_size()
        size*=minf(3,86.0/maxf(size.x,size.y))
        w.draw_texture_rect(tex,Rect2(Vector2(481,164)-size*.5,size),false)
        w.words(100,184,"基础冲击 %d     "%types[kind][5]+("地面活动" if types[kind][3] in w.combat.Roster.GROUND else "空中活动"))
        var skill=w.combat.Roster.Moves.BOOK[kind]
        w.ui.label(w,100,211,skill[0]+"  ·  "+skill[1],12,w.ui.GOLD)
        w.words(100,234,NOTES[cursor] if cursor<NOTES.size() else note(types[kind][3]),13)
    w.ui.label(w,100,273,"← → 翻页      J 返回        已记录 %d / %d"%[seen.size(),types.size()],13,w.ui.DIM)


func encounter(w,m):
    if not seen.has(m.kind):
        seen.append(m.kind)
        save()
    if w.practice_index>=0 or w.wave_index!=5 or m.rank!=2 or m.get("champion",false): return
    w.combat.sins.spawn(w,m)


func note(role):
    match role:
        "brain": return "先打护眼。她说，金环亮起时，蓄力打真身。"
        "zig","spin","dash": return "别追残影。她总说，等它自己撞上准星。"
        "guard","lid": return "等它把盾放下，再松开蓄力键。"
        "mortar","sprout": return "看清抛物线。我们曾在草稿纸上画过它。"
        "zap","weave","bloom","weep","volley","spit","pair","rhythm","feathers": return "留意第二发。她在这行字下画了两道线。"
        "swarm","burst","skitter","drill": return "攒一次震荡，等它们靠拢。"
        _: return "它快要起跳时，会先缩一下身子。"
