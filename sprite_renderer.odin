#+feature using-stmt
package test

import glh "GlHelper"
import "core:fmt"
import ling "core:math/linalg"
import "core:math/linalg/glsl"
import math "core:math/linalg/glsl"
import gl "vendor:OpenGL"

// ==============================================
// Sprite Renderer - Data-Oriented Design
// ==============================================

SpriteRenderer :: struct {
	shader:   ^glh.Shader,
	quad_vao: u32,
	// You can add more render data here later (e.g. VBO if you want to manage it)
}

// Initialize the sprite renderer
sprite_renderer_init :: proc(sr: ^SpriteRenderer, shader: ^glh.Shader) {
	sr.shader = shader
	_init_render_data(sr)
}

// Clean up resources
sprite_renderer_destroy :: proc(sr: ^SpriteRenderer) {
	if sr.quad_vao != 0 {
		gl.DeleteVertexArrays(1, &sr.quad_vao)
		sr.quad_vao = 0
	}
}

// Main draw function - pure data + behavior
sprite_renderer_draw :: proc(
	sr: ^SpriteRenderer,
	texture: ^glh.Texture2D,
	position: glsl.vec2,
	size: glsl.vec2,
	rotate: f32 = 0.0,
	color: glsl.vec3 = {1, 1, 1},
) {
	using glsl

	sr.shader.use(sr.shader)

	model: math.mat4 = math.mat4(1.0)
	model = ling.matrix_mul(model, math.mat4Translate(math.vec3{position.x, position.y, 0.0}))
	model = ling.matrix_mul(model, math.mat4Translate(math.vec3{0.5 * size.x, 0.5 * size.y, 0.0}))
	model = ling.matrix_mul(model, math.mat4Rotate(math.vec3{0.0, 0.0, 1.0}, math.radians(rotate)))
	model = ling.matrix_mul(
		model,
		math.mat4Translate(math.vec3{-0.5 * size.x, -0.5 * size.y, 0.0}),
	)
	model = ling.matrix_mul(model, math.mat4Scale(math.vec3{size.x, size.y, 1.0}))

	sr.shader.setMat4(sr.shader, "model", &model[0][0])
	sr.shader.setVec3(sr.shader, "spriteColor", color)
	gl.ActiveTexture(gl.TEXTURE0)
	texture.bind(texture)
	gl.BindVertexArray(sr.quad_vao)
	gl.DrawArrays(gl.TRIANGLES, 0, 6)
	gl.BindVertexArray(0)
}

// --------------------------------------------------
// Internal initialization (data setup)
// --------------------------------------------------
@(private)
_init_render_data :: proc(sr: ^SpriteRenderer) {
	vertices := [?]f32 {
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
	gl.GenVertexArrays(1, &sr.quad_vao)
	gl.GenBuffers(1, &vbo)

	gl.BindBuffer(gl.ARRAY_BUFFER, vbo)
	gl.BufferData(gl.ARRAY_BUFFER, size_of(vertices), &vertices[0], gl.STATIC_DRAW)

	gl.BindVertexArray(sr.quad_vao)
	gl.EnableVertexAttribArray(0)
	gl.VertexAttribPointer(0, 4, gl.FLOAT, gl.FALSE, 4 * size_of(f32), 0)

	// Cleanup VBO (VAO already stores the binding)
	gl.BindBuffer(gl.ARRAY_BUFFER, 0)
	gl.BindVertexArray(0)
}
