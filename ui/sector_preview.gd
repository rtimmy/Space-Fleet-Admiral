class_name SectorPreview
extends MapView
## The sector a seed gives, turning slowly behind the title screen. Couriers leave Sol again and again
## and reach the stars a jump at a time, as news does in the game. It shows only where the stars
## are, which every map does from the first day.

## Turns this far each second, in radians.
const TURN := 0.045
## Jumps a second at which the lanes first appear, and at which couriers travel.
const REVEAL_SPEED := 9.0
const COURIER_SPEED := 0.7
## Jumps between one wave of couriers and the next.
const WAVE := 5.0
const RING_STEP := 10
const LANE := Color(0.31, 0.89, 1.0, 0.13)
## A raid: a reticle closes on a star, pulses there and fades. The seconds it lasts, and those from the
## start of one to the next, at least and at most.
const RAID := Color("ff8a2a")
const RAID_SECONDS := 4.2
const RAID_LOCK := 0.5
const RAID_FADE := 0.9
const RAID_PULSE := 0.9
const RAID_EVERY := Vector2(5.0, 8.5)
const RAID_RADIUS := 17.0
## How long Sol flares when news of a raid arrives.
const ALARM_SECONDS := 1.6

## Raids only set the mood, so there are none where the player is choosing a sector.
var raids := true:
	set(on):
		raids = on
		_forget_raids()
		_next_raid = RAID_EVERY.x * 0.6

var stars: Array[StarSystem] = []
var _radius := 1.0
# Each lane once: [star, star, jumps from Sol to the nearer one, whether the first is the nearer].
var _lanes: Array[Array] = []
var _jumps: Array[int] = []
# The [seed, era] shown or being made.
var _shown := []
# Making a sector takes up to half a second, so it is done on another thread. -1 when none is.
var _task := -1
var _made := {}
var _age := 0.0
# The star under attack or -1, how long it has been, and the seconds until the next one is.
var _raided := -1
var _raid_age := 0.0
var _next_raid := RAID_EVERY.x
# The next star on each star's way to Sol, or -1.
var _homeward: Array[int] = []
# Couriers bringing news of raids: [the stars on the way to Sol, the jumps made].
var _news: Array[Array] = []
# Seconds since news of a raid last reached Sol.
var _alarm_age := INF


func _init() -> void:
	mouse_filter = MOUSE_FILTER_IGNORE
	_camera_distance = 160.0
	_min_zoom = 1.0


func show_sector(seed_value: int, era_name: String) -> void:
	if _shown == [seed_value, era_name]:
		return
	_shown = [seed_value, era_name]
	# Whatever is being made now is finished first, and then dropped for this.
	if _task < 0:
		_start()


## Is the sector last asked for still on its way?
func is_busy() -> bool:
	return _task >= 0


func _start() -> void:
	_made = {"for": _shown}
	_task = WorkerThreadPool.add_task(_make.bind(_made, _shown[0], _shown[1]))


func _exit_tree() -> void:
	if _task >= 0:
		WorkerThreadPool.wait_for_task_completion(_task)
		_task = -1


# On another thread, so it touches nothing but what it is given.
static func _make(into: Dictionary, seed_value: int, era_name: String) -> void:
	var era := Era.by_name(era_name)
	into.stars = SectorGenerator.generate(seed_value, era.star_count, era.sector_radius)
	into.radius = era.sector_radius
	_find_lanes(into, era.jump_range)


func _take() -> void:
	WorkerThreadPool.wait_for_task_completion(_task)
	_task = -1
	if _made["for"] != _shown:
		_start()
		return
	stars = _made.stars
	_radius = _made.radius
	_lanes = _made.lanes
	_jumps = _made.jumps
	_homeward = _made.homeward
	_age = 0.0
	_forget_raids()
	_next_raid = RAID_EVERY.x
	_fit()


static func _find_lanes(into: Dictionary, jump_range: float) -> void:
	var stars: Array[StarSystem] = into.stars
	var lanes: Array[Array] = []
	var jumps: Array[int] = []
	var near: Array[PackedInt32Array] = []
	for a in stars:
		var found := PackedInt32Array()
		for b in stars:
			if a != b and a.distance_to(b) <= jump_range:
				found.append(b.id)
		near.append(found)
	jumps.resize(stars.size())
	jumps.fill(-1)
	jumps[0] = 0
	var queue: Array[int] = [0]
	while not queue.is_empty():
		var at: int = queue.pop_front()
		for next in near[at]:
			if jumps[next] < 0:
				jumps[next] = jumps[at] + 1
				queue.append(next)
	for a in stars.size():
		for b in near[a]:
			# From the end nearer Sol.
			if jumps[a] < jumps[b] or jumps[a] == jumps[b] and a < b:
				lanes.append([a, b, jumps[a], jumps[a] != jumps[b]])
	# Of the ways with the fewest jumps, by the nearest star.
	var homeward: Array[int] = []
	homeward.resize(stars.size())
	homeward.fill(-1)
	for lane in lanes:
		var known := homeward[lane[1]]
		if lane[3] and (known < 0 or stars[lane[1]].distance_to(stars[lane[0]]) < stars[lane[1]].distance_to(stars[known])):
			homeward[lane[1]] = lane[0]
	into.homeward = homeward
	into.lanes = lanes
	into.jumps = jumps


func _fitted_zoom() -> float:
	return minf(size.x, size.y) * 0.46 / _radius


func _process(delta: float) -> void:
	if _task >= 0 and WorkerThreadPool.is_task_completed(_task):
		_take()
	if not is_visible_in_tree():
		return
	_yaw = wrapf(_yaw + delta * TURN, -PI, PI)
	_age += delta
	_raid(delta)
	queue_redraw()


func _forget_raids() -> void:
	_raided = -1
	_news.clear()
	_alarm_age = INF


# The stars from this one to Sol.
func _way_home(from: int) -> Array[int]:
	var way: Array[int] = [from]
	while _homeward[way[-1]] >= 0:
		way.append(_homeward[way[-1]])
	return way


func _raid(delta: float) -> void:
	if not raids or stars.is_empty():
		return
	_alarm_age += delta
	for courier in _news:
		courier[1] += delta * COURIER_SPEED
		if courier[1] >= courier[0].size() - 1:
			_alarm_age = 0.0
	_news = _news.filter(func(courier: Array) -> bool: return courier[1] < courier[0].size() - 1)
	# A courier sets out as the raid ends, no faster than any other.
	var leaves := RAID_SECONDS - RAID_FADE
	if _raided >= 0 and _raid_age < leaves and _raid_age + delta >= leaves:
		_news.append([_way_home(_raided), 0.0])
	_raid_age += delta
	if _raided >= 0 and _raid_age >= RAID_SECONDS:
		_raided = -1
	_next_raid -= delta
	if _next_raid > 0.0:
		return
	_next_raid = randf_range(RAID_EVERY.x, RAID_EVERY.y)
	# Any star a ship can reach, but Sol, with room around it for the reticle.
	var room := Rect2(Vector2.ZERO, size).grow(-RAID_RADIUS * 2.0)
	var open := stars.filter(func(star: StarSystem) -> bool:
		return _jumps[star.id] > 0 and star.id != _raided and room.has_point(_flat(Vector3(star.x, star.y, star.z))))
	if open.is_empty():
		return
	_raided = open.pick_random().id
	_raid_age = 0.0


func _draw() -> void:
	if stars.is_empty():
		return
	for radius in range(RING_STEP, ceili(_radius) + 1, RING_STEP):
		_draw_ring(Vector3.ZERO, radius, Color(ConsoleTheme.chrome, 0.12), false)
	var places: Array[Vector3] = []
	for star in stars:
		places.append(_project(Vector3(star.x, star.y, star.z)))
	var known := _age * REVEAL_SPEED
	var couriers := _age * COURIER_SPEED
	for lane in _lanes:
		var shown := clampf(known - lane[2], 0.0, 1.0)
		if shown <= 0.0:
			continue
		var from := Vector2(places[lane[0]].x, places[lane[0]].y)
		var to := Vector2(places[lane[1]].x, places[lane[1]].y)
		draw_line(from, from.lerp(to, shown), LANE, 1.0, true)
		var along: float = fposmod(couriers - lane[2], WAVE)
		if lane[3] and couriers >= lane[2] and along < 1.0:
			var at := from.lerp(to, along)
			draw_line(from.lerp(to, maxf(0.0, along - 0.35)), at, Color(ConsoleTheme.FRIENDLY, 0.45), 1.5, true)
			draw_circle(at, 2.0, ConsoleTheme.FRIENDLY, true, -1.0, true)
	for star in stars:
		var at := places[star.id]
		var shown := clampf(known - _jumps[star.id] + 1.0, 0.0, 1.0)
		_draw_star_glow(star.type, Vector2(at.x, at.y), ConsoleTheme.STAR_SIZES[star.type] * at.z, lerpf(0.25, 1.0, shown))
	var sol := Vector2(places[0].x, places[0].y)
	_circle(sol, 13.0, Color(ConsoleTheme.FRIENDLY, 0.8), 1.4)
	_text("Sol", sol + Vector2(18, 5), ConsoleTheme.INK, 12)
	for courier in _news:
		_draw_news(courier, places)
	if _alarm_age < ALARM_SECONDS:
		var left := 1.0 - _alarm_age / ALARM_SECONDS
		var glow := Vector2.ONE * 44.0
		draw_texture_rect(ConsoleTheme.glow(), Rect2(sol - glow, glow * 2.0), false, Color(RAID, left))
		_circle(sol, 13.0, Color(RAID, left), 2.2)
		_circle(sol, lerpf(44.0, 13.0, left), Color(RAID, left * 0.8), 1.6)
	if _raided >= 0:
		_draw_raid(Vector2(places[_raided].x, places[_raided].y))


func _draw_news(courier: Array, places: Array[Vector3]) -> void:
	var leg := int(courier[1])
	var along: float = courier[1] - leg
	var from := places[courier[0][leg]]
	var to := places[courier[0][leg + 1]]
	var start := Vector2(from.x, from.y)
	var end := Vector2(to.x, to.y)
	var at := start.lerp(end, along)
	draw_line(start, end, Color(RAID, 0.35), 1.2, true)
	draw_line(start.lerp(end, maxf(0.0, along - 0.5)), at, Color(RAID, 0.8), 2.0, true)
	var glow := Vector2.ONE * 11.0
	draw_texture_rect(ConsoleTheme.glow(), Rect2(at - glow, glow * 2.0), false, Color(RAID, 0.8))
	draw_circle(at, 2.8, RAID, true, -1.0, true)


func _draw_raid(at: Vector2) -> void:
	var lock := ease(clampf(_raid_age / RAID_LOCK, 0.0, 1.0), 0.3)
	var fade := minf(lock, clampf((RAID_SECONDS - _raid_age) / RAID_FADE, 0.0, 1.0))
	var since := maxf(0.0, _raid_age - RAID_LOCK)
	var beat := 0.5 + 0.5 * cos(since / RAID_PULSE * TAU)
	var glow := Vector2.ONE * RAID_RADIUS * lerpf(1.7, 2.5, beat)
	draw_texture_rect(ConsoleTheme.glow(), Rect2(at - glow, glow * 2.0), false, Color(RAID, fade * lerpf(0.35, 0.8, beat)))
	# A ring runs outward with each beat.
	if since > 0.0:
		var out := fposmod(since / RAID_PULSE, 1.0)
		_circle(at, RAID_RADIUS * lerpf(0.6, 2.3, out), Color(RAID, fade * 0.55 * (1.0 - out)), 1.2)
	# Four arcs turn as they close in, with a tick pointing inward from each.
	var radius := RAID_RADIUS * lerpf(3.2, 1.0 + 0.08 * beat, lock)
	var turn := (1.0 - lock) * PI * 0.75 + since * 0.25
	var color := Color(RAID, fade * lerpf(0.75, 1.0, beat))
	for i in 4:
		var middle := turn + i * PI / 2.0
		draw_arc(at, radius, middle - 0.5, middle + 0.5, 12, color, 1.8, true)
		var way := Vector2.from_angle(middle)
		draw_line(at + way * radius * 0.62, at + way * radius * 1.3, color, 1.4, true)
