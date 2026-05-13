package test

import "core:fmt"
import math "core:math/linalg/glsl"
import "core:mem"
import gl "vendor:OpenGL"
import sdl "vendor:sdl3"


game := Game {
	width  = 800,
	height = 800,
}
main :: proc() {
	when ODIN_DEBUG {
		track: mem.Tracking_Allocator
		mem.tracking_allocator_init(&track, context.allocator)
		context.allocator = mem.tracking_allocator(&track)

		defer {
			if len(track.allocation_map) > 0 {
				fmt.eprintf("=== %v allocations not freed: ===\n", len(track.allocation_map))
				for _, entry in track.allocation_map {
					fmt.eprintf("- %v bytes @ %v\n", entry.size, entry.location)
				}
			}
			mem.tracking_allocator_destroy(&track)
		}
	}
	// Not required, but good practice since many applications will use this to display "about" info.
	meta_ok := sdl.SetAppMetadata("Example Renderer", "1.0", "https://forum.odin-lang.org")

	// Initialize SDL
	sdl_ok := sdl.Init({.VIDEO})
	defer sdl.Quit()

	if !meta_ok || !sdl_ok {
		fmt.eprintln("Failed to initialize")
		return
	}

	sdl.GL_SetAttribute(sdl.GL_CONTEXT_MAJOR_VERSION, 4) // We want OpenGL version 4.x
	sdl.GL_SetAttribute(sdl.GL_CONTEXT_MINOR_VERSION, 5) // Specifically 4.5 (very modern)
	sdl.GL_SetAttribute(sdl.GL_CONTEXT_PROFILE_MASK, transmute(i32)sdl.GL_CONTEXT_PROFILE_CORE)
	window := sdl.CreateWindow("Example Renderer", 640, 480, sdl.WINDOW_OPENGL | {.RESIZABLE})
	defer sdl.DestroyWindow(window)


	sdl.SetWindowSurfaceVSync(window, 1)
	gl_context := sdl.GL_CreateContext(window)
	sdl.GL_MakeCurrent(window, gl_context)
	gl.load_up_to(4, 5, sdl.gl_set_proc_address)
	gl.Enable(gl.BLEND)
	gl.BlendFunc(gl.SRC_ALPHA, gl.ONE_MINUS_SRC_ALPHA)
	sdl.GL_SetSwapInterval(1)


	// Some variables for main loop
	display_id := sdl.GetDisplayForWindow(window)
	display_mode := sdl.GetCurrentDisplayMode(display_id)
	refresh_rate := display_mode.refresh_rate
	vsync_enabled := true
	fps_cap_enabled := true
	fps_target := 60
	s_depth := 5
	fps: f64


	controls := [][]cstring {
		{"Quit", "Q", "ESC"},
		{"Pause Color", "P", "LMB"},
		{"Toggle Vsync", "V", ""},
		{"Toggle FPS Cap", "F", ""},
		{"Triangle Depth", "0", "to 9"},
		{"move left", "l", "left"},
		{"move right", "h", "right"},
	}
	init :: proc() {}
	update :: proc(dt: u64) {
		ball_object_move(&ball, f32(dt), game.width)
		coliding := check_collision_ball(&physicsEngine, &ball)
		defer delete(coliding)
		change_dir: bool = false
		penetration: math.vec2
		direction: Direction
		for obj in coliding {
			if &player == obj.object {
				ball.Position.y = player.Position.y + -ball.Radius * 2 - 1
				center_board := player.Position.x + player.Size.x / 2
				distance := ball.Position.x + ball.Radius - center_board
				percentage := distance / player.Size.x / 2
				strength: f32 = 2
				ball.Velocity.x = INITIAL_BALL_VELOCITY.x * percentage * strength
				ball.Velocity.y = ball.Velocity.y * -1
				ball.Velocity =
					math.normalize_vec2(ball.Velocity) * math.length_vec2(INITIAL_BALL_VELOCITY)
			} else {
				for &o, index in game.levels[game.level].Bricks {
					if (&o == obj.object && !o.Destroyed) {
						if !o.IsSolid do o.Destroyed = true
						change_dir = true
						penetration = ball.Radius - math.abs_vec2(obj.resolution_v)
						direction = obj.dirrection
					}
				}
			}
		}
		if (change_dir) {
			if (direction == Direction.LEFT || direction == Direction.RIGHT) {
				ball.Velocity.x = ball.Velocity.x * -1
				if (direction == Direction.LEFT) {
					ball.Position.x += penetration.x
				} else {
					ball.Position.x -= penetration.x
				}
			} else {
				ball.Velocity.y = ball.Velocity.y * -1
				if (direction == Direction.UP) {
					ball.Position.y -= penetration.y
				} else {
					ball.Position.y += penetration.y
				}
			}
		}
		particleGenerator.update(
			particleGenerator,
			f32(dt) / 1000,
			ball.Position,
			ball.Velocity,
			2,
			math.vec2{ball.Radius / 2, ball.Radius / 2},
		)
	}
	processInput :: proc() {}


	// shader_set_mat4(shader, "projection", &projection[0][0], true)
	game_init(&game)

	defer {
		for level in game.levels {delete(level.Bricks)
		}
		delete(game.levels)
		delete(physicsEngine.objects)
		for _, shader in resourceManager.shaders {
			free(shader)
		}
		for _, texture in resourceManager.textures {
			free(texture)
		}
		delete(resourceManager.shaders)
		delete(resourceManager.textures)
		for particle in particleGenerator.particles {
			free(particle)
		}
		delete(particleGenerator.particles)
		free(particleGenerator)
	}

	game.keys = sdl.GetKeyboardState(nil)
	// Main loop
	curr_frame: u64 = 0
	last_frame: u64 = 0
	main_loop: for {
		// Get counter before whole frame
		frame_start := sdl.GetTicksNS()
		curr_frame = sdl.GetTicks()
		dt := curr_frame - last_frame
		last_frame = curr_frame
		velocity := PLAYER_VELOCITY * f32(dt) / 1000
		// Handle events
		for e: sdl.Event; sdl.PollEvent(&e); {
			#partial switch e.type {
			case .QUIT:
				break main_loop
			case .WINDOW_CLOSE_REQUESTED:
				break main_loop
			case .WINDOW_RESIZED, .WINDOW_PIXEL_SIZE_CHANGED:
				updateViewPort(&game, window, &resourceManager)
			case .KEY_DOWN:
				if (e.key.scancode == sdl.Scancode.Q) {
					break main_loop
				}
			// 	event := e.key.scancode
			// 	if (event == sdl.Scancode.LEFT || event == sdl.Scancode.H) {
			// 		fmt.println("here")
			// 		player.Position.x -= velocity
			// 	} else if (event == sdl.Scancode.RIGHT || event == sdl.Scancode.L) {
			//
			// 		player.Position.x += velocity
			// 	}
			}}
		if ((game.keys[sdl.Scancode.LEFT] || game.keys[sdl.Scancode.H]) &&
			   player.Position.x >= 0) {
			new_pose := player.Position.x - velocity
			player.Position.x = new_pose >= 0 ? new_pose : 0
		}
		if ((game.keys[sdl.Scancode.RIGHT] || game.keys[sdl.Scancode.L]) &&
			   player.Position.x <= (f32(game.width) - player.Size.x)) {
			new_pose := player.Position.x + velocity
			player.Position.x =
				new_pose <= f32(game.width) - player.Size.x ? new_pose : f32(game.width) - player.Size.x
		}
		if (game.keys[sdl.Scancode.SPACE]) {
			ball.Stuck = false
		}
		//render here
		update(dt)
		gl.ClearColor(0.0, 0.0, 0.0, 1.0)
		gl.Clear(gl.COLOR_BUFFER_BIT)
		render(&game, &spriteRenderer, &resourceManager)
		sdl.GL_SwapWindow(window)
		// Get counter after whole frame
		frame_end := sdl.GetTicksNS()

		// Cap fps if enabled
		npf_target := u64(1000000000 / fps_target) // nanoseconds per frame target
		if fps_cap_enabled && (frame_end - frame_start) < npf_target {
			sleep_time := npf_target - (frame_end - frame_start)
			sdl.DelayPrecise(sleep_time)
			frame_end = sdl.GetTicksNS() // Update frame_end counter to include sleep_time for fps calculation
		}

		// update fps tracker
		fps = 1000000000.000 / f64(frame_end - frame_start)
	}

	render :: proc(
		game: ^Game,
		spriteRenderer: ^SpriteRenderer,
		resourceManager: ^ResourceManager,
	) {
		// sprite_renderer_draw(
		// 	spriteRenderer,
		// 	get_texture(resourceManager, "face"),
		// 	math.vec2{0, 0},
		// 	math.vec2{300.0, 300.0},
		// 	45.0,
		// 	math.vec3{0.0, 1.0, 0.0},
		// )
		if (game.state == GameState.GAME_ACTIVE) {
			// draw background
			sprite_renderer_draw(
				spriteRenderer,
				resourceManager.getTexture(resourceManager, "background"),
				math.vec2{0.0, 0.0},
				math.vec2{f32(game.width), f32(game.height)},
				0.0,
			)
			// draw level
			game_level_draw(spriteRenderer, game.levels[game.level])
			player.draw(spriteRenderer, player)
			particleGenerator.draw(particleGenerator)
			ball.draw(spriteRenderer, ball)

		}
	}
	updateViewPort :: proc(game: ^Game, window: ^sdl.Window, resourceManager: ^ResourceManager) {
		w, h: i32
		sdl.GetWindowSizeInPixels(window, &w, &h)
		gl.Viewport(0, 0, w, h)
		projection: math.mat4 = math.mat4Ortho3d(0, f32(w), f32(h), 0, -1, 1)
		shader := get_shader(resourceManager, "sprite")
		shader.setMat4(shader, "projection", &projection[0][0])

		shader1 := get_shader(resourceManager, "particle")
		shader1.setMat4(shader1, "projection", &projection[0][0])

	}


}
