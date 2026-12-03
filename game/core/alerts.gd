# SPDX-License-Identifier: GPL-3.0-or-later
class_name Alerts
extends RefCounted
## Air raid alerts, grown from the seed one day at a time. The core knows when
## an alert ends; the game never shows it, because in life nobody knows.

var _seed: WorldSeed
var _settings: Dictionary
var _cache := {}  # day -> Array of [start, end] in absolute minutes


func _init(world_seed: WorldSeed, settings: Dictionary) -> void:
	_seed = world_seed
	_settings = settings


## Alerts that begin on this day (night ones may run into the next morning).
func for_day(day: int) -> Array:
	if _cache.has(day):
		return _cache[day]
	var r := _seed.rng("alerts/%d" % day)
	var base := day * WorldRules.MINUTES_PER_DAY
	var found: Array = []
	# Night waves: between 23:00 and 05:00.
	for i in r.randi_range(0, int(_settings.get("night_max", 2))):
		found.append(_make(r, base + r.randi_range(1380, 1740)))
	if r.randf() < float(_settings.get("day_chance", 0.3)):
		found.append(_make(r, base + r.randi_range(480, 1200)))
	found.sort_custom(func(a, b): return a[0] < b[0])
	var merged: Array = []
	for a in found:
		if not merged.is_empty() and a[0] <= merged[-1][1]:
			merged[-1][1] = maxi(merged[-1][1], a[1])
		else:
			merged.append(a)
	if _cache.size() > 8:
		_cache.clear()
	_cache[day] = merged
	return merged


func active(m: int) -> bool:
	var day := WorldClock.day_of(m)
	for d in [day - 1, day]:
		if d < 0:
			continue
		for a in for_day(d):
			if m >= a[0] and m < a[1]:
				return true
	return false


func _make(r: RandomNumberGenerator, start: int) -> Array:
	var lo := int(_settings.get("min_minutes", 15))
	var hi := int(_settings.get("max_minutes", 300))
	# Most alerts are short, a few last for hours.
	var length := lo + int(pow(r.randf(), 2.0) * (hi - lo))
	return [start, start + length]
