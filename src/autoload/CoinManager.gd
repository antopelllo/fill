extends Node

signal coins_changed(coins: int)
signal coins_added(amount: int, coins: int)
signal coins_spent(amount: int, coins: int)
signal purchase_failed(required: int, missing: int)


func _ready() -> void:
	SaveManager.data_loaded.connect(_on_store_changed)
	SaveManager.data_reset.connect(_on_store_changed)
	_emit_current()


func get_coins() -> int:
	return maxi(0, int(SaveManager.get_root("coins", 0)))


func can_afford(amount: int) -> bool:
	return get_coins() >= maxi(0, amount)


func add_coins(amount: int) -> int:
	var current := get_coins()
	if amount <= 0:
		return current
	var new_total := current + amount
	SaveManager.set_root("coins", new_total, true)
	coins_changed.emit(new_total)
	coins_added.emit(amount, new_total)
	return new_total


func spend_coins(amount: int) -> bool:
	if amount <= 0:
		return true
	var current := get_coins()
	if current < amount:
		purchase_failed.emit(amount, amount - current)
		return false
	var new_total := current - amount
	SaveManager.set_root("coins", new_total, true)
	coins_changed.emit(new_total)
	coins_spent.emit(amount, new_total)
	return true


func _on_store_changed() -> void:
	_emit_current()


func _emit_current() -> void:
	coins_changed.emit(get_coins())
