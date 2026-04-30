extends Area2D

# Enables double jump upon contact with player
func _on_body_entered(body):
	if body.is_in_group("Player"):
		body.change_speed()
		queue_free()
