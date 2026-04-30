extends Control

# UI References
@onready var main_menu_container: VBoxContainer = $MainMenuContainer
@onready var phase_label: Label = $MainMenuContainer/PhaseLabel
@onready var money_label: Label = $MainMenuContainer/MoneyLabel
@onready var navigation_buttons: VBoxContainer = $MainMenuContainer/NavigationButtons

# Scene references - declare all UI scenes
@onready var software_company_ui = $SoftwareCompanyUI
@onready var stock_market_ui = $StockMarketUI
@onready var space_empire_ui = $SpaceEmpireUI
@onready var robot_ui_scene = $RobotUI
@onready var technology_ui = $TechnologyUI

# Manager references
var game_state_manager: GameStateManager
var resource_manager: ResourceManager
var ui_manager: UIManager

func _ready():
	# Add to group for UIManager to find
	add_to_group("game_main")
	
	# Get manager references
	game_state_manager = GameStateManager
	resource_manager = ResourceManager
	ui_manager = UIManager
	
	# Initialize UI
	_setup_navigation_buttons()
	_update_display()
	
	# Connect signals
	if resource_manager.has_signal("resources_changed"):
		resource_manager.resources_changed.connect(_update_display)
	if game_state_manager.has_signal("phase_changed"):
		game_state_manager.phase_changed.connect(_on_phase_changed)

func _setup_navigation_buttons():
	# Clear existing buttons
	for child in navigation_buttons.get_children():
		child.queue_free()
	
	var current_phase = 1  # Default phase
	if game_state_manager.has_method("get_current_phase"):
		current_phase = game_state_manager.get_current_phase()
	
	# Phase 1: Software Company (always available)
	var software_button = Button.new()
	software_button.text = "Software Company"
	software_button.pressed.connect(_show_software_company)
	navigation_buttons.add_child(software_button)
	
	# Phase 2: Stock Market (available from phase 2+)
	if current_phase >= 2:
		var stock_button = Button.new()
		stock_button.text = "Stock Market"
		stock_button.pressed.connect(_show_stock_market)
		navigation_buttons.add_child(stock_button)
	
	# Phase 3: Technology Tree (available from phase 3+)
	if current_phase >= 3:
		var tech_button = Button.new()
		tech_button.text = "Technology Tree"
		tech_button.pressed.connect(_show_technology)
		navigation_buttons.add_child(tech_button)
		
		var robot_button = Button.new()
		robot_button.text = "Robot Management"
		robot_button.pressed.connect(_show_robot_management)
		navigation_buttons.add_child(robot_button)
	
	# Phase 4: Space Empire (available from phase 4+)
	if current_phase >= 4:
		var space_button = Button.new()
		space_button.text = "Space Empire"
		space_button.pressed.connect(_show_space_empire)
		navigation_buttons.add_child(space_button)
	
	# Development/Debug buttons (always available for testing)
	var separator = HSeparator.new()
	navigation_buttons.add_child(separator)
	
	# Debug buttons for testing all UIs
	if OS.is_debug_build():
		#var debug_label = Label.new()
		#debug_label.text = "Debug Controls:"
		#debug_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		#navigation_buttons.add_child(debug_label)
		
		if current_phase < 2:
			var debug_stock_button = Button.new()
			debug_stock_button.text = "Stock Market"
			debug_stock_button.pressed.connect(_show_stock_market)
			debug_stock_button.modulate = Color.YELLOW
			navigation_buttons.add_child(debug_stock_button)
		
		if current_phase < 3:
			var debug_tech_button = Button.new()
			debug_tech_button.text = "Technology"
			debug_tech_button.pressed.connect(_show_technology)
			debug_tech_button.modulate = Color.YELLOW
			navigation_buttons.add_child(debug_tech_button)
			
			var debug_robot_button = Button.new()
			debug_robot_button.text = "Robots"
			debug_robot_button.pressed.connect(_show_robot_management)
			debug_robot_button.modulate = Color.YELLOW
			navigation_buttons.add_child(debug_robot_button)
		
		if current_phase < 4:
			var debug_space_button = Button.new()
			debug_space_button.text = "Space Empire"
			debug_space_button.pressed.connect(_show_space_empire)
			debug_space_button.modulate = Color.YELLOW
			navigation_buttons.add_child(debug_space_button)

func _update_display():
	var current_phase = game_state_manager.get_current_phase()
	var phase_name = game_state_manager.get_phase_name()
	
	phase_label.text = "Phase %d: %s" % [current_phase, phase_name]
	money_label.text = "Money: $%s" % [_format_number(resource_manager.get_money())]

func _show_software_company():
	_hide_all_uis()
	main_menu_container.visible = false
	if software_company_ui and software_company_ui.has_method("show_ui"):
		software_company_ui.show_ui()
	elif software_company_ui:
		software_company_ui.visible = true

func _show_stock_market():
	_hide_all_uis()
	main_menu_container.visible = false
	if stock_market_ui and stock_market_ui.has_method("show_ui"):
		stock_market_ui.show_ui()
	elif stock_market_ui:
		stock_market_ui.visible = true

func _show_technology():
	_hide_all_uis()
	main_menu_container.visible = false
	if technology_ui and technology_ui.has_method("show_ui"):
		technology_ui.show_ui()
	elif technology_ui:
		technology_ui.visible = true

func _show_robot_management():
	_hide_all_uis()
	main_menu_container.visible = false
	if robot_ui_scene and robot_ui_scene.has_method("show_ui"):
		robot_ui_scene.show_ui()
	elif robot_ui_scene:
		robot_ui_scene.visible = true

func _show_space_empire():
	_hide_all_uis()
	main_menu_container.visible = false
	if space_empire_ui and space_empire_ui.has_method("show_ui"):
		space_empire_ui.show_ui()
	elif space_empire_ui:
		space_empire_ui.visible = true

func _hide_all_uis():
	main_menu_container.visible = true
	
	if software_company_ui and software_company_ui.has_method("hide_ui"):
		software_company_ui.hide_ui()
	elif software_company_ui:
		software_company_ui.visible = false
	
	if stock_market_ui and stock_market_ui.has_method("hide_ui"):
		stock_market_ui.hide_ui()
	elif stock_market_ui:
		stock_market_ui.visible = false
	
	if space_empire_ui and space_empire_ui.has_method("hide_ui"):
		space_empire_ui.hide_ui()
	elif space_empire_ui:
		space_empire_ui.visible = false
	
	if robot_ui_scene and robot_ui_scene.has_method("hide_ui"):
		robot_ui_scene.hide_ui()
	elif robot_ui_scene:
		robot_ui_scene.visible = false
	
	if technology_ui and technology_ui.has_method("hide_ui"):
		technology_ui.hide_ui()
	elif technology_ui:
		technology_ui.visible = false

func show_main_menu():
	_hide_all_uis()
	main_menu_container.visible = true

func _on_phase_changed(_new_phase: int):
	_setup_navigation_buttons()
	_update_display()

func _format_number(value: float) -> String:
	if value >= 1000000:
		return "%.1fM" % (value / 1000000.0)
	elif value >= 1000:
		return "%.1fK" % (value / 1000.0)
	else:
		return str(int(value))
