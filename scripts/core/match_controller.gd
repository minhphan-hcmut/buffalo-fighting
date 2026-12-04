class_name MatchController
extends Node3D
## Authoritative local/host match simulation and shared InputFrame entry point.
## Owns the match phase, timer, pause and win rules; delegates the rest:
## ArenaBuilder/ArenaBounds (arena), CombatResolver (hits), ClashSystem (horn lock),
## MatchInput (local input) and MatchNetwork (LAN).

signal match_started(level_id: StringName)
signal combat_event(event_name: StringName, source_slot: int, target_slot: int, value: float)
signal resource_changed(slot: int, spirit: float, stamina: float)
signal match_ended(winner_slot: int, end_reason: StringName)
signal snapshot_changed(snapshot: Dictionary)

const BUFFALO := preload("res://scenes/buffalo.tscn")
const AI_CONTROL := preload("res://scripts/ai/ai_controller.gd")
const HUD := preload("res://scripts/ui/hud.gd")

var level_id: StringName = &"L01"
var mode: StringName = &"SOLO"
var phase: StringName = &"READY"
var end_reason: StringName = &"NONE"
var winner_slot := 0
var remaining_time := 0.0
var countdown_time := 0.0
var tick := 0
var hitstop_ticks := 0
var finished := false
var paused := false
var player: Buffalo
var opponent: Buffalo
var ai
var hud
var network: Node
var match_seed := 0
var mud_zones: Array[StringName] = []
var training: Dictionary = {}
var local_slot := 1
var combat := CombatResolver.new(self)
var clash := ClashSystem.new(self)
var outro := MatchOutro.new(self)
var local_input := MatchInput.new()
## Null outside LAN.
var lan: MatchNetwork
var vfx: MatchVFX
var rumble: MatchRumble
var replay: MatchReplay
## Live CLASH state, empty when no CLASH is running (see ClashSystem.active).
var active_clash: Dictionary:
	get:
		return clash.active
	set(value):
		clash.active = value
## True once the match is over and its outro has played; the result screen waits for this.
var result_ready: bool:
	get:
		return finished and (replay == null or not replay.active) and outro.is_done()


func _ready() -> void:
	mode = SessionState.mode
	level_id = SessionState.level_id
	if SessionState.training and mode == &"SOLO":
		training = SessionState.training_config()
	network = get_node_or_null("/root/NetworkManager")
	if mode == &"LAN" and network == null:
		mode = &"SOLO"
		level_id = &"L01"
	MatchInput.configure()
	var level := _level_config()
	if not _valid_level_config(level):
		push_error("Match startup stopped because level '%s' has invalid configuration" % level_id)
		set_physics_process(false)
		return
	mud_zones.assign(level.get("mud_zones", []))
	ArenaBuilder.build(self, mud_zones)
	var spawn_x := GameBalance.get_number("buffalo_spawn_offset_x", 10.0)
	player = spawn_buffalo(Vector3(-spawn_x, 0.0, 0.0), 1, Color("#B6453B"), "06", "GIÁP ĐÔNG")
	opponent = spawn_buffalo(Vector3(spawn_x, 0.0, 0.0), 2, Color("#33546D"), level["opponent_number"], level["opponent_giap"])
	player.rotation.y = -PI / 2.0
	opponent.rotation.y = PI / 2.0
	player.camera_yaw = player.rotation.y
	opponent.camera_yaw = opponent.rotation.y
	local_slot = 1 if mode != &"LAN" or network.is_host else 2
	$CameraRig.setup(player if local_slot == 1 else opponent)
	rumble = get_node("/root/JoyRumble") as MatchRumble
	rumble.setup(self)
	if mode == &"LAN":
		lan = MatchNetwork.new(self, network)
		lan.connect_signals()
	else:
		ai = Node.new()
		ai.set_script(AI_CONTROL)
		ai.actor = opponent
		ai.target = player
		ai.profile = StringName(level.get("ai_profile", "EASY"))
		add_child(ai)
	hud = CanvasLayer.new()
	hud.set_script(HUD)
	hud.controller = self
	add_child(hud)
	match_ended.connect(hud.show_result)
	match_ended.connect(_on_match_ended)
	combat_event.connect(_on_combat_event)
	vfx = MatchVFX.new()
	vfx.name = "MatchVFX"
	add_child(vfx)
	var audio_service := get_node("/root/GameAudio") as FestivalAudio
	for cue: String in audio_service.settings.get("cues", {}):
		audio_service.stream_for(cue)
	start_countdown()
	var crowd := CrowdReaction.new()
	crowd.name = "CrowdReaction"
	add_child(crowd)
	var dressing := get_node_or_null("Dressing")
	crowd.setup(self, dressing.get_meta("crowd_material") as ShaderMaterial if dressing != null and dressing.has_meta("crowd_material") else null)
	var handlers := ReleaseHandlers.new()
	add_child(handlers)
	handlers.setup(self)
	var audio := Node.new()
	audio.set_script(preload("res://scripts/core/match_audio.gd"))
	add_child(audio)
	replay = MatchReplay.new()
	replay.name = "MatchReplay"
	add_child(replay)
	replay.completed.connect(outro.start)


func _notification(what: int) -> void:
	if what in [NOTIFICATION_APPLICATION_FOCUS_OUT, NOTIFICATION_WM_WINDOW_FOCUS_OUT]:
		if SessionState.auto_pause_enabled and mode == &"SOLO" and phase in [&"COUNTDOWN", &"PLAYING"] and not finished and not paused:
			request_pause_from_menu()


func _input(event: InputEvent) -> void:
	if replay != null and replay.skip(event):
		get_viewport().set_input_as_handled()
		return
	if phase == &"RESULT" and outro.skip(event):
		get_viewport().set_input_as_handled()
		return
	if not event.is_action_pressed("ui_cancel"):
		return
	if phase == &"RESULT":
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
		get_viewport().set_input_as_handled()
		if mode == &"LAN" and result_ready:
			hud.return_to_menu()
		return
	if phase != &"PLAYING" and not (mode == &"SOLO" and phase == &"COUNTDOWN"):
		return
	# Closing settings preserves the current Solo/LAN pause state and opener.
	if is_instance_valid(hud) and hud.close_settings_if_open():
		get_viewport().set_input_as_handled()
		return

	if mode == &"LAN":
		_request_lan_pause(not paused)
	else:
		_set_paused(not paused)
	get_viewport().set_input_as_handled()


func request_pause_from_menu() -> void:
	if mode == &"LAN":
		_request_lan_pause(not paused)
		return
	_set_paused(true)


func resume_from_menu() -> void:
	if mode == &"LAN":
		_request_lan_pause(false)
		return
	_set_paused(false)


## LAN pause needs the peer's consent: ask the host and show the waiting overlay.
func _request_lan_pause(requested_state: bool) -> void:
	network.request_pause(requested_state)
	hud.show_pause_wait(requested_state)


func _set_paused(is_paused: bool) -> void:
	paused = is_paused
	if paused and is_instance_valid(rumble):
		rumble.stop()
	$CameraRig.gameplay_enabled = not paused
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE if paused else Input.MOUSE_MODE_CAPTURED
	if is_instance_valid(hud):
		if paused:
			hud.show_pause()
		else:
			local_input.arm_release_gates()
			hud.hide_pause()


func _on_pause_request_received(peer_id: int, requested_state: bool) -> void:
	if not finished and is_instance_valid(hud):
		hud.show_pause_confirmation(peer_id, requested_state)


func _on_pause_state_changed(is_paused: bool) -> void:
	if not finished:
		_set_paused(is_paused)


func _on_combat_event(event_name: StringName, source_slot: int, target_slot: int, value: float) -> void:
	$CameraRig.trigger_shake(event_name)
	if is_instance_valid(vfx):
		vfx.on_combat_event(event_name, source_slot, target_slot)
	if lan == null or not lan.is_client():
		if (mode == &"LAN" or SessionState.hitstop_enabled) and event_name in [&"HORN_HIT", &"DASH_HIT"]:
			hitstop_ticks = maxi(hitstop_ticks, GameBalance.get_int("hitstop_hit_ticks"))
		elif (mode == &"LAN" or SessionState.hitstop_enabled) and event_name in [&"PARRY_SUCCESS", &"COUNTER_HIT", &"CLASH_START"]:
			hitstop_ticks = maxi(hitstop_ticks, GameBalance.get_int("hitstop_heavy_ticks"))
		if lan != null:
			network.send_event({"type": "COMBAT", "event": event_name, "source": source_slot, "target": target_slot, "value": value})


func _on_action_started(slot: int, action: StringName) -> void:
	combat_event.emit(StringName(String(action) + "_START"), slot, slot, 0.0)


func _level_config() -> Dictionary:
	var levels := DataFile.load_json("res://data/levels.json")
	if levels.is_empty():
		return {}
	if not training.is_empty():
		if not levels.get("LAN01", {}) is Dictionary:
			push_error("Missing required level 'LAN01' in res://data/levels.json")
			return {}
		var level: Dictionary = levels["LAN01"].duplicate(true)
		level.ai_profile = training.ai_profile
		return level
	var key := String(level_id) if levels.has(String(level_id)) else "L01"
	if not levels.get(key, null) is Dictionary:
		push_error("Missing or invalid level '%s' in res://data/levels.json" % key)
		return {}
	return levels[key]


func _valid_level_config(level: Dictionary) -> bool:
	return DataFile.validate_object(level, "level '%s' in res://data/levels.json" % level_id, {
		"opponent_number": TYPE_STRING,
		"opponent_giap": TYPE_STRING,
		"mud_zones": TYPE_ARRAY,
	})


func start_countdown() -> void:
	phase = &"COUNTDOWN"
	countdown_time = GameBalance.get_number("countdown_s", 3.0)
	remaining_time = GameBalance.get_number("match_duration_s", 90.0)
	match_seed = Time.get_ticks_msec()
	if is_instance_valid(ai):
		ai.rng.seed = match_seed
	local_input.arm_release_gates()


func announcer_active() -> bool:
	var elapsed := GameBalance.get_number("countdown_s", 3.0) - countdown_time
	var delay := GameBalance.get_number("announcer_intro_delay_s")
	return training.is_empty() and mode == &"SOLO" and phase == &"COUNTDOWN" and elapsed >= delay and elapsed < delay + GameBalance.get_number("announcer_intro_duration_s", 3.0)


func announcer_text() -> String:
	if not training.is_empty():
		return ""
	return Language.t("%s · %s gặp %s") % [Language.t(_level_config().get("title", String(level_id))), player.get_meta("announcer_name"), opponent.get_meta("announcer_name")]


func start_playing() -> void:
	if finished:
		return
	phase = &"PLAYING"
	remaining_time = GameBalance.get_number("match_duration_s", 90.0)
	match_started.emit(level_id)


func _physics_process(delta: float) -> void:
	if paused:
		return
	if finished:
		if replay != null and replay.active:
			return
		hitstop_ticks = 0
		outro.process(delta)
		if result_ready and is_instance_valid(outro.winner):
			$CameraRig.show_winner(outro.winner)
		return
	if phase == &"COUNTDOWN":
		local_input.update_release_gates()
		if lan != null and lan.is_client():
			return
		countdown_time -= delta
		if lan != null:
			lan.broadcast_snapshot(delta, get_snapshot())
		if countdown_time <= 0.0:
			start_playing()
		return
	if lan != null and lan.is_client():
		lan.upload_input(delta, _read_player_input())
		return
	if phase != &"PLAYING":
		return
	var player_frame := _read_player_input()
	simulate_tick(delta, player_frame)
	var snapshot := get_snapshot()
	snapshot_changed.emit(snapshot)
	if lan != null:
		if finished:
			lan.send_result(snapshot)
		else:
			lan.broadcast_snapshot(delta, snapshot)


## The only gameplay step; clients never call it. Frozen ticks still capture buffered edges.
func simulate_tick(delta: float, player_frame: InputFrame, opponent_frame: InputFrame = null) -> void:
	if lan != null and lan.is_client():
		return
	tick += 1
	_refill_training_stamina()
	if mode == &"SOLO" and not SessionState.hitstop_enabled:
		hitstop_ticks = 0
	if hitstop_ticks > 0:
		if opponent_frame == null:
			opponent_frame = lan.remote_frame if lan != null else InputFrame.new(2)
		player.buffer_input(player_frame)
		opponent.buffer_input(opponent_frame)
		hitstop_ticks -= 1
		return
	clash.tick_cooldown(delta)
	player.begin_input(player_frame)
	if opponent_frame == null:
		opponent_frame = _opponent_input(delta)
	opponent.begin_input(opponent_frame)
	player.update_facing(delta)
	opponent.update_facing(delta)
	player.update_timers(delta)
	opponent.update_timers(delta)
	player.advance_state(delta)
	opponent.advance_state(delta)
	if clash.is_active():
		clash.process(delta, player_frame, opponent_frame)
	else:
		_simulate_actor(player, player_frame, delta)
		_simulate_actor(opponent, opponent_frame, delta)
		ArenaBounds.constrain(player)
		ArenaBounds.constrain(opponent)
		ArenaBounds.separate(player, opponent)
		combat.resolve_attacks()
	if training.is_empty():
		remaining_time = maxf(0.0, remaining_time - delta)
	_refill_training_stamina()
	_emit_resources()
	_check_match_end()


func _process(delta: float) -> void:
	if lan != null and lan.is_client():
		lan.interpolate(delta)
	$CameraRig.set_clash_zoom(clash.is_active() and not finished)


## Clients display the host's fence predicate; no local re-evaluation of combat rules.
func presentation_pinned(actor: Buffalo) -> bool:
	if lan != null and lan.is_client():
		return bool(lan.pinned_slots.get(actor.slot, false))
	var other := opponent if actor == player else player
	return ArenaBounds.is_pinned(actor, (actor.global_position - other.global_position).normalized())


func _read_player_input() -> InputFrame:
	return local_input.read(local_slot, $CameraRig.yaw, tick)


## Slot 2 input: the AI in Solo, the latest client frame on a LAN host.
func _opponent_input(delta: float) -> InputFrame:
	if is_instance_valid(ai):
		return ai.build_input(delta)
	if lan != null:
		return lan.remote_frame
	return InputFrame.new(2)


func _simulate_actor(actor: Buffalo, frame: InputFrame, delta: float) -> void:
	var camera_forward := YawBasis.forward(frame.camera_yaw)
	var camera_right := YawBasis.right(frame.camera_yaw)
	var move_dir := actor.movement_world(frame, camera_forward, camera_right)
	var terrain_factor := 1.0
	if ArenaBounds.in_mud(actor.global_position, mud_zones):
		terrain_factor = GameBalance.get_number("mud_speed_factor", 0.8)
	actor.simulate_movement(delta, move_dir, terrain_factor)


func _refill_training_stamina() -> void:
	if training.is_empty():
		return
	opponent.stamina = GameBalance.get_number("stamina_max")
	if SessionState.training_unlimited_stamina:
		player.stamina = GameBalance.get_number("stamina_max")


func _check_match_end() -> void:
	if not training.is_empty():
		for actor: Buffalo in [player, opponent]:
			if actor.spirit <= GameBalance.get_number("training_spirit_refill_at"):
				actor.spirit = GameBalance.get_number("spirit_max")
				combat_event.emit(&"TRAINING_REFILL", actor.slot, actor.slot, 0.0)
		return
	if finished:
		return
	if player.spirit <= 0.0 and opponent.spirit <= 0.0:
		_finish_lot()
	elif player.spirit <= 0.0:
		_finish(2, &"FLEE")
	elif opponent.spirit <= 0.0:
		_finish(1, &"FLEE")
	elif remaining_time <= 0.0:
		clash.resolve_timeout()
		if is_equal_approx(player.spirit, opponent.spirit):
			_finish_lot()
		else:
			_finish(1 if player.spirit > opponent.spirit else 2, &"TIME")


func _finish_lot() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = match_seed
	_finish(1 if rng.randi_range(0, 1) == 0 else 2, &"LOT")


func _finish(winner: int, reason: StringName) -> void:
	if finished or not training.is_empty():
		return
	if replay != null and replay.eligible() and reason == &"FLEE":
		replay.capture(0.0)
	finished = true
	phase = &"RESULT"
	winner_slot = winner
	end_reason = reason
	player.freeze()
	opponent.freeze()
	if replay == null or not replay.start():
		outro.start()
	match_ended.emit(winner_slot, end_reason)


func _on_match_ended(winner: int, reason: StringName) -> void:
	SessionState.last_winner = winner
	SessionState.last_reason = reason
	if mode == &"SOLO" and winner == 1:
		SessionState.advance_after_win()


func _emit_resources() -> void:
	resource_changed.emit(1, player.spirit, player.stamina)
	resource_changed.emit(2, opponent.spirit, opponent.stamina)


func get_snapshot() -> Dictionary:
	return {
		"tick": tick,
		"hitstop_ticks": hitstop_ticks,
		"phase": phase,
		"remaining_ms": int(remaining_time * 1000.0),
		"countdown_ms": int(countdown_time * 1000.0),
		"winner_slot": winner_slot,
		"end_reason": end_reason,
		"clash_active": clash.is_active(),
		"lock_balance": float(clash.active.get("lock_balance", 0.0)),
		"clash_time_left": maxf(0.0, GameBalance.get_number("lock_max_s") - float(clash.active.get("time", 0.0))) if clash.is_active() else 0.0,
		"players": [_actor_snapshot(player), _actor_snapshot(opponent)]
	}


func _actor_snapshot(actor: Buffalo) -> Dictionary:
	return {
		"slot": actor.slot,
		"position": Vector2(actor.position.x, actor.position.z),
		"facing": Vector2(actor.facing.x, actor.facing.z),
		"spirit": actor.spirit,
		"stamina": actor.stamina,
		"action": actor.state_name(),
		"state_time": actor.state_time,
		"state_duration": actor.state_duration,
		"counter_window": actor.counter_window,
		"counter_attack": actor.counter_attack,
		"pinned": presentation_pinned(actor),
		"hooking": actor.clash_hooked
	}


func spawn_buffalo(at: Vector3, actor_slot: int, color: Color, number: String, faction: String) -> Buffalo:
	var actor := BUFFALO.instantiate() as Buffalo
	actor.slot = actor_slot
	actor.position = at
	add_child(actor)
	actor.action_started.connect(_on_action_started)
	var feedback := BuffaloFeedback.new()
	feedback.name = "CombatFeedback"
	actor.add_child(feedback)
	ArenaBuilder.add_identifier(actor, color, number, faction)
	return actor
