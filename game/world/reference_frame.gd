# SPDX-License-Identifier: GPL-3.0-or-later
extends Node3D
## The reference frame of the style: the street by Sukhovii station in early
## autumn, at dawn or in a blackout. Built from blocks in code.

@export var night := false

# Palette (the app themes): Віск, Глина, Калина, Небо, Смерека, Льон, Жар.
const WAX := Color("e2d2b4")
const WAX_SHADE := Color("c8b08a")
const CLAY := Color("9c4524")
const CLAY_DARK := Color("6e3420")
const KALYNA := Color("b0202e")
const LEAF := Color("4f6b35")
const SKY := Color("3d5f94")
const HONEY := Color("e6c15a")
const LINEN := Color("f1e6d2")
const PANEL := Color("b3aa9e")
const ASPHALT := Color("7d7268")
const PAVEMENT := Color("a39584")
const PIPE := Color("e0b020")
const WOOD := Color("8a5a2b")
const GLASS := Color("6f7f90")
const WARM_LIGHT := Color("ffc46a")
const POPLAR_A := Color("6f7a3a")
const POPLAR_B := Color("b29a42")
const MALLOW := Color("d9567c")

var _solid := Blocks.new()
var _glow := Blocks.new()  # windows and bulbs that shine in the blackout
var _r := RandomNumberGenerator.new()


func _ready() -> void:
	_r.seed = 7
	_environment()
	_street()
	_station()
	_panelka()
	_kiosk()
	_poplars()
	_furniture()
	_van()
	_people()
	_distance()
	add_child(_solid.mesh(Blocks.vertex_material()))
	add_child(_glow.mesh(Blocks.vertex_material(night)))
	var cam := Camera3D.new()
	cam.fov = 62.0
	add_child(cam)
	cam.position = Vector3(-0.6, 1.65, 9.0)
	cam.look_at(Vector3(0.6, 9.0, -60.0))


func _environment() -> void:
	var sky_mat := ProceduralSkyMaterial.new()
	if night:
		sky_mat.sky_top_color = Color("070b18")
		sky_mat.sky_horizon_color = Color("223052")
		sky_mat.ground_horizon_color = Color("1b2440")
		sky_mat.ground_bottom_color = Color("0b0f1c")
	else:
		sky_mat.sky_top_color = Color("4a68aa")
		sky_mat.sky_horizon_color = Color("f4a06a")
		sky_mat.ground_horizon_color = Color("e8b090")
		sky_mat.ground_bottom_color = Color("7a6a60")
		sky_mat.sun_angle_max = 20.0
	sky_mat.sky_curve = 0.25
	var sky := Sky.new()
	sky.sky_material = sky_mat
	var env := Environment.new()
	env.background_mode = Environment.BG_SKY
	env.sky = sky
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.reflected_light_source = Environment.REFLECTION_SOURCE_DISABLED
	env.tonemap_mode = Environment.TONE_MAPPER_ACES
	env.fog_enabled = true
	env.glow_enabled = true
	# A touch more colour and contrast, like a painted frame.
	env.adjustment_enabled = true
	env.adjustment_saturation = 1.0 if night else 1.15
	env.adjustment_contrast = 1.0 if night else 1.15
	if night:
		env.ambient_light_color = Color("4a5a90")
		env.ambient_light_energy = 0.5
		env.fog_light_color = Color("1e2a48")
		env.fog_density = 0.012
		env.glow_intensity = 1.2
		env.glow_bloom = 0.1
	else:
		# Cool shadows against the warm sun: the contrast of a clear dawn.
		env.ambient_light_color = Color("b8a8b8")
		env.ambient_light_energy = 0.45
		env.fog_light_color = Color("f0a880")
		env.fog_density = 0.003
		env.fog_sun_scatter = 0.2
		env.fog_sky_affect = 0.25
		env.glow_intensity = 0.4
	var we := WorldEnvironment.new()
	we.environment = env
	add_child(we)

	var sun := DirectionalLight3D.new()
	sun.shadow_enabled = true
	if night:
		# A thin cold moonlight only, so shapes don't vanish completely.
		sun.light_color = Color("8fa4d8")
		sun.light_energy = 0.12
		sun.rotation_degrees = Vector3(-35, 150, 0)
	else:
		# Low dawn sun from the end of the street, a little to the right.
		sun.light_color = Color("ffb478")
		sun.light_energy = 1.8
		sun.rotation_degrees = Vector3(-20, 205, 0)
	add_child(sun)


func _street() -> void:
	_solid.box(Vector3(0, -0.1, -100), Vector3(400, 0.1, 400), Color("6b6058"))
	_solid.box(Vector3(0, -0.04, -100), Vector3(11, 0.05, 260), ASPHALT, 0.0, 0.0)
	_solid.box(Vector3(-7.5, 0.0, -100), Vector3(4, 0.14, 260), PAVEMENT, 0.0, 0.0)
	_solid.box(Vector3(8.0, 0.0, -100), Vector3(5, 0.14, 260), PAVEMENT, 0.0, 0.0)
	for x in [-5.55, 5.55]:
		_solid.box(Vector3(x, 0.0, -100), Vector3(0.25, 0.17, 260), Color("c2b6a6"), 0.0, 0.0)
	_solid.box(Vector3(-9.0, 0.0, -100), Vector3(1.0, 0.16, 260), Color("7d8a48"), 0.0, 0.0)
	# Puddles after the night rain hold a little sky.
	for p in [Vector3(-1.5, 0.02, 2.0), Vector3(1.2, 0.02, -4.0), Vector3(-0.4, 0.02, -11.0)]:
		_solid.box(p, Vector3(1.6, 0.02, 0.9), Color("7f8bb0") if not night else Color("2c3656"), 0.4, 0.0)


func _station() -> void:
	var yaw := deg_to_rad(-12.0)
	var b := Basis(Vector3.UP, yaw)
	var origin := Vector3(-18.0, 0, -8)
	var face := b * Vector3(1, 0, 0)
	var at := func(x: float, y: float, z: float) -> Vector3:
		return origin + b * Vector3(x, y, z)
	_solid.box(origin, Vector3(16, 8.5, 26), WAX, yaw, 0.12)
	_solid.box(at.call(0.15, 0, 0), Vector3(16.3, 0.9, 26.3), WAX_SHADE, yaw, 0.0)  # plinth
	_solid.box(at.call(0.2, 7.6, 0), Vector3(16.5, 0.35, 26.5), LINEN, yaw, 0.0)  # cornice
	_solid.box(at.call(0, 8.5, 0), Vector3(17, 0.5, 27), CLAY, yaw, 0.0)
	_solid.prism(at.call(0, 9.0, 0), 13.5, 4.0, 2.4, 4, CLAY_DARK, CLAY, PI / 4 + yaw)  # roof
	# The central bay rises above the roof with the name of the city.
	_solid.box(at.call(1.2, 0, 1.0), Vector3(14.6, 11.0, 7.0), WAX.lightened(0.04), yaw, 0.1)
	_solid.box(at.call(1.4, 10.6, 1.0), Vector3(14.8, 0.4, 7.2), LINEN, yaw, 0.0)
	_sign(at.call(8.56, 9.3, 1.0), face, "СУХОВІЙ", 1.25, Color("4a3328"))
	for i in 6:
		var z := -11.0 + i * 4.4
		if absf(z - 1.0) < 4.0:
			continue
		_arch_window(at.call(8.03, 3.5, z), face, night and i == 4, 1.8, 3.6)
		_solid.box(at.call(8.1, 0.9, z + 2.2), Vector3(0.25, 6.7, 0.5), WAX.lightened(0.06), yaw, 0.04)  # pilaster
	# A clock over the entrance, stopped or not, nobody is sure.
	var clock_at: Vector3 = at.call(8.62, 7.0, 1.0)
	_disc(_solid, clock_at, 0.8, face, Color("4a3328"))
	_disc(_solid, clock_at + face * 0.01, 0.7, face, LINEN)
	_solid.panel(clock_at + face * 0.02 + Vector3(0, 0.22, 0), 0.06, 0.45, face, Color("2b2420"))
	_solid.panel(clock_at + face * 0.02 + b * Vector3(0, 0, 0.15), 0.32, 0.05, face, Color("2b2420"))
	# Entrance: tall doors, a canopy, steps.
	_arch_window(at.call(8.53, 3.2, 1.0), face, night, 3.0, 4.6, Color("6a4a36"))
	_solid.box(at.call(9.2, 0, 1.0), Vector3(2.0, 0.3, 6.0), WAX_SHADE.lightened(0.1), yaw, 0.0)
	_solid.box(at.call(9.6, 0, 1.0), Vector3(2.0, 0.15, 7.0), WAX_SHADE.lightened(0.15), yaw, 0.0)
	# Flag on a short pole.
	var pole: Vector3 = at.call(8.4, 6.0, -3.0)
	_solid.box(pole, Vector3(0.08, 2.4, 0.08), Color("4a3a2c"), yaw, 0.0)
	_solid.panel(pole + b * Vector3(0.05, 2.05, -0.8), 1.5, 0.5, face, SKY, SKY.lightened(0.15))
	_solid.panel(pole + b * Vector3(0.05, 1.55, -0.8), 1.5, 0.5, face, HONEY, HONEY.lightened(0.1))
	# Sandbags against the wall.
	for row in 3:
		for k in 5 - row:
			var sb: Vector3 = at.call(8.6, row * 0.32, 5.2 + k * 0.9 + row * 0.45)
			_solid.box(sb, Vector3(0.7, 0.32, 0.85), Color("cdbf9e").darkened(_r.randf() * 0.1), yaw + _r.randf_range(-0.12, 0.12), 0.08)


## A window with a light frame, an arched top and glass that holds the sky.
func _arch_window(center: Vector3, face: Vector3, lit: bool, w: float, h: float, frame := LINEN) -> void:
	var glass_low := WARM_LIGHT if lit else GLASS.darkened(0.25)
	var glass_top := WARM_LIGHT.lightened(0.2) if lit else GLASS.lightened(0.25)
	var into := (_glow if lit else _solid)
	_solid.panel(center, w + 0.3, h + 0.3, face, frame.darkened(0.08), frame)
	_fan(_solid, center + Vector3(0, h / 2.0, 0), (w + 0.3) / 2.0, face, frame)
	into.panel(center + face * 0.01, w, h, face, glass_low, glass_top)
	_fan(into, center + face * 0.01 + Vector3(0, h / 2.0, 0), w / 2.0, face, glass_top)
	_solid.panel(center + face * 0.02, 0.08, h, face, frame)
	_solid.panel(center + face * 0.02 + Vector3(0, h * 0.15, 0), w, 0.08, face, frame)


## A full disc standing on a wall (a clock face).
func _disc(into: Blocks, c: Vector3, r: float, face: Vector3, col: Color) -> void:
	_fan(into, c, r, face, col)
	_fan_down(into, c, r, face, col)


func _fan_down(into: Blocks, base: Vector3, r: float, face: Vector3, col: Color) -> void:
	var side := Vector3.UP.cross(face).normalized()
	for i in 8:
		var a0 := PI + PI * i / 8.0
		var a1 := PI + PI * (i + 1) / 8.0
		into.tri(base, base + side * cos(a0) * r + Vector3.UP * sin(a0) * r, base + side * cos(a1) * r + Vector3.UP * sin(a1) * r, col, col, col, base - face)


## A half disc standing on a wall: the arch over a window.
func _fan(into: Blocks, base: Vector3, r: float, face: Vector3, col: Color) -> void:
	var side := Vector3.UP.cross(face).normalized()
	var steps := 8
	for i in steps:
		var a0 := PI * i / steps
		var a1 := PI * (i + 1) / steps
		var p0 := base + side * cos(a0) * r + Vector3.UP * sin(a0) * r
		var p1 := base + side * cos(a1) * r + Vector3.UP * sin(a1) * r
		into.tri(base, p0, p1, col, col, col, base - face)


func _panelka() -> void:
	var x := 9.5
	_solid.box(Vector3(x + 7, 0, -26), Vector3(14, 15.5, 36), PANEL, 0.0, 0.12)
	_solid.box(Vector3(x + 6.9, 0, -26), Vector3(14.3, 1.0, 36.3), Color("a39a8c"), 0.0, 0.0)
	_solid.box(Vector3(x + 7, 15.5, -26), Vector3(14.4, 0.4, 36.4), Color("a9a296"), 0.0, 0.0)
	var face := Vector3(-1, 0, 0)
	var wall := Vector3(x - 0.01, 0, 0)
	# Panel seams, floor by floor.
	for f in range(1, 5):
		_solid.panel(wall + Vector3(0, 0.95 + f * 2.9, -26), 36, 0.06, face, PANEL.darkened(0.12))
	var lit_ones := [Vector2i(1, 1), Vector2i(3, 4), Vector2i(4, 2), Vector2i(2, 6), Vector2i(0, 5)]
	for floor_i in 5:
		for k in 7:
			var z := -11.5 - k * 4.4
			var y := 2.3 + floor_i * 2.9
			if k in [1, 2] and floor_i in [2, 3]:
				continue  # the mural lives here
			var lit := night and Vector2i(floor_i, k) in lit_ones
			var boarded := Vector2i(floor_i, k) in [Vector2i(0, 4), Vector2i(3, 0)]
			var c := wall + Vector3(0, y, z)
			_solid.panel(c, 1.75, 1.6, face, LINEN.darkened(0.05), LINEN)
			if boarded:
				_solid.panel(c + face * 0.01, 1.5, 1.35, face, Color("b8874a"), Color("c99a58"))
			else:
				(_glow if lit else _solid).panel(c + face * 0.01, 1.5, 1.35, face,
						WARM_LIGHT if lit else GLASS.darkened(0.2), WARM_LIGHT.lightened(0.2) if lit else GLASS.lightened(0.3))
				_solid.panel(c + face * 0.02, 0.07, 1.35, face, LINEN)
			# Glazed balconies on every other stack, each one different.
			if k % 2 == 0 and floor_i > 0:
				var bal := Color("d8d2c6") if (k + floor_i) % 3 else Color("b9c7c9")
				_solid.box(c + Vector3(-0.6, -1.25, 2.2), Vector3(1.2, 1.1, 2.6), bal, 0.0, 0.06)
	_mural(wall + Vector3(-0.02, 9.0, -17.0), face)
	# The yellow gas pipe runs along the wall and drops into the ground.
	_solid.box(Vector3(x - 0.35, 2.7, -24), Vector3(0.16, 0.16, 32), PIPE, 0.0, 0.0)
	for z in [-9.0, -21.0, -33.0]:
		_solid.box(Vector3(x - 0.35, 0, z), Vector3(0.16, 2.78, 0.16), PIPE, 0.0, 0.0)
	# Shelter entrance: a canopy, the door, the sign. It glows at night.
	var door := wall + Vector3(-0.02, 1.1, -14.5)
	_solid.box(Vector3(x - 0.9, 2.5, -14.5), Vector3(1.8, 0.15, 2.6), Color("8f877b"), 0.0, 0.0)
	(_glow if night else _solid).panel(door, 1.3, 2.1, face, WARM_LIGHT if night else Color("5c4f46"))
	_solid.panel(door + Vector3(-0.01, 1.85, 0), 2.2, 0.5, face, LINEN)
	_sign(door + Vector3(-0.04, 1.85, 0), face, "Укриття →", 0.32, Color("2b2420"))
	if night:
		_lamp(door + Vector3(-1.5, 0.3, 0), 3.0, 6.0)

func _mural(center: Vector3, face: Vector3) -> void:
	# Petrykivka, flat petals around a honey heart.
	for i in 8:
		var a := TAU * i / 8.0
		var dir := Vector3(0, sin(a), cos(a))
		_solid.panel(center + dir * 1.15, 0.9, 0.9, face, KALYNA if i % 2 == 0 else Color("d35a3a"))
	_solid.panel(center + face * 0.01, 1.1, 1.1, face, HONEY)
	for d in [Vector3(0, -2.0, -1.4), Vector3(0, -2.3, 1.2), Vector3(0, -2.9, 0.0)]:
		_solid.panel(center + d, 0.7, 1.0, face, LEAF)


func _kiosk() -> void:
	var base := Vector3(6.4, 0.14, 0.5)
	var yaw := deg_to_rad(14.0)
	_solid.box(base, Vector3(3.2, 2.9, 4.2), WOOD, yaw, 0.1)
	_solid.box(base + Vector3(-0.2, 2.9, 0), Vector3(4.2, 0.35, 5.2), Color("5a2e1e"), yaw, 0.0)
	var face := Basis(Vector3.UP, yaw) * Vector3(-1, 0, 0)
	var win := base + face * 1.62 + Vector3(0, 1.55, 0)
	(_glow if night else _solid).panel(win, 2.8, 1.3, face, WARM_LIGHT if night else Color("c99a62"))
	_solid.panel(base + Vector3(0, 3.7, 0) + face * 1.2, 2.2, 0.9, face, LINEN)
	_sign(base + Vector3(0, 3.7, 0) + face * 1.23, face, "Кава", 0.6, Color("2b2420"))
	# A garland along the roof edge.
	for i in 12:
		var t := i / 11.0
		var p := base + face * 2.05 + Vector3(0, 2.82 - 0.12 * sin(t * PI * 3.0), -2.4 + t * 4.8)
		_glow.ball(p, 0.06, Color("ffd27a"), 5)
	if night:
		_lamp(win + face * 1.0, 3.5, 7.0)
		_lamp(base + face * 2.2 + Vector3(0, 2.6, 0), 1.2, 4.0)
	# Mallows and the generator: tenderness next to the war. A few tall stems,
	# broad leaves low down, flat flowers turned to the street.
	for i in 5:
		var p := base + face * 2.35 + Vector3(_r.randf_range(-0.15, 0.15), 0, -1.6 + i * 0.75)
		var h := _r.randf_range(1.5, 2.1)
		_solid.prism(p, 0.025, 0.015, h, 4, LEAF.darkened(0.1))
		for k in 2:
			_solid.panel(p + Vector3(0, 0.25 + k * 0.25, 0.12 * (1 - 2 * k)) + face * 0.05, 0.4, 0.3, face, LEAF.darkened(0.15), LEAF)
		for k in 3:
			var y := h * (0.55 + k * 0.17)
			_flower(p + Vector3(0, y, 0.06 * (1 if k % 2 else -1)) + face * 0.04, face, 0.19 - k * 0.03, MALLOW.darkened(k * 0.06))
	# Kiosk details: a striped awning, a chalkboard, a dish on the roof.
	for i in 8:
		var stripe := KALYNA if i % 2 == 0 else LINEN
		var z := -1.75 + i * 0.5
		_solid.quad(base + face * 1.62 + Vector3(0, 2.45, z - 0.25), base + face * 1.62 + Vector3(0, 2.45, z + 0.25),
				base + face * 2.3 + Vector3(0, 2.05, z + 0.25), base + face * 2.3 + Vector3(0, 2.05, z - 0.25),
				stripe.darkened(0.1), base + Vector3(0, 4, 0), stripe)
	var board := base + face * 3.2 + Vector3(0, 0.0, 1.9)
	_solid.box(board, Vector3(0.08, 0.95, 0.6), Color("2e2a28"), deg_to_rad(14.0), 0.0)
	_sign(board + Vector3(0, 0.7, 0) + face * 0.05, face, "Кава · Чай", 0.11, Color("f1e6d2"))
	_solid.prism(base + Vector3(0.6, 3.25, -1.2), 0.03, 0.03, 0.5, 4, Color("4a4440"))
	_solid.prism(base + Vector3(0.6, 3.75, -1.2), 0.0, 0.32, 0.12, 8, Color("e8e4dc"), Color("f4f0e8"))
	_solid.box(Vector3(3.7, 0.14, 5.9), Vector3(0.9, 0.7, 0.6), Color("d9a520"), 0.3, 0.1)
	_solid.box(Vector3(3.7, 0.84, 5.9), Vector3(0.6, 0.06, 0.4), Color("3a3430"), 0.3, 0.0)


## A flat flower facing the street: five petals around a pale heart.
func _flower(center: Vector3, face: Vector3, r: float, col: Color) -> void:
	var side := Vector3.UP.cross(face).normalized()
	var heart := Color("f6e2c8")
	for i in 5:
		var a0 := TAU * i / 5.0
		var a1 := TAU * (i + 1) / 5.0
		var p0 := center + side * cos(a0) * r + Vector3.UP * sin(a0) * r
		var p1 := center + side * cos(a1) * r + Vector3.UP * sin(a1) * r
		_solid.tri(center, p0, p1, heart, col, col.lightened(0.12), center - face)


func _furniture() -> void:
	# Concrete lamp posts down both sides, wires slung between them.
	var tops: Array[Vector3] = []
	for side in [-1.0, 1.0]:
		var prev := Vector3.ZERO
		for i in 7:
			var at := Vector3(side * 5.9, 0.14, -4.0 - i * 13.0)
			_solid.prism(at, 0.14, 0.09, 8.0, 4, Color("a8a196"), Color("b8b2a8"))
			var top := at + Vector3(0, 7.6, 0)
			_solid.box(top + Vector3(-side * 0.7, 0, 0), Vector3(1.4, 0.08, 0.08), Color("8a857c"), 0.0, 0.0)
			_solid.box(top + Vector3(-side * 1.35, -0.18, 0), Vector3(0.45, 0.14, 0.22), Color("5a5650"), 0.0, 0.0)
			if i > 0:
				_wire(prev + Vector3(0, -0.4, 0), top + Vector3(0, -0.4, 0))
			prev = top
			tops.append(top)
	# Benches and a bin by the station.
	for z in [-0.5, -12.0]:
		var b := Vector3(-7.0, 0.14, z)
		_solid.box(b + Vector3(0, 0.42, 0), Vector3(0.45, 0.06, 1.8), Color("8a5a2b"), 0.0, 0.05)
		_solid.box(b + Vector3(-0.2, 0.5, 0), Vector3(0.06, 0.4, 1.8), Color("8a5a2b"), 0.0, 0.05)
		for dz in [-0.8, 0.8]:
			_solid.box(b + Vector3(0, 0, dz), Vector3(0.4, 0.42, 0.06), Color("3a3836"), 0.0, 0.0)
	_solid.prism(Vector3(-6.6, 0.14, 1.6), 0.22, 0.25, 0.75, 6, Color("4a6a4a"))
	# A post with notices: lost dogs, a room to rent, help needed.
	var post := Vector3(6.1, 0.14, -9.5)
	_solid.prism(post, 0.16, 0.16, 3.0, 6, Color("9a948a"))
	for i in 9:
		var y := 1.2 + (i / 3) * 0.32
		var a := TAU * (i % 3) / 6.0 + 2.6
		var n := Vector3(cos(a), 0, sin(a))
		var paper: Color = [Color("f4f0e6"), Color("f2e6a0"), Color("e8eef4"), Color("f6d8d0")][i % 4]
		_solid.panel(post + Vector3(0, y, 0) + n * 0.17, 0.2, 0.26, n, paper)
	# A zebra crossing and manhole covers.
	for i in 6:
		_solid.box(Vector3(-4.0 + i * 1.6, -0.01, -1.5), Vector3(0.7, 0.04, 2.2), Color("c4beb4"), 0.0, 0.0)
	for p in [Vector3(2.4, -0.01, -6.0), Vector3(-2.0, -0.01, -19.0)]:
		_solid.prism(p, 0.35, 0.35, 0.035, 8, Color("5a524c"))


func _wire(a: Vector3, b: Vector3) -> void:
	# Sagging in three straight runs.
	var mid := (a + b) / 2.0 + Vector3(0, -0.45, 0)
	for pair in [[a, a.lerp(mid, 0.6) - Vector3(0, 0.12, 0)], [a.lerp(mid, 0.6) - Vector3(0, 0.12, 0), b.lerp(mid, 0.6) - Vector3(0, 0.12, 0)], [b.lerp(mid, 0.6) - Vector3(0, 0.12, 0), b]]:
		var p0: Vector3 = pair[0]
		var p1: Vector3 = pair[1]
		var d := p1 - p0
		var c := (p0 + p1) / 2.0
		var n := Vector3(1, 0, 0) if absf(d.x) < absf(d.z) else Vector3(0, 0, 1)
		var w := d.cross(n).normalized() * 0.02
		_solid.quad(p0 - w, p1 - w, p1 + w, p0 + w, Color("2a2624"), c + Vector3(0, 0, 0.001) - n * 0.01)
		_solid.quad(p0 - w, p1 - w, p1 + w, p0 + w, Color("2a2624"), c + n * 0.01)


func _poplars() -> void:
	for spot in [Vector3(-6.2, 0, -16), Vector3(-6.0, 0, -28), Vector3(-6.4, 0, -42), Vector3(-6.0, 0, -58),
			Vector3(7.0, 0, -50), Vector3(7.4, 0, -64), Vector3(6.6, 0, -80), Vector3(-6.4, 0, -76)]:
		_poplar(spot, _r.randf_range(13.0, 17.0))
	for spot in [Vector3(-8.0, 0, -30), Vector3(8.3, 0, -44), Vector3(-8.0, 0, -50)]:
		_chestnut(spot, _r.randf_range(6.5, 8.0))
	_kalyna(Vector3(-4.3, 0.14, 4.0))


func _poplar(at: Vector3, h: float) -> void:
	_solid.prism(at, 0.2, 0.12, h * 0.3, 5, Color("4a3a2c"))
	var turn := _r.randf() * TAU
	var autumn := POPLAR_A.lerp(POPLAR_B, _r.randf_range(0.3, 1.0))
	# Stacked faceted cones: a narrow flame of leaves, yellowing from the top.
	_solid.prism(at + Vector3(0, h * 0.16, 0), 0.5, 1.4, h * 0.3, 7, POPLAR_A.darkened(0.12), autumn, turn)
	_solid.prism(at + Vector3(0, h * 0.46, 0), 1.4, 0.0, h * 0.56, 7, autumn, autumn.lightened(0.22), turn)
	_solid.prism(at + Vector3(0, h * 0.16, 0), 0.5, 0.0, 0.01, 7, POPLAR_A.darkened(0.25), POPLAR_A, turn)
	_leaves(at, 2.5)


## A chestnut: a short trunk and a round crown of a few faceted lumps.
func _chestnut(at: Vector3, h: float) -> void:
	_solid.prism(at, 0.28, 0.18, h * 0.55, 6, Color("4a3a2c"))
	var gold := Color("c98f2e")
	for i in 6:
		var off := Vector3(_r.randf_range(-1.4, 1.4), h * 0.6 + _r.randf_range(0.0, 1.8), _r.randf_range(-1.4, 1.4))
		var col := gold.lerp(Color("8a8a3a"), _r.randf_range(0.0, 0.5))
		_solid.ball(at + off, _r.randf_range(1.2, 1.9), col, 7)
	_leaves(at, 3.5)


## Fallen leaves on the ground around a tree.
func _leaves(at: Vector3, spread: float) -> void:
	for i in 14:
		var p := at + Vector3(_r.randf_range(-spread, spread), 0.16, _r.randf_range(-spread, spread))
		var c := Color("d9a53a").lerp(Color("b5642a"), _r.randf())
		_solid.box(p, Vector3(0.14, 0.01, 0.1), c, _r.randf() * TAU, 0.0)

func _kalyna(at: Vector3) -> void:
	# A viburnum bush in the corner of the frame: leafy lumps and hanging
	# clusters of berries.
	for i in 3:
		_solid.prism(at + Vector3(_r.randf_range(-0.4, 0.4), 0, _r.randf_range(-0.3, 0.3)), 0.05, 0.03, 1.4, 4, Color("4a3a2c"))
	for i in 8:
		var p := at + Vector3(_r.randf_range(-0.9, 0.9), _r.randf_range(1.1, 2.3), _r.randf_range(-0.6, 0.4))
		_solid.ball(p, _r.randf_range(0.32, 0.48), LEAF.lerp(Color("6f8a3e"), _r.randf() * 0.6), 8)
	# Heavy clusters hang on the side facing the street.
	for i in 9:
		var c := at + Vector3(_r.randf_range(0.0, 1.1), _r.randf_range(1.0, 2.0), _r.randf_range(-0.2, 0.7))
		for k in 7:
			var off := Vector3((k % 3) * 0.11 - 0.11, -(k / 3) * 0.1, 0.0)
			_solid.ball(c + off + Vector3(0.42, 0, 0.3), 0.075, KALYNA.lightened(_r.randf() * 0.18), 6)


func _van() -> void:
	var at := Vector3(3.0, 0, -15.0)
	_solid.box(at + Vector3(0, 0.45, 0.6), Vector3(2.0, 2.0, 4.0), Color("ece7df"), 0.0, 0.06)
	_solid.box(at + Vector3(0, 0.45, -2.0), Vector3(2.0, 1.3, 1.4), Color("e4ded6"), 0.0, 0.06)
	_solid.panel(at + Vector3(0, 1.45, -2.71), 1.7, 0.6, Vector3(0, 0, -1), GLASS)
	_solid.panel(at + Vector3(-1.01, 1.9, 1.0), 2.6, 0.12, Vector3(-1, 0, 0), Color("3f6b3a"))
	for w in [Vector3(-1.0, 0, -1.6), Vector3(1.0, 0, -1.6), Vector3(-1.0, 0, 1.8), Vector3(1.0, 0, 1.8)]:
		_solid.box(at + w, Vector3(0.3, 0.7, 0.7), Color("2a2624"), 0.0, 0.0)


func _people() -> void:
	_person(Vector3(-6.2, 0.14, -2.0), PI / 2, Color("5e5a3c"), Color("3b3a36"), true)
	_person(Vector3(-5.4, 0.14, -3.2), -PI / 2, Color("7a2e3a"), Color("2e2c30"))
	_person(Vector3(-0.6, 0, -4.0), PI, Color("3e3c3a"), Color("2e2c2a"))
	_person(Vector3(1.6, 0, -12.4), PI * 0.6, Color("5a5a3e"), Color("34302c"), false, Color("d8d040"))
	_person(Vector3(2.4, 0, -11.4), -PI * 0.6, Color("4a3c38"), Color("2c2a28"))
	_person(Vector3(-0.2, 0, -24.0), PI, Color("3a3a40"), Color("2a2a2c"), false, Color(0, 0, 0, 0), night)
	_person(Vector3(6.6, 0.14, 0.9), -PI / 2, Color("6b4a3a"), Color("2e2a28"))
	_dog(Vector3(0.4, 0, -9.0), PI * 0.35)


func _person(at: Vector3, yaw: float, coat: Color, legs: Color, sitting := false, vest := Color(0, 0, 0, 0), torch := false) -> void:
	var b := Basis(Vector3.UP, yaw)
	var hip := 0.48 if sitting else 0.86
	if sitting:
		_solid.box(at, Vector3(1.6, 0.44, 0.5), Color("8a7a66"), yaw, 0.05)
		for s in [-0.12, 0.12]:
			_solid.box(at + b * Vector3(s, hip - 0.08, 0.25), Vector3(0.17, 0.17, 0.5), legs, yaw, 0.0)
			_solid.box(at + b * Vector3(s, 0, 0.48), Vector3(0.15, hip - 0.05, 0.16), legs, yaw, 0.0)
	else:
		for s in [-0.11, 0.11]:
			_solid.prism(at + b * Vector3(s, 0, 0), 0.085, 0.1, hip, 5, legs, legs.lightened(0.05), yaw)
			_solid.box(at + b * Vector3(s, 0, 0.05), Vector3(0.14, 0.09, 0.27), Color("2a2420"), yaw, 0.0)
	# Torso widening to the shoulders, arms hanging, a neck and a head.
	_solid.prism(at + Vector3(0, hip - 0.05, 0), 0.2, 0.25, 0.62, 7, coat, coat.lightened(0.1), yaw)
	_solid.prism(at + Vector3(0, hip + 0.57, 0), 0.25, 0.1, 0.1, 7, coat.lightened(0.1), coat.lightened(0.1), yaw)
	for s in [-0.29, 0.29]:
		_solid.prism(at + b * Vector3(s, hip + 0.02, 0.02), 0.06, 0.075, 0.6, 5, coat.darkened(0.06), coat, yaw)
		_solid.ball(at + b * Vector3(s, hip + 0.0, 0.03), 0.055, Color("c89f80"), 5)
	if vest.a > 0.0:
		_solid.prism(at + Vector3(0, hip + 0.12, 0), 0.225, 0.26, 0.42, 7, vest, vest.lightened(0.1), yaw)
	_solid.prism(at + Vector3(0, hip + 0.66, 0), 0.06, 0.06, 0.08, 5, Color("c89f80"))
	_solid.ball(at + Vector3(0, hip + 0.85, 0), 0.12, Color("d0a888"), 7)
	_solid.prism(at + Vector3(0, hip + 0.87, 0), 0.13, 0.08, 0.14, 7, Color("3a302a"), Color("4a3e36"))
	if torch:
		var light := SpotLight3D.new()
		light.light_color = Color("ffe2a8")
		light.light_energy = 6.0
		light.spot_range = 14.0
		light.spot_angle = 18.0
		light.position = at + b * Vector3(0.25, 1.15, 0.2)
		add_child(light)
		light.look_at(at + b * Vector3(1.5, 0, 6.0))
		_glow.ball(light.position, 0.05, Color("fff2c8"), 5)

func _dog(at: Vector3, yaw: float) -> void:
	var b := Basis(Vector3.UP, yaw)
	var fur := Color("9a6a3a")
	_solid.box(at + Vector3(0, 0.32, 0), Vector3(0.28, 0.28, 0.75), fur, yaw, 0.1)
	_solid.box(at + b * Vector3(0, 0.5, 0.42), Vector3(0.22, 0.22, 0.28), fur.darkened(0.1), yaw, 0.1)
	_solid.box(at + b * Vector3(0, 0.45, 0.6), Vector3(0.12, 0.1, 0.16), Color("3a2a1e"), yaw, 0.0)
	for p in [Vector3(-0.09, 0, 0.27), Vector3(0.09, 0, 0.27), Vector3(-0.09, 0, -0.27), Vector3(0.09, 0, -0.27)]:
		_solid.box(at + b * p, Vector3(0.07, 0.33, 0.07), fur.darkened(0.25), yaw, 0.0)
	_solid.box(at + b * Vector3(0, 0.48, -0.42), Vector3(0.06, 0.06, 0.3), fur, yaw + 0.3, 0.0)


func _distance() -> void:
	# Hills, a factory chimney and roofs, eaten by fog.
	_solid.prism(Vector3(30, 0, -230), 70, 0, 38, 5, Color("8a7a7e"))
	_solid.prism(Vector3(-60, 0, -260), 90, 0, 30, 5, Color("8a7f86"))
	_solid.prism(Vector3(12, 0, -170), 1.6, 1.2, 46, 6, Color("8f7a72"))
	_solid.box(Vector3(-4, 0, -160), Vector3(30, 9, 12), Color("9a8a84"))
	_solid.box(Vector3(26, 0, -150), Vector3(20, 14, 10), Color("958781"))


func _sign(at: Vector3, face: Vector3, text: String, size: float, col: Color) -> void:
	var l := Label3D.new()
	l.text = text
	l.pixel_size = size / 64.0
	l.font_size = 64
	l.modulate = col if not night else col.lerp(Color("1e2a48"), 0.45)
	l.outline_size = 0
	l.shaded = true
	l.double_sided = false
	add_child(l)
	l.position = at + face * 0.03
	l.look_at(at - face, Vector3.UP)


func _lamp(at: Vector3, energy: float, reach: float) -> void:
	var o := OmniLight3D.new()
	o.light_color = Color("ffc070")
	o.light_energy = energy
	o.omni_range = reach
	o.position = at
	add_child(o)
