extends Node2D
const CELL = 24
const BASE = Vector2(324,132)
const BEACON = Vector2(324,76)
const Mine = preload("res://mine.gd")
var borders = {}
var seen = {}
var last_cell = Vector2i(-99,-99)
var crimson = false
var world_name = ""
var camera_x = 0.0
var textures = {}
var violet = 0
var switches=0
var relic=false
var caches=0
var layer_index=0
var rock = {}
var layers = {}
var strata=preload("res://strata.gd").new()
var ore=preload("res://ore.gd").new()
var shards = []
var train = []
var swarm = []
var pilot = BASE
var velocity = Vector2.ZERO
var camera_y = 0.0
var drill_target=Vector2i.ZERO
var drilling=0.0
var drill_dir=Vector2.DOWN
var cooldown = 0.0
var charge = 0
var vault=preload("res://vault.gd").new()
var balance=preload("res://balance.gd").new()
var gear=preload("res://gadgets.gd").new()
var tech=preload("res://workshop.gd").new()
var water=0
var cobalt=0
var hp=800
var max_hp=800
var day = 1
var wave_index = 1
var waves_cleared = 0
var radio=preload("res://radio.gd").new()

func battle_span():
    return maxf(1,combat.duration)

func waiting_for_miner():
    if radio.first(self): return radio.hold(self)
    return waves_cleared==0 and balance.gathered[0]==0 and rock.size()>1391

func prep_span():
    var extra=6 if vault.has(7) else 0
    return extra+gear.span(balance.interval(waves_cleared))

func credit(iron=0,liquid=0,metal=0):
    charge+=iron
    water+=liquid
    cobalt+=metal
    balance.gathered[0]+=iron
    balance.gathered[1]+=liquid
    balance.gathered[2]+=metal

func is_night():
    return practice_index>=0 or (wave_index==5 and mode in ["siege","won","lost"])

func finish_wave():
    balance.finish()
    waves_cleared+=1
    clock=0
    ray=Vector2.ZERO
    vault.victory(self)
    if day==7 and wave_index==5:
        mode="won"
        return
    var night_reward=wave_index==5
    if night_reward:
        day+=1
        wave_index=1
        tell(story.RADIO[day-1])
    else:
        wave_index+=1
        tell("夜幕将至，第五波有罪影。回塔底整备。" if wave_index==5 else "第 %d 波已守住，返回矿区补给。" % (wave_index-1))
    mode="mine"
    if docked(): camera_y=0
    clock=maxf(0,prep_span()-balance.debt)
    gear.victory(self,night_reward)

var clock = 70.0
var actors
var practice_index = -1
var practice_auto = true
const SLOT = 9.0
var combat = preload("res://siege.gd").new()
var power = 1
var drill = 1
var tug = 1
var shop = false
var frozen = false
var sound=preload("res://soundscape.gd").new()
var music=preload("res://cave_music.gd").new()
var ui=preload("res://interface.gd").new()
var pulse = 0.0
var pulse_flash = 0.0
var elapsed = 0.0

var notice = ""
var notice_time = 0.0
var sparks = []
var story=preload("res://dream.gd").new()
@export var create_keeper=false
var hero=preload("res://keeper.gd").new()
var mode = "intro"
var font = SystemFont.new()
var ray = Vector2.ZERO
var hit = Vector2.ZERO

func world_seed():
    return randi_range(1,20000000)

func _ready():
    var arena=get_tree().has_meta("arena_enemy")
    ui.setup(create_keeper or arena or "--practice" in OS.get_cmdline_user_args())
    if DisplayServer.get_name()!="headless":
        var icon=Image.load_from_file("res://art/lamplight.png") if FileAccess.file_exists("res://art/lamplight.png") else load("res://art/lamplight.png").get_image()
        DisplayServer.set_icon(icon)
    if DisplayServer.get_name()!="headless": sound.setup(self)
    gear.setup()
    font.font_names = ["Microsoft YaHei","SimHei"]
    texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
    balance.seed_value=world_seed()
    var world = Mine.build(balance.seed_value)
    vault.setup(world[3])
    rock = world[0]
    for p in rock:
        layers[p]=rock[p][4]
    borders = world[1]
    crimson = world[2]
    ore.setup(balance.seed_value,crimson)
    strata.setup(crimson)
    world_name = "猩红" if crimson else "腐化"
    reveal()
    for name_id in ["eye"]:
        var path = "res://art/"+name_id+".png"
        if FileAccess.file_exists(path+".import") and ResourceLoader.exists(path):
            textures[name_id] = load(path)
        else:
            textures[name_id] = ImageTexture.create_from_image(Image.load_from_file(path))
    actors = preload("res://actors.gd").new()
    actors.game = self
    add_child(actors)
    if arena or "--practice" in OS.get_cmdline_user_args():
        day = 3
        power = 3
        tech.lv[0]=2
        tech.lv[4]=3
        tech.lv[5]=1
        tech.lv[6]=1
        tech.lv[7]=1
        camera_y = -144
        if arena:
            practice_auto=false
            practice_index=get_tree().get_meta("arena_enemy")
            select_practice(0)
        elif "--brain" in OS.get_cmdline_user_args():
            practice_index=practice_keys().find("crimson_brain")
            practice_auto=false
            select_practice(0)
        elif "--lizard" in OS.get_cmdline_user_args():
            practice_index=practice_keys().find("lizard")
            practice_auto=false
            select_practice(0)
        elif "--fishron" in OS.get_cmdline_user_args():
            practice_index=practice_keys().find("fishron")
            practice_auto=false
            select_practice(0)
        else:
            select_practice(1)
    story.gallery="--comic" in OS.get_cmdline_user_args()
    hero.setup(self,create_keeper and practice_index<0 and not story.gallery)
    if arena: hero.load_design()
    if story.gallery:
        story.book_art.autoplay=0
        story.begin(self,0)
        return
    if create_keeper and practice_index<0:
        story.setup()
        radio.setup(self)
        if get_tree().has_meta("back_to_arena"):
            var choice=get_tree().get_meta("back_to_arena")
            get_tree().remove_meta("back_to_arena")
            ui.open(self,"arena")
            ui.row=choice[0]
            ui.arena.monster=choice[1]
        if get_tree().has_meta("retry_primary"):
            gear.primary=get_tree().get_meta("retry_primary")
            get_tree().remove_meta("retry_primary")
            var key=InputEventKey.new()
            key.pressed=true
            key.keycode=KEY_SPACE
            _input(key)
    print("Outpost ready")

func _notification(what):
    if what==NOTIFICATION_APPLICATION_FOCUS_OUT and create_keeper and ui.prefs[11]:
        if mode in ["mine","siege"] and not (frozen or shop or gear.panel or vault.book or story.page>=0):
            ui.open(self,"pause")

func arena_return():
    var tree=get_tree()
    tree.set_meta("back_to_arena",[tree.get_meta("arena_mode",0),maxi(0,practice_index)])
    for key in ["arena_enemy","arena_mode","wave_selection"]:
        if tree.has_meta(key): tree.remove_meta(key)
    tree.change_scene_to_file("res://start.tscn")

func _input(e):
    if practice_index>=0 and get_tree().has_meta("arena_mode") and e is InputEventKey and e.pressed and e.keycode==KEY_F4:
        arena_return()
        return
    if story.input(self,e): return
    if (e is InputEventKey and e.pressed and not e.echo or e is InputEventMouseButton and e.pressed) and (mode=="intro" or frozen or shop or gear.panel):
        sound.fx("Select",-18)
    if not hero.stage.is_empty():
        hero.input(self,e)
        return
    if not (shop or gear.panel or vault.book) and ui.input(self,e): return
    if mode=="intro" and e is InputEventKey and e.pressed and e.keycode==KEY_C:
        hero.name_screen(hero.title)
        get_viewport().set_input_as_handled()
        return
    if vault.book:
        var key=e.keycode if e is InputEventKey and e.pressed and not e.echo else 0
        var point=e.position if e is InputEventMouseButton and e.pressed and e.button_index==MOUSE_BUTTON_LEFT else Vector2(-1,-1)
        if key in [KEY_V,KEY_ESCAPE] or Rect2(467,292,117,31).has_point(point):
            vault.book=false
        elif key==KEY_N or Rect2(335,292,122,31).has_point(point):
            vault.book=false
            ui.open(self,"map")
        return
    if gear.panel:
        gear.menu(self,e)
        return
    if shop:
        tech.input(self,e)
        return
    if not e is InputEventKey or e.echo or not e.pressed:
        return
    if practice_index>=0:
        if e.keycode in [KEY_LEFT,KEY_RIGHT]:
            select_practice(1 if e.keycode==KEY_RIGHT else -1)
            return
        if e.keycode==KEY_R:
            if mode=="clear" and practice_auto:
                practice_index=-1
                select_practice(1)
            else:
                select_practice(0)
            return
        if e.keycode==KEY_TAB:
            practice_auto=not practice_auto
            clock=practice_span()
            if mode=="clear":
                select_practice(0)
            return
    elif e.keycode==KEY_R and mode in ["won","lost"]:
        get_tree().reload_current_scene()
        return
    if frozen:
        return
    if mode=="intro" and e.keycode in [KEY_1,KEY_2,KEY_3]:
        gear.primary=e.keycode-KEY_1
        queue_redraw()
        return
    if mode == "intro" and e.keycode == KEY_SPACE:
        gear.lv[gear.primary]=1
        clock=prep_span()
        gear.harvest(self)
        mode = "mine"
        if story.persistent: story.begin(self,0)
        tell("送回{gold}或挖开 8 格后开始倒计时，空格可直接迎战")
        return
    if mode=="mine" and e.keycode==KEY_V:
        vault.book=true
        return
    if e.keycode==KEY_M:
        vault.recall(self)
    if practice_index<0:
        gear.use(self,e.keycode)
    if mode=="siege" and e.keycode==KEY_SPACE and pulse<=0 and pilot.distance_to(BASE)<1:
        pulse_flash = .5
        pulse = 8.0-0.5*violet-2*int(relic)
        combat.blast(self)
        return
    if returning() and e.keycode==KEY_Q and train.size():
        ore.release(self)
    if mode != "mine":
        return
    if docked() and e.keycode==KEY_TAB:
        shop = not shop
        notice_time = 0
        return
    if docked() and e.keycode in [KEY_1,KEY_2,KEY_3,KEY_4]:
        buy(e.keycode-KEY_1)
        return
    if shop:
        return
    if e.keycode == KEY_Q and train.size():
        ore.release(self)
    if docked() and e.keycode == KEY_SPACE:
        sound.fx("Terminal01_BattleButton")
        clock = 0

func returning():
    return mode=="siege" and practice_index<0 and not docked()

func docked():
    return pilot.distance_to(BASE)<32 and pilot.y<=134

func tell(t):
    notice = t
    notice_time = 3.5

func buy(i):
    tech.buy(self,i)

func burst(pos,tint):
    for i in (3 if ui.prefs[4] else 9):
        sparks.append([pos,Vector2.RIGHT.rotated(randf()*TAU)*randf_range(18,78),.33,tint])

func _physics_process(dt):
    queue_redraw()
    story.tick(self,dt)
    music.tick(self,dt)
    sound.tick(self,dt)
    if not hero.stage.is_empty():
        hero.timer+=dt
        return
    actors.queue_redraw()
    if story.page>=0: return
    if mode not in ["mine","siege"]:
        return
    radio.tick(self,dt)
    if frozen:
        return
    notice_time -= dt
    if shop or gear.panel or vault.book:
        return
    elapsed += dt
    for i in range(sparks.size()-1,-1,-1):
        var f = sparks[i]
        f[0] += f[1]*dt
        f[2] -= dt
        if f[2]<=0:
            sparks.remove_at(i)
    if mode=="siege" or not waiting_for_miner():
        if mode=="mine":
            gear.production(self,dt)
        clock -= dt
    ore.tick(self,dt)
    drilling=maxf(0,drilling-dt)
    cooldown -= dt
    if mode == "mine":
        gear.mine_tick(self,dt)
        dig(dt)
        if clock<=0:
            mode = "siege"
            vault.dodge=vault.has(10)
            gear.begin()
            combat.start(self)
            clock=battle_span()
            pulse = 0
            pulse_flash = 0
            if docked():
                pilot=BASE
                velocity=Vector2.ZERO
            notice_time = 0

    else:
        var cursor = get_global_mouse_position()+Vector2(round(camera_x),round(camera_y))
        defend(dt,cursor,Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT),Input.is_mouse_button_pressed(MOUSE_BUTTON_RIGHT))
    camera_x = move_toward(camera_x, clampf(pilot.x-320,-144,176) if mode=="mine" or returning() else 0.0,dt*380)
    var focus = -144.0 if mode in ["siege","won"] and not returning() else clampf(pilot.y-175,0,780)
    camera_y = move_toward(camera_y,focus,dt*420)
    if hp<=0:
        mode = "lost"

func reveal():
    var cell = Vector2i((pilot/CELL).floor())
    if cell==last_cell:
        return
    last_cell = cell
    var sight=4+mini(2,caches)
    for x in range(-sight,sight+1):
        for y in range(-sight,sight+1):
            if x*x+y*y<=sight*sight+1:
                seen[cell+Vector2i(x,y)] = true

func dig(dt):
    reveal()
    var pos_cell=Vector2i((pilot/CELL).floor())
    layer_index=layers.get(pos_cell,Mine.band(pos_cell.y))
    var axis = Vector2(int(Input.is_key_pressed(KEY_D))-int(Input.is_key_pressed(KEY_A)),int(Input.is_key_pressed(KEY_S))-int(Input.is_key_pressed(KEY_W))).normalized()
    var vmax=tech.SPEED[tech.lv[8]]
    if gear.fruit>0:
        vmax+=[0,25,40,65,105][gear.lv[2]]+30*int(gear.has(2,1))
    if vault.has(2) and train.is_empty():
        vmax*=1.5
    var flight=maxf(vmax*.24,vmax-train.size()*tech.DRAG[tug-1]*(.5 if vault.has(9) else 1))
    if vault.has(14) and axis.y<0:
        axis.y*=2
    velocity=velocity.lerp(axis*flight*2.7,minf(1,dt*(5 if axis!=Vector2.ZERO else 4)))
    var steps=maxi(1,ceili(velocity.length()*dt/12.0))
    for step in steps:
        move_miner(axis,dt/steps)
    vault.visit(self)
    haul()

func move_miner(axis,dt):
    for i in 2:
        var pos = pilot
        pos[i] += velocity[i]*dt
        pos = pos.clamp(Vector2(-136,46),Vector2(808,1096))
        # Keep the whole keeper inside the dome above the mine entrance.
        if pos.y<144:
            var height=maxf(0,combat.HUB.y-pos.y)
            var inner=combat.R-10
            if height*height+pow(pos.x-combat.HUB.x,2)>inner*inner:
                velocity[i]=0
                continue
        var blocked = false
        for corner in [Vector2(-7,-7),Vector2(7,-7),Vector2(-7,7),Vector2(7,7)]:
            var tile = Vector2i(((pos+corner)/CELL).floor())
            if tile.y>=6 and (not borders.has(tile.y) or tile.x<borders[tile.y].x or tile.x>borders[tile.y].y):
                blocked = true
                break
            if rock.has(tile):
                blocked = true
                if axis[i]!=0 and axis[i]*velocity[i]>0:
                    drill_dir=Vector2.RIGHT*signf(axis.x) if i==0 else Vector2.DOWN*signf(axis.y)
                    drilling=.13
                    drill_target=tile
                if cooldown<=0 and axis[i]!=0 and axis[i]*velocity[i]>0:
                    sound.fx(sound.DIG[rock[tile][5]],-9,.08,.06)
                    cooldown = .35
                    hit = Vector2(tile)*CELL+Vector2(12,12)
                    if rock[tile][1]==9:
                        tell("地表不可开采，从塔心矿井通行" if tile.y==6 else "封岩无法钻穿，沿岩壁寻找左侧或右侧入口")
                        break
                    if rock[tile][1]==7 and switches<2:
                        tell("遗物封印中   已激活 %d / 2 个开关"%switches)
                        break
                    var strength=tech.DRILL[drill-1]
                    if gear.fruit>0:
                        strength*= [1,1.2,1.3,1.45,1.65][gear.lv[2]]*(1.25 if gear.has(2,3) else 1)
                    gear.strike(self,tile)
                    rock[tile][0] -= strength
                    if rock[tile][0]<=0:
                        sound.fx(sound.BREAK.get(rock[tile][1],"Tilecrumble2"),-10)
                        match rock[tile][1]:
                            1,4,5: ore.drop(self,hit,rock[tile][1])
                            6:
                                switches+=1
                                tell("遗物开关  %d / 2    两个开关位于深度 32"%switches)
                            7:
                                relic=true
                                max_hp+=300
                                hp+=300
                                tell("取得地核遗物   耐久 +300，震荡波冷却缩短 2 秒")
                            8:
                                gear.cores+=1
                                caches+=1
                                tell("补给箱   配件核心 +1"+("，视野 +1" if caches<=2 else ""))
                            2:
                                hp = mini(max_hp,hp+120)
                                credit(1)
                                tell("猩红心脏   耐久 +120，{gold} +1")
                            3:
                                violet = mini(6,violet+1)
                                credit(1)
                                tell("腐化晶核   震荡波冷却 %.1f 秒，{gold} +1" % (8.0-0.5*violet))
                        burst(hit,"64d7c2" if rock[tile][1] else "bc927a")
                        rock.erase(tile)
                break
        if blocked:
            velocity[i] = 0
        else:
            if i==0:
                vault.cross(self,pilot,pos)
            pilot = pos

func haul():
    if Input.is_key_pressed(KEY_E):
        ore.attach(self)
    if docked():
        deliver()

func deliver():
    if train.is_empty():
        return
    var totals=[0,0,0]
    for ore in train:
        totals[{1:0,4:1,5:2}[ore.kind]]+=1
    for k in 3:
        if totals[k]: sound.fx(["ironarb","waterarb","CoboltArb"][k],-11)
    vault.delivery(self,totals)
    credit(totals[0],totals[1],totals[2])
    if waves_cleared==0 and balance.gathered[0]==totals[0] and totals[0]>0:
        tell("「拿到{gold}了？按 Tab 打开工坊。还是老规矩，你管炮。」")
    else:
        tell("交付   {gold} +%d    水 +%d    {metal} +%d    Tab 工坊"%totals)
    train.clear()

func spawn(kind,pos,health):
    combat.add(self,kind,pos,health)

func defend(dt,target,fire=true,held=false):
    if returning():
        gear.mine_tick(self,dt)
        dig(dt)
    var online=docked()
    if online:
        pilot=BASE
        velocity=Vector2.ZERO
        deliver()
    pulse_flash = maxf(0,pulse_flash-dt)
    pulse = maxf(0,pulse-dt)
    if practice_index<0 and balance.debt<balance.interval(waves_cleared):
        gear.production(self,dt)
    combat.wave(self)
    vault.swarm_tick(self,dt)
    gear.fight(self,dt)
    combat.tick(self,dt,target,online and fire,online and held)
    if practice_index<0:
        balance.monitor(self,dt)
    var empty = swarm.is_empty() and combat.deaths.is_empty()
    if practice_index>=0:
        if hp<=0 or clock<=0 or empty:
            hp=maxi(1,hp)
            if practice_auto and practice_index+1<practice_keys().size():
                select_practice(1)
            else:
                mode="clear"
                swarm.clear()
                combat.deaths.clear()
                ray=Vector2.ZERO
        return
    if hp<=0:
        mode = "lost"
        return
    if empty and combat.plan.is_empty():
        finish_wave()

func rect(x,y,w,h,c):
    draw_rect(Rect2(x,y,w,h),Color(c))

func mineral_names(text):
    return text.replace("{gold}","赤金" if crimson else "靛金").replace("{metal}","精金" if crimson else "钛金")

func words(x,y,t,size=14):
    t=mineral_names(t)
    draw_string(font,Vector2(x,y),t,HORIZONTAL_ALIGNMENT_LEFT,-1,size,Color("ffedca"))

func _draw():
    if story.page>=0:
        story.draw(self)
        return
    if not hero.stage.is_empty():
        hero.draw(self)
        return
    if mode=="intro":
        ui.intro(self)
        if ui.page!="": ui.menu(self)
        return
    draw_set_transform(Vector2(-round(camera_x),-round(camera_y)))
    rect(-160,0,1000,1160,"101322")
    ui.horizon.surface(self)
    draw_mine()
    vault.paint(self)
    gear.paint(self)
    ore.paint(self)
    var a = pilot.round()
    if pilot.y>148:
        for i in 5:
            draw_circle(a,56-i*9,Color("ffd7870b"))
        ui.survey.pointer(self,a)
    if drilling>0 and drill_dir.x!=0: hero.facing=int(drill_dir.x)
    elif absf(velocity.x)>6: hero.facing=1 if velocity.x>0 else -1
    if velocity.length()>10 and (mode=="mine" or returning()):
        rect(a.x-hero.facing*6-2,a.y+6,4,4+int(elapsed*40)%6,"ffb243")
    var screen=a-Vector2(round(camera_x),round(camera_y))
    var kick=maxf(0,(cooldown-.24)*17) if drilling>0 else 0.0
    hero.avatar(self,screen-drill_dir*kick,.5,hero.facing)
    if drilling>0:
        hero.drill(self,screen,drill_dir,elapsed,kick,drill)
    draw_set_transform(Vector2(-round(camera_x),-round(camera_y)))
    for f in sparks:
        rect(f[0].x,f[0].y,3,3,f[3])
    for m in swarm:
        if m.kind=="bolt" or m.hide:
            continue
        if m.kind=="lizard":
            var opacity=.42-.30*m.leap
            rect(round(m.pos.x+m.side*23)-32,141,64,3,Color(.04,.015,.09,opacity))
            continue
        var shadow = clampf((m.pos.y-8)/123,.0,1)
        if shadow>.05:
            var width = round(m.radius*(.5+shadow*.65))
            rect(round(m.pos.x)-width,141,2*width,4,Color(.04,.015,.09,.46*shadow))
            rect(round(m.pos.x)-width*.66,142,width*1.32,2,Color(.03,.01,.05,.62*shadow))
    for corpse in combat.deaths:
        if corpse.has("sin"): combat.sins.art.draw(self,corpse,combat.sins)
        if corpse.kind=="lizard":
            combat.Roster.Lizard.draw_body(self,corpse,crimson)
    for m in swarm:
        var v = m.pos
        if m.kind=="bolt":
            if m.has("track"):
                combat.Roster.Moves.Shot.draw(self,m)
                continue
            if m.get("style","")=="sin":
                combat.sins.art.projectile(self,m)
                continue
            match m.get("style","orb"):
                "nerve":
                    if m.launched:
                        draw_line(v,v-m.dir*18,Color("ff72867f" if crimson else "d793ff80"),5)
                    continue
                "acid":
                    draw_line(v,v-m.get("dir",Vector2.ZERO)*11,Color("94e24d99"),4)
                    draw_circle(v,5,Color("58862a"))
                    draw_circle(v,3,Color("d5ff62"))
                    continue
                "stone":
                    draw_circle(v,10,Color("192135"))
                    draw_circle(v,8,Color("6795c0"))
                    rect(v.x-5,v.y-5,7,3,"d2f1ff")
                    continue
                "bubble":
                    draw_circle(v,9,Color("60f1ee40"))
                    draw_arc(v,9,0,TAU,20,Color("83f4ff"),1.5)
                    draw_circle(v-Vector2(3,4),2,Color.WHITE)
                    continue
                "rain":
                    draw_line(v,v-Vector2(0,16),Color("91e3ff"),3)
                    draw_line(v,v-Vector2(0,9),Color.WHITE,1)
                    continue
                "wave":
                    rect(v.x-5,v.y-2,10,4,"ffffff")
                    rect(v.x-2,v.y-5,4,10,"ffffff")
                    continue
                "feather":
                    var tail=v-m.get("dir",Vector2.RIGHT)*13
                    draw_line(v,tail,Color("8dd9fc"),4)
                    draw_line(v,tail,Color.WHITE,1)
                    continue
                "note":
                    draw_circle(v,4,Color.WHITE)
                    rect(v.x+2,v.y-10,2,10,"ffffff")
                    rect(v.x+3,v.y-10,4,2,"ffffff")
                    continue
                "ring":
                    draw_arc(v,5,0,TAU,16,Color.WHITE,2)
                    continue
            draw_circle(v,5,Color("ff5f78"))
            draw_circle(v,2,Color.WHITE)
            continue
        draw_mob(m)
    if mode=="siege":
        combat.paint(self)
        if pulse_flash>0:
            draw_arc(combat.HUB,(.5-pulse_flash)*360,-PI,0,48,Color("94e9fc"),3)
    draw_set_transform(Vector2.ZERO)
    if mode in ["mine","siege"]:
        ui.status(self)
    if mode=="siege":
        for enemy in swarm:
            if enemy.has("sin"):
                combat.sins.art.hud(self,enemy,combat.sins)
                break
            if enemy.get("rank",-1)==2:
                rect(218,34,204,26,"16162bec")
                var label="精英  "+combat.Roster.TYPES[enemy.kind][0].split(" · ")[-1]
                ui.label(self,218,50,label+"   %d / %d"%[ceili(enemy.health),enemy.max_hp],12,ui.GOLD,204)
                rect(220,55,200*enemy.health/float(enemy.max_hp),3,"ffd467")
                break
    if mode=="mine" and pilot.y>145 and not docked():
        rect(12,37,242,24,"101322e6")
        rect(12,37,4,24,"ff5855" if crimson else "be85ff")
        words(23,54,"%s    深度 %d / 40    开关 %d/2" % [Mine.NAMES[layer_index],clampi(int(pilot.y/24)-5,1,40),switches],13)
        rect(622,53,5,214,"18182c")
        for k in 4:
            rect(623,54+[0,53,111,164][k],3,[52,57,52,47][k],Mine.RED[k] if crimson else Mine.PURPLE[k])
        rect(617,54+clampf((pilot.y-144)/960,0,1)*210,12,3,"fff4af")
    if drilling>0 and rock.has(drill_target) and not shop:
        var block=rock[drill_target]
        var material={1:"{gold}",4:"水",5:"{metal}",9:"封岩"}.get(block[1],"岩石")
        rect(13,65,139,25,"101322ed")
        words(20,81,material,12)
        if block[1]==9:
            words(60,81,"无法钻穿",12)
        else:
            for j in 5:
                rect(55+j*17,73,14,6,"ffc066" if j<=block[5] else "383952")
            rect(55,83,82*block[0]/float(block[3]),2,"81ebe2")
    if mode in ["mine","siege"]:
        gear.hud(self)
        vault.hud(self)
    if shop:
        draw_shop()
    if mode in ["clear","won","lost"]:
        rect(0,0,640,360,"080d1eb0")
        rect(110,104,420,152,"121e33")
        rect(110,104,420,3,ui.GOLD)
        ui.label(self,110,152,{"clear":"演练完成","won":"七天守卫完成","lost":"最后一盏灯熄灭了"}[mode],22,ui.GOLD,420)
        var result="已完成本轮演练" if mode=="clear" else "第 %d 天    守住 %d / 35 波    耐久 %d"%[day,waves_cleared,hp]
        ui.label(self,110,185,result,14,ui.DIM,420)
        ui.label(self,110,226,("七罪已尽    " if mode=="won" else "")+"R   重新开始",14,ui.BLUE,420)
    if story.book: story.journal(self)
    if gear.panel:
        gear.draw(self)
    if ui.page!="": ui.menu(self)

func draw_shop():
    tech.draw(self)

func draw_mob(m):
    if m.has("sin"):
        combat.sins.art.draw(self,m,combat.sins)
        return
    if m.has("role"):
        combat.Roster.cue(self,m)
        return
func draw_mine():
    var t = .5+.5*sin(elapsed*3)
    for row in borders:
        var y = row*24
        if y<camera_y-24 or y>camera_y+360:
            continue
        var edge = borders[row]
        var bedrock = "1d1121" if crimson else "0b0d1b"
        rect(-160,y,160+edge.x*24,24,bedrock)
        rect((edge.y+1)*24,y,840-(edge.y+1)*24,24,bedrock)
        for col in range(maxi(edge.x,floori(camera_x/24)),mini(edge.y+1,ceili((camera_x+640)/24))):
            var p = Vector2i(col,row)
            if not seen.has(p) and row>6:
                strata.unknown(self,p)
                continue
            if not rock.has(p):
                strata.tunnel(self,p)
                continue
            var b = rock[p]
            var x = col*24
            if b[1]==9:
                if row==6:
                    strata.draw_tile(self,p,b)
                    rect(x,y,24,5,"242639")
                    rect(x+1,y,22,2,"8c92a1")
                    if col in [12,14]: rect(x+1,y,22,2,"ffc16c")
                else: vault.seal(self,x,y)
                continue
            strata.draw_tile(self,p,b)
            match b[1]:
                6,7,8:
                    strata.artifact(self,Vector2(x,y),b[1])
                2:
                    draw_circle(Vector2(x+12,y+12),10+t*3,Color("ff543b40"))
                    draw_texture_rect(textures.eye,Rect2(x+2,y+2,20,20),false)
                3:
                    draw_circle(Vector2(x+12,y+12),10+t*3,Color("a15bff50"))
                    for i in range(-7,8):
                        var w = 7-absi(i)
                        rect(x+12-w,y+12+i,2*w,1,"ce90ff" if i<2 else "9254d7")
                    rect(x+10,y+9,4,5,"fffaff")

func practice_name():
    if practice_index<0:
        return "混合演练"
    var kind = practice_keys()[practice_index]
    return combat.Roster.LABEL[combat.Roster.rank(kind)]+" · "+combat.Roster.TYPES[kind][0].split(" · ")[-1]

func practice_keys():
    return combat.Roster.TYPES.keys()

func practice_span():
    if practice_index>=0 and practice_keys()[practice_index]=="crimson_brain": return 23.0
    return SLOT if practice_auto else 20.0

func select_practice(step):
    var keys = practice_keys()
    if practice_index<0 and step<0:
        practice_index = 0
    practice_index = posmod(practice_index+step,keys.size())
    mode = "siege"
    clock = practice_span()
    hp = max_hp
    pulse = 0
    pulse_flash = 0
    frozen = false
    ray = Vector2.ZERO
    swarm.clear()
    sparks.clear()
    combat.start(self)
    combat.plan.clear()
    var kind = keys[practice_index]
    combat.add(self,kind,Vector2(35 if practice_index%2==0 else 605,-48))

