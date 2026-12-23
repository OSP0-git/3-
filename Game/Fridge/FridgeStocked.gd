extends Node3D
## Дверца и выкладка. Нумерация с единицы, снизу вверх и слева направо.

@export var default_drink: PackedScene
@onready var player: AnimationPlayer = $Fridge/AnimationPlayer

var _opening := false

func set_open(opened: bool) -> void:
    if opened == _opening:
        return
    var reversing := player.is_playing()
    var progress := 0.0
    if reversing:
        progress = player.current_animation_position / player.current_animation_length
    _opening = opened
    player.play(&"Open" if opened else &"Close")
    if reversing:
        player.seek((1.0 - progress) * player.current_animation_length, true)

func _slot(level: int, column: int) -> Node3D:
    return get_node_or_null("Stock/Level%d/Slot%d" % [level, column]) as Node3D

func remove_drink(level: int, column: int) -> bool:
    var place := _slot(level, column)
    if place == null or place.get_child_count() == 0:
        return false
    var item := place.get_child(0)
    place.remove_child(item)
    item.queue_free()
    return true

func put_drink(level: int, column: int, drink: PackedScene = null) -> bool:
    var place := _slot(level, column)
    if place == null or place.get_child_count() > 0:
        return false
    if drink == null:
        drink = default_drink
    if drink == null or not drink.can_instantiate():
        return false
    var item := drink.instantiate()
    if not item is Node3D:
        item.free()
        return false
    place.add_child(item)
    item.position = Vector3.ZERO
    return true
