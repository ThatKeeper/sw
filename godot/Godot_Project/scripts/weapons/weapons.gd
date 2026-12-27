class_name MWeapons
extends RefCounted
## Las otras tres armas. Comparten con el revólver el contrato que usan jugador, HUD y Ojo Muerto
## (latchPress, latchRelease, eject, insert, trigger, slam, take, refill, update, loaded, ch, state),
## pero cada una se maneja con las manos de forma distinta.
## CARABINA: palanca. No hay que abrirla: se rellena por el costado en cualquier momento.
## Tras cada tiro la palanca vuelve sola, despacio; accionarla a mano en su punto la cierra al instante,
## y cada tercera palanca seguida a ritmo deja una bala fina en la recámara.
# Procede de js/weapons.js



static func _arranca():
	pass


# franja ancha del modo asistido
static func loose(W = null, top = null):
	return [max(0.03, W[0] - 0.04), min(top, W[1] + 0.14)] if MConfig.CFG.gun.slack else W

static func makeGun(kind = null, emit = null, mods = null):
	if mods == null:
		mods = {}
	var g = Carbine.new(emit, MConfig.WEAPON.carabina.cap + (4 if mods.get("tubo") != null else 0)) if kind == "carabina" else Shotgun.new(emit) if kind == "recortada" else BoltRifle.new(emit) if kind == "fusil" else Revolver.new(emit)
	g.mods = mods
	return g

