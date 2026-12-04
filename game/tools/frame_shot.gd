# SPDX-License-Identifier: GPL-3.0-or-later
extends SceneTree
## Renders the style reference frame by day or in a blackout:
##   godot --path game -s res://tools/frame_shot.gd -- --night --out=night.png [--base64]

const SCENE := "res://world/reference_frame.gd"


func _initialize() -> void:
	var args := OS.get_cmdline_user_args()
	var out := "frame.png"
	for a in args:
		if a.begins_with("--out="):
			out = a.trim_prefix("--out=")
	var script: Script = load(SCENE)
	if script == null or not script.can_instantiate():
		printerr("Cannot load %s" % SCENE)
		quit(1)
		return
	var frame := Node3D.new()
	frame.set_script(script)
	frame.night = "--night" in args
	root.add_child(frame)
	for i in 20:
		await process_frame
	await RenderingServer.frame_post_draw
	var err := root.get_texture().get_image().save_png(out)
	if err != OK:
		printerr("Cannot save %s" % out)
		quit(1)
		return
	print("Saved %s" % out)
	if "--base64" in args:
		# CI artifacts cannot be downloaded for review, the log can.
		print("SHOT-BEGIN %s" % out.get_file())
		var b64 := Marshalls.raw_to_base64(FileAccess.get_file_as_bytes(out))
		for i in range(0, b64.length(), 1000):
			print(b64.substr(i, 1000))
		print("SHOT-END")
	quit(0)
