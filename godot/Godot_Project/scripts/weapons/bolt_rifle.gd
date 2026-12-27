class_name BoltRifle
extends Revolver
# «BoltRifle» en js/weapons.js



func _get_W():
	return MWeapons.loose([0.07, 0.36] if mods.get("cerrojo") != null else MConfig.WEAPON.fusil.window, 0.46)

func _get_inBolt():
	return state == "open" and MConfig.CFG.gun.sure or state == "open" and t >= W[0] and JS.le(t, W[1])

func _get_inRhythm():
	return state == "open" and since >= seatMin and since <= seatEnd

func _init(emit2 = null):
	super(emit2, MConfig.WEAPON.fusil.cap)
	self.kind = "fusil"
	self.reset()

func reset():
	super.reset()
	self.mag = JS.llena(JS.nueva(MConfig.WEAPON.fusil.cap - 1), MRevolver.LIVE)
	self.chamber = MRevolver.LIVE
	self.clipT = 0
	self.sync()

func sync():
	var m = mag if mag != null else []
	self.ch = [chamber if chamber != null else MRevolver.LIVE] + m + JS.llena(JS.nueva(max(0, cap - 1 - m.size())), MRevolver.EMPTY)

func latchPress():
	if state != "closed":
		return
	self.state = "open"
	self.t = 0
	self.since = 9
	self.busy = false
	self.emit.call("bolt")
	if chamber == MRevolver.SPENT:
		self.chamber = MRevolver.EMPTY
		self.emit.call("eject", 1)
	self.sync()

func latchRelease():
	if state != "open":
		return
	var good = inBolt and not busy
	self.state = "closed"
	self.clipT = 0
	self.buf = null
	if chamber == MRevolver.EMPTY and mag.size():
		self.chamber = mag.pop_front()
	if good and chamber == MRevolver.LIVE:
		self.chamber = MRevolver.FINE
	self.t = 0
	self.sync()
	self.emit.call("closed")
	if good:
		self.emit.call("lever", { good = good, beat = 1 })

func slam():
	if state != "open":
		return false
	self.latchRelease()
	self.emit.call("slam")
	return true

func eject():
	if state != "open":
		return self.emit.call("needBolt")
	if mag.size() >= cap - 1 and chamber != MRevolver.EMPTY:
		return self.emit.call("full")
	if not clipT:
		self.clipT = MConfig.WEAPON.fusil.clip
		self.busy = true
		self.emit.call("latch")

func insert():
	if state != "open":
		return self.emit.call("needBolt")
	if fumbleT > 0 or clipT:
		return
	if mag.size() >= cap - 1 and chamber != MRevolver.EMPTY:
		return self.emit.call("full")
	self.busy = true
	if since < seatMin and not MConfig.CFG.gun.sure:
		self.fumbleT = MConfig.CFG.gun.fumble
		self.chain = 0
		self.since = 9
		return self.emit.call("fumble")
	var fine = inRhythm or not not blessed or not not MConfig.CFG.gun.sure
	var c = MRevolver.FINE if fine else MRevolver.LIVE
	self.chain = chain + 1 if fine else 0
	if chamber == MRevolver.EMPTY:
		self.chamber = c
	else:
		mag.push_front(c)
	self.since = 0
	self.sync()
	self.emit.call("insert", { fine = fine, chain = chain })

func trigger(fanning = null):
	if fanning or state == "open":
		return
	if cool > 0:
		return self.hold("trigger")
	if chamber == MRevolver.LIVE or chamber == MRevolver.FINE:
		var fine = chamber == MRevolver.FINE
		self.chamber = MRevolver.SPENT
		self.cool = MConfig.WEAPON.fusil.fireDelay
		self.sync()
		return self.emit.call("shot", { fine = fine })
	self.cool = 0.16
	self.emit.call("needBolt" if mag.size() else "dry")

func take():
	if chamber == MRevolver.LIVE or chamber == MRevolver.FINE:
		self.chamber = mag.pop_front() if mag.size() else MRevolver.SPENT
	elif mag.size():
		mag.pop_front()
	else:
		return false
	self.sync()
	return true

func refill(_x = null):
	self.chamber = MRevolver.FINE if chamber == MRevolver.FINE else MRevolver.LIVE
	self.mag = JS.llena(JS.nueva(cap - 1), MRevolver.LIVE)
	self.sync()

func nextLive():
	return 0 if chamber == MRevolver.LIVE or chamber == MRevolver.FINE else -1

func update(dt = null):
	self.t += dt
	self.since += dt
	for k in ["cool", "ejectT", "fumbleT"]:
		self.set(k, max(0, self.get(k) - dt))
	var _si = clipT > 0
	if _si:
		self.clipT -= dt
		_si = clipT <= 0
	if _si:
		self.clipT = 0
		self.mag = JS.llena(JS.nueva(cap - 1), MRevolver.LIVE)
		if chamber == MRevolver.EMPTY:
			self.chamber = MRevolver.LIVE
		self.sync()
		self.emit.call("clip")
	if buf != null:
		var b = buf
		b.ttl = b.get("ttl") - dt
		self.buf = null
		if b.get("ttl", NAN) > 0:
			self.replayTtl = b.get("ttl")
			JS.metodo(self, b.get("action"), [])
			self.replayTtl = null

