extends Area2D

# Enables double jump upon contact with player
func _on_body_entered(body):
	if body.is_in_group("Player"):
		body.toggle_double_jump()
		queue_free()
