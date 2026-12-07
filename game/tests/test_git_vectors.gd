extends "res://tests/test_case.gd"

## res://tests/vectors/*.json 의 모든 테스트 벡터를 실행한다.

const Runner := preload("res://tests/vector_runner.gd")
const VECTOR_DIR := "res://tests/vectors"


func test_all_vectors() -> void:
	var files: Array = []
	for file in DirAccess.get_files_at(VECTOR_DIR):
		if file.ends_with(".json"):
			files.append(file)
	files.sort()
	var names := {}
	var count := 0
	for file: String in files:
		var vectors := Runner.load_file(VECTOR_DIR.path_join(file))
		assert_true(not vectors.is_empty(), "벡터 파일을 읽지 못함: " + file)
		for vector: Dictionary in vectors:
			count += 1
			var vector_name: String = vector.get("name", "")
			if vector_name.is_empty() or names.has(vector_name):
				errors.append("%s::%s — 이름이 없거나 중복됨" % [file, vector_name])
			names[vector_name] = true
			for failure in Runner.run_vector(vector):
				errors.append("%s::%s — %s" % [file, vector_name, failure])
	print("VECTORS: %d" % count)
