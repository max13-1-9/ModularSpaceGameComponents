extends Node2D


var representing_object:StellarObject


func update_position()->void:
	position = representing_object.system_position / 6000
	#print(representing_object.obj_name + ":  " + str(global_position))
