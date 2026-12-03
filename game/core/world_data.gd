# SPDX-License-Identifier: GPL-3.0-or-later
class_name WorldData
extends RefCounted
## The content of the world as data: places and what they offer, roles with
## their day templates, people. Loaded once and checked, so a typo in the
## tables shows up as a clear error instead of a person walking into nowhere.

var settings: Dictionary = {}
var places: Dictionary = {}  # id -> place
var place_order: PackedStringArray = []
var roles: Dictionary = {}  # id -> role, with "windows" parsed into minutes
var people: Array[Dictionary] = []
var errors: PackedStringArray = []


static func load_file(path: String) -> WorldData:
	var d := WorldData.new()
	var text := FileAccess.get_file_as_string(path)
	if text.is_empty():
		d.errors.append("cannot read %s" % path)
		return d
	var raw: Variant = JSON.parse_string(text)
	if not raw is Dictionary:
		d.errors.append("%s is not a JSON object" % path)
		return d
	d._read(raw)
	return d


func ok() -> bool:
	return errors.is_empty()


func place(id: String) -> Dictionary:
	return places.get(id, {})


func places_offering(offer: String) -> PackedStringArray:
	var found: PackedStringArray = []
	for id in place_order:
		if offer in places[id]["offers"]:
			found.append(id)
	return found


## Opening hours, if a place has them; a place without hours is always open.
func is_open(place_id: String, m: int) -> bool:
	var p := place(place_id)
	if not p.has("open_from"):
		return true
	return WorldClock.in_window(WorldClock.minute_of_day(m), p["open_from"], p["open_to"])


func _read(raw: Dictionary) -> void:
	settings = raw.get("settings", {})
	for key in ["start", "silence"]:
		if WorldClock.parse_hhmm(str(settings.get(key, ""))) < 0:
			errors.append("settings.%s is not a time" % key)
	var curfew: Array = settings.get("curfew", [])
	if curfew.size() != 2 or WorldClock.parse_hhmm(str(curfew[0])) < 0 or WorldClock.parse_hhmm(str(curfew[1])) < 0:
		errors.append("settings.curfew must be two times")

	for p in raw.get("places", []):
		var id := str(p.get("id", ""))
		if id.is_empty() or places.has(id):
			errors.append("place id missing or repeated: '%s'" % id)
			continue
		if not (p.get("pos") is Array and p["pos"].size() == 2 and p.get("size") is Array and p["size"].size() == 3):
			errors.append("place %s needs pos [x, z] and size [w, h, d]" % id)
		var hours: Array = p.get("open", [])
		if not hours.is_empty():
			var from := WorldClock.parse_hhmm(str(hours[0]))
			var to := WorldClock.parse_hhmm(str(hours[1])) if hours.size() == 2 else -1
			if from < 0 or to < 0:
				errors.append("place %s: open must be two times" % id)
			else:
				p["open_from"] = from
				p["open_to"] = to
		p["outdoor"] = bool(p.get("outdoor", false))
		places[id] = p
		place_order.append(id)

	for role_id in raw.get("roles", {}):
		var r: Dictionary = raw["roles"][role_id]
		var windows: Array[Dictionary] = []
		for w in r.get("day", []):
			var from := WorldClock.parse_hhmm(str(w[0]))
			var to := WorldClock.parse_hhmm(str(w[1]))
			if from < 0 or to < 0:
				errors.append("role %s: bad window %s" % [role_id, w])
				continue
			if places_offering(str(w[2])).is_empty():
				errors.append("role %s: no place offers '%s'" % [role_id, w[2]])
			windows.append({"from": from, "to": to, "offer": str(w[2])})
		r["windows"] = windows
		r["curfew_exempt"] = bool(r.get("curfew_exempt", false))
		r["ignores_alert"] = bool(r.get("ignores_alert", false))
		roles[role_id] = r

	var seen := {}
	for person in raw.get("people", []):
		var id := str(person.get("id", ""))
		if id.is_empty() or seen.has(id):
			errors.append("person id missing or repeated: '%s'" % id)
			continue
		seen[id] = true
		if not roles.has(person.get("role", "")):
			errors.append("person %s: unknown role" % id)
		if not places.has(person.get("home", "")):
			errors.append("person %s: unknown home" % id)
		person["traits"] = PackedStringArray(person.get("traits", []))
		people.append(person)
