class_name WaveRunner
extends Node
## Plays the level's wave list and can generate follow-up waves on demand.

signal wave_started(number: int)

class ScheduledSpawn:
	var time: float
	var order: int
	var cue: SpawnCue

	func _init(spawn_time: float, spawn_order: int, spawn_cue: SpawnCue) -> void:
		time = spawn_time
		order = spawn_order
		cue = spawn_cue

@export var spawner: WaveSpawner
@export var authored_waves: Array[WaveDefinition] = []
@export var generate_followup_waves: bool = false
@export var generator: WaveGenerator = WaveGenerator.new()
## Zero chooses a fresh seed on each run.
@export var generation_seed: int = 0
@export_range(0.0, 10.0, 0.1, "or_greater", "suffix:s") var intermission_seconds: float = 1.5

var _rng := RandomNumberGenerator.new()
var _pickup_rng := RandomNumberGenerator.new()
var _wave_index: int = -1
var _generated_waves: int = 0
var _schedule: Array[ScheduledSpawn] = []
var _next_spawn: int = 0
var _elapsed: float = 0.0
var _intermission_left: float = 0.0


func _ready() -> void:
	set_physics_process(false)


func start() -> void:
	if generation_seed == 0:
		_rng.randomize()
	else:
		_rng.seed = generation_seed
	_pickup_rng.seed = _rng.seed
	_wave_index = -1
	_generated_waves = 0
	set_physics_process(true)
	_begin_next_wave()


func _physics_process(delta: float) -> void:
	if _next_spawn < _schedule.size():
		_elapsed += delta
		_play_due_spawns()
		return
	if spawner.has_active_enemies():
		return
	_intermission_left -= delta
	if _intermission_left <= 0.0:
		_begin_next_wave()


func _begin_next_wave() -> void:
	spawner.retire_recovery_pickup()
	_wave_index += 1
	var wave: WaveDefinition
	var generated: bool = false
	if _wave_index < authored_waves.size():
		wave = authored_waves[_wave_index]
		if wave != null and wave.generate_procedurally:
			wave = _generate_wave()
			generated = true
	elif generate_followup_waves and spawner.max_active_enemies > 0:
		wave = _generate_wave()
		generated = true
	else:
		set_physics_process(false)
		return

	_schedule.clear()
	if wave != null:
		for cue: SpawnCue in wave.cues:
			if cue == null:
				continue
			for repeat in range(cue.count):
				var time: float = cue.at_seconds + repeat * cue.spacing_seconds
				_schedule.append(ScheduledSpawn.new(time, _schedule.size(), cue))
	if generated and spawner.recovery_pickup_scene != null and not _schedule.is_empty():
		# Schedule the pickup alongside a random cue without changing the wave's seeded sequence.
		var slot: int = _pickup_rng.randi_range(0, _schedule.size() - 1)
		_schedule.append(ScheduledSpawn.new(_schedule[slot].time, _schedule.size(), null))
	# Keep Inspector order when cues share a timestamp so overlapping groups play predictably.
	_schedule.sort_custom(func(a: ScheduledSpawn, b: ScheduledSpawn) -> bool:
		return a.order < b.order if a.time == b.time else a.time < b.time
	)
	_next_spawn = 0
	_elapsed = 0.0
	_intermission_left = intermission_seconds
	_play_due_spawns()
	wave_started.emit(_wave_index + 1)


func _generate_wave() -> WaveDefinition:
	var wave: WaveDefinition = generator.generate(_generated_waves, spawner.max_active_enemies, _rng)
	_generated_waves += 1
	return wave


func _play_due_spawns() -> void:
	while _next_spawn < _schedule.size() and _schedule[_next_spawn].time <= _elapsed:
		var cue: SpawnCue = _schedule[_next_spawn].cue
		if cue == null:
			spawner.spawn_recovery_pickup()
		else:
			spawner.spawn(cue)
		_next_spawn += 1
