extends Node

func _ready():
	var output_path = "res://all_my_game_code.txt"
	var file = FileAccess.open(output_path, FileAccess.WRITE)
	
	if file:
		# Start the deep search from the root folder
		search_and_save("res://", file)
		file.close() # Important: This "locks in" the data
		print("FINISHED! Every script found has been saved.")
	else:
		print("ERROR: Could not create the file.")

func search_and_save(path, output_file):
	var dir = DirAccess.open(path)
	if dir:
		dir.list_dir_begin()
		var item_name = dir.get_next()
		
		while item_name != "":
			# Ignore hidden Godot system folders
			if item_name == "." or item_name == ".." or item_name == ".godot":
				item_name = dir.get_next()
				continue
				
			var full_path = path + "/" + item_name
			if dir.current_is_dir():
				# If it's a folder, look inside it!
				search_and_save(full_path, output_file)
			else:
				# If it's a script file, save it!
				if item_name.ends_with(".gd"):
					var f = FileAccess.open(full_path, FileAccess.READ)
					if f:
						output_file.store_string("\n\n--- LOCATION: " + full_path + " ---\n\n")
						output_file.store_string(f.get_as_text())
						print("Saved: " + item_name)
			
			item_name = dir.get_next()
