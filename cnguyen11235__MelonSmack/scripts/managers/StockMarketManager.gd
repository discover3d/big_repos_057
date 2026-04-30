extends Node

signal stock_price_changed(symbol: String, new_price: float)
signal stock_purchased(symbol: String, quantity: int, total_cost: float)
signal stock_sold(symbol: String, quantity: int, total_revenue: float)

var stocks: Array = []
var portfolio = {"cash": 0.0, "holdings": {}}

class Stock:
	var symbol: String
	var name: String
	var price: float
	var base_price: float
	var volatility: float
	var trend: float
	var sector: String

class Portfolio:
	var cash: float = 0.0
	var holdings: Dictionary = {} # symbol -> quantity
var price_update_timer: float = 0.0
var price_update_interval: float = 5.0

var stock_data = [
	{"symbol": "TECHG", "name": "Tech Giant Corp", "base_price": 150.0, "volatility": 0.15, "sector": "Technology"},
	{"symbol": "AIINC", "name": "AI Innovations Inc", "base_price": 80.0, "volatility": 0.25, "sector": "Technology"},
	{"symbol": "SPACEX", "name": "Space Exploration Co", "base_price": 200.0, "volatility": 0.30, "sector": "Aerospace"},
	{"symbol": "CRYPTO", "name": "Blockchain Solutions", "base_price": 45.0, "volatility": 0.40, "sector": "Cryptocurrency"},
	{"symbol": "ENERGY", "name": "Green Energy Corp", "base_price": 60.0, "volatility": 0.20, "sector": "Energy"},
	{"symbol": "BIOTECH", "name": "Biotech Innovations", "base_price": 120.0, "volatility": 0.25, "sector": "Healthcare"}
]

func _ready():
	_initialize_stocks()
	_initialize_portfolio()
	print("StockMarketManager initialized")

func _process(delta):
	price_update_timer += delta
	if price_update_timer >= price_update_interval:
		_update_stock_prices()
		price_update_timer = 0.0

func _initialize_stocks():
	for data in stock_data:
		var stock = Stock.new()
		stock.symbol = data["symbol"]
		stock.name = data["name"]
		stock.base_price = data["base_price"]
		stock.price = data["base_price"]
		stock.volatility = data["volatility"]
		stock.trend = 0.0
		stock.sector = data["sector"]
		stocks.append(stock)

func _initialize_portfolio():
	portfolio["cash"] = GameStateManager.get_money()
	for stock in stocks:
		portfolio["holdings"][stock.symbol] = 0

func _update_stock_prices():
	for stock in stocks:
		# Random price movement based on volatility
		var change_percent = randf_range(-stock.volatility, stock.volatility)
		
		# Apply trend
		change_percent += stock.trend * 0.1
		
		# Update price
		stock.price *= (1.0 + change_percent)
		stock.price = max(stock.price, stock.base_price * 0.1) # Minimum 10% of base price
		
		# Gradually decay trend
		stock.trend *= 0.95
		
		stock_price_changed.emit(stock.symbol, stock.price)

func buy_stock(symbol: String, quantity: int) -> bool:
	var stock = _get_stock_by_symbol(symbol)
	if not stock:
		return false
		
	var total_cost = stock.price * quantity
	if GameStateManager.spend_money(total_cost):
		portfolio["holdings"][symbol] += quantity
		stock_purchased.emit(symbol, quantity, total_cost)
		return true
	return false

func sell_stock(symbol: String, quantity: int) -> bool:
	if portfolio["holdings"][symbol] >= quantity:
		var stock = _get_stock_by_symbol(symbol)
		if not stock:
			return false
			
		var total_revenue = stock.price * quantity
		portfolio["holdings"][symbol] -= quantity
		GameStateManager.add_money(total_revenue)
		stock_sold.emit(symbol, quantity, total_revenue)
		return true
	return false

func _get_stock_by_symbol(symbol: String) -> Stock:
	for stock in stocks:
		if stock.symbol == symbol:
			return stock
	return null

func get_stock_price(symbol: String) -> float:
	var stock = _get_stock_by_symbol(symbol)
	if stock:
		return stock.price
	return 0.0

func get_portfolio_value() -> float:
	var total_value = 0.0
	for symbol in portfolio["holdings"]:
		var quantity = portfolio["holdings"][symbol]
		var price = get_stock_price(symbol)
		total_value += quantity * price
	return total_value

func get_stock_holdings(symbol: String) -> int:
	return portfolio["holdings"].get(symbol, 0)

func get_all_stocks() -> Array:
	return stocks

# Market events
func trigger_market_event(event_type: String):
	match event_type:
		"tech_boom":
			_apply_sector_boost("Technology", 0.2)
			UIManager.show_notification("Tech Boom! Technology stocks surge!", Color.GREEN)
		"market_crash":
			_apply_market_crash(0.15)
			UIManager.show_notification("Market Crash! All stocks decline!", Color.RED)
		"energy_crisis":
			_apply_sector_boost("Energy", 0.3)
			UIManager.show_notification("Energy Crisis! Energy stocks rise!", Color.YELLOW)

func _apply_sector_boost(sector: String, boost: float):
	for stock in stocks:
		if stock.sector == sector:
			stock.trend += boost

func _apply_market_crash(decline: float):
	for stock in stocks:
		stock.trend -= decline

# News events that affect specific stocks
func _on_random_market_event():
	var event_chance = randf()
	
	if event_chance < 0.05: # 5% chance
		var events = ["tech_boom", "market_crash", "energy_crisis"]
		var event = events[randi() % events.size()]
		trigger_market_event(event)
