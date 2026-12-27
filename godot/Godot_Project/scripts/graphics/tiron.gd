class_name Tiron
extends RefCounted
# «Tiron» en js/gfx/combate.js

static var x = 0
static var y = 0
static var vx = 0
static var vy = 0
static var ARMA
static var k:
	get:
		return _get_k()


static func _arranca():
	ARMA = { revolver = 2.6, carabina = 3.2, recortada = 7.5, fusil = 6.2 }


static func _get_k():
	return Perfiles.v.get("sk", 100) / 100.0 * (0.4 if VFX.calm else 1)

static func kick(a = null, gun = null, k2 = 1):
	if k2 == null:
		k2 = 1
	if not JS.t(Juego.shakeOn):
		return
	var n = (ARMA.get(gun) if ARMA.get(gun) else 3) * k2 * k
	Tiron.vx -= cos(a) * n * 16
	Tiron.vy -= sin(a) * n * 16

static func tick(dt = null):
	dt = min(dt, 0.033)
	Tiron.vx += (-x * 420 - vx * 30) * dt
	Tiron.vy += (-y * 420 - vy * 30) * dt
	Tiron.x = MWorld.clamp(x + vx * dt, -9, 9)
	Tiron.y = MWorld.clamp(y + vy * dt, -9, 9)

static func clear():
	Tiron.vy = 0
	Tiron.vx = 0
	Tiron.y = vx
	Tiron.x = y

