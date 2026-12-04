class_name Buffalo
extends CharacterBody3D
## One fighting buffalo: SPIRIT/STAMINA, the action state machine (State), movement and
## the input buffer. Pure simulation: it never reads devices, plays sounds or draws.
## MatchController drives it once per tick through begin_input(), update_timers(),
## advance_state() and the start_*() actions; CombatResolver and ClashSystem apply hits.

signal action_started(slot: int, action: StringName)

enum State { NORMAL, GUARD, HORN_STARTUP, HORN_ACTIVE, HORN_RECOVERY, DASH_ACTIVE,
	DASH_RECOVERY, STUNNED, CLASH, FLEE, PARRY_ACTIVE, PARRY_RECOVERY }

const STATE_NAMES := {
	State.NORMAL: &"NORMAL",
	State.GUARD: &"GUARD",
	State.HORN_STARTUP: &"HORN_STARTUP",
	State.HORN_ACTIVE: &"HORN_ACTIVE",
	State.HORN_RECOVERY: &"HORN_RECOVERY",
	State.DASH_ACTIVE: &"DASH_ACTIVE",
	State.DASH_RECOVERY: &"DASH_RECOVERY",
	State.STUNNED: &"STUNNED",
	State.CLASH: &"CLASH",
	State.FLEE: &"FLEE",
	State.PARRY_ACTIVE: &"PARRY_ACTIVE",
	State.PARRY_RECOVERY: &"PARRY_RECOVERY"
}

var slot := 1
var spirit := 100.0
var stamina := 100.0
var state := State.NORMAL
var state_time := 0.0
var state_duration := 0.0
var attack_kind: StringName = &"NONE"
var facing := Vector3.FORWARD
var camera_yaw := 0.0
var input_frame := InputFrame.new()
var hit_targets: Dictionary = {}
var hit_invulnerability := 0.0
var stamina_regen_delay := 0.0
var horn_cooldown := 0.0
var dash_cooldown := 0.0
var parry_cooldown := 0.0
var counter_window := 0.0
var counter_attack := false
var attack_connected := false
var attack_serial := 0
var parry_recoil := false
var knockback := Vector3.ZERO
## Counts down after any impulse (stunning or not); separate() leaves such a buffalo's velocity alone.
var knockback_time := 0.0
var buffered_action: StringName = &"NONE"
var input_buffer_time := 0.0
var active := true
var guarding := false
var clash_partner: Buffalo
var clash_hook_time := 0.0
var clash_hooked := false
var clash_release_pressed := false
var clash_action: StringName = &"PUSH"

@onready var visual: Node3D = $Visual


func _ready() -> void:
	reset_combat()
	use_natural_skin(self)
	if slot == 2:
		dress_west(self)


## Gives the HERO model's body the natural water-buffalo hide. The export keeps a
## silver show skin (SKIN_02) on the body; the natural hide textures (same UV layout)
## are on the keratin material, so the body gets a renamed copy of it. Renamed so
## BuffaloFeedback, which finds the horns by "keratin", still picks the horns only.
static func use_natural_skin(root: Node) -> void:
	var body := root.find_child("HeroBody", true, false) as MeshInstance3D
	if body == null:
		return
	var natural: BaseMaterial3D
	for surface in body.mesh.get_surface_count():
		var material := body.get_active_material(surface) as BaseMaterial3D
		if material != null and material.resource_name.contains("keratin"):
			natural = material
	if natural == null:
		return
	for surface in body.mesh.get_surface_count():
		var material := body.get_active_material(surface) as BaseMaterial3D
		if material != null and material.resource_name.begins_with("SKIN"):
			var natural_material := natural.duplicate() as BaseMaterial3D
			natural_material.resource_name = "SKIN_01_Natural"
			body.set_surface_override_material(surface, natural_material)


## Adds the team rim (GDD 5.1: red side bright, blue side dark) to every surface of the
## model under `root` as an inverted-hull next pass. Imported (shared) materials are
## duplicated first so the two buffaloes never share an outline colour; per-instance
## overrides (natural hide, horn glow, Giáp Tây cloth) are kept so their owners still
## hold the live material. Call after those overrides are set.
static func add_team_outline(root: Node, color: Color) -> void:
	var shader := preload("res://assets/shaders/team_outline.gdshader")
	for node in root.find_children("*", "MeshInstance3D", true, false):
		var mesh_instance := node as MeshInstance3D
		if mesh_instance.mesh == null or not (mesh_instance.name.begins_with("Hero") or mesh_instance.name.begins_with("FACTION")):
			continue
		for surface in mesh_instance.mesh.get_surface_count():
			var material := mesh_instance.get_active_material(surface)
			if material == null or material.resource_name.contains("eyes"):
				continue
			if mesh_instance.get_surface_override_material(surface) == null:
				material = material.duplicate()
			var outline := ShaderMaterial.new()
			outline.shader = shader
			outline.set_shader_parameter("outline_color", color)
			outline.set_shader_parameter("outline_width", GameBalance.get_number("team_outline_width", 0.018))
			material.next_pass = outline
			mesh_instance.set_surface_override_material(surface, material)


## Swaps the cloth on the buffalo model under `root` to the blue Giáp Tây pattern. The
## model ships with the red Giáp Đông cloth, which slot 1 keeps.
static func dress_west(root: Node) -> void:
	var cloth := root.find_child("FACTION_Cloth_and_Belt", true, false) as MeshInstance3D
	if cloth != null:
		var material := cloth.get_active_material(0).duplicate() as BaseMaterial3D
		material.albedo_texture = load("res://assets/characters/buffalo_hero/faction_tay.png")
		cloth.set_surface_override_material(0, material)


func reset_combat() -> void:
	spirit = GameBalance.get_number("spirit_max", 100.0)
	stamina = GameBalance.get_number("stamina_max", 100.0)
	state = State.NORMAL
	state_time = 0.0
	state_duration = 0.0
	facing = -global_basis.z
	camera_yaw = rotation.y
	hit_targets.clear()
	hit_invulnerability = 0.0
	stamina_regen_delay = 0.0
	horn_cooldown = 0.0
	dash_cooldown = 0.0
	parry_cooldown = 0.0
	counter_window = 0.0
	counter_attack = false
	attack_connected = false
	attack_kind = &"NONE"
	parry_recoil = false
	knockback = Vector3.ZERO
	knockback_time = 0.0
	buffered_action = &"NONE"
	input_buffer_time = 0.0
	active = true
	guarding = false
	clash_partner = null
	velocity = Vector3.ZERO


## State for a snapshot action name, or -1 when the name is unknown.
static func state_from_name(action: StringName) -> int:
	for key in STATE_NAMES:
		if STATE_NAMES[key] == action:
			return key
	return -1


func state_name() -> StringName:
	return STATE_NAMES[state]


func forward() -> Vector3:
	return facing.normalized()


func is_committed() -> bool:
	return state == State.HORN_STARTUP or state == State.HORN_ACTIVE or state == State.DASH_ACTIVE


func is_attack_active() -> bool:
	return state == State.HORN_ACTIVE or state == State.DASH_ACTIVE


func begin_input(frame: InputFrame) -> void:
	input_frame = frame
	camera_yaw = frame.camera_yaw
	if not active or state == State.STUNNED or state == State.FLEE or state == State.CLASH:
		return
	if frame.guard_held and state == State.NORMAL and stamina >= GameBalance.get_number("guard_min_stamina", 10.0):
		guarding = true
		state = State.GUARD
	elif not frame.guard_held and state == State.GUARD:
		guarding = false
		state = State.NORMAL
	if (frame.parry_pressed or (buffered_action == &"PARRY" and input_buffer_time > 0.0)) and state in [State.NORMAL, State.GUARD]:
		if start_parry():
			buffered_action = &"NONE"
			input_buffer_time = 0.0
			return
	if guarding:
		if frame.parry_pressed:
			buffer_input(frame)
		return
	if state == State.NORMAL and buffered_action != &"NONE" and input_buffer_time > 0.0:
		var queued := buffered_action
		var started := (queued == &"HORN" and start_horn()) or (queued == &"DASH" and start_dash()) or (queued == &"PARRY" and start_parry())
		if started:
			buffered_action = &"NONE"
			input_buffer_time = 0.0
			return
	if state != State.NORMAL:
		buffer_input(frame)
		return
	if frame.parry_pressed:
		buffer_input(frame)
		return
	if frame.horn_pressed:
		if start_horn():
			return
		buffered_action = &"HORN"
		input_buffer_time = GameBalance.get_number("input_buffer_s")
		return
	if frame.dash_pressed:
		if not start_dash():
			buffered_action = &"DASH"
			input_buffer_time = GameBalance.get_number("input_buffer_s")


## Also used during hitstop: capture edges without starting actions or advancing the buffer.
func buffer_input(frame: InputFrame) -> void:
	if frame.horn_pressed or frame.dash_pressed or frame.parry_pressed:
		buffered_action = &"PARRY" if frame.parry_pressed else (&"HORN" if frame.horn_pressed else &"DASH")
		input_buffer_time = GameBalance.get_number("input_buffer_s")


func start_parry() -> bool:
	var cost := GameBalance.get_number("parry_stamina_cost")
	if not active or state not in [State.NORMAL, State.GUARD] or parry_cooldown > 0.0 or stamina < cost:
		return false
	consume_stamina(cost)
	parry_cooldown = GameBalance.get_number("parry_cooldown_s")
	counter_window = 0.0
	counter_attack = false
	guarding = false
	state = State.PARRY_ACTIVE
	state_time = 0.0
	state_duration = GameBalance.get_number("parry_active_s")
	attack_kind = &"NONE"
	action_started.emit(slot, &"PARRY")
	return true


func parry_success() -> void:
	state = State.NORMAL
	state_time = 0.0
	state_duration = 0.0
	counter_window = GameBalance.get_number("counter_window_s")


func start_horn() -> bool:
	var cost := GameBalance.get_number("horn_cost")
	if not active or state != State.NORMAL or horn_cooldown > 0.0 or stamina < cost:
		return false
	stamina -= cost
	stamina_regen_delay = GameBalance.get_number("stamina_regen_delay_s")
	horn_cooldown = GameBalance.get_number("horn_cooldown_s")
	state = State.HORN_STARTUP
	state_time = 0.0
	counter_attack = counter_window > 0.0
	counter_window = 0.0
	state_duration = GameBalance.get_number("counter_horn_startup_s" if counter_attack else "horn_startup_s")
	attack_kind = &"HORN"
	attack_connected = false
	attack_serial += 1
	hit_targets.clear()
	action_started.emit(slot, &"COUNTER" if counter_attack else attack_kind)
	return true


func start_dash() -> bool:
	var cost := GameBalance.get_number("dash_cost")
	if not active or state != State.NORMAL or dash_cooldown > 0.0 or stamina < cost:
		return false
	stamina -= cost
	stamina_regen_delay = GameBalance.get_number("stamina_regen_delay_s")
	dash_cooldown = GameBalance.get_number("dash_cooldown_s")
	state = State.DASH_ACTIVE
	state_time = 0.0
	state_duration = GameBalance.get_number("dash_active_s")
	attack_kind = &"DASH"
	counter_window = 0.0
	counter_attack = false
	attack_connected = false
	attack_serial += 1
	hit_targets.clear()
	velocity = forward() * GameBalance.get_number("dash_speed")
	action_started.emit(slot, attack_kind)
	return true


func begin_clash(partner: Buffalo) -> void:
	counter_window = 0.0
	counter_attack = false
	state = State.CLASH
	state_time = 0.0
	state_duration = GameBalance.get_number("lock_max_s")
	attack_kind = &"NONE"
	hit_targets.clear()
	guarding = false
	clash_partner = partner
	velocity = Vector3.ZERO
	knockback = Vector3.ZERO
	knockback_time = 0.0
	clash_hook_time = 0.0
	clash_hooked = false
	clash_release_pressed = false
	clash_action = &"PUSH"


func apply_stun(duration: float, impulse: Vector3) -> void:
	if not active:
		return
	guarding = false
	counter_window = 0.0
	parry_recoil = false
	state = State.STUNNED
	state_time = 0.0
	state_duration = duration
	knockback = impulse
	velocity = impulse
	knockback_time = GameBalance.get_number("knockback_time_s")


func receive_spirit(amount: float, impulse: Vector3, stun: bool = true) -> void:
	if not active:
		return
	counter_window = 0.0
	spirit = clampf(spirit - amount, 0.0, GameBalance.get_number("spirit_max", 100.0))
	if stun:
		apply_stun(GameBalance.get_number("hitstun_s"), impulse)
	else:
		velocity = impulse
		knockback_time = GameBalance.get_number("knockback_time_s")


func consume_stamina(amount: float) -> void:
	stamina = maxf(0.0, stamina - amount)
	stamina_regen_delay = GameBalance.get_number("stamina_regen_delay_s")
	if stamina <= 0.0 and guarding:
		guarding = false
		state = State.NORMAL


func update_timers(delta: float) -> void:
	horn_cooldown = maxf(0.0, horn_cooldown - delta)
	dash_cooldown = maxf(0.0, dash_cooldown - delta)
	parry_cooldown = maxf(0.0, parry_cooldown - delta)
	counter_window = maxf(0.0, counter_window - delta)
	hit_invulnerability = maxf(0.0, hit_invulnerability - delta)
	knockback_time = maxf(0.0, knockback_time - delta)
	stamina_regen_delay = maxf(0.0, stamina_regen_delay - delta)
	input_buffer_time = maxf(0.0, input_buffer_time - delta)
	if input_buffer_time <= 0.0:
		buffered_action = &"NONE"
	if state == State.GUARD:
		consume_stamina(GameBalance.get_number("guard_stamina_per_s") * delta)
	elif state != State.CLASH and stamina_regen_delay <= 0.0:
		stamina = minf(
			GameBalance.get_number("stamina_max"),
			stamina + GameBalance.get_number("stamina_regen_per_s") * delta
		)


func advance_state(delta: float) -> void:
	if state == State.NORMAL or state == State.GUARD or state == State.CLASH or state == State.FLEE:
		return
	state_time += delta
	if state_time + 0.000001 < state_duration:
		return
	match state:
		State.HORN_STARTUP:
			state = State.HORN_ACTIVE
			state_time = 0.0
			state_duration = GameBalance.get_number("horn_active_s")
		State.HORN_ACTIVE:
			state = State.HORN_RECOVERY
			state_time = 0.0
			state_duration = GameBalance.get_number("horn_recovery_s" if attack_connected else "horn_whiff_recovery_s")
			if not attack_connected:
				action_started.emit(slot, &"WHIFF")
		State.HORN_RECOVERY:
			state = State.NORMAL
			attack_kind = &"NONE"
		State.DASH_ACTIVE:
			state = State.DASH_RECOVERY
			state_time = 0.0
			state_duration = GameBalance.get_number("dash_recovery_s")
			velocity = Vector3.ZERO
		State.DASH_RECOVERY:
			state = State.NORMAL
			attack_kind = &"NONE"
		State.STUNNED:
			state = State.NORMAL
			knockback = Vector3.ZERO
			parry_recoil = false
		State.PARRY_ACTIVE:
			state = State.PARRY_RECOVERY
			state_time = 0.0
			state_duration = GameBalance.get_number("parry_whiff_recovery_s")
			action_started.emit(slot, &"WHIFF")
		State.PARRY_RECOVERY:
			state = State.NORMAL


func movement_world(frame: InputFrame, camera_forward: Vector3, camera_right: Vector3) -> Vector3:
	var move_dir := camera_forward * -frame.move.y + camera_right * frame.move.x
	move_dir.y = 0.0
	return move_dir.limit_length()


func simulate_movement(delta: float, move_dir: Vector3, terrain_factor: float) -> void:
	if not active or state == State.FLEE:
		return
	if parry_recoil and knockback_time > 0.0:
		velocity = knockback
		move_and_slide()
		return
	var desired := Vector3.ZERO
	if state == State.DASH_ACTIVE:
		desired = forward() * GameBalance.get_number("dash_speed")
	elif state == State.STUNNED:
		desired = Vector3.ZERO # knockback velocity decays at `deceleration` (GDD §3)
	elif state == State.CLASH:
		desired = Vector3.ZERO
	elif move_dir.length_squared() > 0.0001:
		var facing_dot := forward().dot(move_dir.normalized())
		var direction_factor := 1.0
		if facing_dot < -0.707:
			direction_factor = GameBalance.get_number("back_speed_multiplier")
		elif facing_dot < 0.707:
			direction_factor = GameBalance.get_number("strafe_speed_multiplier")
		var state_factor := 1.0
		if state == State.GUARD:
			state_factor = GameBalance.get_number("guard_speed_multiplier")
		elif state == State.HORN_STARTUP or state == State.HORN_ACTIVE:
			state_factor = GameBalance.get_number("horn_move_multiplier")
		elif state == State.HORN_RECOVERY:
			state_factor = GameBalance.get_number("horn_recovery_move_multiplier")
		elif state == State.PARRY_ACTIVE:
			state_factor = GameBalance.get_number("parry_move_multiplier")
		elif state == State.PARRY_RECOVERY:
			state_factor = GameBalance.get_number("parry_whiff_move_multiplier")
		desired = move_dir.normalized() * GameBalance.get_number("walk_speed") * direction_factor * state_factor * terrain_factor
	var rate := GameBalance.get_number("acceleration") if desired.length_squared() > 0.0 else GameBalance.get_number("deceleration")
	velocity.x = move_toward(velocity.x, desired.x, rate * delta)
	velocity.z = move_toward(velocity.z, desired.z, rate * delta)
	velocity.y = 0.0
	move_and_slide()
	if state == State.STUNNED:
		knockback = Vector3(velocity.x, 0.0, velocity.z)


func update_facing(delta: float) -> void:
	if not active or state in [State.STUNNED, State.CLASH, State.FLEE, State.DASH_ACTIVE, State.HORN_STARTUP, State.HORN_ACTIVE, State.PARRY_ACTIVE]:
		return
	var target_yaw := camera_yaw
	var max_step := GameBalance.get_angle("turn_rate_deg_s") * delta
	rotation.y = wrapf(rotation.y + clampf(angle_difference(rotation.y, target_yaw), -max_step, max_step), -PI, PI)
	facing = YawBasis.forward(rotation.y)


func mark_flee() -> void:
	active = false
	guarding = false
	state = State.FLEE
	velocity = Vector3.ZERO


func freeze() -> void:
	active = false
	velocity = Vector3.ZERO
	guarding = false
