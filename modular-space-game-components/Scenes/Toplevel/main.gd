extends Node

var system :StarSystem
var time:float = 0

func _ready() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 9 #4
	var load_obj_szene:PackedScene = load("res://Scenes/GameObjects/SystemObjects/SystemObject.tscn")
	
	system = StarSystem.new(randi(),"TestSystem")
	print(system)
	
	
	for st in system.system_center["stars"]:
		var ins := load_obj_szene.instantiate()
		ins.representing_object = st
		ins.scale = Vector2.ONE * 0.15
		$SystemObjects.add_child(ins)
	
	
	for pl in system.planets:
		var ins := load_obj_szene.instantiate()
		ins.representing_object = pl
		ins.scale = Vector2.ONE * 0.05
		$SystemObjects.add_child(ins)
	


func _process(delta: float) -> void:
	time += delta * 1.0/365
	
	system.update_entire_system(time)
	for i in $SystemObjects.get_children():
		i.update_position()
