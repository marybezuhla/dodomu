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
const PANEL := Color("c9c3b8")
const ASPHALT := Color("7d7268")
const PAVEMENT := Color("a39584")
const PIPE := Color("e0b020")
const WOOD := Color("8a5a2b")
const GLASS := Color("6f7f90")
const WARM_LIGHT := Color("ffc46a")
const POPLAR_A := Color("6f7a3a")
const POPLAR_B := Color("b29a42")
const MALLOW := Color("e07a95")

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
		sky_mat.sky_horizon_color = Color("f0a07e")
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
	if night:
		env.ambient_light_color = Color("3a4a78")
		env.ambient_light_energy = 0.35
		env.fog_light_color = Color("1e2a48")
		env.fog_density = 0.012
		env.glow_intensity = 1.2
		env.glow_bloom = 0.1
	else:
		# Cool shadows against the warm sun: the contrast of a clear dawn.
		env.ambient_light_color = Color("b9b4d0")
		env.ambient_light_energy = 0.6
		env.fog_light_color = Color("e9b296")
		env.fog_density = 0.004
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
		sun.light_color = Color("ffc89a")
		sun.light_energy = 1.5
		sun.rotation_degrees = Vector3(-12, 160, 0)
	add_child(sun)


func _street() -> void:
	_solid.box(Vector3(0, -0.1, -100), Vector3(400, 0.1, 400), Color("6b6058"))
	_solid.box(Vector3(0, -0.04, -100), Vector3(11, 0.05, 260), ASPHALT, 0.0, 0.0)
	_solid.box(Vector3(-7.5, 0.0, -100), Vector3(4, 0.14, 260), PAVEMENT, 0.0, 0.0)
	_solid.box(Vector3(8.0, 0.0, -100), Vector3(5, 0.14, 260), PAVEMENT, 0.0, 0.0)
	# Puddles after the night rain hold a little sky.
	for p in [Vector3(-1.5, 0.02, 2.0), Vector3(1.2, 0.02, -4.0), Vector3(-0.4, 0.02, -11.0)]:
		_solid.box(p, Vector3(1.6, 0.02, 0.9), Color("8c9cc4") if not night else Color("2c3656"), 0.4, 0.0)


func _station() -> void:
	var yaw := deg_to_rad(-12.0)
	var b := Basis(Vector3.UP, yaw)
	var origin := Vector3(-15.5, 0, -6)
	_solid.box(origin, Vector3(16, 8.5, 26), WAX, yaw, 0.1)
	_solid.box(origin + b * Vector3(0, 8.5, 0), Vector3(17, 0.6, 27), CLAY, yaw, 0.0)
	_solid.box(origin + b * Vector3(1.5, 9.1, -4), Vector3(13, 1.6, 10), WAX_SHADE, yaw, 0.1)
	var face := b * Vector3(1, 0, 0)
	var front := origin + face * 8.05
	# Tall arched windows, one lit by a generator in the blackout.
	for i in 5:
		var z := -10.0 + i * 5.0
		var c := front + b * Vector3(0, 3.6, z)
		var lit := night and i == 2
		(_glow if lit else _solid).panel(c, 2.2, 4.4, face, WARM_LIGHT if lit else Color("5c4e46"))
		_solid.panel(c + face * 0.01 + Vector3(0, 2.4, 0), 1.6, 0.5, face, Color("4e423b"))
	_sign(front + b * Vector3(0.05, 7.4, 0) , face, "СУХОВІЙ", 1.6, Color("3a2e28"))
	# Flag on a short pole.
	var pole := front + b * Vector3(0.6, 4.6, -6)
	_solid.prism(pole, 0.05, 0.05, 2.2, 4, Color("4a3a2c"))
	_solid.panel(pole + b * Vector3(0.05, 1.85, -0.75), 1.4, 0.5, face, SKY)
	_solid.panel(pole + b * Vector3(0.05, 1.35, -0.75), 1.4, 0.5, face, HONEY)
	# Sandbags against the wall.
	for row in 3:
		for k in 5 - row:
			var sb := front + b * Vector3(0.5, row * 0.32, 4.0 + k * 0.9 + row * 0.45)
			_solid.box(sb, Vector3(0.7, 0.32, 0.85), Color("cbbfa3").darkened(_r.randf() * 0.08), yaw + _r.randf_range(-0.1, 0.1), 0.06)


func _panelka() -> void:
	var x := 9.5
	_solid.box(Vector3(x + 7, 0, -26), Vector3(14, 15.5, 36), PANEL, 0.0, 0.1)
	_solid.box(Vector3(x + 7, 15.5, -26), Vector3(14.4, 0.4, 36.4), Color("a9a296"), 0.0, 0.0)
	var face := Vector3(-1, 0, 0)
	var wall := Vector3(x - 0.01, 0, 0)
	var lit_ones := [Vector2i(1, 1), Vector2i(3, 4), Vector2i(4, 2), Vector2i(2, 6)]
	for floor_i in 5:
		for k in 7:
			var z := -11.5 - k * 4.4
			var y := 2.0 + floor_i * 2.9
			if k in [1, 2] and floor_i in [2, 3]:
				continue  # the mural lives here
			var lit := night and Vector2i(floor_i, k) in lit_ones
			var boarded := Vector2i(floor_i, k) in [Vector2i(0, 4), Vector2i(3, 0)]
			var col := WARM_LIGHT if lit else (Color("b8874a") if boarded else GLASS)
			(_glow if lit else _solid).panel(wall + Vector3(0, y, z), 1.6, 1.6, face, col, col.lightened(0.12) if not lit else Color(0, 0, 0, 0))
	_mural(wall + Vector3(-0.02, 8.6, -17.0), face)
	# The yellow gas pipe runs along the wall and drops into the ground.
	_solid.box(Vector3(x - 0.35, 2.6, -24), Vector3(0.16, 0.16, 32), PIPE, 0.0, 0.0)
	for z in [-9.0, -21.0]:
		_solid.box(Vector3(x - 0.35, 0, z), Vector3(0.16, 2.68, 0.16), PIPE, 0.0, 0.0)
	_solid.box(Vector3(x - 0.35, 2.6, -8.6), Vector3(0.16, 0.16, 0.9), PIPE, 0.0, 0.0)
	# Shelter door with its sign; it glows at night.
	var door := wall + Vector3(-0.02, 1.1, -14.5)
	(_glow if night else _solid).panel(door, 1.4, 2.2, face, WARM_LIGHT if night else Color("4c4540"))
	_solid.panel(door + Vector3(-0.01, 1.7, 0), 2.2, 0.5, face, LINEN)
	_sign(door + Vector3(-0.04, 1.7, 0), face, "Укриття →", 0.32, Color("2b2420"))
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
	# Mallows and the generator: tenderness next to the war.
	for i in 9:
		var p := base + face * 2.4 + Vector3(_r.randf_range(-0.3, 0.3), 0, -2.0 + i * 0.5)
		var h := _r.randf_range(1.2, 2.0)
		_solid.prism(p, 0.03, 0.02, h, 4, LEAF)
		for k in 5:
			_solid.ball(p + Vector3(0.07 * (1 if k % 2 else -1), h * (0.4 + k * 0.12), 0), 0.08, MALLOW.darkened(k * 0.05), 5)
	_solid.box(Vector3(3.7, 0.14, 5.9), Vector3(0.9, 0.7, 0.6), Color("d9a520"), 0.3, 0.1)
	_solid.box(Vector3(3.7, 0.84, 5.9), Vector3(0.6, 0.06, 0.4), Color("3a3430"), 0.3, 0.0)


func _poplars() -> void:
	for spot in [Vector3(-6.2, 0, -16), Vector3(-6.0, 0, -28), Vector3(-6.4, 0, -42), Vector3(-6.0, 0, -58),
			Vector3(7.0, 0, -50), Vector3(7.4, 0, -64), Vector3(6.6, 0, -80), Vector3(-6.4, 0, -76)]:
		_poplar(spot, _r.randf_range(13.0, 17.0))
	_kalyna(Vector3(-4.6, 0.14, 5.2))


func _poplar(at: Vector3, h: float) -> void:
	_solid.prism(at, 0.18, 0.12, h * 0.3, 5, Color("4a3a2c"))
	var turn := _r.randf() * TAU
	var autumn := POPLAR_A.lerp(POPLAR_B, _r.randf_range(0.2, 0.9))
	# Three stacked faceted cones: a narrow flame of leaves.
	_solid.prism(at + Vector3(0, h * 0.18, 0), 0.6, 1.35, h * 0.3, 6, POPLAR_A.darkened(0.1), autumn, turn)
	_solid.prism(at + Vector3(0, h * 0.48, 0), 1.35, 0.0, h * 0.52, 6, autumn, autumn.lightened(0.15), turn)
	_solid.prism(at + Vector3(0, h * 0.18, 0), 0.6, 0.0, 0.01, 6, POPLAR_A.darkened(0.2), POPLAR_A, turn)


func _kalyna(at: Vector3) -> void:
	# A viburnum bush in the corner of the frame, heavy with berries.
	for i in 7:
		var p := at + Vector3(_r.randf_range(-0.8, 0.8), 0, _r.randf_range(-0.6, 0.6))
		_solid.prism(p, 0.04, 0.02, _r.randf_range(1.2, 2.0), 4, Color("4a3a2c"))
	for i in 18:
		var p := at + Vector3(_r.randf_range(-1.1, 1.1), _r.randf_range(0.8, 2.2), _r.randf_range(-0.8, 0.8))
		_solid.prism(p, 0.0, 0.32, 0.16, 5, LEAF.darkened(_r.randf() * 0.2), LEAF.lightened(0.1), _r.randf() * TAU)
	for i in 9:
		var c := at + Vector3(_r.randf_range(-0.9, 0.9), _r.randf_range(0.9, 1.9), _r.randf_range(-0.6, 0.9))
		for k in 5:
			_solid.ball(c + Vector3((k % 3) * 0.07, -(k / 3) * 0.07, 0), 0.045, KALYNA, 5)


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
	var hip := 0.45 if sitting else 0.85
	if sitting:
		_solid.box(at + b * Vector3(0, 0, 0.0), Vector3(1.6, 0.42, 0.5), Color("8a7a66"), yaw, 0.05)
		for s in [-0.13, 0.13]:
			_solid.box(at + b * Vector3(s, hip - 0.05, 0.25), Vector3(0.16, 0.16, 0.5), legs, yaw, 0.0)
			_solid.box(at + b * Vector3(s, 0, 0.5), Vector3(0.15, hip, 0.15), legs, yaw, 0.0)
	else:
		for s in [-0.12, 0.12]:
			_solid.box(at + b * Vector3(s, 0, 0), Vector3(0.17, hip, 0.2), legs, yaw, 0.0)
	_solid.prism(at + Vector3(0, hip, 0), 0.25, 0.21, 0.62, 6, coat, coat.lightened(0.08), yaw)
	if vest.a > 0.0:
		_solid.prism(at + Vector3(0, hip + 0.18, 0), 0.265, 0.225, 0.4, 6, vest, vest, yaw)
	_solid.ball(at + Vector3(0, hip + 0.8, 0), 0.13, Color("c89f80"), 6)
	_solid.prism(at + Vector3(0, hip + 0.86, 0), 0.14, 0.11, 0.1, 6, Color("2f2a28"))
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
