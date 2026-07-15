extends Resource
class_name StarSystem

enum orb_types {
	Asteroid_Belt,
	Terrestrial_Planet,
	Chunk,
	Gas_Giant,
	Superjovian,
	Empty_Orbit,
	Interloper,
	Trojan,
	Double_Planet,
	Captured_Body}


@export var SystemSeed:int = 0

var system_center:Dictionary[String,Array] = {}
var planets:Array[StellarObject] = []
var Obj_name_ID_list := {}

func _init(sys_seed:int, system_name:String) -> void:
	SystemSeed = sys_seed
	var rng := RandomNumberGenerator.new()
	rng.seed = SystemSeed
	
	#region Star Generation
	var star_generator := StarGenerator.new()
	system_center = star_generator.generate_new_stars(rng)
	
	var suffix :String = "ABCDEF"
	var pre_star_list = system_center["stars"]
	
	
	for star_index in range(pre_star_list.size()):
		var st_name = system_name + suffix[star_index]
		pre_star_list[star_index].obj_name = st_name
		
		Obj_name_ID_list[st_name] = [0,star_index]
		
	#endregion
	
	
	
	
	var planets_orbits :Array[Array] = []
	
	var stars_min_dists: Array = system_center.get("distances",[0,0,0,0])
	
	
	
	var planet_enumerator_list := ["I","II", "III", "IV", "V", "VI", "VII", "VIII", "IX", "X", "XI", "XII", "XIII", "XIV", "XV", "XVI"]
	#region planets
	var a = 0
	for star in pre_star_list:
		var potential_orbits = generateOrbit_number(rng,star)
		var orbit_distances:PackedFloat64Array = generate_orbit_distances(potential_orbits, rng, star)
		var possible_orbits := remove_impossible_orbits(rng, orbit_distances, star, stars_min_dists[a])
		var inner_zone_limit:float = 4 * star.Luminosity ** 0.5
		
		
		var planet_number:int = 0
		for orb in possible_orbits:
			var type:orb_types = 0
			if orb < inner_zone_limit:
				type = get_inner_types(rng)
			else:
				type = get_inner_types(rng)
			
			
			
			var object:SurfaceObject = SurfaceObject.new()
			object.obj_name = "NoObject"
			
			
			match type:
				orb_types.Chunk:
					object = Generators.chunc_generator.generate_new_chunk(rng, orb < inner_zone_limit)
				orb_types.Terrestrial_Planet:
					object = Generators.terrestrial_generator.generate_new_Terrestrial(rng, orb < inner_zone_limit)
				orb_types.Gas_Giant:
					object = Generators.gas_giant_generator.generate_new_GasGiant(rng, orb < inner_zone_limit)
				orb_types.Superjovian:
					object = Generators.superjorvian_generator.generate_new_Superjovian(rng, rng.randf_range(1,5))
			
			if object.obj_name == "NoObject":
				continue
	
			object.obj_name = star.obj_name + " " + planet_enumerator_list [planet_number]
			
			
			give_object_orbit(rng,object, orb,star)
			
			planets.append(object)
			
			
			
			
			
			if type != orb_types.Empty_Orbit:
				planet_number += 1
		
		
		a += 1
	#endregion



#region Generation

func generate_system_age(rng:RandomNumberGenerator, star:Star, input_age:float)->float:
	var relativ_age:float = 0
	var luminosity_factor:float = 1
	match star.BasicClass:
		Star.Startypes.CLASS_A:
			if star.Specification_class < 5:
				relativ_age = rng.randf_range(0.1,0.6)
			else:
				relativ_age = rng.randf_range(0.2,1.2)
				luminosity_factor -= rng.randf_range(-0.2,0.2)
		
		Star.Startypes.CLASS_F:
			if star.Specification_class < 5:
				relativ_age = rng.randf_range(0.3,3.2)
				luminosity_factor -= rng.randf_range(-0.4,0.5)
				
			else:
				relativ_age = rng.randf_range(0.5,5)
				luminosity_factor -= rng.randf_range(-0.4,0.5)
		
		Star.Startypes.CLASS_G:
			relativ_age = rng.randf_range(1,10)
			if star.Specification_class < 5:
				luminosity_factor -= rng.randf_range(-0.4,0.5)
			else:
				luminosity_factor -= rng.randf_range(-0.4,0.3)
		
		Star.Startypes.CLASS_K:
			if star.Specification_class < 5:
				relativ_age = rng.randf_range(1,10)
				luminosity_factor -= rng.randf_range(-0.2,0.05)
				
			else:
				relativ_age = rng.randf_range(1,10)
				luminosity_factor -= rng.randf_range(-0.1,0.0)
		
		Star.Startypes.CLASS_M:
			relativ_age = rng.randf_range(1,10)

		Star.Startypes.WHITE_DWARF:
			relativ_age = rng.randf_range(1,10)
			
		Star.Startypes.BROWN_DWARF:
			relativ_age = rng.randf_range(1,10)
		
		_:
			relativ_age = 0.1
	
	if input_age != 0:
		relativ_age = min(input_age, relativ_age)
	else:
		star.Luminosity *= luminosity_factor
	
	
	return relativ_age

func generateOrbit_number(rng:RandomNumberGenerator, star:Star)->int:
	var system_abundence_value = generate_system_age(rng,star,0) + rng.randi_range(0,20)
	
	var system_abundence:int = 0
	if system_abundence_value < 10:
		system_abundence = 2
	elif system_abundence_value < 13:
		system_abundence = 1
	elif system_abundence_value < 19:
		system_abundence = 0
	elif system_abundence_value < 22:
		system_abundence = -1
	else:
		system_abundence = -3

	var additional_orbit_factor:float = -system_abundence
	
	match star.BasicClass:
		Star.Startypes.CLASS_K:
			additional_orbit_factor += 1
		Star.Startypes.CLASS_M:
			if star.Specification_class < 5:
				additional_orbit_factor += 2
			else:
				additional_orbit_factor += 3
		Star.Startypes.BROWN_DWARF:
			additional_orbit_factor -= 5

	var orbit_number :int = 0
	var determind_orbits: int = rng.randi_range(1,10)
	
	var orb_class := rng.randf() + additional_orbit_factor/10
	if orb_class < 0.1:
		orbit_number = 10 + determind_orbits
	elif orb_class < 0.5:
		orbit_number = 5 + determind_orbits
	elif orb_class < 0.7:
		orbit_number = determind_orbits
	elif orb_class < 0.9:
		orbit_number = int(float(rng.randi_range(1,10)) / 2 * rng.randi_range(1,5))
	else:
		orbit_number = 0

	return orbit_number

func generate_orbit_distances(num_orb:int, rng:RandomNumberGenerator, star:Star)->PackedFloat64Array:
	var dists:PackedFloat64Array = [0.05 * (star.mass / Constants.SUN_MASS)**2 * rng.randf_range(1,10)]
	
	for i in range(num_orb - 1):
		dists.append(dists[-1] * (1.1+(rng.randf_range(0.1,1))))
	
	return dists

func remove_impossible_orbits(rng:RandomNumberGenerator, orbits:PackedFloat64Array, star:Star, star_orbit_distance:float) -> PackedFloat64Array:
	var to_hot_distance:float = max(0.025 * star.Luminosity**0.5, star.Radius * Constants.SOL_RADIUS_IN_GAME_UNITS / Constants.AU_IN_GAME_UNITS)
	if star.BasicClass == Star.Startypes.WHITE_DWARF:
		to_hot_distance = rng.randf_range(1,6)
	
	var to_far = star_orbit_distance / 3
	
	var new_list:PackedFloat64Array= []
	for i in orbits:
		if i > to_hot_distance and i < to_far:
			new_list.append(i)
	
	return new_list

func get_inner_types(rng:RandomNumberGenerator)->orb_types:
	
	var value := rng.randf()
	
	if value < 0.18:
		return orb_types.Asteroid_Belt
	elif value < 0.62:
		return orb_types.Terrestrial_Planet
	elif value < 0.71:
		return orb_types.Chunk
	elif value < 0.82:
		return orb_types.Gas_Giant
	elif value < 0.86:
		return orb_types.Superjovian
	elif value < 0.96:
		return orb_types.Empty_Orbit
	elif value < 0.97:
		return orb_types.Interloper
	elif value < 0.98:
		return orb_types.Trojan
	elif value < 0.99:
		return orb_types.Double_Planet
	else:
		return orb_types.Captured_Body
	
	
	return orb_types.Empty_Orbit

func get_outer_types(rng:RandomNumberGenerator)->orb_types:
	
	var value := rng.randf()
	
	if value < 0.15:
		return orb_types.Asteroid_Belt
	elif value < 0.23:
		return orb_types.Terrestrial_Planet
	elif value < 0.35:
		return orb_types.Chunk
	elif value < 0.74:
		return orb_types.Gas_Giant
	elif value < 0.84:
		return orb_types.Superjovian
	elif value < 0.94:
		return orb_types.Empty_Orbit
	elif value < 0.95:
		return orb_types.Interloper
	elif value < 0.97:
		return orb_types.Trojan
	elif value < 0.99:
		return orb_types.Double_Planet
	else:
		return orb_types.Captured_Body
	
	
	return orb_types.Empty_Orbit

func give_object_orbit(rng:RandomNumberGenerator,object:StellarObject, orb:float, star:Star)->void:
	var orbital_period := (orb**3 / ((object.mass + star.mass)/Constants.SUN_MASS))** 0.5
	
	var ecc := rng.randf_range(0.05,0.35)
	
	
	
	var new_orbit:= Orbit.new(rng,orb * Constants.AU_IN_GAME_UNITS,ecc,orbital_period)
	object.object_orbit = new_orbit
	object.referenz_object = star

#endregion

func update_entire_system(current_time:float)->void:
	var fixed_points : Array = system_center.get("fixedNodes",[])
	var stars:Array = system_center.get("stars",[])
	
	for i in fixed_points:
		i.update_position(current_time)
	
	for st in stars:
		st.update_position(current_time)
	
	for pl in planets:
		pl.update_position(current_time)

func _to_string() -> String:
	var value:=""
	for st in system_center["stars"]:
		value += st._get_description() + "\n"
		for pl in planets:
			if pl.referenz_object == st:
				value += "   " + pl._get_description() + "\n"
	
	return value
