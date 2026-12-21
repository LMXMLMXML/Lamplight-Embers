extends RefCounted
# Matches vault.GAMES. Integrated loudness in LUFS, measured on supplied tracks.
const LUFS=[-17.7,-12.6,-12.5,-20.9,-14.4,-13.9]
var players={}
var fades={}
var current=-1
var resume={}

func zone(w):
    if w.mode!="mine" and not w.returning(): return -1
    for c in w.vault.caves:
        if not c.found: continue
        var offset=(w.pilot-w.vault.pos(c)).abs()
        var margin=8 if int(c.item/3)==current else 0
        if offset.y<60+margin and offset.x<(60 if offset.y>=36+margin else 108)+margin:
            return int(c.item/3)
    return -1

func start(w,id):
    var path="res://music/%d.mp3"%id
    var stream
    if FileAccess.file_exists(path):
        stream=AudioStreamMP3.load_from_file(path)
    elif ResourceLoader.exists(path):
        stream=load(path)
    if not stream: return
    stream.loop=true
    var player=AudioStreamPlayer.new()
    player.stream=stream
    player.volume_db=-80
    w.add_child(player)
    players[id]=player
    fades[id]=0.0
    player.play(fposmod(resume.get(id,0.0),stream.get_length()))

func stop_all():
    for p in players.values():
        p.stop()
        p.queue_free()
    players.clear()
    fades.clear()
    current=-1

func tick(w,dt):
    if w.story.page>=0: return
    var target=zone(w) if w.ui.prefs[5]>0 else -1
    if target!=current:
        current=target
        if current>=0 and not players.has(current): start(w,current)
    for id in players.keys():
        var p=players[id]
        fades[id]=move_toward(fades[id],1.0 if id==current else 0.0,dt/1.25)
        if fades[id]<=0:
            resume[id]=p.get_playback_position()
            p.stop()
            p.queue_free()
            players.erase(id)
            fades.erase(id)
        else:
            var gain=sin(fades[id]*PI*.5)*w.ui.prefs[5]/100.0*(.35 if w.frozen else 1.0)
            p.volume_db=maxf(-80,-21-LUFS[id]+linear_to_db(maxf(.0001,gain)))

