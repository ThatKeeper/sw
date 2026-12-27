class_name Carbine
extends Revolver
# «Carbine» en js/weapons.js



func _get_W():
	return MWeapons.loose([0.07, 0.31] if mods.get("palanca") != null else MConfig.WEAPON.carabina.window, 0.4)

func _get_inLever():
	return lever > 0 and MConfig.CFG.gun.sure or lever > 0 and leverT >= W[0] and JS.le(leverT, W[1])

func _get_inRhythm():
	return since >= seatMin and since <= seatEnd

func _init(emit2 = null, cap2 = null):
	if cap2 == null:
		cap2 = MConfig.WEAPON.carabina.cap
	super(emit2, cap2)
	self.kind = "carabina"
	self.lever = 0
	self.leverT = 0

func reset():
	super.reset()
	self.lever = 0
	self.leverT = 0

func latchPress():
	self.eject()

func latchRelease():
	pass

func slam():
	return false

func eject():
	if lever <= 0:
		return
	if leverT < W[0] and not MConfig.CFG.gun.sure:
		self.lever += 0.16
		self.chain = 0
		return self.emit.call("jam")
	var good = inLever
	self.lever = 0
	self.cool = 0
	self.beat = (beat if beat else 0) + 1 if good else 0
	if good and beat % 3 == 0 and JS.at(ch, 0) == MRevolver.LIVE:
		JS.put(ch, 0, MRevolver.FINE)
	self.emit.call("lever", { good = good, beat = beat })

func insert():
	if fumbleT > 0:
		return
	if JS.at(ch, cap - 1) != MRevolver.EMPTY:
		return self.emit.call("full")
	if since < seatMin and not MConfig.CFG.gun.sure:
		self.fumbleT = MConfig.CFG.gun.fumble
		self.chain = 0
		self.since = 9
		return self.emit.call("fumble")
	var fine = inRhythm or not not blessed or not not MConfig.CFG.gun.sure
	self.chain = chain + 1 if fine else 0
	ch.pop_back()
	ch.push_front(MRevolver.FINE if fine else MRevolver.LIVE)
	self.since = 0
	self.emit.call("insert", { fine = fine, chain = chain })

func trigger(fanning = null):
	if fanning:
		return
	if lever > 0 or cool > 0:
		return self.hold("trigger")
	var c = JS.at(ch, 0)
	if c == MRevolver.EMPTY:
		self.cool = 0.16
		return self.emit.call("dry")
	ch.pop_front()
	ch.append(MRevolver.EMPTY)
	self.lever = MConfig.WEAPON.carabina.lever
	self.leverT = 0
	self.emit.call("shot", { fine = c == MRevolver.FINE })

func take():
	if JS.at(ch, 0) == MRevolver.EMPTY:
		return false
	ch.pop_front()
	ch.append(MRevolver.EMPTY)
	self.lever = 0
	return true

func nextLive():
	return -1 if JS.at(ch, 0) == MRevolver.EMPTY else 0

func update(dt = null):
	if lever > 0:
		self.leverT += dt
		self.lever -= dt
		if lever <= 0:
			self.lever = 0
			self.beat = 0
			self.emit.call("lever", { good = false, beat = 0 })
	super.update(dt)

