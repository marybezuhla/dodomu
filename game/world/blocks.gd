# SPDX-License-Identifier: GPL-3.0-or-later
class_name Blocks
extends RefCounted
## Builds low-poly geometry with flat facets and vertex colours into one
## mesh, so a whole quarter is a handful of draw calls (weak laptops, Android).
## Walls get a soft vertical gradient: lighter at the top, like the painting.

var _st := SurfaceTool.new()
var _empty := true


func _init() -> void:
	_st.begin(Mesh.PRIMITIVE_TRIANGLES)


## A triangle facing away from `inside`. Godot draws clockwise faces as the
## front, so the order is fixed here once and callers need not care.
func tri(a: Vector3, b: Vector3, c: Vector3, ca: Color, cb: Color, cc: Color, inside: Vector3) -> void:
	var n := (b - a).cross(c - a).normalized()
	if n.dot((a + b + c) / 3.0 - inside) < 0.0:
		n = -n
		var t := b
		b = c
		c = t
		var tc := cb
		cb = cc
		cc = tc
	for v in [[a, ca], [c, cc], [b, cb]]:
		_st.set_normal(n)
		_st.set_color(v[1])
		_st.add_vertex(v[0])
	_empty = false


## A quad a-b-c-d around its edge (c and d are the upper corners for the
## gradient), facing away from `inside`.
func quad(a: Vector3, b: Vector3, c: Vector3, d: Vector3, col: Color, inside: Vector3, top := Color(0, 0, 0, 0)) -> void:
	var up := top if top.a > 0.0 else col
	tri(a, b, c, col, col, up, inside)
	tri(a, c, d, col, up, up, inside)


## A flat panel (window, sign, flag) standing on a wall that faces `normal`.
func panel(center: Vector3, width: float, height: float, normal: Vector3, col: Color, top := Color(0, 0, 0, 0)) -> void:
	var right := Vector3.UP.cross(normal).normalized() * width / 2.0
	var up := Vector3.UP * height / 2.0
	quad(center - right - up, center + right - up, center + right + up, center - right + up, col, center - normal, top)


## A box on the ground at `base` (centre of its footprint), turned by yaw.
## `lift` brightens the top of the walls by that share.
func box(base: Vector3, size: Vector3, col: Color, yaw := 0.0, lift := 0.08) -> void:
	var b := Basis(Vector3.UP, yaw)
	var h := size / 2.0
	var p := func(x: float, y: float, z: float) -> Vector3:
		return base + b * Vector3(x * h.x, y * size.y, z * h.z)
	var top := col.lightened(lift)
	var v := [p.call(-1, 0, -1), p.call(1, 0, -1), p.call(1, 0, 1), p.call(-1, 0, 1),
		p.call(-1, 1, -1), p.call(1, 1, -1), p.call(1, 1, 1), p.call(-1, 1, 1)]
	var mid := base + Vector3(0, size.y / 2.0, 0)
	quad(v[3], v[2], v[6], v[7], col, mid, top)
	quad(v[1], v[0], v[4], v[5], col, mid, top)
	quad(v[2], v[1], v[5], v[6], col, mid, top)
	quad(v[0], v[3], v[7], v[4], col, mid, top)
	quad(v[7], v[6], v[5], v[4], top, mid)


## A prism or cone: `sides` facets from radius r0 at y0 to r1 at y0 + height.
func prism(base: Vector3, r0: float, r1: float, height: float, sides: int, col: Color, col_top := Color(0, 0, 0, 0), turn := 0.0) -> void:
	var ct := col_top if col_top.a > 0.0 else col.lightened(0.06)
	for i in sides:
		var a0 := TAU * i / sides + turn
		var a1 := TAU * (i + 1) / sides + turn
		var p0 := base + Vector3(cos(a0) * r0, 0, sin(a0) * r0)
		var p1 := base + Vector3(cos(a1) * r0, 0, sin(a1) * r0)
		var q0 := base + Vector3(cos(a0) * r1, height, sin(a0) * r1)
		var q1 := base + Vector3(cos(a1) * r1, height, sin(a1) * r1)
		var axis := base + Vector3(0, height / 2.0, 0)
		tri(p0, q1, p1, col, ct, col, axis)
		if r1 > 0.001:
			tri(p0, q0, q1, col, ct, ct, axis)
			tri(base + Vector3(0, height, 0), q1, q0, ct, ct, ct, base)


## A rough low-poly ball (a head, a berry cluster, a mallow flower).
func ball(center: Vector3, r: float, col: Color, sides := 6) -> void:
	prism(center - Vector3(0, r, 0), 0.0, r, r, sides, col.darkened(0.1), col)
	prism(center, r, 0.0, r, sides, col, col.lightened(0.08))


func mesh(material: Material) -> MeshInstance3D:
	var node := MeshInstance3D.new()
	if _empty:
		return node
	var m := _st.commit()
	m.surface_set_material(0, material)
	node.mesh = m
	return node


static func vertex_material(unshaded := false) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.vertex_color_use_as_albedo = true
	m.roughness = 1.0
	m.metallic_specular = 0.15
	if unshaded:
		m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	return m
