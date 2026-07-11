extends Node

var st:= StarGenerator.new()

var starcenter :Dictionary[String,Array] = {}
var time:float = 0

func _ready() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 9 #4
	starcenter = st.generate_new_stars(rng)
	
	$Node2D.position = Vector2(500,500)


func _process(delta: float) -> void:
	time += delta * 5
	
	var fixed_points : Array = starcenter.get("fixedNodes",[])
	var stars:Array = starcenter.get("stars",[])
	
	for i in fixed_points:
		i.update_position(time)
	
	
	for st in stars:
		st.update_position(time)
		$Node2D.get_child(st.star_index).position = st.system_position/1000 - Vector2(20,20)
		match st.star_index:
			0:
				$Line2D.add_point($Node2D.get_child(st.star_index).global_position + Vector2(20,20))
			1:
				$Line2D2.add_point($Node2D.get_child(st.star_index).global_position + Vector2(20,20))
			2:
				$Line2D3.add_point($Node2D.get_child(st.star_index).global_position + Vector2(20,20))
		
		
		
		#print(i,stars[i].get_current_position(time))
