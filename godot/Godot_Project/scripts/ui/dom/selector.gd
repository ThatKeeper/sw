class_name Selector
extends RefCounted
## Selectores: «#menu .side h4:first-child», «.k-side:is(:hover, :focus)»... Una lista de compuestos, del último al primero.

static var _c := {}

static func lee(t: String) -> Array:
	if _c.has(t): return _c[t]
	var r := []
	for s in _parte(t, ","): r.append(_uno(s))
	_c[t] = r
	return r

static func _parte(t: String, sep: String) -> Array:
	var o := []
	var n := 0
	var c := ""
	for ch in t:
		if ch in "([": n += 1
		if ch in ")]": n -= 1
		if n == 0 and ch == sep:
			if c.strip_edges(): o.append(c.strip_edges())
			c = ""
		else: c += ch
	if c.strip_edges(): o.append(c.strip_edges())
	return o

static func _uno(t: String) -> Array:
	var p := []
	var c := ""
	var n := 0
	for ch in t:
		if ch in "([": n += 1
		if ch in ")]": n -= 1
		if n == 0 and ch in " >~+":
			if c: p.append(c)
			c = ""
			if ch != " ": p.append(ch)
		else: c += ch
	if c: p.append(c)
	var o := []
	var comb := ""
	for x in p:
		if x in [">", "~", "+"]:
			comb = x
			continue
		o.append([(comb if comb else " ") if o else "", _comp(x)])
		comb = ""
	var r := []
	for i in o.size(): r.push_front([o[i + 1][0] if i + 1 < o.size() else "", o[i][1]])
	return r

static func _comp(s: String) -> Dictionary:
	var o := {}
	var i := 0
	var pal := RegEx.create_from_string("^[\\w-]+")
	while i < s.length():
		var c := s[i]
		if c == "*": i += 1
		elif c == "[":
			var j := s.find("]", i)
			var q := s.substr(i + 1, j - i - 1).split("=")
			o.get_or_add("attr", []).append([q[0]] if q.size() < 2 else [q[0], q[1].trim_prefix("\"").trim_suffix("\"")])
			i = j + 1
		else:
			var g := c
			if c in "#.:": i += 1
			var m := pal.search(s.substr(i))
			if m == null: return { no = [[["", {}]]] } # mal escrito: no casa con nada
			var n := m.get_string()
			i += n.length()
			match g:
				"#": o.id = n
				".": o.get_or_add("cls", []).append(n)
				":":
					var arg := ""
					if i < s.length() and s[i] == "(":
						var q := 1
						var j := i + 1
						while q > 0:
							if s[j] == "(": q += 1
							if s[j] == ")": q -= 1
							j += 1
						arg = s.substr(i + 1, j - i - 2)
						i = j
					match n:
						"is", "where": o.get_or_add("is", []).append(lee(arg))
						"not": o.get_or_add("no", []).append_array(lee(arg))
						"has": o.get_or_add("has", []).append_array(lee(arg))
						_: o.get_or_add("pse", []).append("focus" if n == "focus-visible" else n)
				_: o.tag = n.to_lower()
	return o

static func casa_alguno(l: Array, e: El) -> bool:
	for s in l: if casa(s, 0, e): return true
	return false

static func casa(s: Array, i: int, e: El) -> bool:
	if not _simple(s[i][1], e): return false
	if i + 1 >= s.size(): return true
	# Cada compuesto guarda cómo se une con el de su derecha
	var comb: String = s[i + 1][0]
	match comb:
		">":
			var p := e.padre()
			return p != null and casa(s, i + 1, p)
		"+":
			var a := e._hermano(-1)
			return a != null and casa(s, i + 1, a)
		"~":
			var p := e.padre()
			if p == null: return false
			for h in p.children_:
				if h == e: return false
				if h.tag != "#" and casa(s, i + 1, h): return true
			return false
	var q := e.padre()
	while q:
		if casa(s, i + 1, q): return true
		q = q.padre()
	return false

static func _simple(c: Dictionary, e: El) -> bool:
	for k in c:
		var v = c[k]
		match k:
			"tag": if e.tag != v: return false
			"id": if e.attrs.get("id") != v: return false
			"cls": for x in v: if not e.classList.l.has(x): return false
			"attr":
				for a in v:
					var q = e.getAttribute(a[0])
					if q == null or (a.size() > 1 and q != a[1]): return false
			"pse":
				for x in v:
					match x:
						"hover": if not e in Dom.encima: return false
						"focus": if Dom.activeElement != e: return false
						"focus-within": if Dom.activeElement == null or not e.contains(Dom.activeElement): return false
						"active": if Dom.pulsado == null or not e.contains(Dom.pulsado): return false
						"checked": if not e.checked: return false
						"disabled": if not e.attrs.has("disabled"): return false
						"empty": if e.children_.size(): return false
						"first-child": if e._hermano(-1) != null: return false
						"last-child": if e._hermano(1) != null: return false
						_: return false
			"is":
				for l in v: if not casa_alguno(l, e): return false
			"no": if casa_alguno(v, e): return false
			"has":
				var hay := false
				for s in v:
					var r := []
					e._busca([s], r, true)
					if r: hay = true
				if not hay: return false
	return true
