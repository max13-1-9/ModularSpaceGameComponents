extends BasePlanetaryGenerator
class_name GasGiantGenerator





func generate_new_GasGiant(rng:RandomNumberGenerator, zone:int)->GasGiant:
	var radius := _generate_radius(rng)
	var density_compared_to_Earth := _generate_density(rng,zone)
	var earth_masses := _calc_mass(radius, density_compared_to_Earth)
	
	return GasGiant.new(earth_masses * Constants.EARTH_MASS, radius,density_compared_to_Earth * Constants.EARTH_DENSITY,rng.randi())


func _generate_radius(rng:RandomNumberGenerator)->float:
	return rng.randf_range(15000,70000)

func _generate_density(rng:RandomNumberGenerator, zone:int)->float:
	if zone == 0:
		return rng.randf_range(0.025,0.25) + 0.1
	else:
		return rng.randf_range(0.025,0.25) + 0.08
