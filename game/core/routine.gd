# SPDX-License-Identifier: GPL-3.0-or-later
class_name Routine
extends RefCounted
## Where a person is and what they do at a given minute.
## A pure answer from data, seed and time: nobody off screen is simulated
## minute by minute, they are simply put where they should be.
## Interruptions by priority: alert > minute of silence > curfew > day template.

var _data: WorldData
var _seed: WorldSeed
var _alerts: Alerts
var _silence: int
var _curfew_from: int
var _curfew_to: int


func _init(data: WorldData, world_seed: WorldSeed, alerts: Alerts) -> void:
	_data = data
	_seed = world_seed
	_alerts = alerts
	_silence = WorldClock.parse_hhmm(data.settings["silence"])
	_curfew_from = WorldClock.parse_hhmm(data.settings["curfew"][0])
	_curfew_to = WorldClock.parse_hhmm(data.settings["curfew"][1])


func is_curfew(m: int) -> bool:
	return WorldClock.in_window(WorldClock.minute_of_day(m), _curfew_from, _curfew_to)


func is_silence(m: int) -> bool:
	return WorldClock.minute_of_day(m) == _silence


## Returns {"place": id, "activity": what they are doing}.
func where(person: Dictionary, m: int) -> Dictionary:
	var role: Dictionary = _data.roles[person["role"]]
	var mod := WorldClock.minute_of_day(m)
	var at: Dictionary
	if is_curfew(m) and not role["curfew_exempt"]:
		at = {"place": person["home"], "activity": "sleep"}
	else:
		at = _template(person, role, m, mod)

	if _alerts.active(m) and not stays_in_alert(person):
		var p := _data.place(at["place"])
		if "shelter" in p["offers"]:
			return {"place": at["place"], "activity": "shelter"}
		return {"place": _nearest_shelter(p), "activity": "shelter"}
	if is_silence(m):
		at["activity"] = "silence"
	return at


## Some people do not go down to the shelter: a fatalist, a dog. That is
## their story, not a bug.
func stays_in_alert(person: Dictionary) -> bool:
	return _data.roles[person["role"]]["ignores_alert"] or "fatalist" in person["traits"]


func _template(person: Dictionary, role: Dictionary, m: int, mod: int) -> Dictionary:
	for w in role["windows"]:
		if not WorldClock.in_window(mod, w["from"], w["to"]):
			continue
		var offer: String = w["offer"]
		if offer == "home":
			return {"place": person["home"], "activity": "home"}
		var open: PackedStringArray = []
		for id in _data.places_offering(offer):
			if _data.is_open(id, m):
				open.append(id)
		if open.is_empty():
			break
		# A habit: each person keeps to the same place for the same need.
		var r := _seed.rng("habit/%s/%s" % [person["id"], offer])
		return {"place": open[r.randi_range(0, open.size() - 1)], "activity": offer}
	return {"place": person["home"], "activity": "home"}


func _nearest_shelter(from: Dictionary) -> String:
	var best := ""
	var best_d := INF
	var here := Vector2(from["pos"][0], from["pos"][1])
	for id in _data.places_offering("shelter"):
		var p := _data.place(id)
		var d := here.distance_squared_to(Vector2(p["pos"][0], p["pos"][1]))
		if d < best_d:
			best_d = d
			best = id
	return best
