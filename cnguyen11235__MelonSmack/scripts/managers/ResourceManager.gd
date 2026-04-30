extends Node

# ResourceManager - Handles all game resources (Money, Materials, Energy, R&D Points, Influence)
# Part of the MegaTycoon modular autoload system

signal resources_changed

# Core Resources
var money: float = 1000.0  # Starting money from requirements
var materials: float = 0.0
var energy: float = 0.0
var rd_points: float = 0.0
var influence: float = 0.0

# Resource generation rates (per second)
var money_rate: float = 0.0
var materials_rate: float = 0.0
var energy_rate: float = 0.0
var rd_points_rate: float = 0.0
var influence_rate: float = 0.0

# Resource caps (for balance)
var max_money: float = 999999999.0  # ~1 billion cap
var max_materials: float = 999999.0
var max_energy: float = 999999.0
var max_rd_points: float = 999999.0
var max_influence: float = 100.0

func _ready():
	# Start passive resource generation
	set_process(true)

func _process(delta):
	# Generate passive resources
	if money_rate > 0:
		add_money(money_rate * delta)
	if materials_rate > 0:
		add_materials(materials_rate * delta)
	if energy_rate > 0:
		add_energy(energy_rate * delta)
	if rd_points_rate > 0:
		add_rd_points(rd_points_rate * delta)
	if influence_rate > 0:
		add_influence(influence_rate * delta)

# Money functions
func get_money() -> float:
	return money

func add_money(amount: float) -> bool:
	if amount <= 0:
		return false
	
	var old_money = money
	money = min(money + amount, max_money)
	
	if money != old_money:
		resources_changed.emit()
		return true
	return false

func spend_money(amount: float) -> bool:
	if amount <= 0 or money < amount:
		return false
	
	money -= amount
	resources_changed.emit()
	return true

func can_afford_money(amount: float) -> bool:
	return money >= amount

# Materials functions
func get_materials() -> float:
	return materials

func add_materials(amount: float) -> bool:
	if amount <= 0:
		return false
	
	var old_materials = materials
	materials = min(materials + amount, max_materials)
	
	if materials != old_materials:
		resources_changed.emit()
		return true
	return false

func spend_materials(amount: float) -> bool:
	if amount <= 0 or materials < amount:
		return false
	
	materials -= amount
	resources_changed.emit()
	return true

func can_afford_materials(amount: float) -> bool:
	return materials >= amount

# Energy functions
func get_energy() -> float:
	return energy

func add_energy(amount: float) -> bool:
	if amount <= 0:
		return false
	
	var old_energy = energy
	energy = min(energy + amount, max_energy)
	
	if energy != old_energy:
		resources_changed.emit()
		return true
	return false

func spend_energy(amount: float) -> bool:
	if amount <= 0 or energy < amount:
		return false
	
	energy -= amount
	resources_changed.emit()
	return true

func can_afford_energy(amount: float) -> bool:
	return energy >= amount

# R&D Points functions
func get_rd_points() -> float:
	return rd_points

func add_rd_points(amount: float) -> bool:
	if amount <= 0:
		return false
	
	var old_rd_points = rd_points
	rd_points = min(rd_points + amount, max_rd_points)
	
	if rd_points != old_rd_points:
		resources_changed.emit()
		return true
	return false

func spend_rd_points(amount: float) -> bool:
	if amount <= 0 or rd_points < amount:
		return false
	
	rd_points -= amount
	resources_changed.emit()
	return true

func can_afford_rd_points(amount: float) -> bool:
	return rd_points >= amount

# Influence functions
func get_influence() -> float:
	return influence

func add_influence(amount: float) -> bool:
	if amount <= 0:
		return false
	
	var old_influence = influence
	influence = min(influence + amount, max_influence)
	
	if influence != old_influence:
		resources_changed.emit()
		return true
	return false

func spend_influence(amount: float) -> bool:
	if amount <= 0 or influence < amount:
		return false
	
	influence -= amount
	resources_changed.emit()
	return true

func can_afford_influence(amount: float) -> bool:
	return influence >= amount

# Multi-resource functions
func can_afford_cost(cost: Dictionary) -> bool:
	if cost.get("money", 0) > 0 and not can_afford_money(cost.money):
		return false
	if cost.get("materials", 0) > 0 and not can_afford_materials(cost.materials):
		return false
	if cost.get("energy", 0) > 0 and not can_afford_energy(cost.energy):
		return false
	if cost.get("rd_points", 0) > 0 and not can_afford_rd_points(cost.rd_points):
		return false
	if cost.get("influence", 0) > 0 and not can_afford_influence(cost.influence):
		return false
	return true

func spend_cost(cost: Dictionary) -> bool:
	if not can_afford_cost(cost):
		return false
	
	if cost.get("money", 0) > 0:
		spend_money(cost.money)
	if cost.get("materials", 0) > 0:
		spend_materials(cost.materials)
	if cost.get("energy", 0) > 0:
		spend_energy(cost.energy)
	if cost.get("rd_points", 0) > 0:
		spend_rd_points(cost.rd_points)
	if cost.get("influence", 0) > 0:
		spend_influence(cost.influence)
	
	return true

# Resource generation rate management
func set_money_rate(rate: float):
	money_rate = max(0, rate)

func set_materials_rate(rate: float):
	materials_rate = max(0, rate)

func set_energy_rate(rate: float):
	energy_rate = max(0, rate)

func set_rd_points_rate(rate: float):
	rd_points_rate = max(0, rate)

func set_influence_rate(rate: float):
	influence_rate = max(0, rate)

func get_money_rate() -> float:
	return money_rate

func get_materials_rate() -> float:
	return materials_rate

func get_energy_rate() -> float:
	return energy_rate

func get_rd_points_rate() -> float:
	return rd_points_rate

func get_influence_rate() -> float:
	return influence_rate

# Utility functions
func get_resource(resource_name: String) -> float:
	match resource_name.to_lower():
		"money":
			return money
		"materials":
			return materials
		"energy":
			return energy
		"rd_points", "rd", "research":
			return rd_points
		"influence":
			return influence
		_:
			push_warning("Unknown resource type: " + resource_name)
			return 0.0

func set_resource(resource_name: String, amount: float) -> bool:
	match resource_name.to_lower():
		"money":
			money = clamp(amount, 0, max_money)
			resources_changed.emit()
			return true
		"materials":
			materials = clamp(amount, 0, max_materials)
			resources_changed.emit()
			return true
		"energy":
			energy = clamp(amount, 0, max_energy)
			resources_changed.emit()
			return true
		"rd_points", "rd", "research":
			rd_points = clamp(amount, 0, max_rd_points)
			resources_changed.emit()
			return true
		"influence":
			influence = clamp(amount, 0, max_influence)
			resources_changed.emit()
			return true
		_:
			push_warning("Unknown resource type: " + resource_name)
			return false

func add_resource(resource_name: String, amount: float) -> bool:
	match resource_name.to_lower():
		"money":
			return add_money(amount)
		"materials":
			return add_materials(amount)
		"energy":
			return add_energy(amount)
		"rd_points", "rd", "research":
			return add_rd_points(amount)
		"influence":
			return add_influence(amount)
		_:
			push_warning("Unknown resource type: " + resource_name)
			return false

func spend_resource(resource_name: String, amount: float) -> bool:
	match resource_name.to_lower():
		"money":
			return spend_money(amount)
		"materials":
			return spend_materials(amount)
		"energy":
			return spend_energy(amount)
		"rd_points", "rd", "research":
			return spend_rd_points(amount)
		"influence":
			return spend_influence(amount)
		_:
			push_warning("Unknown resource type: " + resource_name)
			return false

func can_afford_resource(resource_name: String, amount: float) -> bool:
	match resource_name.to_lower():
		"money":
			return can_afford_money(amount)
		"materials":
			return can_afford_materials(amount)
		"energy":
			return can_afford_energy(amount)
		"rd_points", "rd", "research":
			return can_afford_rd_points(amount)
		"influence":
			return can_afford_influence(amount)
		_:
			push_warning("Unknown resource type: " + resource_name)
			return false

func get_all_resources() -> Dictionary:
	return {
		"money": money,
		"materials": materials,
		"energy": energy,
		"rd_points": rd_points,
		"influence": influence
	}

func get_all_rates() -> Dictionary:
	return {
		"money": money_rate,
		"materials": materials_rate,
		"energy": energy_rate,
		"rd_points": rd_points_rate,
		"influence": influence_rate
	}

# Save/Load functions
func get_save_data() -> Dictionary:
	return {
		"money": money,
		"materials": materials,
		"energy": energy,
		"rd_points": rd_points,
		"influence": influence,
		"money_rate": money_rate,
		"materials_rate": materials_rate,
		"energy_rate": energy_rate,
		"rd_points_rate": rd_points_rate,
		"influence_rate": influence_rate
	}

func load_save_data(data: Dictionary):
	money = data.get("money", 1000.0)
	materials = data.get("materials", 0.0)
	energy = data.get("energy", 0.0)
	rd_points = data.get("rd_points", 0.0)
	influence = data.get("influence", 0.0)
	money_rate = data.get("money_rate", 0.0)
	materials_rate = data.get("materials_rate", 0.0)
	energy_rate = data.get("energy_rate", 0.0)
	rd_points_rate = data.get("rd_points_rate", 0.0)
	influence_rate = data.get("influence_rate", 0.0)
	
	resources_changed.emit()

# Phase transition rewards
func grant_phase_reward(phase: int):
	match phase:
		2:  # Stock Market unlock
			add_money(10000)  # Bonus for reaching Phase 2
		3:  # Technology unlock
			add_money(100000)  # Bonus for reaching Phase 3
			add_materials(1000)
			add_energy(500)
			add_rd_points(100)
		4:  # Space Empire unlock
			add_money(1000000)  # Bonus for reaching Phase 4
			add_materials(10000)
			add_energy(5000)
			add_rd_points(1000)
			add_influence(10)