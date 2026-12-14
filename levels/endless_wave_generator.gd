class_name EndlessWaveGenerator
extends WaveGenerator
## Increases pressure in stages while leaving the live enemy cap to the spawner.


func generate(index: int, _enemy_cap: int, rng: RandomNumberGenerator) -> WaveDefinition:
	var wave := WaveDefinition.new()
	var enemy_count: int = mini(7 + index, 18)
	var minimum_length: int = 4 + mini(floori(index / 4.0), 2)
	var maximum_length: int = 5 + mini(floori(index / 3.0), 3)
	var gap: float = maxf(0.65, 1.1 - index * 0.045)
	var speed: float = 1.0 + clampf((index - 5) * 0.08, 0.0, 0.8)
	var next_spawn_time: float = 0.0
	for enemy_index in range(enemy_count):
		var cue := SpawnCue.new()
		cue.at_seconds = next_spawn_time
		cue.min_word_length = minimum_length
		cue.max_word_length = maximum_length
		cue.fall_speed_multiplier = speed
		wave.cues.append(cue)
		next_spawn_time += gap + rng.randf_range(0.0, 0.25)
	return wave
