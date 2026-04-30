extends Control

@onready var company_name = $MainContainer/LeftPanel/CompanyOverview/VBoxContainer/CompanyName
@onready var employee_count = $MainContainer/LeftPanel/CompanyOverview/VBoxContainer/EmployeeCount
@onready var company_value = $MainContainer/LeftPanel/CompanyOverview/VBoxContainer/CompanyValue
@onready var monthly_expenses = $MainContainer/LeftPanel/CompanyOverview/VBoxContainer/MonthlyExpenses
@onready var total_revenue = $MainContainer/LeftPanel/CompanyOverview/VBoxContainer/TotalRevenue

@onready var employee_container = $MainContainer/LeftPanel/EmployeeManagement/VBoxContainer/EmployeeList/EmployeeContainer
@onready var project_setup = $MainContainer/CenterPanel/ActiveProject/VBoxContainer/ProjectSetup
@onready var active_project_info = $MainContainer/CenterPanel/ActiveProject/VBoxContainer/ActiveProjectInfo
@onready var project_name_input = $MainContainer/CenterPanel/ActiveProject/VBoxContainer/ProjectSetup/ProjectNameContainer/ProjectNameInput
@onready var software_type_option = $MainContainer/CenterPanel/ActiveProject/VBoxContainer/ProjectSetup/TypeContainer/SoftwareTypeOption

@onready var current_project_label = $MainContainer/CenterPanel/ActiveProject/VBoxContainer/ActiveProjectInfo/CurrentProjectLabel
@onready var progress_bar = $MainContainer/CenterPanel/ActiveProject/VBoxContainer/ActiveProjectInfo/ProgressBar
@onready var quality_label = $MainContainer/CenterPanel/ActiveProject/VBoxContainer/ActiveProjectInfo/QualityLabel
@onready var estimated_price_label = $MainContainer/CenterPanel/ActiveProject/VBoxContainer/ActiveProjectInfo/EstimatedPriceLabel

@onready var success_rate_value = $MainContainer/CenterPanel/CompanyStats/VBoxContainer/StatsGrid/SuccessRateValue
@onready var bug_rate_value = $MainContainer/CenterPanel/CompanyStats/VBoxContainer/StatsGrid/BugRateValue
@onready var productivity_value = $MainContainer/CenterPanel/CompanyStats/VBoxContainer/StatsGrid/ProductivityValue

@onready var product_container = $MainContainer/RightPanel/ProductHistory/VBoxContainer/ProductList/ProductContainer
@onready var events_container = $MainContainer/RightPanel/MarketEvents/VBoxContainer/EventsList/EventsContainer
@onready var back_button = $MainContainer/LeftPanel/HeaderPanel/BackButton

var employee_cards: Array = []
var product_cards: Array = []

func _ready():
	back_button.pressed.connect(_on_back_button_pressed)
	_setup_software_types()
	_connect_signals()
	_update_ui()

func _on_back_button_pressed():
	UIManager.show_game_main()
	
func _setup_software_types():
	software_type_option.clear()
	var types = SoftwareCompanyManager.get_software_types()
	for type_name in types:
		var description = types[type_name]["description"]
		var multiplier = types[type_name]["multiplier"]
		software_type_option.add_item("%s (%.1fx) - %s" % [type_name, multiplier, description])

func _connect_signals():
	SoftwareCompanyManager.employee_hired.connect(_on_employee_hired)
	SoftwareCompanyManager.software_completed.connect(_on_software_completed)
	EventManager.event_triggered.connect(_on_event_triggered)

func _process(delta):
	_update_ui()

func _update_ui():
	_update_company_overview()
	_update_project_status()
	_update_company_stats()

func _update_company_overview():
	var employees = SoftwareCompanyManager.get_employee_count()
	employee_count.text = "👥 Employees: %d" % employees
	
	var total_salary = employees * 20 # Simplified monthly salary calculation
	monthly_expenses.text = "📊 Monthly Expenses: $%d" % total_salary
	
	# Calculate company value based on employees and products
	var value = (employees * 1000) + (SoftwareCompanyManager.products.size() * 500)
	company_value.text = "💰 Company Value: %s" % UIManager.format_currency(value)
	
	# Update total revenue from products
	var revenue = 0.0
	for product in SoftwareCompanyManager.products:
		revenue += product.price
	total_revenue.text = "📈 Total Revenue: %s" % UIManager.format_currency(revenue)

func _update_project_status():
	if SoftwareCompanyManager.is_currently_developing():
		project_setup.visible = false
		active_project_info.visible = true
		
		current_project_label.text = "📱 Project: %s" % SoftwareCompanyManager.get_current_project_name()
		progress_bar.value = SoftwareCompanyManager.get_development_progress() * 100.0
		
		if SoftwareCompanyManager.current_project:
			var project = SoftwareCompanyManager.current_project
			quality_label.text = "⭐ Quality: %d/10" % project.quality
			estimated_price_label.text = "💰 Estimated Price: %s" % UIManager.format_currency(project.quality * 50.0)
	else:
		project_setup.visible = true
		active_project_info.visible = false

func _update_company_stats():
	var employees = SoftwareCompanyManager.get_employee_count()
	var bug_chance = max(0.1, 0.3 - (employees * 0.05))
	
	success_rate_value.text = "%.0f%%" % ((1.0 - bug_chance) * 100)
	bug_rate_value.text = "%.0f%%" % (bug_chance * 100)
	productivity_value.text = "%.0f%%" % (100 + (employees * 20))

func _update_employee_list():
	# Clear existing employee cards
	for card in employee_cards:
		card.queue_free()
	employee_cards.clear()
	
	# Create new employee cards
	for employee in SoftwareCompanyManager.employees:
		var card = _create_employee_card(employee)
		employee_container.add_child(card)
		employee_cards.append(card)

func _create_employee_card(employee) -> Control:
	var card = Panel.new()
	card.custom_minimum_size = Vector2(0, 60)
	
	var vbox = VBoxContainer.new()
	card.add_child(vbox)
	vbox.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	vbox.offset_left = 10
	vbox.offset_top = 5
	vbox.offset_right = -10
	vbox.offset_bottom = -5
	
	var name_label = Label.new()
	name_label.text = "👤 %s" % employee.name
	name_label.add_theme_font_size_override("font_size", 14)
	vbox.add_child(name_label)
	
	var skill_label = Label.new()
	skill_label.text = "⭐ Skill Level: %d" % employee.skill_level
	skill_label.add_theme_color_override("font_color", Color(0.7, 0.9, 0.7))
	vbox.add_child(skill_label)
	
	var productivity_label = Label.new()
	productivity_label.text = "⚡ Productivity: %.1fx" % employee.productivity
	productivity_label.add_theme_color_override("font_color", Color(0.7, 0.7, 0.9))
	vbox.add_child(productivity_label)
	
	return card

func _update_product_list():
	# Clear existing product cards
	for card in product_cards:
		card.queue_free()
	product_cards.clear()
	
	# Create new product cards
	for product in SoftwareCompanyManager.products:
		var card = _create_product_card(product)
		product_container.add_child(card)
		product_cards.append(card)

func _create_product_card(product) -> Control:
	var card = Panel.new()
	card.custom_minimum_size = Vector2(0, 80)
	
	var vbox = VBoxContainer.new()
	card.add_child(vbox)
	vbox.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	vbox.offset_left = 8
	vbox.offset_top = 5
	vbox.offset_right = -8
	vbox.offset_bottom = -5
	
	var name_label = Label.new()
	var type_icon = _get_type_icon(product.type)
	name_label.text = "%s %s" % [type_icon, product.name]
	name_label.add_theme_font_size_override("font_size", 14)
	vbox.add_child(name_label)
	
	var info_container = HBoxContainer.new()
	vbox.add_child(info_container)
	
	var quality_label = Label.new()
	quality_label.text = "⭐%d" % product.quality
	quality_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	quality_label.add_theme_color_override("font_color", Color(0.9, 0.8, 0.4))
	info_container.add_child(quality_label)
	
	var price_label = Label.new()
	price_label.text = "$%.0f" % product.price
	price_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	price_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	price_label.add_theme_color_override("font_color", Color(0.5, 0.9, 0.5))
	info_container.add_child(price_label)
	
	if product.bugs > 0:
		var bug_label = Label.new()
		bug_label.text = "🐛 %d bugs" % product.bugs
		bug_label.add_theme_color_override("font_color", Color(0.9, 0.5, 0.5))
		vbox.add_child(bug_label)
	
	return card

func _get_type_icon(type: String) -> String:
	match type:
		"App":
			return "📱"
		"Game":
			return "🎮"
		"Enterprise":
			return "🏢"
		"AI/ML":
			return "🤖"
		_:
			return "📄"

func _add_market_event(event_name: String, description: String, color: Color):
	var event_card = Panel.new()
	event_card.custom_minimum_size = Vector2(0, 60)
	
	var vbox = VBoxContainer.new()
	event_card.add_child(vbox)
	vbox.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	vbox.offset_left = 8
	vbox.offset_top = 5
	vbox.offset_right = -8
	vbox.offset_bottom = -5
	
	var title_label = Label.new()
	title_label.text = "📰 %s" % event_name
	title_label.add_theme_font_size_override("font_size", 12)
	title_label.add_theme_color_override("font_color", color)
	vbox.add_child(title_label)
	
	var desc_label = Label.new()
	desc_label.text = description
	desc_label.add_theme_font_size_override("font_size", 10)
	desc_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	vbox.add_child(desc_label)
	
	events_container.add_child(event_card)
	
	# Keep only last 5 events
	if events_container.get_child_count() > 5:
		events_container.get_child(0).queue_free()

# Signal handlers
func _on_employee_hired(employee_name: String):
	_update_employee_list()

func _on_software_completed(software_name: String, quality: int, price: float):
	_update_product_list()

func _on_event_triggered(event_name: String, event_type: String):
	var color = Color.WHITE
	match event_type:
		"Software":
			color = Color.CYAN
		"Market":
			color = Color.YELLOW
		_:
			color = Color.WHITE
	
	_add_market_event(event_name, "Market event affecting software industry", color)

# Button handlers
func _on_hire_button_pressed():
	var name = "Developer %d" % (SoftwareCompanyManager.get_employee_count() + 1)
	if SoftwareCompanyManager.hire_employee(name):
		UIManager.show_notification("Hired " + name, Color.GREEN)
	else:
		UIManager.show_notification("Not enough money to hire", Color.RED)

func _on_hire_specialist_button_pressed():
	# Enhanced hire with higher cost but better stats
	if GameStateManager.spend_money(500.0):
		var employee = SoftwareCompanyManager.SoftwareEmployee.new()
		employee.name = "Specialist %d" % (SoftwareCompanyManager.get_employee_count() + 1)
		employee.skill_level = randi_range(4, 6)
		employee.salary = 50.0
		employee.productivity = 1.5 + (employee.skill_level * 0.3)
		SoftwareCompanyManager.employees.append(employee)
		UIManager.show_notification("Hired " + employee.name, Color.BLUE)
	else:
		UIManager.show_notification("Not enough money to hire specialist", Color.RED)

func _on_hire_manager_button_pressed():
	# Top-tier hire with highest cost but best stats
	if GameStateManager.spend_money(1000.0):
		var employee = SoftwareCompanyManager.SoftwareEmployee.new()
		employee.name = "Manager %d" % (SoftwareCompanyManager.get_employee_count() + 1)
		employee.skill_level = randi_range(6, 8)
		employee.salary = 100.0
		employee.productivity = 2.0 + (employee.skill_level * 0.4)
		SoftwareCompanyManager.employees.append(employee)
		UIManager.show_notification("Hired " + employee.name, Color.PURPLE)
	else:
		UIManager.show_notification("Not enough money to hire manager", Color.RED)

func _on_start_button_pressed():
	var name = project_name_input.text
	if name.is_empty():
		name = "Project %d" % (SoftwareCompanyManager.products.size() + 1)
	
	var type_index = software_type_option.selected
	var type_keys = SoftwareCompanyManager.get_software_types().keys()
	var selected_type = type_keys[type_index] if type_index < type_keys.size() else "App"
	
	if SoftwareCompanyManager.start_software_development(name, selected_type):
		UIManager.show_notification("Started developing " + name, Color.CYAN)
		project_name_input.text = ""
	else:
		UIManager.show_notification("Cannot start development", Color.RED)

func _on_basic_marketing_button_pressed():
	if SoftwareCompanyManager.invest_in_marketing(50.0):
		UIManager.show_notification("Basic marketing campaign launched", Color.YELLOW)
	else:
		UIManager.show_notification("Cannot invest in marketing", Color.RED)

func _on_premium_marketing_button_pressed():
	if GameStateManager.spend_money(150.0) and SoftwareCompanyManager.current_project:
		SoftwareCompanyManager.current_project.marketing_investment += 150.0
		var quality_boost = randi_range(2, 5)
		SoftwareCompanyManager.current_project.quality += quality_boost
		SoftwareCompanyManager.current_project.quality = min(SoftwareCompanyManager.current_project.quality, 10)
		UIManager.show_notification("Premium marketing campaign launched (+%d quality)" % quality_boost, Color.GOLD)
	else:
		UIManager.show_notification("Cannot invest in premium marketing", Color.RED)

# UI Management functions for GameMain integration
func show_ui():
	visible = true
	_update_ui()
	_update_employee_list()
	_update_product_list()

func hide_ui():
	visible = false
