extends SceneTree
## Makes every sound in sound/ from sine waves and noise:
##   godot --headless --path . -s tools/make_sounds.gd
## Import the project afterward.

const RATE := 44100
const HUM_RATE := 22050
const HUM_SECONDS := 24

var _rng := RandomNumberGenerator.new()


func _initialize() -> void:
	_rng.seed = 11
	_save("click", _click(), 0.35)
	_save("report", _report(), 0.5)
	_save("decision", _decision(), 0.45)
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
	_horn(out, 0.0, 440.0, 0.16, 0.8)
	_horn(out, 0.17, 587.33, 0.16, 0.9)
	_horn(out, 0.34, 880.0, 0.50, 1.0)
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


# The hum of a command center, in stereo. Every wave in it runs a whole number of times, and the
# noise is filtered round and round, so the end meets the beginning.
func _save_hum() -> void:
	var count := HUM_RATE * HUM_SECONDS
	var sides: Array[PackedFloat32Array] = []
	for side in 2:
		var out := PackedFloat32Array()
		out.resize(count)
		for tone: Array in [[55.0, 0.50, 1], [82.5, 0.28, 2], [110.0, 0.30, 3], [165.0, 0.13, 2], [220.0, 0.07, 5], [331.0, 0.025, 7]]:
			var turns: float = roundf((tone[0] + (side * 2 - 1) * 0.0834) * HUM_SECONDS)
			var swell: float = TAU * tone[2] / count
			var shift := _rng.randf() * TAU
			for i in count:
				out[i] += tone[1] * sin(TAU * fmod(turns * i / count, 1.0)) * (0.72 + 0.28 * sin(swell * i + shift))
		var noise := PackedFloat32Array()
		noise.resize(count)
		for i in count:
			noise[i] = _rng.randf_range(-1.0, 1.0)
		var low := 0.0
		var lower := 0.0
		for lap in 2:
			for i in count:
				low += (noise[i] - low) * 0.06
				lower += (low - lower) * 0.06
				if lap == 1:
					out[i] += lower * 2.4 * (0.8 + 0.2 * sin(TAU * 2.0 * i / count + side))
		sides.append(out)
	var both := PackedFloat32Array()
	both.resize(count * 2)
	for i in count:
		both[i * 2] = sides[0][i]
		both[i * 2 + 1] = sides[1][i]
	_save("hum", both, 0.5, HUM_RATE, true)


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
	# The last hundredth of a second fades, so that a sound never ends with a tick. The hum doesn't end.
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
