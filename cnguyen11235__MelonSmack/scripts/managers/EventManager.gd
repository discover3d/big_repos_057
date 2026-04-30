extends Node

signal event_triggered(event_name: String, event_type: String)

enum EventType {
	SOFTWARE_EVENT,
	MARKET_EVENT,
	TECH_EVENT,
	SPACE_EVENT,
	GLOBAL_EVENT
}

var events: Array = []
var event_timer: float = 0.0
var event_interval: float = 30.0 # Check for events every 30 seconds
var last_event_time: float = 0.0
var min_event_cooldown: float = 15.0

class GameEvent:
	var name: String
	var type: EventType
	var description: String
	var probability: float
	var effects: Dictionary
	var conditions: Dictionary

func _ready():
	_initialize_events()
	print("EventManager initialized")

func _process(delta):
	event_timer += delta
	
	if event_timer >= event_interval and (event_timer - last_event_time) >= min_event_cooldown:
		_check_random_events()
		event_timer = 0.0

func _initialize_events():
	# Software Company Events
	_add_event("Viral App Success", EventType.SOFTWARE_EVENT, 0.05,
		"One of your apps goes viral on social media!",
		{"money": 1000.0, "reputation": 50.0},
		{"phase": GameStateManager.GamePhase.SOFTWARE_STARTUP})
	
	_add_event("Talent Poaching", EventType.SOFTWARE_EVENT, 0.08,
		"A competitor tries to poach your best employee!",
		{"money": -500.0, "employee_efficiency": -0.1},
		{"phase": GameStateManager.GamePhase.SOFTWARE_STARTUP, "min_employees": 2})
	
	_add_event("Security Breach", EventType.SOFTWARE_EVENT, 0.06,
		"Your systems are compromised! Emergency patches needed.",
		{"money": -800.0, "quality_penalty": 2},
		{"phase": GameStateManager.GamePhase.SOFTWARE_STARTUP})
	
	# Stock Market Events
	_add_event("Tech Bubble", EventType.MARKET_EVENT, 0.03,
		"Technology sector experiences massive growth!",
		{"tech_stock_boost": 0.3, "duration": 60.0},
		{"phase": GameStateManager.GamePhase.FINANCIAL_TRADING})
	
	_add_event("Market Crash", EventType.MARKET_EVENT, 0.02,
		"Global market crash affects all investments!",
		{"all_stocks_decline": 0.2, "volatility_increase": 0.1},
		{"phase": GameStateManager.GamePhase.FINANCIAL_TRADING})
	
	_add_event("Insider Trading Scandal", EventType.MARKET_EVENT, 0.04,
		"Market manipulation discovered in major corporations!",
		{"random_stock_crash": 0.4, "market_trust": -0.2},
		{"phase": GameStateManager.GamePhase.FINANCIAL_TRADING})
	
	# Technology Events
	_add_event("Research Breakthrough", EventType.TECH_EVENT, 0.07,
		"Your research team makes an unexpected discovery!",
		{"research_points": 200.0, "next_tech_discount": 0.15},
		{"phase": GameStateManager.GamePhase.TECH_INNOVATION})
	
	_add_event("Patent Dispute", EventType.TECH_EVENT, 0.05,
		"A competitor claims patent infringement on your technology!",
		{"money": -5000.0, "research_delay": 30.0},
		{"phase": GameStateManager.GamePhase.TECH_INNOVATION})
	
	_add_event("AI Breakthrough", EventType.TECH_EVENT, 0.03,
		"Major advancement in artificial intelligence capabilities!",
		{"ai_tech_unlock": true, "research_boost": 2.0},
		{"phase": GameStateManager.GamePhase.TECH_INNOVATION, "ai_research": true})
	
	# Space Events
	_add_event("Asteroid Discovery", EventType.SPACE_EVENT, 0.06,
		"Rich mineral deposits discovered in nearby asteroid!",
		{"materials": 1000.0, "rare_materials": 100.0},
		{"phase": GameStateManager.GamePhase.PLANETARY_EMPIRE})
	
	_add_event("Solar Storm", EventType.SPACE_EVENT, 0.04,
		"Massive solar storm disrupts space operations!",
		{"energy": -200.0, "space_travel_cost": 1.5},
		{"phase": GameStateManager.GamePhase.PLANETARY_EMPIRE})
	
	_add_event("Alien Contact", EventType.SPACE_EVENT, 0.01,
		"First contact with extraterrestrial intelligence!",
		{"influence": 500.0, "alien_tech": true, "research_multiplier": 3.0},
		{"phase": GameStateManager.GamePhase.PLANETARY_EMPIRE, "mars_colonized": true})
	
	# Global Events
	_add_event("Economic Recession", EventType.GLOBAL_EVENT, 0.03,
		"Global economic downturn affects all business operations!",
		{"money_generation": -0.2, "stock_volatility": 0.15, "duration": 120.0},
		{})
	
	_add_event("Technology Revolution", EventType.GLOBAL_EVENT, 0.02,
		"Rapid technological advancement changes the world!",
		{"research_boost": 1.5, "tech_costs": -0.3, "duration": 90.0},
		{"phase": GameStateManager.GamePhase.TECH_INNOVATION})

func _add_event(name: String, type: EventType, probability: float, description: String, 
				effects: Dictionary, conditions: Dictionary):
	var event = GameEvent.new()
	event.name = name
	event.type = type
	event.probability = probability
	event.description = description
	event.effects = effects
	event.conditions = conditions
	events.append(event)

func _check_random_events():
	var eligible_events = _get_eligible_events()
	
	for event in eligible_events:
		if randf() < event.probability:
			_trigger_event(event)
			last_event_time = event_timer
			break # Only one event per check

func _get_eligible_events() -> Array:
	var eligible: Array = []
	
	for event in events:
		if _meets_conditions(event.conditions):
			eligible.append(event)
	
	return eligible

func _meets_conditions(conditions: Dictionary) -> bool:
	for condition in conditions:
		match condition:
			"phase":
				if GameStateManager.get_current_phase() != conditions[condition]:
					return false
			"min_employees":
				if SoftwareCompanyManager.get_employee_count() < conditions[condition]:
					return false
			"mars_colonized":
				if not MapManager.is_mars_colonized():
					return false
			"ai_research":
				if not TechTreeManager.is_technology_unlocked("AI Assistant"):
					return false
	
	return true

func _trigger_event(event: GameEvent):
	print("Event triggered: ", event.name)
	event_triggered.emit(event.name, _get_event_type_name(event.type))
	
	# Show notification
	var color = _get_event_color(event.type)
	UIManager.show_notification(event.name + ": " + event.description, color)
	
	# Apply effects
	_apply_event_effects(event.effects)

func _apply_event_effects(effects: Dictionary):
	for effect_name in effects:
		var effect_value = effects[effect_name]
		
		match effect_name:
			"money":
				GameStateManager.add_money(effect_value)
			"materials":
				ResourceManager.add_resource("materials", effect_value)
			"energy":
				ResourceManager.add_resource("energy", effect_value)
			"research_points":
				if TechTreeManager:
					TechTreeManager.research_points += effect_value
			"tech_stock_boost":
				if StockMarketManager:
					StockMarketManager.trigger_market_event("tech_boom")
			"all_stocks_decline":
				if StockMarketManager:
					StockMarketManager.trigger_market_event("market_crash")
			"research_boost":
				if TechTreeManager:
					TechTreeManager.research_generation_rate *= effect_value
			"influence":
				ResourceManager.add_resource("influence", effect_value)

func trigger_custom_event(event_name: String, description: String, effects: Dictionary):
	var custom_event = GameEvent.new()
	custom_event.name = event_name
	custom_event.description = description
	custom_event.effects = effects
	custom_event.type = EventType.GLOBAL_EVENT
	
	_trigger_event(custom_event)

func _get_event_type_name(type: EventType) -> String:
	match type:
		EventType.SOFTWARE_EVENT:
			return "Software"
		EventType.MARKET_EVENT:
			return "Market"
		EventType.TECH_EVENT:
			return "Technology"
		EventType.SPACE_EVENT:
			return "Space"
		EventType.GLOBAL_EVENT:
			return "Global"
		_:
			return "Unknown"

func _get_event_color(type: EventType) -> Color:
	match type:
		EventType.SOFTWARE_EVENT:
			return Color.CYAN
		EventType.MARKET_EVENT:
			return Color.YELLOW
		EventType.TECH_EVENT:
			return Color.BLUE
		EventType.SPACE_EVENT:
			return Color.PURPLE
		EventType.GLOBAL_EVENT:
			return Color.ORANGE
		_:
			return Color.WHITE

# Specific event triggers
func trigger_phase_transition_event(new_phase: GameStateManager.GamePhase):
	match new_phase:
		GameStateManager.GamePhase.FINANCIAL_TRADING:
			trigger_custom_event("Stock Market Access", 
				"Your software success attracts investor attention! Stock trading now available.",
				{"influence": 25.0})
		GameStateManager.GamePhase.TECH_INNOVATION:
			trigger_custom_event("Research Facilities", 
				"Your wealth enables advanced research! Technology development unlocked.",
				{"research_points": 100.0})
		GameStateManager.GamePhase.PLANETARY_EMPIRE:
			trigger_custom_event("Space Age Begins", 
				"Your technological mastery opens the cosmos! Space exploration available.",
				{"influence": 100.0, "energy": 500.0})

func get_recent_events(count: int = 5) -> Array:
	# This would store recent events in a more complete implementation
	return []