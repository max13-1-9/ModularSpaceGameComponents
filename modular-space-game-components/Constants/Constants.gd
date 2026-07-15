extends Node

#region distance
const GAME_UNITS_IN_KM:float = 1000
const AU_IN_GAME_UNITS:float = 149597
const SOL_RADIUS_IN_GAME_UNITS: float = 696.342
#endregion


#region mass
const EARTH_MASS:float = 5.9722e24
const EARTH_DENSITY:float = 5.513
const SUN_MASS:float = 1.9885e30
#endregion

#region IMPORTANT
var Stellar_Object_ID_counter:int = 0:
	get():
		Stellar_Object_ID_counter += 1
		return Stellar_Object_ID_counter - 1


#endregion
