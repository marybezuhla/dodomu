# SPDX-License-Identifier: GPL-3.0-or-later
extends SceneTree
## Tests of the world core, without graphics:
##   godot --headless --path game -s res://tests/run_tests.gd
## Prints TESTS OK and exits with 0, or lists what failed and exits with 1.

const SIM_DAYS := 1000

var _failures: PackedStringArray = []


func _initialize() -> void:
	_test_clock()
	_test_data()
	_test_seed()
	_test_routine()
	_test_simulation()
	if _failures.is_empty():
		print("TESTS OK")
		quit(0)
	else:
		for f in _failures:
			printerr("FAIL: ", f)
		quit(1)


func _check(cond: bool, what: String) -> void:
	if not cond:
		_failures.append(what)


func _test_clock() -> void:
	var c := WorldClock.new()
	c.advance_real(72.0 * 60.0)
	_check(c.minutes == WorldRules.MINUTES_PER_DAY, "72 real minutes make one game day, got %d" % c.minutes)
	var small := WorldClock.new()
	for i in 60:
		small.advance_real(1.0 / 60.0)
	_check(small.minutes == 0, "one real second is 20 game seconds, not a minute")
	small.advance_real(2.0)
	_check(small.minutes == 1, "three real seconds make one game minute")
	_check(WorldClock.parse_hhmm("07:30") == 450, "07:30 is minute 450")
	_check(WorldClock.parse_hhmm("24:00") == 1440, "24:00 is the end of the day")
	_check(WorldClock.parse_hhmm("7.30") == -1 and WorldClock.parse_hhmm("25:00") == -1, "bad times are refused")
	_check(WorldClock.in_window(30, 1380, 300), "a window can cross midnight")
	_check(not WorldClock.in_window(600, 1380, 300), "a midnight window ends in the morning")
	_check(WorldClock.part_of_day(9 * 60) == "morning" and WorldClock.part_of_day(1440 + 2 * 60) == "night", "parts of the day")


func _test_data() -> void:
	var d := WorldData.load_file(WorldRules.DATA_PATH)
	_check(d.ok(), "world data has no errors: %s" % ", ".join(d.errors))
	_check(not d.places_offering("shelter").is_empty(), "there is somewhere to shelter")
	var bad := WorldData.new()
	bad._read({"settings": {"start": "6", "silence": "09:00", "curfew": ["00:00"]},
		"places": [{"id": "a", "offers": [], "pos": [0, 0], "size": [1, 1, 1]}],
		"roles": {"r": {"day": [["05:00", "06:00", "nowhere"]]}},
		"people": [{"id": "p", "role": "x", "home": "b"}]})
	_check(bad.errors.size() == 5, "broken data is reported, got %s" % ", ".join(bad.errors))


func _test_seed() -> void:
	var a := WorldSeed.new(7)
	var b := WorldSeed.new(7)
	_check(a.rng("x").randi() == b.rng("x").randi(), "the same seed gives the same numbers")
	_check(a.rng("x").randi() != a.rng("y").randi(), "different questions get different streams")
	_check(a.rng("x").randi() != WorldSeed.new(8).rng("x").randi(), "a different seed changes the world")


func _test_routine() -> void:
	var core := WorldCore.create(WorldRules.DATA_PATH, 1)
	var valia := _person(core, "valia")
	var friend := _person(core, "friend")
	_check(core.routine.where(valia, 2 * 60)["place"] == "block3", "at night Valia is at home")
	_check(core.routine.where(valia, 9 * 60)["activity"] == "silence" or core.alerts.active(9 * 60), "at 9:00 everyone stops")
	# Find an alert in the first days and check who goes down.
	for m in range(0, 10 * WorldRules.MINUTES_PER_DAY, WorldRules.TICK_MINUTES):
		if core.alerts.active(m):
			var at := core.routine.where(friend, m)
			_check("shelter" in core.data.place(at["place"])["offers"], "in an alert the volunteer shelters")
			return
	_failures.append("no alert at all in ten days")


## Thousands of days with nobody watching: the world must stay plausible
## and repeat itself exactly from the same seed.
func _test_simulation() -> void:
	var started := Time.get_ticks_msec()
	var one := _simulate(1, SIM_DAYS)
	var again := _simulate(1, 30)
	var short_one := _simulate(1, 30)
	var other := _simulate(2, 30)
	_check(again["digest"] == short_one["digest"], "the same seed repeats the same life")
	_check(again["digest"] != other["digest"], "another seed gives another life")
	_check(one["absurd"].is_empty(), "no absurdities in %d days:\n  %s" % [SIM_DAYS, "\n  ".join(one["absurd"].slice(0, 10))])
	_check(one["alerts"] > SIM_DAYS / 2, "alerts happen (%d in %d days)" % [one["alerts"], SIM_DAYS])
	_check(one["moves"] > SIM_DAYS * 10, "people move about (%d moves)" % one["moves"])
	# The checker itself must notice an absurd world.
	var core := WorldCore.create(WorldRules.DATA_PATH, 1)
	core.state["barista"] = {"place": "kiosk", "activity": "work_barista"}
	var caught: PackedStringArray = []
	_find_absurd(core, 2 * 60, caught)
	_check(caught.size() >= 2, "a barista at a closed kiosk in the curfew is caught: %s" % ", ".join(caught))
	print("Simulated %d days: %d facts, %d alerts, %d moves in %d ms" % [
		SIM_DAYS, one["facts"], one["alerts"], one["moves"], Time.get_ticks_msec() - started])


func _simulate(seed_value: int, days: int) -> Dictionary:
	var core := WorldCore.create(WorldRules.DATA_PATH, seed_value)
	var absurd: PackedStringArray = []
	var alerts := 0
	var moves := 0
	var last_total := core.events.total
	var end := core.clock.minutes + days * WorldRules.MINUTES_PER_DAY
	var m := core.clock.minutes
	while m < end:
		m += WorldRules.TICK_MINUTES
		core.run_until(m)
		for f in core.events.entries.slice(core.events.entries.size() - (core.events.total - last_total)):
			if f["what"] == "alert_start":
				alerts += 1
			elif f["what"] == "arrived":
				moves += 1
		last_total = core.events.total
		if absurd.size() < 50:
			_find_absurd(core, m, absurd)
	return {"digest": core.events.digest, "absurd": absurd, "alerts": alerts, "moves": moves, "facts": core.events.total}


## The plausibility rules of the design, checked on every tick.
func _find_absurd(core: WorldCore, m: int, out: PackedStringArray) -> void:
	var stamp := "day %d %02d:%02d" % [WorldClock.day_of(m), WorldClock.minute_of_day(m) / 60, m % 60]
	var alert := core.alerts.active(m)
	for person in core.data.people:
		var id: String = person["id"]
		var at: Dictionary = core.state[id]
		var place := core.data.place(at["place"])
		var role: Dictionary = core.data.roles[person["role"]]
		if place.is_empty():
			out.append("%s: %s is nowhere" % [stamp, id])
			continue
		if at["activity"] != "shelter" and not core.data.is_open(place["id"], m):
			out.append("%s: %s is at %s while it is closed" % [stamp, id, place["id"]])
		if core.routine.is_curfew(m) and place["outdoor"] and not role["curfew_exempt"]:
			out.append("%s: %s is outside during the curfew" % [stamp, id])
		if alert and not core.routine.stays_in_alert(person) and not "shelter" in place["offers"]:
			out.append("%s: %s is not sheltering during an alert" % [stamp, id])
		if core.routine.is_silence(m) and not alert and at["activity"] != "silence":
			out.append("%s: %s does not stop at 9:00" % [stamp, id])


func _person(core: WorldCore, id: String) -> Dictionary:
	for p in core.data.people:
		if p["id"] == id:
			return p
	return {}
