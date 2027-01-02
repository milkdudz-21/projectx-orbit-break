extends Node
## Fixed-size pool. Active slots occupy the prefix of slots.
## Return by reference in O(1). Iterate backwards when removing.
var slots:Array[Node]=[]
var count:=0
var peak:=0
var missed:=0
var issued:=0

func warm(capacity:int,factory:Callable):
	assert(slots.is_empty() and capacity>0)
	slots.resize(capacity)
	for i in capacity:
		var item=factory.call()
		item.pool=self
		item.slot=i
		slots[i]=item
		add_child(item)
		item.sleep_in_pool()

func take():
	if count>=slots.size():
		missed+=1
		return null
	var item=slots[count]
	count+=1
	issued+=1
	peak=maxi(peak,count)
	return item

func give(item):
	var i:int=item.slot
	if item.pool!=self or i<0 or i>=count or slots[i]!=item:
		return false
	count-=1
	var last=slots[count]
	slots[i]=last
	last.slot=i
	slots[count]=item
	item.slot=count
	item.sleep_in_pool()
	return true

func clear_active():
	while count>0:
		give(slots[count-1])

