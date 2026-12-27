class_name Secret
extends RefCounted
## LA PUERTA DE ATRÁS. Modo de pruebas: se abre tecleando seis seises en la portada y, desde entonces, con F2 en cualquier momento.
## Trabaja siempre en la ranura «pruebas»: si entras con una partida de verdad, sigue sobre una copia y la original no se toca.
# «Secret» en js/secreto.js

static var KEY = "seis-tumbas-secreto"
static var open = false
static var tab = "jugador"
static var typed = ""
static var speed = 1
static var ammo = false
static var eye = false
static var fly = false
static var still = false
static var boxes = false
static var info = false
static var solids = false
static var bright = false
static var find = ""
static var fps = 60
static var TABS
static var note = ""
static var hot
static var mem
static var fx
static var fy
static var count
static var voice
static var on:
	get:
		return _get_on()


static func _arranca():
	TABS = {
		jugador = "Jugador", viajar = "Viajar", dar = "Dar", enemigos = "Enemigos", historia = "Historia", sonido = "Sonido", ver = "Ver",
		oleadas = "Oleadas",
	 }


static func _get_on():
	return not not Almacen.lee(KEY)

static func key(e = null):
	if Juego.mode == "title" and not e.get("repeat"):
		Secret.typed = JS.trozo((typed + (JS.trozo(e.get("code"), -1) if JS.prueba(JS.re("^(Digit|Numpad)\\d$", ""), e.get("code")) else "-")), -6)
		if typed == "666666":
			Secret.typed = ""
			Secret.mem = true
			Almacen.guarda(KEY, "1")
			Sonido.init()
			Sonido.play("bell")
			Sonido.play("ojo")
			Secret.show()
			return true
	if e.get("code") == "F2" and on:
		if not e.get("repeat"):
			if open:
				Secret.hide()
			else:
				Secret.show()
		return true
	if open and e.get("code") == "Escape":
		Secret.hide()
		return true
	return false

static func show():
	if Juego.mode == "talk" or Juego.mode == "fin" or Juego.mode == "dead":
		return
	if Juego.mode == "title":
		Sonido.init()
		var S = Campana.read("pruebas")
		Campana.start("pruebas", S)
		if Juego.mode == "talk":
			Dialogo.close(true)
	if Juego.camp and not JS.eq(Campana.slot, "pruebas"):
		Campana.save()
		Campana.slot = "pruebas"
		Campana.save()
		Secret.note = "Trabajas sobre una copia. Tu partida se queda como estaba."
	if Campana.trans != null and not Campana.trans.get("out"):
		Campana.trans = null
	Secret.open = true
	Juego.setMode("debug")
	Secret.render()

static func hide():
	Secret.open = false
	Secret.note = ""
	Juego.setMode("play")

# --- Ganchos del juego ---
static func step(dt = null):
	# antes de cada paso de simulación
	var p = Juego.player
	if ammo:
		for g in p.guns.values():
			if g.state == "closed" and g.loaded < 1:
				g.refill()
	if eye:
		Ojo.v = Ojo.max_
	if fly:
		var v = (620 if Entrada.held("ShiftLeft") else 260) * dt
		p.x = p.x + ((1 if Entrada.held("KeyD") else 0) - (1 if Entrada.held("KeyA") else 0)) * v
		p.y = p.y + ((1 if Entrada.held("KeyS") else 0) - (1 if Entrada.held("KeyW", "Space") else 0)) * v
		p.vy = 0
		p.vx = 0
		p.inv = 0.2
		Secret.fx = p.x
		Secret.fy = p.y

static func after():
	var p = Juego.player
	if fly and abs(p.x - fx) < 60 and abs(p.y - fy) < 60:
		p.x = fx
		p.y = fy
		p.vy = 0
		p.vx = 0

static func draw(g = null, cam = null, w = null, h = null, dt = null):
	Secret.fps += (1.0 / max(0.001, dt) - fps) * 0.05
	var _f_bx = func(x = null, y = null, bw = null, bh = null, c = null):
		x = floori((x - bw / 2.0) * MArtPixel.A - cam.get("x", NAN) + 0.5)
		y = floori((y - bh) * MArtPixel.A - cam.get("y", NAN) + 0.5)
		bw *= MArtPixel.A
		bh *= MArtPixel.A
		MArtPixel.R(g, x, y, bw, 1, c)
		MArtPixel.R(g, x, y + bh, bw, 1, c)
		MArtPixel.R(g, x, y, 1, bh, c)
		MArtPixel.R(g, x + bw, y, 1, bh, c)
	var bx = _f_bx
	if solids:
		g.globalAlpha = 0.35
		var c0 = max(0, floori(float(cam.get("x", NAN)) / MArtPixel.A / MWorld.T))
		var c1 = min(MWorld.MW - 1, ceili(float(cam.get("x", NAN) + w) / MArtPixel.A / MWorld.T))
		var r0 = max(0, floori(float(cam.get("y", NAN)) / MArtPixel.A / MWorld.T))
		var r1 = min(MWorld.MH - 1, ceili(float(cam.get("y", NAN) + h) / MArtPixel.A / MWorld.T))
		for c2 in range(c0, floori(c1) + 1):
			for r in range(r0, floori(r1) + 1):
				var t = Mundo.at(c2, r)
				if t != MWorld.AIR:
					MArtPixel.R(g, c2 * MWorld.T * MArtPixel.A - cam.get("x", NAN), r * MWorld.T * MArtPixel.A - cam.get("y", NAN), MWorld.T * MArtPixel.A - 1, 6 if t == MWorld.PLAT else MWorld.T * MArtPixel.A - 1, "#4aa3ff" if JS.at(MWorld.SOLID, t) else "#7dff9a" if t == MWorld.PLAT else "#ff4040" if t == MWorld.SPIKE or t == MWorld.OOZE else "#ffb93e")
		g.globalAlpha = 1
	if boxes:
		var p = Juego.player
		bx.call(p.x, p.y, 14, p.h, "#7dff9a")
		for e in Juego.enemies:
			bx.call(e.x, e.y, e.w, e.h, "#888888" if e.asleep or e.under else "#ff5050")
		for b in Juego.shots:
			bx.call(b.get("x"), b.get("y", NAN) + 3, 6, 6, "#7dff9a" if b.get("mine") else "#ffb93e")
		for o in Mundo.objs if Mundo.objs != null else []:
			bx.call(o.get("x"), o.get("y"), 20, 24, "#c48bff")
	if info:
		var p2 = Juego.player
		var L = [JS.s(floori(fps + 0.5)) + " fps  x" + JS.s(speed), (Campana.room.get("id") if Juego.camp else "arena") + "  " + JS.s(floori(float(p2.x) / MWorld.T)) + "," + JS.s(floori(float(p2.y) / MWorld.T)) + "  v " + JS.s(floori(p2.vx + 0.5)) + "," + JS.s(floori(p2.vy + 0.5)), "enemigos " + JS.s(Juego.enemies.size()) + "  balas " + JS.s(Juego.shots.size()) + "  almas " + JS.s(Juego.souls.size()), "tema " + JS.s(Recursos.deck.get("key") if Recursos.deck != null else (Sonido.theme if Sonido.theme else "ninguno")) + ("  (generado)" if Recursos.off else "")] + Juego.enemies.slice(0, 5).map(func(e2 = null): return JS.s(e2.kind) + " " + e2.st + " " + JS.s(ceili(e2.hp)))
		g.font = "12px monospace"
		g.textAlign = "left"
		g.textBaseline = "top"
		for i in L.size():
			var s = L[i]
			MArtPixel.R(g, 8, h * 0.3 + i * 14, g.measureText(s).get("width", NAN) + 6, 14, "#0b0608")
			g.fillStyle = "#ffe27a"
			g.fillText(s, 11, h * 0.3 + i * 14 + 1)

# --- Panel ---
static func btn(t = null, fn = null, on2 = null):
	var b = MUiKit.el("button", "on" if JS.t(on2) else "", t)
	var _f = func():
		fn.call()
		if open:
			Secret.render(true)
	b.onclick = _f
	return b

static func flag(k = null, t = null):
	return Secret.btn(t + (": sí" if JS.t(JS.g(Secret, k)) else ": no"), func(): JS.put(Secret, k, not JS.t(JS.g(Secret, k))), JS.g(Secret, k))

static func box(t = null, ...k: Array):
	return MUiKit.el("section", "", MUiKit.el("h3", "", t), JS.v(MUiKit.el, ["div", "grid"] + k))

static func search(ph = null):
	var i = MUiKit.el("input")
	i.type = "search"
	i.placeholder = ph
	i.value = find
	i.setAttribute("aria-label", ph)
	var _f = func():
		Secret.find = i.value
		var q = JS.metodo(i.value, "toLowerCase", [])
		for b in Dom.id("dbgBody").querySelectorAll("[data-q]"):
			b.hidden = not JS.metodo(b.dataset.get("q"), "includes", [q])
	i.oninput = _f
	JS.setTimeout(func(): return i.oninput(), 0)
	return i

static func tagged(b = null, q = null):
	b.dataset.q = q.to_lower()
	return b

static func render(keep = null):
	var body = Dom.id("dbgBody")
	var y = body.scrollTop if keep else 0
	if not keep:
		Secret.find = ""
	var _f = func(_p = null):
		var k = JS.at(_p, 0)
		var n = JS.at(_p, 1)
		var b = MUiKit.el("button", "on" if k == tab else "", n)
		var _f = func():
			Secret.tab = k
			Secret.render()
		b.onclick = _f
		return b
	var _f2 = func(_p = null):
		var k = JS.at(_p, 0)
		return Juego.camp or ["jugador", "enemigos", "sonido", "ver", "oleadas"].has(k)
	JS.v(Dom.id("dbgTabs").replaceChildren, JS.entradas(TABS).filter(_f2).map(_f).duplicate())
	var _o = Dom.id("dbgNote")
	_o.textContent = note if note else "F2 o Esc: seguir jugando."
	JS.v(body.replaceChildren, JS.llenos(JS.metodo(Secret, "t_" + tab, [])).duplicate())
	body.scrollTop = y

static func t_jugador():
	var p = Juego.player
	var S = Campana.S
	var C = Juego.camp
	var _f = func():
		Secret.hide()
		Juego.god = false
		p.inv = 0
		p.hurt(9999, p.x + 1)
	var _f2 = func():
		for g in p.guns.values():
			g.refill()
	var _t = C
	if C:
		var _f3 = func():
			S.souls = 0
			S.silver = 0
		_t = JS.v(Secret.box, ["Bolsa"] + [100, 1000].map(func(n = null): return Secret.btn("+" + JS.s(n) + " de plata", func(): S.silver = S.get("silver") + n)) + [50, 500].map(func(n2 = null): return Secret.btn("+" + JS.s(n2) + " almas", func(): S.souls = JS.mas(S.get("souls"), n2))) + [Secret.btn("Vaciar la bolsa", _f3)])
	var _t2 = C
	if C:
		var _f4 = func(n3 = null):
			var R0 = Campana.read(n3)
			var _f_b = func():
				Campana.start("pruebas", R0)
				Secret.again()
			var b = Secret.btn("Copiar la ranura " + JS.s(n3), _f_b)
			b.disabled = not R0 != null
			return b
		var _f5 = func():
			Campana.start("pruebas", null)
			Secret.again()
		_t2 = JS.v(Secret.box, ["Partida de pruebas"] + [1, 2, 3].map(_f4) + [Secret.btn("Empezar de cero", _f5), Secret.btn("Guardar", func(): return Campana.save())])
	return [
		Secret.box("Trampas", Secret.btn("Invencible: " + ("sí" if Juego.god else "no"), func(): Juego.god = not Juego.god, Juego.god), Secret.flag("ammo", "Munición infinita"), Secret.flag("eye", "Ojo Muerto lleno") if C else C, Secret.flag("fly", "Volar y atravesar")),
		JS.v(Secret.box, ["Velocidad del mundo"] + [0.1, 0.25, 0.5, 1, 2, 4].map(func(v = null): return Secret.btn("x" + JS.s(v), func(): Secret.speed = v, speed == v))),
		Secret.box("Estado", Secret.btn("Curar del todo", func(): p.hp = p.maxHp), Secret.btn("Salud a 1", func(): p.hp = 1), Secret.btn("Matar al jugador", _f), Secret.btn("Recargar las armas", _f2)),
		_t, _t2,
	]

static func again():
	if Juego.mode == "talk":
		Dialogo.close(true)
	Secret.open = true
	Juego.setMode("debug")

static func warp(id = null):
	var r = MRooms.ROOMS.get(JS.k(id))
	var e = JS.g(Salas.exits(r), 0)
	var o = Salas.parse(r.get("obj"))
	var rest = JS.busca(o, func(q = null): return JS.at(q, 0) == "rest")
	var door = JS.busca(o, func(q = null): return JS.at(q, 0) == "door")
	Campana.trans = null
	Juego.fighting = false
	Campana.load(id, { obj = JS.at(rest, 1) } if rest != null else { side = JS.g(e, "side"), n = JS.g(e, "n") } if JS.t(e) else { door = JS.at(door, 1) } if door != null else { x = 80, y = 200 })

static func t_viajar():
	var _f_go = func(r = null):
		var _f = func():
			Secret.warp(r.get("id"))
			Secret.hide()
		return Secret.tagged(Secret.btn(r.get("name"), _f, r.get("id") == Campana.room.get("id")), (((r.get("id") + " ") + r.get("name")) + (" jefe" if r.get("boss") != null else "")) + (" pueblo" if r.get("town") else ""))
	var go = _f_go
	var all = MRooms.ROOMS.values()
	var _f = func(r = null):
		var _f = func():
			Campana.S.get("flags").erase("jefe_" + r.get("boss").get("id"))
			if r.get("id") == "nave":
				for f in ["f_campana", "f_nombre", "f_hora", "f_nave"]:
					Campana.pon(f)
			Secret.warp(r.get("id"))
			Secret.hide()
		return Secret.tagged(Secret.btn(MEnemies.KINDS.get(r.get("boss").get("id")).get("name"), _f), (("jefe " + r.get("boss").get("id")) + " ") + r.get("name"))
	return [Secret.search("Buscar sala, «jefe» o «pueblo»"), JS.v(Secret.box, ["Jefes"] + all.filter(func(r = null): return r.get("boss")).map(_f))] + MCampaignCamp.ZONES.keys().map(func(z = null): return JS.v(Secret.box, [MCampaignCamp.ZONES.get(z)] + JS.mapea(all.filter(func(r = null): return r.get("zone") == z), go)))

static func t_dar():
	var S = Campana.S
	var _f_sync = func():
		Campana.gear()
		Juego.player.gun.skill = 1 if Juego.skills.get("hands") else 0
	var sync = _f_sync
	var _f_tog = func(list = null, id = null, n = null):
		var _f = func():
			var i = JS.metodo(list, "indexOf", [id])
			if i < 0:
				JS.metodo(list, "push", [id])
			else:
				JS.metodo(list, "splice", [i, 1])
			sync.call()
		return Secret.btn(n, _f, JS.metodo(list, "includes", [id]))
	var tog = _f_tog
	var _f_item = func(k = null, n2 = null):
		var _f2 = func():
			if S.get("flags").get(k):
				S.get("flags").erase(k)
				if k.begins_with("w_"):
					var g = JS.trozo(k, 2)
					if Juego.player.gun.kind == g:
						Juego.player.draw("revolver")
					Juego.player.guns.erase(g)
			else:
				Campana.pon(k)
			sync.call()
		return Secret.btn(n2, _f2, S.get("flags").get(k))
	var item = _f_item
	var _f3 = func():
		for k2 in MDataMejoras.ITEMS:
			S.get("flags")[k2] = true
		S.up = MDataMejoras.UPGRADES.keys()
		S.mods = MDataMejoras.MODS.keys()
		S.temple = TEMPLE.max_
		for d in MDataExpedientes.PAGE_OF:
			if not S.get("docs").has(d):
				S.get("docs").append(d)
		for c in MDataExpedientes.RELICS:
			var o = JS.busca(Salas.parse(MRooms.ROOMS.get(JS.k(MDataExpedientes.RELICS.get(c))).get("obj")), func(q = null): return JS.at(q, 1) == c)
			S.get("flags")[(JS.at(o, 4) + ":") + c] = true
			S.get("flags")[c] = true
		S.silver = S.get("silver") + 5000
		S.souls = JS.mas(S.get("souls"), 2000)
		Campana.pon("viaje")
		sync.call()
		Campana.refresh()
	var _f4 = func():
		S.up = []
		S.mods = []
		S.temple = 0
		sync.call()
	var _f5 = func(_p = null):
		var k3 = JS.at(_p, 0)
		var v = JS.at(_p, 1)
		return item.call(k3, v.get("name"))
	var _f6 = func(_p2 = null):
		var k4 = JS.at(_p2, 0)
		var u = JS.at(_p2, 1)
		return tog.call(S.get("up"), k4, u.get("name"))
	var _f7 = func(_p3 = null):
		var k5 = JS.at(_p3, 0)
		var m = JS.at(_p3, 1)
		return tog.call(S.get("mods"), k5, m.get("name"))
	var _f9 = func(_p4 = null):
		var k6 = JS.at(_p4, 0)
		var E = JS.at(_p4, 1)
		var _f8 = func():
			var on2 = Exped.done(k6)
			S.docs = S.get("docs").filter(func(d2 = null): return MDataExpedientes.PAGE_OF.get(JS.k(d2)) != k6)
			if not on2:
				S.get("docs").append_array(E.get("docs"))
		return Secret.btn(E.get("name"), _f8, Exped.done(k6))
	var _f10 = func(_p5 = null):
		var k7 = JS.at(_p5, 0)
		var n3 = JS.at(_p5, 1)
		return Secret.btn("+1 " + n3, func(): Campana.give(k7, "prueba" + JS.s(JS.reloj())))
	return [
		Secret.box("De golpe", Secret.btn("Todo al máximo", _f3), Secret.btn("Quitar mejoras y habilidades", _f4)),
		JS.v(Secret.box, ["Armas y objetos"] + JS.entradas(MDataMejoras.ITEMS).map(_f5)),
		JS.v(Secret.box, ["Habilidades"] + JS.entradas(MDataMejoras.UPGRADES).map(_f6)),
		JS.v(Secret.box, ["Mejoras de arma"] + JS.entradas(MDataMejoras.MODS).map(_f7)),
		JS.v(Secret.box, ["Expedientes"] + JS.entradas(MDataExpedientes.EXPEDIENTES).map(_f9)),
		JS.v(Secret.box, ["Límites"] + [["vida", "Herradura"], ["petaca", "Petaca"], ["ojo", "Moneda de párpado"], ["pieza", "Pieza de armero"]].map(_f10)),
	]

static func spawn(kind = null, tag = null):
	var p = Juego.player
	var x = p.x + p.face * 110
	var e = Enemigo.new(kind, MWorld.clamp(x, 24, MWorld.WORLD_W - 24), p.y - 4, { alert = true, tag = tag, elite = MDataMejoras.ELITES.get(JS.k(tag)).get("hp") if tag else 0, minion = not MEnemies.KINDS.get(kind).get("boss") })
	e.dir = -p.face
	var i = 0
	while i < 40 and Mundo.solidPx(e.x, e.y - 8):
		e.x = e.x - p.face * 6
		i += 1
	Juego.enemies.append(e)
	if MEnemies.KINDS.get(kind).get("boss"):
		e.phase = 1
		Interfaz.boss(e, MEnemies.KINDS.get(kind).get("name"), "Prueba")

static func t_enemigos():
	var kinds = MEnemies.KINDS.keys()
	var n = count if count else 1
	var _f_put = func(k = null):
		for i in n:
			Secret.spawn(k)
	var put = _f_put
	var _f = func():
		for e in Juego.enemies.duplicate():
			if not e.dead and not JS.eq(e.kind, "dummy"):
				e.under = false
				e.asleep = false
				e.lastHead = true
				e.up = true
				e.hp = 0
				e.die({ dir = 1, blast = true })
	var _f_blast = func():
		Juego.enemies = []
		Hud.boss = null
	var _t = Juego.camp
	if Juego.camp:
		var _f2 = func():
			Campana.dead.erase(Campana.room.get("id"))
			if Campana.room.get("amb") != null:
				Campana.S.get("flags").erase(Campana.room.get("amb").get("id"))
			Secret.warp(Campana.room.get("id"))
		_t = Secret.btn("Rehacer la sala", _f2)
	return [
		Secret.box("Los que hay", Secret.flag("still", "Quietos"), Secret.btn("Matar a todos", _f), Secret.btn("Quitarlos", _f_blast), _t),
		JS.v(Secret.box, ["De cuántos en cuántos"] + [1, 3, 6].map(func(k2 = null): return Secret.btn("" + JS.s(k2), func(): Secret.count = k2, n == k2))),
		JS.v(Secret.box, ["Poner delante"] + kinds.filter(func(k4 = null): return not MEnemies.KINDS.get(k4).get("boss")).map(func(k3 = null): return Secret.btn("Muñeco" if k3 == "dummy" else (MEnemies.KINDS.get(k3).get("name") if MEnemies.KINDS.get(k3).get("name") else k3), func(): return put.call(k3)))),
		JS.v(Secret.box, ["Jefes sueltos (mejor en su sala: pestaña Viajar)"] + kinds.filter(func(k4 = null): return MEnemies.KINDS.get(k4).get("boss")).map(func(k4 = null): return Secret.btn(MEnemies.KINDS.get(k4).get("name"), func(): return Secret.spawn(k4)))),
	]

static func t_historia():
	var S = Campana.S
	var F = S.get("flags")
	var _f_say = func(s = null):
		Secret.open = false
		Juego.setMode("play")
		Campana.said = Campana.said if Campana.said != null else { id = "prueba" }
		Campana.say(s)
	var say = _f_say
	var known = JS.ordena(JS.lista(JS.conjunto(F.keys() + JS.aplana(MDataMisiones.MISSIONS, func(m = null): return JS.aplana(m.get("steps"), func(s = null): return JS.parte(s[2], JS.re("[|&!]", "")))) + MRooms.ROOMS.values().filter(func(r = null): return r.get("boss")).map(func(r = null): return "jefe_" + r.get("boss").get("id")) + ["viaje", "fin_alba", "fin_vigilia"])).filter(func(f = null): return JS.g(f, 0) != "#" if f else f))
	var _f = func(m = null):
		var i = Missions.step(m)
		var end = JS.ge(i, m.get("steps").size())
		return Secret.btn(m.get("title") + ": " + ("sin empezar" if JS.lt(i, 0) else "cumplido" if end else JS.s(JS.mas(i, 1)) + " de " + JS.s(m.get("steps").size())), func(): return Secret.push(m), end)
	var _f2 = func(_p = null):
		var id = JS.at(_p, 0)
		var n = JS.at(_p, 1)
		var _f2 = func():
			Secret.open = false
			Juego.setMode("play")
			Vecinos.talk(id)
		return Secret.btn(JS.at(JS.corta(n.get("name"), ","), 0), _f2)
	var _f3 = func():
		for r in MRooms.ROOMS:
			JS.put(S.get("seen"), r, 1)
		for z in MCampaignCamp.ZONES:
			F["mapa_" + z] = true
	var _f4 = func():
		for r2 in MRooms.ROOMS.values():
			for o in Salas.parse(r2.get("obj")):
				if JS.at(o, 0) == "rest":
					var _k = (("desc:" + r2.get("id")) + ":") + JS.at(o, 1)
					F[_k] = true
		Campana.pon("viaje")
	var _f6 = func(f = null):
		var _f5 = func():
			if F.get(f):
				F.erase(f)
				Campana.dirty = true
			else:
				Campana.pon(f)
		return Secret.tagged(Secret.btn(f, _f5, F.get(f)), f)
	return [
		JS.v(Secret.box, ["Encargos: cumplir la etapa actual"] + MDataMisiones.MISSIONS.map(_f)),
		JS.v(Secret.box, ["Hablar con"] + JS.entradas(MDataGente.NPC).map(_f2)),
		JS.v(Secret.box, ["Escenas"] + MDataHistoria.SCRIPTS.keys().map(func(k = null): return Secret.btn(k, func(): return say.call(k)))),
		Secret.box("Mapa", Secret.btn("Descubrir todo", _f3), Secret.btn("Encender todos los descansos", _f4)), Secret.search("Buscar bandera"),
		JS.v(Secret.box, ["Banderas"] + known.map(_f6)),
	]

static func push(m = null):
	# cumple la condición más corta de la etapa en curso
	var i = Missions.step(m)
	var _f_one = func(q = null):
		for f in JS.corta(JS.at(JS.corta(q, "|"), 0), "&"):
			if JS.g(f, 0) == "#":
				var _d = JS.corta(JS.trozo(f, 1), ">=")
				var k = JS.at(_d, 0)
				var n = JS.at(_d, 1)
				var z = 0
				for j in range(Campana.count(k), ceili(JS.num(n))):
					var _t = z
					z += 1
					var _k = (k + ("" if JS.prueba(JS.re("\\d$", ""), k) else "z")) + JS.s(_t)
					Campana.S.get("flags")[_k] = true
				Campana.dirty = true
				Missions.check()
			elif f and JS.g(f, 0) != "!":
				Campana.pon(f)
	var one = _f_one
	if JS.lt(i, 0):
		one.call(m.get("start"))
	elif JS.lt(i, m.get("steps").size()):
		one.call(JS.at(m.get("steps"), i)[2])

static func t_sonido():
	var _f_play = func(k = null):
		Sonido.init()
		Sonido.quiet = false
		Sonido.theme = null if k == "oleadas" else k
		Sonido.step = 0
	var play = _f_play
	var _f = func():
		Recursos.off = not Recursos.off
		Recursos.hush()
		Sprites.cache.clear()
		Scenery.items = {}
		Things.big = {}
		Wheel.pics = null
	var _f2 = func(k2 = null):
		var _f2 = func():
			Sonido.init()
			Sonido.play(k2, 1)
		return Secret.btn(k2, _f2)
	return [
		Secret.box("Origen", Secret.btn("Ahora: generado por código" if Recursos.off else "Ahora: archivos de assets", _f, not Recursos.off), Secret.btn("Combate: " + ("sí" if hot else "no"), func(): Secret.hot = not hot, hot)),
		JS.v(Secret.box, ["Música"] + (["oleadas"] + Orquesta.THEMES.keys()).map(func(k = null): return Secret.btn(k, func(): return play.call(k), (Sonido.theme if Sonido.theme else "oleadas") == k))),
		JS.v(Secret.box, ["Personajes"] + MDataVoces.VOCES.keys().map(func(k2 = null): return Secret.btn("el sexto" if k2 == "me" else k2, func(): return Secret.sample(k2)))),
		JS.v(Secret.box, ["Enemigos"] + JS.aplana(Voces.FOE_VOX.keys(), func(k2 = null): return ["alerta", "ataque", "dolor", "muerte", "calma"].map(func(v = null): return Secret.btn((k2 + " ") + v, func(): return Sonido.foe(k2, v))))),
		JS.v(Secret.box, ["Efectos"] + Sonido.names.map(_f2)),
	]

static func sample(id = null):
	var P = JS.une([MDataVoces.VOZ_BASE, JS.dic(MDataVoces.VOCES.get(id))])
	var t = "O salíamos todos, o no salía ninguno. ¿Y tú quién eres?"
	Secret.note = t
	var _o = Dom.id("dbgNote").style
	_o.fontFamily = "\"v-" + P.get("font") + "\", \"IM Fell English\", serif"
	var _o2 = Dom.id("dbgNote")
	_o2.textContent = t
	var i = [0]
	var n = [0]
	JS.clearInterval(voice)
	var _f = func():
		while i[0] < t.length() and not JS.prueba(JS.re("[aeiouáéíóú]", "i"), JS.g(t, i[0])):
			i[0] += 1
		if i[0] >= t.length():
			return JS.clearInterval(voice)
		var _t = i[0]
		i[0] += 1
		var _t2 = n[0]
		n[0] += 1
		Sonido.talk(id, JS.g(t, _t), 1 + sin(_t2 * 1.9) * P.get("sway", NAN))
	Secret.voice = JS.setInterval(_f, 95)

static func t_ver():
	var _f = func():
		if Dom.body.dataset.get("bare"):
			Dom.body.dataset.erase("bare")
		else:
			Dom.body.dataset.bare = 1
	var _t
	if Juego.camp:
		var _f2 = func(_p = null):
			var k = JS.at(_p, 0)
			var n = JS.at(_p, 1)
			var _f2 = func():
				Secret.open = false
				Menus.open(k)
			return Secret.btn(n, _f2)
		_t = [
		["mapa", "Mapa"], ["diario", "Cuaderno"], ["misiones", "Encargos"], ["equipo", "Alforja"], ["papeles", "Expedientes"], ["almas", "Las almas"],
		["viaje", "Viajar"], ["rest", "Descanso"],
	].map(_f2)
	else:
		_t = []
	var _t2
	if Juego.camp:
		var _f3 = func(k = null):
			var _f3 = func():
				Secret.open = false
				Menus.shop(k)
			return Secret.btn("Tienda: " + k, _f3)
		_t2 = (MDataGente.SHOPS.keys() + ["armero"]).map(_f3)
	else:
		_t2 = []
	var _f4 = func():
		Secret.open = false
		Juego.toTitle()
	return [
		Secret.box("Encima del juego", Secret.flag("boxes", "Cajas de colisión"), Secret.flag("solids", "Terreno"), Secret.flag("info", "Datos y fotogramas"), Secret.flag("bright", "Sin penumbra"), Secret.btn("Interfaz: " + ("oculta" if Dom.body.dataset.get("bare") else "visible"), _f)),
		JS.v(Secret.box, ["Pantallas"] + _t + _t2 + [Secret.btn("Portada", _f4)]),
	]

static func t_oleadas():
	var _f = func(n = null):
		var _f = func():
			Secret.open = false
			if Juego.camp:
				Campana.save()
			Juego.start(n)
		return Secret.btn("" + JS.s(n) if n else "Práctica", _f)
	return [JS.v(Secret.box, ["Empezar en la oleada"] + [0, 1, 2, 3, 4, 5, 6, 8, 10, 15].map(_f))]

