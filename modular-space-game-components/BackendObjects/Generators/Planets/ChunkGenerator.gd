extends BasePlanetaryGenerator
class_name ChunkGenerator





func generate_new_chunk(rng:RandomNumberGenerator, zone:int)->Chunk:
	var radius := _generate_radius(rng)
	var density_compared_to_Earth := _generate_density(rng,zone)
	var earth_masses := _calc_mass(radius, density_compared_to_Earth)
	var surface_G := _calc_surface_G(radius, earth_masses)
	var escape_velocity := _calc_escape_velocity(radius, surface_G)
	return Chunk.new(earth_masses * Constants.EARTH_MASS, radius, surface_G,density_compared_to_Earth * Constants.EARTH_DENSITY, escape_velocity,rng.randi())


func _generate_radius(rng:RandomNumberGenerator)->float:
	return rng.randf_range(200,2000)

func _generate_density(rng:RandomNumberGenerator, zone:int)->float:
	if zone == 0:
		return rng.randf_range(0.1,1) + 0.7
	else:
		return rng.randf_range(0.05,0.5) + 0.5
