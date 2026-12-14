class_name WaveDefinition
extends Resource
## Describes a wave using times relative to its start.

## Generate this wave at runtime instead of using the cue list.
@export var generate_procedurally: bool = false
@export var cues: Array[SpawnCue] = []
