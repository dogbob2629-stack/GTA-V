extends RefCounted
## Простая игровая экономика демонстрационного магазина.

const PRODUCT_CATALOG: Dictionary = {
	"water": {"name": "Вода", "price": 5, "stock": 8},
	"snack": {"name": "Перекус", "price": 8, "stock": 6},
	"juice": {"name": "Сок", "price": 7, "stock": 7},
}

var balance: int = 100
var basket: Array[String] = []
var stock: Dictionary = {}

func _init() -> void:
	for product_id in PRODUCT_CATALOG:
		stock[product_id] = int(PRODUCT_CATALOG[product_id]["stock"])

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
		stock[product_id] = maxi(0, int(stock.get(product_id, 0)) - int(purchased_counts[product_id]))
	balance -= total
	basket.clear()
	return {"success": true, "message": "Покупка оплачена: $%d" % total}
