#extends GutTest
#
## Initialize necessary nodes for testing
#var player : CharacterBody2D
#var wall : Area2D
#
#func setUp() -> void:
	## Create player and wall nodes
	#player = CharacterBody2D.new()
	#wall = Area2D.new()
#
	## Add wall to scene with collision shape
	#var wall_shape = CollisionShape2D.new()
	#wall_shape.shape = RectangleShape2D.new()
	#wall_shape.shape.extents = Vector2(50, 50)  # Set the size of the wall
	#wall.add_child(wall_shape)
	#get_tree().current_scene.add_child(wall)
#
	## Position wall
	#wall.global_position = Vector2(500, 200)  # Position the wall where the player will collide
#
	## Add your player node (make sure to instantiate the player and set initial conditions)
	#player.global_position = Vector2(100, 200)
	#get_tree().current_scene.add_child(player)
#
	## Set the player's move speed to something noticeable
#
#func test_wall_collision() -> void:
	#var inputAxis = 1
	#velocity = Vector2(inputAxis * move_speed, velocity.y)
#
#
	## Now check if the player stopped after hitting the wall (velocity should be 0)
	#assert_eq(player.abs(velocity.x), 0, "Player should stop when hitting the wall")
#
#func tearDown() -> void:
	## Clean up after each test (remove player and wall from scene)
	#player.queue_free()
	#wall.queue_free()
