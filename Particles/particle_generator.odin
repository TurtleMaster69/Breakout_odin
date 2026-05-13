package Particles
import glh "../GlHelper"
import "core:fmt"
import glsl "core:math/linalg/glsl"
import rand "core:math/rand"
import gl "vendor:OpenGL"

ParticleGenerator :: struct {
	particles:          [dynamic]^Particle,
	shader:             ^glh.Shader,
	texture:            ^glh.Texture2D,
	VAO:                u32,
	amount:             u32,
	lastUnusedParticle: u32,
	update:             proc(
		pg: ^ParticleGenerator,
		dt: f32,
		position: glsl.vec2,
		velocity: glsl.vec2,
		newParticles: u32,
		offset: glsl.vec2,
	),
	draw:               proc(_: ^ParticleGenerator),
	init:               proc(_: ^ParticleGenerator),
}

NewParticleGenerator :: proc(
	shader: ^glh.Shader,
	texture: ^glh.Texture2D,
	amount: u32,
) -> ^ParticleGenerator {
	particleGenerator := new(ParticleGenerator)
	particleGenerator.shader = shader
	particleGenerator.texture = texture
	particleGenerator.amount = amount
	particleGenerator.draw = particle_generator_draw
	particleGenerator.update = particle_generator_update
	particleGenerator.init = particle_generator_init
	return particleGenerator
}


particle_generator_draw :: proc(pg: ^ParticleGenerator) {
	version := gl.GetString(gl.VERSION)
	if (version == nil) {
		fmt.println("particle generator called draw, but openGL was not loaded")
		return
	}
	//we save old blend values
	src_rgb, dst_rgb: i32
	src_alpha, dst_alpha: i32
	gl.GetIntegerv(gl.BLEND_SRC_RGB, &src_rgb)
	gl.GetIntegerv(gl.BLEND_DST_RGB, &dst_rgb)
	gl.GetIntegerv(gl.BLEND_SRC_ALPHA, &src_alpha)
	gl.GetIntegerv(gl.BLEND_DST_ALPHA, &dst_alpha)

	gl.BlendFunc(gl.SRC_ALPHA, gl.ONE)
	pg.shader.use(pg.shader)
	for particle in pg.particles {
		if (particle.Life > 0) {
			pg.shader.setVec2(pg.shader, "offset", particle.Position)
			pg.shader.setVec4(pg.shader, "particleColor", particle.Color)
			gl.ActiveTexture(gl.TEXTURE0)
			pg.texture.bind(pg.texture)
			gl.BindVertexArray(pg.VAO)
			gl.DrawArrays(gl.TRIANGLES, 0, 6)
			gl.BindVertexArray(0)
		}
	}
	//restore old blend values
	gl.BlendFuncSeparate(u32(src_rgb), u32(dst_rgb), u32(src_alpha), u32(dst_alpha))
}
particle_generator_update :: proc(
	pg: ^ParticleGenerator,
	dt: f32,
	position: glsl.vec2,
	velocity: glsl.vec2,
	newParticles: u32,
	offset: glsl.vec2,
) {
	for i in 0 ..< newParticles {
		unusedParticle := first_unused_particle(pg)
		respawn_particles(
			pg.particles[unusedParticle],
			position = position,
			velocity = velocity,
			offset = offset,
		)
	}
	for particle in pg.particles {
		particle.Life -= dt
		if (particle.Life > 0) {
			particle.Position -= particle.Velocity * dt
			particle.Color.a -= dt * 2.5
		} else {
		}
	}
}
first_unused_particle :: proc(pg: ^ParticleGenerator) -> int {
	for i in pg.lastUnusedParticle ..< pg.amount {
		if (pg.particles[i].Life <= 0) {
			pg.lastUnusedParticle = i
			return int(i)
		}
	}
	//all particles are taken, override the first one(if this is hit often more particles should be reserved)
	fmt.println("ran out of particles")
	pg.lastUnusedParticle = 0
	return 0
}
respawn_particles :: proc(
	particle: ^Particle,
	position: glsl.vec2,
	velocity: glsl.vec2,
	offset: glsl.vec2,
) {
	random := f32(rand.uint32() % 100 - 50) / 10.0
	rColor := 0.5 + (f32(rand.uint32() % 100) / 100.0)
	particle.Position = position + random + offset
	particle.Color = glsl.vec4{rColor, rColor, rColor, 1.0}
	particle.Life = 1
	particle.Velocity = velocity * 0.1
}
particle_generator_init :: proc(pg: ^ParticleGenerator) {
	particle_quad := [?]f32 {
		0.0,
		1.0,
		0.0,
		1.0,
		1.0,
		0.0,
		1.0,
		0.0,
		0.0,
		0.0,
		0.0,
		0.0,
		0.0,
		1.0,
		0.0,
		1.0,
		1.0,
		1.0,
		1.0,
		1.0,
		1.0,
		0.0,
		1.0,
		0.0,
	}
	vbo: u32
	gl.GenVertexArrays(1, &pg.VAO)
	gl.GenBuffers(1, &vbo)

	// fill mesh buffer
	gl.BindBuffer(gl.ARRAY_BUFFER, vbo)
	gl.BufferData(gl.ARRAY_BUFFER, size_of(particle_quad), &particle_quad[0], gl.STATIC_DRAW)

	// set mesh attributes
	gl.BindVertexArray(pg.VAO)
	gl.EnableVertexAttribArray(0)
	gl.VertexAttribPointer(0, 4, gl.FLOAT, gl.FALSE, 4 * size_of(f32), 0)

	gl.BindBuffer(gl.ARRAY_BUFFER, 0)
	gl.BindVertexArray(0)

	// create this->amount default particle instances
	for i in 0 ..< pg.amount {
		append(&pg.particles, NewParticle())
	}

}
