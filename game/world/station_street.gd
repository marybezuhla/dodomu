# SPDX-License-Identifier: GPL-3.0-or-later
extends Node3D
## The quarter by the station, built from the world data as grey blocks.
## People walk to wherever the world core says they should be.

@export var seed_value := 1

var core: WorldCore
var _bodies := {}  # person id -> MeshInstance3D
var _sun: DirectionalLight3D


func _ready() -> void:
	core = WorldCore.create(WorldRules.DATA_PATH, seed_value)
	if not core.data.ok():
		push_error("World data: %s" % ", ".join(core.data.errors))
		return
	_build_environment()
	for id in core.data.place_order:
		_build_place(core.data.place(id))
	for person in core.data.people:
		_build_body(person)
	_build_camera()
	set_time(core.clock.minutes)


func _process(delta: float) -> void:
	if core == null or not core.data.ok():
		return
	core.advance_real(delta)
	_update_sun()
	for id in _bodies:
		_walk(id, delta)


## Jumps to a moment and puts everyone in place at once (for screenshots
## and, later, for loading a save).
func set_time(m: int) -> void:
	core.run_until(m)
	_update_sun()
	for id in _bodies:
		var body: MeshInstance3D = _bodies[id]
		body.position = _target(id)
		body.visible = _is_outdoors(id)


func _walk(id: String, delta: float) -> void:
	var body: MeshInstance3D = _bodies[id]
	var to := _target(id)
	var step := to - body.position
	step.y = 0.0
	if step.length() <= WorldRules.WALK_SPEED * delta:
		body.position = to
		body.visible = _is_outdoors(id)
		return
	body.visible = true
	body.position += step.normalized() * WorldRules.WALK_SPEED * delta
	body.look_at(Vector3(to.x, body.position.y, to.z))


func _is_outdoors(id: String) -> bool:
	return core.data.place(core.state[id]["place"])["outdoor"]


## A spot inside an outdoor place, or the door of a building. Each person
## keeps the same spot in the same place, so they do not shuffle around.
func _target(id: String) -> Vector3:
	var p := core.data.place(core.state[id]["place"])
	var center := Vector3(p["pos"][0], 0.0, p["pos"][1])
	var size := Vector3(p["size"][0], p["size"][1], p["size"][2])
	var r := core.world_seed.rng("spot/%s/%s" % [id, p["id"]])
	var y := _body_height(id) / 2.0
	if p["outdoor"] and size.y <= 0.0:
		var half := Vector3(maxf(size.x / 2.0 - 0.5, 0.0), 0.0, maxf(size.z / 2.0 - 0.5, 0.0))
		return center + Vector3(r.randf_range(-half.x, half.x), y, r.randf_range(-half.z, half.z))
	# Buildings, kiosks and benches are reached from the side facing the square.
	var side := -1.0 if center.z > -12.0 else 1.0
	return center + Vector3(r.randf_range(-size.x / 4.0, size.x / 4.0), y, side * (size.z / 2.0 + 0.6))


func _body_height(id: String) -> float:
	return 0.5 if _person(id).get("kind", "") == "dog" else Look.PERSON_HEIGHT


func _person(id: String) -> Dictionary:
	for person in core.data.people:
		if person["id"] == id:
			return person
	return {}


func _build_environment() -> void:
	var sky_mat := ProceduralSkyMaterial.new()
	sky_mat.sky_top_color = Look.SKY_TOP
	sky_mat.sky_horizon_color = Look.SKY_HORIZON
	sky_mat.ground_horizon_color = Look.SKY_HORIZON
	var sky := Sky.new()
	sky.sky_material = sky_mat
	var env := Environment.new()
	env.background_mode = Environment.BG_SKY
	env.sky = sky
	# A plain grey ambient keeps the blocks readable; sky reflections only
	# tinted the flat ground blue.
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Look.AMBIENT
	env.ambient_light_energy = 0.6
	env.reflected_light_source = Environment.REFLECTION_SOURCE_DISABLED
	env.fog_enabled = true
	env.fog_light_color = Look.FOG
	env.fog_density = 0.008
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	var world_env := WorldEnvironment.new()
	world_env.environment = env
	add_child(world_env)

	_sun = DirectionalLight3D.new()
	_sun.shadow_enabled = true
	add_child(_sun)

	_add_box(Vector3(0, -0.05, 0), Vector3(240, 0.1, 240), Look.GROUND)


func _build_place(p: Dictionary) -> void:
	var size := Vector3(p["size"][0], p["size"][1], p["size"][2])
	var center := Vector3(p["pos"][0], 0.0, p["pos"][1])
	if size.y <= 0.0:
		_add_box(center + Vector3(0, 0.02, 0), Vector3(size.x, 0.04, size.z), Look.PAVED)
		return
	var colour := Look.SMALL if size.y < 4.0 else (Look.BUILDING_TALL if size.y > 12.0 else Look.BUILDING)
	_add_box(center + Vector3(0, size.y / 2.0, 0), size, colour)


func _build_body(person: Dictionary) -> void:
	var body := MeshInstance3D.new()
	if person.get("kind", "") == "dog":
		var box := BoxMesh.new()
		box.size = Vector3(0.3, 0.5, 0.8)
		body.mesh = box
		body.material_override = _material(Look.DOG)
	else:
		var capsule := CapsuleMesh.new()
		capsule.radius = Look.PERSON_RADIUS
		capsule.height = Look.PERSON_HEIGHT
		body.mesh = capsule
		body.material_override = _material(Look.PERSON)
	body.name = person["id"]
	add_child(body)
	_bodies[person["id"]] = body


func _build_camera() -> void:
	var cam := Camera3D.new()
	cam.fov = 70.0
	add_child(cam)
	# Standing on the square by the station, looking up the street.
	cam.position = Vector3(-12, Look.EYE_HEIGHT, -20)
	cam.look_at(Vector3(14, 2.5, 0))


func _update_sun() -> void:
	# Sunrise at 6:00, noon at 12:00, sunset at 18:00: early autumn.
	var mod := WorldClock.minute_of_day(core.clock.minutes)
	var elevation := sin((mod - 360.0) / 720.0 * PI) * 50.0
	_sun.rotation_degrees = Vector3(-maxf(elevation, 4.0), -35.0, 0.0)
	_sun.light_energy = clampf(elevation / 15.0, 0.05, 0.8)


func _add_box(center: Vector3, size: Vector3, colour: Color) -> void:
	var mesh := BoxMesh.new()
	mesh.size = size
	var node := MeshInstance3D.new()
	node.mesh = mesh
	node.material_override = _material(colour)
	node.position = center
	add_child(node)


func _material(colour: Color) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = colour
	m.roughness = 1.0
	m.metallic_specular = 0.1
	return m
