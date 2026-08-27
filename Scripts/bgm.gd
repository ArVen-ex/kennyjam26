extends AudioStreamPlayer # (or whichever node your BGM is)

func update_volume(value: float) -> void:
	volume_db = linear_to_db(value)
