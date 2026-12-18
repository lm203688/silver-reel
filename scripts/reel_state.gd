extends RefCounted
## Pure, deterministic hidden-object scene logic and story progress for
## Hidden Ones: The Silver Reel. No UI, audio or file access.

const Data = preload("res://scripts/data.gd")
const SAVE_VERSION := 1
const OBJECTS_PER_SCENE := 10
const TARGETS_PER_SCENE := 5
const HIT_RADIUS := 0.078

var chapter_index := 0
var level_index := 0
var chapter_complete := false
var level_complete := false
var objects: Array = []        # 10 dictionaries: kind, x, y, scale, rot, found
var target_kinds: Array = []   # 5 kinds to find in this scene
var found_count := 0
var taps := 0
var total_finds := 0
var choices: Array = []
var ending := ""
var last_result := ""
var scene_seed := 1


func _init() -> void:
	start_new_game()


static func _xorshift(state: int) -> int:
	var x := state & 0xffffffff
	x ^= (x << 13) & 0xffffffff
	x ^= x >> 17
	x ^= (x << 5) & 0xffffffff
	return x & 0xffffffff


func _next_rand(state_holder: Dictionary) -> float:
	state_holder["x"] = _xorshift(int(state_holder["x"]))
	return float(int(state_holder["x"]) & 0xffffff) / 16777216.0


func _shuffle(arr: Array, holder: Dictionary) -> void:
	for i in range(arr.size() - 1, 0, -1):
		var j := int(_next_rand(holder) * float(i + 1))
		if j < 0:
			j = 0
		if j > i:
			j = i
		var tmp = arr[i]
		arr[i] = arr[j]
		arr[j] = tmp


func _build_scene(seed_value: int) -> void:
	var holder := {"x": seed_value & 0xffffffff}
	if int(holder["x"]) == 0:
		holder["x"] = 1
	var pool: Array = Data.OBJECT_KINDS.duplicate()
	_shuffle(pool, holder)
	var kinds: Array = pool.slice(0, OBJECTS_PER_SCENE)
	var idx_pool: Array = []
	for i in range(OBJECTS_PER_SCENE):
		idx_pool.append(i)
	_shuffle(idx_pool, holder)
	target_kinds = []
	for k in range(TARGETS_PER_SCENE):
		target_kinds.append(str(kinds[int(idx_pool[k])]))
	objects = []
	var placed: Array = []
	for i in range(OBJECTS_PER_SCENE):
		var px := 0.0
		var py := 0.0
		var ok := false
		for attempt in range(120):
			px = 0.08 + _next_rand(holder) * 0.84
			py = 0.15 + _next_rand(holder) * 0.70
			ok = true
			for prev in placed:
				var dx: float = px - float(prev.x)
				var dy: float = py - float(prev.y)
				if dx * dx + dy * dy < 0.026:
					ok = false
					break
			if ok:
				break
		if not ok:
			# Deterministic grid fallback so placement can never fail.
			var col := i % 5
			var row := i / 5
			px = 0.12 + float(col) * 0.19
			py = 0.26 + float(row) * 0.38
		var pos := {"x": px, "y": py}
		placed.append(pos)
		var sc := 0.86 + _next_rand(holder) * 0.28
		var rot := (_next_rand(holder) - 0.5) * 0.50
		objects.append({
			"kind": str(kinds[i]), "x": px, "y": py, "scale": sc, "rot": rot, "found": false,
		})
	found_count = 0
	taps = 0


func start_new_game() -> void:
	chapter_index = 0
	level_index = 0
	chapter_complete = false
	level_complete = false
	choices = []
	ending = ""
	total_finds = 0
	last_result = ""
	start_level(0, 0, 0)


func start_chapter(index: int) -> void:
	chapter_index = clampi(index, 0, Data.CHAPTERS.size() - 1)
	level_index = 0
	chapter_complete = false
	level_complete = false
	start_level(chapter_index, 0, 0)


func start_level(ci: int, li: int, _seed_offset: int = 0) -> void:
	chapter_index = clampi(ci, 0, Data.CHAPTERS.size() - 1)
	level_index = clampi(li, 0, Data.LEVELS_PER_CHAPTER - 1)
	level_complete = false
	last_result = ""
	var sc: Dictionary = Data.scene(chapter_index, level_index)
	scene_seed = int(sc["seed"])
	_build_scene(scene_seed)


func current_chapter() -> Dictionary:
	return Data.chapter(chapter_index)


func current_level() -> Dictionary:
	return Data.scene(chapter_index, level_index)


func current_level_number() -> int:
	return chapter_index * Data.LEVELS_PER_CHAPTER + level_index + 1


func total_levels() -> int:
	return Data.CHAPTERS.size() * Data.LEVELS_PER_CHAPTER


func is_last_chapter() -> bool:
	return chapter_index >= Data.CHAPTERS.size() - 1


func is_finished() -> bool:
	return ending != ""


func is_target_kind(kind: String) -> bool:
	return target_kinds.has(kind)


func object_index_of_kind(kind: String) -> int:
	for i in range(objects.size()):
		if str(objects[i]["kind"]) == kind:
			return i
	return -1


func is_kind_found(kind: String) -> bool:
	var idx := object_index_of_kind(kind)
	if idx < 0:
		return false
	return bool(objects[idx]["found"])


func tap(nx: float, ny: float) -> Dictionary:
	if level_complete or chapter_complete or is_finished():
		return {"result": "complete"}
	taps += 1
	for i in range(objects.size()):
		var ob: Dictionary = objects[i]
		if bool(ob["found"]) or not is_target_kind(str(ob["kind"])):
			continue
		var dx := float(ob["x"]) - nx
		var dy := float(ob["y"]) - ny
		if dx * dx + dy * dy <= HIT_RADIUS * HIT_RADIUS:
			ob["found"] = true
			found_count += 1
			total_finds += 1
			last_result = "found"
			if found_count >= TARGETS_PER_SCENE:
				level_complete = true
				last_result = "level_complete"
				return {"result": "level_complete", "index": i, "kind": str(ob["kind"])}
			return {"result": "found", "index": i, "kind": str(ob["kind"])}
	last_result = "miss"
	return {"result": "miss"}


func object_at(nx: float, ny: float) -> int:
	## Nearest clickable target under a point, for UI/tests; -1 if none.
	for i in range(objects.size()):
		var ob: Dictionary = objects[i]
		if bool(ob["found"]) or not is_target_kind(str(ob["kind"])):
			continue
		var dx := float(ob["x"]) - nx
		var dy := float(ob["y"]) - ny
		if dx * dx + dy * dy <= HIT_RADIUS * HIT_RADIUS:
			return i
	return -1


func find_hint() -> Dictionary:
	if level_complete or chapter_complete or is_finished():
		return {"index": -1}
	for kind in target_kinds:
		if not is_kind_found(str(kind)):
			return {"index": object_index_of_kind(str(kind))}
	return {"index": -1}


func goal_progress_text() -> String:
	return "FOUND %d / %d" % [found_count, TARGETS_PER_SCENE]


func advance_level() -> bool:
	if not level_complete:
		return false
	if level_index >= Data.LEVELS_PER_CHAPTER - 1:
		chapter_complete = true
		level_complete = false
		return true
	level_index += 1
	start_level(chapter_index, level_index, 0)
	return false


func choice_made() -> bool:
	return choices.size() > chapter_index


func choose(choice_id: String) -> String:
	if not chapter_complete or choice_made():
		return "invalid"
	if choice_id != "open" and choice_id != "seal":
		return "invalid"
	choices.append(choice_id)
	if is_last_chapter():
		ending = "open" if open_count() >= Data.OPEN_NEEDED else "seal"
		return ending
	return "chosen"


func open_count() -> int:
	var n := 0
	for c in choices:
		if str(c) == "open":
			n += 1
	return n


func advance_after_choice() -> String:
	if ending != "":
		return "ending"
	if not chapter_complete or not choice_made():
		return "invalid"
	chapter_index += 1
	chapter_complete = false
	level_complete = false
	level_index = 0
	start_level(chapter_index, 0, 0)
	return "next_chapter"


func serialize() -> Dictionary:
	return {
		"version": SAVE_VERSION,
		"chapter_index": chapter_index,
		"level_index": level_index,
		"chapter_complete": chapter_complete,
		"objects": objects.duplicate(true),
		"target_kinds": target_kinds.duplicate(),
		"found_count": found_count,
		"taps": taps,
		"total_finds": total_finds,
		"choices": choices.duplicate(),
		"ending": ending,
	}


func load_dict(raw: Variant) -> bool:
	if not (raw is Dictionary):
		return false
	var d: Dictionary = raw
	chapter_index = clampi(int(d.get("chapter_index", 0)), 0, Data.CHAPTERS.size() - 1)
	level_index = clampi(int(d.get("level_index", 0)), 0, Data.LEVELS_PER_CHAPTER - 1)
	chapter_complete = bool(d.get("chapter_complete", false))
	ending = str(d.get("ending", ""))
	if ending != "" and not Data.ENDINGS.has(ending):
		ending = ""
	choices = []
	var raw_choices: Variant = d.get("choices", [])
	if raw_choices is Array:
		for c in raw_choices:
			if str(c) == "open" or str(c) == "seal":
				choices.append(str(c))
	if choices.size() > chapter_index + 1:
		choices.resize(chapter_index + 1)
	total_finds = max(0, int(d.get("total_finds", 0)))
	start_level(chapter_index, level_index, 0)
	var raw_objs: Variant = d.get("objects", [])
	var raw_targets: Variant = d.get("target_kinds", [])
	var valid: bool = raw_objs is Array and raw_objs.size() == OBJECTS_PER_SCENE and raw_targets is Array and raw_targets.size() == TARGETS_PER_SCENE
	if valid:
		for i in range(OBJECTS_PER_SCENE):
			var ro: Variant = raw_objs[i]
			if not (ro is Dictionary):
				valid = false
				break
			if str(ro.get("kind", "")) != str(objects[i]["kind"]):
				valid = false
				break
			if absf(float(ro.get("x", -99.0)) - float(objects[i]["x"])) > 0.0005 or absf(float(ro.get("y", -99.0)) - float(objects[i]["y"])) > 0.0005:
				valid = false
				break
	if valid:
		for i in range(TARGETS_PER_SCENE):
			if str(raw_targets[i]) != str(target_kinds[i]):
				valid = false
				break
	if valid:
		found_count = 0
		for i in range(OBJECTS_PER_SCENE):
			var ro2: Dictionary = raw_objs[i]
			var f := bool(ro2.get("found", false))
			objects[i]["found"] = f
			if f and is_target_kind(str(objects[i]["kind"])):
				found_count += 1
		taps = max(0, int(d.get("taps", 0)))
		level_complete = found_count >= TARGETS_PER_SCENE
	else:
		# Corrupt or stale payload: keep a valid freshly built scene.
		found_count = 0
		taps = 0
		level_complete = false
	if chapter_complete:
		# Pending chapter choice is a transient UI state: rebuild that chapter's last scene.
		start_level(chapter_index, Data.LEVELS_PER_CHAPTER - 1, 0)
		chapter_complete = true
	elif ending != "":
		pass
	return true