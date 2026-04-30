extends Node

signal notification_shown(text: String, color: Color)

var notification_queue: Array[Dictionary] = []
var current_ui_phase: GameStateManager.GamePhase = GameStateManager.GamePhase.SOFTWARE_STARTUP

func _ready():
	GameStateManager.phase_changed.connect(_on_phase_changed)
	print("UIManager initialized")

func show_notification(text: String, color: Color = Color.WHITE, duration: float = 3.0):
	var notification = {
		"text": text,
		"color": color,
		"duration": duration,
		"timestamp": Time.get_unix_time_from_system()
	}
	
	notification_queue.append(notification)
	notification_shown.emit(text, color)
	
	# Auto-remove after duration
	await get_tree().create_timer(duration).timeout
	if notification in notification_queue:
		notification_queue.erase(notification)

func _on_phase_changed(new_phase: GameStateManager.GamePhase):
	current_ui_phase = new_phase
	_update_ui_visibility()

func _update_ui_visibility():
	# This would be expanded to show/hide UI elements based on phase
	match current_ui_phase:
		GameStateManager.GamePhase.SOFTWARE_STARTUP:
			_show_software_ui()
		GameStateManager.GamePhase.FINANCIAL_TRADING:
			_show_trading_ui()
		GameStateManager.GamePhase.TECH_INNOVATION:
			_show_tech_ui()
		GameStateManager.GamePhase.PLANETARY_EMPIRE:
			_show_space_ui()

func _show_software_ui():
	print("Showing Software Development UI")

func _show_trading_ui():
	print("Showing Stock Trading UI")
	show_notification("Stock Market interface now available!", Color.GREEN)

func _show_tech_ui():
	print("Showing Technology Research UI")
	show_notification("Technology Research interface now available!", Color.BLUE)

func _show_space_ui():
	print("Showing Space Exploration UI")
	show_notification("Space Exploration interface now available!", Color.PURPLE)

func get_recent_notifications(count: int = 10) -> Array[Dictionary]:
	var recent = notification_queue.duplicate()
	recent.sort_custom(func(a, b): return a["timestamp"] > b["timestamp"])
	return recent.slice(0, min(count, recent.size()))

func clear_notifications():
	notification_queue.clear()

func format_currency(amount: float) -> String:
	if amount >= 1000000:
		return "$%.1fM" % (amount / 1000000.0)
	elif amount >= 1000:
		return "$%.1fK" % (amount / 1000.0)
	else:
		return "$%.0f" % amount

func format_number(number: float) -> String:
	if number >= 1000000:
		return "%.1fM" % (number / 1000000.0)
	elif number >= 1000:
		return "%.1fK" % (number / 1000.0)
	else:
		return "%.0f" % number

func get_phase_color(phase: GameStateManager.GamePhase) -> Color:
	match phase:
		GameStateManager.GamePhase.SOFTWARE_STARTUP:
			return Color.CYAN
		GameStateManager.GamePhase.FINANCIAL_TRADING:
			return Color.YELLOW
		GameStateManager.GamePhase.TECH_INNOVATION:
			return Color.BLUE
		GameStateManager.GamePhase.PLANETARY_EMPIRE:
			return Color.PURPLE
		_:
			return Color.WHITE

# UI Navigation functions for other UI components to use
func show_game_main():
	# Get the GameMain scene and show its main menu
	var game_main = get_tree().get_first_node_in_group("game_main")
	if game_main and game_main.has_method("show_main_menu"):
		game_main.show_main_menu()
	else:
		# Fallback: try to find GameMain by name
		var root = get_tree().current_scene
		if root and root.has_method("show_main_menu"):
			root.show_main_menu()
		else:
			print("Warning: Could not find GameMain to show main menu")

func show_software_ui():
	var game_main = get_tree().get_first_node_in_group("game_main")
	if game_main and game_main.has_method("_show_software_company"):
		game_main._show_software_company()

func show_stock_market_ui():
	var game_main = get_tree().get_first_node_in_group("game_main")
	if game_main and game_main.has_method("_show_stock_market"):
		game_main._show_stock_market()

func show_technology_ui():
	var game_main = get_tree().get_first_node_in_group("game_main")
	if game_main and game_main.has_method("_show_technology"):
		game_main._show_technology()

func show_robot_ui():
	var game_main = get_tree().get_first_node_in_group("game_main")
	if game_main and game_main.has_method("_show_robot_management"):
		game_main._show_robot_management()

func show_space_ui():
	var game_main = get_tree().get_first_node_in_group("game_main")
	if game_main and game_main.has_method("_show_space_empire"):
		game_main._show_space_empire()
