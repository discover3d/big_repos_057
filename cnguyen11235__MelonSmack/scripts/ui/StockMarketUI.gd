extends Control

@onready var back_button: Button = $MainContainer/LeftPanel/HeaderPanel/BackButton
@onready var cash_label = $MainContainer/LeftPanel/PortfolioOverview/VBoxContainer/CashLabel
@onready var portfolio_value_label = $MainContainer/LeftPanel/PortfolioOverview/VBoxContainer/PortfolioValueLabel
@onready var total_net_worth_label = $MainContainer/LeftPanel/PortfolioOverview/VBoxContainer/TotalNetWorthLabel
@onready var daily_change_label = $MainContainer/LeftPanel/PortfolioOverview/VBoxContainer/DailyChangeLabel
@onready var selected_stock_label = $MainContainer/LeftPanel/TradingActions/VBoxContainer/SelectedStockLabel
@onready var market_status_value = $MainContainer/CenterPanel/MarketOverview/VBoxContainer/MarketStatusContainer/MarketStatusValue
@onready var stocks_container = $MainContainer/CenterPanel/StocksList/VBoxContainer/ScrollContainer/StocksContainer
@onready var news_container = $MainContainer/RightPanel/MarketNews/VBoxContainer/NewsScrollContainer/NewsContainer
@onready var history_container = $MainContainer/RightPanel/TradingHistory/VBoxContainer/HistoryScrollContainer/HistoryContainer

var selected_stock_symbol: String = ""
var stock_cards: Array = []
var last_portfolio_value: float = 0.0
var trading_history: Array = []

func _ready():
	_connect_signals()
	_create_stock_cards()
	_update_ui()

func _connect_signals():
	back_button.pressed.connect(_on_back_button_pressed)
	StockMarketManager.stock_price_changed.connect(_on_stock_price_changed)
	StockMarketManager.stock_purchased.connect(_on_stock_purchased)
	StockMarketManager.stock_sold.connect(_on_stock_sold)
	EventManager.event_triggered.connect(_on_market_event)

func _on_back_button_pressed():
	UIManager.show_game_main()
	
func _process(delta):
	_update_ui()

func _update_ui():
	_update_portfolio_overview()
	_update_market_status()
	_update_stock_cards()

func _update_portfolio_overview():
	var cash = GameStateManager.get_money()
	var portfolio_value = StockMarketManager.get_portfolio_value()
	var net_worth = GameStateManager.get_net_worth()
	
	cash_label.text = "💰 Cash: %s" % UIManager.format_currency(cash)
	portfolio_value_label.text = "📊 Portfolio: %s" % UIManager.format_currency(portfolio_value)
	total_net_worth_label.text = "🏆 Net Worth: %s" % UIManager.format_currency(net_worth)
	
	# Calculate daily change
	var change = portfolio_value - last_portfolio_value
	var change_percent = 0.0
	if last_portfolio_value > 0:
		change_percent = (change / last_portfolio_value) * 100.0
	
	var change_color = Color.WHITE
	var change_icon = "📊"
	if change > 0:
		change_color = Color.GREEN
		change_icon = "📈"
	elif change < 0:
		change_color = Color.RED
		change_icon = "📉"
	
	daily_change_label.text = "%s Daily Change: %s (%.1f%%)" % [change_icon, UIManager.format_currency(change), change_percent]
	daily_change_label.add_theme_color_override("font_color", change_color)

func _update_market_status():
	var avg_change = 0.0
	var stock_count = 0
	
	for stock in StockMarketManager.get_all_stocks():
		var change_percent = ((stock.price - stock.base_price) / stock.base_price) * 100.0
		avg_change += change_percent
		stock_count += 1
	
	if stock_count > 0:
		avg_change /= stock_count
	
	var status_text = "📊 NEUTRAL"
	var status_color = Color.WHITE
	
	if avg_change > 5.0:
		status_text = "📈 BULLISH"
		status_color = Color.GREEN
	elif avg_change < -5.0:
		status_text = "📉 BEARISH"
		status_color = Color.RED
	elif avg_change > 0:
		status_text = "📈 POSITIVE"
		status_color = Color(0.7, 0.9, 0.7)
	elif avg_change < 0:
		status_text = "📉 NEGATIVE"
		status_color = Color(0.9, 0.7, 0.7)
	
	market_status_value.text = status_text
	market_status_value.add_theme_color_override("font_color", status_color)

func _create_stock_cards():
	# Clear existing cards
	for card in stock_cards:
		card.queue_free()
	stock_cards.clear()
	
	# Create cards for each stock
	for stock in StockMarketManager.get_all_stocks():
		var card = _create_stock_card(stock)
		stocks_container.add_child(card)
		stock_cards.append(card)

func _create_stock_card(stock) -> Control:
	var card = Panel.new()
	card.custom_minimum_size = Vector2(0, 60)
	
	var container = HBoxContainer.new()
	card.add_child(container)
	container.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	container.offset_left = 10
	container.offset_top = 5
	container.offset_right = -10
	container.offset_bottom = -5
	
	# Symbol and company name
	var symbol_container = VBoxContainer.new()
	symbol_container.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	container.add_child(symbol_container)
	
	var symbol_label = Label.new()
	symbol_label.text = "%s %s" % [_get_sector_icon(stock.sector), stock.symbol]
	symbol_label.add_theme_font_size_override("font_size", 16)
	symbol_label.add_theme_color_override("font_color", Color(0.9, 0.9, 1))
	symbol_container.add_child(symbol_label)
	
	var name_label = Label.new()
	name_label.text = stock.name
	name_label.add_theme_font_size_override("font_size", 12)
	name_label.add_theme_color_override("font_color", Color(0.7, 0.7, 0.8))
	symbol_container.add_child(name_label)
	
	# Price
	var price_label = Label.new()
	price_label.text = UIManager.format_currency(stock.price)
	price_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	price_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	price_label.add_theme_font_size_override("font_size", 16)
	container.add_child(price_label)
	
	# Change percentage
	var change_percent = ((stock.price - stock.base_price) / stock.base_price) * 100.0
	var change_label = Label.new()
	change_label.text = "%.1f%%" % change_percent
	change_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	change_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	change_label.add_theme_font_size_override("font_size", 14)
	
	var change_color = Color.WHITE
	if change_percent > 0:
		change_color = Color.GREEN
		change_label.text = "+" + change_label.text
	elif change_percent < 0:
		change_color = Color.RED
	change_label.add_theme_color_override("font_color", change_color)
	container.add_child(change_label)
	
	# Holdings
	var holdings = StockMarketManager.get_stock_holdings(stock.symbol)
	var holdings_label = Label.new()
	holdings_label.text = str(holdings)
	holdings_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	holdings_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	holdings_label.add_theme_font_size_override("font_size", 14)
	holdings_label.add_theme_color_override("font_color", Color(0.7, 0.9, 0.7))
	container.add_child(holdings_label)
	
	# Action buttons
	var actions_container = HBoxContainer.new()
	actions_container.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	container.add_child(actions_container)
	
	var select_button = Button.new()
	select_button.text = "📊"
	select_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	select_button.pressed.connect(_on_stock_selected.bind(stock.symbol))
	actions_container.add_child(select_button)
	
	var buy_button = Button.new()
	buy_button.text = "💵"
	buy_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	buy_button.pressed.connect(_on_buy_stock.bind(stock.symbol, 1))
	actions_container.add_child(buy_button)
	
	var sell_button = Button.new()
	sell_button.text = "💸"
	sell_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	sell_button.disabled = holdings == 0
	sell_button.pressed.connect(_on_sell_stock.bind(stock.symbol, 1))
	actions_container.add_child(sell_button)
	
	# Store references for updates
	card.set_meta("stock_symbol", stock.symbol)
	card.set_meta("price_label", price_label)
	card.set_meta("change_label", change_label)
	card.set_meta("holdings_label", holdings_label)
	card.set_meta("sell_button", sell_button)
	
	return card

func _update_stock_cards():
	for card in stock_cards:
		var symbol = card.get_meta("stock_symbol")
		var stock = _get_stock_by_symbol(symbol)
		if not stock:
			continue
			
		var price_label = card.get_meta("price_label")
		var change_label = card.get_meta("change_label")
		var holdings_label = card.get_meta("holdings_label")
		var sell_button = card.get_meta("sell_button")
		
		# Update price
		price_label.text = UIManager.format_currency(stock.price)
		
		# Update change
		var change_percent = ((stock.price - stock.base_price) / stock.base_price) * 100.0
		change_label.text = "%.1f%%" % change_percent
		
		var change_color = Color.WHITE
		if change_percent > 0:
			change_color = Color.GREEN
			change_label.text = "+" + change_label.text
		elif change_percent < 0:
			change_color = Color.RED
		change_label.add_theme_color_override("font_color", change_color)
		
		# Update holdings
		var holdings = StockMarketManager.get_stock_holdings(symbol)
		holdings_label.text = str(holdings)
		sell_button.disabled = holdings == 0

func _get_stock_by_symbol(symbol: String):
	for stock in StockMarketManager.get_all_stocks():
		if stock.symbol == symbol:
			return stock
	return null

func _get_sector_icon(sector: String) -> String:
	match sector:
		"Technology":
			return "💻"
		"Aerospace":
			return "🚀"
		"Cryptocurrency":
			return "₿"
		"Energy":
			return "⚡"
		"Healthcare":
			return "🏥"
		_:
			return "📈"

func _add_trading_history(action: String, symbol: String, quantity: int, price: float):
	var timestamp = Time.get_datetime_string_from_system()
	var total = quantity * price
	
	var history_item = {
		"timestamp": timestamp,
		"action": action,
		"symbol": symbol,
		"quantity": quantity,
		"price": price,
		"total": total
	}
	
	trading_history.append(history_item)
	_update_trading_history_display()

func _update_trading_history_display():
	# Clear existing history
	for child in history_container.get_children():
		child.queue_free()
	
	# Show last 10 transactions
	var recent_history = trading_history.slice(-10)
	recent_history.reverse()
	
	for item in recent_history:
		var history_card = _create_history_card(item)
		history_container.add_child(history_card)

func _create_history_card(item: Dictionary) -> Control:
	var card = Panel.new()
	card.custom_minimum_size = Vector2(0, 70)
	
	var vbox = VBoxContainer.new()
	card.add_child(vbox)
	vbox.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	vbox.offset_left = 8
	vbox.offset_top = 5
	vbox.offset_right = -8
	vbox.offset_bottom = -5
	
	var action_label = Label.new()
	var action_icon = "💵" if item["action"] == "BUY" else "💸"
	var action_color = Color.GREEN if item["action"] == "BUY" else Color.RED
	action_label.text = "%s %s %s" % [action_icon, item["action"], item["symbol"]]
	action_label.add_theme_font_size_override("font_size", 12)
	action_label.add_theme_color_override("font_color", action_color)
	vbox.add_child(action_label)
	
	var details_label = Label.new()
	details_label.text = "%d shares @ %s" % [item["quantity"], UIManager.format_currency(item["price"])]
	details_label.add_theme_font_size_override("font_size", 10)
	vbox.add_child(details_label)
	
	var total_label = Label.new()
	total_label.text = "Total: %s" % UIManager.format_currency(item["total"])
	total_label.add_theme_font_size_override("font_size", 10)
	total_label.add_theme_color_override("font_color", Color(0.7, 0.7, 0.8))
	vbox.add_child(total_label)
	
	return card

func _add_market_news(title: String, description: String, color: Color):
	var news_card = Panel.new()
	news_card.custom_minimum_size = Vector2(0, 80)
	
	var vbox = VBoxContainer.new()
	news_card.add_child(vbox)
	vbox.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	vbox.offset_left = 8
	vbox.offset_top = 5
	vbox.offset_right = -8
	vbox.offset_bottom = -5
	
	var title_label = Label.new()
	title_label.text = "📰 " + title
	title_label.add_theme_font_size_override("font_size", 12)
	title_label.add_theme_color_override("font_color", color)
	title_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	vbox.add_child(title_label)
	
	var desc_label = Label.new()
	desc_label.text = description
	desc_label.add_theme_font_size_override("font_size", 10)
	desc_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	vbox.add_child(desc_label)
	
	news_container.add_child(news_card)
	
	# Keep only last 8 news items
	if news_container.get_child_count() > 8:
		news_container.get_child(0).queue_free()

# Signal handlers
func _on_stock_price_changed(symbol: String, new_price: float):
	_update_stock_cards()

func _on_stock_purchased(symbol: String, quantity: int, total_cost: float):
	_add_trading_history("BUY", symbol, quantity, total_cost / quantity)
	UIManager.show_notification("Bought %d shares of %s" % [quantity, symbol], Color.GREEN)

func _on_stock_sold(symbol: String, quantity: int, total_revenue: float):
	_add_trading_history("SELL", symbol, quantity, total_revenue / quantity)
	UIManager.show_notification("Sold %d shares of %s" % [quantity, symbol], Color.YELLOW)

func _on_market_event(event_name: String, event_type: String):
	if event_type == "Market":
		_add_market_news(event_name, "Market event affecting stock prices", Color.ORANGE)

func _on_stock_selected(symbol: String):
	selected_stock_symbol = symbol
	selected_stock_label.text = "📈 Selected: %s" % symbol
	UIManager.show_notification("Selected %s for trading" % symbol, Color.CYAN)

func _on_buy_stock(symbol: String, quantity: int):
	if StockMarketManager.buy_stock(symbol, quantity):
		last_portfolio_value = StockMarketManager.get_portfolio_value()
	else:
		UIManager.show_notification("Cannot buy stock (insufficient funds)", Color.RED)

func _on_sell_stock(symbol: String, quantity: int):
	if StockMarketManager.sell_stock(symbol, quantity):
		last_portfolio_value = StockMarketManager.get_portfolio_value()
	else:
		UIManager.show_notification("Cannot sell stock (no holdings)", Color.RED)

# Quick trading handlers
func _on_quick_buy_pressed(quantity: int):
	if selected_stock_symbol.is_empty():
		UIManager.show_notification("Please select a stock first", Color.RED)
		return
	_on_buy_stock(selected_stock_symbol, quantity)

func _on_quick_sell_pressed(quantity: int):
	if selected_stock_symbol.is_empty():
		UIManager.show_notification("Please select a stock first", Color.RED)
		return
	_on_sell_stock(selected_stock_symbol, quantity)

func _on_sell_all_pressed():
	if selected_stock_symbol.is_empty():
		UIManager.show_notification("Please select a stock first", Color.RED)
		return
	
	var holdings = StockMarketManager.get_stock_holdings(selected_stock_symbol)
	if holdings > 0:
		_on_sell_stock(selected_stock_symbol, holdings)
	else:
		UIManager.show_notification("No shares to sell", Color.RED)
