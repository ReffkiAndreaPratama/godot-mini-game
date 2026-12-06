extends Node2D
## Lari Kucing - endless runner mini
## Kontrol: Spasi / klik / sentuh untuk lompat. Saat game over, tekan lagi untuk ulang.

const GRAVITY := 1900.0
const JUMP_VELOCITY := -640.0
const GROUND_Y := 300.0
const PLAYER_X := 90.0
const PLAYER_W := 38.0
const PLAYER_H := 34.0
const START_SPEED := 260.0
const SPEED_GAIN := 7.0

var player_y := GROUND_Y
var player_vy := 0.0
var on_ground := true

var obstacles: Array = []
var speed := START_SPEED
var score := 0.0
var best := 0.0
var state := "play"
var spawn_timer := 1.2
var run_time := 0.0
var ground_offset := 0.0
var clouds: Array = []


func _ready() -> void:
	randomize()
	for i in 4:
		clouds.append({
			"x": randf_range(0.0, 640.0),
			"y": randf_range(30.0, 140.0),
			"scale": randf_range(0.6, 1.4),
		})


func _input(event: InputEvent) -> void:
	var pressed := false
	if event is InputEventKey and event.pressed and not event.echo:
		pressed = true
	elif event is InputEventMouseButton and event.pressed:
		pressed = true
	elif event is InputEventScreenTouch and event.pressed:
		pressed = true
	if not pressed:
		return
	if state == "over":
		restart()
	else:
		jump()


func jump() -> void:
	if on_ground:
		player_vy = JUMP_VELOCITY
		on_ground = false


func restart() -> void:
	obstacles.clear()
	speed = START_SPEED
	score = 0.0
	run_time = 0.0
	spawn_timer = 1.2
	player_y = GROUND_Y
	player_vy = 0.0
	on_ground = true
	state = "play"


func _physics_process(delta: float) -> void:
	if state != "play":
		queue_redraw()
		return

	run_time += delta
	score += delta * (10.0 + speed / 40.0)
	speed += SPEED_GAIN * delta
	ground_offset = fmod(ground_offset + speed * delta, 40.0)

	# fisika pemain
	player_vy += GRAVITY * delta
	player_y += player_vy * delta
	if player_y >= GROUND_Y:
		player_y = GROUND_Y
		player_vy = 0.0
		on_ground = true

	# spawn rintangan
	spawn_timer -= delta
	if spawn_timer <= 0.0:
		var height := randf_range(26.0, 52.0)
		var width := randf_range(22.0, 34.0)
		obstacles.append({"x": 660.0, "w": width, "h": height})
		spawn_timer = randf_range(0.7, 1.3) * (260.0 / speed) + 0.35

	# gerakkan rintangan + tabrakan
	var player_rect := Rect2(PLAYER_X - PLAYER_W / 2.0, player_y - PLAYER_H, PLAYER_W, PLAYER_H)
	var keep: Array = []
	for o in obstacles:
		o.x -= speed * delta
		var obstacle_rect := Rect2(o.x, GROUND_Y - o.h, o.w, o.h)
		if player_rect.intersects(obstacle_rect):
			state = "over"
			best = max(best, score)
		if o.x > -80.0:
			keep.append(o)
	obstacles = keep

	# awan bergerak pelan
	for c in clouds:
		c.x -= speed * 0.08 * delta
		if c.x < -80.0:
			c.x = 700.0
			c.y = randf_range(30.0, 140.0)

	queue_redraw()


func _draw() -> void:
	var size := Vector2(640, 360)

	# langit
	draw_rect(Rect2(Vector2.ZERO, size), Color("#8df3ff"))
	draw_rect(Rect2(0, 220, 640, 80), Color("#bfe9d2"))

	# matahari
	draw_circle(Vector2(560, 60), 34.0, Color("#ffe66d"))
	draw_circle(Vector2(560, 60), 26.0, Color("#fff3a8"))

	# awan
	for c in clouds:
		var col := Color(1, 1, 1, 0.85)
		draw_circle(Vector2(c.x, c.y), 16.0 * c.scale, col)
		draw_circle(Vector2(c.x + 18 * c.scale, c.y + 4), 13.0 * c.scale, col)
		draw_circle(Vector2(c.x - 18 * c.scale, c.y + 5), 11.0 * c.scale, col)

	# tanah
	draw_rect(Rect2(0, GROUND_Y, 640, 360 - GROUND_Y), Color("#5b8c4e"))
	draw_rect(Rect2(0, GROUND_Y, 640, 6), Color("#3f6b36"))
	for i in range(-1, 18):
		var x := i * 40.0 - ground_offset
		draw_line(Vector2(x, GROUND_Y + 24), Vector2(x + 14, GROUND_Y + 24), Color(0, 0, 0, 0.15), 3.0)

	# rintangan (kaktus)
	for o in obstacles:
		var base := Rect2(o.x, GROUND_Y - o.h, o.w, o.h)
		draw_rect(base, Color("#2e7d32"))
		draw_rect(Rect2(o.x + o.w * 0.35, GROUND_Y - o.h - 8, o.w * 0.3, 10), Color("#2e7d32"))

	# kucing
	var body := Rect2(PLAYER_X - PLAYER_W / 2.0, player_y - PLAYER_H, PLAYER_W, PLAYER_H)
	draw_rect(body, Color("#ff9de2"))
	# telinga
	var ear_left := PackedVector2Array([
		Vector2(body.position.x + 4, body.position.y),
		Vector2(body.position.x + 12, body.position.y - 12),
		Vector2(body.position.x + 16, body.position.y),
	])
	var ear_right := PackedVector2Array([
		Vector2(body.position.x + 22, body.position.y),
		Vector2(body.position.x + 26, body.position.y - 12),
		Vector2(body.position.x + 34, body.position.y),
	])
	draw_colored_polygon(ear_left, Color("#ff9de2"))
	draw_colored_polygon(ear_right, Color("#ff9de2"))
	# mata
	draw_circle(Vector2(body.position.x + 12, body.position.y + 12), 3.0, Color("#131313"))
	draw_circle(Vector2(body.position.x + 26, body.position.y + 12), 3.0, Color("#131313"))
	# ekor
	draw_line(Vector2(body.position.x, body.position.y + 18), Vector2(body.position.x - 12, body.position.y + 8), Color("#ff9de2"), 5.0)

	# teks skor
	var font := ThemeDB.fallback_font
	draw_string(font, Vector2(20, 44), "SKOR %d" % int(score), HORIZONTAL_ALIGNMENT_LEFT, -1, 28, Color("#131313"))
	draw_string(font, Vector2(20, 74), "TERBAIK %d" % int(best), HORIZONTAL_ALIGNMENT_LEFT, -1, 16, Color(0.07, 0.07, 0.07, 0.6))

	if state == "over":
		draw_rect(Rect2(0, 0, 640, 360), Color(0, 0, 0, 0.45))
		draw_string(font, Vector2(180, 160), "GAME OVER", HORIZONTAL_ALIGNMENT_LEFT, -1, 44, Color("#ffe66d"))
		draw_string(font, Vector2(130, 210), "Skor %d  ·  Terbaik %d" % [int(score), int(best)], HORIZONTAL_ALIGNMENT_LEFT, -1, 22, Color("#f4f1e8"))
		draw_string(font, Vector2(160, 260), "Ketuk / Spasi untuk ulang", HORIZONTAL_ALIGNMENT_LEFT, -1, 20, Color("#c9f45f"))
