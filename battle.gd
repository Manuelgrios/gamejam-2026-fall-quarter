extends Node3D

const FULL_HIT_SPEED := 2.0
const HIT_GRACE := 0.6
const ROUND_SECONDS := 60.0
const COLORS := [Color("#ff5858"), Color("#62aaff")]
const BURST := preload("res://shell_burst.tscn")

@export var arena_bounds := AABB(Vector3(-8.91, -1.0, -8.91), Vector3(17.82, 21.0, 17.82))

var players: Array[RigidBody3D] = []
var health := [10.0, 10.0]
var speed := [0.0, 0.0]
var cracks: Array[ShaderMaterial] = []
var flashes: Array[Tween] = [null, null]
var bars: Array[Label3D] = []
var round_over := false

@onready var round_clock: Timer = $RoundClock
@onready var clock_label: Label = $PostProcess/RoundTime
@onready var pause_clock: CheckButton = $PostProcess/DebugMenu/Options/PauseClock
@onready var seconds_left: SpinBox = $PostProcess/DebugMenu/Options/SecondsLeft
@onready var homer_mode: CheckButton = $PostProcess/DebugMenu/Options/HomerMode
@onready var homer = $HomerRagdoll

func _ready() -> void:
	add_player($Roller)
	$PostProcess/DebugMenu.visibility_changed.connect(update_bar_visibility)
	$PostProcess.player_joined.connect(add_player)
	$Roller.contact_monitor = true
	$Roller.max_contacts_reported = 12
	$Roller.body_entered.connect(on_contact)
	$PostProcess.spawn_player_two()
	homer.set_hiding_spot($Homer, $Camera3D)
	start_clock()

func start_clock() -> void:
	pause_clock.set_pressed_no_signal(false)
	pause_clock.disabled = false
	seconds_left.hide()
	round_clock.paused = false
	round_clock.start(ROUND_SECONDS)
	show_time()

func _process(_delta: float) -> void:
	if not round_over:
		show_time()

func show_time() -> void:
	var seconds := ceili(round_clock.time_left)
	@warning_ignore("integer_division")
	clock_label.text = "%d:%02d" % [seconds / 60, seconds % 60]

func pause_round_clock(paused: bool) -> void:
	if not paused:
		seconds_left.apply()
	round_clock.paused = paused
	seconds_left.set_value_no_signal(ceili(round_clock.time_left))
	seconds_left.visible = paused

func change_seconds_left(seconds: float) -> void:
	if round_clock.paused and not round_over:
		round_clock.start(seconds)
		show_time()

func time_ran_out() -> void:
	if round_over:
		return
	show_time()
	var send_homer := homer_mode.button_pressed
	var losers: Array[int] = []
	if maxf(health[0], health[1]) <= 1.0 or (send_homer and health[0] == health[1]):
		losers = [0, 1]
	elif health[0] < health[1]:
		losers = [0]
	elif health[1] < health[0]:
		losers = [1]
	finish_round(losers, send_homer)

func add_player(player: RigidBody3D) -> void:
	var bar := preload("res://fighter_bar.tscn").instantiate() as Label3D
	bar.modulate = COLORS[players.size()]
	add_child(bar)
	bars.append(bar)
	var shell := player.find_child("Shell", true, false) as MeshInstance3D
	var material := preload("res://shell_damage.tres").duplicate_deep(Resource.DEEP_DUPLICATE_INTERNAL) as ShaderMaterial
	var outline := material.next_pass as StandardMaterial3D
	for part in ["Hat", "Hat Nub"]:
		player.find_child(part, true, false).material_overlay = outline
	shell.material_overlay = material
	cracks.append(material)
	players.append(player)
	update_bar_visibility()
	update_bars()

func _physics_process(_delta: float) -> void:
	for i in players.size():
		if not round_over and not arena_bounds.has_point(players[i].position):
			finish_round([i])
			return
		var velocity := players[i].linear_velocity
		speed[i] = Vector2(velocity.x, velocity.z).length()
		bars[i].position = players[i].position + Vector3.UP * 1.25

func update_bar_visibility() -> void:
	for i in players.size():
		bars[i].visible = $PostProcess/DebugMenu.visible and players[i].visible

func update_bars() -> void:
	for i in players.size():
		var filled := floori(health[i])
		var half := "╸" if health[i] > filled else ""
		bars[i].text = "P%d  " % (i + 1) + "━".repeat(filled) + half + "·".repeat(10 - filled - half.length())

func on_contact(body: Node) -> void:
	if round_over or players.size() < 2 or body != players[1]:
		return
	if maxf(speed[0], speed[1]) < 0.05:
		return
	if is_equal_approx(speed[0], speed[1]):
		return
	var winner := 0 if speed[0] > speed[1] else 1
	var loser := 1 - winner
	if flashes[loser] and flashes[loser].is_running():
		return
	players[loser].hits_taken += 1
	$HitSound.play()
	players[loser].call("cancel_spin", HIT_GRACE)
	var damage := 1.0 if speed[winner] >= FULL_HIT_SPEED else 0.5
	if health[loser] == 0.0:
		round_over = true
		var losers: Array[int] = [loser]
		finish_round.call_deferred(losers)
		return
	var outline := cracks[loser].next_pass as StandardMaterial3D
	outline.albedo_color.a = 1.0
	outline.grow_amount = 0.085
	flashes[loser] = create_tween().set_process_mode(Tween.TWEEN_PROCESS_PHYSICS)
	flashes[loser].set_parallel().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
	flashes[loser].tween_property(outline, "albedo_color:a", 0.0, HIT_GRACE)
	flashes[loser].tween_property(outline, "grow_amount", 0.0, HIT_GRACE)
	health[loser] = maxf(0, health[loser] - damage)
	cracks[loser].set_shader_parameter("damage", 1.0 - health[loser] / 10.0)
	update_bars()
	$HitTimer.start()
	bars[winner].text += "  HIT"
	bars[loser].text += "  −" + str(damage)

func finish_round(losers: Array[int], send_homer: bool = false) -> void:
	round_over = true
	round_clock.stop()
	pause_clock.disabled = true
	seconds_left.hide()
	$HitTimer.stop()

	update_bars()
	homer_mode.disabled = homer_mode.button_pressed
	if send_homer:
		homer.emerge()
	for loser in losers:
		if send_homer:
			await homer.approach(players[loser])
			$HitSound.play()
		break_shell(loser)

	if send_homer:
		homer.retreat()
	elif homer_mode.button_pressed:
		homer.emerge()
	$RoundReset.start()

func break_shell(loser: int) -> void:
	var broken := players[loser]
	health[loser] = 0.0
	cracks[loser].set_shader_parameter("damage", 1.0)
	broken.hide()
	broken.freeze = true
	broken.get_node("ShellShape").set_deferred(&"disabled", true)
	bars[loser].hide()
	var pieces := BURST.instantiate() as CPUParticles3D
	add_child(pieces)
	pieces.position = broken.position
	pieces.finished.connect(pieces.queue_free)
	pieces.emitting = true

func reset_round() -> void:
	for i in players.size():
		var player := players[i]
		player.hits_taken = 0
		player.freeze = false
		player.position = Vector3(-2.0 if i == 0 else 2.0, 0.885, 0)
		player.rotation = Vector3.ZERO
		player.linear_velocity = Vector3.ZERO
		player.angular_velocity = Vector3.ZERO
		player.call("cancel_spin", 0.0)
		player.set("balance", 0.0)
		player.set("wobble_angle", 0.0)
		player.get_node("ShellShape").disabled = false
		player.show()
		health[i] = 10.0
		speed[i] = 0.0
		cracks[i].set_shader_parameter("damage", 0.0)
	round_over = false
	update_bar_visibility()
	update_bars()
	homer_mode.disabled = false
	homer.hide_under_gif()
	start_clock()
