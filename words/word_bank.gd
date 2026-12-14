class_name WordBank
extends Resource
## Stores typing targets in pools by exact word length.

@export var three_letters: PackedStringArray
@export var four_letters: PackedStringArray
@export var five_letters: PackedStringArray
@export var six_letters: PackedStringArray
@export var seven_letters: PackedStringArray
@export var eight_letters: PackedStringArray
@export var nine_letters: PackedStringArray


func words_for_length(length: int) -> PackedStringArray:
	match length:
		3: return three_letters
		4: return four_letters
		5: return five_letters
		6: return six_letters
		7: return seven_letters
		8: return eight_letters
		9: return nine_letters
		_: return PackedStringArray()
