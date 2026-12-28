class_name Raider
extends StatHolder
## One enemy. Its variant's recipe (data) sets stats and traits; effects can change them like a hero's.

var kind: String ## "goblin", "troll", ...; "raider" = plain raider
var heavy := false ## an Ogre
var boss := false
var trait_: Dictionary ## the variant's recipe
var max_hp := 0
var hp := 0.0
var base_atk := 0.0
var base_speed := 0.0
var base_armor := 0.0

# worked out by _recount()
var atk := 0.0
var speed := 0.0
var armor := 0.0
var damage_taken := 1.0

# battle state
var x := 0.0
var y := 0.0
var slow := 0.0
var charmed := 0.0
var charm_immune := 0.0
var taunted_by: Hero
var taunt_time := 0.0
var stuck := 0.0
var route_time := 0.0
var breaching: Town.Building
var enraged := false
var engaged := 0 ## heroes fighting it right now
var trick_cd := -1.0
var paralyze_cd := 0.0
var fortitude_used := false
var pack := 1.0
var attacking := false

func set_variant(id: String, recipe: Dictionary) -> void:
	kind = id
	trait_ = recipe
	max_hp = Hero._round(max_hp * float(recipe.get("hp", 1.0)))
	hp = max_hp
	base_atk = Hero._round(base_atk * float(recipe.get("atk", 1.0)))
	base_speed *= float(recipe.get("spd", 1.0))
	base_armor += float(recipe.get("armor", 0.0))
	touch()

func _recount() -> void:
	atk = _final(Effect.Stat.ATTACK, float(Hero._round(base_atk * pack)) if pack != 1.0 else base_atk) * _times(Effect.Stat.DAMAGE)
	speed = _final(Effect.Stat.MOVE_SPEED, 1.0) * base_speed
	armor = _final(Effect.Stat.ARMOR, base_armor)
	damage_taken = maxf(0.0, _final(Effect.Stat.DAMAGE_TAKEN, 1.0))
