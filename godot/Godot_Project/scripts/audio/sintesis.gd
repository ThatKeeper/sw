class_name Sintesis
extends RefCounted
## Pequeño taller de sonido. Recibe una partitura (golpes de ruido, tonos y notas sostenidas), la mezcla en un hilo aparte y devuelve un AudioStreamWAV.
## Se usa para lo que no está grabado porque depende del momento: colas de los disparos, ruidos lejanos, ambientes y capas a compás con la música.

const HZ := 32000
static var _ya := {} ## partitura -> [AudioStreamWAV, ganancia]
static var _orden: Array = []

## notas: listas [clase, ...]. ruido: dur, freq, gan, filtro, q, hasta, cuando · tono: freq, dur, gan, onda, hasta, cuando · nota: midi, dur, gan, onda, cuando, vibrato
static func pide(notas: Array, listo: Callable) -> void:
	var k := str(notas)
	if _ya.has(k):
		if _ya[k]: listo.call(_ya[k][0], _ya[k][1])
		return
	_ya[k] = null
	WorkerThreadPool.add_task(func():
		var r := _mezcla(notas)
		_llega.call_deferred(k, r, listo))
static func _llega(k: String, r: Array, listo: Callable) -> void:
	_ya[k] = r
	_orden.append(k)
	if _orden.size() > 160: _ya.erase(_orden.pop_front())
	listo.call(r[0], r[1])

static func _mezcla(notas: Array) -> Array:
	var fin := 0.02
	for n in notas:
		match n[0]:
			"ruido": fin = maxf(fin, n[1] + n[7])
			"tono": fin = maxf(fin, n[2] + n[6])
			"nota": fin = maxf(fin, n[2] + n[5])
	var b := PackedFloat32Array()
	b.resize(int(minf(fin, 6.0) * HZ) + 64)
	for n in notas:
		match n[0]:
			"ruido": b = _ruido(b, n[1], n[2], n[3], n[4], n[5], n[6], n[7])
			"tono": b = _tono(b, n[1], n[2], n[3], n[4], n[5], n[6])
			"nota": b = _nota(b, n[1], n[2], n[3], n[4], n[5], n[6])
	return cinta(b)

## Ajusta el nivel a 16 bits y devuelve también cuánto hay que subirlo al tocarlo
static func cinta(b: PackedFloat32Array, bucle := false) -> Array:
	var tope := 0.0001
	for v in b: tope = maxf(tope, absf(v))
	var d := PackedByteArray()
	d.resize(b.size() * 2)
	var k := 32000.0 / tope
	for i in b.size(): d.encode_s16(i * 2, int(b[i] * k))
	var w := AudioStreamWAV.new()
	w.format = AudioStreamWAV.FORMAT_16_BITS
	w.mix_rate = HZ
	w.data = d
	if bucle:
		w.loop_mode = AudioStreamWAV.LOOP_FORWARD
		w.loop_end = b.size()
	return [w, tope]

static func _ruido(b: PackedFloat32Array, dur: float, f0: float, gan: float, tipo: String, q: float, f1: float, a: float) -> PackedFloat32Array:
	var n := mini(int(dur * HZ), b.size() - int(a * HZ))
	var i0 := int(a * HZ)
	var x1 := 0.0
	var x2 := 0.0
	var y1 := 0.0
	var y2 := 0.0
	var b0 := 0.0
	var b1 := 0.0
	var b2 := 0.0
	var a1 := 0.0
	var a2 := 0.0
	var rf := pow(maxf(30.0, f1) / f0, 1.0 / maxi(1, n))
	var f := f0
	var env := gan
	var re := pow(0.001 / gan, 1.0 / maxi(1, n)) if gan > 0.001 else 1.0
	for i in n:
		if i & 31 == 0:
			var w := TAU * minf(f, HZ * 0.48) / HZ
			var c := cos(w)
			# en los filtros de paso, la Q del navegador va en decibelios; en el de banda, no
			var al := sin(w) / (2.0 * (q if tipo == "bandpass" else pow(10.0, q / 20.0)))
			var a0 := 1.0 + al
			match tipo:
				"bandpass":
					b0 = al / a0
					b1 = 0.0
					b2 = -b0
				"highpass":
					b0 = (1.0 + c) / 2.0 / a0
					b1 = -(1.0 + c) / a0
					b2 = b0
				_:
					b0 = (1.0 - c) / 2.0 / a0
					b1 = (1.0 - c) / a0
					b2 = b0
			a1 = -2.0 * c / a0
			a2 = (1.0 - al) / a0
		var x := randf() * 2.0 - 1.0
		var y := b0 * x + b1 * x1 + b2 * x2 - a1 * y1 - a2 * y2
		x2 = x1
		x1 = x
		y2 = y1
		y1 = y
		b[i0 + i] += y * env
		env *= re
		f *= rf
	return b

static func _onda(t: String, p: float) -> float:
	match t:
		"square": return 1.0 if p < 0.5 else -1.0
		"sawtooth": return 2.0 * p - 1.0
		"triangle": return 1.0 - 4.0 * absf(p - 0.5)
	return sin(p * TAU)

static func _tono(b: PackedFloat32Array, f0: float, dur: float, gan: float, tipo: String, f1: float, a: float) -> PackedFloat32Array:
	var i0 := int(a * HZ)
	var n := mini(int(dur * HZ), b.size() - i0)
	var rf := pow(maxf(20.0, f1) / f0, 1.0 / maxi(1, n))
	var re := pow(0.001 / gan, 1.0 / maxi(1, n)) if gan > 0.001 else 1.0
	var p := 0.0
	var paso := f0 / HZ
	var env := gan
	for i in n:
		b[i0 + i] += _onda(tipo, p) * env
		p = fposmod(p + paso, 1.0)
		paso *= rf
		env *= re
	return b

static func _nota(b: PackedFloat32Array, midi: float, dur: float, gan: float, tipo: String, a: float, vib: float) -> PackedFloat32Array:
	var i0 := int(a * HZ)
	var n := mini(int(dur * HZ), b.size() - i0)
	var f := 440.0 * pow(2.0, (midi - 69.0) / 12.0) / HZ
	var p := 0.0
	var sube := dur * 0.3 * HZ
	var lv := TAU * 5.4 / HZ
	for i in n:
		var env := i / sube if i < sube else (n - i) / (n - sube)
		b[i0 + i] += _onda(tipo, p) * env * gan
		p = fposmod(p + f * (1.0 + sin(i * lv) * vib), 1.0)
	return b

## Ruido filtrado con un vaivén lento, en bucle: viento, cueva, horno y máquina
const AMBIENTES := { viento = [420.0, 0.11, "bandpass", 0.09, 260.0], cueva = [150.0, 0.2, "lowpass", 0.06, 50.0], horno = [260.0, 0.26, "lowpass", 0.5, 90.0], maquina = [320.0, 0.12, "bandpass", 1.7, 120.0],
	siseo1900 = [1900.0, 1.0, "bandpass", 0.125, 0.0, 0.4], siseo520 = [520.0, 1.0, "bandpass", 0.125, 0.0, 0.4], siseo380 = [380.0, 1.0, "bandpass", 0.125, 0.0, 0.4], siseo240 = [240.0, 1.0, "bandpass", 0.125, 0.0, 0.4] }
static func ambiente(k: String, listo: Callable) -> void:
	if _ya.has(k):
		if _ya[k]: listo.call(_ya[k][0], _ya[k][1])
		return
	_ya[k] = null
	WorkerThreadPool.add_task(func():
		var K: Array = AMBIENTES[k]
		var ciclos := maxi(1, roundi(8.0 * K[3]))
		var n := int(ciclos / float(K[3]) * HZ)
		var cose := HZ / 2 # medio segundo de fundido para que el bucle no se note
		var b := PackedFloat32Array()
		b.resize(n + cose)
		var y1 := 0.0
		var y2 := 0.0
		var x1 := 0.0
		var x2 := 0.0
		var c := 0.0
		var al := 0.0
		for i in n + cose:
			if i & 63 == 0:
				var w: float = TAU * maxf(20.0, K[0] + sin(TAU * K[3] * i / HZ) * K[4]) / HZ
				c = cos(w)
				al = sin(w) / (2.0 * ((K[5] if K.size() > 5 else 0.9) if K[2] == "bandpass" else 1.11))
			var x := randf() * 2.0 - 1.0
			var y: float
			if K[2] == "bandpass": y = (al * x - al * x2 + 2.0 * c * y1 - (1.0 - al) * y2) / (1.0 + al)
			else: y = ((1.0 - c) * (x * 0.5 + x1 + x2 * 0.5) + 2.0 * c * y1 - (1.0 - al) * y2) / (1.0 + al)
			x2 = x1
			x1 = x
			y2 = y1
			y1 = y
			b[i] = y * K[1]
		for i in cose: b[i] = b[i] * (i / float(cose)) + b[n + i] * (1.0 - i / float(cose))
		b.resize(n)
		if k == "horno" or k == "maquina":
			var f := roundf((41.0 if k == "horno" else 55.0) * n / HZ) / n
			for i in n: b[i] += (1.0 - 4.0 * absf(fposmod(f * i, 1.0) - 0.5)) * 0.35 * K[1]
		var r := cinta(b, true)
		_llega.call_deferred(k, r, listo))
