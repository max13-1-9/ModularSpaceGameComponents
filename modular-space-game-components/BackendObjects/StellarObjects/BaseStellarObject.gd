extends Resource
class_name StellarObject



@export var obj_name:String
@export var mass:float = 0
@export var system_position:Vector2   #1 unit = 1000km


## if empty referenz_point will be (0,0)
@export var referenz_object:StellarObject

## the Object will move ecording to the Orbit if none the object won't move
@export var object_orbit:Orbit
