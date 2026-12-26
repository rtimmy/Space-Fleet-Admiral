extends SceneTree
## Makes every sound in sound/ from sine waves and noise:
##   godot --headless --path . -s tools/make_sounds.gd
## Import the project afterward.

const RATE := 44100
const HUM_RATE := 22050
const HUM_SECONDS := 64
const TABLE := 8192
## The pad's chords, low to high: A minor 9, F major 7, D minor 9, E minor 7.
const CHORDS := [
	[110.0, 164.81, 246.94, 261.63],
	[87.31, 130.81, 220.0, 329.63],
	[73.42, 110.0, 174.61, 329.63],
	[82.41, 123.47, 196.0, 293.66],
]

var _rng := RandomNumberGenerator.new()


func _initialize() -> void:
	_rng.seed = 11
	_save("click", _click(), 0.35)
	_save("report", _report(), 0.5)
	_save("decision", _decision(), 0.55)
	_save("grave", _grave(), 0.8)
	_save_hum()
	quit()


# A key on a console: a dull tick with a little body.
func _click() -> PackedFloat32Array:
	var out := _silence(0.06)
	for i in out.size():
		var t := i / float(RATE)
		out[i] = sin(TAU * 1450.0 * t) * exp(-t * 260.0) * 0.6 + sin(TAU * 310.0 * t) * exp(-t * 120.0) * 0.5 \
				+ _rng.randf_range(-1.0, 1.0) * exp(-t * 900.0) * 0.35
	return out


# Two soft bells, falling a fourth. News is in.
func _report() -> PackedFloat32Array:
	var out := _silence(1.3)
	_bell(out, 0.0, 783.99, 0.8, 5.0)
	_bell(out, 0.13, 587.33, 1.0, 4.0)
	_echo(out, 0.21, 0.28)
	return out


# Three rising notes with an edge to them, the last held. Something waits for an answer.
func _decision() -> PackedFloat32Array:
	var out := _silence(1.7)
	_horn(out, 0.0, 220.0, 0.16, 0.8)
	_horn(out, 0.17, 293.66, 0.16, 0.9)
	_horn(out, 0.34, 440.0, 0.50, 1.0)
	_echo(out, 0.24, 0.30)
	return out


# A low struck metal swell. Its upper parts carry it on small speakers.
func _grave() -> PackedFloat32Array:
	var out := _silence(3.2)
	var parts := [[55.0, 0.9, 1.0], [82.4, 0.6, 1.1], [110.0, 0.9, 1.2], [164.8, 0.55, 1.5], [233.1, 0.35, 2.0], [329.6, 0.18, 2.6], [466.2, 0.10, 3.6]]
	for part: Array in parts:
		for detune: float in [0.997, 1.003]:
			for i in out.size():
				var t := i / float(RATE)
				out[i] += sin(TAU * part[0] * detune * t) * part[1] * 0.5 * (1.0 - exp(-t * 45.0)) * exp(-t * part[2])
	var rumble := 0.0
	for i in out.size():
		var t := i / float(RATE)
		rumble += (_rng.randf_range(-1.0, 1.0) - rumble) * 0.03
		out[i] += rumble * 2.2 * exp(-t * 2.5)
	return out


func _bell(out: PackedFloat32Array, from: float, pitch: float, loud: float, fade: float) -> void:
	var start := int(from * RATE)
	for i in range(start, out.size()):
		var t := (i - start) / float(RATE)
		out[i] += loud * (1.0 - exp(-t * 400.0)) * (sin(TAU * pitch * t) * exp(-t * fade)
				+ 0.28 * sin(TAU * pitch * 2.0 * t) * exp(-t * fade * 1.9) + 0.10 * sin(TAU * pitch * 3.01 * t) * exp(-t * fade * 3.0))


func _horn(out: PackedFloat32Array, from: float, pitch: float, held: float, loud: float) -> void:
	var start := int(from * RATE)
	for i in range(start, out.size()):
		var t := (i - start) / float(RATE)
		var level := (1.0 - exp(-t * 180.0)) * exp(-maxf(0.0, t - held) * 14.0)
		out[i] += loud * level * (sin(TAU * pitch * t) + 0.33 * sin(TAU * pitch * 3.0 * t) + 0.12 * sin(TAU * pitch * 5.0 * t))


func _echo(out: PackedFloat32Array, after: float, share: float) -> void:
	var gap := int(after * RATE)
	for i in range(gap, out.size()):
		out[i] += out[i - gap] * share


# The background: a synth pad that drifts between four chords, in stereo. The notes of a chord come
# in one after another and fade across the next, while each one slowly opens and closes. Every wave
# and swell runs a whole number of times, so the end meets the beginning.
func _save_hum() -> void:
	var count := HUM_RATE * HUM_SECONDS
	var dull := _wave_table(3, 2.0)
	var bright := _wave_table(9, 1.15)
	var span := count / CHORDS.size()
	var sides: Array[PackedFloat32Array] = []
	for side in 2:
		var out := PackedFloat32Array()
		out.resize(count)
		sides.append(out)
	for c in CHORDS.size():
		for n in CHORDS[c].size():
			var from: int = c * span + n * span / 8
			var opens := _rng.randi_range(3, 7)
			var shift := _rng.randf() * TAU
			var loud: float = [1.0, 0.75, 0.55, 0.42][n]
			for side in 2:
				# Two strings a little apart, and differently so in each ear, make it shimmer.
				for detune: float in [-0.0021 - side * 0.0007, 0.0017 + side * 0.0009]:
					var turns := roundi(CHORDS[c][n] * (1.0 + detune) * HUM_SECONDS)
					_add_string(sides[side], from, span * 2, turns, loud, dull, bright, opens, shift + side * 0.9)
	for side in 2:
		var drone := roundi((55.0 + side * 0.06) * HUM_SECONDS)
		var out := sides[side]
		for i in count:
			out[i] += 0.7 * sin(TAU * fmod(float(drone) * i / count, 1.0)) * (0.75 + 0.25 * sin(TAU * 3.0 * i / count + side))
	var both := PackedFloat32Array()
	both.resize(count * 2)
	for i in count:
		both[i * 2] = sides[0][i]
		both[i * 2 + 1] = sides[1][i]
	_save("hum", both, 0.45, HUM_RATE, true)


# Adds one note that swells and fades over `length` samples, going round past the end.
func _add_string(out: PackedFloat32Array, from: int, length: int, turns: int, loud: float,
		dull: PackedFloat32Array, bright: PackedFloat32Array, opens: int, shift: float) -> void:
	var count := out.size()
	var step := float(turns) * TABLE / count
	var level := 0.0
	var open := 0.0
	for k in length:
		var i := (from + k) % count
		if k % 32 == 0:
			level = loud * sin(PI * k / length)
			open = 0.5 + 0.5 * sin(TAU * opens * i / count + shift)
		var at := int(step * i) % TABLE
		out[i] += level * lerpf(dull[at], bright[at], open)


# One turn of a wave with this many overtones, each weaker than the last.
func _wave_table(overtones: int, falloff: float) -> PackedFloat32Array:
	var out := PackedFloat32Array()
	out.resize(TABLE)
	for h in range(1, overtones + 1):
		for i in TABLE:
			out[i] += sin(TAU * h * i / TABLE) / pow(h, falloff)
	return out


func _silence(seconds: float) -> PackedFloat32Array:
	var out := PackedFloat32Array()
	out.resize(int(seconds * RATE))
	return out


func _save(its_name: String, samples: PackedFloat32Array, peak: float, rate := RATE, stereo := false) -> void:
	var most := 0.0
	for s in samples:
		most = maxf(most, absf(s))
	var data := PackedByteArray()
	data.resize(samples.size() * 2)
	# The last hundredth of a second fades, so that a sound never ends with a tick. The pad doesn't end.
	var tail := 0 if stereo else rate / 100
	for i in samples.size():
		var level := samples[i] / most * peak
		if samples.size() - i < tail:
			level *= (samples.size() - i) / float(tail)
		data.encode_s16(i * 2, roundi(level * 32767.0))
	var wave := AudioStreamWAV.new()
	wave.format = AudioStreamWAV.FORMAT_16_BITS
	wave.mix_rate = rate
	wave.stereo = stereo
	wave.data = data
	wave.save_to_wav("res://sound/%s.wav" % its_name)
