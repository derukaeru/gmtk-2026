extends Node

signal add_item(item: Item)
signal set_stopwatch(time: int)

signal player_item_animation(item_name: String)
signal player_item_animation_ended

signal dracula_sabotage_animation(sabotage_name: String)
signal dracula_sabotage_ended

signal player_blinded
signal player_unblind

signal dracula_take_item
signal remove_item(index: int)
