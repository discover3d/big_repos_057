extends Node

signal phase_changed(new_phase: int)
signal money_changed(new_amount: float)
signal victory_achieved()

enum GamePhase {
	SOFTWARE_STARTUP = 0,
	FINANCIAL_TRADING = 1,
	TECH_INNOVATION = 2,
	PLANETARY_EMPIRE = 3
}

var current_phase: GamePhase = GamePhase.SOFTWARE_STARTUP
var money: float = 1000.0
var net_worth: float = 1000.0

# Phase thresholds
var phase_thresholds = {
	GamePhase.FINANCIAL_TRADING: 10000.0,
	GamePhase.TECH_INNOVATION: 100000.0,
	GamePhase.PLANETARY_EMPIRE: 1000000.0
}

# Victory conditions
var victory_conditions = {
	"financial": 10000000.0,
	"tech_unlocked": false,
	"mars_colonized": false,
	"passive_income": 50000.0
}

var game_time: float = 0.0
var game_speed: float = 1.0
var paused: bool = false

func _ready():
	print("GameStateManager initialized")
	
func _process(delta):
	if not paused:
		game_time += delta * game_speed
		_check_phase_progression()
		_check_victory_conditions()

func add_money(amount: float):
	money += amount
	money_changed.emit(money)
	_update_net_worth()

func spend_money(amount: float) -> bool:
	if money >= amount:
		money -= amount
		money_changed.emit(money)
		_update_net_worth()
		return true
	return false

func get_money() -> float:
	return money

func get_net_worth() -> float:
	return net_worth

func _update_net_worth():
	net_worth = money
	if StockMarketManager:
		net_worth += StockMarketManager.get_portfolio_value()

func _check_phase_progression():
	var old_phase = current_phase
	
	for phase in phase_thresholds:
		if net_worth >= phase_thresholds[phase] and current_phase < phase:
			current_phase = phase
			phase_changed.emit(current_phase)
			_unlock_phase_features(current_phase)
			break

func _unlock_phase_features(phase: GamePhase):
	match phase:
		GamePhase.FINANCIAL_TRADING:
			print("Stock Market Unlocked!")
			UIManager.show_notification("Stock Market Access Unlocked!", Color.GREEN)
		GamePhase.TECH_INNOVATION:
			print("Technology Research Unlocked!")
			UIManager.show_notification("Advanced Technology Research Available!", Color.BLUE)
		GamePhase.PLANETARY_EMPIRE:
			print("Space Exploration Unlocked!")
			UIManager.show_notification("Multi-Planetary Empire Phase Begins!", Color.PURPLE)

func _check_victory_conditions():
	var conditions_met = 0
	var total_conditions = 4
	
	if net_worth >= victory_conditions["financial"]:
		conditions_met += 1
	if TechTreeManager and TechTreeManager.all_tier5_unlocked():
		victory_conditions["tech_unlocked"] = true
		conditions_met += 1
	if MapManager and MapManager.is_mars_colonized():
		victory_conditions["mars_colonized"] = true
		conditions_met += 1
	if _calculate_passive_income() >= victory_conditions["passive_income"]:
		conditions_met += 1
	
	if conditions_met >= total_conditions:
		victory_achieved.emit()

func _calculate_passive_income() -> float:
	var passive = 0.0
	if SoftwareCompanyManager:
		passive += SoftwareCompanyManager.get_passive_income()
	if RobotManager:
		passive += RobotManager.get_passive_income()
	return passive

func get_current_phase() -> GamePhase:
	return current_phase

func get_phase_name() -> String:
	match current_phase:
		GamePhase.SOFTWARE_STARTUP:
			return "Software Startup"
		GamePhase.FINANCIAL_TRADING:
			return "Financial Trading"
		GamePhase.TECH_INNOVATION:
			return "Tech Innovation"
		GamePhase.PLANETARY_EMPIRE:
			return "Planetary Empire"
		_:
			return "Unknown"

func pause_game():
	paused = true

func resume_game():
	paused = false

func set_game_speed(speed: float):
	game_speed = clamp(speed, 0.1, 5.0)