extends BasePlanetaryGenerator
class_name SuperjovianGenerator





func generate_new_Superjovian(rng:RandomNumberGenerator, age:float)->Superjorvian:
	var radius := _generate_radius(rng, age)
	var earth_masses := _generate_mass(rng)
	return Superjorvian.new(earth_masses * Constants.EARTH_MASS,radius, rng.randi())

func _generate_radius(rng:RandomNumberGenerator,age:float)->float:
	return 60000 + (rng.randf_range(0.5,5) * age)

func _generate_mass(rng:RandomNumberGenerator)->float:
	return rng.randf_range(600,4000)
