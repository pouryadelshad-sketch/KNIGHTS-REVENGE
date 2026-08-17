extends Node2D
const END_CUTSCENE = preload("res://scenes/end_cutscene.tscn")
@onready var animated_sprite_2d: AnimatedSprite2D = $AnimatedSprite2D
@onready var animation_player: AnimationPlayer = $AnimationPlayer
@onready var sprite_2d: Sprite2D = $Sprite2D
@onready var label: Label = $Sprite2D/Label
@onready var boss_music: AudioStreamPlayer = $BossMusic
@onready var death_sound: AudioStreamPlayer = $DeathSound
@onready var swing_audio: AudioStreamPlayer = $SwingAudio


# --- MONOLOGUE AUDIO REFERENCE ---
@onready var death_voice: AudioStreamPlayer2D = $DeathVoice

# --- CONFIGURABLE STATS ---
@export var max_health: int = 30
@export var chase_speed: float = 65.0
@export var tired_duration: float = 2.5
@export var target_scale: Vector2 = Vector2(1, 1) 
@export_multiline var death_dialogue: String = "NOOOO IMPOSSIBLE...."
var current_health: int = max_health
var player: Node2D = null
var original_position: Vector2 = Vector2.ZERO
var direction = 1

# --- STATE MANAGEMENT ---
enum BossState { INACTIVE, INTRO_APPEAR, INTRO_WAITING, INTRO_ROAR, FIGHT_LOOP, DYING }
var current_state: BossState = BossState.INACTIVE

var is_invulnerable: bool = true  
var can_move: bool = false        

# --- GHOST THREAD SAFETY SYSTEM ---
var combat_instance_id: int = 0

func _ready() -> void:
	current_health = max_health
	player = get_tree().get_first_node_in_group("player")
	
	# Save his exact starting position so he can teleport back on reset
	original_position = global_position
	
	# Remain dormant until the entry trigger is crossed
	visible = false
	set_process(false)

func _process(delta: float) -> void:
	if current_state == BossState.DYING:
		return

	if player and current_state != BossState.INACTIVE:
		animated_sprite_2d.flip_h = player.global_position.x < global_position.x

	if can_move and player:
		var target_x = player.global_position.x
		global_position.x = move_toward(global_position.x, target_x, chase_speed * delta)

# --- RESPAWN / RESET FUNCTION ---
func reset_boss() -> void:
	print("GLOBAL SYSTEM: Resetting boss completely...")
	
	# Overwrites the tracking token so any active ghost loops immediately drop dead
	combat_instance_id += 1
	
	boss_music.stop()
	current_state = BossState.INACTIVE
	current_health = max_health
	is_invulnerable = true
	can_move = false
	visible = false
	global_position = original_position
	sprite_2d.visible = false
	sprite_2d.scale = Vector2.ZERO
	label.visible_ratio = 0.0
	
	# Hard stop all active layout streams
	animation_player.stop()
	animated_sprite_2d.stop()
	
	# Toggle monitoring off/on to instantly flush out old collision data
	$TriggerArea.set_deferred("monitoring", false)
	$ProximityArea.set_deferred("monitoring", false)
	$TriggerArea.set_deferred("monitoring", true)
	$ProximityArea.set_deferred("monitoring", true)
	
	set_process(false)

# --- TRIGGER AREAS ---
func _on_trigger_area_body_entered(body: Node2D) -> void:
	if current_state == BossState.INACTIVE and (body.is_in_group("player") or body.name == "player"):
		current_state = BossState.INTRO_APPEAR
		visible = true
		set_process(true)
		sprite_2d.visible = false
		sprite_2d.scale = Vector2.ZERO
		
		animated_sprite_2d.play("SummonAppear")
		await animated_sprite_2d.animation_finished
		
		current_state = BossState.INTRO_WAITING
		animated_sprite_2d.play("SummonIdle")

func _on_proximity_area_body_entered(body: Node2D) -> void:
	if current_state == BossState.INTRO_WAITING and (body.is_in_group("player") or body.name == "player"):
		current_state = BossState.INTRO_ROAR
		
		animated_sprite_2d.play("Summon")
		boss_music.play()
		await animated_sprite_2d.animation_finished
		
		current_state = BossState.FIGHT_LOOP
		# Pass the dynamic token directly into the thread tracker
		run_combat_routine(combat_instance_id)

# --- COMBAT LOOP WITH GHOST THREAD PROTECTION ---
func run_combat_routine(id: int) -> void:
	while current_state == BossState.FIGHT_LOOP and id == combat_instance_id:
		is_invulnerable = true
		can_move = true
		
		# 3 Attacks
		for i in range(3):
			if current_state != BossState.FIGHT_LOOP or id != combat_instance_id: return
			swing_audio.play()
			animation_player.play("boss_attack")
			await animation_player.animation_finished
			
		# Spike Skill
		can_move = false
		if current_state != BossState.FIGHT_LOOP or id != combat_instance_id: return
		animation_player.play("skill")
		await animation_player.animation_finished
		
		# Tired State
		if current_state != BossState.FIGHT_LOOP or id != combat_instance_id: return
		is_invulnerable = false          
		animated_sprite_2d.play("idle")  
		
		await get_tree().create_timer(tired_duration).timeout

# --- DAMAGE INPUT (Area2D Bridge) ---
func _on_boss_hitbox_area_entered(area: Area2D) -> void:
	if area.is_in_group("player_attack") or "sword" in area.name.to_lower():
		take_damage(1)

func take_damage(amount: int = 1) -> void:
	if current_state == BossState.DYING: return
	
	if is_invulnerable:
		print("REAPER IMMUNE!")
		return
		
	current_health -= amount
	print("REAPER HP: ", current_health)
	
	if current_health <= 0:
		trigger_death_sequence()

# --- DEATH ---
func trigger_death_sequence() -> void:
	boss_music.stop()
	death_sound.play()
	current_state = BossState.DYING
	can_move = false
	is_invulnerable = true
	
	animation_player.stop()
	print("THE REAPER HAS BEEN SLAIN! Beginning final monologue...")
	
	# Mutes ambient soundtrack so voice is perfectly clear
	boss_music.stop()
	
	# 1. SETUP THE TEXT FIRST WHILE INVISIBLE
	sprite_2d.scale = Vector2.ZERO       
	label.visible_ratio = 0.0            
	label.text = death_dialogue          
	
	# 2. NOW TURN ON VISIBILITY
	sprite_2d.visible = true             
	
	# 3. THE BOUNCE POP UP TWEEN
	var tween = create_tween().set_parallel(false)
	tween.tween_property(sprite_2d, "scale", target_scale, 0.5)\
		.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	
	# --- PLAY MONOLOGUE VOICE CLIP HERE ---
	
	# 4. TYPEWRITER EFFECT
	tween.tween_property(label, "visible_ratio", 1.0, 2.0)
	
	# 5. THE READING WINDOW
	await get_tree().create_timer(4.0).timeout
	
	# 6. THE SCALE DOWN DISAPPEAR
	var fade_tween = create_tween()
	fade_tween.tween_property(sprite_2d, "scale", Vector2.ZERO, 0.3)\
		.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_IN)
	
	await fade_tween.finished
	sprite_2d.visible = false
	
	# 7. PHYSICAL REAPER DEATH ANIMATION
	animated_sprite_2d.play("death")
	await animated_sprite_2d.animation_finished
	
	# Instance our final cinematic overlay 
	var cutscene_instance = END_CUTSCENE.instantiate()
	get_tree().root.add_child(cutscene_instance)
	
	queue_free()
