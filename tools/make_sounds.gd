extends SceneTree
## Draws every sound effect from scratch into res://audio. Run it and then import.

const RATE := 44100
const PEAK := 0.8

var track := PackedFloat32Array()


func _initialize() -> void:
	seed(7)
	DirAccess.make_dir_recursive_absolute("res://audio")
	fights()
	weapons()
	matter()
	ice()
	liquids()
	abilities()
	steps()
	interface()
	quit()


func fights() -> void:
	begin(0.28)
	tone(190, 55, 0.07, 1.0)
	noise(1800, 500, 0.03, 0.9, 0.9)
	noise(5000, 3000, 0.012, 0.4, 0.8)
	save("hit")
	begin(0.4)
	noise(700, 250, 0.08, 0.7, 0.8)
	tone(420, 90, 0.09, 0.8, 0.0, "triangle")
	tone(210, 60, 0.12, 0.5, 0.05)
	save("hurt")
	begin(1.0)
	for i in 4:
		tone([392, 330, 262, 165][i], [380, 318, 250, 110][i], 0.16, 0.7, i * 0.16, "triangle")
	save("faint")
	begin(0.5)
	tone(520, 70, 0.13, 0.7, 0.0, "triangle")
	noise(2400, 300, 0.09, 0.8, 0.8)
	pings(8, 600, 1600, 0.03, 0.25, 0.05, 0.3)
	save("enemy_die")
	begin(0.5)
	for i in 3:
		tone(1500 + i * 260, 1450 + i * 260, 0.07, 0.4, i * 0.08)
	save("stun")
	begin(0.2)
	tone(150, 330, 0.06, 0.7, 0.0, "sine", 0.02)
	noise(500, 900, 0.04, 0.3, 1.0, 0.0, 0.01)
	save("hop")
	begin(0.22)
	tone(700, 220, 0.04, 0.7)
	noise(2200, 900, 0.03, 0.6, 1.0)
	save("spit")
	begin(0.5)
	noise(400, 2200, 0.16, 0.8, 0.7, 0.0, 0.08)
	tone(120, 260, 0.14, 0.4, 0.0, "triangle", 0.05)
	save("dash")
	begin(0.6)
	for i in 6:
		noise(randf_range(600, 1200), 400, 0.03, 0.6, 0.9, i * 0.07, 0.008)
	save("dig")
	begin(0.9)
	tone(95, 32, 0.24, 1.0)
	noise(500, 90, 0.17, 1.0, 0.6)
	pings(12, 180, 600, 0.04, 0.2, 0.08, 0.5)
	save("quake")
	begin(0.7)
	tone(240, 40, 0.15, 0.9)
	noise(3200, 200, 0.16, 0.8, 0.6)
	tone(900, 120, 0.12, 0.3, 0.0, "square")
	save("boom")
	begin(0.12)
	tone(620, 200, 0.022, 0.8)
	noise(2600, 1200, 0.015, 0.5, 0.9)
	save("pop")


func weapons() -> void:
	for look: Array in [["swing", 900, 3600, 0.2], ["swing_light", 700, 2200, 0.15], ["swing_heavy", 300, 1300, 0.36]]:
		begin(look[3] + 0.12)
		noise(look[1], look[2], look[3] * 0.3, 1.0, 1.6, 0.0, look[3] * 0.35)
		save(look[0])
	begin(0.4)
	tone(150, 330, 0.12, 0.6, 0.0, "saw", 0.05)
	tone(153, 338, 0.12, 0.6, 0.0, "saw", 0.05)
	noise(1500, 4200, 0.07, 0.35, 1.4, 0.0, 0.05)
	save("laser_swing")
	begin(0.35)
	tone(1900, 260, 0.08, 0.6, 0.0, "triangle")
	tone(1300, 180, 0.08, 0.4, 0.0, "square")
	save("laser")
	begin(0.6)
	tone(130, 420, 0.16, 0.7, 0.0, "triangle", 0.06)
	tone(137, 450, 0.16, 0.6, 0.0, "triangle", 0.06)
	pings(8, 1200, 2600, 0.05, 0.12, 0.0, 0.3)
	save("plasma")
	begin(0.55)
	noise(6000, 2500, 0.1, 0.6, 1.0)
	tone(2400, 300, 0.11, 0.5, 0.0, "saw")
	noise(1000, 300, 0.08, 0.6, 0.8, 0.12)
	save("laser_cut")
	begin(0.8)
	bell([1240, 1987, 3110, 4420, 5630], 0.2, 0.7)
	noise(5000, 3000, 0.012, 0.8, 0.8)
	save("block_metal")
	begin(0.3)
	bell([230, 415, 690], 0.05, 0.9)
	noise(1300, 600, 0.018, 0.7, 0.9)
	save("block_wood")
	begin(0.5)
	tone(880, 1320, 0.12, 0.6)
	tone(1323, 1980, 0.1, 0.4)
	noise(3500, 6000, 0.07, 0.25, 1.4)
	save("block_energy")


func matter() -> void:
	begin(0.3)
	bell([165, 290, 505, 820], 0.05, 1.0)
	noise(1100, 500, 0.02, 0.8, 0.9)
	save("crate_wood")
	begin(0.4)
	tone(120, 60, 0.06, 0.9)
	noise(800, 260, 0.06, 1.0, 0.7)
	noise(2600, 1500, 0.012, 0.5, 0.9)
	save("crate_stone")
	begin(0.9)
	bell([310, 742, 1295, 2080, 3170], 0.2, 0.8)
	noise(2600, 1200, 0.015, 0.7, 0.9)
	save("crate_metal")
	begin(0.6)
	for i in 5:
		noise(randf_range(1200, 2800), 700, 0.014, 0.9, 0.9, i * randf_range(0.015, 0.03), 0.001)
	bell([240, 430, 760], 0.05, 0.7)
	pings(8, 500, 1300, 0.025, 0.3, 0.1, 0.35)
	save("wood_break")
	begin(0.6)
	for i in 7:
		noise(randf_range(2500, 5000), 2200, 0.035, 0.5, 0.7, i * 0.05, 0.015)
	save("leaves")
	begin(0.22)
	noise(3500, 6500, 0.03, 0.8, 0.9, 0.0, 0.01)
	noise(2500, 5000, 0.03, 0.5, 0.9, 0.05, 0.01)
	save("grass")


func ice() -> void:
	begin(0.4)
	bell([1730, 2890, 4310, 6120], 0.06, 0.7)
	noise(5200, 3000, 0.018, 0.9, 0.7)
	tone(300, 130, 0.03, 0.5)
	save("crate_ice")
	begin(0.35)
	noise(4200, 2600, 0.02, 0.9, 0.7)
	bell([2210, 3480, 5270], 0.05, 0.6)
	tone(170, 60, 0.06, 0.8)
	pings(5, 2600, 5600, 0.03, 0.25, 0.03, 0.15)
	save("ice_hit")
	begin(0.9)
	noise(4500, 1800, 0.05, 1.0, 0.6)
	tone(240, 80, 0.05, 0.6)
	pings(30, 1900, 7000, 0.05, 0.35, 0.0, 0.55)
	save("ice_break")
	# Water stiffening: a rising breath, small cracks that come faster and a glassy end.
	begin(1.7)
	noise(900, 6500, 0.5, 0.45, 1.2, 0.0, 0.5)
	for i in 34:
		var at := 1.0 * sqrt(i / 34.0)
		noise(randf_range(2500, 6500), 2400, 0.008, randf_range(0.2, 0.7), 1.0, at, 0.0005)
	pings(26, 1800, 5200, 0.09, 0.2, 0.2, 0.9)
	bell([1568, 2349, 3136, 4699], 0.22, 0.45, 0.95)
	save("freeze")
	begin(0.2)
	noise(3800, 2200, 0.022, 0.8, 0.8, 0.0, 0.004)
	pings(3, 2400, 4200, 0.015, 0.25, 0.0, 0.05)
	save("step_ice")


func liquids() -> void:
	begin(0.8)
	noise(700, 2600, 0.13, 1.0, 0.6, 0.0, 0.015)
	noise(400, 150, 0.08, 0.8, 0.8)
	for i in 9:
		var pitch := randf_range(350, 900)
		tone(pitch, pitch * 1.7, 0.025, 0.25, randf_range(0.08, 0.5), "sine", 0.006)
	save("splash")
	begin(1.2)
	noise(6000, 2600, 0.3, 0.8, 0.7, 0.0, 0.02)
	noise(300, 120, 0.12, 0.8, 0.8)
	for i in 24:
		noise(randf_range(2500, 6000), 3000, 0.006, 0.5, 1.0, randf_range(0.05, 0.9), 0.0005)
	save("sizzle")
	begin(1.4)
	noise(2200, 6500, 0.38, 0.9, 0.6, 0.0, 0.18)
	noise(900, 2200, 0.3, 0.3, 0.9, 0.0, 0.1)
	save("steam")


func abilities() -> void:
	begin(0.7)
	for i in 4:
		tone([523, 784, 1047, 1568][i], [523, 784, 1047, 1568][i], 0.14, 0.4, i * 0.045)
	noise(3000, 7000, 0.1, 0.12, 1.4, 0.0, 0.08)
	save("touch")
	begin(0.35)
	tone(784, 784, 0.07, 0.6)
	tone(523, 523, 0.09, 0.6, 0.07)
	save("touch_end")
	begin(0.5)
	tone(440, 1175, 0.1, 0.6, 0.0, "triangle", 0.02)
	pings(9, 1500, 3800, 0.06, 0.2, 0.05, 0.25)
	save("change")
	begin(0.14)
	noise(3200, 1800, 0.006, 0.9, 0.9)
	tone(900, 500, 0.015, 0.6)
	save("switch")
	begin(0.8)
	tone(180, 720, 0.24, 0.5, 0.0, "triangle", 0.12)
	tone(271, 1084, 0.22, 0.35, 0.0, "sine", 0.14)
	save("eye_open")
	begin(0.6)
	tone(720, 170, 0.15, 0.5, 0.0, "triangle", 0.02)
	tone(1084, 256, 0.13, 0.3, 0.0, "sine", 0.02)
	save("eye_close")
	begin(1.0)
	noise(600, 5000, 0.2, 0.45, 1.5, 0.0, 0.2)
	tone(220, 880, 0.18, 0.5, 0.0, "triangle", 0.12)
	bell([880, 1320, 1760, 2640], 0.2, 0.55, 0.28)
	save("time_shift")
	begin(0.5)
	noise(3500, 500, 0.12, 0.5, 1.4, 0.0, 0.03)
	tone(660, 220, 0.11, 0.5, 0.0, "triangle")
	save("time_back")
	begin(0.3)
	tone(440, 660, 0.05, 0.7, 0.0, "triangle")
	tone(660, 880, 0.06, 0.6, 0.06, "triangle")
	save("pickup")
	begin(0.25)
	tone(330, 160, 0.05, 0.8)
	noise(900, 400, 0.025, 0.5, 0.9, 0.02)
	save("drop")
	begin(1.1)
	for i in 5:
		tone([523, 659, 784, 1047, 1319][i], [523, 659, 784, 1047, 1319][i], 0.2, 0.5, i * 0.08, "triangle")
	pings(12, 2000, 4500, 0.08, 0.12, 0.35, 0.5)
	save("pickup_big")
	begin(0.6)
	for i in 3:
		tone([659, 880, 1319][i], [659, 880, 1319][i], 0.13, 0.55, i * 0.07)
	save("heal")
	begin(0.5)
	tone(90, 210, 0.1, 0.8, 0.0, "saw", 0.02)
	tone(420, 210, 0.08, 0.4, 0.0, "triangle")
	noise(2000, 1000, 0.01, 0.5, 0.9)
	save("pole")
	begin(1.2)
	noise(300, 2600, 0.3, 0.6, 1.2, 0.0, 0.3)
	tone(130, 520, 0.28, 0.4, 0.0, "sine", 0.25)
	pings(14, 900, 2600, 0.1, 0.12, 0.3, 0.5)
	save("portal")
	# One second of whole waves, so the end meets the start.
	track = PackedFloat32Array()
	track.resize(RATE)
	for i in RATE:
		var t := TAU * i / RATE
		track[i] = (sin(t * 70) + 0.5 * sin(t * 140) + 0.3 * sin(t * 211) + 0.18 * sin(t * 352)) * (0.8 + 0.2 * sin(t * 6))
	save("magnet_hum", false)


func steps() -> void:
	begin(0.2)
	tone(95, 60, 0.02, 0.6)
	noise(2600, 4200, 0.035, 0.6, 0.8, 0.01, 0.015)
	save("step_grass")
	begin(0.14)
	noise(2100, 1300, 0.009, 1.0, 1.2)
	bell([620, 1130], 0.014, 0.5)
	tone(150, 80, 0.016, 0.6)
	save("step_stone")
	begin(0.22)
	bell([142, 236, 391], 0.04, 1.0)
	noise(900, 500, 0.01, 0.5, 0.9)
	save("step_wood")
	# Snow packs under the foot: many tiny crunches squeezed together.
	begin(0.26)
	noise(700, 420, 0.04, 0.5, 0.8, 0.0, 0.02)
	for i in 22:
		noise(randf_range(1300, 2900), 1100, 0.007, randf_range(0.3, 0.8), 1.4, i * 0.007, 0.002)
	save("step_snow")
	begin(0.24)
	noise(3200, 1700, 0.05, 0.8, 0.6, 0.0, 0.03)
	noise(500, 300, 0.025, 0.4, 0.9)
	save("step_sand")
	begin(0.22)
	tone(80, 50, 0.025, 0.7)
	noise(420, 260, 0.035, 0.8, 0.8, 0.0, 0.008)
	for i in 7:
		noise(randf_range(1800, 3800), 1500, 0.004, randf_range(0.2, 0.6), 1.2, randf_range(0.01, 0.1), 0.001)
	save("step_ash")
	begin(0.4)
	bell([410, 985, 1720, 2650], 0.07, 0.7)
	tone(120, 70, 0.02, 0.6)
	save("step_metal")


func interface() -> void:
	begin(0.07)
	tone(760, 700, 0.014, 0.7, 0.0, "triangle")
	save("ui_move")
	begin(0.22)
	tone(660, 660, 0.03, 0.6, 0.0, "triangle")
	tone(990, 990, 0.045, 0.6, 0.05, "triangle")
	save("ui_accept")
	begin(0.25)
	tone(440, 700, 0.06, 0.6, 0.0, "triangle", 0.01)
	save("ui_open")
	begin(0.25)
	tone(700, 420, 0.06, 0.6, 0.0, "triangle", 0.01)
	save("ui_close")


func begin(length: float) -> void:
	track = PackedFloat32Array()
	track.resize(int(length * RATE))


## Rises for "attack" seconds, then fades: after "decay" more seconds about a third is left.
func envelope(t: float, attack: float, decay: float) -> float:
	return t / attack if t < attack else exp((attack - t) / decay)


func tone(from: float, to: float, decay: float, volume: float, start := 0.0, shape := "sine", attack := 0.002) -> void:
	var turn := 0.0
	var first := int(start * RATE)
	var glide := attack + decay * 2.0
	for i in range(first, track.size()):
		var t := float(i - first) / RATE
		turn = fmod(turn + from * pow(to / from, minf(t / glide, 1.0)) / RATE, 1.0)
		var wave := sin(turn * TAU)
		match shape:
			"triangle": wave = 1.0 - 4.0 * absf(turn - 0.5)
			"square": wave = 0.5 if turn < 0.5 else -0.5
			"saw": wave = turn * 1.2 - 0.6
		track[i] += wave * volume * envelope(t, attack, decay)


## White noise through a band-pass filter that glides between two pitches.
func noise(from: float, to: float, decay: float, volume: float, damping: float, start := 0.0, attack := 0.001) -> void:
	var low := 0.0
	var band := 0.0
	var first := int(start * RATE)
	var glide := attack + decay * 2.0
	var width := 1.0 / damping
	for i in range(first, track.size()):
		var t := float(i - first) / RATE
		var cut := tan(PI * from * pow(to / from, minf(t / glide, 1.0)) / RATE)
		var high := (randf_range(-1.0, 1.0) - low - (width + cut) * band) / (1.0 + cut * (cut + width))
		var middle := cut * high + band
		band = cut * high + middle
		low += 2.0 * cut * middle
		track[i] += middle * volume * 1.6 * envelope(t, attack, decay)


func bell(pitches: Array, decay: float, volume: float, start := 0.0) -> void:
	for i in pitches.size():
		tone(pitches[i], pitches[i], decay / (1.0 + i * 0.5), volume / (1.0 + i * 0.6), start)


func pings(count: int, lowest: float, highest: float, decay: float, volume: float, start: float, spread: float) -> void:
	for i in count:
		var pitch := randf_range(lowest, highest)
		tone(pitch, pitch, decay, volume * randf_range(0.4, 1.0), start + randf() * spread)


func save(id: String, fade := true) -> void:
	var loudest := 0.001
	for value in track:
		loudest = maxf(loudest, absf(value))
	var data := PackedByteArray()
	data.resize(track.size() * 2)
	for i in track.size():
		var tail := minf((track.size() - i) / (RATE * 0.02), 1.0) if fade else 1.0
		data.encode_s16(i * 2, int(track[i] / loudest * PEAK * tail * 32767))
	var wave := AudioStreamWAV.new()
	wave.format = AudioStreamWAV.FORMAT_16_BITS
	wave.mix_rate = RATE
	wave.data = data
	wave.save_to_wav("res://audio/%s.wav" % id)
