extends Node



func load_json(path:String)->Dictionary:
	
	if FileAccess.file_exists(path):
		var data = {}
		var file := FileAccess.open(path, FileAccess.READ)
		
		data = JSON.parse_string(file.get_as_text())
		
		if data is Dictionary:
			return data
		else:
			print("Error reading file")
			return {}
	else:
		print("FILE DOES NOT EXIST!!")
		return {}
