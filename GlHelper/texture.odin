package GlHelper

import gl "vendor:OpenGL"

// -----------------------------
// DATA
// -----------------------------

Texture2D :: struct {
	id:              u32,
	width:           u32,
	height:          u32,
	internal_format: u32,
	image_format:    u32,
	wrap_s:          u32,
	wrap_t:          u32,
	filter_min:      u32,
	filter_max:      u32,
	bind:            proc(_: ^Texture2D),
	generate:        proc(t: ^Texture2D, width: u32, height: u32, data: rawptr),
}

// -----------------------------
// CREATE
// -----------------------------

NewTexture :: proc() -> ^Texture2D {
	texture := new(Texture2D)
	id: u32
	gl.GenTextures(1, &id)

	texture^ = Texture2D {
		id              = id,
		width           = 0,
		height          = 0,
		internal_format = gl.RGB,
		image_format    = gl.RGB,
		wrap_s          = gl.REPEAT,
		wrap_t          = gl.REPEAT,
		filter_min      = gl.LINEAR,
		filter_max      = gl.LINEAR,
		bind            = texture_bind,
		generate        = texture_generate,
	}

	return texture
}

// -----------------------------
// GENERATE
// -----------------------------

texture_generate :: proc(t: ^Texture2D, width: u32, height: u32, data: rawptr) {
	t.width = width
	t.height = height

	// create texture
	gl.BindTexture(gl.TEXTURE_2D, t.id)

	gl.TexImage2D(
		gl.TEXTURE_2D,
		0,
		i32(t.internal_format),
		i32(width),
		i32(height),
		0,
		t.image_format,
		gl.UNSIGNED_BYTE,
		data,
	)

	// set texture wrap and filter modes
	gl.TexParameteri(gl.TEXTURE_2D, gl.TEXTURE_WRAP_S, i32(t.wrap_s))

	gl.TexParameteri(gl.TEXTURE_2D, gl.TEXTURE_WRAP_T, i32(t.wrap_t))

	gl.TexParameteri(gl.TEXTURE_2D, gl.TEXTURE_MIN_FILTER, i32(t.filter_min))

	gl.TexParameteri(gl.TEXTURE_2D, gl.TEXTURE_MAG_FILTER, i32(t.filter_max))

	// unbind texture
	gl.BindTexture(gl.TEXTURE_2D, 0)
}

// -----------------------------
// BIND
// -----------------------------

texture_bind :: proc(t: ^Texture2D) {
	gl.BindTexture(gl.TEXTURE_2D, t.id)
}
