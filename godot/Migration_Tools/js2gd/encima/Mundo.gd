static func at(c = null, r = null):
	if c < 0 or c >= MWorld.MW or r < 0 or r >= MWorld.MH: return Salas.outside(room, c, r)
	return grid[int(r) * int(MWorld.MW) + int(c)]

static func solid(c = null, r = null):
	return MWorld.SOLID[at(c, r)]
