class_name Sonido
extends RefCounted
static var from = null
static var ctx := false
static var quiet := false
static var heat = 0.0
static var theme = null
static var menu = null
static var step := 0
static var vol = 0.7
static var musicVol = 0.5
static var out = null
static var names: Array = []
static func init(): pass
static func buses(..._a: Array): pass
static func foe(_e, _ev = null, _a = null): pass
static func noise(..._a: Array): pass
static func place(_x, _y = null, _f = null, _a = null): if _f is Callable: _f.call()
static func play(_n, _a = null, _b = null): pass
static func scene(_n = null): pass
static func setVol(..._a: Array): pass
static func talk(_i, _t = null, _b = null): pass
static func tone(..._a: Array): pass
