extends Node

@onready var pause_screen = load(Registry.UID.pause_screen).instantiate()
@onready var ui: CanvasLayer = load(Registry.UID.ui).instantiate()
var canvas_layer = CanvasLayer.new()

const DEFAULT_TIME: int = 160
var time_left: int = DEFAULT_TIME

enum STATES {
	DEFAULT,
	STARTED,
	PLAYER_TURN,
	PLAYER_TURN_ANIMATION,
	DRACULA_TURN,
	DRACULA_TURN_ANIMATION,
	LOST,
	WON
}
var old_state: STATES = STATES.DEFAULT
var state: STATES = STATES.DEFAULT

enum DRACULA_SABOTAGES {
	BLINDNESS,
	DECOY,
	STEAL,
	TIME_DRAIN,
	INTIMIDATE
}
var dracula_sabotages: Array[DRACULA_SABOTAGES] = []
var items: Array[String] = ["stake", "garlic", "crucifix", "holy_water", "candle"]

var dracula_health: int = 10
var damage: int = 1
var block_next_attack: bool = false
var blinded: bool = false
var blinded_timer: int = 0

func _ready() -> void:
	add_child(canvas_layer)
	canvas_layer.layer = 5
	canvas_layer.add_child(ui)
	canvas_layer.add_child(pause_screen)
	
	pause_screen.hide()
	process_mode = Node.PROCESS_MODE_ALWAYS
	
	EventBus.player_item_animation_ended.connect(player_animation_end)
	EventBus.dracula_sabotage_ended.connect(dracula_sabotage_ended)
	

func _process(_d) -> void:
	if Input.is_action_just_pressed("ui_cancel"):
		if get_tree().paused:
			get_tree().paused = false
			pause_screen.hide()
			Util.mouse_captured()
		else:
			get_tree().paused = true
			pause_screen.show()
			Util.mouse_visible()
	
	if state != old_state:
		state_changed()

func state_changed() -> void:
	if state == old_state: return
	
	var changed_state: STATES = state
	old_state = state
	
	match changed_state:
		STATES.STARTED:
			start_game()
		STATES.PLAYER_TURN:
			start_player_turn()
		STATES.DRACULA_TURN:
			start_dracula_turn()
		STATES.LOST:
			win()
		STATES.WON:
			lose()

func start_game() -> void:
	time_left = DEFAULT_TIME
	state = STATES.PLAYER_TURN
	
	EventBus.set_stopwatch.emit(time_left)

func start_player_turn() -> void:
	if not get_tree().get_first_node_in_group("main").item_slots_occupation.has(true): 
		spawn_item_hand()

func start_dracula_turn() -> void:
	if dracula_sabotages.size() <= 0:
		spawn_dracula_sabotages()
	
	await get_tree().create_timer(1.5).timeout
	dracula_sabotage(dracula_sabotages.pick_random())

func lose() -> void:
	pass

func win() -> void:
	pass

func reset() -> void:
	pass

func tick_timer() -> void:
	time_left -= 5
	
	if time_left <= 0:
		state = STATES.LOST
	EventBus.set_stopwatch.emit(time_left)

func spawn_item(item_name: String) -> void:
	if not Registry.UID.has(item_name): return
	
	var item: Item = load(Registry.UID[item_name]).instantiate()
	item.item_name = item_name
	
	EventBus.add_item.emit(item)

func spawn_item_hand() -> void:
	for i in range(3):
		get_tree().create_timer(0.5 * (i + 1)).timeout.connect(spawn_item.bind(items.pick_random()))
		
func use_item(item_name: String, item_index: int) -> void:
	get_tree().get_first_node_in_group("main").remove_item(item_index)
	state = STATES.PLAYER_TURN_ANIMATION
	
	match item_name:
		"stake":
			dracula_health -= damage
			damage = 1
		"garlic":
			damage = 2
		"candle":
			time_left += 20
		"crucifix":
			block_next_attack = true
		"holy_water":
			pass
	
	blinded_timer -= 1
	if blinded_timer <= 0:
		blinded = false
		EventBus.player_unblind.emit()
	
	EventBus.player_item_animation.emit(item_name)

func player_animation_end() -> void:
	state = STATES.DRACULA_TURN
	tick_timer()

func skip_turn() -> void:
	state = STATES.DRACULA_TURN
	tick_timer()

func spawn_dracula_sabotages() -> void:
	dracula_sabotages = []
	for i in range(3):
		dracula_sabotages.append(DRACULA_SABOTAGES.values().pick_random())

func dracula_sabotage(sabotage: DRACULA_SABOTAGES) -> void:
	state = STATES.DRACULA_TURN_ANIMATION
	
	match sabotage:
		DRACULA_SABOTAGES.BLINDNESS:
			EventBus.dracula_sabotage_animation.emit("blindness")
			EventBus.player_blinded.emit()
			blinded = true
			blinded_timer = 2
		DRACULA_SABOTAGES.DECOY:
			EventBus.dracula_sabotage_animation.emit("decoy")
		DRACULA_SABOTAGES.STEAL:
			EventBus.dracula_sabotage_animation.emit("steal")
		DRACULA_SABOTAGES.TIME_DRAIN:
			EventBus.dracula_sabotage_animation.emit("time_drain")
		DRACULA_SABOTAGES.INTIMIDATE:
			EventBus.dracula_sabotage_animation.emit("intimidate")

func dracula_sabotage_ended() -> void:
	state = STATES.PLAYER_TURN
	tick_timer()
