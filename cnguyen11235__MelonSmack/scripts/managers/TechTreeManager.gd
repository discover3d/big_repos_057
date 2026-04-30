extends Node

signal technology_unlocked(tech_name: String, tier: int)
signal research_completed(tech_name: String)

var technologies: Dictionary = {}
var research_points: float = 0.0
var research_generation_rate: float = 1.0

class Technology:
	var name: String
	var tier: int
	var cost_money: float
	var cost_research: float
	var prerequisites: Array
	var unlocked: bool = false
	var description: String
	var effect: Dictionary

func _ready():
	_initialize_tech_tree()
	print("TechTreeManager initialized")

func _process(delta):
	_generate_research_points(delta)

func _initialize_tech_tree():
	# Tier 1 Technologies
	_add_technology("Basic Automation", 1, 5000.0, 100.0, [], 
		"Automate basic tasks", {"software_quality": 0.1, "development_speed": 0.2})
	_add_technology("Improved Tools", 1, 3000.0, 50.0, [], 
		"Better development tools", {"bug_reduction": 0.1, "employee_efficiency": 0.15})
	_add_technology("Marketing AI", 1, 4000.0, 75.0, [], 
		"AI-powered marketing", {"marketing_effectiveness": 0.3})
	
	# Tier 2 Technologies
	_add_technology("AI Assistant", 2, 15000.0, 300.0, ["Basic Automation"], 
		"Personal AI assistant", {"research_generation": 0.5, "decision_quality": 0.2})
	_add_technology("Robotics", 2, 20000.0, 400.0, ["Improved Tools"], 
		"Basic robotics technology", {"unlock_robots": true})
	_add_technology("Renewable Energy", 2, 12000.0, 250.0, ["Marketing AI"], 
		"Sustainable energy systems", {"energy_generation": 1.0, "cost_reduction": 0.1})
	
	# Tier 3 Technologies
	_add_technology("Advanced Manufacturing", 3, 50000.0, 800.0, ["AI Assistant", "Robotics"], 
		"Automated manufacturing", {"production_efficiency": 0.4, "quality_boost": 0.3})
	_add_technology("Space Technology", 3, 75000.0, 1000.0, ["Robotics", "Renewable Energy"], 
		"Basic space exploration tech", {"unlock_space": true})
	_add_technology("Quantum Computing", 3, 60000.0, 900.0, ["AI Assistant"], 
		"Quantum processing power", {"research_speed": 0.5, "ai_effectiveness": 0.4})
	
	# Tier 4 Technologies
	_add_technology("Terraforming", 4, 200000.0, 2000.0, ["Advanced Manufacturing", "Space Technology"], 
		"Planetary terraforming", {"mars_habitability": 0.8, "colonization_speed": 0.5})
	_add_technology("Neural Interface", 4, 150000.0, 1500.0, ["Quantum Computing", "Advanced Manufacturing"], 
		"Direct brain-computer interface", {"human_efficiency": 0.6, "learning_speed": 0.8})
	_add_technology("Fusion Power", 4, 180000.0, 1800.0, ["Space Technology", "Quantum Computing"], 
		"Clean fusion energy", {"energy_output": 2.0, "space_travel_speed": 0.4})
	
	# Tier 5 Technologies
	_add_technology("Singularity AI", 5, 500000.0, 5000.0, ["Neural Interface", "Quantum Computing"], 
		"Artificial general intelligence", {"full_automation": true, "research_multiplier": 3.0})
	_add_technology("Interstellar Travel", 5, 800000.0, 8000.0, ["Terraforming", "Fusion Power"], 
		"Travel between star systems", {"unlock_galaxies": true})
	_add_technology("Consciousness Upload", 5, 1000000.0, 10000.0, ["Singularity AI", "Neural Interface"], 
		"Digital consciousness transfer", {"immortality": true, "perfect_efficiency": true})

func _add_technology(name: String, tier: int, cost_money: float, cost_research: float, 
					prerequisites: Array, description: String, effect: Dictionary):
	var tech = Technology.new()
	tech.name = name
	tech.tier = tier
	tech.cost_money = cost_money
	tech.cost_research = cost_research
	tech.prerequisites = prerequisites
	tech.description = description
	tech.effect = effect
	technologies[name] = tech

func _generate_research_points(delta: float):
	var base_generation = research_generation_rate * delta
	
	# Boost from employees
	if SoftwareCompanyManager:
		base_generation += SoftwareCompanyManager.get_employee_count() * 0.5 * delta
	
	# Boost from technologies
	for tech_name in technologies:
		var tech = technologies[tech_name]
		if tech.unlocked and tech.effect.has("research_generation"):
			base_generation *= (1.0 + tech.effect["research_generation"])
	
	research_points += base_generation

func research_technology(tech_name: String) -> bool:
	if not technologies.has(tech_name):
		return false
		
	var tech = technologies[tech_name]
	
	if tech.unlocked:
		return false
		
	# Check prerequisites
	for prereq in tech.prerequisites:
		if not technologies.has(prereq) or not technologies[prereq].unlocked:
			return false
	
	# Check costs
	if research_points < tech.cost_research or not GameStateManager.spend_money(tech.cost_money):
		return false
	
	# Unlock technology
	research_points -= tech.cost_research
	tech.unlocked = true
	technology_unlocked.emit(tech_name, tech.tier)
	_apply_technology_effects(tech)
	
	return true

func _apply_technology_effects(tech: Technology):
	# Apply effects to various systems
	for effect_name in tech.effect:
		var effect_value = tech.effect[effect_name]
		
		match effect_name:
			"unlock_robots":
				if RobotManager:
					RobotManager.unlock_robots()
			"unlock_space":
				if MapManager:
					MapManager.unlock_space_exploration()
			"unlock_galaxies":
				if MapManager:
					MapManager.unlock_galactic_expansion()
			"research_generation":
				research_generation_rate *= (1.0 + effect_value)

func can_research(tech_name: String) -> bool:
	if not technologies.has(tech_name):
		return false
		
	var tech = technologies[tech_name]
	
	if tech.unlocked:
		return false
		
	# Check prerequisites
	for prereq in tech.prerequisites:
		if not technologies.has(prereq) or not technologies[prereq].unlocked:
			return false
	
	# Check costs
	return research_points >= tech.cost_research and GameStateManager.get_money() >= tech.cost_money

func get_research_points() -> float:
	return research_points

func get_technology(tech_name: String) -> Technology:
	return technologies.get(tech_name, null)

func get_technologies_by_tier(tier: int) -> Array:
	var tier_techs: Array = []
	for tech_name in technologies:
		var tech = technologies[tech_name]
		if tech.tier == tier:
			tier_techs.append(tech)
	return tier_techs

func is_technology_unlocked(tech_name: String) -> bool:
	if technologies.has(tech_name):
		return technologies[tech_name].unlocked
	return false

func all_tier5_unlocked() -> bool:
	var tier5_techs = get_technologies_by_tier(5)
	for tech in tier5_techs:
		if not tech.unlocked:
			return false
	return tier5_techs.size() > 0

func get_unlocked_technologies() -> Array:
	var unlocked: Array = []
	for tech_name in technologies:
		var tech = technologies[tech_name]
		if tech.unlocked:
			unlocked.append(tech)
	return unlocked
