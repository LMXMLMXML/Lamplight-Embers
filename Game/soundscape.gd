extends RefCounted
const MINES=["chalk","cistern","geode","mantle"]
const TITLE="lantern"
const LOSS="rain"
const WIN="morning"
const NIGHT="seven"
const FINAL="horizon"
const STORY=["rift","soda","two_knocks"]
const SCORE=[TITLE,LOSS,WIN,NIGHT,FINAL,"solder","critical","swarm"]+MINES+STORY
const BATTLE_BPM={"swarm":150,NIGHT:156,"critical":176,FINAL:170}
var bridge
var last_phase=""
var handoff=0.0
var critical=false
var return_db=0.0
var battle_positions={}
var duck_db=0.0
var duck_until=0.0
const COMIC_FX=["shatter","pulse","thunder"]
const ALIASES={"core":"ENGINEER Relic1","discovery":"ENGINEER Gadget1","liz_warn":"Beast_roar_02","liz_bite":"Beast_jump_03","liz_hit":"Beast_hit_01","liz_end":"Beast_Death_01"}
const DIG=["Dig_Density_0","Dig_Density_01","Dig_Density_03","Dig_Density_04","Dig_Density_05"]
const BREAK={1:"Iron",4:"Water",5:"Cobolt",6:"ChamberTileBreak",7:"core",8:"discovery"}
var host
var layers={}
var mine_position=0.0
var track_cache={}
var blend_depth=-1.0
var cache={}
var voices=[]
var last={}
var rng=RandomNumberGenerator.new()
var prior=""
var paused=false
var terminal=false
var warning=false
var beam=-1
var flying=false
var time=0.0

func setup(w):
    if host: return
    host=w
    bridge=AudioStreamPlayer.new()
    host.add_child(bridge)
    rng.randomize()
    for i in 8:
        var speaker=AudioStreamPlayer2D.new()
        speaker.max_distance=1300
        speaker.panning_strength=1.6
        host.add_child(speaker)
        creatures.append(speaker)
    for i in 14:
        var p=AudioStreamPlayer.new()
        host.add_child(p)
        voices.append(p)

func stream(key,repeat=false):
    if track_cache.has(key): return track_cache[key]
    if cache.has(key): return cache[key]
    var folder="score" if key in SCORE or key.begins_with("sin_") or key.begins_with("into_") or key=="homeward" else ("echo" if key in COMIC_FX else "audio")
    var base="res://"+folder+"/"+ALIASES.get(key,key)
    var audio
    if FileAccess.file_exists(base+".ogg"):
        audio=AudioStreamOggVorbis.load_from_file(base+".ogg")
    elif FileAccess.file_exists(base+".wav"):
        audio=AudioStreamWAV.load_from_file(base+".wav")
    else:
        audio=load(base+(".ogg" if ResourceLoader.exists(base+".ogg") else ".wav"))
    if audio is AudioStreamWAV:
        if repeat:
            audio.loop_end=roundi(audio.get_length()*audio.mix_rate)
            audio.loop_mode=AudioStreamWAV.LOOP_FORWARD
    else: audio.loop=repeat
    if key in SCORE: track_cache[key]=audio
    elif not repeat: cache[key]=audio
    return audio

func fx(key,db=-10,delay=.09,pitch=.0):
    if not host or not host.ui.prefs[7] or time-last.get(key,-100.0)<delay: return
    for p in voices:
        if p.playing: continue
        p.stream=stream(key)
        p.volume_db=db+linear_to_db(host.ui.prefs[7]*.01)
        p.pitch_scale=1.0+rng.randf_range(-pitch,pitch)
        p.play()
        last[key]=time
        if host.story.page>=0 and key in ["shatter","pulse","thunder","sfx_laser","Toggle"]:
            duck_until=maxf(duck_until,time+minf(3.4,p.stream.get_length()))
        return

func enter_comic():
    last_phase=""
    handoff=0.0
    if bridge: bridge.stop()
    for layer_state in layers.values():
        layer_state.p.stop()
        layer_state.p.queue_free()
    layers.clear()
    for voice in voices+creatures:
        voice.stop()
    last.clear()
    beam=-1
    flying=false

func active_sin(w):
    if w.mode=="siege" and not w.returning():
        for m in w.swarm:
            if m.has("sin") and m.health>0: return m
    return null

func score(w):
    if w.mode!="siege": critical=false
    if w.story.page>=0: return STORY[int(w.story.page/w.story.LENGTH)]
    if w.mode=="intro": return TITLE
    if w.mode=="lost": return LOSS
    if w.mode in ["won","clear"]: return WIN
    if w.shop or w.gear.panel: return "solder"
    if w.music.current>=0: return ""
    if w.mode=="siege" and not w.returning():
        if w.practice_index<0 and w.day==7 and w.wave_index==5: return FINAL
        if active_sin(w)!=null: return NIGHT
        if w.hp<w.max_hp*.25: critical=true
        elif w.hp>=w.max_hp*.34: critical=false
        if critical: return "critical"
        return NIGHT if w.is_night() else "swarm"
    return MINES[w.layer_index]

func layer(key,db,dt,fade,volume):
    if not layers.has(key):
        var player=AudioStreamPlayer.new()
        host.add_child(player)
        player.stream=stream(key,true)
        player.volume_db=-80
        var start=0.0
        if key in MINES:
            start=mine_position
            for other in MINES:
                if layers.has(other):
                    start=layers[other].p.get_playback_position()
                    break
            start=fposmod(start,player.stream.get_length())
        elif key.begins_with("sin_"):
            var base_track=FINAL if key=="sin_7" else NIGHT
            if layers.has(base_track):
                start=fposmod(layers[base_track].p.get_playback_position(),player.stream.get_length())
        elif key in BATTLE_BPM:
            start=battle_positions.get(key,0.0)
        player.play(start)
        layers[key]={"p":player,"gain":0.0,"fade":fade}
    var l=layers[key]
    l.fade=minf(fade,1.25)
    l.gain=move_toward(l.gain,1.0,dt/fade)
    var target=db+linear_to_db(volume*.01)
    l.base=move_toward(l.get("base",target),target,dt*26)
    l.p.volume_db=l.base+linear_to_db(maxf(.0001,sin(l.gain*PI*.5)))

# Keep a single musical handoff even if the player crosses several strata on return.
func transition(w,track,dt):
    var phase="explore" if w.mode=="mine" or w.returning() else w.mode
    var volume=w.ui.prefs[6]
    if phase!=last_phase:
        handoff=0.0
        bridge.stop()
        if volume and w.practice_index<0 and ((phase=="siege" and track in BATTLE_BPM and last_phase=="explore") or (phase=="explore" and last_phase=="siege")):
            var attack=phase=="siege"
            handoff=120.0/BATTLE_BPM[track] if attack else 1.44
            for key in layers:
                if key in SCORE: layers[key].fade=handoff
            bridge.stream=stream("into_"+track if attack else "homeward")
            bridge.volume_db=-10+linear_to_db(volume*.01)
            bridge.play()
            if not attack: blend_depth=w.pilot.y/24.0
        last_phase=phase
    if not volume:
        bridge.stop()
        handoff=0.0
    elif bridge.playing:
        bridge.volume_db=(-21 if w.frozen else -10)+linear_to_db(volume*.01)
    handoff=maxf(0.0,handoff-dt)
    var tension=0.0
    if w.returning(): tension=-7.0
    elif w.mode=="mine" and not w.waiting_for_miner():
        tension=-5.0*(1.0-smoothstep(0.0,4.0,w.clock))
    return_db=move_toward(return_db,tension,dt*6.0)

func tick(w,dt):
    if not host: return
    time+=dt
    var prefs=w.ui.prefs
    var desired={}
    var track=score(w)
    if w.story.page>=0:
        duck_db=move_toward(duck_db,-10.0 if time<duck_until else 0.0,dt*(110 if time<duck_until else 9))
        if prefs[6]: desired[track]=[-10+duck_db,.72,prefs[6]]
        mix_layers(desired,dt)
        return
    transition(w,track,dt)
    var menu=w.shop or w.gear.panel or w.vault.book
    var underground=w.mode=="mine" or w.returning()
    var active=not menu and not w.frozen and w.story.page<0
    if prior!=w.mode:
        if w.mode=="lost": fx("Defeat")
        if w.mode=="siege": fx("Alarm",-9)
        if w.mode=="mine" and prior=="intro": fx("StartRun")
        prior=w.mode
    if w.frozen!=paused:
        paused=w.frozen
        fx("Pause" if paused else "Unpause")
    if menu!=terminal:
        terminal=menu
        fx("Terminal01_Open" if menu else "Back")
    var danger=w.mode=="mine" and not w.waiting_for_miner() and w.clock<=prefs[3]
    if danger and not warning: fx("WaveWarning",-6)
    warning=danger
    if handoff>0.0:
        track=""
    if track in MINES and prefs[6]:
        # Smooth the actual depth independently of the drill target and map noise.
        var depth=w.pilot.y/24.0
        if blend_depth<0: blend_depth=depth
        blend_depth=move_toward(blend_depth,depth,dt*2.2)
        var remaining=1.0
        for i in 4:
            var next=0.0 if i==3 else smoothstep([16,27,37][i]-3.5,[16,27,37][i]+3.5,blend_depth)
            var weight=remaining-next
            if weight>0:
                desired[MINES[i]]=[(-18 if paused else -7)+return_db+linear_to_db(sqrt(weight)),1.8,prefs[6]]
            remaining=next
    elif track!="" and prefs[6]:
        var level=-18 if paused else -7
        var enemy=active_sin(w)
        if enemy!=null and track in [NIGHT,FINAL]:
            var at=enemy.age-enemy.thought_start
            var speech=smoothstep(.92,1.6,at)*(1.0-smoothstep(4.85,5.9,at))
            var cut=-3.0*speech-2.0*int(enemy.phase in ["intro","change"])
            level+=cut-1.4
            desired[track]=[level,.85,prefs[6]]
            desired["sin_"+str(enemy.sin)]=[level+[-8,-5,-2][enemy.tier],1.16,prefs[6]]
        else:
            desired[track]=[level,.75 if track in BATTLE_BPM else 1.25,prefs[6]]
    if not prefs[7]:
        for voice in voices+creatures:
            if voice.playing: voice.stop()
    elif active and w.mode in ["mine","siege"]:
        if underground:
            desired["Biome01" if w.docked() else "Underground amb"]=[-23,.7,prefs[7]]
            if w.velocity.length()>18:
                desired["MovementLoop_01"]=[-20,.14,prefs[7]]
                if w.train.size(): desired["DragResourcesLoop"]=[-23,.2,prefs[7]]
    var moving=active and underground and w.velocity.length()>18
    if flying!=moving:
        flying=moving
        if active and underground: fx("jetpackstart" if flying else "jetpackstop",-19,.45)
    var tier=mini(3,w.power-1) if active and not underground and w.mode=="siege" and w.ray!=Vector2.ZERO else -1
    if tier!=beam:
        beam=tier
        if active: fx("laser_init_"+str(beam) if beam>=0 else "laser3Off",-12)
    if beam>=0 and prefs[7]: desired["laser_loop_"+str(beam)]=[-14,.08,prefs[7]]
    mix_layers(desired,dt)

func mix_layers(desired,dt):
    for key in desired:
        var d=desired[key]
        layer(key,d[0],dt,d[1],d[2])
    for key in layers.keys():
        if desired.has(key): continue
        var l=layers[key]
        if key.begins_with("sin_") and not host.ui.prefs[6]: l.gain=0.0
        l.gain=move_toward(l.gain,0.0,dt/l.fade)
        if l.gain<=0:
            if key in MINES: mine_position=l.p.get_playback_position()
            if key in BATTLE_BPM:
                var bar=240.0/BATTLE_BPM[key]
                var next_bar=ceilf(l.p.get_playback_position()/bar)
                battle_positions[key]=fposmod(next_bar*bar,l.p.stream.get_length())
            l.p.stop()
            l.p.queue_free()
            layers.erase(key)
        else: l.p.volume_db=l.base+linear_to_db(sin(l.gain*PI*.5))


# Wind-up, attack, damage and death. Variations share a per-event cooldown.
const BASE_SOUNDS={
    "devourer":["Diver_Flap","sting_01","FlyerHit","FlyerDie_v2"],
    "crimera":["Diver_Flap_1","sting_02","DiverHit","DiverDie"],
    "froggit":["Worm_Emerge","Tick_Jump_01","Beast_hit_02","Worm_Die"],
    "whimsun":["Diver_Flap","FastShot_03","FlyerHit","Tickdeath_02"],
    "duke":["bloaterIncrease","SplitSound","hit_harder_01","tormentorDie"],
    "buzz":["","sting_01","FlyerHit","Tickdeath_01"],
    "macfly":["DiverAnnounce","DiverDive","DiverHit","FlyerDie"],
    "lizard":["liz_warn","liz_bite","liz_hit","liz_end"],
    "seeker":["SHIFTERCHARGE","SHIFTERSHOT_01","hit_harder_02","shifter_Die"],
    "harpy":["Diver_Flap_1","STING_SHOOT_02","DiverHit","DiverDie"],
    "fishron":["Beast_roar_03","DiverDive","Beast_hit_02","Deathmonster"],
    "pigron":["phaser_vanish","phaser_03","DiverHit","phaserdie"],
    "eye_lord":["transformSound","phaser_01","hit_harder_01","tormentorDie"],
    "yeti":["Beast_roar_01","Beast_jump_01","Beast_hit_01","Beast_Death_01"],
    "face":["ROCKMAN01","breederLand","hit_harder_02","rockman_death"],
    "vulture":["Diver_Flap","DiverDive","DiverHit","DiverDie"],
    "pooter":["","Worm_Spit","FlyerHit","FlyerDie_v2"],
    "spider":["","Tick_Jump_03","Tickdeath_04","Tickdeath_02"],
    "host":["Harden","FastShot_01","inshield","Worm_Burrow"],
    "dance":["Drum_01","Drum_03","FlyerHit","Tickdeath_04"],
    "petal":["","MassShootSound_short","FlyerHit","FlyerDie"],
    "gaze":["phaser_03","STING_SHOOT_01","hit_harder_02","phaserdie"]
}
var MONSTERS=BASE_SOUNDS.duplicate()
func _init():
    var equivalents={"frog":"froggit","swoop":"vulture","guard":"host","rush":"face","feathers":"harpy","swarm":"buzz","zap":"gaze","volley":"harpy","zig":"macfly","skitter":"spider","spin":"seeker","bloom":"petal","brain":"seeker","spit":"pooter","mortar":"yeti","pounce":"froggit","sprout":"host","burst":"petal","drill":"spider","lid":"host","pair":"whimsun","weave":"fishron","weep":"whimsun","rhythm":"dance","dash":"macfly"}
    var extras=preload("res://visitors.gd").TYPES
    for kind in extras: MONSTERS[kind]=BASE_SOUNDS[equivalents[extras[kind][3]]]
var creatures=[]
var gates={}
func creature(m,event):
    if not host or not host.ui.prefs[7] or not MONSTERS.has(m.kind): return
    var key=MONSTERS[m.kind][event]
    if event==1 and m.has("move"): key=m.move[7]
    if m.kind=="crimson_brain":
        key=(["SHIFTERCHARGE","DiverDive","hit_harder_01","tormentorDie"] if m.enraged else ["bloaterIncrease","SplitSound","inshield","tormentorDie"])[event]
    if m.kind=="lizard" and event==1 and m.spit: key="Worm_Spit"
    if m.kind=="fishron" and event==1 and m.cycle%2: key="MassShootSound_short"
    if key=="": return
    var gate=event+4*int(m.rank==2)
    if time<gates.get(gate,0.0) or time-last.get(key,-10.0)<.23: return
    for p in creatures:
        if p.playing: continue
        p.stream=stream(key)
        p.position=Vector2(clampf(m.pos.x,30,610),180)
        p.pitch_scale=[1.17,1.0,.87][m.rank]*rng.randf_range(.94,1.06)
        p.volume_db=[-17,-14,-21,-15][event]+[-3,0,2][m.rank]+linear_to_db(host.ui.prefs[7]*.01)
        p.play()
        gates[gate]=time+[.36,.16,.28,.18][event]
        last[key]=time
        if host.story.page>=0 and key in ["shatter","pulse","thunder","sfx_laser","Toggle"]:
            duck_until=maxf(duck_until,time+minf(3.4,p.stream.get_length()))
        break

