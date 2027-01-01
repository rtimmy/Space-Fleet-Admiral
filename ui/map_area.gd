class_name MapArea
extends Control
## Holds the sector and system maps and moves between them.

signal star_picked(star_id: int)
## The selected ship is to go to a star.
signal star_ordered(star_id: int)
signal body_picked(body: SystemBody)
## The player switched between the sector map and a system.
signal view_changed

const OPEN_SECONDS := 0.45
const SECTOR_HINT := "Drag to rotate · Shift-drag to pan · Wheel to zoom · Double-click a star to open it · Right-click a star to send the ship there\n"
const KEY_HINT := "%s to pause · %s, %s and %s for speed · %s for the next idle ship · %s to find anything by name · %s for the mandates · %s for the inbox · %s to save · %s to load"
const SYSTEM_HINT := "Orbits are not to scale · Click a planet for details · Zoom out or press %s for the sector map"

var in_system := false

# 0 shows the sector map, 1 shows the system.
var _opening := 0.0
var _opened_from := Vector2.ZERO
var _tween: Tween
var _sky := SpaceSky.new()

@onready var _sector: StarMap = %Map
@onready var _system: SystemMap = %SystemMap
@onready var _back: Button = %Back
@onready var _title: Label = %SystemTitle
@onready var _hint: Label = %Hint


func _ready() -> void:
	clip_contents = true
	add_child(_sky)
	move_child(_sky, 0)
	_sector.star_picked.connect(star_picked.emit)
	_sector.star_ordered.connect(star_ordered.emit)
	_sector.star_opened.connect(enter_system)
	_system.body_picked.connect(body_picked.emit)
	_system.left.connect(_zoom_out_of_system)
	_back.pressed.connect(leave_system)
	%ZoomIn.pressed.connect(func() -> void: _active_map().zoom_by(1.25))
	%ZoomOut.pressed.connect(func() -> void: _active_map().zoom_by(1.0 / 1.25))
	_set_opening(0.0)


# The sky faces the way the open map does, and swings from one to the other as they change.
func _process(_delta: float) -> void:
	_sky.look(lerp_angle(_sector._yaw, _system._yaw, _opening), lerpf(_sector._pitch, _system._pitch, _opening))


## What the mouse and keys do here.
func show_hint() -> void:
	var keys: Array[String] = []
	for action: KeyBindings.Action in KeyBindings.Action.values():
		keys.append(KeyBindings.label(action))
	_hint.text = SYSTEM_HINT % keys[KeyBindings.Action.BACK] if in_system else SECTOR_HINT + KEY_HINT % keys.slice(0, KeyBindings.Action.BACK)


## Keeps both maps as they are while a screen changes the interface's scale over them.
func hold(on: bool) -> void:
	if on == _sector.held:
		return
	for map: MapView in [_sector, _system]:
		map.held = on
		if not on:
			# The window may have changed meanwhile. First the panels have to take their places.
			map._keep_view.call_deferred()


func show_sim(sim: Simulation) -> void:
	_sector.sim = sim
	_sky.hang(sim.seed_value)
	_system.sim = sim
	_system.star = null
	_sector.fit()
	in_system = false
	if _tween:
		_tween.kill()
	_set_opening(0.0)


## What the maps show, for a saved game.
func view() -> Dictionary:
	return {"in_system": in_system, "sector": _sector.camera(), "system": _system.camera()}


## Goes back to what view() gave, with a star selected, or -1.
func set_view(to: Dictionary, star_id: int) -> void:
	_sector.set_camera(to.get("sector"))
	if to.get("in_system") is bool and to.in_system and star_id >= 0:
		in_system = true
		var star := _sector.sim.stars[star_id]
		_system.open(star)
		_system.set_camera(to.get("system"))
		_opened_from = _sector.star_position(star)
		_title.text = star.full_name()
		_set_opening(1.0)


## Brings a star into view on the sector map.
func show_star(star_id: int) -> void:
	_sector.show_star(star_id)


func select(star_id: int, ship_id: int, body: SystemBody, route_start: int) -> void:
	_sector.selected_star = star_id
	_sector.route_start = route_start
	for map: MapView in [_sector, _system]:
		map.selected_ship = ship_id
	_system.selected_body = body


func set_show_coverage(on: bool) -> void:
	_sector.show_coverage = on


func set_show_truth(on: bool) -> void:
	_sector.show_truth = on
	_system.show_truth = on


func refresh() -> void:
	_sector.queue_redraw()
	_system.queue_redraw()


func enter_system(star_id: int) -> void:
	if in_system:
		return
	in_system = true
	var star := _sector.sim.stars[star_id]
	star_picked.emit(star_id)
	_system.open(star)
	_opened_from = _sector.star_position(star)
	_title.text = star.full_name()
	_animate(1.0)
	view_changed.emit()


## Finds a ship on the sector map and points it out. If it is in the system now open, it is
## already in view.
func focus_ship(ship: Ship) -> void:
	if in_system:
		var state := _sector.sim.last_known(ship).state
		if not state.is_jumping() and state.star == _system.star.id:
			_system.point_out(ship)
			return
		leave_system()
	_sector.focus_ship(ship)
	_sector.point_out(ship)


## Brings a star into view on the sector map and points it out, without zooming in.
func point_out_star(id: int) -> void:
	_sector.show_star(id)
	_sector.point_out(_sector.sim.stars[id])


## Finds a star on the sector map and points it out.
func focus_star(id: int) -> void:
	leave_system()
	_sector.focus_star(id)
	_sector.point_out(_sector.sim.stars[id])


func leave_system() -> void:
	if not in_system:
		return
	in_system = false
	body_picked.emit(null)
	_opened_from = _sector.star_position(_system.star)
	_animate(0.0)
	view_changed.emit()


# Zooming out goes on from close to the star, however wide the sector map was when the system was
# opened. The back button and Esc return to that earlier view instead.
func _zoom_out_of_system() -> void:
	_sector.close_in_on(_system.star.id)
	leave_system()


func _active_map() -> MapView:
	return _system if in_system else _sector


func _animate(target: float) -> void:
	if _tween:
		_tween.kill()
	_tween = create_tween().set_ease(Tween.EASE_IN_OUT).set_trans(Tween.TRANS_CUBIC)
	_tween.tween_method(_set_opening, _opening, target, OPEN_SECONDS)


# The sector map grows around the star and fades while the system opens out of it.
func _set_opening(amount: float) -> void:
	_opening = amount
	_sector.pivot_offset = _opened_from
	_sector.scale = Vector2.ONE * lerpf(1.0, 2.5, amount)
	_sector.modulate.a = 1.0 - amount
	_sector.visible = amount < 1.0
	_system.zoom_scale = lerpf(0.1, 1.0, amount)
	_system.center_shift = (_opened_from - _system.size / 2.0) * (1.0 - amount)
	_system.modulate.a = amount
	_system.visible = amount > 0.0
	_system.queue_redraw()
	_sector.mouse_filter = MOUSE_FILTER_IGNORE if in_system else MOUSE_FILTER_STOP
	_system.mouse_filter = MOUSE_FILTER_STOP if in_system else MOUSE_FILTER_IGNORE
	_back.visible = in_system
	_title.visible = in_system
	show_hint()
