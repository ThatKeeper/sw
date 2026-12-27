class_name Orquesta
extends RefCounted
## ORQUESTA. Lo que une la música, el sitio y el silencio. La música sigue siendo la de assets/musica; aquí se le añaden capas a compás con el bucle
## que esté sonando, por encima y sin cortarlo. El eco del lugar cuelga del cable de los efectos. Equivale a js/orquesta.js.

static var THEMES := {}
## Espacios: segundos de cola, brillo en Hz, cuánto eco, golpe de vuelta en segundos
const ESPACIO := { "raso": [0.5, 1500, 0.05, 0.34], "pueblo": [0.45, 2600, 0.1, 0.16], "cuarto": [0.32, 3200, 0.16, 0.0], "salon": [0.7, 2600, 0.2, 0.0], "cueva": [2.4, 1500, 0.42, 0.11], "mina": [1.9, 1900, 0.38, 0.09], "nave": [2.9, 2300, 0.44, 0.13], "hierro": [1.5, 4200, 0.36, 0.07], "azulejo": [1.1, 5200, 0.34, 0.05] }
const DE := { "polvo": "raso", "linde": "raso", "huerto": "raso", "noche": "raso", "consagrada": "raso", "pueblo": "pueblo", "ruina": "pueblo", "cueva": "cueva", "agua": "cueva", "huertohondo": "cueva", "cuevaroja": "cueva", "entranas": "mina", "candil": "mina", "polvorin": "mina", "villa": "mina", "catacumba": "nave", "boveda": "nave", "reloj": "nave", "direccion": "nave", "fundicion": "hierro", "linea": "hierro", "desague": "hierro", "lab": "azulejo", "interior": "cuarto", "nocheint": "cuarto", "tinta": "salon" }
## Salas donde el silencio cuenta algo, y cuánta música dejan. Se rompe solo si hay pelea
const SILENCIO := { "estacion7": 0.12, "extraccion": 0.3, "salacero": 0.2, "estomago": 0.35, "criptaveta": 0.35, "sala6": 0.3, "animas": 0.4, "fosacomun": 0.35, "eco": 0.45, "seis": 0.7 }
## Los tiros cambian con el sitio
const TIRO := { "shot": 1.0, "fine": 1.0, "escopeta": 1.5, "fusil": 1.6, "carabina": 0.8, "boom": 1.4 }

static var eco = true
static var sitio := ""
static var sala = null
static var k := 1.0
static var kTo := 1.0
static var tension := 0.0
static var caza := 0.0
static var calla := 0.0
static var hallazgo := 0.0
static var lejos := 5.0
static var _compas := -1
static var _tiro := 0
static var _puesto = null
static var _mojado := 0.0

static func espacio(r) -> String:
	if r == null: return "raso"
	var B: Dictionary = MDataBiomas.BIOME[r.biome]
	var dentro: bool = JS.t(r.get("inside"))
	if r.get("town") and not dentro and B.get("sky"): return "pueblo"
	var s: String = DE.get(r.biome, "raso" if B.get("sky") else "cueva")
	if (s == "cuarto" or dentro) and MWorld.MW * MWorld.MH > 700: return "salon"
	return "cuarto" if dentro and s == "raso" else s

static func entra(r = null) -> void:
	caza = 0.0
	calla = 0.0
	sala = r
	if not Sonido.ctx:
		sitio = ""
		return
	var s := espacio(r)
	if s == sitio and _puesto == eco: return
	sitio = s
	_puesto = eco
	var E: Array = ESPACIO[s]
	var i := AudioServer.get_bus_index("Efectos")
	var f: AudioEffectReverb = AudioServer.get_bus_effect(i, 0)
	f.room_size = clampf(0.28 + E[0] * 0.23, 0.0, 0.94)
	f.damping = clampf(1.0 - E[1] / 6000.0, 0.05, 0.9)
	f.predelay_msec = maxf(20.0, E[3] * 1000.0)
	f.predelay_feedback = 0.32 if E[3] else 0.0
	_mojado = E[2] * 0.55 if eco else 0.0
	AudioServer.set_bus_effect_enabled(i, 0, _mojado > 0.0)

static func silencio(t: float) -> void: calla = maxf(calla, t)
static func descubre(n = 1) -> void:
	if Juego.fighting or hallazgo > 0: return
	hallazgo = 4.0
	silencio(1.6)
	var M: Dictionary = THEMES.get(Sonido.theme, THEMES.polvo)
	var r: float = M.bass[0] + 12
	Sonido.partitura(func():
		var i := 0
		for q in [0, 7, 12, 14, 19].slice(0, 3 + int(n)):
			Sonido.swell(r + q, 2.6 - i * 0.2, 0.05, "triangle", 0.12 + i * 0.16, 0.004)
			i += 1, "Capas")

static func tick(dt) -> void:
	if not Sonido.ctx: return
	if sitio == "" and Juego.camp and Campana.room: entra(Campana.room)
	var fr: AudioEffectReverb = AudioServer.get_bus_effect(AudioServer.get_bus_index("Efectos"), 0)
	fr.wet = move_toward(fr.wet, _mojado, dt * 1.5)
	calla = maxf(0, calla - dt)
	hallazgo = maxf(0, hallazgo - dt)
	var p = Juego.player
	var camp: bool = Juego.camp and Campana.room != null
	var play: bool = Juego.mode == "play"
	# Tensión: cuántos te buscan, cuántos te han visto y cómo de cerca están
	var ven := 0
	var buscan := 0
	var near := 999.0
	if p and play:
		for e in Juego.enemies:
			if e.dead or e.kind == "dummy": continue
			var d := Vector2(e.x - p.x, e.y - p.y).length()
			if e.alert and d < 520:
				ven += 1
				near = minf(near, d)
			elif JS.gt(e.busca, 0) or JS.gt(e.duda, 0): buscan += 1
	var boss = Campana.boss.e if camp and Campana.boss and Campana.boss.get("on") and not Campana.boss.e.dead else null
	var huye: bool = ven and not boss and near > 130 and p and absf(p.vx) > 120
	caza = move_toward(caza, 1.0 if huye else 0.0, dt * (0.5 if huye else 0.35))
	var a: float = 0.55 + 0.45 * (1 - float(boss.hp) / boss.maxHp) if boss else minf(1, ven * 0.3 + buscan * 0.16 + (0.35 if Juego.fighting else 0.0))
	tension = move_toward(tension, a, dt * (0.8 if a > tension else 0.16))
	if camp and play and not Juego.fighting and tension > 0.22 and is_same(sala, Campana.room): Sonido.heat = 1 # una pelea suelta por el camino también cambia la música
	var S = SILENCIO.get(Campana.room.id) if camp else null
	kTo = 0.05 if calla > 0 else S if S != null and tension < 0.2 else 0.25 if p and p.dead else 0.62 if Juego.mode == "talk" else 1.0
	k = move_toward(k, kTo, dt * (1.3 if kTo < k else 0.5))
	Sonido._pon("Capas", Sonido.musicVol * 0.55 * k)
	if play or Juego.mode == "talk":
		_a_compas(boss)
		if camp:
			lejos -= dt
			if lejos <= 0: _suelta()

## En qué semicorchea va el bucle que suena, y qué le ponen encima las capas
static func _a_compas(boss) -> void:
	var M = THEMES.get(Sonido.theme) if Sonido.theme else null
	var d = Sonido.deck
	if M == null or Sonido.quiet or not Sonido.musicVol or d == null or d.vol < 0.5: return
	var hot: bool = Sonido.heat > 0.5 or M.get("gallop")
	var s := int(Sonido.donde(d) * M.bpm[int(hot)] / 15.0)
	if s == _compas: return
	_compas = s
	if calla > 0: return
	var q := s % 16
	var bar := (s >> 4) % 4
	var root: float = M.bass[bar]
	var T := snappedf(tension, 0.1)
	Sonido.partitura(func():
		if caza > 0.35 and not boss: # cascos
			var g := snappedf(caza, 0.2) * 0.4
			if q % 4 != 1: Sonido.noise(0.035, 900 if q % 4 else 480, g * 0.6, "bandpass", 3, 300)
			if q % 8 == 0: Sonido.swell(root + 24 + [0, 3, 7, 3][bar], 0.5, 0.05 * g, "sawtooth", 0, 0.006)
		if T > 0.55 and q % 2 == 0: Sonido.tone(440 * pow(2, (root + (13 if q % 8 == 4 else 12) - 69) / 12.0), 0.09, 0.07 * T, "sawtooth") # cuerda corta, nerviosa
		if boss and T > 0.8: # el jefe, acorralado
			if q % 4 == 2: Sonido.noise(0.05, 5200, 0.12, "highpass", 0.7, 5200)
			if q == 0: Sonido.swell(root + 19, 1.6, 0.05, "sawtooth", 0, 0.012)
			if q == 8: Sonido.swell(root + 18, 0.8, 0.045, "sawtooth", 0, 0.012)
		if not hot and T > 0.05 and T <= 0.3 and q == 0: Sonido.swell(root + 13, 1.8, 0.045, "sine", 0, 0.003) # alguien te está buscando
		var p = Juego.player
		if p and not p.dead and Juego.mode == "play" and float(p.hp) / p.maxHp < 0.28 and (q == 0 or q == 3): Sonido.tone(62, 0.16, 0.4 if q else 0.55, "sine", 40), "Capas") # el corazón, al compás

# ---- Lo que suena lejos ----
static func _es(r, l: String) -> bool: return r.biome in l.split(" ")
static func _de(a: float, b: float, paso := 20.0) -> float: return snappedf(randf_range(a, b), paso)
static func _lista(r) -> Array:
	var B: Dictionary = MDataBiomas.BIOME[r.biome]
	var L := []
	var N := Sonido.noise
	var O := Sonido.tone
	var noche: bool = Cielo.phase == "noche"
	if Cielo.out and noche: L.append([3, func():
		var f := _de(380, 460)
		O.call(f, 1.1, 0.07, "sine", f * 1.55)
		O.call(f * 1.55, 0.9, 0.05, "sine", f * 1.1, 0.9)]) # un coyote
	if Cielo.out and noche and not Cielo.wet: L.append([5, func(): for i in 9: O.call(4300 + i % 2 * 60, 0.04, 0.022, "triangle", null, i * 0.07 + (0.3 if i > 4 else 0.0))]) # grillos
	if Cielo.out and not noche: L.append([3, func(): for i in randi_range(2, 4):
		O.call(900, 0.17, 0.05, "sawtooth", 620, i * 0.36)
		N.call(0.16, 1500, 0.08, "bandpass", 3, 1000, i * 0.36)]) # cuervos
	if Cielo.out and not Cielo.wet: L.append([2, func():
		N.call(1.6, 700, 0.12, "bandpass", 1, 1500)
		O.call(230, 0.5, 0.02, "sawtooth", 300, 0.5)]) # racha y cartel
	if B.get("style") in ["tablas", "tierra"] and (r.get("inside") or r.get("town")): L.append([4, func():
		O.call(_de(110, 160), 0.5, 0.05, "sawtooth", _de(170, 230))
		O.call(90, 0.3, 0.04, "sawtooth", 130, 0.55)]) # madera
	if Materia.suelo == "metal" or B.get("style") == "hierro": L.append([4, func():
		var f := _de(240, 420)
		O.call(f, 1.6, 0.05, "triangle", f * 0.98)
		O.call(f * 2.71, 0.9, 0.025, "sine")]) # hierro que se asienta
	if _es(r, "linea desague"): L.append([3, func():
		for i in 10: N.call(0.07, 300, 0.2, "lowpass", 1, 90, i * 0.21 + i % 2 * 0.06)
		O.call(415, 1.5, 0.04, "triangle", 392, 1.1)
		O.call(494, 1.5, 0.03, "triangle", 466, 1.1)]) # un tren que no está
	if _es(r, "cueva agua cuevaroja catacumba huertohondo desague entranas"): L.append([6, func():
		var f := _de(1100, 1900, 100)
		O.call(f, 0.09, 0.09, "sine", f * 1.7)
		O.call(f * 0.9, 0.08, 0.04, "sine", f * 1.5, 0.24)]) # gota
	if _es(r, "entranas candil polvorin villa cueva"): L.append([3, func():
		N.call(0.9, 260, 0.3, "lowpass", 0.8, 60)
		for i in 4: N.call(0.05, 1400, 0.1, "bandpass", 3, 700, 0.3 + i * 0.13)]) # la mina cede
	if _es(r, "lab reloj tinta direccion boveda villa"): L.append([3, func(): for i in 4:
		N.call(0.03, 2600, 0.12, "bandpass", 7, 2600, i * 0.5)
		O.call(1100, 0.03, 0.025, "triangle", null, i * 0.5)]) # engranaje
	if Anomalias.cfg: L.append([4, func():
		var f := _de(140, 220)
		O.call(f, 2.4, 0.05, "sine", f * 0.5)
		O.call(f * 1.06, 2.4, 0.05, "sine", f * 0.53)
		N.call(1.8, 2600, 0.03, "bandpass", 9, 700)]) # lo que no es viento
	if r.get("town") and not r.get("inside") and noche: L.append([3, func():
		var m := 64 + randi() % 5
		for i in 3: O.call(440 * pow(2, (m + [0, 3, 7][i] - 69) / 12.0), 0.5, 0.05, "triangle", null, i * 0.22)]) # el piano, desde fuera
	return L

static func _suelta() -> void:
	lejos = randf_range(5, 13) * (1.7 if SILENCIO.has(Campana.room.id) else 1.0)
	if Juego.fighting or tension > 0.3 or calla > 0: return
	var L := _lista(Campana.room)
	if L.is_empty(): return
	var suma := 0.0
	for q in L: suma += q[0]
	var u := randf() * suma
	var f: Callable = L[0][1]
	for q in L:
		u -= q[0]
		if u < 0:
			f = q[1]
			break
	var p = Juego.player
	var era := Sonido.out
	Sonido.out = "Ambiente"
	Sonido.place(p.x + (-1 if randf() < 0.5 else 1) * randf_range(180, 330), p.y - randf_range(0, 60), func(): Sonido.partitura(f), 1.6)
	Sonido.out = era

static func disparo(name: String) -> void:
	if not TIRO.has(name) or not eco or not Juego.camp or sitio == "": return
	var ya := Time.get_ticks_msec()
	if _tiro > ya: return
	_tiro = ya + 90
	var g: float = TIRO[name]
	var N := Sonido.noise
	var O := Sonido.tone
	Sonido.partitura(func():
		match sitio:
			"raso":
				N.call(0.7, 620, 0.1 * g, "lowpass", 0.6, 90, 0.26)
				if g > 1.2: N.call(0.9, 420, 0.07 * g, "lowpass", 0.6, 60, 0.55)
			"pueblo":
				N.call(0.22, 1500, 0.1 * g, "bandpass", 0.8, 400, 0.13)
				N.call(0.25, 1000, 0.05 * g, "bandpass", 0.8, 300, 0.27)
			"cuarto", "salon":
				O.call(95, 0.14, 0.2 * g, "triangle", 48)
				N.call(0.12, 800, 0.16 * g, "lowpass", 1, 200, 0.012)
			"hierro", "azulejo":
				O.call(640 if sitio == "hierro" else 1180, 0.5, 0.035 * g, "triangle", null, 0.03)
				O.call(1730 if sitio == "hierro" else 2390, 0.3, 0.02 * g, "sine", null, 0.03)
			_:
				O.call(58, 0.5, 0.18 * g, "sine", 34, 0.05)
	)
