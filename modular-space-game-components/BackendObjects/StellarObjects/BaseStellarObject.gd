extends Resource
class_name StellarObject



@export var obj_name:String
@export var mass:float = 0
@export var system_position:Vector2 = Vector2.ZERO #1 unit = 1000km


## if empty referenz_point will be (0,0)
@export var referenz_object:StellarObject

## the Object will move ecording to the Orbit if none the object won't move
@export var object_orbit:Orbit
@export var visible:bool = true

func get_current_position(time_since_start:float)->Vector2:
	var ref_valid = is_instance_valid(referenz_object)
	var orb_valid = is_instance_valid(object_orbit)
	
	if ref_valid and orb_valid:
		return referenz_object.system_position + object_orbit.get_position_in_time(time_since_start)
	elif ref_valid:
		return referenz_object.system_position
	elif orb_valid:
		return object_orbit.get_position_in_time(time_since_start)
	else:
		return Vector2.ZERO

func update_position(current_time:float)->void:
	var ref_valid = is_instance_valid(referenz_object)
	var orb_valid = is_instance_valid(object_orbit)
	
	if ref_valid and orb_valid:
		system_position = referenz_object.system_position + object_orbit.get_position_in_time(current_time)
	elif ref_valid:
		system_position = referenz_object.system_position
	elif orb_valid:
		system_position = object_orbit.get_position_in_time(current_time)
	else:
		system_position = Vector2.ZERO
