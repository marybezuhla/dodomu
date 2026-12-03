# SPDX-License-Identifier: GPL-3.0-or-later
extends SceneTree
## Renders the station street at a given time and saves a PNG:
##   godot --path game -s res://tools/screenshot.gd -- --time=08:40 --out=shot.png
## With --base64 it also prints the picture into the log between markers,
## because CI artifacts cannot be downloaded for review.

const SCENE := "res://world/station_street.tscn"
const SETTLE_FRAMES := 30


func _initialize() -> void:
	var args := {}
	for a in OS.get_cmdline_user_args():
		var kv := a.trim_prefix("--").split("=", true, 1)
		args[kv[0]] = kv[1] if kv.size() > 1 else "yes"
	var minute := WorldClock.parse_hhmm(args.get("time", "08:40"))
	if minute < 0:
		printerr("--time must look like 08:40")
		quit(1)
		return
	var street: Node3D = load(SCENE).instantiate()
	root.add_child(street)
	await process_frame  # _ready runs once the tree starts
	street.set_process(false)  # a still moment: the clock does not run
	street.set_time(minute)
	for i in SETTLE_FRAMES:
		await process_frame
	await RenderingServer.frame_post_draw
	var image := root.get_texture().get_image()
	var out: String = args.get("out", "shot.png")
	var err := image.save_png(out)
	if err != OK:
		printerr("Cannot save %s: %s" % [out, error_string(err)])
		quit(1)
		return
	print("Saved %s (%dx%d)" % [out, image.get_width(), image.get_height()])
	if args.has("base64"):
		print("SHOT-BEGIN %s" % out.get_file())
		var b64 := Marshalls.raw_to_base64(FileAccess.get_file_as_bytes(out))
		for i in range(0, b64.length(), 1000):
			print(b64.substr(i, 1000))
		print("SHOT-END")
	quit(0)
