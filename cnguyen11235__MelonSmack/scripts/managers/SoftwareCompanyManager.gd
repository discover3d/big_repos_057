extends Node

signal employee_hired(employee_name: String)
signal software_completed(software_name: String, quality: int, price: float)
signal software_sold(software_name: String, revenue: float)

var employees: Array = []
var products: Array = []
var current_project = null

class SoftwareEmployee:
	var name: String
	var skill_level: int
	var salary: float
	var productivity: float

class SoftwareProduct:
	var name: String
	var type: String
	var quality: int
	var price: float
	var development_cost: float
	var bugs: int
	var marketing_investment: float

var base_employee_cost: float = 200.0
var base_bug_chance: float = 0.3
var min_bug_chance: float = 0.1

var software_types = {
	"App": {"multiplier": 1.0, "description": "Balanced growth"},
	"Game": {"multiplier": 1.5, "description": "High risk/high reward"},
	"Enterprise": {"multiplier": 0.8, "description": "Stable income"},
	"AI/ML": {"multiplier": 2.0, "description": "Premium pricing"}
}

var development_timer: float = 0.0
var development_time: float = 10.0 # seconds
var is_developing: bool = false

func _ready():
	print("SoftwareCompanyManager initialized")

func _process(delta):
	if is_developing and current_project:
		development_timer += delta
		if development_timer >= development_time:
			_complete_software_development()

func hire_employee(employee_name: String) -> bool:
	if GameStateManager.spend_money(base_employee_cost):
		var employee = SoftwareEmployee.new()
		employee.name = employee_name
		employee.skill_level = randi_range(1, 5)
		employee.salary = base_employee_cost * 0.1 # Monthly salary
		employee.productivity = 1.0 + (employee.skill_level * 0.2)
		
		employees.append(employee)
		employee_hired.emit(employee_name)
		return true
	return false

func start_software_development(software_name: String, software_type: String):
	if is_developing:
		return false
		
	current_project = SoftwareProduct.new()
	current_project.name = software_name
	current_project.type = software_type
	current_project.quality = _calculate_base_quality()
	current_project.development_cost = 100.0 + (employees.size() * 50.0)
	current_project.marketing_investment = 0.0
	
	if GameStateManager.spend_money(current_project.development_cost):
		is_developing = true
		development_timer = 0.0
		development_time = max(5.0, 15.0 - employees.size()) # Faster with more employees
		return true
	else:
		current_project = null
		return false

func invest_in_marketing(amount: float) -> bool:
	if current_project and GameStateManager.spend_money(amount):
		current_project.marketing_investment += amount
		var quality_boost = randi_range(1, 3)
		current_project.quality += quality_boost
		current_project.quality = min(current_project.quality, 10)
		return true
	return false

func _calculate_base_quality() -> int:
	var base_quality = randi_range(1, 10)
	var employee_bonus = employees.size() * 2
	return min(base_quality + employee_bonus, 10)

func _complete_software_development():
	if not current_project:
		return
		
	# Check for bugs
	var bug_chance = max(min_bug_chance, base_bug_chance - (employees.size() * 0.05))
	if randf() < bug_chance:
		current_project.bugs = randi_range(1, 4)
		current_project.quality = max(1, current_project.quality - current_project.bugs)
	
	# Calculate final price
	var type_multiplier = software_types[current_project.type]["multiplier"]
	current_project.price = current_project.quality * type_multiplier * 50.0
	
	# Check for market competition
	if randf() < 0.2: # 20% chance
		current_project.price *= 0.7 # 30% price reduction
	
	products.append(current_project)
	software_completed.emit(current_project.name, current_project.quality, current_project.price)
	
	# Sell automatically for now
	_sell_software(current_project)
	
	current_project = null
	is_developing = false

func _sell_software(software: SoftwareProduct):
	var revenue = software.price
	GameStateManager.add_money(revenue)
	software_sold.emit(software.name, revenue)

func get_employee_count() -> int:
	return employees.size()

func get_development_progress() -> float:
	if not is_developing:
		return 0.0
	return development_timer / development_time

func get_current_project_name() -> String:
	if current_project:
		return current_project.name
	return ""

func is_currently_developing() -> bool:
	return is_developing

func get_passive_income() -> float:
	# Calculate passive income from published software
	var passive = 0.0
	for product in products:
		passive += product.price * 0.1 # 10% of price per cycle
	return passive

func get_software_types() -> Dictionary:
	return software_types

# Random events
func _on_random_event():
	var event_chance = randf()
	
	if event_chance < 0.1: # 10% positive events
		_trigger_positive_event()
	elif event_chance < 0.3: # 20% negative events
		_trigger_negative_event()

func _trigger_positive_event():
	var events = [
		{"name": "Investor Funding", "money": 200.0},
		{"name": "Viral Marketing", "money": 150.0},
		{"name": "Partnership Deal", "money": 300.0}
	]
	
	var event = events[randi() % events.size()]
	GameStateManager.add_money(event["money"])
	UIManager.show_notification("Positive Event: " + event["name"] + " (+$" + str(event["money"]) + ")", Color.GREEN)

func _trigger_negative_event():
	var events = [
		{"name": "Server Crash", "cost": 300.0},
		{"name": "Security Breach", "cost": 250.0},
		{"name": "Talent Poaching", "cost": 200.0}
	]
	
	var event = events[randi() % events.size()]
	GameStateManager.spend_money(event["cost"])
	UIManager.show_notification("Negative Event: " + event["name"] + " (-$" + str(event["cost"]) + ")", Color.RED)