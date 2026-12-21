extends "res://outpost.gd"

var records=[]
var world_id=0
var index=4
var screen="pick"
var auto_play=false
var locked_target=null
var seconds=0.0
var pending=false
const WATCH=Rect2(309,302,144,36)
const PLAY=Rect2(462,302,152,36)
const SWITCH=Rect2(466,18,148,32)

func world_seed():
    return records[world_id][index].seed

func _ready():
    for name_id in ["red","purple"]:
        records.append(str_to_var(FileAccess.get_file_as_string("res://waves_"+name_id+".txt")))
    var request=get_tree().get_meta("wave_selection",[0,4,"pick",false])
    world_id=request[0]
    index=request[1]
    screen=request[2]
    auto_play=request[3]
    super._ready()
    hero.load_design()
    actors.visible=screen=="battle"
    if screen=="battle": start_battle()

func start_battle():
    var data=records[world_id][index].duplicate(true)
    day=1+int(index/5)
    wave_index=index%5+1
    waves_cleared=index
    tech.lv=data.levels
    power=tech.lv[0]+1
    drill=tech.lv[2]+1
    tug=tech.lv[3]+1
    max_hp=data.max_hp
    hp=max_hp
    gear.lv=data.gear
    gear.tree.bits=data.mods
    gear.cores=data.cores
    vault.owned=data.owned
    vault.dodge=vault.has(10)
    violet=data.violet
    relic=data.relic
    caches=data.caches
    charge=data.inventory[0]
    water=data.inventory[1]
    cobalt=data.inventory[2]
    balance.gathered=data.gathered
    balance.modifier=data.modifier
    balance.previous=data.previous
    balance.penalty=data.penalty
    mode="siege"
    camera_y=-144
    gear.begin()
    combat.start(self)
    combat.plan=data.plan
    combat.duration=data.duration
    clock=battle_span()
    seed(data.seed+index)

func finish_wave():
    screen="win"
    actors.visible=false
    ray=Vector2.ZERO

func launch(next,watch=false):
    if pending: return
    pending=true
    get_tree().set_meta("wave_selection",[world_id,index,next,watch])
    get_tree().call_deferred("reload_current_scene")

func cell_box(i):
    return Rect2(26+int(i/5)*85,89+(i%5)*28,78,25)

func _input(e):
    if pending: return
    var k=e.keycode if e is InputEventKey and e.pressed and not e.echo else 0
    var click=e is InputEventMouseButton and e.pressed and e.button_index==MOUSE_BUTTON_LEFT
    var p=e.position if click else Vector2(-1,-1)
    if k==KEY_F4 or (screen=="pick" and k==KEY_ESCAPE):
        arena_return()
        return
    if screen=="pick":
        if k==KEY_X or SWITCH.has_point(p): world_id=1-world_id
        if k in [KEY_LEFT,KEY_RIGHT]: index=posmod(index+(5 if k==KEY_RIGHT else -5),35)
        if k in [KEY_UP,KEY_DOWN]: index=posmod(index+(1 if k==KEY_DOWN else -1),35)
        for j in 35:
            if cell_box(j).has_point(p): index=j
        if k==KEY_ENTER or PLAY.has_point(p): launch("battle")
        if k==KEY_V or WATCH.has_point(p): launch("battle",true)
        queue_redraw()
        return
    if k==KEY_TAB or (screen!="battle" and k==KEY_ESCAPE):
        launch("pick")
        return
    if k==KEY_R:
        launch("battle",auto_play)
        return
    if screen!="battle":
        if k==KEY_ENTER or PLAY.has_point(p):
            index=(index+1)%35
            launch("battle",auto_play)
        if WATCH.has_point(p): launch("pick")
        return
    if story.book or k==KEY_J:
        story.input(self,e)
        return
    if k==KEY_V:
        auto_play=not auto_play
        locked_target=null
        return
    if k==KEY_ESCAPE:
        frozen=not frozen
        return
    if not frozen and not auto_play and k==KEY_SPACE: super._input(e)

func defend(dt,target,fire=true,held=false):
    combat.guided=auto_play
    if auto_play:
        var choice=null
        var best=INF
        for m in swarm:
            if m.kind=="bolt" or m.hide or m.health<=0: continue
            var distance=m.pos.distance_to(combat.HUB)-(55 if m.rank==2 else 0)
            if distance<best:
                choice=m
                best=distance
        if locked_target==null or locked_target.health<=0 or locked_target.hide or not swarm.has(locked_target):
            locked_target=choice
        target=locked_target.pos if locked_target!=null else BEACON
        if pulse<=0 and best<157 and swarm.any(combat.in_blast):
            var event=InputEventKey.new()
            event.keycode=KEY_SPACE
            event.pressed=true
            super._input(event)
        var delta=absf(combat.angle-(target-combat.HUB).angle())
        fire=locked_target!=null and delta<(.32 if combat.ignition>0 else .095)
        held=locked_target!=null and combat.recharge<=0 and (locked_target.health>=75 or combat.focus>0) and (combat.focus<.99 or not combat.lined_up(self))
        if held: fire=false
    super.defend(dt,target,fire,held)

func _physics_process(dt):
    if screen!="battle" or pending or frozen:
        if screen in ["win","loss"] and sound.host:
            sound.mix_layers({},dt)
            if sound.bridge.playing: sound.bridge.stop()
        elif frozen and screen=="battle": sound.tick(self,dt)
        queue_redraw()
        return
    seconds+=dt
    super._physics_process(dt)
    if hp<=0:
        screen="loss"
        actors.visible=false

func _draw():
    if screen=="battle":
        super._draw()
        if story.book: return
        if swarm.any(func(m): return m.has("sin")):
            rect(7,34,152,22,"0b1226ea")
            ui.label(self,12,50,"V "+("接管" if auto_play else "演示")+"   R 重试   Tab 返回",11,ui.BLUE)
        else:
            rect(10,34,200,23,"0b1226ea")
            ui.label(self,16,50,"V "+("接管" if auto_play else "演示")+"    R 重试    Tab 选波",12,ui.BLUE)
        if frozen:
            rect(185,151,270,52,"101b30fa")
            ui.label(self,185,183,"已暂停    Esc 继续",16,ui.GOLD,270)
        return
    rect(0,0,640,360,"091224")
    var data=records[world_id][index]
    var tint="ff9486" if world_id==0 else "bfabff"
    var title="猩红" if world_id==0 else "腐化"
    rect(26,21,3,25,tint)
    ui.label(self,40,42,"波次演练",20)
    ui.label(self,153,41,"第 %d 天    第 %d 波    /    总第 %02d 波"%[1+int(index/5),index%5+1,index+1],14,ui.DIM)
    if screen=="pick":
        ui.button(self,466,18,148,32,title+"    X 切换世界",true)
        for j in 7: ui.label(self,26+85*j,78,"第 %d 天"%(j+1),13,ui.DIM,78)
        for j in 35:
            var b=cell_box(j)
            var hot=b.has_point(get_local_mouse_position())
            var night=j%5==4
            var color=ui.GOLD if j==index else (tint if night else "a5bdd4")
            ui.panel(self,b.position.x,b.position.y,78,25,"493526" if j==index else ("263959" if hot else ("27213b" if night else "16263c")),color if j==index or hot else "32415d")
            ui.label(self,b.position.x,b.position.y+17,("%02d  夜" if night else "%02d")%(j+1),13,color,78)
        ui.button(self,309,302,144,36,"V    观看演示")
        ui.button(self,462,302,152,36,"Enter   亲自迎战",true)
        ui.label(self,26,325,"方向键选波    ·    F4 返回哨站演练",12,ui.DIM)
    else:
        ui.label(self,20,126,"守住阵线" if screen=="win" else "穹顶失守",26,ui.BLUE if screen=="win" else ui.RED,600)
        ui.label(self,20,168,"%s    ·    %.1f 秒    ·    剩余耐久 %d / %d"%[title,seconds,hp,max_hp],16,ui.DIM,600)
        ui.label(self,26,325,"R   重试本波",14,ui.GOLD)
        ui.button(self,309,302,144,36,"Tab   选波")
        ui.button(self,462,302,152,36,"Enter   下一波" if index<34 else "Enter   第一波",true)
    ui.panel(self,26,237,588,56,"14253c","354b69")
    ui.label(self,39,258,"敌军 %d    ·    小小怪 %d    小怪 %d    精英 %d"%[data.plan.size(),data.counts[0],data.counts[1],data.counts[2]],13,tint)
    ui.label(self,429,258,"穹顶耐久  %d"%data.max_hp,13,ui.BLUE)
    ui.label(self,39,281,"激光 Lv.%d     护盾 Lv.%d     自动炮 Lv.%d    专精 %d / 5     %s"%[data.levels[0]+1,data.gear[0],data.gear[9],String.num_int64(data.mods[9],2).count("1"),"异界灯芯" if data.gear[14] else ""],13)

