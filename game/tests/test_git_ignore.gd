extends "res://tests/test_case.gd"

const Ignore := preload("res://core/git/ignore.gd")


func test_parse_skips_comments_and_blanks() -> void:
	assert_eq(Ignore.parse("*.log\n\n# 주석\n 비밀/ \n메모.txt\n"), PackedStringArray(["*.log", "비밀/", "메모.txt"]))


func test_patterns() -> void:
	var p := PackedStringArray(["*.log", "비밀/", "메모.txt", "광장/창고/"])
	for path: String in ["x.log", "광장/y.log", "비밀/a.txt", "시장/비밀/b.txt", "메모.txt", "광장/메모.txt", "광장/창고/상자.txt"]:
		assert_true(Ignore.is_ignored(p, path), path)
	for path: String in ["x.txt", "비밀", "광장/비밀", "메모.txt.bak", "시장/창고/상자.txt", "log", "광장/분수.txt"]:
		assert_true(not Ignore.is_ignored(p, path), path)
