extends StellarObject
class_name Star

enum Startypes {
	CLASS_A,
	CLASS_F,
	CLASS_G,
	CLASS_K,
	WHITE_DWARF,
	CLASS_M,
	BROWN_DWARF,
	GIANT,
	SPECIAL
}

enum LuminosityClasses {
	V, #mainsequence star
	VII, # White_drarf
	III, # giant
	IV #subgiant
}

var star_index:int = 0

var BasicClass:Startypes
var Specification_class:int = 0
var LuminosityClass:LuminosityClasses

var Luminosity:float # in solar equvalents
var Temperature:float 
var Radius:float #in solar eqivilents

func _get_description()->String:
	var value := obj_name + "  "
	value += Startypes.keys()[BasicClass] + "  "
	value += "%.2f" % [mass / Constants.SUN_MASS]
	return value
