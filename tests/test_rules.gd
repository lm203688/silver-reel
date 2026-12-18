extends SceneTree
## Pure rules, content, spellings, solvability, save/load and ending checks for The Silver Reel.

const Data = preload("res://scripts/data.gd")
const ReelState = preload("res://scripts/reel_state.gd")
const MetaState = preload("res://scripts/meta_state.gd")

var checks := 0
var failures := 0


func check(cond: bool, label: String) -> void:
	checks += 1
	if not cond:
		failures += 1
		print("FAIL ", label)


func _initialize() -> void:
	_test_data()
	_test_scene_generation()
	_test_tap_rules_and_hints()
	_test_all_scenes_solvable()
	_test_choices_and_endings()
	_test_save_load_and_corruption()
	_test_meta_state()
	print("RULES ", "PASS" if failures == 0 else "FAIL", " ", checks, " checks, ", failures, " failures")
	quit(0 if failures == 0 else 1)


func _test_data() -> void:
	check(Data.CHAPTERS.size() == 6, "six chapters")
	check(Data.SCENES.size() == 24, "24 scenes")
	check(Data.LEVELS_PER_CHAPTER == 4 and Data.TOTAL_LEVELS == 24, "four scenes per chapter")
	check(Data.CHARACTERS.size() == 4, "four named characters")
	for cid in ["evelyn", "victor", "vivienne", "preston"]:
		check(Data.CHARACTERS.has(cid), "cast has " + cid)
	check(Data.ENDINGS.has("open") and Data.ENDINGS.has("seal"), "two endings")
	check(str(Data.ENDINGS["open"]["title"]) == "SHOW THE REEL", "open ending title")
	check(str(Data.ENDINGS["seal"]["title"]) == "KEEP IT IN THE CAN", "seal ending title")
	check(Data.OBJECT_KINDS.size() == 16, "sixteen object kinds")
	var seen_kinds := {}
	for k in Data.OBJECT_KINDS:
		check(not seen_kinds.has(k), "object kind unique " + str(k))
		seen_kinds[k] = true
		check(Data.OBJECT_LABELS.has(k), "object label present " + str(k))
		check(str(Data.OBJECT_LABELS[k]).length() >= 3, "object label readable " + str(k))
	for ci in range(6):
		var ch: Dictionary = Data.CHAPTERS[ci]
		check(ch.has("num") and ch.has("title") and ch.has("room") and ch.has("tint") and ch.has("accent"), "chapter fields %d" % ci)
		check(ch["intro"].size() >= 4, "intro lines %d" % ci)
		check(ch["choice"].has("prompt") and ch["choice"].has("left") and ch["choice"].has("right"), "choice fields %d" % ci)
		check(ch["outro"].has("open") and ch["outro"].has("seal"), "outro branches %d" % ci)
		for line in ch["intro"]:
			check(Data.CHARACTERS.has(str(line[0])) or str(line[0]) == "narrator", "intro speaker valid %d" % ci)
			check(str(line[1]).length() > 12, "intro line substantial %d" % ci)
		for branch in ["open", "seal"]:
			for line in ch["outro"][branch]:
				check(Data.CHARACTERS.has(str(line[0])) or str(line[0]) == "narrator", "outro speaker valid %d" % ci)
				check(str(line[1]).length() > 12, "outro line substantial %d" % ci)
	for i in range(24):
		var sc: Dictionary = Data.scene(i / 4, i % 4)
		check(int(sc["seed"]) == i + 1, "scene seed sequential %d" % i)
		check(str(sc["name"]).length() >= 4, "scene name %d" % i)
		var ln: Array = sc["line"]
		check(ln.size() == 2 and (Data.CHARACTERS.has(str(ln[0])) or str(ln[0]) == "narrator") and str(ln[1]).length() > 12, "scene line %d" % i)
	check(str(Data.CHAPTERS[0]["title"]) == "The Grand Foyer", "chapter 1 title")
	check(str(Data.CHAPTERS[5]["title"]) == "The Silver Screen", "chapter 6 title")


func _test_scene_generation() -> void:
	var a = ReelState.new()
	a.start_level(0, 0, 0)
	var b = ReelState.new()
	b.start_level(0, 0, 0)
	check(a.objects == b.objects and a.target_kinds == b.target_kinds, "scene deterministic")
	var c = ReelState.new()
	c.start_level(0, 1, 0)
	check(c.scene_seed == 2 and c.objects != a.objects, "chapter 1 scene 2 uses seed 2")
	for s in range(1, 25):
		var st = ReelState.new()
		st.start_level((s - 1) / 4, (s - 1) % 4, 0)
		check(st.objects.size() == 10, "ten objects seed %d" % s)
		check(st.target_kinds.size() == 5, "five targets seed %d" % s)
		var kind_seen := {}
		for ob in st.objects:
			kind_seen[str(ob["kind"])] = true
			check(not bool(ob["found"]), "object starts hidden seed %d" % s)
			var px := float(ob["x"])
			var py := float(ob["y"])
			check(px >= 0.079 and px <= 0.921 and py >= 0.149 and py <= 0.851, "object normalized bounds seed %d" % s)
			check(float(ob["scale"]) >= 0.85 and float(ob["scale"]) <= 1.15, "object scale range seed %d" % s)
			check(absf(float(ob["rot"])) <= 0.26, "object rotation range seed %d" % s)
		check(kind_seen.size() == 10, "ten distinct object kinds seed %d" % s)
		var target_seen := {}
		for kind in st.target_kinds:
			check(kind_seen.has(str(kind)), "target kind exists in scene seed %d" % s)
			check(not target_seen.has(str(kind)), "target kinds unique seed %d" % s)
			target_seen[str(kind)] = true
		check(st.found_count == 0 and st.taps == 0, "scene starts fresh seed %d" % s)
		# Objects should not sit directly on top of each other.
		for i in range(10):
			for j in range(i + 1, 10):
				var dx := float(st.objects[i]["x"]) - float(st.objects[j]["x"])
				var dy := float(st.objects[i]["y"]) - float(st.objects[j]["y"])
				check(dx * dx + dy * dy >= 0.012, "objects separated seed %d pair %d-%d" % [s, i, j])


func _test_tap_rules_and_hints() -> void:
	var st = ReelState.new()
	st.start_level(0, 0, 0)
	var h: Dictionary = st.find_hint()
	var hi := int(h["index"])
	check(hi >= 0 and hi < 10 and not bool(st.objects[hi]["found"]), "opening hint targets hidden object")
	check(st.is_target_kind(str(st.objects[hi]["kind"])), "hint is one of the five targets")
	# A corner tap is far from every object.
	check(str(st.tap(0.0, 0.0)["result"]) == "miss", "far tap misses")
	check(st.found_count == 0 and st.taps == 1, "miss has no penalty beyond tap count")
	# Tap the hinted object exactly.
	var tx := float(st.objects[hi]["x"])
	var ty := float(st.objects[hi]["y"])
	var got: Dictionary = st.tap(tx, ty)
	check(str(got["result"]) == "found" and int(got["index"]) == hi, "hinted object found")
	check(st.found_count == 1 and bool(st.objects[hi]["found"]), "found state updated")
	check(st.goal_progress_text() == "FOUND 1 / 5", "progress text updates")
	var h2: Dictionary = st.find_hint()
	check(int(h2["index"]) != hi and int(h2["index"]) >= 0, "next hint advances to another object")
	# Tapping the already-found object is a harmless miss.
	check(str(st.tap(tx, ty)["result"]) == "miss", "already found object misses")
	check(st.found_count == 1, "miss does not alter found count")
	# Find the remaining four through hints.
	var last_result := ""
	for _i in range(4):
		var nxt := int(st.find_hint()["index"])
		check(nxt >= 0, "hint available while objects remain")
		var res: Dictionary = st.tap(float(st.objects[nxt]["x"]), float(st.objects[nxt]["y"]))
		last_result = str(res["result"])
		check(nxt == int(res["index"]), "hint object index matches tap result")
	check(last_result == "level_complete", "fifth find completes scene")
	check(st.level_complete and st.found_count == 5, "scene marked complete")
	check(str(st.tap(0.5, 0.5)["result"]) == "complete", "completed scene ignores taps")
	check(int(st.find_hint()["index"]) == -1, "no hint after completion")
	for ob in st.objects:
		if st.is_target_kind(str(ob["kind"])):
			check(bool(ob["found"]), "every target marked found")
		else:
			check(not bool(ob["found"]), "non-target never marked found")
	# object_at mirrors hit testing.
	var fresh = ReelState.new()
	fresh.start_level(2, 1, 0)
	var oh := int(fresh.find_hint()["index"])
	check(fresh.object_at(float(fresh.objects[oh]["x"]), float(fresh.objects[oh]["y"])) == oh, "object_at finds target")
	check(fresh.object_at(0.0, 0.0) == -1, "object_at returns -1 off target")


func _test_all_scenes_solvable() -> void:
	for ci in range(6):
		for li in range(4):
			var st = ReelState.new()
			st.start_level(ci, li, 0)
			var ok := true
			for _k in range(5):
				var idx := int(st.find_hint()["index"])
				if idx < 0:
					ok = false
					break
				var r: Dictionary = st.tap(float(st.objects[idx]["x"]), float(st.objects[idx]["y"]))
				if str(r.get("result", "")) != "found" and str(r.get("result", "")) != "level_complete":
					ok = false
					break
			check(ok and st.level_complete and st.found_count == 5, "all five targets findable in scene %d-%d" % [ci + 1, li + 1])


func _test_choices_and_endings() -> void:
	var s = ReelState.new()
	s.start_new_game()
	check(s.choose("open") == "invalid", "cannot choose before chapter ends")
	var picks := ["open", "open", "seal", "open", "open", "seal"]
	for ci in range(6):
		check(s.chapter_index == ci, "at chapter %d" % ci)
		s.chapter_complete = true
		var got: String = s.choose(picks[ci])
		if ci < 5:
			check(got == "chosen", "chapter %d choice accepted" % ci)
		else:
			check(got == "open", "four open choices trigger open ending")
		check(s.choose("seal") == "invalid", "second choice in same chapter rejected")
		var nxt: String = s.advance_after_choice()
		if ci < 5:
			check(nxt == "next_chapter" and s.chapter_index == ci + 1 and s.level_index == 0 and not s.chapter_complete, "advance to chapter %d" % (ci + 1))
		else:
			check(nxt == "ending" and s.is_finished() and s.ending == "open", "final advance leads to open ending")
	check(s.open_count() == 4, "open count four")
	var t = ReelState.new()
	t.start_new_game()
	for ci in range(6):
		t.chapter_complete = true
		var cid := "open" if ci < 3 else "seal"
		t.choose(cid)
		t.advance_after_choice()
	check(t.ending == "seal" and t.open_count() == 3, "three open choices trigger seal ending")
	check(Data.OPEN_NEEDED == 4, "threshold is four of six")
	check(t.is_finished(), "seal ending counts as finished")


func _test_save_load_and_corruption() -> void:
	var st = ReelState.new()
	st.start_level(1, 2, 0)
	var hi := int(st.find_hint()["index"])
	st.tap(float(st.objects[hi]["x"]), float(st.objects[hi]["y"]))
	st.tap(0.0, 0.0)
	var snap: Dictionary = st.serialize()
	var re = ReelState.new()
	check(re.load_dict(snap), "load accepts serialized state")
	check(re.chapter_index == 1 and re.level_index == 2, "load restores chapter and scene")
	check(re.objects == st.objects and re.target_kinds == st.target_kinds, "load restores objects and targets")
	check(re.found_count == st.found_count and re.taps == st.taps and re.total_finds == st.total_finds, "load restores counters")
	check(re.goal_progress_text() == "FOUND 1 / 5", "load restores progress text")
	# A partially found scene can be resumed and finished.
	for _k in range(4):
		var nxt := int(re.find_hint()["index"])
		re.tap(float(re.objects[nxt]["x"]), float(re.objects[nxt]["y"]))
	check(re.level_complete and re.found_count == 5, "loaded scene finishes through remaining hints")
	# Pending chapter choice survives save/load.
	var c = ReelState.new()
	c.start_new_game()
	c.chapter_complete = true
	c.choose("open")
	var cr = ReelState.new()
	cr.load_dict(c.serialize())
	check(cr.chapter_complete and cr.choice_made() and cr.choices == ["open"], "pending choice preserved")
	# Ending survives save/load.
	var e = ReelState.new()
	e.start_new_game()
	for ci in range(6):
		e.chapter_complete = true
		e.choose("open")
		e.advance_after_choice()
	var er = ReelState.new()
	er.load_dict(e.serialize())
	check(er.ending == "open" and er.is_finished(), "ending preserved")
	# Corrupt payloads do not crash and rebuild a valid scene.
	for bad in [{}, {"objects": [1, 2], "target_kinds": [], "chapter_index": 99, "level_index": -5}, {"objects": [], "target_kinds": ["key", "key"], "chapter_index": 2, "level_index": 3}, {"chapter_index": "x", "level_index": 999, "found_count": 99}]:
		var b = ReelState.new()
		check(b.load_dict(bad), "corrupt dict still returns true")
		check(b.objects.size() == 10 and b.target_kinds.size() == 5, "corrupt dict rebuilt to valid scene")
		check(b.found_count >= 0 and b.found_count <= 5, "corrupt dict found count valid")
		check(b.chapter_index >= 0 and b.chapter_index < 6 and b.level_index >= 0 and b.level_index < 4, "corrupt dict chapter indices valid")
	check(ReelState.new().load_dict("not a dict") == false, "non-dict rejected")


func _test_meta_state() -> void:
	var path := "user://silver_rules_test.json"
	if FileAccess.file_exists(path):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
	var m = MetaState.new(path)
	check(m.get_setting("sound_on") == true and m.get_setting("reduce_motion") == false, "default settings")
	m.set_setting("reduce_motion", true)
	m.save_progress(ReelState.new())
	check(m.seen_characters.has("evelyn") and m.seen_characters.has("victor"), "chapter 0 cast marked seen")
	check(not m.seen_characters.has("vivienne") and not m.seen_characters.has("preston"), "later cast hidden at chapter 0")
	check(m.has_progress(), "progress stored")
	var m2 = MetaState.new(path)
	m2.load_save()
	check(m2.get_setting("reduce_motion") == true, "setting persists")
	check(m2.seen_characters == m.seen_characters, "cast persists")
	check(m2.has_progress() and int(m2.load_progress()["chapter_index"]) == 0, "progress persists")
	m2.mark_ending("open")
	check(m2.has_ending("open"), "ending marked")
	check(not m2.has_ending("bogus"), "unknown ending not marked")
	m2.reset_all()
	var m3 = MetaState.new(path)
	m3.load_save()
	check(not m3.has_progress() and m3.get_setting("reduce_motion") == false, "reset clears save")
	if FileAccess.file_exists(path):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(path))