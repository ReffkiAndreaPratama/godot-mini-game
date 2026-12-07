extends Node2D
## Lari Kucing - endless runner mini
## Kontrol: Spasi / klik / sentuh. Di menu: mulai. Saat game over: ulang.

const GRAVITY := 1900.0
const JUMP_VELOCITY := -640.0
const GROUND_Y := 300.0
const PLAYER_X := 90.0
const PLAYER_W := 38.0
const PLAYER_H := 34.0
const START_SPEED := 260.0
const SPEED_GAIN := 7.0
const SCORE_FILE := "user://lari_kucing.cfg"
const SCORE_SERVER := "http://192.168.1.36:8765"   # arcade-scores di PC (kosongkan "" untuk offline)

var player_y := GROUND_Y
var player_vy := 0.0
var on_ground := true

var obstacles: Array = []
var speed := START_SPEED
var score := 0.0
var best := 0.0
var state := "menu"          # menu | play | over
var spawn_timer := 1.2
var ground_offset := 0.0
var clouds: Array = []
var shake := 0.0
var next_milestone := 100
var level := 1
var paused := false
var scores: Array = []

var sfx_jump: AudioStreamPlayer
var sfx_score: AudioStreamPlayer
var sfx_over: AudioStreamPlayer
var http: HTTPRequest
var online_scores: Array = []
var http_busy := false


func _ready() -> void:
	randomize()
	for i in 4:
		clouds.append({
			"x": randf_range(0.0, 640.0),
			"y": randf_range(30.0, 140.0),
			"scale": randf_range(0.6, 1.4),
		})
	_load_best()
	_setup_sfx()
	_setup_online()


# ---------------------------------------------------------------- suara prosedural
func _make_tone(freq: float, dur: float, volume: float = 0.3, slide: float = 0.0) -> AudioStreamWAV:
	var rate := 22050
	var count := int(rate * dur)
	var data := PackedByteArray()
	data.resize(count * 2)
	for i in count:
		var t := float(i) / rate
		var env := 1.0 - float(i) / count
		var f := freq + slide * t
		var sample := sin(TAU * f * t) * env * env * volume
		data.encode_s16(i * 2, int(clamp(sample, -1.0, 1.0) * 32767.0))
	var stream := AudioStreamWAV.new()
	stream.format = AudioStreamWAV.FORMAT_16_BITS
	stream.mix_rate = rate
	stream.stereo = false
	stream.data = data
	return stream


func _setup_sfx() -> void:
	sfx_jump = AudioStreamPlayer.new()
	sfx_jump.stream = _make_tone(520.0, 0.12, 0.25, 380.0)
	add_child(sfx_jump)

	sfx_score = AudioStreamPlayer.new()
	sfx_score.stream = _make_tone(1040.0, 0.09, 0.2)
	add_child(sfx_score)

	sfx_over = AudioStreamPlayer.new()
	sfx_over.stream = _make_tone(420.0, 0.45, 0.3, -260.0)
	add_child(sfx_over)


# ---------------------------------------------------------------- skor terbaik
func _load_best() -> void:
	var cfg := ConfigFile.new()
	if cfg.load(SCORE_FILE) == OK:
		best = float(cfg.get_value("skor", "terbaik", 0.0))
		var saved = cfg.get_value("skor", "daftar", [])
		if saved is Array:
			scores = saved


func _record_score() -> void:
	scores.append(int(score))
	scores.sort()
	scores.reverse()
	scores = scores.slice(0, 5)
	var cfg := ConfigFile.new()
	cfg.set_value("skor", "terbaik", best)
	cfg.set_value("skor", "daftar", scores)
	cfg.save(SCORE_FILE)


# ---------------------------------------------------------------- leaderboard online
func _setup_online() -> void:
	if SCORE_SERVER == "":
		return
	http = HTTPRequest.new()
	add_child(http)
	http.request_completed.connect(_on_http_done)
	_fetch_online()


func _fetch_online() -> void:
	if not http or http_busy:
		return
	http_busy = true
	http.request(SCORE_SERVER + "/api/scores?game=lari-kucing")


func _post_online() -> void:
	if not http or http_busy:
		return
	http_busy = true
	var body := JSON.stringify({"game": "lari-kucing", "name": "Pemain", "score": int(score)})
	http.request(SCORE_SERVER + "/api/scores", ["Content-Type: application/json"], HTTPClient.METHOD_POST, body)


func _on_http_done(result: int, code: int, _headers: PackedStringArray, body: PackedByteArray) -> void:
	http_busy = false
	if result != HTTPRequest.RESULT_SUCCESS or code != 200:
		return
	var parsed = JSON.parse_string(body.get_string_from_utf8())
	if parsed is Dictionary and parsed.has("scores"):
		online_scores = []
		for entry in parsed["scores"]:
			if entry is Dictionary:
				online_scores.append(int(entry.get("score", 0)))
		queue_redraw()


# ---------------------------------------------------------------- input & state
func _input(event: InputEvent) -> void:
	# jeda dengan tombol P saat bermain
	if state == "play" and event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_P:
		paused = not paused
		return

	var pressed := false
	if event is InputEventKey and event.pressed and not event.echo:
		pressed = true
	elif event is InputEventMouseButton and event.pressed:
		pressed = true
	elif event is InputEventScreenTouch and event.pressed:
		pressed = true
	if not pressed:
		return
	if state == "menu":
		_start()
	elif state == "over":
		_start()
	else:
		_jump()


func _start() -> void:
	obstacles.clear()
	speed = START_SPEED
	score = 0.0
	spawn_timer = 1.2
	player_y = GROUND_Y
	player_vy = 0.0
	on_ground = true
	shake = 0.0
	next_milestone = 100
	level = 1
	paused = false
	state = "play"


func _jump() -> void:
	if on_ground:
		player_vy = JUMP_VELOCITY
		on_ground = false
		sfx_jump.play()


# ---------------------------------------------------------------- loop
func _physics_process(delta: float) -> void:
	if state != "play" or paused:
		shake = max(0.0, shake - delta * 30.0)
		queue_redraw()
		return

	score += delta * (10.0 + speed / 40.0)
	var new_level := 1 + int(score / 300.0)
	if new_level != level:
		level = new_level
		sfx_score.play()
	if score >= next_milestone:
		next_milestone += 100
		sfx_score.play()
	speed += SPEED_GAIN * delta
	ground_offset = fmod(ground_offset + speed * delta, 40.0)

	player_vy += GRAVITY * delta
	player_y += player_vy * delta
	if player_y >= GROUND_Y:
		player_y = GROUND_Y
		player_vy = 0.0
		on_ground = true

	spawn_timer -= delta
	if spawn_timer <= 0.0:
		var height := randf_range(26.0, 52.0)
		var width := randf_range(22.0, 34.0)
		obstacles.append({"x": 660.0, "w": width, "h": height})
		spawn_timer = randf_range(0.7, 1.3) * (260.0 / speed) + 0.35

	var player_rect := Rect2(PLAYER_X - PLAYER_W / 2.0, player_y - PLAYER_H, PLAYER_W, PLAYER_H)
	var keep: Array = []
	for o in obstacles:
		o.x -= speed * delta
		var obstacle_rect := Rect2(o.x, GROUND_Y - o.h, o.w, o.h)
		if player_rect.intersects(obstacle_rect):
			state = "over"
			paused = false
			shake = 8.0
			sfx_over.play()
			if score > best:
				best = score
			_record_score()
			_post_online()
		if o.x > -80.0:
			keep.append(o)
	obstacles = keep

	for c in clouds:
		c.x -= speed * 0.08 * delta
		if c.x < -80.0:
			c.x = 700.0
			c.y = randf_range(30.0, 140.0)

	shake = max(0.0, shake - delta * 30.0)
	queue_redraw()


# ---------------------------------------------------------------- gambar
func _draw() -> void:
	var offset := Vector2.ZERO
	if shake > 0.0:
		offset = Vector2(randf_range(-shake, shake), randf_range(-shake, shake))

	draw_set_transform(offset)

	# warna berubah tiap level
	var hue := fmod(0.52 + (level - 1) * 0.07, 1.0)
	var sky := Color.from_hsv(hue, 0.42, 0.96)
	var ground := Color.from_hsv(fmod(hue + 0.28, 1.0), 0.45, 0.55)

	# langit
	draw_rect(Rect2(Vector2.ZERO, Vector2(640, 360)), sky)
	draw_rect(Rect2(0, 220, 640, 80), sky.darkened(0.08))
	draw_circle(Vector2(560, 60), 34.0, Color("#ffe66d"))
	draw_circle(Vector2(560, 60), 26.0, Color("#fff3a8"))

	for c in clouds:
		var col := Color(1, 1, 1, 0.85)
		draw_circle(Vector2(c.x, c.y), 16.0 * c.scale, col)
		draw_circle(Vector2(c.x + 18 * c.scale, c.y + 4), 13.0 * c.scale, col)
		draw_circle(Vector2(c.x - 18 * c.scale, c.y + 5), 11.0 * c.scale, col)

	draw_rect(Rect2(0, GROUND_Y, 640, 360 - GROUND_Y), ground)
	draw_rect(Rect2(0, GROUND_Y, 640, 6), ground.darkened(0.25))
	for i in range(-1, 18):
		var x := i * 40.0 - ground_offset
		draw_line(Vector2(x, GROUND_Y + 24), Vector2(x + 14, GROUND_Y + 24), Color(0, 0, 0, 0.15), 3.0)

	for o in obstacles:
		draw_rect(Rect2(o.x, GROUND_Y - o.h, o.w, o.h), Color("#2e7d32"))
		draw_rect(Rect2(o.x + o.w * 0.35, GROUND_Y - o.h - 8, o.w * 0.3, 10), Color("#2e7d32"))

	var body := Rect2(PLAYER_X - PLAYER_W / 2.0, player_y - PLAYER_H, PLAYER_W, PLAYER_H)
	draw_rect(body, Color("#ff9de2"))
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
	draw_circle(Vector2(body.position.x + 12, body.position.y + 12), 3.0, Color("#131313"))
	draw_circle(Vector2(body.position.x + 26, body.position.y + 12), 3.0, Color("#131313"))
	draw_line(Vector2(body.position.x, body.position.y + 18), Vector2(body.position.x - 12, body.position.y + 8), Color("#ff9de2"), 5.0)

	var font := ThemeDB.fallback_font
	draw_string(font, Vector2(20, 44), "SKOR %d" % int(score), HORIZONTAL_ALIGNMENT_LEFT, -1, 28, Color("#131313"))
	draw_string(font, Vector2(20, 74), "TERBAIK %d" % int(best), HORIZONTAL_ALIGNMENT_LEFT, -1, 16, Color(0.07, 0.07, 0.07, 0.6))
	draw_string(font, Vector2(20, 96), "LEVEL %d" % level, HORIZONTAL_ALIGNMENT_LEFT, -1, 16, Color(0.07, 0.07, 0.07, 0.6))

	if paused and state == "play":
		draw_rect(Rect2(0, 0, 640, 360), Color(0, 0, 0, 0.45))
		draw_string(font, Vector2(255, 180), "PAUSE", HORIZONTAL_ALIGNMENT_LEFT, -1, 44, Color("#ffe66d"))
		draw_string(font, Vector2(205, 220), "Tekan P untuk lanjut", HORIZONTAL_ALIGNMENT_LEFT, -1, 18, Color("#f4f1e8"))

	if state == "menu":
		draw_rect(Rect2(0, 0, 640, 360), Color(0, 0, 0, 0.35))
		draw_string(font, Vector2(200, 150), "LARI KUCING", HORIZONTAL_ALIGNMENT_LEFT, -1, 48, Color("#ffe66d"))
		draw_string(font, Vector2(210, 210), "Ketuk / Spasi untuk mulai", HORIZONTAL_ALIGNMENT_LEFT, -1, 22, Color("#f4f1e8"))
		draw_string(font, Vector2(240, 260), "Terbaik: %d" % int(best), HORIZONTAL_ALIGNMENT_LEFT, -1, 18, Color("#c9f45f"))
		if online_scores.size() > 0:
			draw_string(font, Vector2(468, 130), "ONLINE TOP 5", HORIZONTAL_ALIGNMENT_LEFT, -1, 18, Color("#ffe66d"))
			for i in mini(5, online_scores.size()):
				draw_string(font, Vector2(468, 158 + i * 24), "%d. %d" % [i + 1, online_scores[i]], HORIZONTAL_ALIGNMENT_LEFT, -1, 18, Color("#c9f45f"))

	if state == "over":
		draw_rect(Rect2(0, 0, 640, 360), Color(0, 0, 0, 0.45))
		draw_string(font, Vector2(180, 160), "GAME OVER", HORIZONTAL_ALIGNMENT_LEFT, -1, 44, Color("#ffe66d"))
		draw_string(font, Vector2(130, 210), "Skor %d  ·  Terbaik %d" % [int(score), int(best)], HORIZONTAL_ALIGNMENT_LEFT, -1, 22, Color("#f4f1e8"))
		draw_string(font, Vector2(160, 260), "Ketuk / Spasi untuk ulang", HORIZONTAL_ALIGNMENT_LEFT, -1, 20, Color("#c9f45f"))

		# leaderboard top 5
		draw_string(font, Vector2(468, 130), "TOP 5", HORIZONTAL_ALIGNMENT_LEFT, -1, 18, Color("#ffe66d"))
		for i in mini(5, scores.size()):
			draw_string(font, Vector2(468, 158 + i * 24), "%d. %d" % [i + 1, int(scores[i])], HORIZONTAL_ALIGNMENT_LEFT, -1, 18, Color("#c9f45f"))

	draw_set_transform(Vector2.ZERO)
