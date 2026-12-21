extends RefCounted

# Stable story IDs preserve cues, alternate openings and album covers across editions.
const ORDER=[0,18,1,2,3,19,4,5,20,21, 6,7,22,8,9,23,24,10,25,11, 12,26,13,27,14,15,16,28,17,29]
const LENGTH=10
const ACCENT=["eca8c4","ffc99a","a4e1dd"]
const CHAPTER=["裂隙","断线","天亮"]
const SECTION=["序章","残响","终章"]
const CLEAN=Rect2(8,331,92,27)
const AUTO=Rect2(102,331,103,27)
const EXIT=Rect2(405,331,94,27)
const NEXT=Rect2(502,331,130,27)
var theatre=preload("res://theatre.gd").new()
# Original in-game panel size, shared by the reader, the album and the film.
const PRINT_SIZE=Vector2i(402,224)
var pages={}
var clean=false
var autoplay=-1
var screening=false
var reel_fade=0.0

func art(d):
    return ORDER[d.page]

func duration(w):
    if autoplay<0: return w.ui.prefs[8]
    return autoplay

func toggle(w):
    autoplay=0 if duration(w)>0 else (w.ui.prefs[8] if w.ui.prefs[8] else 6)

func texture(index):
    if pages.has(index): return pages[index]
    # The new six-panel sheets follow reading order, not the internal story IDs.
    var slot=int(ORDER.find(index)/6)
    var path="res://art/folio/print_%d.png"%slot
    var sheet=Image.load_from_file(path) if FileAccess.file_exists(path) else load(path).get_image()
    if sheet.is_compressed(): sheet.decompress()
    for j in 6:
        var tile=Vector2i(j%2,int(j/2))*PRINT_SIZE
        var page=sheet.get_region(Rect2i(tile,PRINT_SIZE))
        page.generate_mipmaps()
        var canvas=CanvasTexture.new()
        canvas.diffuse_texture=ImageTexture.create_from_image(page)
        canvas.texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
        pages[ORDER[slot*6+j]]=canvas
    return pages[index]

func region(_index):
    return Rect2(Vector2.ZERO,PRINT_SIZE)

func lines(name,rounds):
    var openers=["我睁开眼。街上一个人也没有。","我认得这条街。那扇窗，马上就要碎了。","这一次，我先伸手去找那台对讲机。","雨还没落下来。我却知道你要说什么。"]
    return [
        [openers[0 if rounds<=1 else 1+(rounds-2)%3],"我松开攥紧的手。掌心里，几道指甲印还在发疼。"],
        ["天裂了。","裂口后面，几座不属于这条街的城市正一座座压下来。"],
        ["有些我在游戏里见过，有些只听她讲过。","最前面那只，我只在练习本的角落画过一次。"],
        ["它扑了过来。","我下意识地去按手边的暂停键。什么也没摸到。"],
        ["「"+name+"，听得见吗？听见就敲两下。」","我照做了。沙沙声里，有人长长地松了一口气。"],
        ["「看见灯了吗？跑进穹顶，别回头！」","这声音太熟了。我还没想起她的名字，已经跑了起来。"],
        ["左边的炮先哑了。","整道防线向我倒下来。她还在一遍遍叫我的名字。"],
        ["我伸手去接。","玻璃散成一地碎星。那颗粉色的小挂件，滚到了沙发底下。"],
        ["沙发？","电视没关。桌上两只手柄，一只的摇杆歪向左边。"],
        ["「又赖手柄？那换我的，试试。」","她笑得连眼睛都睁不开。我说，这一局肯定能过。"],
        ["「谁先没命，谁就负责去拿汽水。」","她明明赢了，却已经替我把拉环拉开。"],
        ["嘀。      嘀。    嘀。","「再来一局吧。这次，我陪你。」"],
        ["那六道影子正在消散。","最后一道抬起手。我也抬起手。连指尖的颤抖都一样。"],
        ["我把准星移到它胸口，按住扳机。","激光贯穿了第七道影子。那些碎片没有落下来。"],
        ["它们悬在头顶，越亮，越近。","我终于认出了那圈白光。是被推进手术室时看见的灯。"],
        ["我醒在病房里。腕带上的日期已经过去了七天。","病危昏迷的这七天里，我一直梦见自己守着一座灯塔。"],
        ["她趴在床沿睡着了。","对讲机里那个叫了我七天的声音，现在只剩细细的鼻息。"],
        ["「……听见了。」","她抬起头，眼泪先掉了下来。「这次，换你去拿汽水。」"],
        ["水洼里，路灯亮了。","我抬头去找那盏灯。头顶只有一截断了的电线。"],
        ["叮。叮。","碎石里有台对讲机。粉色的小手柄，正一下下敲着机壳。"],
        ["「看脚下。跟着亮的地方走。」","有那么一瞬间，水里的那条路，像极了她画的通关路线。"],
        ["门闩咬住了。","「喘口气。等准备好了，再把手放到操纵杆上。」"],
        ["找到了。","还有那张丢了好久的星星贴纸。我们为它挪过两次沙发。"],
        ["她把手柄塞进我手里。","换了手柄，下一条命果然多撑了整整三秒。"],
        ["轮到她了。","她每次跳过那道沟，都会跟着往前挪一点。我一直没告诉她。"],
        ["雷声把窗户震得直响。","我想问她，明天还来吗？张开嘴，却听不见自己的声音。"],
        ["我的手还在抖。","我怕疼，怕醒来以后连手柄都拿不稳。可我还是想醒过来。"],
        ["灯塔灭了。整片天却亮了。","我松开手。等了很久，也没有人催我开始下一局。"],
        ["她一直握着我的左手。","我试着动了动指尖，在她手心里，轻轻敲了两下。"],
        ["「好。那明天呢？」","「明天？」她把第二只手柄推过来。「接着玩啊。」"]]

func option(w,area,text,tint,active=false):
    var hot=area.has_point(w.get_local_mouse_position())
    var fill=Color(tint,1.0 if hot else (.16 if active else .04))
    w.draw_rect(area.grow(-2),fill)
    if active: w.draw_rect(area.grow(-2),Color(tint,.55),false,.6)
    w.ui.label(w,area.position.x,area.get_center().y+4,text,12,"211824" if hot else (tint if active else "e3d7e0"),area.size.x)

func draw(w,d):
    var index=art(d)
    if clean:
        w.draw_texture_rect_region(d.sheet,Rect2(0,0,640,360),region(index))
        return
    var chapter=int(d.page/LENGTH)
    var local=d.page%LENGTH
    var tint=ACCENT[chapter]
    var frame=theatre.area(index,screening)
    var sec=duration(w)
    var last=local==LENGTH-1
    var playing=sec>0 and ((d.gallery and d.page<ORDER.size()-1) or not last or (chapter==1 and not d.replay and not d.gallery))
    theatre.mount(w,screening,tint)
    theatre.picture(w,d,index,frame,region(index),tint,screening)
    theatre.rails(w,frame,tint,chapter,local,clampf(d.timer/sec,0,1) if playing and not screening else 0)
    theatre.caption(w,d,lines(w.hero.title,d.rounds)[index],tint,screening)
    if screening:
        if reel_fade>0: w.draw_rect(Rect2(0,0,640,360),Color(0,0,0,reel_fade))
        return
    var action="下一页" if d.gallery or not last else ["进入哨站","再来一局","天亮了"][chapter]
    if (d.gallery and d.page==ORDER.size()-1) or (d.replay and last): action="合上"
    option(w,CLEAN,"H   纯画面",tint)
    option(w,AUTO,"A   自动 %ds"%sec if sec else "A   手动",tint)
    option(w,EXIT,"Esc   退出" if d.gallery or d.replay else "Esc   跳过",tint)
    option(w,NEXT,"空格  "+action,tint,true)
    var label="1 2 3 选章" if d.gallery else (SECTION[chapter] if d.replay else "第 %d 次"%maxi(1,d.rounds))
    w.ui.label(w,205,349,label+"    ·    %02d / %02d    ·    F2 设置"%[local+1,LENGTH],11,"c3aebe",200)


