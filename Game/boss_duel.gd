extends "res://waves.gd"
var opponent

func _ready():
    super._ready()
    index=int(index/5)*5+4
    for sigil in combat.sins.SIGILS:
        combat.sins.art.prepare([],sigil)

func start_battle():
    super.start_battle()
    combat.plan.clear()
    var kind=combat.Roster.NIGHT_LEAD[day-1]
    combat.add(self,kind,Vector2(32,0))
    opponent=swarm.back()
    story.encounter(self,opponent)
    clock=0

func _input(e):
    var k=e.keycode if e is InputEventKey and e.pressed and not e.echo else 0
    var click=e is InputEventMouseButton and e.pressed and e.button_index==MOUSE_BUTTON_LEFT
    var p=e.position if click else Vector2(-1,-1)
    if k==KEY_F4 or (screen=="pick" and k==KEY_ESCAPE):
        arena_return()
        return
    if screen=="pick":
        if k==KEY_X or SWITCH.has_point(p): world_id=1-world_id
        if k in [KEY_LEFT,KEY_UP]: index=posmod(index-5,35)
        if k in [KEY_RIGHT,KEY_DOWN]: index=posmod(index+5,35)
        for i in 7:
            if Rect2(24,62+33*i,207,30).has_point(p): index=i*5+4
        if k==KEY_ENTER or PLAY.has_point(p): launch("battle")
        if k==KEY_V or WATCH.has_point(p): launch("battle",true)
        queue_redraw()
        return
    if screen!="battle" and (k==KEY_ENTER or PLAY.has_point(p)):
        index=(index+5)%35
        launch("battle",auto_play)
        return
    super._input(e)

func result():
    var book=combat.sins
    var chosen=opponent.sin-1
    var tint=book.PALETTE[chosen]
    var won=screen=="win"
    rect(0,0,640,360,"090f1e")
    rect(25,22,3,23,tint)
    ui.label(self,40,41,"七罪挑战",20)
    ui.label(self,165,40,"独立对决    /    第 %d 天    /    %s"%[day,world_name],14,ui.DIM)
    ui.panel(self,26,67,588,151,"131e32","354661")
    draw_texture_rect(book.art.cache[book.SIGILS[chosen]],Rect2(74,94,72,96),false)
    ui.label(self,183,106,story.SINS[chosen]+"  ·  "+story.TITLES[chosen],17,tint)
    ui.label(self,183,153,"守住阵线" if won else "穹顶失守",28,ui.BLUE if won else ui.RED)
    ui.label(self,183,191,"%.1f 秒     /     剩余耐久  %d / %d"%[seconds,maxi(hp,0),max_hp],14)
    for j in 3:
        var col=tint if j<=opponent.tier else "475472"
        rect(27+j*198,234,190,2,col)
        ui.label(self,28+j*198,260,["I","II","III"][j]+"    "+book.PHASES[chosen][j],14,col,189)
    ui.label(self,27,324,"R   重试    ·    已打断 %d 次"%opponent.breaks,13,ui.DIM)
    ui.button(self,309,302,144,36,"Tab   选择大罪")
    ui.button(self,462,302,152,36,"Enter   下一位",true)

func _draw():
    if screen=="battle":
        super._draw()
        return
    if screen!="pick":
        result()
        return
    var book=combat.sins
    var chosen=int(index/5)
    var data=records[world_id][index]
    var tint=book.PALETTE[chosen]
    rect(0,0,640,360,"090f1e")
    rect(25,22,3,23,tint)
    ui.label(self,40,41,"七罪挑战",20)
    ui.label(self,165,40,"独立对决    /    夜战装备",14,ui.DIM)
    ui.button(self,466,18,148,32,("猩红" if world_id==0 else "腐化")+"    X 切换世界",true)
    for i in 7:
        var y=62+33*i
        var color=book.PALETTE[i]
        var hover=Rect2(24,y,207,30).has_point(get_local_mouse_position())
        ui.panel(self,24,y,207,30,"263248" if chosen==i or hover else "131f34",color if chosen==i or hover else "263952")
        draw_texture_rect(book.art.cache[book.SIGILS[i]],Rect2(30,y+3,20,24),false)
        ui.label(self,58,y+20,"0%d    "%(i+1)+story.SINS[i],13,color)
        ui.label(self,133,y+20,story.TITLES[i],13,"f7f0dc" if i==chosen else ui.DIM)
    ui.panel(self,242,62,372,228,"101c31","364962")
    ui.label(self,257,87,story.SINS[chosen]+"  /  "+story.TITLES[chosen],16,tint)
    ui.label(self,485,86,"生命  %d"%book.LIFE[chosen],13,ui.DIM)
    for phase_no in 3:
        var y=98+48*phase_no
        rect(256,y,344,44,"182941")
        rect(256,y,2,44,tint)
        ui.label(self,267,y+17,["I","II","III"][phase_no]+"    "+book.PHASES[chosen][phase_no],12,tint)
        for slot_no in 3:
            ui.label(self,267+slot_no*110,y+36,book.BOOK[chosen][phase_no*3+slot_no][0],13)
    ui.label(self,257,271,"激光 Lv.%d    自动炮 Lv.%d    耐久 %d"%[data.levels[0]+1,data.gear[9],data.max_hp],13,ui.BLUE)
    ui.label(self,25,324,"集中火力打断蓄力  ·  F4 返回演练",13,ui.DIM)
    ui.button(self,309,302,144,36,"V    观看演示")
    ui.button(self,462,302,152,36,"Enter   亲自迎战",true)

