static func show(w = null, h = null):
	# con el HUD ampliado se dibuja al final, directamente sobre la ventana: así no pierde nitidez
	if Vista.hud != 1: Hud.over = [floori(w / Vista.hud + 0.5), floori(h / Vista.hud + 0.5)]
	else: _pinta(Vista.G, w, h)

static func encima() -> void:
	var g := Vista.screenG
	g.save()
	g.setTransform(float(Vista.cv.width) / over[0], 0, 0, float(Vista.cv.height) / over[1], 0, 0)
	_pinta(g, over[0], over[1])
	g.restore()

static func _pinta(g: LienzoPantalla, w: int, h: int) -> void:
	var p = Juego.player
	var t = Juego.time
	Hud.reticle(g, t, w, h)
	if Tactil.on:
		Tactil.hud(g, t, w, h)
		return
	_reusa(g, &"arma", _datos_arma(p, t, h), func(): Hud.gun(g, t, h, w))
	_reusa(g, &"salud", _datos_salud(p, h), func(): Hud.vitals(g, p, h, Juego.camp))
	Hud.effects(g, p, h)
	if Juego.camp:
		_reusa(g, &"reloj", _datos_reloj(t, w, h), func(): Hud.eye(g, t, h, w))
		Hud.foe(g, t, h, w)

## Dibuja una pieza, o reutiliza la del fotograma anterior si nada de lo que enseña ha cambiado (datos = null: se está moviendo)
static func _reusa(g: LienzoPantalla, n: StringName, datos, f: Callable) -> void:
	if datos == null: f.call()
	elif not g.bloque(n, datos):
		f.call()
		g.cierra()

static func _datos_arma(p, t: float, h: int):
	var q = p.gun
	if q.state != "closed" or p.embargo != null or q.ejectT > 0 or q.fumbleT > 0 or absf(jolt if jolt else 0.0) > 0.01: return null
	if q.kind == "revolver":
		var d := fposmod(-q.idx * TAU / 6.0 - (rot if rot != null else 99.0) + PI, TAU) - PI
		if absf(d) > 0.002 or absf(off if off != null else 9.0) > 0.4: return null
	elif q.lever > 0 or q.clipT > 0 or q.since < q.seatEnd * 1.45: return null
	return [q.kind, q.ch.duplicate(), q.cap, floori(p.kick * 7 + 0.5), q.cool > 0.1, h, floori(t * 3) if MRevolver.FINE in q.ch else 0]

static func _datos_salud(p, h: int):
	if hp == null or absf(hp - p.hp) > 0.05 or p.dashes != floorf(p.dashes): return null
	return [p.hp, p.maxHp, p.dashes, p.maxDash, h, numbers, floori(maxf(0, sin(Juego.time * 7)) * 2 + 0.5) if p.hp < 30 and not VFX.calm else 0, [Campana.maxFlasks, Campana.S.get("flasks")] if Juego.camp else null]

static func _datos_reloj(t: float, w: int, h: int):
	var ok: bool = JS.ge(Ojo.v, MConfig.CFG.eye["min"])
	var v := clampf(float(JS.num(Ojo.v)) / Ojo.max_, 0, 1)
	if Ojo.on or Ojo.firing > 0 or no != 0 or ready != 0 or spent != 0 or pv != v or was != ok or lid != (1 if ok else 0): return null
	return [v, ok, 0 if ok else floori(t * 2), w, h, Teclas.label("KeyV") if ok else ""]
