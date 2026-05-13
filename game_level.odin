package test
import "core:fmt"
import glsl "core:math/linalg/glsl"
import "core:os"
import "core:strconv"
import "core:strings"

GameLevel :: struct {
	Bricks: [dynamic]GameObject,
}
game_level_load :: proc(level: ^GameLevel, file: string, level_width, level_height: u32) {
	// clear old data
	clear(&level.Bricks)

	// load from file
	contents, ok := os.read_entire_file(file, context.allocator)
	defer delete(contents)
	if ok != nil {
		return
	}

	tile_data: [dynamic][dynamic]u32
	defer {
		for row in tile_data {
			delete(row)
		}
		delete(tile_data)}

	lines := strings.split(string(contents), "\n")
	defer delete(lines)

	for &line in lines {
		line = strings.trim_space(line)

		if len(line) == 0 {
			continue
		}

		row: [dynamic]u32

		words := strings.fields(line)
		defer delete(words)

		for word in words {
			tile_code, err := strconv.parse_uint(word, 10)

			if err {
				append(&row, u32(tile_code))
			}
		}

		append(&tile_data, row)
	}

	if len(tile_data) > 0 {
		game_level_init(level, tile_data, level_width, level_height)
	}
}
game_level_is_completed :: proc(level: ^GameLevel) -> bool {
	for tile in level.Bricks {
		if (!tile.IsSolid && !tile.Destroyed) do return false
	}
	return true
}
game_level_draw :: proc(renderer: ^SpriteRenderer, level: GameLevel) {
	for tile in level.Bricks {
		if !tile.Destroyed do tile.draw(renderer, tile)
	}
}
IsCompleted :: proc() -> bool
game_level_init :: proc(
	level: ^GameLevel,
	tileData: [dynamic][dynamic]u32,
	levelWidth: u32,
	levelHeight: u32,
) {
	height: u32 = u32(len(tileData))
	width: u32 = u32(len(tileData[0])) // note we can index vector at [0] since this function is only called if height > 0
	unit_width: f32 = f32(levelWidth) / f32(width)
	unit_height: f32 = f32(levelHeight) / f32(height)
	// initialize level tiles based on tileData		
	for y in 0 ..< height {
		for x in 0 ..< width {
			// check block type from level data (2D level array)
			if (tileData[y][x] == 1) // solid
			{
				pos := glsl.vec2{unit_width * f32(x), unit_height * f32(y)}
				size := glsl.vec2{unit_width, unit_height}
				obj: GameObject = {
					Position = pos,
					Size     = size,
					Sprite   = get_texture(&resourceManager, "block_solid"),
					Color    = glsl.vec3{0.8, 0.8, 0.7},
					draw     = game_object_draw,
				}
				obj.IsSolid = true
				append(&level.Bricks, obj)
			} else if (tileData[y][x] > 1) // non-solid; now determine its color based on level data
			{
				color := glsl.vec3(1.0) // original: white
				if tileData[y][x] == 2 do color = glsl.vec3{0.2, 0.6, 1.0}
				else if (tileData[y][x] == 3) do color = glsl.vec3{0.0, 0.7, 0.0}
				else if (tileData[y][x] == 4) do color = glsl.vec3{0.8, 0.8, 0.4}
				else if (tileData[y][x] == 5) do color = glsl.vec3{1.0, 0.5, 0.0}

				pos := glsl.vec2{unit_width * f32(x), unit_height * f32(y)}
				size := glsl.vec2{unit_width, unit_height}
				append(
					&level.Bricks,
					GameObject {
						Position = pos,
						Size = size,
						Sprite = get_texture(&resourceManager, "block"),
						Color = color,
						draw = game_object_draw,
					},
				)
			}
		}
	}
}
