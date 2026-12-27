class_name Revolver
extends RefCounted
# «Revolver» en js/revolver.js

var W:
	get:
		return _get_W()
var inLever:
	get:
		return _get_inLever()
var swing:
	get:
		return _get_swing()
var inBolt:
	get:
		return _get_inBolt()
var emit
var cap = 0
var kind
var mods
var skill = 0
var ch
var idx = 0
var state
var t = 0
var wantOpen = false
var cool = 0
var ejectT = 0
var since = 0
var fumbleT = 0
var chain = 0
var fan = false
var buf
var replayTtl
var blessed = false
var lever = 0
var leverT = 0
var beat = 0
var mag
var chamber
var clipT = 0
var busy = false
var loaded:
	get:
		return _get_loaded()
var seatMin:
	get:
		return _get_seatMin()
var seatEnd:
	get:
		return _get_seatEnd()
var inRhythm:
	get:
		return _get_inRhythm()


func _get_W():
	return null

func _get_inLever():
	return null

func _get_swing():
	return null

func _get_inBolt():
	return null

func _get_loaded():
	return self.count(MRevolver.LIVE) + self.count(MRevolver.FINE)

func _get_seatMin():
	return JS.at(MConfig.CFG.gun.seatMin, skill)

func _get_seatEnd():
	return seatMin + JS.at(MConfig.CFG.gun.seatWindow, skill) + (MConfig.CFG.gun.slack if MConfig.CFG.gun.slack else 0)

func _get_inRhythm():
	return state == "open" and since >= seatMin and since <= seatEnd

func _init(emit2 = null, cap2 = 6):
	if emit2 == null:
		emit2 = func(_x = null, _x2 = null): pass
	if cap2 == null:
		cap2 = 6
	self.emit = emit2
	self.cap = cap2
	self.kind = "revolver"
	self.mods = {}
	self.skill = 0
	self.reset()

func reset():
	self.ch = JS.llena(JS.nueva(cap), MRevolver.LIVE)
	# cámara bajo el martillo / frente a la ventana de carga
	self.idx = 0
	self.state = "closed"
	self.t = 0
	self.wantOpen = false
	self.cool = 0
	self.ejectT = 0
	# tiempo desde la última bala introducida
	self.since = 9
	self.fumbleT = 0
	# balas seguidas en ritmo
	self.chain = 0
	# el gatillo sigue apretado desde un disparo real
	self.fan = false
	self.buf = null

func count(kind2 = null):
	return ch.filter(func(c = null): return c == kind2).size()

func hold(action = null):
	self.buf = { action = action, ttl = replayTtl if replayTtl != null else MConfig.CFG.gun.buffer }

func latchPress():
	if state == "closed":
		self.state = "latched"
		self.t = 0
		self.wantOpen = false
		self.fan = false
		self.emit.call("latch")
	elif state == "open" or state == "opening":
		self.close()

func latchRelease():
	if state == "latched":
		self.wantOpen = true

func close():
	self.state = "closing"
	self.t = 0
	self.buf = null
	self.emit.call("close")

func slam():
	# cierre instantáneo de un culatazo
	if state != "open" and state != "opening":
		return false
	self.buf = null
	self.lock()
	self.emit.call("slam")
	return true

func lock():
	self.state = "closed"
	self.t = 0
	self.chain = 0
	self.since = 9
	var n = self.nextLive()
	if n >= 0:
		self.idx = n

func eject():
	if state == "latched" or state == "opening":
		return self.hold("eject")
	if state != "open":
		return self.emit.call("needOpen")
	if ejectT > 0:
		return
	var n = self.count(MRevolver.SPENT)
	self.ch = ch.map(func(c = null): return MRevolver.EMPTY if c == MRevolver.SPENT else c)
	self.ejectT = MConfig.CFG.gun.eject
	self.emit.call("eject", n)

func insert():
	if state == "latched" or state == "opening":
		return self.hold("insert")
	if state != "open":
		return self.emit.call("needOpen")
	if ejectT > 0:
		return self.hold("insert")
	if fumbleT > 0:
		return
	var slot = -1
	var i = 0
	while i < cap:
		var k = JS.mod(idx + i, cap)
		if JS.at(ch, k) == MRevolver.EMPTY:
			slot = k
			break
		i += 1
	if slot < 0:
		return self.emit.call("blocked" if self.count(MRevolver.SPENT) else "full")
	if since < seatMin and not MConfig.CFG.gun.sure:
		self.fumbleT = MConfig.CFG.gun.fumble
		self.chain = 0
		self.since = 9
		return self.emit.call("fumble")
	# blessed: habilidad que afina la carga
	var fine = inRhythm or not not blessed or not not MConfig.CFG.gun.sure
	self.chain = chain + 1 if fine else 0
	JS.put(ch, slot, MRevolver.FINE if fine else MRevolver.LIVE)
	self.idx = slot
	self.since = 0
	self.emit.call("insert", { fine = fine, chain = chain })

func take():
	if state != "closed":
		self.lock()
	var k = self.nextLive()
	if k < 0:
		return false
	JS.put(ch, k, MRevolver.SPENT)
	self.idx = JS.mod(k + 1, cap)
	self.cool = 0.12
	return true

func refill(kind2 = null):
	if kind2 == null:
		kind2 = MRevolver.LIVE
	self.ch = ch.map(func(c = null): return MRevolver.FINE if c == MRevolver.FINE else kind2)
	self.since = 9

func nextLive():
	var i = 0
	while i < cap:
		var k = JS.mod(idx + i, cap)
		if JS.at(ch, k) == MRevolver.LIVE or JS.at(ch, k) == MRevolver.FINE:
			return k
		i += 1
	return -1

func trigger(fanning = false):
	if fanning == null:
		fanning = false
	if state == "open" or state == "opening":
		return self.close()
	if state == "closing":
		return self.hold("trigger")
	if state == "latched":
		self.state = "closed"
	if cool > 0:
		return null if fanning else self.hold("trigger")
	var k = self.nextLive()
	if k < 0:
		self.cool = 0.16
		self.fan = false
		return self.emit.call("dry")
	var fine = JS.at(ch, k) == MRevolver.FINE
	JS.put(ch, k, MRevolver.SPENT)
	self.idx = JS.mod(k + 1, cap)
	self.cool = (MConfig.CFG.gun.fanDelay if fanning else MConfig.CFG.gun.fireDelay) * (0.68 if mods.get("gatillo") != null else 1)
	self.fan = true
	self.emit.call("shot", { fine = fine, fanning = fanning })

func update(dt = null):
	self.t += dt
	self.since += dt
	self.cool = max(0, cool - dt)
	self.ejectT = max(0, ejectT - dt)
	self.fumbleT = max(0, fumbleT - dt)
	if state == "latched" and wantOpen and t >= MConfig.CFG.gun.latchMin:
		self.state = "opening"
		self.t = 0
		self.emit.call("swing")
	elif state == "opening" and t >= MConfig.CFG.gun.swing:
		self.state = "open"
		self.t = 0
		self.since = 9
		self.emit.call("open")
	elif state == "closing" and t >= MConfig.CFG.gun.swing:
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

