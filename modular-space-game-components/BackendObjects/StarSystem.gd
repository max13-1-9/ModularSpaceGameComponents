extends Resource
class_name StarSystem

@export var SystemSeed:int = 0



var SystemCenterMarker = FixedSystemMarker.new()

var Stars:Array[Star]



func Generate_Stars()->void:
	var rng := RandomNumberGenerator.new()
	rng.seed = SystemSeed
