package test
import particle "Particles"
import glsl "core:math/linalg/glsl"

PLAYER_SIZE :: glsl.vec2{100.0, 20.0}
// Initial velocity of the player paddle
PLAYER_VELOCITY: f32 : 500.0
BALL_RADIUS :: 12.5
INITIAL_BALL_VELOCITY :: glsl.vec2{150, -200}

spriteRenderer: SpriteRenderer
GameState :: enum {
	GAME_ACTIVE,
	GAME_MENU,
	GAME_WIN,
}
particleGenerator: ^particle.ParticleGenerator
player: GameObject
ball: BallObject

Game :: struct {
	state:         GameState,
	levels:        [dynamic]GameLevel,
	level:         u8,
	width, height: u32,
	keys:          [^]bool,
}

game_init :: proc(game: ^Game) {
	load_shader(
		&resourceManager,
		"resources/particle_ver.glsl",
		"resources/particle_fra.glsl",
		name = "particle",
	)
	load_shader(&resourceManager, "resources/ver1.glsl", "resources/fra1.glsl", name = "sprite")

	resourceManager.loadTexture(&resourceManager, "textures/background.jpg", false, "background")
	resourceManager.loadTexture(&resourceManager, "textures/awesomeface.png", true, "face")
	resourceManager.loadTexture(&resourceManager, "textures/block.png", false, "block")
	resourceManager.loadTexture(&resourceManager, "textures/block_solid.png", false, "block_solid")
	resourceManager.loadTexture(&resourceManager, "textures/paddle.png", true, "paddle")
	resourceManager.loadTexture(&resourceManager, "textures/particle.png", true, "particle")

	// load levels
	one, two, three, four: GameLevel
	game_level_load(&one, "levels/one.lvl", game.width, game.height / 2)
	game_level_load(&two, "levels/two.lvl", game.width, game.height / 2)
	game_level_load(&three, "levels/three.lvl", game.width, game.height / 2)
	game_level_load(&four, "levels/four.lvl", game.width, game.height / 2)

	append(&game.levels, one)
	append(&game.levels, two)
	append(&game.levels, three)
	append(&game.levels, four)
	game.level = 0
	playerPos := glsl.vec2 {
		f32(game.width) / f32(2) - PLAYER_SIZE.x / f32(2),
		f32(game.height) - PLAYER_SIZE.y,
	}
	player = GameObject {
		Position = playerPos,
		Size     = PLAYER_SIZE,
		Sprite   = resourceManager.getTexture(&resourceManager, "paddle"),
		draw     = game_object_draw,
		Color    = glsl.vec3{1, 1, 1},
	}
	ball_poss := glsl.vec2{PLAYER_SIZE.x / 2 - BALL_RADIUS, -BALL_RADIUS * 2 - 1} + player.Position
	ball = BallObject {
		Position = ball_poss,
		Radius   = BALL_RADIUS,
		Velocity = INITIAL_BALL_VELOCITY,
		Sprite   = resourceManager.getTexture(&resourceManager, "face"),
		draw     = game_object_draw,
		Stuck    = true,
		Color    = glsl.vec3{1, 1, 1},
		Size     = glsl.vec2{BALL_RADIUS * 2, BALL_RADIUS * 2},
	}
	append(&physicsEngine.objects, &ball)
	append(&physicsEngine.objects, &player)
	for &obj in game.levels[game.level].Bricks {
		append(&physicsEngine.objects, &obj)
	}
	sprite_renderer_init(&spriteRenderer, resourceManager.shaders["sprite"])
	particleGenerator = particle.NewParticleGenerator(
		resourceManager.shaders["particle"],
		resourceManager.getTexture(&resourceManager, "particle"),
		500,
	)
	particleGenerator.init(particleGenerator)
}
//tole je test
