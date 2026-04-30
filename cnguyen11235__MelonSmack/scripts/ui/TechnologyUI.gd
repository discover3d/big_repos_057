extends Control

class_name TechnologyUI

# UI References
@onready var tech_tree_container: GridContainer = $VBoxContainer/ScrollContainer/TechTreeContainer
@onready var tech_info_panel: Panel = $VBoxContainer/TechInfoPanel
@onready var tech_name_label: Label = $VBoxContainer/TechInfoPanel/VBoxContainer/TechNameLabel
@onready var tech_description_label: Label = $VBoxContainer/TechInfoPanel/VBoxContainer/TechDescriptionLabel
@onready var tech_cost_label: Label = $VBoxContainer/TechInfoPanel/VBoxContainer/TechCostLabel
@onready var tech_requirements_label: Label = $VBoxContainer/TechInfoPanel/VBoxContainer/TechRequirementsLabel
@onready var research_button: Button = $VBoxContainer/TechInfoPanel/VBoxContainer/ResearchButton
@onready var back_button: Button = $VBoxContainer/HeaderPanel/BackButton
@onready var resources_panel: Panel = $VBoxContainer/HeaderPanel/ResourcesPanel
@onready var money_label: Label = $VBoxContainer/HeaderPanel/ResourcesPanel/HBoxContainer/MoneyLabel
@onready var materials_label: Label = $VBoxContainer/HeaderPanel/ResourcesPanel/HBoxContainer/MaterialsLabel
@onready var energy_label: Label = $VBoxContainer/HeaderPanel/ResourcesPanel/HBoxContainer/EnergyLabel
@onready var rd_points_label: Label = $VBoxContainer/HeaderPanel/ResourcesPanel/HBoxContainer/RDPointsLabel

# Tech button references
var tech_buttons: Dictionary = {}
var selected_tech_id: String = ""

# Managers
var tech_manager: TechTreeManager
var resource_manager: ResourceManager
var ui_manager: UIManager

func _ready():
	# Get manager references
	tech_manager = TechTreeManager
	resource_manager = ResourceManager
	ui_manager = UIManager
	
	# Connect signals
	back_button.pressed.connect(_on_back_button_pressed)
	research_button.pressed.connect(_on_research_button_pressed)
	
	# Connect manager signals safely
	if tech_manager.has_signal("technology_researched"):
		tech_manager.technology_researched.connect(_on_technology_researched)
	if tech_manager.has_signal("research_started"):
		tech_manager.research_started.connect(_on_research_started)
	if tech_manager.has_signal("research_completed"):
		tech_manager.research_completed.connect(_on_research_completed)
	if resource_manager.has_signal("resources_changed"):
		resource_manager.resources_changed.connect(_on_resources_changed)
	
	# Initialize UI
	_setup_tech_tree()
	_update_resource_display()
	_hide_tech_info()

func _setup_tech_tree():
	# Clear existing buttons
	for child in tech_tree_container.get_children():
		child.queue_free()
	tech_buttons.clear()
	
	# Set up grid container
	tech_tree_container.columns = 4  # 4 columns for tier layout
	
	# Create tech buttons for each tier
	for tier in range(1, 6):  # Tiers 1-5
		var tier_techs = []
		if tech_manager.has_method("get_technologies_by_tier"):
			tier_techs = tech_manager.get_technologies_by_tier(tier)
		
		for tech_data in tier_techs:
			var tech_button = _create_tech_button(tech_data)
			tech_tree_container.add_child(tech_button)
			
			# Get tech ID safely for dictionary key
			var tech_id = ""
			if tech_data is Dictionary:
				tech_id = tech_data.get("id", "")
			elif tech_data != null and tech_data.has_method("get"):
				tech_id = tech_data.get("id") if tech_data.get("id") != null else ""
			elif tech_data != null:
				tech_id = tech_data.id if "id" in tech_data else ""
			
			if not tech_id.is_empty():
				tech_buttons[tech_id] = tech_button

func _create_tech_button(tech_data) -> Button:
	var button = Button.new()
	var tech_name = "Unknown Tech"
	var tech_id = ""
	
	if tech_data is Dictionary:
		tech_name = tech_data.get("name", "Unknown Tech")
		tech_id = tech_data.get("id", "")
	elif tech_data != null and tech_data.has_method("get"):
		tech_name = tech_data.get("name") if tech_data.get("name") != null else "Unknown Tech"
		tech_id = tech_data.get("id") if tech_data.get("id") != null else ""
	elif tech_data != null:
		# Try direct property access for objects
		tech_name = tech_data.name if "name" in tech_data else "Unknown Tech"
		tech_id = tech_data.id if "id" in tech_data else ""
	
	button.text = tech_name
	button.custom_minimum_size = Vector2(150, 100)
	
	# Style button based on research status
	_update_tech_button_style(button, tech_data)
	
	# Connect button signal
	button.pressed.connect(_on_tech_button_pressed.bind(tech_id))
	
	return button

func _update_tech_button_style(button: Button, tech_data):
	var is_researched = false
	var can_research = false
	var is_researching = false
	var tech_id = ""
	
	# Get tech ID safely
	if tech_data is Dictionary:
		tech_id = tech_data.get("id", "")
	elif tech_data != null and tech_data.has_method("get"):
		tech_id = tech_data.get("id") if tech_data.get("id") != null else ""
	elif tech_data != null:
		# Try direct property access for objects
		tech_id = tech_data.id if "id" in tech_data else ""
	
	if not tech_id.is_empty():
		if tech_manager.has_method("is_technology_researched"):
			is_researched = tech_manager.is_technology_researched(tech_id)
		if tech_manager.has_method("can_research_technology"):
			can_research = tech_manager.can_research_technology(tech_id)
		if tech_manager.has_method("is_researching_technology"):
			is_researching = tech_manager.is_researching_technology(tech_id)
	
	if is_researched:
		button.modulate = Color.GREEN
		button.disabled = true
	elif is_researching:
		button.modulate = Color.YELLOW
		button.disabled = true
	elif can_research:
		button.modulate = Color.WHITE
		button.disabled = false
	else:
		button.modulate = Color.GRAY
		button.disabled = true

func _on_tech_button_pressed(tech_id: String):
	selected_tech_id = tech_id
	_show_tech_info(tech_id)

func _show_tech_info(tech_id: String):
	var tech_data = null
	if tech_manager.has_method("get_technology_data"):
		tech_data = tech_manager.get_technology_data(tech_id)
	
	if not tech_data:
		return
	
	tech_info_panel.visible = true
	tech_name_label.text = tech_data.get("name", "Unknown Technology")
	tech_description_label.text = tech_data.get("description", "No description available")
	
	# Format cost display
	var cost_text = "Cost: "
	var cost_data = tech_data.get("cost", {})
	if cost_data.get("money", 0) > 0:
		cost_text += "$%s " % [_format_number(cost_data.money)]
	if cost_data.get("materials", 0) > 0:
		cost_text += "%s Materials " % [_format_number(cost_data.materials)]
	if cost_data.get("energy", 0) > 0:
		cost_text += "%s Energy " % [_format_number(cost_data.energy)]
	if cost_data.get("rd_points", 0) > 0:
		cost_text += "%s R&D " % [_format_number(cost_data.rd_points)]
	tech_cost_label.text = cost_text
	
	# Format requirements display
	var req_text = "Requirements: "
	var prerequisites = tech_data.get("prerequisites", [])
	if prerequisites.is_empty():
		req_text += "None"
	else:
		var req_names = []
		for prereq_id in prerequisites:
			var prereq_data = null
			if tech_manager.has_method("get_technology_data"):
				prereq_data = tech_manager.get_technology_data(prereq_id)
			if prereq_data:
				req_names.append(prereq_data.get("name", "Unknown"))
		req_text += ", ".join(req_names)
	tech_requirements_label.text = req_text
	
	# Update research button
	var can_research = false
	var is_researched = false
	var is_researching = false
	
	if tech_manager.has_method("can_research_technology"):
		can_research = tech_manager.can_research_technology(tech_id)
	if tech_manager.has_method("is_technology_researched"):
		is_researched = tech_manager.is_technology_researched(tech_id)
	if tech_manager.has_method("is_researching_technology"):
		is_researching = tech_manager.is_researching_technology(tech_id)
	
	if is_researched:
		research_button.text = "Researched"
		research_button.disabled = true
	elif is_researching:
		research_button.text = "Researching..."
		research_button.disabled = true
	elif can_research:
		research_button.text = "Research"
		research_button.disabled = false
	else:
		research_button.text = "Cannot Research"
		research_button.disabled = true

func _hide_tech_info():
	tech_info_panel.visible = false
	selected_tech_id = ""

func _on_research_button_pressed():
	if selected_tech_id.is_empty():
		return
	
	var can_research = false
	if tech_manager.has_method("can_research_technology"):
		can_research = tech_manager.can_research_technology(selected_tech_id)
	
	if can_research and tech_manager.has_method("start_research"):
		tech_manager.start_research(selected_tech_id)
		_show_tech_info(selected_tech_id)  # Refresh info display

func _on_technology_researched(tech_id: String):
	# Update the specific tech button
	if tech_id in tech_buttons:
		var tech_data = null
		if tech_manager.has_method("get_technology_data"):
			tech_data = tech_manager.get_technology_data(tech_id)
		if tech_data:
			_update_tech_button_style(tech_buttons[tech_id], tech_data)
	
	# Update all buttons in case prerequisites changed
	_update_all_tech_buttons()
	
	# Update info panel if this tech is selected
	if selected_tech_id == tech_id:
		_show_tech_info(tech_id)

func _on_research_started(tech_id: String):
	if tech_id in tech_buttons:
		var tech_data = null
		if tech_manager.has_method("get_technology_data"):
			tech_data = tech_manager.get_technology_data(tech_id)
		if tech_data:
			_update_tech_button_style(tech_buttons[tech_id], tech_data)
	
	if selected_tech_id == tech_id:
		_show_tech_info(tech_id)

func _on_research_completed(tech_id: String):
	_on_technology_researched(tech_id)

func _update_all_tech_buttons():
	for tech_id in tech_buttons:
		var tech_data = null
		if tech_manager.has_method("get_technology_data"):
			tech_data = tech_manager.get_technology_data(tech_id)
		if tech_data:
			_update_tech_button_style(tech_buttons[tech_id], tech_data)

func _on_resources_changed():
	_update_resource_display()

func _update_resource_display():
	money_label.text = "$%s" % [_format_number(resource_manager.get_money())]
	materials_label.text = "%s Materials" % [_format_number(resource_manager.get_materials())]
	energy_label.text = "%s Energy" % [_format_number(resource_manager.get_energy())]
	rd_points_label.text = "%s R&D" % [_format_number(resource_manager.get_rd_points())]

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
	_update_resource_display()
	_update_all_tech_buttons()

func hide_ui():
	visible = false
	_hide_tech_info()
