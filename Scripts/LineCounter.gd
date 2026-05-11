extends Node

func _ready():
	var target_folder = "res://scripts"
	var total_lines = count_lines_in_folder(target_folder)

	print("Total lines of code:", total_lines)

func count_lines_in_folder(path: String) -> int:
	var total := 0

	var dir = DirAccess.open(path)
	if dir == null:
		push_error("Could not open folder: " + path)
		return 0

	dir.list_dir_begin()

	while true:
		var file_name = dir.get_next()

		if file_name == "":
			break

		if file_name.begins_with("."):
			continue

		var full_path = path.path_join(file_name)

		if dir.current_is_dir():
			total += count_lines_in_folder(full_path)
		elif file_name.ends_with(".gd"):
			total += count_lines_in_file(full_path)

	dir.list_dir_end()

	return total

func count_lines_in_file(path: String) -> int:
	var file = FileAccess.open(path, FileAccess.READ)

	if file == null:
		return 0

	var count := 0

	while not file.eof_reached():
		var line = file.get_line().strip_edges()

		if line == "":
			continue

		if line.begins_with("#"):
			continue

		count += 1

	return count
