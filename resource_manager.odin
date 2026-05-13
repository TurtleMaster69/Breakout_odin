package test

import glh "GlHelper"
import "core:fmt"
import "core:os"
import "core:strings"
import gl "vendor:OpenGL"
import stbi "vendor:stb/image"

// assumes Shader + Texture2D systems already exist:
// shader_compile()
// texture_create()
// texture_generate()

// --------------------------------------------------
// DATA
// --------------------------------------------------

resourceManager := ResourceManager {
	loadTexture = load_texture,
	getTexture  = get_texture,
}
ResourceManager :: struct {
	shaders:     map[string]^glh.Shader,
	textures:    map[string]^glh.Texture2D,
	loadTexture: proc(
		rm: ^ResourceManager,
		file: string,
		alpha: bool,
		name: string,
	) -> ^glh.Texture2D,
	getTexture:  proc(rm: ^ResourceManager, name: string) -> ^glh.Texture2D,
}

load_shader :: proc(
	rm: ^ResourceManager,
	vertex_file: string,
	fragment_file: string,
	geometry_file: string = "",
	name: string,
) -> ^glh.Shader {
	shader := load_shader_from_file(vertex_file, fragment_file, geometry_file)
	map_insert(&rm.shaders, name, shader)
	return shader
}

get_shader :: proc(rm: ^ResourceManager, name: string) -> ^glh.Shader {
	shader, ok := rm.shaders[name]
	if ok {
		return shader
	}
	fmt.println("Shader not found:", name)
	return nil
}

// --------------------------------------------------
// TEXTURE API
// --------------------------------------------------

load_texture :: proc(
	rm: ^ResourceManager,
	file: string,
	alpha: bool,
	name: string,
) -> ^glh.Texture2D {
	texture := load_texture_from_file(file, alpha)
	map_insert(&rm.textures, name, texture)
	return texture
}

get_texture :: proc(rm: ^ResourceManager, name: string) -> ^glh.Texture2D {
	texture, ok := rm.textures[name]
	if ok {
		return texture
	}
	fmt.println("Texture not found:", name)
	return nil
}

// --------------------------------------------------
// CLEAR
// --------------------------------------------------

clear_resources :: proc(rm: ^ResourceManager) {
	delete(rm.textures)
	delete(rm.shaders)
}

// --------------------------------------------------
// INTERNAL: LOAD SHADER FROM FILE
// --------------------------------------------------

load_shader_from_file :: proc(
	vertex_file: string,
	fragment_file: string,
	geometry_file: string = "",
) -> ^glh.Shader {
	vertex_code, ok1 := os.read_entire_file(vertex_file, context.allocator)
	fragment_code, ok2 := os.read_entire_file(fragment_file, context.allocator)
	defer delete(vertex_code)
	defer delete(fragment_code)

	if ok1 != nil || ok2 != nil {
		fmt.println("ERROR::SHADER: Failed to read shader files")
		return nil
	}

	geometry_code: []u8
	has_geometry := geometry_file != ""

	if has_geometry {
		geometry_code, ok1 = os.read_entire_file(geometry_file, context.allocator)
	}
	if ok1 != nil {
		fmt.println("ERROR::SHADER: Failed to read geometry file")
	}

	v_src := strings.clone_to_cstring(string(vertex_code))
	f_src := strings.clone_to_cstring(string(fragment_code))
	defer delete(v_src)
	defer delete(f_src)

	g_src: cstring = nil
	if has_geometry {
		g_src = strings.clone_to_cstring(string(geometry_code))
	}

	return glh.NewShader(&v_src, &f_src, &g_src)
}

// --------------------------------------------------
// INTERNAL: LOAD TEXTURE FROM FILE
// --------------------------------------------------

load_texture_from_file :: proc(file: string, alpha: bool) -> ^glh.Texture2D {
	texture := glh.NewTexture()

	if alpha {
		texture.internal_format = gl.RGBA
		texture.image_format = gl.RGBA
	}

	width: i32
	height: i32
	channels: i32
	cstring := strings.clone_to_cstring(file)
	defer delete(cstring)
	data := stbi.load(cstring, &width, &height, &channels, 0)

	if data == nil {
		fmt.println("Failed to load texture:", file)
		return texture
	}

	texture.generate(texture, u32(width), u32(height), data)

	stbi.image_free(data)

	return texture
}
