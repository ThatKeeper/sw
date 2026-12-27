class_name Nube
extends RefCounted
## Cuenta en línea. En esta edición las partidas viven solo en el equipo y nada depende de la red:
## la portada no enseña «Entrar en el registro» mientras «proveedor» esté vacío. Quien quiera conectar un servicio
## (Steam Cloud, Play Juegos, iCloud o el servidor de la versión web) solo tiene que dar un objeto con sube(n, texto) y baja(n).

static var proveedor = null
static var name = null
static var view := "mirando"
static var tail: String:
	get: return "@" + String(name).to_lower() if name else ""

static func boot(): Perfil.load()
static func start(): pass
static func open(): pass
static func focus(): pass
static func tick(): pass
static func back(): pass
static func touch(n):
	if proveedor and n != null: proveedor.sube(n, Almacen.lee(Perfil.KEY if JS.eq(n, 0) else Campana.key(n)))
static func gone(_n): pass
static func uid() -> String: return String.num_int64(randi(), 36) + String.num_int64(int(Time.get_unix_time_from_system() * 1000), 36)
