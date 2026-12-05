extends SceneTree
## Generates distinct 32x48 pixel-art NPC sprite sheets into res://assets/sprites/:
##   npc_maya_idle.png    (192x48, 6 frames: 4 breathing + 2 blink)
##   npc_maya_walk.png    (192x48, 6 frames)
##   npc_leo_idle.png     (192x48, 6 frames)
##   npc_leo_walk.png     (192x48, 6 frames)
##   npc_citizen_idle.png (192x48, 6 frames)
##   npc_citizen_walk.png (192x48, 6 frames)
##
## Run headlessly with:
##   godot --headless --path . --script res://scripts/tools/generate_npc_sprites.gd

const FRAME_W := 32
const FRAME_H := 48
const OUTLINE_COL := Color8(22, 18, 34, 255)


func _init() -> void:
	var dir_err := DirAccess.make_dir_recursive_absolute(
		ProjectSettings.globalize_path("res://assets/sprites")
	)
	if dir_err != OK and dir_err != ERR_ALREADY_EXISTS:
		push_error("Failed to create assets/sprites directory: %s" % error_string(dir_err))
		quit(1)
		return

	var archetypes := ["maya", "leo", "citizen"]
	for arch in archetypes:
		var pal := _palette_for(arch)
		var idle_frames: Array[Image] = [
			_build_idle_frame(arch, pal, 0, 0),
			_build_idle_frame(arch, pal, -1, 0),
			_build_idle_frame(arch, pal, 0, 0),
			_build_idle_frame(arch, pal, -1, 0),
			_build_idle_frame(arch, pal, 0, 1),
			_build_idle_frame(arch, pal, 0, 2),
		]
		if not _save_strip("res://assets/sprites/npc_%s_idle.png" % arch, idle_frames):
			quit(1)
			return
		var walk_frames: Array[Image] = []
		for f in range(6):
			walk_frames.append(_build_walk_frame(arch, pal, f))
		if not _save_strip("res://assets/sprites/npc_%s_walk.png" % arch, walk_frames):
			quit(1)
			return

	quit(0)


func _palette_for(arch: String) -> Dictionary:
	match arch:
		"maya":
			return {
				1: Color8(224, 188, 154, 255), # Warm medium skin
				2: Color8(58, 138, 132, 255),  # Cafe teal shirt
				3: Color8(52, 58, 76, 255),    # Dark trousers/shoes
				4: Color8(22, 18, 34, 255),    # Eye ink
				5: Color8(46, 32, 48, 255),    # Hair / bun
				6: Color8(242, 234, 214, 255), # Cream barista apron
				7: Color8(204, 192, 166, 255), # Apron strap / pocket trim
			}
		"leo":
			return {
				1: Color8(236, 206, 174, 255), # Skin
				2: Color8(66, 90, 140, 255),   # Indigo denim jacket
				3: Color8(152, 122, 86, 255),  # Tan chinos / boots
				4: Color8(22, 18, 34, 255),    # Eye ink
				5: Color8(212, 152, 54, 255),  # Mustard beanie
				6: Color8(228, 96, 68, 255),   # Paint smudge red
				7: Color8(94, 194, 216, 255),  # Paint smudge cyan
			}
		_:
			return {
				1: Color8(228, 198, 168, 255), # Skin
				2: Color8(208, 214, 224, 255), # Light coat (tints cleanly per NPC)
				3: Color8(54, 62, 82, 255),    # Charcoal trousers
				4: Color8(22, 18, 34, 255),    # Eye ink
				5: Color8(58, 42, 34, 255),    # Hair
				6: Color8(82, 96, 124, 255),   # Collar/scarf/lapel
				7: Color8(168, 174, 188, 255), # Coat shade
			}


func _save_strip(res_path: String, frames: Array[Image]) -> bool:
	var strip := Image.create(FRAME_W * frames.size(), FRAME_H, false, Image.FORMAT_RGBA8)
	strip.fill(Color(0, 0, 0, 0))
	for i in range(frames.size()):
		strip.blit_rect(frames[i], Rect2i(0, 0, FRAME_W, FRAME_H), Vector2i(i * FRAME_W, 0))
	var abs_path := ProjectSettings.globalize_path(res_path)
	var err := strip.save_png(abs_path)
	if err != OK:
		push_error("Failed saving NPC sprite %s: %s" % [abs_path, error_string(err)])
		return false
	print("Generated NPC sprite: %s (%dx%d)" % [res_path, FRAME_W * frames.size(), FRAME_H])
	return true


func _make_grid() -> Array[PackedInt32Array]:
	var grid: Array[PackedInt32Array] = []
	for _y in range(FRAME_H):
		var row := PackedInt32Array()
		row.resize(FRAME_W)
		row.fill(0)
		grid.append(row)
	return grid


func _fill_rect(grid: Array[PackedInt32Array], x0: int, y0: int, x1: int, y1: int, code: int) -> void:
	for yy in range(maxi(y0, 0), mini(y1 + 1, FRAME_H)):
		for xx in range(maxi(x0, 0), mini(x1 + 1, FRAME_W)):
			grid[yy][xx] = code


func _render_grid(grid: Array[PackedInt32Array], palette: Dictionary) -> Image:
	var img := Image.create(FRAME_W, FRAME_H, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	for y in range(FRAME_H):
		for x in range(FRAME_W):
			var c := grid[y][x]
			if c != 0:
				img.set_pixel(x, y, palette[c])
				continue
			var adj := false
			for dy in [-1, 0, 1]:
				for dx in [-1, 0, 1]:
					if dx == 0 and dy == 0:
						continue
					var nx: int = x + dx
					var ny: int = y + dy
					if nx >= 0 and nx < FRAME_W and ny >= 0 and ny < FRAME_H and grid[ny][nx] != 0:
						adj = true
						break
				if adj:
					break
			if adj:
				img.set_pixel(x, y, OUTLINE_COL)
	return img


func _draw_head_idle(grid: Array[PackedInt32Array], arch: String, ty: int, blink_stage: int) -> void:
	match arch:
		"maya":
			# Hair bun on top-left + swept fringe
			_fill_rect(grid, 9, 4 + ty, 12, 7 + ty, 5)
			_fill_rect(grid, 11, 3 + ty, 20, 6 + ty, 5)
			_fill_rect(grid, 11, 6 + ty, 14, 12 + ty, 5)
			_fill_rect(grid, 13, 6 + ty, 21, 13 + ty, 1)
			_fill_rect(grid, 13, 13 + ty, 18, 14 + ty, 1)
		"leo":
			# Tall beanie + sideburns
			_fill_rect(grid, 11, 2 + ty, 19, 4 + ty, 5)
			_fill_rect(grid, 10, 4 + ty, 21, 6 + ty, 5)
			_fill_rect(grid, 11, 6 + ty, 13, 12 + ty, 3)
			_fill_rect(grid, 13, 6 + ty, 21, 13 + ty, 1)
			_fill_rect(grid, 13, 13 + ty, 18, 14 + ty, 1)
		_:
			# Crisp hair + face
			_fill_rect(grid, 11, 3 + ty, 20, 6 + ty, 5)
			_fill_rect(grid, 11, 6 + ty, 13, 11 + ty, 5)
			_fill_rect(grid, 13, 6 + ty, 21, 13 + ty, 1)
			_fill_rect(grid, 13, 13 + ty, 18, 14 + ty, 1)

	if blink_stage == 0:
		_fill_rect(grid, 15, 8 + ty, 15, 9 + ty, 4)
		_fill_rect(grid, 19, 8 + ty, 19, 9 + ty, 4)
	elif blink_stage == 1:
		_fill_rect(grid, 15, 9 + ty, 15, 9 + ty, 4)
		_fill_rect(grid, 19, 9 + ty, 19, 9 + ty, 4)
	else:
		_fill_rect(grid, 14, 9 + ty, 15, 9 + ty, 4)
		_fill_rect(grid, 18, 9 + ty, 19, 9 + ty, 4)


func _build_idle_frame(arch: String, palette: Dictionary, torso_dy: int, blink_stage: int) -> Image:
	var grid := _make_grid()
	_draw_head_idle(grid, arch, torso_dy, blink_stage)

	# Torso & archetype outfit details
	_fill_rect(grid, 9, 15 + torso_dy, 22, 18 + torso_dy, 2)
	_fill_rect(grid, 10, 18 + torso_dy, 21, 29, 2)

	match arch:
		"maya":
			# Apron bib, waist pocket & apron skirt
			_fill_rect(grid, 12, 17 + torso_dy, 19, 29, 6)
			_fill_rect(grid, 13, 15 + torso_dy, 13, 17 + torso_dy, 7)
			_fill_rect(grid, 18, 15 + torso_dy, 18, 17 + torso_dy, 7)
			_fill_rect(grid, 14, 24, 17, 27, 7)
		"leo":
			# Open denim lapels + artist paint smudges
			_fill_rect(grid, 14, 17 + torso_dy, 17, 27, 6)
			_fill_rect(grid, 11, 23, 12, 24, 7)
			_fill_rect(grid, 19, 25, 20, 26, 7)
		_:
			# Scarf/collar + coat button placket
			_fill_rect(grid, 13, 15 + torso_dy, 18, 17 + torso_dy, 6)
			_fill_rect(grid, 15, 18 + torso_dy, 16, 29, 7)

	# Arms
	_fill_rect(grid, 7, 17 + torso_dy, 9, 26 + torso_dy, 2)
	_fill_rect(grid, 7, 27 + torso_dy, 9, 29 + torso_dy, 1)
	_fill_rect(grid, 22, 17 + torso_dy, 24, 26 + torso_dy, 2)
	_fill_rect(grid, 22, 27 + torso_dy, 24, 29 + torso_dy, 1)

	# Legs
	_fill_rect(grid, 10, 30, 14, 42, 3)
	_fill_rect(grid, 17, 30, 21, 42, 3)
	_fill_rect(grid, 9, 43, 14, 46, 3)
	_fill_rect(grid, 17, 43, 22, 46, 3)

	return _render_grid(grid, palette)


func _build_walk_frame(arch: String, palette: Dictionary, frame_idx: int) -> Image:
	var grid := _make_grid()
	var bob_y := 0
	if frame_idx == 0 or frame_idx == 3:
		bob_y = 1
	elif frame_idx == 2 or frame_idx == 5:
		bob_y = -1

	# Profile head facing right (+X)
	match arch:
		"maya":
			_fill_rect(grid, 8, 5 + bob_y, 11, 8 + bob_y, 5)
			_fill_rect(grid, 11, 3 + bob_y, 19, 6 + bob_y, 5)
			_fill_rect(grid, 11, 6 + bob_y, 14, 12 + bob_y, 5)
			_fill_rect(grid, 15, 6 + bob_y, 21, 12 + bob_y, 1)
		"leo":
			_fill_rect(grid, 11, 2 + bob_y, 19, 4 + bob_y, 5)
			_fill_rect(grid, 10, 4 + bob_y, 20, 6 + bob_y, 5)
			_fill_rect(grid, 11, 6 + bob_y, 14, 12 + bob_y, 3)
			_fill_rect(grid, 15, 6 + bob_y, 21, 12 + bob_y, 1)
		_:
			_fill_rect(grid, 11, 3 + bob_y, 19, 6 + bob_y, 5)
			_fill_rect(grid, 11, 6 + bob_y, 14, 12 + bob_y, 5)
			_fill_rect(grid, 15, 6 + bob_y, 21, 12 + bob_y, 1)

	_fill_rect(grid, 13, 13 + bob_y, 18, 14 + bob_y, 1)
	_fill_rect(grid, 19, 8 + bob_y, 19, 9 + bob_y, 4)

	# Torso + outfit detail
	_fill_rect(grid, 10, 15 + bob_y, 21, 29 + bob_y, 2)
	if arch == "maya":
		_fill_rect(grid, 15, 17 + bob_y, 21, 29 + bob_y, 6)
		_fill_rect(grid, 17, 23 + bob_y, 19, 26 + bob_y, 7)
	elif arch == "leo":
		_fill_rect(grid, 17, 17 + bob_y, 21, 27 + bob_y, 6)
		_fill_rect(grid, 12, 23 + bob_y, 14, 25 + bob_y, 7)
	else:
		_fill_rect(grid, 15, 15 + bob_y, 20, 17 + bob_y, 6)
		_fill_rect(grid, 18, 18 + bob_y, 19, 29 + bob_y, 7)

	match frame_idx:
		0:
			_fill_rect(grid, 17, 30 + bob_y, 20, 41, 3)
			_fill_rect(grid, 18, 42, 23, 46, 3)
			_fill_rect(grid, 10, 30 + bob_y, 13, 41, 3)
			_fill_rect(grid, 8, 42, 13, 46, 3)
			_fill_rect(grid, 18, 18 + bob_y, 23, 24 + bob_y, 2)
			_fill_rect(grid, 22, 24 + bob_y, 24, 26 + bob_y, 1)
			_fill_rect(grid, 8, 18 + bob_y, 11, 25 + bob_y, 2)
			_fill_rect(grid, 7, 25 + bob_y, 9, 27 + bob_y, 1)
		1:
			_fill_rect(grid, 14, 30, 17, 43, 3)
			_fill_rect(grid, 14, 43, 19, 46, 3)
			_fill_rect(grid, 15, 30, 19, 36, 3)
			_fill_rect(grid, 18, 36, 21, 41, 3)
			_fill_rect(grid, 13, 18, 17, 27, 2)
			_fill_rect(grid, 14, 27, 17, 29, 1)
		2:
			_fill_rect(grid, 11, 29, 14, 41, 3)
			_fill_rect(grid, 10, 42, 16, 46, 3)
			_fill_rect(grid, 16, 29, 20, 34, 3)
			_fill_rect(grid, 19, 32, 23, 37, 3)
			_fill_rect(grid, 9, 17, 13, 24, 2)
			_fill_rect(grid, 8, 24, 11, 26, 1)
			_fill_rect(grid, 18, 17, 22, 22, 2)
			_fill_rect(grid, 21, 22, 24, 24, 1)
		3:
			_fill_rect(grid, 10, 30 + bob_y, 13, 41, 3)
			_fill_rect(grid, 8, 42, 13, 46, 3)
			_fill_rect(grid, 17, 30 + bob_y, 20, 41, 3)
			_fill_rect(grid, 18, 42, 23, 46, 3)
			_fill_rect(grid, 9, 18 + bob_y, 12, 25 + bob_y, 2)
			_fill_rect(grid, 8, 25 + bob_y, 10, 27 + bob_y, 1)
			_fill_rect(grid, 18, 18 + bob_y, 22, 24 + bob_y, 2)
			_fill_rect(grid, 21, 24 + bob_y, 23, 26 + bob_y, 1)
		4:
			_fill_rect(grid, 14, 30, 17, 43, 3)
			_fill_rect(grid, 14, 43, 19, 46, 3)
			_fill_rect(grid, 10, 30, 14, 37, 3)
			_fill_rect(grid, 8, 36, 12, 41, 3)
			_fill_rect(grid, 14, 18, 18, 27, 2)
			_fill_rect(grid, 15, 27, 18, 29, 1)
		_:
			_fill_rect(grid, 17, 29, 20, 41, 3)
			_fill_rect(grid, 17, 42, 23, 46, 3)
			_fill_rect(grid, 10, 29, 14, 34, 3)
			_fill_rect(grid, 7, 32, 11, 37, 3)
			_fill_rect(grid, 18, 17, 22, 24, 2)
			_fill_rect(grid, 21, 24, 24, 26, 1)
			_fill_rect(grid, 9, 17, 13, 22, 2)
			_fill_rect(grid, 7, 22, 10, 24, 1)

	return _render_grid(grid, palette)
