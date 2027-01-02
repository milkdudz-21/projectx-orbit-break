extends Control
var racks=[]
var swarm
var message:=""
var mode=0
var aim=Vector2.ZERO
var slash=0.
var shot=0.
var visible_hud=true
var ink=Color("10142cec")
var gold=Color("ffbb49")
var mint=Color("67ffdf")
var font=ThemeDB.fallback_font

func _ready():
	process_mode=Node.PROCESS_MODE_ALWAYS
	mouse_filter=MOUSE_FILTER_IGNORE
	Events.fx.connect(cue)

func cue(kind,_pos,value):
	match kind:
		"mode": mode=int(value)
		"slash": slash=.65
		"flash": shot=.12

func _input(event):
	if not event is InputEventKey or not event.pressed or event.echo:return
	var tree=get_tree()
	if tree.paused and event.keycode in [KEY_T,KEY_R]:
		Events.start_survival=event.keycode==KEY_R
		tree.paused=false
		Engine.time_scale=1.
		get_viewport().set_input_as_handled()
		tree.reload_current_scene.call_deferred()
	elif swarm.active and event.keycode in [KEY_P,KEY_ESCAPE]:
		tree.paused=not tree.paused
		message="Paused" if tree.paused else ""
		get_viewport().set_input_as_handled()
		queue_redraw()

func _process(dt):
	if get_tree().paused:return
	slash=maxf(0.,slash-dt)
	shot=maxf(0.,shot-dt)
	queue_redraw()

func tag(p,w,h):
	draw_colored_polygon(PackedVector2Array([p,p+Vector2(w,0),p+Vector2(w,h-9),p+Vector2(w-9,h),p+Vector2(0,h)]),ink)

func text_at(x,y,msg,s,color):
	draw_string(font,Vector2(x,y),msg,HORIZONTAL_ALIGNMENT_LEFT,-1,s,color)

func _draw():
	if not visible_hud and message=="":return
	var factor=minf(1.,get_viewport_rect().size.x/880.)
	draw_set_transform(Vector2.ZERO,0.,Vector2.ONE*factor)
	var size_px=get_viewport_rect().size/factor
	tag(Vector2(22,22),210,65)
	draw_rect(Rect2(22,22,4,65),gold)
	text_at(39,47,"SUNSPORE CAY",18,Color.WHITE)
	if swarm.active or message!="":
		draw_run(size_px)
	else:
		text_at(39,70,"01    /    TRAINING RANGE",12,gold)
		tag(Vector2(size_px.x-273,22),250,47)
		text_at(size_px.x-255,51,"ENTER    /    Start survival",16,mint)
	var y=size_px.y-82
	for i in 2:
		var x=22+185*i
		var color=gold if i==0 else mint
		tag(Vector2(x,y),175,57)
		text_at(x+13,y+22,["Q    CLEAVE","E    PULSE"][i],14,color)
		text_at(x+13,y+42,["LMB","RMB"][i]+"    /    "+("AUTO" if mode&(1<<i) else "MANUAL"),12,Color.WHITE)
		draw_rect(Rect2(x,y+54,165*(1.-[slash/.65,shot/.12][i]),3),color)
	draw_abilities(y)
	if message!="":
		draw_rect(Rect2(Vector2.ZERO,size_px),Color("10142c9e"))
		var p=size_px*.5-Vector2(210,93)
		tag(p,420,186)
		text_at(p.x+28,p.y+37,"SUNSPORE CAY    /    "+time_label(),14,mint)
		text_at(p.x+28,p.y+85,message,34,Color.WHITE)
		text_at(p.x+28,p.y+118,"%d defeats    ·    %d hull remaining"%[swarm.kills,swarm.hp],16,gold)
		var resume="P   Resume     " if swarm.active else ""
		text_at(p.x+28,p.y+157,resume+"R   Retry     T   Training",15,Color.WHITE)
		return
	var c=get_viewport().get_mouse_position()/factor
	draw_arc(c,11,0,TAU,30,ink,4,true)
	draw_arc(c,11,0,TAU,30,mint,2,true)
	draw_circle(c,2.5,Color.WHITE)

func draw_abilities(y):
	var x=392
	var width=240
	var next_title="No ability equipped"
	var next_time=INF
	tag(Vector2(x,y),width,57)
	for j in racks.size():
		var rack=racks[j]
		var start=x+12+110*j
		text_at(start,y+18,rack.pilot.to_upper(),11,gold if j==0 else mint)
		for i in 4:
			var left=start+24*i
			var def=rack.slots[i]
			draw_rect(Rect2(left,y+24,20,5),Color("494965"))
			if not def:continue
			var timer=rack.timers[i]
			draw_rect(Rect2(left,y+24,20,5),Color(def.color,.28))
			draw_rect(Rect2(left,y+24,20*clampf(1.-timer/def.cooldown,0.,1.),5),def.color)
			if timer<next_time:
				next_time=timer
				next_title=def.title
	text_at(x+12,y+46,next_title.left(22),13,Color.WHITE)
	if next_time<INF:text_at(x+width-52,y+46,"%.1fs"%next_time,13,mint)

func time_label():
	var s=int(swarm.director.elapsed)
	return "%02d:%02d"%[int(s/60.),s%60]

func draw_run(bounds):
	var center=bounds.x*.5
	var m=swarm.director.minute
	text_at(39,70,"%s    /    %d defeated"%[time_label(),swarm.kills],14,gold)
	var right=bounds.x-232
	tag(Vector2(right,22),210,65)
	text_at(right+16,47,"HULL     %d / 120"%swarm.hp,16,Color.WHITE)
	draw_rect(Rect2(right+16,60,176,8),Color("47445d"))
	draw_rect(Rect2(right+16,60,176.*swarm.hp/120.,8),mint if swarm.hp>35 else Color("ff486a"))
	if swarm.immune>.79:draw_rect(Rect2(Vector2.ZERO,bounds),Color("ff24531f"))
	var boss=swarm.lead
	if boss:
		tag(Vector2(center-154,22),308,65)
		text_at(center-136,47,boss.title,17,gold)
		draw_rect(Rect2(center-136,60,272,8),Color("47445d"))
		draw_rect(Rect2(center-136,60,272.*boss.hp/boss.maximum,8),Color("ff4473"))
		if boss.charge>0:
			tag(Vector2(center-109,95),218,40)
			text_at(center-92,121,"Leave the red circle!",16,Color("ff967a"))
	elif swarm.notice_time>0 and bounds.x>806:
		tag(Vector2(center-144,22),288,46)
		text_at(center-127,51,swarm.notice,15,mint)
	tag(Vector2(right,bounds.y-82),210,57)
	text_at(right+16,bounds.y-60,"FINAL BOSS" if m==20 else "WAVE   %02d / 20"%(m+1),14,gold)
	text_at(right+16,bounds.y-39,"%d active    /    P  Pause"%swarm.foes.count,13,Color.WHITE)
