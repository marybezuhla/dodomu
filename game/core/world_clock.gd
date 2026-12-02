# SPDX-License-Identifier: GPL-3.0-or-later
class_name WorldClock
extends RefCounted
## Game time, counted in whole game minutes since the playthrough began.
## The static helpers take a minute count, so any system can ask about any
## moment without touching the live clock (people off screen are computed lazily).

var minutes: int = 0
var _carry_seconds := 0.0


func _init(start_minutes: int = 0) -> void:
	minutes = start_minutes


## Moves time on by real seconds; returns how many game minutes passed.
func advance_real(seconds: float) -> int:
	_carry_seconds += seconds * WorldRules.GAME_SECONDS_PER_REAL_SECOND
	var whole := int(_carry_seconds / 60.0)
	_carry_seconds -= whole * 60.0
	minutes += whole
	return whole


static func day_of(m: int) -> int:
	return m / WorldRules.MINUTES_PER_DAY


static func minute_of_day(m: int) -> int:
	return m % WorldRules.MINUTES_PER_DAY


## "07:30" -> 450. Returns -1 for anything that is not a valid time.
static func parse_hhmm(text: String) -> int:
	var parts := text.split(":")
	if parts.size() != 2 or not parts[0].is_valid_int() or not parts[1].is_valid_int():
		return -1
	var h := parts[0].to_int()
	var mi := parts[1].to_int()
	if h < 0 or h > 24 or mi < 0 or mi > 59 or (h == 24 and mi != 0):
		return -1
	return h * 60 + mi


## True if the minute of day lies in [from, to). A window may cross midnight.
static func in_window(mod: int, from: int, to: int) -> bool:
	if from <= to:
		return mod >= from and mod < to
	return mod >= from or mod < to


## Morning, day, evening, night: the layers of the day in the design.
static func part_of_day(m: int) -> String:
	var mod := minute_of_day(m)
	if mod >= 360 and mod < 600:
		return "morning"
	if mod >= 600 and mod < 1080:
		return "day"
	if mod >= 1080 and mod < 1380:
		return "evening"
	return "night"
