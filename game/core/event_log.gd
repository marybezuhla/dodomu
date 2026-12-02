# SPDX-License-Identifier: GPL-3.0-or-later
class_name EventLog
extends RefCounted
## Every fact of the world: who, what, where, when, who saw it.
## Rumours, the radio and the diary will only ever read from here, so nobody
## (people or AI) makes up what happened.

var entries: Array[Dictionary] = []
var total := 0
## A running fingerprint of every fact ever added: two runs with the same seed
## must end with the same digest.
var digest := 0


func add(t: int, who: String, what: String, where: String, seen_by: PackedStringArray) -> void:
	var fact := {"t": t, "who": who, "what": what, "where": where, "seen_by": seen_by}
	entries.append(fact)
	total += 1
	digest = hash([digest, t, who, what, where, seen_by])
	if entries.size() > WorldRules.MAX_LOG_ENTRIES:
		entries.pop_front()
