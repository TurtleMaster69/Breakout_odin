package GlHelper

import "core:fmt"
import glsl "core:math/linalg/glsl"
import gl "vendor:OpenGL"

// -----------------------------
// DATA
// -----------------------------

Shader :: struct {
	program:  u32,
	use:      proc(_: ^Shader),
	setInt:   proc(s: ^Shader, name: cstring, value: i32, use_shader: bool = true),
	setFloat: proc(s: ^Shader, name: cstring, value: f32, use_shader: bool = true),
	setVec2:  proc(s: ^Shader, name: cstring, vec: glsl.vec2, use_shader: bool = true),
	setVec3:  proc(s: ^Shader, name: cstring, vec: glsl.vec3, use_shader: bool = true),
	setVec4:  proc(_: ^Shader, _: cstring, vec: glsl.vec4, _: bool = true),
	setMat4:  proc(s: ^Shader, name: cstring, m: ^f32, use_shader: bool = true),
}

// -----------------------------
// CREATE / COMPILE
// -----------------------------

NewShader :: proc(vertex_src, fragment_src, geometry_src: ^cstring) -> ^Shader {
	shader := new(Shader)
	s_vertex := gl.CreateShader(gl.VERTEX_SHADER)
	gl.ShaderSource(s_vertex, 1, vertex_src, nil)
	gl.CompileShader(s_vertex)
	check_compile_errors(s_vertex, "VERTEX")

	s_fragment := gl.CreateShader(gl.FRAGMENT_SHADER)
	gl.ShaderSource(s_fragment, 1, fragment_src, nil)
	gl.CompileShader(s_fragment)
	check_compile_errors(s_fragment, "FRAGMENT")

	g_shader: u32
	has_geometry := geometry_src^ != nil

	if has_geometry {
		g_shader = gl.CreateShader(gl.GEOMETRY_SHADER)
		gl.ShaderSource(g_shader, 1, geometry_src, nil)
		gl.CompileShader(g_shader)
		check_compile_errors(g_shader, "GEOMETRY")
	}

	program := gl.CreateProgram()
	gl.AttachShader(program, s_vertex)
	gl.AttachShader(program, s_fragment)

	if has_geometry {
		gl.AttachShader(program, g_shader)
	}

	gl.LinkProgram(program)
	check_compile_errors(program, "PROGRAM")

	gl.DeleteShader(s_vertex)
	gl.DeleteShader(s_fragment)

	if has_geometry {
		gl.DeleteShader(g_shader)
	}

	shader^ = Shader {
		program,
		shader_use,
		shader_set_int,
		shader_set_float,
		shader_set_vec2,
		shader_set_vec3,
		shader_set_vec4,
		shader_set_mat4,
	}
	return shader

}
// -----------------------------
// USE SHADER
// -----------------------------
@(private)
shader_use :: proc(s: ^Shader) {
	gl.UseProgram(s.program)
}

// -----------------------------
// UNIFORMS
// -----------------------------
@(private)
uniform_location :: proc(s: ^Shader, name: cstring) -> i32 {
	return gl.GetUniformLocation(s.program, name)
}
@(private)
shader_set_float :: proc(s: ^Shader, name: cstring, value: f32, use_shader: bool = true) {
	if use_shader {
		shader_use(s)
	}
	gl.Uniform1f(uniform_location(s, name), value)
}
@(private)
shader_set_int :: proc(s: ^Shader, name: cstring, value: i32, use_shader: bool = true) {
	if use_shader {
		shader_use(s)
	}
	gl.Uniform1i(uniform_location(s, name), value)
}
@(private)
shader_set_vec2 :: proc(s: ^Shader, name: cstring, vec: [2]f32, use_shader: bool = true) {
	if use_shader {
		shader_use(s)
	}
	gl.Uniform2f(uniform_location(s, name), vec.x, vec.y)
}
@(private)
shader_set_vec3 :: proc(s: ^Shader, name: cstring, vec: glsl.vec3, use_shader: bool = true) {
	if use_shader {
		shader_use(s)
	}
	gl.Uniform3f(uniform_location(s, name), vec.x, vec.y, vec.z)
}
@(private)
shader_set_vec4 :: proc(s: ^Shader, name: cstring, vec: [4]f32, use_shader: bool = true) {
	if use_shader {
		shader_use(s)
	}
	gl.Uniform4f(uniform_location(s, name), vec.x, vec.y, vec.z, vec.w)
}
@(private)
shader_set_mat4 :: proc(s: ^Shader, name: cstring, m: ^f32, use_shader: bool = true) {
	if use_shader {
		shader_use(s)
	}
	gl.UniformMatrix4fv(uniform_location(s, name), 1, false, m)
}

// -----------------------------
// ERROR CHECKING
// -----------------------------
@(private)
check_compile_errors :: proc(object: u32, kind: string) {
	success: i32
	log: [1024]u8

	if kind != "PROGRAM" {
		gl.GetShaderiv(object, gl.COMPILE_STATUS, &success)

		if success == 0 {
			gl.GetShaderInfoLog(object, 1024, nil, &log[0])
			fmt.println("SHADER COMPILE ERROR:", kind, string(log[:]))
		}
	} else {
		gl.GetProgramiv(object, gl.LINK_STATUS, &success)

		if success == 0 {
			gl.GetProgramInfoLog(object, 1024, nil, &log[0])
			fmt.println("PROGRAM LINK ERROR:", string(log[:]))
		}
	}
}
