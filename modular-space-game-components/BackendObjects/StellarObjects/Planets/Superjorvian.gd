extends SurfaceObject
class_name Superjorvian






func _init(input_mass:float, radius:float, p_seed:int) -> void:
	mass = input_mass
	equatorial_radius = radius
	type = StarSystem.orb_types.Superjovian
	object_seed = p_seed

func _get_description()->String:
	return "[%.2f AU] Superjorvian %s, mass: %.2f" % [object_orbit.semi_major_axis / Constants.AU_IN_GAME_UNITS, obj_name, mass / Constants.EARTH_MASS]
