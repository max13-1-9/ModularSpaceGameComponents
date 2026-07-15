extends Resource
class_name BasePlanetaryGenerator

func _calc_mass(radius:float, density_compared_to_Earth:float)->float:
	return (radius / 6380) ** 3 * density_compared_to_Earth

func _calc_surface_G(radius:float, earth_masses:float)->float:
	return earth_masses / (radius / (6380))**2

func _calc_escape_velocity(radius:float, surface_G:float)->float:
	return (19600 * surface_G * radius) ** 0.5 / 11200
