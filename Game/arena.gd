extends RefCounted
const OPEN=Rect2(382,14,125,29)
const EXIT=Rect2(508,48,91,28)
const PREV=Rect2(226,135,36,36)
const NEXT=Rect2(544,135,36,36)
const START=Rect2(393,260,187,35)
const MODES=["怪物演练","波次挑战","七罪挑战"]
const SCENES=["outpost","waves","boss_duel"]
var monster=0

func handle(w,key,p):
    var ui=w.ui
    if key in [KEY_F4,KEY_ESCAPE] or EXIT.has_point(p):
        ui.back(w)
        return
    if key in [KEY_UP,KEY_DOWN]:
        ui.row=posmod(ui.row+(1 if key==KEY_DOWN else -1),3)
    for i in 3:
        if Rect2(56,105+49*i,138,41).has_point(p): ui.row=i
    if ui.row==0:
        var step=0
        if key==KEY_LEFT or PREV.has_point(p): step=-1
        if key==KEY_RIGHT or NEXT.has_point(p): step=1
        if key in [KEY_PAGEUP,KEY_PAGEDOWN]: step=-10 if key==KEY_PAGEUP else 10
        monster=posmod(monster+step,w.practice_keys().size())
    if key in [KEY_ENTER,KEY_KP_ENTER,KEY_SPACE] or START.has_point(p):
        var tree=w.get_tree()
        if ui.row==0: tree.set_meta("arena_enemy",monster)
        tree.set_meta("arena_mode",ui.row)
        tree.change_scene_to_file("res://"+SCENES[ui.row]+".tscn")

func draw(w):
    var ui=w.ui
    w.rect(0,0,640,360,"050916da")
    ui.panel(w,35,36,570,285,"10192c","46536b")
    w.rect(56,36,91,3,ui.GOLD)
    ui.label(w,56,72,"哨站演练",22)
    ui.label(w,178,70,"独立挑战   /   不影响剧情进度",13,ui.DIM)
    ui.button(w,508,48,83,28,"Esc  返回")
    for i in 3:
        ui.button(w,56,105+49*i,138,41,"0%d    "%(i+1)+MODES[i],ui.row==i)
    ui.label(w,56,283,"↑ ↓   选择模式",13,ui.DIM)
    ui.panel(w,211,99,380,146,"17233a","344660")
    if ui.row==0:
        var keys=w.practice_keys()
        var kind=keys[monster]
        var roster=w.combat.Roster
        var entry=roster.Moves.BOOK[kind]
        var clip=w.combat.clips[kind][roster.TYPES[kind][1]]
        var f=clip[1][int(Time.get_ticks_msec()*.001*clip[0])%clip[1].size()]
        var tex=w.actors.frame_texture(f,2)
        var size=tex.get_size()
        size*=minf(2,58/maxf(size.x,size.y))
        w.draw_texture_rect(tex,Rect2(Vector2(303,154)-size*.5,size),false)
        ui.button(w,226,135,36,36,"‹")
        ui.button(w,544,135,36,36,"›")
        ui.label(w,348,126,"%02d / %02d     "%[monster+1,keys.size()]+roster.LABEL[roster.rank(kind)],12,ui.DIM)
        ui.label(w,348,152,roster.TYPES[kind][0].split(" · ")[-1],17)
        ui.label(w,348,177,entry[0],13,ui.BLUE)
        w.rect(226,192,350,1,"3a495e")
        ui.label(w,227,222,entry[1],12,ui.GOLD)
        ui.label(w,220,282,"← → 换怪    PgUp/Dn 翻组",11,ui.DIM)
    else:
        ui.label(w,235,141,"七天，三十五场守卫战" if ui.row==1 else "七名对手，三段攻势",20,ui.GOLD)
        ui.label(w,235,178,"每波使用当期装备，满耐久开战。" if ui.row==1 else "使用当夜装备，单独挑战一名大罪。",14)
        ui.label(w,235,217,"X  切换世界     V  观察演示     Tab  返回选择",12,ui.BLUE)
    ui.button(w,393,260,187,35,"Enter    进入"+MODES[ui.row],true)

