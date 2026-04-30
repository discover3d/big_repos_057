extends Node

# Achievement system for tracking player progress and milestones
signal achievement_unlocked(achievement_id: String, title: String)

var achievements: Dictionary = {}
var unlocked_achievements: Array = []

class Achievement:
	var id: String
	var title: String
	var description: String
	var icon: String
	var reward_money: float
	var reward_research: float
	var hidden: bool
	var unlocked: bool = false
	var progress: float = 0.0
	var max_progress: float = 1.0

func _ready():
	_initialize_achievements()
	print("AchievementManager initialized")

func _initialize_achievements():
	# Software Development Achievements
	_add_achievement("first_employee", "Team Builder", "Hire your first employee", 
		"", 100.0, 0.0, false, 1.0)
	_add_achievement("ten_employees", "Company Growth", "Hire 10 employees", 
		"", 500.0, 50.0, false, 10.0)
	_add_achievement("first_software", "Developer", "Complete your first software project", 
		"", 200.0, 0.0, false, 1.0)
	_add_achievement("quality_master", "Quality Assurance", "Create software with 10 quality", 
		"", 300.0, 25.0, false, 1.0)
	
	# Financial Achievements
	_add_achievement("first_stock", "Investor", "Buy your first stock", 
		"", 0.0, 0.0, false, 1.0)
	_add_achievement("portfolio_10k", "Portfolio Manager", "Reach $10,000 portfolio value", 
		"", 1000.0, 100.0, false, 1.0)
	_add_achievement("day_trader", "Day Trader", "Make 100 stock transactions", 
		"", 2000.0, 200.0, false, 100.0)
	
	# Technology Achievements
	_add_achievement("first_tech", "Researcher", "Unlock your first technology", 
		"", 0.0, 50.0, false, 1.0)
	_add_achievement("tier_5_tech", "Tech Pioneer", "Unlock a Tier 5 technology", 
		"", 10000.0, 1000.0, false, 1.0)
	_add_achievement("all_tier_5", "Singularity", "Unlock all Tier 5 technologies", 
		"", 50000.0, 5000.0, false, 1.0)
	
	# Robot Achievements
	_add_achievement("first_robot", "Automation Begins", "Deploy your first robot", 
		"", 500.0, 100.0, false, 1.0)
	_add_achievement("robot_army", "Robot Army", "Deploy 20 robots", 
		"", 5000.0, 500.0, false, 20.0)
	
	# Space Achievements
	_add_achievement("space_traveler", "Space Traveler", "Travel to the Moon", 
		"", 2000.0, 200.0, false, 1.0)
	_add_achievement("mars_colonist", "Mars Colonist", "Establish a colony on Mars", 
		"", 20000.0, 2000.0, false, 1.0)
	_add_achievement("empire_builder", "Empire Builder", "Colonize 3 different planets", 
		"", 50000.0, 5000.0, false, 3.0)
	
	# Financial Milestones
	_add_achievement("millionaire", "Millionaire", "Reach $1,000,000 net worth", 
		"", 10000.0, 1000.0, false, 1.0)
	_add_achievement("multi_millionaire", "Multi-Millionaire", "Reach $10,000,000 net worth", 
		"", 100000.0, 10000.0, false, 1.0)
	
	# Hidden Achievements
	_add_achievement("lucky_streak", "Lucky Streak", "Experience 5 positive events in a row", 
		"", 1000.0, 100.0, true, 5.0)
	_add_achievement("crash_survivor", "Crash Survivor", "Survive a market crash without losing money", 
		"", 2000.0, 200.0, true, 1.0)

func _add_achievement(id: String, title: String, description: String, icon: String, 
					reward_money: float, reward_research: float, hidden: bool, max_progress: float):
	var achievement = Achievement.new()
	achievement.id = id
	achievement.title = title
	achievement.description = description
	achievement.icon = icon
	achievement.reward_money = reward_money
	achievement.reward_research = reward_research
	achievement.hidden = hidden
	achievement.max_progress = max_progress
	achievements[id] = achievement

func check_achievement(achievement_id: String, progress_increment: float = 1.0):
	if not achievements.has(achievement_id):
		return
	
	var achievement = achievements[achievement_id]
	if achievement.unlocked:
		return
	
	achievement.progress += progress_increment
	
	if achievement.progress >= achievement.max_progress:
		_unlock_achievement(achievement)

func _unlock_achievement(achievement: Achievement):
	achievement.unlocked = true
	unlocked_achievements.append(achievement.id)
	
	# Give rewards
	if achievement.reward_money > 0:
		GameStateManager.add_money(achievement.reward_money)
	if achievement.reward_research > 0:
		TechTreeManager.research_points += achievement.reward_research
	
	# Notify UI
	achievement_unlocked.emit(achievement.id, achievement.title)
	UIManager.show_notification("Achievement Unlocked: " + achievement.title, Color.GOLD)
	
	print("Achievement unlocked: ", achievement.title)

func get_achievement_progress(achievement_id: String) -> float:
	if achievements.has(achievement_id):
		var achievement = achievements[achievement_id]
		return achievement.progress / achievement.max_progress
	return 0.0

func is_achievement_unlocked(achievement_id: String) -> bool:
	if achievements.has(achievement_id):
		return achievements[achievement_id].unlocked
	return false

func get_unlocked_count() -> int:
	return unlocked_achievements.size()

func get_total_count() -> int:
	return achievements.size()

func get_visible_achievements() -> Array:
	var visible = []
	for achievement_id in achievements:
		var achievement = achievements[achievement_id]
		if not achievement.hidden or achievement.unlocked:
			visible.append(achievement)
	return visible

# Automatic achievement checking based on game events
func _on_employee_hired():
	check_achievement("first_employee")
	check_achievement("ten_employees")

func _on_software_completed():
	check_achievement("first_software")

func _on_stock_purchased():
	check_achievement("first_stock")
	check_achievement("day_trader")

func _on_stock_sold():
	check_achievement("day_trader")

func _on_technology_unlocked(tech_name: String, tier: int):
	check_achievement("first_tech")
	if tier == 5:
		check_achievement("tier_5_tech")

func _on_robot_deployed():
	check_achievement("first_robot")
	check_achievement("robot_army")

func _on_planet_traveled():
	check_achievement("space_traveler")

func _on_colony_established(planet_name: String):
	if planet_name == "Mars":
		check_achievement("mars_colonist")
	check_achievement("empire_builder")

func _on_money_changed(amount: float):
	if amount >= 1000000:
		check_achievement("millionaire")
	if amount >= 10000000:
		check_achievement("multi_millionaire")

func _on_portfolio_value_changed(value: float):
	if value >= 10000:
		check_achievement("portfolio_10k")