extends RefCounted
## Subdivide by minute. Each regular slot is scheduled at the start
## of its interval, so an update crossing a boundary never loses credit.
signal regular(minute:int,tier:int)
signal boss(minute:int)
signal minute_changed(minute:int)
const LIMIT=1200.
var elapsed:=0.
var minute:=0
var scheduled:=0
var next_index:=0
var rng=RandomNumberGenerator.new()

static func rate(m:int)->int:
	return 60+24*m if m<20 else 0

static func health(base:int,m:int)->int:
	return ceili(base*pow(1.12,m))

static func tier_for(m:int,roll:int)->int:
	if roll<100-4*m:return 0
	if roll<100-m:return 1
	return 2

func advance(dt:float):
	if dt<=0 or minute>=20:return
	var end=minf(LIMIT,elapsed+dt)
	while minute<20:
		var boundary=(minute+1)*60.
		var until=minf(boundary,end)
		var per_minute=rate(minute)
		while next_index<per_minute and minute*60.+next_index*60./per_minute < until-0.0000001:
			scheduled+=1
			next_index+=1
			regular.emit(minute,tier_for(minute,rng.randi_range(0,99)))
		elapsed=until
		if end+0.0000001<boundary:break
		elapsed=boundary
		minute+=1
		next_index=0
		minute_changed.emit(minute)
		if minute%5==0:boss.emit(minute)
		if end<=boundary:break

