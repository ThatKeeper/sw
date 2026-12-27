class_name Evento
extends RefCounted
## Algo que ha pasado: una tecla, un clic, un dedo.

var type := ""
var target = null
var currentTarget = null
var relatedTarget = null
var bubbles := false
var cancelable := true
var defaultPrevented := false
var parado := false
var isTrusted := false
var code := ""
var key := ""
var repeat := false
var ctrlKey := false
var shiftKey := false
var altKey := false
var metaKey := false
var button := 0
var buttons := 0
var clientX := 0.0
var clientY := 0.0
var movementX := 0.0
var movementY := 0.0
var deltaX := 0.0
var deltaY := 0.0
var pointerId := 0
var pointerType := "mouse"
var touches: Array = []
var changedTouches: Array = []
var timeStamp := 0.0
var detail = null

func _init(t: String = "", o = null) -> void:
	type = t
	timeStamp = JS.ahora()
	if o is Dictionary: for k in o: set(k, o[k])
func preventDefault() -> void: defaultPrevented = true
func stopPropagation() -> void: parado = true
func stopImmediatePropagation() -> void: parado = true
