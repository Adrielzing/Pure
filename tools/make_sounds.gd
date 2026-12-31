extends SceneTree
## Draws every sound effect from scratch into res://audio. Run it and then import.

const RATE := 44100
const PEAK := 0.8
const TAKES := 4
const STEP_LEVEL := 0.1

var track := PackedFloat32Array()


func _initialize() -> void:
	seed(7)
	DirAccess.make_dir_recursive_absolute("res://audio")
	# "-- steps" redraws the steps alone.
	if OS.get_cmdline_user_args().has("steps"):
		steps()
		quit()
		return
	# "-- fire" draws only the sounds of the campfire.
	if OS.get_cmdline_user_args().has("fire"):
		fire()
		voices()
		quit()
		return
	# "-- animals" draws only the voices of the animals.
	if OS.get_cmdline_user_args().has("animals"):
		animals()
		quit()
		return
	# "-- drinks" draws only the sounds of the drinks.
	if OS.get_cmdline_user_args().has("drinks"):
		drinks()
		quit()
		return
	# "-- books" draws only the sounds of the books.
	if OS.get_cmdline_user_args().has("books"):
		books()
		quit()
		return
	# "-- fishing" draws only the sounds of the rod.
	if OS.get_cmdline_user_args().has("fishing"):
		fishing()
		quit()
		return
	fights()
	weapons()
	matter()
	ice()
	liquids()
	abilities()
	steps()
	interface()
	fishing()
	books()
	drinks()
	fire()
	voices()
	animals()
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


## Steps repeat all the time, so they stay soft: slow attacks, no ringing, few highs and several takes of each.
func steps() -> void:
	for take in TAKES:
		begin(0.26)
		noise(vary(800), 1500, 0.04, 0.8, 0.6, 0.0, 0.02)
		noise(vary(1100), 1700, 0.035, 0.4, 0.6, vary(0.06), 0.02)
		tone(vary(95), 65, 0.03, 0.25, 0.0, "sine", 0.01)
		save_step("step_grass", take, 1900)
		begin(0.2)
		noise(vary(760), 480, 0.024, 1.0, 0.8, 0.0, 0.006)
		tone(vary(125), 85, 0.025, 0.1, 0.0, "sine", 0.006)
		noise(vary(1000), 700, 0.018, 0.35, 0.8, vary(0.055), 0.008)
		save_step("step_stone", take, 1600)
		begin(0.24)
		tone(vary(210), 170, 0.03, 0.16, 0.0, "sine", 0.007)
		noise(vary(560), 400, 0.028, 0.9, 0.9, 0.0, 0.007)
		noise(vary(700), 480, 0.02, 0.3, 0.9, vary(0.06), 0.009)
		save_step("step_wood", take, 1300)
		begin(0.28)
		noise(vary(520), 380, 0.05, 0.7, 0.7, 0.0, 0.025)
		for i in 16:
			noise(randf_range(700, 1500), 700, 0.012, randf_range(0.15, 0.4), 0.9, i * vary(0.008), 0.007)
		save_step("step_snow", take, 1700)
		begin(0.28)
		noise(vary(1300), 750, 0.05, 0.8, 0.5, 0.0, 0.028)
		noise(vary(400), 280, 0.03, 0.4, 0.7, 0.0, 0.012)
		save_step("step_sand", take, 1900)
		begin(0.26)
		noise(vary(430), 270, 0.045, 0.9, 0.6, 0.0, 0.018)
		noise(vary(900), 500, 0.03, 0.25, 0.6, vary(0.05), 0.015)
		save_step("step_ash", take, 1300)
		begin(0.26)
		noise(vary(780), 520, 0.028, 0.9, 0.8, 0.0, 0.007)
		tone(vary(430), 420, 0.05, 0.1, 0.0, "sine", 0.01)
		tone(vary(130), 90, 0.025, 0.08, 0.0, "sine", 0.007)
		save_step("step_metal", take, 1600)
		begin(0.22)
		noise(vary(900), 550, 0.026, 0.8, 0.6, 0.0, 0.008)
		tone(vary(1150), 1100, 0.03, 0.05, 0.01, "sine", 0.01)
		noise(vary(1100), 800, 0.03, 0.25, 0.6, vary(0.05), 0.015)
		save_step("step_ice", take, 1900)


func vary(value: float) -> float:
	return value * randf_range(0.88, 1.12)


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


## Rounds off the highs and brings every surface to the same loudness as the ear hears it, not to the same peak.
func save_step(id: String, take: int, highest: float) -> void:
	var pull := 1.0 - exp(-TAU * highest / RATE)
	for pass_index in 2:
		var smooth := 0.0
		for i in track.size():
			smooth += (track[i] - smooth) * pull
			track[i] = smooth
	var bass := 0.0
	var energy := 0.0
	var loudest := 0.0
	var window := int(RATE * 0.06)
	var heard := PackedFloat32Array()
	heard.resize(track.size())
	for i in track.size():
		bass += (track[i] - bass) * (1.0 - exp(-TAU * 400.0 / RATE))
		heard[i] = pow(track[i] - bass, 2.0)
		energy += heard[i] - (heard[i - window] if i >= window else 0.0)
		loudest = maxf(loudest, energy / window)
	var peak := 0.001
	for value in track:
		peak = maxf(peak, absf(value))
	write(id if take == 0 else "%s_%d" % [id, take + 1], minf(STEP_LEVEL / sqrt(loudest), PEAK / peak), true)


func save(id: String, fade := true) -> void:
	var loudest := 0.001
	for value in track:
		loudest = maxf(loudest, absf(value))
	write(id, PEAK / loudest, fade)


func write(id: String, gain: float, fade: bool) -> void:
	var data := PackedByteArray()
	data.resize(track.size() * 2)
	for i in track.size():
		var tail := minf((track.size() - i) / (RATE * 0.02), 1.0) if fade else 1.0
		data.encode_s16(i * 2, int(track[i] * gain * tail * 32767))
	var wave := AudioStreamWAV.new()
	wave.format = AudioStreamWAV.FORMAT_16_BITS
	wave.mix_rate = RATE
	wave.data = data
	wave.save_to_wav("res://audio/%s.wav" % id)


func fishing() -> void:
	begin(0.5)
	noise(900, 3200, 0.1, 0.6, 0.8, 0.0, 0.05)
	pings(7, 1800, 2600, 0.02, 0.18, 0.12, 0.28)
	save("cast")
	begin(0.35)
	tone(320, 780, 0.05, 0.8, 0.0, "sine", 0.004)
	tone(520, 1100, 0.03, 0.35, 0.07, "sine", 0.004)
	noise(1400, 700, 0.03, 0.25, 0.9)
	save("plop")
	begin(0.6)
	noise(700, 2200, 0.09, 0.6, 0.7)
	tone(988, 988, 0.07, 0.6, 0.04, "triangle")
	tone(1319, 1319, 0.12, 0.6, 0.14, "triangle")
	save("bite")
	begin(0.5)
	tone(900, 180, 0.06, 0.8, 0.0, "triangle")
	noise(5200, 1800, 0.04, 0.9, 0.9)
	save("snap")
	begin(1.0)
	for i in 4:
		tone([523, 659, 784, 1047][i], [523, 659, 784, 1047][i], 0.16, 0.5, i * 0.09, "triangle")
	pings(8, 1500, 3000, 0.05, 0.15, 0.35, 0.4)
	save("catch")
	# Clicks of the reel, evenly spaced over one second so it loops.
	track = PackedFloat32Array()
	track.resize(RATE)
	for i in RATE:
		var t := fmod(float(i) / RATE, 1.0 / 16.0)
		track[i] = sin(TAU * 1500.0 * t) * exp(-t * 260.0) + 0.5 * sin(TAU * 420.0 * t) * exp(-t * 150.0)
	save("reel", false)


func books() -> void:
	begin(0.4)
	noise(2600, 5200, 0.07, 0.5, 0.7, 0.0, 0.05)
	noise(1500, 700, 0.03, 0.35, 0.8, 0.16, 0.01)
	save("page")
	begin(0.9)
	noise(500, 240, 0.06, 0.7, 0.8)
	tone(150, 110, 0.06, 0.4, 0.0, "triangle")
	noise(1800, 4200, 0.16, 0.45, 0.7, 0.16, 0.14)
	pings(6, 1400, 2400, 0.08, 0.1, 0.35, 0.35)
	save("book_open")
	begin(0.6)
	noise(3600, 1500, 0.1, 0.4, 0.7, 0.0, 0.08)
	noise(420, 160, 0.06, 1.0, 0.8, 0.26)
	tone(120, 70, 0.07, 0.7, 0.26, "triangle")
	save("book_close")


func drinks() -> void:
	begin(1.1)
	noise(2400, 3800, 0.1, 0.22, 0.5, 0.0, 0.12)
	for i in 3:
		tone(190, 420, 0.045, 0.8, 0.3 + i * 0.24, "sine", 0.02)
		noise(500, 900, 0.03, 0.3, 0.5, 0.32 + i * 0.24, 0.01)
	save("gulp")
	begin(0.4)
	noise(1100, 500, 0.03, 0.7, 0.6)
	tone(1250, 1180, 0.05, 0.35, 0.0, "triangle")
	tone(240, 160, 0.05, 0.5, 0.0, "triangle")
	save("cup_down")


func fire() -> void:
	begin(0.22)
	noise(2600, 1700, 0.014, 0.8, 0.9, 0.0, 0.003)
	tone(1250, 1050, 0.025, 0.22, 0.0, "triangle", 0.003)
	save("flint")
	begin(1.1)
	noise(300, 1300, 0.22, 0.9, 0.6, 0.0, 0.12)
	noise(160, 420, 0.3, 0.7, 0.7, 0.08, 0.1)
	pings(6, 900, 2400, 0.015, 0.35, 0.3, 0.6)
	save("ignite")
	begin(0.35)
	for i in 4:
		noise(2600 - i * 300, 1300, 0.018, 0.8, 0.7, i * 0.045)
	save("crunch")
	hearth(10.0, 0.8)
	save("fire_loop", false)


## A soft, low breath of fire with a few dull pops, far apart. The end is blended into the start, so it loops unheard.
func hearth(length: float, blend: float) -> void:
	begin(length + blend)
	var deep := 0.0
	var soft := 0.0
	var floor_of := 0.0
	for i in track.size():
		var t := float(i) / RATE
		deep += (randf_range(-1.0, 1.0) - deep) * 0.035
		soft += (deep - soft) * 0.06
		floor_of += (soft - floor_of) * 0.004
		var breath := 0.75 + 0.15 * sin(TAU * t / 5.0) + 0.1 * sin(TAU * t / 2.0 + 1.0)
		track[i] = (soft - floor_of) * 3.2 * breath
	var at := 0.9
	while at < length - 0.4:
		noise(randf_range(480, 1100), 320, randf_range(0.008, 0.02), randf_range(0.05, 0.16), 0.9, at, 0.003)
		if randf() < 0.3:
			noise(randf_range(700, 1300), 500, 0.008, 0.06, 0.9, at + randf_range(0.05, 0.12), 0.003)
		at += randf_range(0.25, 1.1)
	var kept := int(length * RATE)
	var over := int(blend * RATE)
	for i in over:
		var turn := float(i) / over * PI * 0.5
		track[i] = track[i] * sin(turn) + track[kept + i] * cos(turn)
	track.resize(kept)


## One syllable of somebody talking; Person plays it higher or lower.
func voices() -> void:
	begin(0.09)
	tone(330, 290, 0.03, 0.6, 0.0, "triangle", 0.008)
	tone(660, 560, 0.02, 0.2, 0.0, "sine", 0.008)
	save("voice")


## A trembling bleat, a long low, a cluck and two grunts.
func animals() -> void:
	begin(0.75)
	for i in 11:
		tone(430 - i * 6, 405 - i * 6, 0.03, 0.34 * (1.0 - i * 0.05), i * 0.052, "saw", 0.014)
		tone(860 - i * 10, 820 - i * 10, 0.02, 0.12, i * 0.052, "triangle", 0.014)
	save("sheep")
	begin(1.2)
	tone(118, 150, 0.32, 0.42, 0.0, "saw", 0.22)
	tone(236, 296, 0.3, 0.22, 0.0, "triangle", 0.25)
	save("cow")
	begin(0.4)
	for start: float in [0.0, 0.11]:
		tone(620, 880, 0.022, 0.4, start, "triangle", 0.006)
	tone(700, 1250, 0.05, 0.42, 0.21, "triangle", 0.012)
	save("hen")
	begin(0.5)
	for start: float in [0.0, 0.2]:
		tone(150, 105, 0.05, 0.4, start, "saw", 0.012)
		noise(500, 320, 0.05, 0.35, 3.0, start, 0.01)
	save("pig")
