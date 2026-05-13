package test
import glh "GlHelper"
import glsl "core:math/linalg/glsl"
GameObject :: struct {
	Position, Size, Velocity: glsl.vec2,
	Color:                    glsl.vec3,
	Rotation:                 f32,
	IsSolid:                  bool,
	Destroyed:                bool,
	Sprite:                   ^glh.Texture2D,
	draw:                     proc(renderer: ^SpriteRenderer, object: GameObject),
}

game_object_init :: proc(
	pos: glsl.vec2,
	size: glsl.vec2,
	sprite: glh.Texture2D,
	color: glsl.vec3 = glsl.vec3(1.0),
	velocity: glsl.vec2 = glsl.vec2{f32(0.0), f32(0.0)},
) {

}


game_object_draw :: proc(renderer: ^SpriteRenderer, object: GameObject) {
	sprite_renderer_draw(
		renderer,
		object.Sprite,
		object.Position,
		object.Size,
		object.Rotation,
		object.Color,
	)
}
