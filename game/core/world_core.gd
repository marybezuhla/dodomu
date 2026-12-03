# SPDX-License-Identifier: GPL-3.0-or-later
class_name WorldCore
extends RefCounted
## The world core: clock, places, people, the event log. Lives without the
## scene tree, so tests can run thousands of days without any graphics.

var data: WorldData
var world_seed: WorldSeed
var clock: WorldClock
var events := EventLog.new()
var alerts: Alerts
var routine: Routine
## person id -> {"place", "activity"} as of the last tick
var state := {}
var _alert_on := false
var _last_tick := -1


static func create(data_path: String, seed_value: int) -> WorldCore:
	var core := WorldCore.new()
	core.data = WorldData.load_file(data_path)
	if not core.data.ok():
		return core
	core.world_seed = WorldSeed.new(seed_value)
	core.clock = WorldClock.new(WorldClock.parse_hhmm(core.data.settings["start"]))
	core.alerts = Alerts.new(core.world_seed, core.data.settings.get("alerts", {}))
	core.routine = Routine.new(core.data, core.world_seed, core.alerts)
	core._tick(core.clock.minutes)
	return core


## Moves the clock on by real seconds and recomputes the world on every tick
## boundary that passed.
func advance_real(seconds: float) -> void:
	clock.advance_real(seconds)
	run_until(clock.minutes)


## Recomputes the world up to the minute m, one tick at a time.
func run_until(m: int) -> void:
	clock.minutes = maxi(clock.minutes, m)
	var next := (_last_tick / WorldRules.TICK_MINUTES + 1) * WorldRules.TICK_MINUTES
	while next <= m:
		_tick(next)
		next += WorldRules.TICK_MINUTES


func people_at(place_id: String) -> PackedStringArray:
	var here: PackedStringArray = []
	for id in state:
		if state[id]["place"] == place_id:
			here.append(id)
	return here


func _tick(m: int) -> void:
	_last_tick = m
	var on := alerts.active(m)
	if on != _alert_on:
		_alert_on = on
		events.add(m, "world", "alert_start" if on else "alert_end", "", PackedStringArray())
	for person in data.people:
		var now := routine.where(person, m)
		var id: String = person["id"]
		var before: Dictionary = state.get(id, {})
		state[id] = now
		if before.get("place", "") != now["place"]:
			events.add(m, id, "arrived", now["place"], _witnesses(id, now["place"]))


func _witnesses(who: String, place_id: String) -> PackedStringArray:
	var seen := people_at(place_id)
	var i := seen.find(who)
	if i >= 0:
		seen.remove_at(i)
	return seen
