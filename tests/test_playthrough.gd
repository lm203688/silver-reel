extends SceneTree
## Drives the real Main scene through title, menus, 24 hidden-object scenes,
## both ending thresholds and all major overlays using the same handlers as touch input.

const Data = preload("res://scripts/data.gd")

var checks := 0
var failures := 0
var main: Node


func check(cond: bool, label: String) -> void:
	checks += 1
	if not cond:
		failures += 1
		print("FAIL ", label)


func _initialize() -> void:
	OS.set_environment("DECK_TEST", "1")
	_run.call_deferred()


func _run() -> void:
	var path := "user://silver_reel_test_save.json"
	if FileAccess.file_exists(path):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
	main = load("res://scenes/Main.tscn").instantiate()
	root.add_child(main)
	await process_frame
	await process_frame
	_test_title_and_overlays()
	_test_new_game_and_board_controls()
	_test_full_campaign_open_ending()
	_test_continue_and_menu_settings()
	_test_restart_chapter_and_sealed_ending()
	print("PLAYTHROUGH ", "PASS" if failures == 0 else "FAIL", " ", checks, " checks, ", failures, " failures")
	main.queue_free()
	await process_frame
	if FileAccess.file_exists(path):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
	quit(0 if failures == 0 else 1)


func _test_title_and_overlays() -> void:
	check(main.screen == "title", "starts on title")
	check(main.overlay_kind == "title", "title overlay open")
	check(main.scene_view.visible == false and main.board_view.visible == false, "gameplay hidden on title")
	check(main._title_cta_text() == "BEGIN THE EVENING", "fresh CTA")
	main._on_open_howto()
	check(main.overlay_kind == "howto", "howto opens")
	main._on_sub_back()
	check(main.overlay_kind == "title", "howto returns to title")
	main._on_open_characters()
	check(main.overlay_kind == "characters", "characters opens")
	check(main.overlay_vbox.get_child_count() >= 6, "characters lists the cast")
	main._on_sub_back()
	check(main.overlay_kind == "title", "characters returns to title")
	main._on_open_settings()
	check(main.overlay_kind == "settings", "settings opens")
	check(main.meta.get_setting("reduce_motion") == false, "motion default off")
	main._on_toggle_setting("reduce_motion")
	check(main.meta.get_setting("reduce_motion") == true, "reduce motion toggled")
	check(main.backdrop.reduce_motion == true and main.board_view.reduce_motion == true and main.scene_view.reduce_motion == true, "motion applied to all views")
	main._on_toggle_setting("high_contrast")
	check(main.meta.get_setting("high_contrast") == true and main.backdrop.high_contrast == true and main.board_view.high_contrast == true, "high contrast applied")
	main._on_toggle_setting("large_text")
	check(main.meta.get_setting("large_text") == true, "large text toggled")
	main._on_toggle_setting("sound_on")
	check(main.meta.get_setting("sound_on") == false, "sound toggled off")
	main._on_toggle_setting("reduce_motion")
	main._on_toggle_setting("high_contrast")
	main._on_toggle_setting("large_text")
	main._on_toggle_setting("sound_on")
	check(main.meta.get_setting("sound_on") == true, "sound restored")
	main._on_sub_back()
	check(main.overlay_kind == "title", "settings returns to title")


func _hint_object() -> Dictionary:
	main._on_hint_pressed()
	var idx: int = main.board_view.hint_index
	return main.state.objects[idx] if idx >= 0 else {}


func _test_new_game_and_board_controls() -> void:
	main._on_title_primary()
	check(main.screen == "game", "game screen after begin")
	check(main.state.chapter_index == 0 and main.state.level_index == 0, "state fresh")
	check(main.overlay_kind == "chapter_intro", "chapter intro opens")
	check(main.board_view.mouse_filter == Control.MOUSE_FILTER_IGNORE, "board locked during chapter intro")
	check(main.scene_view.visible == true and main.board_view.visible == true, "scene and board visible under intro")
	var locked_ob: Dictionary = main.state.objects[int(main.state.find_hint()["index"])]
	main._on_scene_point(float(locked_ob["x"]), float(locked_ob["y"]))
	check(main.state.found_count == 0, "tap ignored while intro open")
	main._on_chapter_begin()
	check(main.overlay_kind == "", "intro closes")
	check(main.board_view.mouse_filter == Control.MOUSE_FILTER_STOP, "board unlocked")
	check(main.chapter_label.text.contains("CHAPTER I"), "header chapter label")
	check(main.chapter_title_label.text == "The Grand Foyer", "chapter title shown")
	check(main.goal_title_label.text == "The Unlit Marquee", "first scene name shown")
	check(main.scene_counter_label.text == "SCENE 1 / 24", "scene counter shown")
	check(main.goal_step_label.text == "SCENE 1 OF 24", "scene step shown")
	check(main.scene_view.left_id == "evelyn" and main.scene_view.right_id == "victor", "scene cast starts evelyn and victor")
	check(main.speaker_label.text == "EVELYN MARLOW", "speaker label")
	check(main.board_view.state == main.state, "board view bound to state")
	var first_hint_idx := int(main.state.find_hint()["index"])
	main._on_hint_pressed()
	check(main.board_view.hint_index == first_hint_idx, "hint highlights first target object")
	check(main.info_label.text.contains("glowing ring"), "hint info shown")
	# Stray tap misses with no penalty.
	main._on_scene_point(0.0, 0.0)
	check(main.last_result == "miss" and main.state.found_count == 0, "stray tap misses")
	check(main.state.taps == 1, "miss increments tap count only")
	check(main.info_label.text.contains("Nothing there"), "miss info shown")
	# Valid find through the real handler.
	var target: Dictionary = _hint_object()
	main._on_scene_point(float(target["x"]), float(target["y"]))
	check(main.last_result == "found" and main.state.found_count == 1, "hinted object found")
	check(main.goal_progress_label.text == "FOUND 1 / 5", "progress label updates")
	check(main.info_label.text.contains("Found the"), "found info updates")
	check(main.board_view.flash_time > 0.0, "found flash triggered")
	# The same point is now an empty miss.
	var old_x := float(target["x"])
	var old_y := float(target["y"])
	main._on_scene_point(old_x, old_y)
	check(main.last_result == "miss" and main.state.found_count == 1, "re-tapping found spot misses")
	# Hint advances to a different object.
	main._on_hint_pressed()
	check(main.board_view.hint_index >= 0 and main.board_view.hint_index != first_hint_idx, "hint advances after find")
	# Menu open locks board.
	main._on_menu_pressed()
	check(main.overlay_kind == "menu" and main.board_view.mouse_filter == Control.MOUSE_FILTER_IGNORE, "menu locks board")
	main._on_resume()
	check(main.overlay_kind == "" and main.board_view.mouse_filter == Control.MOUSE_FILTER_STOP, "resume unlocks board")


func _finish_scene_easy() -> void:
	if main.overlay_kind == "chapter_intro":
		main._on_chapter_begin()
	for _k in range(10):
		var idx := int(main.state.find_hint()["index"])
		if idx < 0:
			break
		var ob: Dictionary = main.state.objects[idx]
		main._on_scene_point(float(ob["x"]), float(ob["y"]))
	if main.overlay_kind != "level_complete":
		check(false, "expected level_complete overlay, got " + str(main.overlay_kind))
		return
	check(main.last_result == "level_complete", "scene completes via real handler")
	main._on_complete_next()


func _test_full_campaign_open_ending() -> void:
	_finish_scene_easy()
	check(main.state.level_index == 1, "advances to scene 2")
	check(main.state.found_count == 0 and not main.state.level_complete, "new scene builds fresh")
	check(main.goal_title_label.text == "The Box Office Window", "scene 2 name shown")
	check(main.overlay_kind == "", "next scene unlocks board")
	check(main.board_view.mouse_filter == Control.MOUSE_FILTER_STOP, "board unlocked for scene 2")
	for _i in range(3):
		_finish_scene_easy()
	check(main.overlay_kind == "choice", "chapter I choice opens after fourth scene")
	check(main.state.chapter_complete, "state chapter complete")
	check(main.board_view.mouse_filter == Control.MOUSE_FILTER_IGNORE, "board locked under choice")
	main._on_choice("open")
	check(main.state.choice_made() and main.state.choices == ["open"], "open recorded")
	check(main.overlay_kind == "chapter_outro", "chapter outro opens")
	main._on_outro_continue()
	check(main.overlay_kind == "chapter_intro", "chapter II intro opens")
	check(main.state.chapter_index == 1 and main.state.level_index == 0, "chapter II loaded")
	main._on_chapter_begin()
	check(main.overlay_kind == "", "chapter II begins")
	check(main.scene_view.chapter_index == 1, "scene chapter updated")
	check(main.speaker_label.text == "THE SILVER REEL", "chapter II narrator speaker label")
	check(main.goal_title_label.text == "The Rewind Bench", "chapter II first scene name")
	# Choices: open, seal, open, open, seal, open -> 4 opens total.
	var choices := ["seal", "open", "open", "seal", "open"]
	for ci in range(1, 6):
		for _i in range(4):
			_finish_scene_easy()
		check(main.overlay_kind == "choice", "chapter %d choice opens" % (ci + 1))
		var cid: String = choices[ci - 1]
		main._on_choice(cid)
		check(main.overlay_kind == "chapter_outro", "chapter %d outro opens" % (ci + 1))
		if ci < 5:
			main._on_outro_continue()
			check(main.overlay_kind == "chapter_intro", "next chapter intro")
			main._on_chapter_begin()
	check(main.state.ending == "open", "open ending computed")
	check(main.state.open_count() == 4, "four open choices")
	main._on_outro_continue()
	check(main.overlay_kind == "ending", "ending overlay opens")
	check(main.state.is_finished() == true, "state finished")
	var text_found := false
	for child in main.overlay_vbox.get_children():
		if child is Label and child.text.contains("SHOW THE REEL"):
			text_found = true
	check(text_found, "open ending title shown")
	check(main.meta.has_ending("open"), "ending recorded in meta")
	main._on_ending_title()
	check(main.screen == "title" and main.overlay_kind == "title", "ending returns to title")
	check(main._title_cta_text() == "BEGIN AGAIN", "finished CTA changes")


func _test_continue_and_menu_settings() -> void:
	main._on_title_primary()
	check(main.screen == "game" and main.state.chapter_index == 0 and main.state.ending == "", "begin again resets state")
	check(main.overlay_kind == "chapter_intro", "new game shows chapter intro")
	main._on_chapter_begin()
	_finish_scene_easy()
	check(main.state.level_index == 1, "progressed to scene 2")
	main._on_menu_pressed()
	check(main.overlay_kind == "menu", "menu opens")
	check(main.board_view.mouse_filter == Control.MOUSE_FILTER_IGNORE, "board locked under menu")
	main._on_menu_settings()
	check(main.overlay_kind == "settings", "settings opens from menu")
	main._on_toggle_setting("reduce_motion")
	check(main.meta.get_setting("reduce_motion") == true, "motion toggled in game settings")
	main._on_toggle_setting("reduce_motion")
	main._on_sub_back()
	check(main.overlay_kind == "menu", "settings back to menu")
	main._on_resume()
	check(main.overlay_kind == "", "resume closes overlay")
	check(main.board_view.mouse_filter == Control.MOUSE_FILTER_STOP, "resume unlocks board")
	check(main.state.level_index == 1, "resume keeps scene progress")
	main._on_menu_pressed()
	main._on_menu_howto()
	check(main.overlay_kind == "howto", "howto opens from menu")
	main._on_sub_back()
	check(main.overlay_kind == "menu", "howto back to menu")
	main._on_resume()
	main._on_menu_pressed()
	main._on_menu_title()
	check(main.screen == "title" and main.overlay_kind == "title", "menu title returns")
	check(main._title_cta_text() == "CONTINUE CHAPTER I", "continue CTA shown")
	main._on_title_primary()
	check(main.screen == "game" and main.state.level_index == 1, "continue resumes progress")
	check(main.overlay_kind == "", "continue re-enters board without replaying intro")
	check(main.board_view.mouse_filter == Control.MOUSE_FILTER_STOP, "continue unlocks board")


func _test_restart_chapter_and_sealed_ending() -> void:
	main._on_menu_pressed()
	main._on_restart_chapter()
	check(main.state.level_index == 0 and main.state.found_count == 0, "restart chapter resets scene")
	check(main.overlay_kind == "chapter_intro", "restart shows intro")
	main._on_chapter_begin()
	check(main.overlay_kind == "", "restart begins")
	main._on_menu_pressed()
	main._on_menu_title()
	check(main.screen == "title", "final title")
	main._on_new_game()
	check(main.state.chapter_index == 0 and main.state.level_index == 0, "new game from title resets")
	main._on_chapter_begin()
	var choices := ["open", "open", "seal", "seal", "seal", "seal"]
	for ci in range(6):
		for _i in range(4):
			_finish_scene_easy()
		check(main.overlay_kind == "choice", "sealed run chapter %d choice" % (ci + 1))
		main._on_choice(choices[ci])
		if ci < 5:
			main._on_outro_continue()
			check(main.overlay_kind == "chapter_intro", "sealed run next intro %d" % (ci + 1))
			main._on_chapter_begin()
	check(main.state.ending == "seal", "two open choices trigger seal ending")
	main._on_outro_continue()
	check(main.overlay_kind == "ending", "sealed ending overlay opens")
	var seal_title := false
	for child in main.overlay_vbox.get_children():
		if child is Label and child.text.contains("KEEP IT IN THE CAN"):
			seal_title = true
	check(seal_title, "sealed ending title shown")
	check(main.meta.has_ending("seal"), "seal ending recorded in meta")
	main._on_ending_title()
	check(main._title_cta_text() == "BEGIN AGAIN", "sealed ending returns to finished title")