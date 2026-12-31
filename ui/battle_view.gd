class_name BattleView
extends Control
## Plays a battle back from its list of events: our frigates on the left, the raiders on
## the right, and the gap between them showing the range.

signal finished

## Played slowly enough to give a sense of the distances. The approach, the moves between
## ranges and the shots at long range take longest.
const APPROACH_SECONDS := 4.0
const ROUND_SECONDS := 5.0
const SHOT_SPACING := 0.6
## How long a shot takes to cross the gap: torpedoes are slow, railgun slugs nearly
## instant close in.
const TORPEDO_SECONDS := 2.6
const RAILGUN_SECONDS: Array[float] = [0.25, 0.7]
const PDC_SECONDS := 0.4
## How far along its path point defense catches a torpedo.
const STOPPED_AT := 0.78
const MOVE_SECONDS := 3.0
const HIT_SECONDS := 0.9
const LEAVE_SECONDS := 4.0
## Space between the two lines at close, medium and long range, as a share of the width.
const GAPS: Array[float] = [0.24, 0.42, 0.62]
const SHIP_SIZE := 15.0

var battle: Battle
var speed := 1.0
var playing := false
var time := 0.0
var duration := 0.0

# When each event happens, in seconds.
var _times: Array[float] = []
# How long each event's shot is in flight.
var _flights: Array[float] = []


func _init() -> void:
	custom_minimum_size = Vector2(760, 330)
	clip_contents = true


func show_battle(p_battle: Battle) -> void:
	battle = p_battle
	time = 0.0
	playing = false
	_schedule()
	queue_redraw()


func play() -> void:
	if time >= duration:
		time = 0.0
	playing = true


func skip_to_end() -> void:
	time = duration
	playing = false
	queue_redraw()


func is_over() -> bool:
	return time >= duration


## For example "Round 3 · Medium range".
func caption() -> String:
	if is_over():
		return "The battle is over"
	var distance := 2
	var round_number := 0
	for i in _times.size():
		if _times[i] <= time:
			round_number = maxi(round_number, battle.events[i].round_number)
			if battle.events[i].act == Battle.Act.RANGE:
				distance = battle.events[i].distance
	if round_number == 0:
		return "Closing in"
	return "Round %d · %s · %s" % [round_number, Battle.RANGE_NAMES[distance],
			"point defense and railguns" if distance == 0 else Battle.WEAPON_NAMES[distance]]


func _process(delta: float) -> void:
	if not playing or not is_visible_in_tree():
		return
	time += delta * speed
	if time >= duration:
		skip_to_end()
		finished.emit()
	queue_redraw()


# Shots of a round follow each other, and their effects show once they land.
func _schedule() -> void:
	_times.clear()
	_flights.clear()
	var start := APPROACH_SECONDS
	var at := start
	# When the last shot so far lands.
	var landed := 0.0
	var distance := 2
	var round_number := 0
	for event in battle.events:
		var flight := 0.0
		if event.round_number != round_number:
			round_number = event.round_number
			start = maxf(start + ROUND_SECONDS, maxf(at, landed) + 1.2) if round_number > 1 else start
			at = start
		match event.act:
			Battle.Act.RANGE:
				distance = event.distance
				_times.append(at if round_number else 0.0)
				at += MOVE_SECONDS if round_number else 0.0
			Battle.Act.HIT, Battle.Act.MISS:
				flight = _flight(event)
				_times.append(at)
				landed = maxf(landed, at + flight)
				at += SHOT_SPACING
			_:
				at = maxf(at + 0.45, landed + 0.3)
				_times.append(at)
		_flights.append(flight)
	duration = maxf(at, landed + HIT_SECONDS) + LEAVE_SECONDS


static func _flight(event: Battle.Event) -> float:
	match event.weapon:
		Battle.Weapon.TORPEDO:
			return TORPEDO_SECONDS * (STOPPED_AT if event.stopped_by else 1.0)
		Battle.Weapon.PDC:
			return PDC_SECONDS
	return RAILGUN_SECONDS[mini(event.distance, 1)]


# ---------- Where things are ----------

func _gap() -> float:
	# They come in from beyond long range.
	var gap := lerpf(GAPS[2] + 0.3, GAPS[2] + 0.1, smoothstep(0.0, APPROACH_SECONDS, time))
	for i in _times.size():
		if battle.events[i].act == Battle.Act.RANGE:
			var share := clampf((time - _times[i]) / MOVE_SECONDS, 0.0, 1.0)
			gap = lerpf(gap, GAPS[battle.events[i].distance], smoothstep(0.0, 1.0, share))
	return gap


# The last change of range so far, while its round lasts, or null.
func _last_move() -> Battle.Event:
	var result: Battle.Event
	for i in _times.size():
		if _times[i] > time:
			break
		var event := battle.events[i]
		if event.act == Battle.Act.RANGE and event.round_number > 0:
			result = event
		elif result and event.round_number != result.round_number:
			result = null
	return result if not is_over() else null


func _place(unit: Battle.Unit) -> Vector2:
	var line := battle.units.filter(func(u: Battle.Unit) -> bool: return u.ours == unit.ours)
	var index := line.find(unit)
	var side := -1.0 if unit.ours else 1.0
	var spacing := minf(84.0, (size.y - 70.0) / line.size())
	var at := Vector2(size.x * (0.5 + side * _gap() / 2.0), size.y / 2.0 + (index - (line.size() - 1) / 2.0) * spacing)
	# Nobody flies in a perfect line.
	at += Vector2(side * 12.0 * (index % 2), sin(time * 0.8 + index * 2.1) * 4.0)
	var left := _moment(unit, Battle.Act.LEAVE)
	if left <= time:
		at.x += side * pow(time - left, 1.6) * 70.0
	return at


# When something happened to a unit, or INF.
func _moment(unit: Battle.Unit, act: Battle.Act) -> float:
	for i in _times.size():
		if battle.events[i].unit == unit and battle.events[i].act == act:
			return _times[i]
	return INF


func _hull(unit: Battle.Unit) -> float:
	var hull := unit.before
	for i in _times.size():
		var event := battle.events[i]
		if event.act == Battle.Act.HIT and event.target == unit and _times[i] + _flights[i] <= time:
			hull -= event.damage
	return maxf(0.0, hull)


# ---------- Drawing ----------

func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), ConsoleTheme.LOG_BACKGROUND)
	if battle == null:
		return
	var move := _last_move()
	if move:
		draw_string(ConsoleTheme.mono, Vector2(0, 22), Battle.range_text(move), HORIZONTAL_ALIGNMENT_CENTER, size.x, 13,
				(ConsoleTheme.FRIENDLY if move.by_us else ConsoleTheme.HOSTILE).lightened(0.3))
	for i in range(1, 8):
		var x := size.x * i / 8.0
		draw_line(Vector2(x, 0), Vector2(x, size.y), Color(ConsoleTheme.LINE, 0.35), 1.0)
	var center := ConsoleTheme.STAR_COLORS[battle.star.type] as Color
	draw_texture_rect(ConsoleTheme.glow(), Rect2(size * Vector2(0.5, 1.0) - Vector2(150, 70), Vector2(300, 140)),
			false, Color(center, 0.12))
	for unit in battle.units:
		_draw_unit(unit)
	for i in _times.size():
		var event := battle.events[i]
		if event.act in [Battle.Act.HIT, Battle.Act.MISS]:
			_draw_shot(event, time - _times[i], _flights[i])


func _draw_unit(unit: Battle.Unit) -> void:
	var at := _place(unit)
	var color := ConsoleTheme.FRIENDLY if unit.ours else ConsoleTheme.HOSTILE
	var destroyed := time - _moment(unit, Battle.Act.DESTROYED)
	if destroyed >= 0.0:
		_draw_explosion(at, destroyed, color)
		if unit.ours:
			_write(unit.name + " · lost", at + Vector2(0, 26), Color(ConsoleTheme.HOSTILE, 0.8))
		return
	var crippled := _moment(unit, Battle.Act.DISABLED) <= time
	if crippled:
		color = color.darkened(0.45)
	var facing := 1.0 if unit.ours else -1.0
	if _moment(unit, Battle.Act.LEAVE) <= time:
		facing = -facing
	draw_set_transform(at, 0.5 if crippled else 0.0, Vector2(facing, 1.0))
	var outline: PackedVector2Array
	if unit.ours:
		outline = [Vector2(1.5, 0), Vector2(0.4, -0.45), Vector2(-0.9, -0.55), Vector2(-1.2, -0.25),
				Vector2(-1.2, 0.25), Vector2(-0.9, 0.55), Vector2(0.4, 0.45), Vector2(1.5, 0)]
	else:
		outline = [Vector2(1.1, 0), Vector2(-0.5, -0.8), Vector2(-0.2, 0), Vector2(-0.5, 0.8), Vector2(1.1, 0)]
	for i in outline.size():
		outline[i] *= SHIP_SIZE * (0.7 if unit.corvette else 1.0)
	draw_colored_polygon(outline.slice(0, -1), Color(color, 0.15))
	draw_polyline(outline, color, 1.5, true)
	if not crippled:
		var stern := -1.2 if unit.ours else -0.3
		draw_line(Vector2(stern, 0) * SHIP_SIZE, Vector2(stern - 0.6 - 0.2 * sin(time * 20.0), 0) * SHIP_SIZE, Color(color, 0.7), 2.0, true)
	draw_set_transform(Vector2.ZERO)

	var bar := Rect2(at + Vector2(-22, 16), Vector2(44, 4))
	draw_rect(bar, Color(ConsoleTheme.LINE, 0.8))
	var share := _hull(unit) / unit.full
	draw_rect(Rect2(bar.position, Vector2(bar.size.x * share, bar.size.y)),
			ConsoleTheme.SURVEYED if share > 0.6 else ConsoleTheme.STALE if share > 0.3 else ConsoleTheme.HOSTILE)
	var label := unit.name + (" · crippled" if crippled else "")
	for i in _times.size():
		var event := battle.events[i]
		if event.target == unit and event.system != Battle.System.NONE and _times[i] + _flights[i] <= time:
			label += " · " + ("drive hit" if event.system == Battle.System.DRIVE else "no PDC")
	_write(label, at + Vector2(0, 33), Color(color.lightened(0.3), 0.9))


func _draw_shot(event: Battle.Event, age: float, flight: float) -> void:
	if age < 0.0 or age > flight * 1.5 + HIT_SECONDS:
		return
	var from := _place(event.unit)
	var to := _place(event.target)
	var missed := event.act == Battle.Act.MISS
	var color := Color("9feeff") if event.unit.ours else Color("ff9a7a")
	match event.weapon:
		Battle.Weapon.TORPEDO:
			_draw_torpedo(event, age, flight, from, to, color)
			return
		Battle.Weapon.PDC:
			if missed:
				to += Vector2(0, -26 if event.unit.ours else 22)
			var head := age / flight
			if head < 1.0:
				for i in 4:
					var at := head - i * 0.09
					if at > 0.0:
						draw_line(from.lerp(to, at), from.lerp(to, at + 0.03), Color(color, 0.85), 1.5, true)
				return
		_:
			# A slug that hits passes through the target and out the other side.
			if missed:
				to += Vector2(0, -34 if event.unit.ours else 30)
			var head := age / flight
			var reach := 1.5 if missed else 1.35
			if head < reach:
				draw_line(from.lerp(to, maxf(0.0, head - 0.25)), from.lerp(to, head), Color(color, 0.95), 1.5, true)
	if not missed and age >= flight:
		_draw_impact(event, age - flight, to, color)


# A torpedo arcs across the gap. Point defense may catch it on the way in.
func _draw_torpedo(event: Battle.Event, age: float, flight: float, from: Vector2, to: Vector2, color: Color) -> void:
	var stopped := event.stopped_by != null
	var path := func(share: float) -> Vector2:
		var bend := (1.0 if event.unit.ours else -1.0) * 40.0 * sin(share * PI) * (1.0 if event.target.ours else -1.0)
		return from.lerp(to, share) + Vector2(0, bend)
	var share := minf(1.0, age / TORPEDO_SECONDS)
	if age < flight:
		for i in 6:
			var back := maxf(0.0, share - i * 0.025)
			draw_circle(path.call(back), 2.2 - i * 0.3, Color(color, 0.9 - i * 0.14))
		# Point defense opens up as it comes in.
		if stopped and age > flight - 0.6:
			var guns := _place(event.stopped_by)
			var head: Vector2 = path.call(share)
			for i in 3:
				var at := fmod(age * 3.0 + i * 0.33, 1.0)
				draw_line(guns.lerp(head, at), guns.lerp(head, minf(1.0, at + 0.06)), Color(Color("ffe9a8"), 0.8), 1.2, true)
		return
	if stopped:
		var burst := (age - flight) / 0.5
		if burst < 1.0:
			draw_arc(path.call(STOPPED_AT), 3.0 + burst * 9.0, 0.0, TAU, 16, Color(Color("ffe9a8"), 1.0 - burst), 1.2, true)
		return
	_draw_impact(event, age - flight, to, color)


func _draw_impact(event: Battle.Event, age: float, at: Vector2, color: Color) -> void:
	var ring := age / HIT_SECONDS
	if ring >= 1.0:
		return
	var size := 16.0 if event.weapon == Battle.Weapon.PDC else 22.0 if not event.critical else 34.0
	draw_arc(at, 5.0 + ring * size, 0.0, TAU, 24, Color(color, 1.0 - ring), 1.5, true)
	var label := "−%s" % String.num(event.damage, 1).trim_suffix(".0")
	if event.system != Battle.System.NONE:
		label += " " + ("DRIVE HIT" if event.system == Battle.System.DRIVE else "PDC DOWN")
	_write(label, at + Vector2(0, -20.0 - ring * 10.0), Color(Color.WHITE, 1.0 - ring))


func _draw_explosion(at: Vector2, age: float, color: Color) -> void:
	for i in 3:
		var share := clampf((age - i * 0.25) / 2.0, 0.0, 1.0)
		if share > 0.0 and share < 1.0:
			draw_arc(at, share * (34.0 + i * 12.0), 0.0, TAU, 32, Color(color.lightened(0.3), 1.0 - share), 2.0, true)
	# Debris that never quite goes away.
	for i in 9:
		var direction := Vector2.from_angle(i * 2.4)
		var far := direction * (8.0 + minf(age, 3.0) * (6.0 + i % 4 * 4.0))
		draw_line(at + far, at + far + direction.rotated(age + i) * 4.0, Color(color, 0.55), 1.2, true)


func _write(text: String, at: Vector2, color: Color) -> void:
	draw_string(ConsoleTheme.mono, at - Vector2(90, 0), text, HORIZONTAL_ALIGNMENT_CENTER, 180, 11, color)
