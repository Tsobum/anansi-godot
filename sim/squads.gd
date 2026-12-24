class_name Squads
extends RefCounted
## Owner rule (G1): up to 12 units are drawn per hero; above that a banner shows the full count.
## Combat always uses the full count.

const MAX_DRAWN := 12

static func drawn(units: int) -> int:
	return clampi(units, 0, MAX_DRAWN)

static func needs_banner(units: int) -> bool:
	return units > MAX_DRAWN

## How many real units one drawn figure stands for.
static func weight(units: int) -> float:
	return 0.0 if units <= 0 else float(units) / drawn(units)
