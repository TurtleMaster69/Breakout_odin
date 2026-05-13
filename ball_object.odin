package test
import "core:fmt"
import "core:math/linalg/glsl"

BallObject :: struct {
	Radius:       f32,
	Stuck:        b32,
	using Object: GameObject,
}

ball_object_reset :: proc(ball: ^BallObject, position: glsl.vec2, velocity: glsl.vec2) {
	ball.Position = position
	ball.Velocity = velocity
	ball.Stuck = true
}
ball_object_move :: proc(ball: ^BallObject, dt: f32, window_width: u32) -> glsl.vec2 {
	if (!ball.Stuck) {
		ball.Position += ball.Velocity * dt / 1000
		if (ball.Position.x <= 0) {
			ball.Velocity.x = -ball.Velocity.x
			ball.Position.x = 0
		} else if (ball.Position.x >= f32(window_width) - ball.Size.x) {
			ball.Velocity.x = -ball.Velocity.x
			ball.Position.x = f32(window_width) - ball.Size.x
		} else if (ball.Position.y <= 0) {
			ball.Velocity.y = -ball.Velocity.y
			ball.Position.y = 0
		} else if (ball.Position.y >= f32(game.height)) {

			ball_poss :=
				glsl.vec2{PLAYER_SIZE.x / 2 - BALL_RADIUS, -BALL_RADIUS * 2 - 1} + player.Position
			ball_object_reset(ball, ball_poss, INITIAL_BALL_VELOCITY)
		}
	} else {
		ball_poss :=
			glsl.vec2{PLAYER_SIZE.x / 2 - BALL_RADIUS, -BALL_RADIUS * 2 - 1} + player.Position
		ball.Position = ball_poss
	}
	return glsl.vec2{}
}
