extends Resource
class_name StarGenerator

@export var max_stars_per_system: int = 3
@export var max_star_orbit_size := 100




@export var Startype_Values := {
	Star.Startypes.CLASS_A:      0.01,
	Star.Startypes.CLASS_F:      0.04,
	Star.Startypes.CLASS_G:      0.3,#0.12,
	Star.Startypes.CLASS_K:      0.62,#0.26,
	Star.Startypes.WHITE_DWARF:  0.70,#0.36,
	Star.Startypes.CLASS_M:      0.88,#0.85,
	Star.Startypes.BROWN_DWARF:  1.0,#0.98,
	Star.Startypes.GIANT:        0.99,
	Star.Startypes.SPECIAL:      1.00
}




var Star_values_table : Dictionary = {}

func _init() -> void:
	var tab = UtilityFunctions.load_json("res://BackendObjects/Generators/Star/StarDatabase.json")
	Star_values_table = tab.get("Startable")

func _get_base_stars(rng: RandomNumberGenerator) -> Array[Star]:

	var primary := Star.new()
	primary.BasicClass = _get_matching_type(rng.randf())
	primary.Specification_class = rng.randi_range(0, 9)

	_apply_luminosity(primary, rng)

	var stars: Array[Star] = [primary]

	while stars.size() < max_stars_per_system:
		if rng.randf() < 0.3:
			stars.append(_generate_secondary(primary, rng))
		else:
			break

	return stars

func _generate_secondary(primary: Star, rng: RandomNumberGenerator) -> Star:

	var star := Star.new()

	if rng.randf() < 0.2:

		star.BasicClass = primary.BasicClass

	else:

		star.BasicClass = _get_matching_type(rng.randf())

		if star.BasicClass == Star.Startypes.GIANT:
			star.BasicClass = Star.Startypes.BROWN_DWARF

		elif Startype_Values[star.BasicClass] < Startype_Values[primary.BasicClass]:
			star.BasicClass = Star.Startypes.BROWN_DWARF

	star.Specification_class = rng.randi_range(0, 9)

	_apply_luminosity(star, rng)

	return star

func _apply_luminosity(star: Star, rng: RandomNumberGenerator) -> void:

	match star.BasicClass:
		Star.Startypes.CLASS_A:
			if rng.randf() < 0.4:
				star.LuminosityClass = Star.LuminosityClasses.IV
			else:
				star.LuminosityClass = Star.LuminosityClasses.V

		Star.Startypes.CLASS_F:
			if rng.randf() < 0.2:
				star.LuminosityClass = Star.LuminosityClasses.IV
			else:
				star.LuminosityClass = Star.LuminosityClasses.V

		Star.Startypes.CLASS_G:
			if rng.randf() < 0.1:
				star.LuminosityClass = Star.LuminosityClasses.IV
			else:
				star.LuminosityClass = Star.LuminosityClasses.V

		Star.Startypes.GIANT:

			star.LuminosityClass = Star.LuminosityClasses.III

			var roll := rng.randf()

			if roll < 0.1:
				star.BasicClass = Star.Startypes.CLASS_F
			elif roll < 0.2:
				star.BasicClass = Star.Startypes.CLASS_G
			else:
				star.BasicClass = Star.Startypes.CLASS_K
		_:
			star.LuminosityClass = Star.LuminosityClasses.V

func _get_matching_type(value: float) -> Star.Startypes:

	for type in Startype_Values.keys():
		if value <= Startype_Values[type]:
			return type

	return Star.Startypes.CLASS_M

func generate_new_stars(rng: RandomNumberGenerator) -> Dictionary[String,Array]:
	var stars := _get_base_stars(rng)
	
	#region base_generation
	for st in stars:
		st = _determin_Luminosity(st)
		st.Luminosity *= rng.randfn(1,0.075)
		
		st = _determin_Mass(st)
		st.mass *= rng.randfn(1,0.075) * Constants.SUN_MASS
		
		
		st = _determin_Temperature(st)
		st.Temperature *= rng.randfn(1,0.075)
		
		st = _determin_Radius(st)
		st.Radius *= rng.randfn(1,0.075)
	
	var starmass_sort := func(a,b)->bool:
		return a.mass > b.mass
		
	stars.sort_custom(starmass_sort)
	
	for i in range(stars.size()):
		stars[i].star_index = i
	
	
	#endregion
	if stars.size() == 1:
		return {"stars": stars, "distances": [INF]}
	
	var star_system_dict : Dictionary[String,Array] = _calculate_starsOrbits(rng,stars)
	
	
	return star_system_dict

#region determin basic values
func _determin_Luminosity(star:Star)->Star:
	if star.LuminosityClass == Star.LuminosityClasses.V:
		match star.BasicClass:
			Star.Startypes.CLASS_A:
				star.Luminosity = _relation_luminosity(80, 0.22,star.Specification_class)
			Star.Startypes.CLASS_F:
				star.Luminosity = _relation_luminosity(6.4, 0.145,star.Specification_class)
			Star.Startypes.CLASS_G:
				star.Luminosity = _relation_luminosity(1.36, 0.145,star.Specification_class)
			Star.Startypes.CLASS_K:
				star.Luminosity = _relation_luminosity(0.46, 0.15,star.Specification_class)
			Star.Startypes.CLASS_M:
				star.Luminosity = _relation_luminosity(0.08, 0.5,star.Specification_class)
			Star.Startypes.BROWN_DWARF:
				star.Luminosity = 0
	elif star.LuminosityClass == Star.LuminosityClasses.IV:
		match star.BasicClass:
			Star.Startypes.CLASS_A:
				star.Luminosity = _relation_luminosity(156,0.19,star.Specification_class)
			Star.Startypes.CLASS_F:
				star.Luminosity = _relation_luminosity(19,0.11,star.Specification_class)
			Star.Startypes.CLASS_G:
				star.Luminosity = _relation_luminosity(6.2,0.045,star.Specification_class)
			Star.Startypes.CLASS_K:
				star.Specification_class = 0
				star.Luminosity = 4
	elif star.LuminosityClass == Star.LuminosityClasses.III:
		match star.BasicClass:
			Star.Startypes.CLASS_A:
				star.Luminosity = _relation_luminosity(280,0.15,star.Specification_class)
			Star.Startypes.CLASS_F:
				star.Luminosity = 45 + abs(star.LuminosityClass - 5) 
			Star.Startypes.CLASS_G:
				star.Luminosity = _relation_luminosity(50,-0.092,star.Specification_class)
			Star.Startypes.CLASS_K:
				star.Luminosity = _relation_luminosity(120,-0.15,star.Specification_class)
			Star.Startypes.CLASS_M:
				star.Luminosity = _relation_MIII_Luminosity(470, star.Specification_class)
	else:
		if star.BasicClass == Star.Startypes.SPECIAL:
			star.Luminosity = 0
		elif star.BasicClass == Star.Startypes.WHITE_DWARF:
			star.Luminosity = 0
	
	
	return star

func _determin_Mass(star:Star)->Star:

	if star.LuminosityClass == Star.LuminosityClasses.V:

		match star.BasicClass:

			Star.Startypes.CLASS_A:
				star.mass = _relation_mass(3.0, 0.045, star.Specification_class)

			Star.Startypes.CLASS_F:
				star.mass = _relation_mass(1.6, 0.045, star.Specification_class)

			Star.Startypes.CLASS_G:
				star.mass = _relation_mass(1.08, 0.025, star.Specification_class)

			Star.Startypes.CLASS_K:
				star.mass = _relation_mass(0.82, 0.045, star.Specification_class)

			Star.Startypes.CLASS_M:
				star.mass = _relation_mass(0.46, 0.09, star.Specification_class)

			Star.Startypes.BROWN_DWARF:
				star.mass =  0.07 - 0.006 * star.Specification_class
	elif star.LuminosityClass == Star.LuminosityClasses.IV:

		match star.BasicClass:

			Star.Startypes.CLASS_A:
				star.mass = _relation_mass(4.5, 0.04, star.Specification_class)

			Star.Startypes.CLASS_F:
				star.mass = _relation_mass(2.5, 0.04, star.Specification_class)

			Star.Startypes.CLASS_G:
				star.mass = _relation_mass(2.4, 0.03, star.Specification_class)

			Star.Startypes.CLASS_K:
				star.mass = _relation_mass(1.7, 0.04, star.Specification_class)
	elif star.LuminosityClass == Star.LuminosityClasses.III:

		match star.BasicClass:

			Star.Startypes.CLASS_A:
				star.mass = _relation_mass(6.2, 0.04, star.Specification_class)

			Star.Startypes.CLASS_F:
				star.mass = _relation_mass(2.5, 0.04, star.Specification_class)

			Star.Startypes.CLASS_G:
				star.mass = _relation_mass(2.4, 0.04, star.Specification_class)

			Star.Startypes.CLASS_K:
				star.mass = _relation_mass(3.3, 0.08, star.Specification_class)

			Star.Startypes.CLASS_M:
				star.mass = _relation_mass(6.2, 0.06, star.Specification_class)
	else:
		if star.BasicClass == Star.Startypes.SPECIAL:
			star.mass = INF
		elif star.BasicClass == Star.Startypes.WHITE_DWARF:
			star.mass = 1.3 * 0.85**star.Specification_class

	return star

func _determin_Temperature(star:Star)->Star:

	if star.LuminosityClass == Star.LuminosityClasses.V:

		match star.BasicClass:

			Star.Startypes.CLASS_A:
				star.Temperature = _relation_Temperature(10000,0.028,star.Specification_class)

			Star.Startypes.CLASS_F:
				star.Temperature = _relation_Temperature(7500,0.025,star.Specification_class)

			Star.Startypes.CLASS_G:
				star.Temperature = _relation_Temperature(6000,0.017,star.Specification_class)

			Star.Startypes.CLASS_K:
				star.Temperature = _relation_Temperature(5000,0.03,star.Specification_class)

			Star.Startypes.CLASS_M:
				star.Temperature = _relation_Temperature(3500,0.04,star.Specification_class)

			Star.Startypes.BROWN_DWARF:
				star.Temperature = 2200 * 0.85 ** star.Specification_class
				
	elif star.LuminosityClass == Star.LuminosityClasses.IV:

		match star.BasicClass:

			Star.Startypes.CLASS_A:
				star.Temperature = _relation_Temperature(9700,0.03,star.Specification_class)

			Star.Startypes.CLASS_F:
				star.Temperature = _relation_Temperature(7300,0.025,star.Specification_class)

			Star.Startypes.CLASS_G:
				star.Temperature = _relation_Temperature(5900,0.025,star.Specification_class)

			Star.Startypes.CLASS_K:
				star.Temperature = _relation_Temperature(4700,0.035,star.Specification_class)


	elif star.LuminosityClass == Star.LuminosityClasses.III:

		match star.BasicClass:

			Star.Startypes.CLASS_A:
				star.Temperature = _relation_Temperature(9500,0.025,star.Specification_class)

			Star.Startypes.CLASS_F:
				star.Temperature = _relation_Temperature(7200,0.02,star.Specification_class)

			Star.Startypes.CLASS_G:
				star.Temperature = _relation_Temperature(5800,0.025,star.Specification_class)

			Star.Startypes.CLASS_K:
				star.Temperature = _relation_Temperature(4500,0.04,star.Specification_class)

			Star.Startypes.CLASS_M:
				star.Temperature = _relation_Temperature(3400,0.05,star.Specification_class)

	return star

func _determin_Radius(star:Star)->Star:

	if star.LuminosityClass == Star.LuminosityClasses.V:

		match star.BasicClass:

			Star.Startypes.CLASS_A:
				star.Radius = _relation_Radius(1.6,0.04,star.Specification_class)

			Star.Startypes.CLASS_F:
				star.Radius = _relation_Radius(1.5,0.035,star.Specification_class)

			Star.Startypes.CLASS_G:
				star.Radius = _relation_Radius(1.08,0.025,star.Specification_class)

			Star.Startypes.CLASS_K:
				star.Radius = _relation_Radius(0.9,0.03,star.Specification_class)

			Star.Startypes.CLASS_M:
				star.Radius = _relation_Radius(0.46,0.08,star.Specification_class)

			Star.Startypes.BROWN_DWARF:
				star.Radius = 0.1


	elif star.LuminosityClass == Star.LuminosityClasses.IV:

		match star.BasicClass:

			Star.Startypes.CLASS_A:
				star.Radius = _relation_Radius(4.0,0.04,star.Specification_class)

			Star.Startypes.CLASS_F:
				star.Radius = _relation_Radius(2.7,0.04,star.Specification_class)

			Star.Startypes.CLASS_G:
				star.Radius = _relation_Radius(2.4,0.04,star.Specification_class)

			Star.Startypes.CLASS_K:
				star.Radius = _relation_Radius(3.0,0.05,star.Specification_class)


	elif star.LuminosityClass == Star.LuminosityClasses.III:

		match star.BasicClass:

			Star.Startypes.CLASS_A:
				star.Radius = _relation_Radius(12,0.05,star.Specification_class)

			Star.Startypes.CLASS_F:
				star.Radius = _relation_Radius(6.2,0.06,star.Specification_class)

			Star.Startypes.CLASS_G:
				star.Radius = _relation_Radius(7.1,0.06,star.Specification_class)

			Star.Startypes.CLASS_K:
				star.Radius = _relation_Radius(20.4,0.12,star.Specification_class)

			Star.Startypes.CLASS_M:
				star.Radius = _relation_Radius(63,0.18,star.Specification_class)

	return star
#endregion


#region relation function

func _relation_luminosity(basevalue:float, deviation:float, subclass:int)->float:

	var complete_deviation = pow(1.0 - deviation, subclass)

	return basevalue * complete_deviation



func _relation_MIII_Luminosity(basevalue:float, subclass:int)->float:


	var x := float(subclass) / 9.0

	return basevalue + (2700.0 - basevalue) * pow(x, 0.72)



func _relation_mass(basevalue:float, deviation:float, subclass:int)->float:

	var complete_deviation = pow(1.0 - deviation, subclass)

	return basevalue * complete_deviation



func _relation_Temperature(basevalue:float, deviation:float, subclass:int)->float:

	var complete_deviation = pow(1.0 - deviation, subclass)

	return basevalue * complete_deviation



func _relation_Radius(basevalue:float, deviation:float, subclass:int)->float:

	var complete_deviation = pow(1.0 - deviation, subclass)

	return basevalue * complete_deviation
#endregion

func _calculate_starsOrbits(rng:RandomNumberGenerator,stars:Array[Star]) -> Dictionary[String,Array]:
	var A:Star = stars[0]
	var B:Star = stars[1]
	
	
	var A_mass:float = stars[0].mass
	var B_mass:float = stars[1].mass
	
	
	var mean_seperation_AB_pair = 0
	var mean_seperation_type:float = rng.randf()
	
	if mean_seperation_type < 0.4:
		mean_seperation_AB_pair = rng.randf_range(1,10) * 0.05
	elif mean_seperation_type < 0.75:
		mean_seperation_AB_pair = rng.randf_range(1,10) * 0.5
	elif mean_seperation_type < 1:
		mean_seperation_AB_pair = rng.randf_range(1,10) * 3
	
	var eccentricity_AB_pair := rng.randf()/2 + rng.randf()/10
	var orb_period:float = (mean_seperation_AB_pair**3 / ((A_mass + B_mass)/(Constants.SUN_MASS)))**0.5
	var orb_period_days : float = orb_period * 365.25
	
	
	var orb_inner_mean_base:float = mean_seperation_AB_pair / (A_mass + B_mass)
	
	var A_mean = orb_inner_mean_base * B_mass
	var B_mean = orb_inner_mean_base * A_mass
	
	
	
	var A_Orb = Orbit.new(rng,A_mean * Constants.AU_IN_GAME_UNITS, eccentricity_AB_pair, orb_period_days)
	var B_Orb = Orbit.new(rng,B_mean * Constants.AU_IN_GAME_UNITS, eccentricity_AB_pair, orb_period_days)
	
	B_Orb.mean_anomaly_at_epoch = A_Orb.mean_anomaly_at_epoch #- 180
	B_Orb.longitude_of_ascending_node = A_Orb.longitude_of_ascending_node - PI
	
	
	A.object_orbit = A_Orb
	B.object_orbit = B_Orb
	
	var min_d :float = mean_seperation_AB_pair * (1 - eccentricity_AB_pair)
	if stars.size() == 2:
		return {"stars":stars, "distances": [min_d,min_d]}
	
	
	
	
	
	var orbit_object_c:int = int(floor(rng.randf()*(3+1.0/3)))
	
	var ecc_c :float = 0.0
	var mean_c:float = 0.0
	var orb_period_c:float = 0.0
	
	if orbit_object_c == 2:
		ecc_c = rng.randf()/2 + rng.randf()/10/(Constants.SUN_MASS)
		mean_c = (1 + eccentricity_AB_pair) * mean_seperation_AB_pair * 3 * sqrt(rng.randf_range(1,3.5))
		orb_period_c = (mean_c**3 / ((A_mass + B_mass + stars[2].mass)/(Constants.SUN_MASS)))**0.5
		stars[2].object_orbit = Orbit.new(rng,mean_c * Constants.AU_IN_GAME_UNITS,ecc_c,orb_period_c * 365.25)
		return {"stars":stars}
	else:
		#another close generation
		var center_star:Star = stars[orbit_object_c]
		var new_star:Star = stars[2]
		
		var sub_orbit_center := FixedSystemMarker.new()
		sub_orbit_center.object_orbit = center_star.object_orbit
		
		center_star.referenz_object = sub_orbit_center
		new_star.referenz_object = sub_orbit_center
		
		
		ecc_c = rng.randf()**2 / 5
		mean_c = (mean_seperation_AB_pair * (1 - eccentricity_AB_pair)) / 3 * rng.randf_range(0.95,1.05)
		orb_period_c = (mean_c**3 / ((center_star.mass + stars[2].mass)/(Constants.SUN_MASS)))**0.5
		
		
		var new_orb_mean_base:float = mean_c / (center_star.mass + new_star.mass)
	
		var center_mean = new_orb_mean_base * new_star.mass
		var new_mean = new_orb_mean_base * center_star.mass
		
		
		var center_Orb = Orbit.new(rng,center_mean * Constants.AU_IN_GAME_UNITS, ecc_c, orb_period_c)
		var new_Orb = Orbit.new(rng,new_mean * Constants.AU_IN_GAME_UNITS, ecc_c, orb_period_c)
		
		
		new_Orb.mean_anomaly_at_epoch = A_Orb.mean_anomaly_at_epoch #- 180
		new_Orb.longitude_of_ascending_node = A_Orb.longitude_of_ascending_node - PI
		
		center_star.object_orbit = center_Orb
		new_star.object_orbit = new_Orb
		
		var distances := [min_d,min_d,mean_c * (1 - ecc_c)]
		distances[orbit_object_c] = mean_c * (1 - ecc_c)
		return {"stars":stars, "fixedNodes": [sub_orbit_center],"distances": distances}
		
