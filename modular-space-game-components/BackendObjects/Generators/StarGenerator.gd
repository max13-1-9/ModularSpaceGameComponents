extends Resource
class_name StarGenerator

@export var max_stars_per_system:int = 3
@export var Startype_Values: Dictionary [Star.Startypes, float] = {}





func get_base_stars(rng:RandomNumberGenerator)->Array[Star]:
	var initial_star := Star.new()
	initial_star.BasicClass = get_matching_type(rng.randf_range(0,100))
	initial_star.Specification_class = randi_range(0,9)
	
	#region Binary
	var starlist:Array[Star] = []
	for i in range(max_stars_per_system):
		if rng.randf() > 0.7:
			starlist.append(Star.new())
		else:
			break
	#endregion
	
	if starlist.size() == 1:
		return [initial_star]
	
	
	for i in range(1, starlist.size() - 1):
		if rng.randf() > 0.2:
			starlist[i].BasicClass = get_matching_type(rng.randf_range(0,100))
			if Startype_Values[starlist[i].BasicClass] < Startype_Values[starlist[i].BasicClass] or starlist[i].BasicClass == Star.Startypes.GIANT:
				starlist[i].BasicClass = Star.Startypes.BROWN_DWARF
		else:
			starlist[i].BasicClass = initial_star.BasicClass
		
		starlist[i].Specification_class = randi_range(0,9)
		
	return starlist









func generate_new_stars(rng:RandomNumberGenerator)->Array[Star]:
	var all_stars_and_types := get_base_stars(rng)
	
	return []


func get_matching_type(value:float)->Star.Startypes:
	
	for i in Startype_Values.keys():
		var star_type_value := Startype_Values[i]
		if star_type_value > value:
			return i
	
	# should never happen
	return Star.Startypes.CLASS_A
