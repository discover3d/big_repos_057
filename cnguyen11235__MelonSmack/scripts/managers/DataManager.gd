extends Node

const SAVE_FILE = "user://megatycoon_save.dat"

var save_data: Dictionary = {}

func _ready():
	print("DataManager initialized")

func save_game():
	save_data = {
		"version": "1.0",
		"timestamp": Time.get_unix_time_from_system(),
		"game_state": _serialize_game_state(),
		"software_company": _serialize_software_company(),
		"stock_market": _serialize_stock_market(),
		"tech_tree": _serialize_tech_tree(),
		"resources": _serialize_resources(),
		"robots": _serialize_robots(),
		"map": _serialize_map(),
		"achievements": _serialize_achievements()
	}
	
	var file = FileAccess.open(SAVE_FILE, FileAccess.WRITE)
	if file:
		file.store_string(JSON.stringify(save_data))
		file.close()
		print("Game saved successfully")
		UIManager.show_notification("Game Saved!", Color.GREEN)
		return true
	else:
		print("Failed to save game")
		UIManager.show_notification("Save Failed!", Color.RED)
		return false

func load_game() -> bool:
	if not FileAccess.file_exists(SAVE_FILE):
		print("Save file does not exist")
		return false
	
	var file = FileAccess.open(SAVE_FILE, FileAccess.READ)
	if not file:
		print("Failed to open save file")
		return false
	
	var json_string = file.get_as_text()
	file.close()
	
	var json = JSON.new()
	var parse_result = json.parse(json_string)
	
	if parse_result != OK:
		print("Failed to parse save file")
		return false
	
	save_data = json.data
	
	# Load all systems
	_deserialize_game_state(save_data.get("game_state", {}))
	_deserialize_software_company(save_data.get("software_company", {}))
	_deserialize_stock_market(save_data.get("stock_market", {}))
	_deserialize_tech_tree(save_data.get("tech_tree", {}))
	_deserialize_resources(save_data.get("resources", {}))
	_deserialize_robots(save_data.get("robots", {}))
	_deserialize_map(save_data.get("map", {}))
	
	print("Game loaded successfully")
	UIManager.show_notification("Game Loaded!", Color.BLUE)
	return true

func _serialize_game_state() -> Dictionary:
	return {
		"current_phase": GameStateManager.current_phase,
		"money": GameStateManager.money,
		"net_worth": GameStateManager.net_worth,
		"game_time": GameStateManager.game_time,
		"game_speed": GameStateManager.game_speed
	}

func _deserialize_game_state(data: Dictionary):
	if data.has("current_phase"):
		GameStateManager.current_phase = data["current_phase"]
	if data.has("money"):
		GameStateManager.money = data["money"]
	if data.has("net_worth"):
		GameStateManager.net_worth = data["net_worth"]
	if data.has("game_time"):
		GameStateManager.game_time = data["game_time"]
	if data.has("game_speed"):
		GameStateManager.game_speed = data["game_speed"]

func _serialize_software_company() -> Dictionary:
	var employees_data = []
	for employee in SoftwareCompanyManager.employees:
		employees_data.append({
			"name": employee.name,
			"skill_level": employee.skill_level,
			"salary": employee.salary,
			"productivity": employee.productivity
		})
	
	var products_data = []
	for product in SoftwareCompanyManager.products:
		products_data.append({
			"name": product.name,
			"type": product.type,
			"quality": product.quality,
			"price": product.price,
			"development_cost": product.development_cost,
			"bugs": product.bugs,
			"marketing_investment": product.marketing_investment
		})
	
	return {
		"employees": employees_data,
		"products": products_data,
		"is_developing": SoftwareCompanyManager.is_developing,
		"development_timer": SoftwareCompanyManager.development_timer
	}

func _deserialize_software_company(data: Dictionary):
	if data.has("employees"):
		SoftwareCompanyManager.employees.clear()
		for employee_data in data["employees"]:
			var employee = SoftwareCompanyManager.SoftwareEmployee.new()
			employee.name = employee_data.get("name", "")
			employee.skill_level = employee_data.get("skill_level", 1)
			employee.salary = employee_data.get("salary", 20.0)
			employee.productivity = employee_data.get("productivity", 1.0)
			SoftwareCompanyManager.employees.append(employee)

func _serialize_stock_market() -> Dictionary:
	var stocks_data = []
	for stock in StockMarketManager.stocks:
		stocks_data.append({
			"symbol": stock.symbol,
			"price": stock.price,
			"trend": stock.trend
		})
	
	return {
		"stocks": stocks_data,
		"portfolio_holdings": StockMarketManager.portfolio["holdings"]
	}

func _deserialize_stock_market(data: Dictionary):
	if data.has("stocks"):
		for i in range(min(data["stocks"].size(), StockMarketManager.stocks.size())):
			var stock_data = data["stocks"][i]
			var stock = StockMarketManager.stocks[i]
			stock.price = stock_data.get("price", stock.base_price)
			stock.trend = stock_data.get("trend", 0.0)
	
	if data.has("portfolio_holdings"):
		StockMarketManager.portfolio["holdings"] = data["portfolio_holdings"]

func _serialize_tech_tree() -> Dictionary:
	var unlocked_techs = []
	for tech_name in TechTreeManager.technologies:
		var tech = TechTreeManager.technologies[tech_name]
		if tech.unlocked:
			unlocked_techs.append(tech_name)
	
	return {
		"research_points": TechTreeManager.research_points,
		"research_generation_rate": TechTreeManager.research_generation_rate,
		"unlocked_technologies": unlocked_techs
	}

func _deserialize_tech_tree(data: Dictionary):
	if data.has("research_points"):
		TechTreeManager.research_points = data["research_points"]
	if data.has("research_generation_rate"):
		TechTreeManager.research_generation_rate = data["research_generation_rate"]
	if data.has("unlocked_technologies"):
		for tech_name in data["unlocked_technologies"]:
			if TechTreeManager.technologies.has(tech_name):
				TechTreeManager.technologies[tech_name].unlocked = true

func _serialize_resources() -> Dictionary:
	return {
		"resources": ResourceManager.resources,
		"resource_generation": ResourceManager.resource_generation,
		"resource_capacity": ResourceManager.resource_capacity
	}

func _deserialize_resources(data: Dictionary):
	if data.has("resources"):
		ResourceManager.resources = data["resources"]
	if data.has("resource_generation"):
		ResourceManager.resource_generation = data["resource_generation"]
	if data.has("resource_capacity"):
		ResourceManager.resource_capacity = data["resource_capacity"]

func _serialize_robots() -> Dictionary:
	var robots_data = []
	for robot in RobotManager.robots:
		robots_data.append({
			"id": robot.id,
			"type": robot.type,
			"state": robot.state,
			"efficiency": robot.efficiency,
			"position": {"x": robot.position.x, "y": robot.position.y},
			"assigned_task": robot.assigned_task
		})
	
	return {
		"robots": robots_data,
		"robots_unlocked": RobotManager.robots_unlocked
	}

func _deserialize_robots(data: Dictionary):
	if data.has("robots_unlocked"):
		RobotManager.robots_unlocked = data["robots_unlocked"]
	
	if data.has("robots"):
		RobotManager.robots.clear()
		for robot_data in data["robots"]:
			var robot = RobotManager.Robot.new()
			robot.id = robot_data.get("id", "")
			robot.type = robot_data.get("type", 0)
			robot.state = robot_data.get("state", 0)
			robot.efficiency = robot_data.get("efficiency", 1.0)
			
			if robot_data.has("position"):
				var pos_data = robot_data["position"]
				robot.position = Vector2(pos_data.get("x", 0), pos_data.get("y", 0))
			
			robot.assigned_task = robot_data.get("assigned_task", "")
			RobotManager.robots.append(robot)

func _serialize_map() -> Dictionary:
	var planets_data = {}
	for planet_type in MapManager.planets:
		var planet = MapManager.planets[planet_type]
		planets_data[str(planet_type)] = {
			"unlocked": planet.unlocked,
			"colonized": planet.colonized,
			"population": planet.population,
			"infrastructure_level": planet.infrastructure_level,
			"facilities": planet.facilities
		}
	
	return {
		"planets": planets_data,
		"current_planet": MapManager.current_planet,
		"space_unlocked": MapManager.space_unlocked
	}

func _deserialize_map(data: Dictionary):
	if data.has("current_planet"):
		MapManager.current_planet = data["current_planet"]
	if data.has("space_unlocked"):
		MapManager.space_unlocked = data["space_unlocked"]
	
	if data.has("planets"):
		for planet_type_str in data["planets"]:
			var planet_type = int(planet_type_str)
			var planet_data = data["planets"][planet_type_str]
			
			if MapManager.planets.has(planet_type):
				var planet = MapManager.planets[planet_type]
				planet.unlocked = planet_data.get("unlocked", false)
				planet.colonized = planet_data.get("colonized", false)
				planet.population = planet_data.get("population", 0)
				planet.infrastructure_level = planet_data.get("infrastructure_level", 0)
				planet.facilities = planet_data.get("facilities", {})

func _serialize_achievements() -> Dictionary:
	# Placeholder for achievements system
	return {}

func has_save_file() -> bool:
	return FileAccess.file_exists(SAVE_FILE)

func delete_save_file():
	if FileAccess.file_exists(SAVE_FILE):
		DirAccess.remove_absolute(SAVE_FILE)
		print("Save file deleted")

func auto_save():
	# Auto-save every 60 seconds
	var timer = Timer.new()
	add_child(timer)
	timer.wait_time = 60.0
	timer.timeout.connect(_on_auto_save_timer)
	timer.start()

func _on_auto_save_timer():
	save_game()
