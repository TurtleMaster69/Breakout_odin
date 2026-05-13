package test
import glsl "core:math/linalg/glsl"
import "core:testing"
physicsEngine: PhysicsEngine


PhysicsEngine :: struct {
	objects: [dynamic]^GameObject,
}

check_collision :: proc(engine: ^PhysicsEngine, obj1: ^GameObject) -> [dynamic]^GameObject {
	coliding: [dynamic]^GameObject
	for obj in engine.objects {
		if obj == obj1 do continue
		collisionX :=
			obj.Position.x + obj.Size.x >= obj1.Position.x &&
			obj1.Position.x + obj1.Size.x >= obj.Position.x
		// collision y-axis?
		collisionY :=
			obj.Position.y + obj.Size.y >= obj1.Position.y &&
			obj1.Position.y + obj1.Size.y >= obj.Position.y
		// collision only if on both axes
		if collisionX && collisionY do append(&coliding, obj)
	}
	return coliding
}

Collision :: struct {
	object:       ^GameObject,
	dirrection:   Direction,
	resolution_v: glsl.vec2,
}
check_collision_ball :: proc(engine: ^PhysicsEngine, obj1: ^BallObject) -> [dynamic]Collision {
	coliding: [dynamic]Collision
	ball_center := obj1.Position + obj1.Radius
	for obj in engine.objects {
		obj_half := glsl.vec2{obj.Size.x / 2, obj.Size.y / 2}
		obj_center := obj.Position + obj_half
		difference := ball_center - obj_center
		clamped := clamp_vector(difference, -obj_half, obj_half)
		closest := obj_center + clamped
		difference = closest - ball_center
		if glsl.length_vec2(difference) < obj1.Radius {
			append(&coliding, Collision{obj, vector_direction(difference), difference})
		}
	}
	return coliding
}
clamp :: proc(value: f32, mini: f32, maxi: f32) -> f32 {
	result := max(mini, min(maxi, value))
	return result
}
clamp_vector :: proc(vec: glsl.vec2, min: glsl.vec2, max: glsl.vec2) -> glsl.vec2 {
	return glsl.vec2{clamp(vec.x, min.x, max.x), clamp(vec.y, min.y, max.y)}
}
Direction :: enum {
	UP,
	RIGHT,
	DOWN,
	LEFT,
}
vector_direction :: proc(vec: glsl.vec2) -> Direction {
	directions: []glsl.vec2 = {{0, 1}, {1, 0}, {0, -1}, {-1, 0}}
	best_match: Direction = nil
	max: f32 = 0
	for i in 0 ..< 4 {
		dot_product := glsl.dot_vec2(vec, directions[i])
		if (dot_product > max) {
			max = dot_product
			best_match = Direction(i)
		}
	}
	return best_match
}

@(test)
test_clamp_bigger :: proc(t: ^testing.T) {
	result := clamp(6, 3, 4)
	testing.expect_value(t, result, 4)
	result = clamp(-6, -4, -3)
	testing.expect_value(t, result, -4)
}
@(test)
test_clamp_smaller :: proc(t: ^testing.T) {
	result := clamp(2, 3, 4)
	testing.expect_value(t, result, 3)
	result = clamp(-1, -3, -4)
	testing.expect_value(t, result, -3)
}
@(test)
test_clamp_inbetween :: proc(t: ^testing.T) {
	result := clamp(4, 3, 6)
	testing.expect_value(t, result, 4)
	result = clamp(-3, -4, -6)
	testing.expect_value(t, result, -4)
}
