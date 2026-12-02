# SPDX-License-Identifier: GPL-3.0-or-later
class_name WorldSeed
extends RefCounted
## The number a playthrough grows from. Each question ("alerts on day 12",
## "where Valia has coffee on day 3") gets its own stream, so answers never
## depend on the order in which they were asked. That is what lets a save
## hold only the seed and what changed.

var value: int


func _init(seed_value: int) -> void:
	value = seed_value


func rng(stream: String) -> RandomNumberGenerator:
	var r := RandomNumberGenerator.new()
	r.seed = hash("%d/%s" % [value, stream])
	return r
