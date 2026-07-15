extends SurfaceObject
class_name TerrestrialPlanet






func _init(input_mass:float, radius:float, surfaceGravity:float, avg_density:float, planet_escape_velocity:float, p_seed:int) -> void:
	mass = input_mass
	equatorial_radius = radius
	surface_G = surfaceGravity
	density = avg_density
	escape_velocity = planet_escape_velocity
	type = StarSystem.orb_types.Terrestrial_Planet
	object_seed = p_seed

func _get_description()->String:
	return "[%.2f AU] Terrestrial Planet %s ,mass: %.2f, surface Gravity: %.1f" % [object_orbit.semi_major_axis / Constants.AU_IN_GAME_UNITS, obj_name, mass / Constants.EARTH_MASS, surface_G]
