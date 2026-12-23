extends RefCounted
## Экономика магазина, инвентарь и локальное сохранение прогресса.

const SAVE_PATH := "user://player_save.json"
const SAVE_VERSION := 1
const PRODUCT_CATALOG: Dictionary = {
	"water": {"name": "Вода", "price": 5, "stock": 8},
	"snack": {"name": "Перекус", "price": 8, "stock": 6},
	"juice": {"name": "Сок", "price": 7, "stock": 7},
}

var balance: int = 100
var basket: Array[String] = []
var stock: Dictionary = {}
var inventory: Dictionary = {}

func _init() -> void:
	for product_id in PRODUCT_CATALOG:
		stock[product_id] = int(PRODUCT_CATALOG[product_id]["stock"])
		inventory[product_id] = 0

func add_to_basket(product_id: String) -> bool:
	if not PRODUCT_CATALOG.has(product_id):
		return false
	var already_reserved := 0
	for basket_product in basket:
		if basket_product == product_id:
			already_reserved += 1
	if int(stock.get(product_id, 0)) - already_reserved <= 0:
		return false
	basket.append(product_id)
	return true

func get_basket_count() -> int:
	return basket.size()

func get_basket_total() -> int:
	var total := 0
	for product_id in basket:
		total += int(PRODUCT_CATALOG[product_id]["price"])
	return total

func get_inventory_summary() -> String:
	var entries: Array[String] = []
	for product_id in PRODUCT_CATALOG:
		var count := int(inventory.get(product_id, 0))
		if count > 0:
			entries.append("%s ×%d" % [str(PRODUCT_CATALOG[product_id]["name"]), count])
	return ", ".join(entries) if not entries.is_empty() else "пусто"

func checkout() -> Dictionary:
	if basket.is_empty():
		return {"success": false, "message": "Корзина пуста"}
	var total := get_basket_total()
	if balance < total:
		return {"success": false, "message": "Недостаточно денег"}
	var purchased_counts: Dictionary = {}
	for product_id in basket:
		purchased_counts[product_id] = int(purchased_counts.get(product_id, 0)) + 1
	for product_id in purchased_counts:
		var count := int(purchased_counts[product_id])
		stock[product_id] = maxi(0, int(stock.get(product_id, 0)) - count)
		inventory[product_id] = int(inventory.get(product_id, 0)) + count
	balance -= total
	basket.clear()
	var saved := save_game()
	var message := "Покупка оплачена: $%d" % total
	if not saved:
		message += " (не удалось сохранить прогресс)"
	return {"success": true, "message": message, "saved": saved}

func save_game(path: String = SAVE_PATH) -> bool:
	var save_data := {
		"version": SAVE_VERSION,
		"balance": balance,
		"stock": stock,
		"inventory": inventory,
	}
	var file := FileAccess.open(path, FileAccess.WRITE)
	if file == null:
		return false
	file.store_string(JSON.stringify(save_data))
	file.close()
	return true

func load_game(path: String = SAVE_PATH) -> bool:
	if not FileAccess.file_exists(path):
		return false
	var file := FileAccess.open(path, FileAccess.READ)
	if file == null:
		return false
	var parsed: Variant = JSON.parse_string(file.get_as_text())
	file.close()
	if not parsed is Dictionary:
		return false
	var data: Dictionary = parsed
	if int(data.get("version", -1)) != SAVE_VERSION:
		return false
	if not _is_non_negative_integer(data.get("balance", null)):
		return false
	if not data.get("stock") is Dictionary or not data.get("inventory") is Dictionary:
		return false
	var loaded_stock: Dictionary = {}
	var loaded_inventory: Dictionary = {}
	for product_id in PRODUCT_CATALOG:
		var stock_value: Variant = data["stock"].get(product_id, null)
		var inventory_value: Variant = data["inventory"].get(product_id, null)
		if not _is_non_negative_integer(stock_value):
			return false
		if not _is_non_negative_integer(inventory_value):
			return false
		loaded_stock[product_id] = int(stock_value)
		loaded_inventory[product_id] = int(inventory_value)
	balance = int(data["balance"])
	stock = loaded_stock
	inventory = loaded_inventory
	basket.clear()
	return true


func _is_non_negative_integer(value: Variant) -> bool:
	var value_type := typeof(value)
	if value_type != TYPE_INT and value_type != TYPE_FLOAT:
		return false
	var number := float(value)
	return number >= 0.0 and number == floor(number)
