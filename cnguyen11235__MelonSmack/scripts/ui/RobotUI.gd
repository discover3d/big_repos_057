extends Control

class_name RobotUI

# UI References - Robot Management
@onready var robots_panel: Panel = $VBoxContainer/MainContainer/LeftPanel/RobotsPanel
@onready var robot_count_label: Label = $VBoxContainer/MainContainer/LeftPanel/RobotsPanel/VBoxContainer/RobotCountLabel
@onready var robot_list: VBoxContainer = $VBoxContainer/MainContainer/LeftPanel/RobotsPanel/VBoxContainer/ScrollContainer/RobotList

# UI References - Robot Production
@onready var production_panel: Panel = $VBoxContainer/MainContainer/CenterPanel/ProductionPanel
@onready var robot_type_option: OptionButton = $VBoxContainer/MainContainer/CenterPanel/ProductionPanel/VBoxContainer/RobotTypeOption
@onready var build_robot_button: Button = $VBoxContainer/MainContainer/CenterPanel/ProductionPanel/VBoxContainer/BuildRobotButton
@onready var robot_cost_label: Label = $VBoxContainer/MainContainer/CenterPanel/ProductionPanel/VBoxContainer/RobotCostLabel
@onready var production_progress: ProgressBar = $VBoxContainer/MainContainer/CenterPanel/ProductionPanel/VBoxContainer/ProductionProgress
@onready var production_label: Label = $VBoxContainer/MainContainer/CenterPanel/ProductionPanel/VBoxContainer/ProductionLabel

# UI References - Task Assignment
@onready var tasks_panel: Panel = $VBoxContainer/MainContainer/RightPanel/TasksPanel
@onready var selected_robot_label: Label = $VBoxContainer/MainContainer/RightPanel/TasksPanel/VBoxContainer/SelectedRobotLabel
@onready var task_buttons_container: VBoxContainer = $VBoxContainer/MainContainer/RightPanel/TasksPanel/VBoxContainer/TaskButtonsContainer

# UI References - Resource Production
@onready var production_stats_panel: Panel = $VBoxContainer/MainContainer/RightPanel/ProductionStatsPanel
@onready var materials_production_label: Label = $VBoxContainer/MainContainer/RightPanel/ProductionStatsPanel/VBoxContainer/MaterialsProductionLabel
@onready var energy_production_label: Label = $VBoxContainer/MainContainer/RightPanel/ProductionStatsPanel/VBoxContainer/EnergyProductionLabel
@onready var rd_production_label: Label = $VBoxContainer/MainContainer/RightPanel/ProductionStatsPanel/VBoxContainer/RDProductionLabel

# UI References - Header
@onready var resources_container: HBoxContainer = $VBoxContainer/HeaderPanel/ResourcesContainer
@onready var money_label: Label = $VBoxContainer/HeaderPanel/ResourcesContainer/MoneyLabel
@onready var materials_label: Label = $VBoxContainer/HeaderPanel/ResourcesContainer/MaterialsLabel
@onready var energy_label: Label = $VBoxContainer/HeaderPanel/ResourcesContainer/EnergyLabel
@onready var rd_points_label: Label = $VBoxContainer/HeaderPanel/ResourcesContainer/RDPointsLabel
@onready var back_button: Button = $VBoxContainer/HeaderPanel/BackButton

# Managers
var robot_manager: RobotManager
var resource_manager: ResourceManager
var ui_manager: UIManager

# State
var selected_robot_id: String = ""
var robot_buttons: Dictionary = {}
var production_timer: float = 0.0
var production_duration: float = 0.0
var is_producing: bool = false

# Robot types and their properties
var robot_types: Dictionary = {
	"mining_drone": {
		"name": "Mining Drone",
		"description": "Extracts materials from resource nodes",
		"cost": {"money": 5000, "materials": 50, "energy": 25},
		"production_time": 30.0,
		"capabilities": ["MINE"]
	},
	"humanoid_robot": {
		"name": "Humanoid Robot",
		"description": "Versatile robot for complex tasks",
		"cost": {"money": 15000, "materials": 150, "energy": 75},
		"production_time": 60.0,
		"capabilities": ["BUILD", "RESEARCH", "TRADE"]
	},
	"ai_manager": {
		"name": "AI Manager",
		"description": "Autonomous business decision maker",
		"cost": {"money": 50000, "materials": 200, "energy": 100, "rd_points": 50},
		"production_time": 120.0,
		"capabilities": ["TRADE", "RESEARCH", "MANAGE"]
	},
	"security_bot": {
		"name": "Security Bot",
		"description": "Protects assets and infrastructure",
		"cost": {"money": 25000, "materials": 100, "energy": 50},
		"production_time": 45.0,
		"capabilities": ["PATROL", "DEFEND"]
	}
}

func _ready():
	# Get manager references
	robot_manager = RobotManager
	resource_manager = ResourceManager
	ui_manager = UIManager
	
	# Connect signals
	back_button.pressed.connect(_on_back_button_pressed)
	build_robot_button.pressed.connect(_on_build_robot_button_pressed)
	robot_type_option.item_selected.connect(_on_robot_type_selected)
	
	# Connect manager signals safely
	if robot_manager.has_signal("robot_built"):
		robot_manager.robot_built.connect(_on_robot_built)
	if robot_manager.has_signal("robot_task_changed"):
		robot_manager.robot_task_changed.connect(_on_robot_task_changed)
	if robot_manager.has_signal("production_completed"):
		robot_manager.production_completed.connect(_on_production_completed)
	if resource_manager.has_signal("resources_changed"):
		resource_manager.resources_changed.connect(_on_resources_changed)
	
	# Initialize UI
	_setup_robot_types()
	_setup_task_buttons()
	_update_all_ui()

func _process(delta):
	if is_producing:
		production_timer += delta
		var progress = min(production_timer / production_duration, 1.0)
		production_progress.value = progress * 100
		production_label.text = "Building... %d%%" % (progress * 100)
		
		if progress >= 1.0:
			_complete_production()

func _setup_robot_types():
	robot_type_option.clear()
	for robot_id in robot_types:
		var robot_data = robot_types[robot_id]
		robot_type_option.add_item(robot_data.name)
	
	if robot_type_option.get_item_count() > 0:
		robot_type_option.selected = 0
		_on_robot_type_selected(0)

func _setup_task_buttons():
	# Clear existing task buttons
	for child in task_buttons_container.get_children():
		child.queue_free()
	
	var tasks = ["IDLE", "MINE", "BUILD", "RESEARCH", "TRADE", "PATROL", "DEFEND", "MANAGE"]
	
	for task in tasks:
		var button = Button.new()
		button.text = task.capitalize()
		button.pressed.connect(_on_task_button_pressed.bind(task))
		task_buttons_container.add_child(button)

func _update_all_ui():
	_update_resource_display()
	_update_robot_display()
	_update_production_ui()
	_update_production_stats()
	_update_selected_robot_info()

func _update_resource_display():
	money_label.text = "$%s" % [_format_number(resource_manager.get_money())]
	materials_label.text = "%s Materials" % [_format_number(resource_manager.get_materials())]
	energy_label.text = "%s Energy" % [_format_number(resource_manager.get_energy())]
	rd_points_label.text = "%s R&D" % [_format_number(resource_manager.get_rd_points())]

func _update_robot_display():
	var robots = robot_manager.get_robots() if robot_manager.has_method("get_robots") else []
	robot_count_label.text = "Robots: %d" % robots.size()
	
	# Clear existing robot displays
	for child in robot_list.get_children():
		child.queue_free()
	robot_buttons.clear()
	
	for robot in robots:
		var robot_panel = Panel.new()
		robot_panel.custom_minimum_size = Vector2(250, 80)
		
		var robot_button = Button.new()
		robot_button.text = "%s\nType: %s\nTask: %s\nEfficiency: %d%%" % [
			robot.get("name", "Unknown"),
			robot.get("type", "unknown").replace("_", " ").capitalize(),
			robot.get("current_task", "IDLE"),
			robot.get("efficiency", 100)
		]
		robot_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		robot_button.size_flags_vertical = Control.SIZE_EXPAND_FILL
		robot_button.pressed.connect(_on_robot_selected.bind(robot.get("id", "")))
		
		robot_panel.add_child(robot_button)
		robot_list.add_child(robot_panel)
		robot_buttons[robot.get("id", "")] = robot_button

func _update_production_ui():
	var selected_index = robot_type_option.selected
	if selected_index < 0 or selected_index >= robot_types.size():
		return
	
	var robot_id = robot_types.keys()[selected_index]
	var robot_data = robot_types[robot_id]
	
	# Update cost display
	var cost_text = "Cost: "
	var cost_parts = []
	
	if "money" in robot_data.cost:
		cost_parts.append("$%s" % [_format_number(robot_data.cost.money)])
	if "materials" in robot_data.cost:
		cost_parts.append("%s Materials" % [_format_number(robot_data.cost.materials)])
	if "energy" in robot_data.cost:
		cost_parts.append("%s Energy" % [_format_number(robot_data.cost.energy)])
	if "rd_points" in robot_data.cost:
		cost_parts.append("%s R&D" % [_format_number(robot_data.cost.rd_points)])
	
	robot_cost_label.text = cost_text + ", ".join(cost_parts)
	
	# Check if can afford
	var can_afford = _can_afford_robot(robot_data.cost)
	build_robot_button.disabled = is_producing or not can_afford
	
	if is_producing:
		production_progress.visible = true
		production_label.visible = true
	else:
		production_progress.visible = false
		production_label.visible = false

func _update_production_stats():
	var production_rates = {"materials": 0.0, "energy": 0.0, "rd_points": 0.0}
	if robot_manager.has_method("get_production_rates"):
		production_rates = robot_manager.get_production_rates()
	
	materials_production_label.text = "Materials: +%s/min" % [_format_number(production_rates.materials * 60)]
	energy_production_label.text = "Energy: +%s/min" % [_format_number(production_rates.energy * 60)]
	rd_production_label.text = "R&D: +%s/min" % [_format_number(production_rates.rd_points * 60)]

func _update_selected_robot_info():
	if selected_robot_id.is_empty():
		selected_robot_label.text = "No robot selected"
		_disable_all_task_buttons()
		return
	
	var robot = null
	if robot_manager.has_method("get_robot"):
		robot = robot_manager.get_robot(selected_robot_id)
	
	if not robot:
		selected_robot_label.text = "Robot not found"
		_disable_all_task_buttons()
		return
	
	selected_robot_label.text = "Selected: %s (%s)" % [
		robot.get("name", "Unknown"), 
		robot.get("type", "unknown").replace("_", " ").capitalize()
	]
	
	# Update task button availability
	var robot_type = robot.get("type", "")
	var robot_data = robot_types.get(robot_type, {})
	var capabilities = robot_data.get("capabilities", [])
	
	for button in task_buttons_container.get_children():
		var task = button.text.to_upper()
		button.disabled = task != "IDLE" and task not in capabilities

func _disable_all_task_buttons():
	for button in task_buttons_container.get_children():
		button.disabled = true

func _can_afford_robot(cost: Dictionary) -> bool:
	if cost.get("money", 0) > resource_manager.get_money():
		return false
	if cost.get("materials", 0) > resource_manager.get_materials():
		return false
	if cost.get("energy", 0) > resource_manager.get_energy():
		return false
	if cost.get("rd_points", 0) > resource_manager.get_rd_points():
		return false
	return true

func _on_robot_type_selected(_index: int):
	_update_production_ui()

func _on_build_robot_button_pressed():
	if is_producing:
		return
	
	var selected_index = robot_type_option.selected
	if selected_index < 0 or selected_index >= robot_types.size():
		return
	
	var robot_id = robot_types.keys()[selected_index]
	var robot_data = robot_types[robot_id]
	
	if _can_afford_robot(robot_data.cost) and robot_manager.has_method("start_robot_production"):
		robot_manager.start_robot_production(robot_id, robot_data)
		is_producing = true
		production_duration = robot_data.production_time
		production_timer = 0.0
		_update_production_ui()

func _on_robot_selected(robot_id: String):
	selected_robot_id = robot_id
	_update_selected_robot_info()

func _on_task_button_pressed(task: String):
	if selected_robot_id.is_empty():
		return
	
	if robot_manager.has_method("assign_robot_task"):
		robot_manager.assign_robot_task(selected_robot_id, task)

func _on_robot_built(_robot_data: Dictionary):
	_update_robot_display()
	_update_resource_display()

func _on_robot_task_changed(_robot_id: String, _new_task: String):
	_update_robot_display()
	_update_selected_robot_info()
	_update_production_stats()

func _on_production_completed():
	_complete_production()

func _complete_production():
	is_producing = false
	production_timer = 0.0
	production_duration = 0.0
	if robot_manager.has_method("complete_robot_production"):
		robot_manager.complete_robot_production()
	_update_production_ui()

func _on_resources_changed():
	_update_resource_display()
	_update_production_ui()

func _format_number(value: float) -> String:
	if value >= 1000000:
		return "%.1fM" % (value / 1000000.0)
	elif value >= 1000:
		return "%.1fK" % (value / 1000.0)
	else:
		return str(int(value))

func _on_back_button_pressed():
	ui_manager.show_game_main()

func show_ui():
	visible = true
	_update_all_ui()

func hide_ui():
	visible = false
