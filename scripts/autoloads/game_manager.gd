extends Node

@onready var pause_screen = load(Registry.UID.pause_screen).instantiate()
var canvas_layer = CanvasLayer.new()

const DEFAULT_TIME: int = 120
var time_left: int = DEFAULT_TIME

enum STATES {
	DEFAULT,
	STARTED,
	PLAYER_TURN,
	DRACULA_TURN,
	LOST,
	WON
}
var old_state: STATES = STATES.DEFAULT
var state: STATES = STATES.PLAYER_TURN

func _ready() -> void:
	add_child(canvas_layer)
	canvas_layer.layer = 5
	canvas_layer.add_child(pause_screen)
	
	pause_screen.hide()
	process_mode = Node.PROCESS_MODE_ALWAYS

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
	state = STATES.PLAYER_TURN

func start_player_turn() -> void:
	pass

func start_dracula_turn() -> void:
	pass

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

func spawn_item(item_name: String) -> void:
	if not Registry.UID.has(item_name): return
	
	var item: Item = load(Registry.UID[item_name]).instantiate()
	item.item_name = item_name
	
	EventBus.add_item.emit(item)

func spawn_item_hand() -> void:
	for i in range(3):
		get_tree().create_timer(0.5 * (i + 1)).timeout.connect(spawn_item.bind("stake"))
		
func use_item(item_name: String) -> void:
	match item_name:
		pass
	
	state = STATES.DRACULA_TURN
