extends Node

signal location_unlocked(location_name: String)
signal colony_established(planet: String)

enum PlanetType {
	EARTH,
	MOON,
	MARS,
	ASTEROID_BELT,
	EUROPA
}

var planets: Dictionary = {}
var current_planet: PlanetType = PlanetType.EARTH
var space_unlocked: bool = false

class Planet:
	var name: String
	var type: PlanetType
	var unlocked: bool = false
	var colonized: bool = false
	var population: int = 0
	var infrastructure_level: int = 0
	var resource_nodes: Array = []
	var facilities: Dictionary = {}

func _ready():
	_initialize_planets()
	print("MapManager initialized")

func _initialize_planets():
	# Earth - Starting planet
	var earth = Planet.new()
	earth.name = "Earth"
	earth.type = PlanetType.EARTH
	earth.unlocked = true
	earth.colonized = true
	earth.population = 1000
	earth.infrastructure_level = 3
	earth.resource_nodes = [Vector2(100, 200), Vector2(300, 150), Vector2(500, 400)]
	planets[PlanetType.EARTH] = earth
	
	# Moon
	var moon = Planet.new()
	moon.name = "Moon"
	moon.type = PlanetType.MOON
	moon.unlocked = false
	moon.resource_nodes = [Vector2(150, 100), Vector2(400, 300), Vector2(600, 200)]
	planets[PlanetType.MOON] = moon
	
	# Mars
	var mars = Planet.new()
	mars.name = "Mars"
	mars.type = PlanetType.MARS
	mars.unlocked = false
	mars.resource_nodes = [Vector2(200, 250), Vector2(450, 180), Vector2(350, 400), Vector2(550, 320)]
	planets[PlanetType.MARS] = mars
	
	# Asteroid Belt
	var asteroid = Planet.new()
	asteroid.name = "Asteroid Belt"
	asteroid.type = PlanetType.ASTEROID_BELT
	asteroid.unlocked = false
	asteroid.resource_nodes = [Vector2(80, 120), Vector2(200, 180), Vector2(350, 220), Vector2(480, 160), Vector2(600, 280)]
	planets[PlanetType.ASTEROID_BELT] = asteroid
	
	# Europa
	var europa = Planet.new()
	europa.name = "Europa"
	europa.type = PlanetType.EUROPA
	europa.unlocked = false
	europa.resource_nodes = [Vector2(250, 300), Vector2(400, 150)]
	planets[PlanetType.EUROPA] = europa

func unlock_space_exploration():
	space_unlocked = true
	planets[PlanetType.MOON].unlocked = true
	location_unlocked.emit("Moon")
	UIManager.show_notification("Space Exploration Unlocked! Moon is now accessible.", Color.CYAN)

func unlock_galactic_expansion():
	planets[PlanetType.ASTEROID_BELT].unlocked = true
	planets[PlanetType.EUROPA].unlocked = true
	location_unlocked.emit("Galactic Expansion")
	UIManager.show_notification("Galactic Expansion Unlocked! Asteroid Belt and Europa accessible.", Color.PURPLE)

func travel_to_planet(planet_type: PlanetType) -> bool:
	if not planets[planet_type].unlocked:
		return false
	
	var travel_cost = _calculate_travel_cost(current_planet, planet_type)
	if ResourceManager.can_afford_cost(travel_cost):
		ResourceManager.spend_cost(travel_cost)
		current_planet = planet_type
		return true
	
	return false

func _calculate_travel_cost(from: PlanetType, to: PlanetType) -> Dictionary:
	var base_cost = {"energy": 50.0, "money": 1000.0}
	
	# Different costs based on distance
	match [from, to]:
		[PlanetType.EARTH, PlanetType.MOON], [PlanetType.MOON, PlanetType.EARTH]:
			return {"energy": 30.0, "money": 500.0}
		[PlanetType.EARTH, PlanetType.MARS], [PlanetType.MARS, PlanetType.EARTH]:
			return {"energy": 100.0, "money": 2000.0}
		[PlanetType.MOON, PlanetType.MARS], [PlanetType.MARS, PlanetType.MOON]:
			return {"energy": 80.0, "money": 1500.0}
		_:
			return base_cost

func establish_colony(planet_type: PlanetType) -> bool:
	var planet = planets[planet_type]
	if not planet.unlocked or planet.colonized:
		return false
	
	var colony_cost = _get_colony_cost(planet_type)
	if ResourceManager.can_afford_cost(colony_cost):
		ResourceManager.spend_cost(colony_cost)
		planet.colonized = true
		planet.population = 10
		planet.infrastructure_level = 1
		colony_established.emit(planet.name)
		return true
	
	return false

func _get_colony_cost(planet_type: PlanetType) -> Dictionary:
	match planet_type:
		PlanetType.MOON:
			return {"money": 50000.0, "materials": 500.0, "energy": 200.0}
		PlanetType.MARS:
			return {"money": 200000.0, "materials": 2000.0, "energy": 1000.0}
		PlanetType.ASTEROID_BELT:
			return {"money": 100000.0, "materials": 1000.0, "energy": 500.0}
		PlanetType.EUROPA:
			return {"money": 300000.0, "materials": 3000.0, "energy": 1500.0}
		_:
			return {}

func upgrade_infrastructure(planet_type: PlanetType) -> bool:
	var planet = planets[planet_type]
	if not planet.colonized:
		return false
	
	var upgrade_cost = _get_infrastructure_cost(planet.infrastructure_level + 1)
	if ResourceManager.can_afford_cost(upgrade_cost):
		ResourceManager.spend_cost(upgrade_cost)
		planet.infrastructure_level += 1
		_apply_infrastructure_bonuses(planet)
		return true
	
	return false

func _get_infrastructure_cost(level: int) -> Dictionary:
	var base_cost = level * level * 10000.0
	return {
		"money": base_cost,
		"materials": base_cost * 0.1,
		"energy": base_cost * 0.05
	}

func _apply_infrastructure_bonuses(planet: Planet):
	# Higher infrastructure increases resource generation
	var bonus_multiplier = 1.0 + (planet.infrastructure_level * 0.2)
	
	# Apply planet-specific bonuses
	match planet.type:
		PlanetType.MOON:
			ResourceManager.set_generation_rate("energy", ResourceManager.get_generation_rate("energy") * bonus_multiplier)
		PlanetType.MARS:
			ResourceManager.set_generation_rate("materials", ResourceManager.get_generation_rate("materials") * bonus_multiplier)

func deploy_mining_operation(planet_type: PlanetType, position: Vector2) -> bool:
	var planet = planets[planet_type]
	if not planet.colonized:
		return false
	
	var mining_cost = {"money": 10000.0, "materials": 100.0, "energy": 50.0}
	if ResourceManager.can_afford_cost(mining_cost):
		ResourceManager.spend_cost(mining_cost)
		
		# Add mining facility
		var facility_id = "mining_" + str(planet.facilities.size())
		planet.facilities[facility_id] = {
			"type": "mining",
			"position": position,
			"output": _get_planet_mining_output(planet_type)
		}
		
		return true
	
	return false

func _get_planet_mining_output(planet_type: PlanetType) -> Dictionary:
	match planet_type:
		PlanetType.EARTH:
			return {"materials": 5.0, "energy": 2.0}
		PlanetType.MOON:
			return {"materials": 3.0, "energy": 8.0} # Helium-3
		PlanetType.MARS:
			return {"materials": 8.0, "energy": 1.0}
		PlanetType.ASTEROID_BELT:
			return {"materials": 15.0, "influence": 1.0} # Rare minerals
		PlanetType.EUROPA:
			return {"materials": 2.0, "energy": 5.0, "research": 3.0}
		_:
			return {}

func get_current_planet() -> Planet:
	return planets[current_planet]

func get_planet(planet_type: PlanetType) -> Planet:
	return planets[planet_type]

func is_planet_unlocked(planet_type: PlanetType) -> bool:
	return planets[planet_type].unlocked

func is_mars_colonized() -> bool:
	return planets[PlanetType.MARS].colonized

func get_unlocked_planets() -> Array:
	var unlocked: Array = []
	for planet_type in planets:
		var planet = planets[planet_type]
		if planet.unlocked:
			unlocked.append(planet)
	return unlocked

func get_total_population() -> int:
	var total = 0
	for planet_type in planets:
		var planet = planets[planet_type]
		if planet.colonized:
			total += planet.population
	return total

func get_terraforming_progress(planet_type: PlanetType) -> float:
	var planet = planets[planet_type]
	if not planet.colonized:
		return 0.0
	
	# Terraforming progress based on infrastructure and technology
	var progress = planet.infrastructure_level * 0.2
	
	if TechTreeManager and TechTreeManager.is_technology_unlocked("Terraforming"):
		progress *= 1.5
	
	return min(progress, 1.0)
