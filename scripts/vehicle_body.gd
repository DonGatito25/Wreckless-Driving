extends Area2D
## Shared scene contract for a vehicle's Sprite2D and independent rectangular hitbox.

func body_size() -> Vector2:
	var hitbox := $CollisionShape2D.shape as RectangleShape2D
	
	return hitbox.size

func scaled_body_size() -> Vector2:
	return body_size() * scale.abs()

func resize_body(size: Vector2) -> void:
	var hitbox := $CollisionShape2D.shape as RectangleShape2D
	var sprite := $Sprite2D as Sprite2D

	hitbox.size = size
	sprite.scale = size / sprite.region_rect.size

static func fit_size(sprite_size: Vector2, max_size: Vector2) -> Vector2:
	return sprite_size * minf(max_size.x / sprite_size.x, max_size.y / sprite_size.y)
