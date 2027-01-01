extends Control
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
	mouse_filter=MOUSE_FILTER_IGNORE
	Events.fx.connect(cue)

func cue(kind,_pos,value):
	match kind:
		"mode": mode=int(value)
		"slash": slash=.65
		"flash": shot=.12

func _process(dt):
	slash=maxf(0.,slash-dt)
	shot=maxf(0.,shot-dt)
	queue_redraw()

func tag(p,w,h):
	draw_colored_polygon(PackedVector2Array([p,p+Vector2(w,0),p+Vector2(w,h-9),p+Vector2(w-9,h),p+Vector2(0,h)]),ink)

func text_at(x,y,msg,s,color):
	draw_string(font,Vector2(x,y),msg,HORIZONTAL_ALIGNMENT_LEFT,-1,s,color)

func _draw():
	if not visible_hud:return
	var size_px=get_viewport_rect().size
	tag(Vector2(22,22),210,65)
	draw_rect(Rect2(22,22,4,65),gold)
	text_at(39,47,"SUNSPORE CAY",18,Color.WHITE)
	text_at(39,70,"01    /    TRAINING RANGE",12,gold)
	var y=size_px.y-82
	for i in 2:
		var x=22+185*i
		var color=gold if i==0 else mint
		tag(Vector2(x,y),175,57)
		text_at(x+13,y+22,["Q    CLEAVE","E    PULSE"][i],14,color)
		text_at(x+13,y+42,["LMB","RMB"][i]+"    /    "+("AUTO" if mode&(1<<i) else "MANUAL"),12,Color.WHITE)
		draw_rect(Rect2(x,y+54,165*(1.-[slash/.65,shot/.12][i]),3),color)
	var c=get_viewport().get_mouse_position()
	draw_arc(c,11,0,TAU,30,ink,4,true)
	draw_arc(c,11,0,TAU,30,mint,2,true)
	draw_circle(c,2.5,Color.WHITE)

