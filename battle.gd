extends Node3D

const FULL_HIT_SPEED := 2.0
const HIT_GRACE := 0.6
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

func _ready() -> void:
	add_player($Roller)
	$PostProcess/DebugMenu.visibility_changed.connect(update_bar_visibility)
	$PostProcess.player_joined.connect(add_player)
	$Roller.contact_monitor = true
	$Roller.max_contacts_reported = 12
	$Roller.body_entered.connect(on_contact)
	$PostProcess.spawn_player_two()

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
			round_over = true
			break_shell(i)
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
		break_shell.call_deferred(loser)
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

func break_shell(loser: int) -> void:
	$HitTimer.stop()
	var broken := players[loser]
	broken.hide()
	broken.freeze = true
	broken.get_node("ShellShape").set_deferred(&"disabled", true)
	bars[loser].hide()
	if players.size() == 2:
		var winner := 1 - loser
		bars[winner].text = "P%d WINS" % (winner + 1)
	var pieces := BURST.instantiate() as CPUParticles3D
	add_child(pieces)
	pieces.position = broken.position
	pieces.emitting = true
	await get_tree().create_timer(1.6, false).timeout
	pieces.queue_free()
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
