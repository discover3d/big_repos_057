extends Node

signal robot_deployed(robot_id: String, robot_type: String)
signal resource_mined(resource_type: String, amount: float)

enum RobotType {
	MINING_DRONE,
	HUMANOID,
	AI_MANAGER,
	SECURITY_BOT
}

enum RobotState {
	IDLE,
	MINING,
	BUILDING,
	MOVING,
	RESEARCHING,
	TRADING
}

var robots: Array = []
var robots_unlocked: bool = false

class Robot:
	var id: String
	var type: RobotType
	var state: RobotState = RobotState.IDLE
	var efficiency: float = 1.0
	var position: Vector2
	var target_position: Vector2
	var assigned_task: String = ""
	var work_timer: float = 0.0
var robot_costs: Dictionary = {
	RobotType.MINING_DRONE: {"money": 5000.0, "materials": 50.0, "energy": 10.0},
	RobotType.HUMANOID: {"money": 15000.0, "materials": 100.0, "energy": 25.0},
	RobotType.AI_MANAGER: {"money": 50000.0, "materials": 200.0, "energy": 100.0},
	RobotType.SECURITY_BOT: {"money": 20000.0, "materials": 150.0, "energy": 50.0}
}

func _ready():
	print("RobotManager initialized")

func _process(delta):
	_update_robots(delta)

func unlock_robots():
	robots_unlocked = true
	UIManager.show_notification("Robotics Technology Unlocked! You can now build robots.", Color.BLUE)

func deploy_robot(robot_type: RobotType, position: Vector2 = Vector2.ZERO) -> bool:
	if not robots_unlocked:
		return false
	
	var cost = robot_costs[robot_type]
	if not ResourceManager.can_afford_cost(cost):
		return false
	
	if ResourceManager.spend_cost(cost):
		var robot = Robot.new()
		robot.id = "robot_" + str(robots.size())
		robot.type = robot_type
		robot.position = position
		robot.target_position = position
		robot.efficiency = _calculate_robot_efficiency(robot_type)
		
		robots.append(robot)
		robot_deployed.emit(robot.id, _get_robot_type_name(robot_type))
		return true
	
	return false

func _calculate_robot_efficiency(robot_type: RobotType) -> float:
	var base_efficiency = 1.0
	
	match robot_type:
		RobotType.MINING_DRONE:
			base_efficiency = 1.2
		RobotType.HUMANOID:
			base_efficiency = 1.5
		RobotType.AI_MANAGER:
			base_efficiency = 2.0
		RobotType.SECURITY_BOT:
			base_efficiency = 1.0
	
	# Apply technology bonuses
	if TechTreeManager:
		var unlocked_techs = TechTreeManager.get_unlocked_technologies()
		for tech in unlocked_techs:
			if tech.effect.has("robot_efficiency"):
				base_efficiency *= (1.0 + tech.effect["robot_efficiency"])
	
	return base_efficiency

func _update_robots(delta: float):
	for robot in robots:
		_update_robot(robot, delta)

func _update_robot(robot: Robot, delta: float):
	match robot.state:
		RobotState.MINING:
			_handle_mining_robot(robot, delta)
		RobotState.BUILDING:
			_handle_building_robot(robot, delta)
		RobotState.RESEARCHING:
			_handle_research_robot(robot, delta)
		RobotState.TRADING:
			_handle_trading_robot(robot, delta)
		RobotState.MOVING:
			_handle_moving_robot(robot, delta)

func _handle_mining_robot(robot: Robot, delta: float):
	robot.work_timer += delta
	
	if robot.work_timer >= 3.0: # Mine every 3 seconds
		var mining_amount = 10.0 * robot.efficiency
		
		match robot.type:
			RobotType.MINING_DRONE:
				ResourceManager.add_resource("materials", mining_amount * 1.5)
				resource_mined.emit("materials", mining_amount * 1.5)
			RobotType.HUMANOID:
				ResourceManager.add_resource("materials", mining_amount)
				ResourceManager.add_resource("energy", mining_amount * 0.5)
				resource_mined.emit("materials", mining_amount)
		
		robot.work_timer = 0.0

func _handle_building_robot(robot: Robot, delta: float):
	robot.work_timer += delta
	
	if robot.work_timer >= 5.0: # Build progress every 5 seconds
		# Building logic would go here
		robot.work_timer = 0.0

func _handle_research_robot(robot: Robot, delta: float):
	if robot.type == RobotType.AI_MANAGER:
		var research_boost = 2.0 * robot.efficiency * delta
		if TechTreeManager:
			TechTreeManager.research_points += research_boost

func _handle_trading_robot(robot: Robot, delta: float):
	if robot.type == RobotType.AI_MANAGER:
		robot.work_timer += delta
		
		if robot.work_timer >= 10.0: # Make trades every 10 seconds
			_autonomous_trading()
			robot.work_timer = 0.0

func _handle_moving_robot(robot: Robot, delta: float):
	var move_speed = 100.0 * robot.efficiency
	var direction = (robot.target_position - robot.position).normalized()
	robot.position += direction * move_speed * delta
	
	if robot.position.distance_to(robot.target_position) < 5.0:
		robot.state = RobotState.IDLE

func assign_robot_task(robot_id: String, task: String, target_pos: Vector2 = Vector2.ZERO):
	var robot = _get_robot_by_id(robot_id)
	if not robot:
		return
	
	robot.assigned_task = task
	robot.target_position = target_pos
	
	match task:
		"mine":
			robot.state = RobotState.MINING
		"build":
			robot.state = RobotState.BUILDING
		"research":
			robot.state = RobotState.RESEARCHING
		"trade":
			robot.state = RobotState.TRADING
		"move":
			robot.state = RobotState.MOVING

func _get_robot_by_id(robot_id: String) -> Robot:
	for robot in robots:
		if robot.id == robot_id:
			return robot
	return null

func get_robots_by_type(robot_type: RobotType) -> Array:
	var filtered_robots: Array = []
	for robot in robots:
		if robot.type == robot_type:
			filtered_robots.append(robot)
	return filtered_robots

func get_robot_count() -> int:
	return robots.size()

func get_resource_generation(resource_type: String) -> float:
	var total_generation = 0.0
	
	for robot in robots:
		if robot.state == RobotState.MINING:
			match robot.type:
				RobotType.MINING_DRONE:
					if resource_type == "materials":
						total_generation += 3.0 * robot.efficiency
				RobotType.HUMANOID:
					if resource_type == "materials":
						total_generation += 2.0 * robot.efficiency
					elif resource_type == "energy":
						total_generation += 1.0 * robot.efficiency
	
	return total_generation

func get_passive_income() -> float:
	var passive = 0.0
	
	# AI Managers generate passive income
	var ai_managers = get_robots_by_type(RobotType.AI_MANAGER)
	for manager in ai_managers:
		passive += 100.0 * manager.efficiency
	
	return passive

func _autonomous_trading():
	# Simple autonomous trading logic
	if StockMarketManager and robots_unlocked:
		var stocks = StockMarketManager.get_all_stocks()
		if stocks.size() > 0:
			var random_stock = stocks[randi() % stocks.size()]
			var trade_amount = randi_range(1, 5)
			
			# Simple buy low, sell high logic
			if random_stock.price < random_stock.base_price * 0.8:
				StockMarketManager.buy_stock(random_stock.symbol, trade_amount)
			elif random_stock.price > random_stock.base_price * 1.2:
				if StockMarketManager.get_stock_holdings(random_stock.symbol) > 0:
					StockMarketManager.sell_stock(random_stock.symbol, trade_amount)

func _get_robot_type_name(robot_type: RobotType) -> String:
	match robot_type:
		RobotType.MINING_DRONE:
			return "Mining Drone"
		RobotType.HUMANOID:
			return "Humanoid Robot"
		RobotType.AI_MANAGER:
			return "AI Manager"
		RobotType.SECURITY_BOT:
			return "Security Bot"
		_:
			return "Unknown Robot"

func is_robots_unlocked() -> bool:
	return robots_unlocked