package Particles
import glsl "core:math/linalg/glsl"
Particle :: struct {
	Position, Velocity: glsl.vec2,
	Color:              glsl.vec4,
	Life:               f32,
}
particleInit :: proc(
	particle: ^Particle,
	position: glsl.vec2 = {0, 0},
	velocity: glsl.vec2 = {0, 0},
	color: glsl.vec4 = {1, 1, 1, 1},
	life: f32 = 0,
) {
	particle.Position = position
	particle.Velocity = velocity
	particle.Color = color
	particle.Life = life
}
NewParticle :: proc() -> ^Particle {
	particle := new(Particle)
	particleInit(particle)
	return particle
}
