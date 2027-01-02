extends "res://core/Form.gd"
var legs=[]
var pupils=[]
var clock=0.
var stride=0.
var swing=0.
var recoil=0.
var torso
var sword
var cannon
var scarf
var head
var actor
var rider

func build(player,frog):
	actor=player
	rider=frog
	torso=pivot(self,0,1.22,0)
	armor(torso,INK,0,-.25,0,1.25,.76,.9,0,true)
	armor(torso,ORANGE,0,.14,0,1.56,.98,1.15,0,true)
	armor(torso,GOLD,0,.38,-.18,1.56,.45,.96)
	armor(torso,INK,0,.22,-.53,1.26,.57,.39,0,true).rotation.x=-.2
	armor(torso,ICE,0,.25,-.727,.86,.105,.06,2.)
	for i in [-1,1]:
		for j in 3:
			armor(torso,INK,i*(.45+j*.088),-.139,-.567,.048,.196,.07).rotation.z=.23*i
		tube(torso,STEEL,i*.58,.58,-.29,.14,.065,.14)
		armor(torso,ORANGE,i*.67,.76,.12,.095,.54,.16,0,true).rotation.z=-.19*i
		ball(torso,ICE,i*.722,1.03,.12,.117,.112,.135,1.6)
	armor(torso,MILK,0,-.18,-.55,.65,.23,.19)
	armor(torso,INK,0,.22,.62,1.04,.95,.44)
	for i in [-1,1]:
		var leg=pivot(self,.44*i,.82,0)
		legs.append(leg)
		armor(leg,INK,0,-.35,0,.52,.78,.56,0,true)
		armor(leg,ORANGE,0,-.55,-.09,.73,.45,.96,0,true)
		armor(leg,STEEL,0,-.69,-.1,.77,.22,1.)
		armor(leg,MILK,0,-.34,-.33,.5,.3,.38)
		armor(torso,STEEL,i*.31,.36,.81,.44,.86,.3)
		for k in 3:
			armor(torso,ICE,i*.31,.21+k*.16,.97,.29,.056,.05,1.2)
		var arm=pivot(torso,i*.99,.1,0)
		arm.rotation.z=i*.17
		ball(arm,INK,0,0,0,.82,.82,.82)
		armor(arm,ORANGE,0,.19,0,.81,.73,1.08,0,true)
		armor(arm,MILK,0,.24,0,.24,.75,1.1)
		for k in [-1,1]:
			ball(arm,INK,k*.256,.2,-.536,.091,.091,.055)
		tube(arm,INK,i*.41,.14,0,.47,.08,.47).rotation.z=PI*.5
		tube(arm,ICE,i*.46,.14,0,.26,.08,.26,1.,1.).rotation.z=PI*.5
		armor(arm,INK,0,-.38,-.15,.54,.75,.6)
		armor(arm,GOLD,0,-.45,-.33,.68,.55,.73,0,true)
		armor(arm,STEEL,0,-.49,-.68,.55,.46,.45)
		for j in 3:
			armor(arm,INK,.16*(j-1),-.52,-.92,.14,.33,.13)
		if i==1:
			sword=pivot(arm,0,-.42,-.85)
			armor(sword,INK,0,0,0,.17,.18,.86)
			armor(sword,GOLD,0,0,-.48,.24,.7,.18,0,true)
			armor(sword,STEEL,0,0,-1.24,.19,.4,1.5,0,true)
			armor(sword,ICE,0,-.14,-1.38,.14,.21,1.84,1.4)
			armor(sword,MILK,0,.06,-1.3,.21,.06,1.32,.6)
			tube(sword,ICE,0,-.11,-2.18,.15,.55,.32,0.,1.7).rotation.x=-PI/2
	tube(torso,INK,-.23,.74,.08,1.03,.29,.95)
	tube(torso,ICE,-.23,.79,.08,1.05,.05,.98,1.,1.)
	head=pivot(frog,0,.46,0)
	ball(frog,"51bb50",0,.04,0,.9,.85,.77,0,true)
	ball(frog,"fff795",0,.03,-.23,.67,.66,.48)
	scarf=pivot(frog,0,.24,.29)
	armor(scarf,"ff3159",-.24,0,.43,.41,.1,1.2,0,true).rotation.y=-.5
	ball(frog,"ff2853",0,.23,0,1.09,.34,.94,0,true)
	ball(head,LIME,0,.24,0,1.41,.9,1.03,0,true)
	ball(head,"fffbb0",0,.11,-.2,1.19,.49,.78)
	ball(head,INK,0,.14,-.596,.32,.057,.05)
	for i in [-1,1]:
		ball(head,LIME,.43*i,.54,0,.64,.69,.66,0,true)
		var eye=pivot(head,.43*i,.57,-.21)
		pupils.append(eye)
		ball(eye,MILK,0,0,0,.51,.56,.39)
		ball(eye,INK,-.033*i,.02,-.12,.34,.43,.27)
		ball(eye,"ffffff",-.065,.11,-.245,.112,.114,.062,1.)
		ball(head,"ff8661",.47*i,.22,-.407,.19,.102,.07)
		ball(head,"36923a",.11*i,.32,-.5,.055,.077,.05)
		ball(frog,LIME,.44*i,.02,-.18,.31,.39,.5)
	cannon=pivot(frog,.42,.06,-.57)
	armor(cannon,INK,0,0,-.19,.48,.46,.88,0,true)
	armor(cannon,MILK,0,.08,-.12,.52,.37,.71)
	for k in 3:
		tube(cannon,ICE if k==1 else STEEL,0,0,-.65-k*.12,.44,.13,.44,1.,1.3 if k==1 else 0.).rotation.x=PI/2
	ball(cannon,ICE,0,0,-.96,.27,.27,.08,2.)
	# Only the pilots write the visibility mask. Keep the training targets separate.
	var locator=ShaderMaterial.new()
	locator.shader=preload("res://shaders/Locator.gdshader")
	for material in paints.values():
		material.shader=preload("res://shaders/Pilot.gdshader")
		if material.next_pass:material.next_pass.next_pass=locator
		else:material.next_pass=locator
	paints.clear()
	Events.fx.connect(cue)

func cue(kind,pos,_v):
	if kind=="slash": swing=.34
	if kind=="flash": recoil=.1
	if kind=="damage" and not Events.swarm:
		for unit in get_tree().get_nodes_in_group("targets"):
			if unit.global_position.distance_to(pos)<.1:
				unit.set_meta("bounce",.24)

func creature(unit,variant):
	var anchor=pivot(unit,0,.85,0)
	var body=pivot(anchor,0,-.08,0)
	body.scale=Vector3.ONE*.81
	unit.set_meta("body",anchor)
	unit.set_meta("bounce",0.)
	var hue=["ef316d","8756ef","ff6538"][variant]
	ball(body,INK,0,0,0,1.37,1.41,1.28,0,true)
	ball(body,hue,0,.19,.05,1.58,1.47,1.48,0,true)
	for i in [-1,1]:
		tube(body,INK,.59*i,.79,.04,.49,.85,.49,0.,0.,7).rotation.z=-i*.51
		tube(body,MILK,.73*i,1.04,.04,.21,.38,.21,0.,0.,7).rotation.z=-i*.51
		for z in [-.35,.32]:
			ball(body,INK,i*.6,-.5,z,.34,.78,.36).rotation.z=i*.51
			ball(body,hue,i*.79,-.73,z,.44,.31,.48)
		ball(body,hue,i*.88,-.06,-.32,.53,.56,.58,0,true)
		tube(body,MILK,i*.96,.22,-.44,.3,.43,.3,0.).rotation.z=-i*.4
		tube(body,MILK,i*.24,-.29,-.63,.19,.32,.16,0.).rotation.x=PI
	ball(body,INK,0,.24,-.47,1.29,1.02,.81)
	ball(body,"ffbd2e",0,.29,-.66,.86,.81,.57,.55)
	ball(body,"ffffae",0,.34,-.77,.61,.69,.48,.7)
	ball(body,INK,0,.37,-.93,.24,.52,.24)
	ball(body,"ffffff",-.06,.49,-1.02,.14,.14,.1,1.)
	for i in [-1,0,1]:
		ball(body,"ffb5ab",i*.26,.89-abs(i)*.04,.05,.16,.09,.19)

func _process(dt):
	if not actor:return
	clock+=dt
	var moving=actor.velocity.length()>.1
	if moving:stride+=dt*14
	for i in 2:
		legs[i].rotation.x=lerpf(legs[i].rotation.x,sin(stride+i*PI)*.7 if moving else 0.,minf(1.,dt*18))
	var bob=sin(clock*3)*.042+(abs(sin(stride))*.14 if moving else 0.)
	torso.position.y=1.22+bob
	rider.position.y=2.19+bob
	head.rotation.x=.19+sin(clock*2)*.044
	for pupil in pupils:pupil.scale.y=clampf(abs(fmod(clock,3.7)-1.2)*13,.04,1.)
	scarf.rotation.x=sin(clock*6)*.21
	swing=maxf(0.,swing-dt)
	recoil=maxf(0.,recoil-dt)
	cannon.position.z=-.57+recoil*1.7
	sword.rotation=Vector3(.32,-.78,.16)
	torso.rotation.y=0.
	if swing>0:
		var f=1.-swing/.34
		torso.rotation.y=sin(f*PI)*1.35
		sword.rotation=Vector3(.05,-1.+sin(f*PI)*1.55,1.35)
	if Events.swarm:return
	for unit in get_tree().get_nodes_in_group("targets"):
		var body=unit.get_meta("body")
		var hit=maxf(0.,unit.get_meta("bounce")-dt)
		unit.set_meta("bounce",hit)
		var phase=clock*3.6+unit.get_index()*2.
		body.position.y=.8+.09*sin(phase)+hit*1.6
		body.scale.y=1.+.05*sin(phase)-hit
		var delta=actor.position-unit.position
		body.rotation=Vector3(.28-hit*2,atan2(-delta.x,-delta.z),sin(phase*.6)*.09)
