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
var html_seen_atk := 0.0 ## only for comparing with the HTML bug: what other rules see of a wolf's attack before it is overwritten
var smite_step := 0.0
var attacking := false
var summoned := false
var unarmed := false ## called mid-raid: gets its variant's stats at the next step
var tag := "" ## what called it: "goblin", "elite", "elemental", "skeleton", "copy"
var clone := false ## fights for the town and vanishes when its time is up
var familiar := false
var cc_immune := false
var rooted := 0.0
var root_immune := 0.0
var netted := 0.0
var stung := 0.0 ## Scorpio's Sting
var smite := 0.0
var smite_time := 0.0
var blur := 0.0
var resist := 0.0
var maul := 0.0
# bosses
var boss_id := ""
var kit := "" ## the cycle-1 boss whose moves it uses
var ability_cd := 0.0
var second_cd := 0.0
var casts := 0
var waves_done := 0
var owner: Raider ## Kosmik's copies
var copy_share := 0.0
var copy_taunt_cd := 0.0

func set_variant(id: String, recipe: Dictionary) -> void:
	kind = id
	trait_ = recipe
	if recipe.has("hp"):
		max_hp = Hero._round(max_hp * float(recipe.hp))
		hp = max_hp
	base_atk = Hero._round(base_atk * float(recipe.get("atk", 1.0)))
	base_speed *= float(recipe.get("spd", 1.0))
	base_armor += float(recipe.get("armor", 0.0))
	touch()

func _recount() -> void:
	atk = _final(Effect.Stat.ATTACK, float(Hero._round(base_atk * pack)) if pack != 1.0 else base_atk) * _times(Effect.Stat.DAMAGE) * (1.0 - smite_step * floorf(smite))
	speed = _final(Effect.Stat.MOVE_SPEED, 1.0) * base_speed
	armor = _final(Effect.Stat.ARMOR, base_armor)
	damage_taken = maxf(0.0, _final(Effect.Stat.DAMAGE_TAKEN, 1.0))

func seen_atk() -> float:
	return html_seen_atk if html_seen_atk > 0.0 else atk
