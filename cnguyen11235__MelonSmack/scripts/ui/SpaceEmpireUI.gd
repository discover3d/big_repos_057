extends Control

@onready var back_button: Button = $MainContainer/LeftPanel/HeaderPanel/BackButton
@onready var current_location_label = $MainContainer/LeftPanel/EmpireOverview/VBoxContainer/CurrentLocationLabel
@onready var total_population_label = $MainContainer/LeftPanel/EmpireOverview/VBoxContainer/TotalPopulationLabel
@onready var colonies_label = $MainContainer/LeftPanel/EmpireOverview/VBoxContainer/ColoniesLabel
@onready var fleet_size_label = $MainContainer/LeftPanel/EmpireOverview/VBoxContainer/FleetSizeLabel
@onready var materials_label = $MainContainer/LeftPanel/EmpireOverview/VBoxContainer/ResourcesSection/MaterialsLabel
@onready var energy_label = $MainContainer/LeftPanel/EmpireOverview/VBoxContainer/ResourcesSection/EnergyLabel
@onready var influence_label = $MainContainer/LeftPanel/EmpireOverview/VBoxContainer/ResourcesSection/InfluenceLabel

@onready var destination_option = $MainContainer/LeftPanel/SpaceOperations/VBoxContainer/TravelSection/DestinationOption
@onready var travel_cost_label = $MainContainer/LeftPanel/SpaceOperations/VBoxContainer/TravelSection/TravelCostLabel
@onready var travel_button = $MainContainer/LeftPanel/SpaceOperations/VBoxContainer/TravelSection/TravelButton

@onready var map_container = $MainContainer/CenterPanel/GalaxyMap/VBoxContainer/MapContainer
@onready var planets_container = $MainContainer/CenterPanel/PlanetsList/VBoxContainer/PlanetsScrollContainer/PlanetsContainer

@onready var planet_name_label = $MainContainer/RightPanel/CurrentPlanetDetails/VBoxContainer/PlanetNameLabel
@onready var status_label = $MainContainer/RightPanel/CurrentPlanetDetails/VBoxContainer/StatusLabel
@onready var population_label = $MainContainer/RightPanel/CurrentPlanetDetails/VBoxContainer/PopulationLabel
@onready var infrastructure_label = $MainContainer/RightPanel/CurrentPlanetDetails/VBoxContainer/InfrastructureLabel
@onready var production_label = $MainContainer/RightPanel/CurrentPlanetDetails/VBoxContainer/ProductionLabel
@onready var terraforming_label = $MainContainer/RightPanel/CurrentPlanetDetails/VBoxContainer/TerraformingLabel
@onready var events_container = $MainContainer/RightPanel/SpaceEvents/VBoxContainer/EventsScrollContainer/EventsContainer

var planet_cards: Array = []
var map_planet_buttons: Array = []
var selected_destination: int = -1

func _ready():
	back_button.pressed.connect(_on_back_button_pressed)
	_setup_destinations()
	_create_galaxy_map()
	_connect_signals()
	_update_ui()

func _on_back_button_pressed():
	UIManager.show_game_main()
	
func _setup_destinations():
	destination_option.clear()
	destination_option.add_item("Select Destination...")
	
	var current_planet = MapManager.get_current_planet()
	for planet_type in MapManager.PlanetType.values():
		var planet = MapManager.get_planet(planet_type)
		if planet and planet.unlocked and planet_type != MapManager.current_planet:
			var icon = _get_planet_icon(planet_type)
			destination_option.add_item("%s %s" % [icon, planet.name])

func _create_galaxy_map():
	# Clear existing map
	for button in map_planet_buttons:
		button.queue_free()
	map_planet_buttons.clear()
	
	# Create planet buttons in a galaxy layout
	var planet_positions = {
		MapManager.PlanetType.EARTH: Vector2(200, 150),
		MapManager.PlanetType.MOON: Vector2(250, 120),
		MapManager.PlanetType.MARS: Vector2(350, 180),
		MapManager.PlanetType.ASTEROID_BELT: Vector2(420, 100),
		MapManager.PlanetType.EUROPA: Vector2(500, 160)
	}
	
	for planet_type in MapManager.PlanetType.values():
		var planet = MapManager.get_planet(planet_type)
		if planet and planet.unlocked:
			var button = _create_planet_button(planet, planet_type)
			var pos = planet_positions.get(planet_type, Vector2(100, 100))
			button.position = pos
			map_container.add_child(button)
			map_planet_buttons.append(button)
	
	# Draw connections between planets
	_draw_planet_connections()

func _create_planet_button(planet, planet_type) -> Control:
	var button = Button.new()
	button.size = Vector2(80, 80)
	button.text = _get_planet_icon(planet_type)
	button.add_theme_font_size_override("font_size", 24)
	
	# Style based on planet status
	var button_style = StyleBoxFlat.new()
	if planet_type == MapManager.current_planet:
		button_style.bg_color = Color(0.2, 0.8, 0.2, 0.8)  # Current location - green
		button_style.border_color = Color(0.4, 1.0, 0.4, 1)
	elif planet.colonized:
		button_style.bg_color = Color(0.2, 0.4, 0.8, 0.8)  # Colonized - blue
		button_style.border_color = Color(0.4, 0.6, 1.0, 1)
	else:
		button_style.bg_color = Color(0.4, 0.4, 0.4, 0.8)  # Uncolonized - gray
		button_style.border_color = Color(0.6, 0.6, 0.6, 1)
	
	button_style.corner_radius_top_left = 40
	button_style.corner_radius_top_right = 40
	button_style.corner_radius_bottom_left = 40
	button_style.corner_radius_bottom_right = 40
	button_style.border_width_left = 3
	button_style.border_width_top = 3
	button_style.border_width_right = 3
	button_style.border_width_bottom = 3
	button.add_theme_stylebox_override("normal", button_style)
	
	button.pressed.connect(_on_map_planet_selected.bind(planet_type))
	button.tooltip_text = "%s\nPopulation: %s\nStatus: %s" % [
		planet.name,
		UIManager.format_number(planet.population),
		"Colonized" if planet.colonized else "Uncolonized"
	]
	
	return button

func _draw_planet_connections():
	# This would be implemented with Line2D nodes or custom drawing
	# For now, we'll use a simple approach with visual indicators
	pass

func _connect_signals():
	MapManager.location_unlocked.connect(_on_location_unlocked)
	MapManager.colony_established.connect(_on_colony_established)
	EventManager.event_triggered.connect(_on_space_event)

func _process(delta):
	_update_ui()

func _update_ui():
	_update_empire_overview()
	_update_current_planet_details()
	_update_travel_options()
	_update_planet_cards()

func _update_empire_overview():
	var current_planet = MapManager.get_current_planet()
	current_location_label.text = "🌍 Current: %s" % current_planet.name
	
	# Calculate total population across all colonies
	var total_population = 0
	var colony_count = 0
	for planet_type in MapManager.PlanetType.values():
		var planet = MapManager.get_planet(planet_type)
		if planet and planet.colonized:
			total_population += planet.population
			colony_count += 1
	
	total_population_label.text = "👥 Total Population: %s" % UIManager.format_number(total_population)
	colonies_label.text = "🏘️ Colonies: %d" % colony_count
	
	# Fleet size based on unlocked space tech and colonies
	var fleet_size = colony_count + TechTreeManager.get_unlocked_technologies().size()
	fleet_size_label.text = "🚀 Fleet Size: %d" % fleet_size
	
	# Resources
	materials_label.text = "🔨 Materials: %s" % UIManager.format_number(ResourceManager.get_resource("materials"))
	energy_label.text = "⚡ Energy: %s" % UIManager.format_number(ResourceManager.get_resource("energy"))
	influence_label.text = "👑 Influence: %s" % UIManager.format_number(ResourceManager.get_resource("influence"))

func _update_current_planet_details():
	var current_planet = MapManager.get_current_planet()
	planet_name_label.text = current_planet.name
	
	if current_planet.colonized:
		status_label.text = "✅ Colonized"
		status_label.add_theme_color_override("font_color", Color.GREEN)
	else:
		status_label.text = "🌍 Habitable"
		status_label.add_theme_color_override("font_color", Color.YELLOW)
	
	population_label.text = "👥 Population: %s" % UIManager.format_number(current_planet.population)
	infrastructure_label.text = "🏗️ Infrastructure: Level %d" % current_planet.infrastructure_level
	
	# Calculate production rate
	var production_rate = current_planet.infrastructure_level * 5 + (current_planet.population / 100)
	production_label.text = "🏭 Production: %s/hour" % UIManager.format_number(production_rate)
	
	# Terraforming progress (simplified calculation)
	var terraforming_progress = min(100, current_planet.infrastructure_level * 20 + (current_planet.population / 50))
	terraforming_label.text = "🌱 Terraforming: %d%%" % terraforming_progress

func _update_travel_options():
	if selected_destination >= 0 and selected_destination < destination_option.get_item_count():
		var destination_text = destination_option.get_item_text(selected_destination)
		var cost_money = 500 + (selected_destination * 200)
		var cost_energy = 30 + (selected_destination * 10)
		
		travel_cost_label.text = "💰 Travel Cost: %s + %d Energy" % [
			UIManager.format_currency(cost_money), cost_energy
		]
		travel_button.disabled = false
	else:
		travel_cost_label.text = "💰 Travel Cost: Select destination"
		travel_button.disabled = true

func _update_planet_cards():
	# Clear existing cards
	for card in planet_cards:
		card.queue_free()
	planet_cards.clear()
	
	# Create cards for all unlocked planets
	for planet_type in MapManager.PlanetType.values():
		var planet = MapManager.get_planet(planet_type)
		if planet and planet.unlocked:
			var card = _create_planet_card(planet, planet_type)
			planets_container.add_child(card)
			planet_cards.append(card)

func _create_planet_card(planet, planet_type) -> Control:
	var card = Panel.new()
	card.custom_minimum_size = Vector2(0, 120)
	
	# Style based on planet status
	var card_style = StyleBoxFlat.new()
	if planet_type == MapManager.current_planet:
		card_style.bg_color = Color(0.15, 0.4, 0.15, 0.9)  # Current location
		card_style.border_color = Color(0.3, 0.6, 0.3, 1)
	elif planet.colonized:
		card_style.bg_color = Color(0.1, 0.2, 0.4, 0.9)  # Colonized
		card_style.border_color = Color(0.2, 0.4, 0.6, 1)
	else:
		card_style.bg_color = Color(0.2, 0.2, 0.2, 0.9)  # Uncolonized
		card_style.border_color = Color(0.4, 0.4, 0.4, 1)
	
	card_style.corner_radius_top_left = 8
	card_style.corner_radius_top_right = 8
	card_style.corner_radius_bottom_left = 8
	card_style.corner_radius_bottom_right = 8
	card_style.border_width_left = 2
	card_style.border_width_top = 2
	card_style.border_width_right = 2
	card_style.border_width_bottom = 2
	card.add_theme_stylebox_override("panel", card_style)
	
	var vbox = VBoxContainer.new()
	card.add_child(vbox)
	vbox.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	vbox.offset_left = 15
	vbox.offset_top = 10
	vbox.offset_right = -15
	vbox.offset_bottom = -10
	
	# Planet header
	var header_container = HBoxContainer.new()
	vbox.add_child(header_container)
	
	var planet_label = Label.new()
	planet_label.text = "%s %s" % [_get_planet_icon(planet_type), planet.name]
	planet_label.add_theme_font_size_override("font_size", 18)
	planet_label.add_theme_color_override("font_color", Color.WHITE)
	planet_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	header_container.add_child(planet_label)
	
	var current_indicator = Label.new()
	if planet_type == MapManager.current_planet:
		current_indicator.text = "📍 HERE"
		current_indicator.add_theme_color_override("font_color", Color.GREEN)
	header_container.add_child(current_indicator)
	
	# Planet info
	var info_container = GridContainer.new()
	info_container.columns = 2
	vbox.add_child(info_container)
	
	var pop_label = Label.new()
	pop_label.text = "👥 Population:"
	info_container.add_child(pop_label)
	
	var pop_value = Label.new()
	pop_value.text = UIManager.format_number(planet.population)
	pop_value.add_theme_color_override("font_color", Color(0.8, 0.9, 0.8))
	info_container.add_child(pop_value)
	
	var infra_label = Label.new()
	infra_label.text = "🏗️ Infrastructure:"
	info_container.add_child(infra_label)
	
	var infra_value = Label.new()
	infra_value.text = "Level %d" % planet.infrastructure_level
	infra_value.add_theme_color_override("font_color", Color(0.8, 0.8, 0.9))
	info_container.add_child(infra_value)
	
	# Action buttons
	var actions_container = HBoxContainer.new()
	vbox.add_child(actions_container)
	
	if planet_type != MapManager.current_planet:
		var travel_btn = Button.new()
		travel_btn.text = "🚀 Travel"
		travel_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		travel_btn.pressed.connect(_on_travel_to_planet.bind(planet_type))
		actions_container.add_child(travel_btn)
	
	if not planet.colonized and planet_type != MapManager.PlanetType.EARTH:
		var colonize_btn = Button.new()
		colonize_btn.text = "🏘️ Colonize"
		colonize_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		colonize_btn.pressed.connect(_on_colonize_planet.bind(planet_type))
		actions_container.add_child(colonize_btn)
	
	if planet.colonized:
		var upgrade_btn = Button.new()
		upgrade_btn.text = "⬆️ Upgrade"
		upgrade_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		upgrade_btn.pressed.connect(_on_upgrade_planet.bind(planet_type))
		actions_container.add_child(upgrade_btn)
	
	return card

func _get_planet_icon(planet_type) -> String:
	match planet_type:
		MapManager.PlanetType.EARTH:
			return "🌍"
		MapManager.PlanetType.MOON:
			return "🌙"
		MapManager.PlanetType.MARS:
			return "🔴"
		MapManager.PlanetType.ASTEROID_BELT:
			return "☄️"
		MapManager.PlanetType.EUROPA:
			return "🧊"
		_:
			return "🪐"

func _add_space_event(event_name: String, description: String, color: Color):
	var event_card = Panel.new()
	event_card.custom_minimum_size = Vector2(0, 70)
	
	var vbox = VBoxContainer.new()
	event_card.add_child(vbox)
	vbox.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	vbox.offset_left = 8
	vbox.offset_top = 5
	vbox.offset_right = -8
	vbox.offset_bottom = -5
	
	var title_label = Label.new()
	title_label.text = "📡 " + event_name
	title_label.add_theme_font_size_override("font_size", 12)
	title_label.add_theme_color_override("font_color", color)
	title_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	vbox.add_child(title_label)
	
	var desc_label = Label.new()
	desc_label.text = description
	desc_label.add_theme_font_size_override("font_size", 10)
	desc_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	vbox.add_child(desc_label)
	
	events_container.add_child(event_card)
	
	# Keep only last 6 events
	if events_container.get_child_count() > 6:
		events_container.get_child(0).queue_free()

# Signal handlers
func _on_location_unlocked(location_name: String):
	_setup_destinations()
	_create_galaxy_map()
	_update_planet_cards()

func _on_colony_established(planet_name: String):
	_create_galaxy_map()
	_update_planet_cards()
	_add_space_event("Colony Established", "Successfully established colony on " + planet_name, Color.GREEN)

func _on_space_event(event_name: String, event_type: String):
	if event_type == "Space":
		_add_space_event(event_name, "Cosmic event affecting space operations", Color.PURPLE)

# Button handlers
func _on_destination_selected(index: int):
	selected_destination = index

func _on_travel_button_pressed():
	if selected_destination > 0 and selected_destination < destination_option.get_item_count():
		# Calculate destination planet type based on selection
		var unlocked_planets = []
		for planet_type in MapManager.PlanetType.values():
			var planet = MapManager.get_planet(planet_type)
			if planet and planet.unlocked and planet_type != MapManager.current_planet:
				unlocked_planets.append(planet_type)
		
		if selected_destination - 1 < unlocked_planets.size():
			var target_planet = unlocked_planets[selected_destination - 1]
			_on_travel_to_planet(target_planet)

func _on_travel_to_planet(planet_type):
	var cost_money = 500 + (planet_type * 200)
	var cost_energy = 30 + (planet_type * 10)
	
	if MapManager.travel_to_planet(planet_type):
		var planet = MapManager.get_planet(planet_type)
		UIManager.show_notification("Traveled to " + planet.name, Color.PURPLE)
		_setup_destinations()
		_create_galaxy_map()
	else:
		UIManager.show_notification("Cannot travel (insufficient resources)", Color.RED)

func _on_map_planet_selected(planet_type):
	if planet_type != MapManager.current_planet:
		_on_travel_to_planet(planet_type)

func _on_establish_colony_button_pressed():
	var current_planet_type = MapManager.current_planet
	if MapManager.establish_colony(current_planet_type):
		var planet = MapManager.get_current_planet()
		UIManager.show_notification("Established colony on " + planet.name, Color.GREEN)
	else:
		UIManager.show_notification("Cannot establish colony (insufficient resources)", Color.RED)

func _on_upgrade_infra_button_pressed():
	var current_planet_type = MapManager.current_planet
	if MapManager.upgrade_infrastructure(current_planet_type):
		var planet = MapManager.get_current_planet()
		UIManager.show_notification("Upgraded infrastructure on " + planet.name, Color.BLUE)
	else:
		UIManager.show_notification("Cannot upgrade infrastructure (insufficient resources)", Color.RED)

func _on_deploy_mining_button_pressed():
	# Deploy mining robots on current planet
	if ResourceManager.get_resource("materials") >= 100 and GameStateManager.spend_money(1000):
		ResourceManager.modify_resource("materials", -100)
		var planet = MapManager.get_current_planet()
		# Create mining operation that generates resources over time
		planet.facilities["mining_operation"] = planet.facilities.get("mining_operation", 0) + 1
		UIManager.show_notification("Mining operation deployed on " + planet.name, Color.ORANGE)
	else:
		UIManager.show_notification("Cannot deploy mining operation (insufficient resources)", Color.RED)

func _on_colonize_planet(planet_type):
	if MapManager.establish_colony(planet_type):
		var planet = MapManager.get_planet(planet_type)
		UIManager.show_notification("Established colony on " + planet.name, Color.GREEN)
	else:
		UIManager.show_notification("Cannot establish colony (insufficient resources)", Color.RED)

func _on_upgrade_planet(planet_type):
	if MapManager.upgrade_infrastructure(planet_type):
		var planet = MapManager.get_planet(planet_type)
		UIManager.show_notification("Upgraded infrastructure on " + planet.name, Color.BLUE)
	else:
		UIManager.show_notification("Cannot upgrade infrastructure (insufficient resources)", Color.RED)
