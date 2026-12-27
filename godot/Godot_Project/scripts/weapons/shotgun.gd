class_name Shotgun
extends Revolver
# «Shotgun» en js/weapons.js



func _get_swing():
	return 0.05 if mods.get("expulsor") != null else MConfig.WEAPON.recortada.swing

func _init(emit2 = null):
	super(emit2, MConfig.WEAPON.recortada.cap)
	self.kind = "recortada"

func latchPress():
	if state == "closed":
		self.state = "opening"
		self.t = 0
		self.emit.call("latch")
	elif state == "open" or state == "opening":
		self.close()

func latchRelease():
	pass

func eject():
	if state != "closed":
		return
	if loaded < 2 or cool > 0:
		return self.trigger()
	var fine = ch.has(MRevolver.FINE)
	self.ch = [MRevolver.SPENT, MRevolver.SPENT]
	self.cool = 0.34
	self.emit.call("shot", { fine = fine, both = true })

func trigger(fanning = null):
	if fanning:
		return
	if state == "open" or state == "opening":
		return self.close()
	if state == "closing" or cool > 0:
		return self.hold("trigger")
	var k = self.nextLive()
	if k < 0:
		self.cool = 0.16
		return self.emit.call("dry")
	var fine = JS.at(ch, k) == MRevolver.FINE
	JS.put(ch, k, MRevolver.SPENT)
	self.cool = MConfig.WEAPON.recortada.fireDelay
	self.emit.call("shot", { fine = fine })

func update(dt = null):
	self.t += dt
	self.since += dt
	for k in ["cool", "ejectT", "fumbleT"]:
		self.set(k, max(0, self.get(k) - dt))
	if state == "opening" and t >= swing:
		self.state = "open"
		self.t = 0
		self.since = 9
		var n = self.count(MRevolver.SPENT)
		self.ch = ch.map(func(c = null): return MRevolver.EMPTY if c == MRevolver.SPENT else c)
		self.emit.call("open")
		if n:
			self.ejectT = 0.05
			self.emit.call("eject", n * 2)
	elif state == "closing" and t >= swing:
		self.lock()
		self.emit.call("closed")
	if buf != null:
		var b = buf
		b.ttl = b.get("ttl") - dt
		self.buf = null
		if b.get("ttl", NAN) > 0:
			self.replayTtl = b.get("ttl")
			JS.metodo(self, b.get("action"), [])
			self.replayTtl = null

