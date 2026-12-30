extends SchoolParts
## College: a round palace of white stone and gold in three terraces, with a great dome of glass bubbles at its side.


func layout() -> void:
	free = true
	palace()
	at_place(-7.5, 0.6, -90.0, func() -> void: vaulted_porch(3.2, WHITE_SCALES))
