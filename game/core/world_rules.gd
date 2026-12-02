# SPDX-License-Identifier: GPL-3.0-or-later
class_name WorldRules
extends RefCounted
## Every fixed number of the world core in one place.

## 1 real second is 20 game seconds, so a game day lasts 72 real minutes.
const GAME_SECONDS_PER_REAL_SECOND := 20.0
const MINUTES_PER_DAY := 1440

## The log keeps only recent facts in memory; older ones live on as rumours
## and the diary. The total count and the digest still cover every fact.
const MAX_LOG_ENTRIES := 4096

## How often the off-screen world is recomputed, in game minutes.
## 9:00 and the curfew start fall on multiples of it.
const TICK_MINUTES := 5

## Walking speed of people in the scene, metres per real second.
const WALK_SPEED := 1.4

const DATA_PATH := "res://data/world.json"
