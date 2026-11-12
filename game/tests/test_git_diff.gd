extends "res://tests/test_case.gd"

const Diff := preload("res://core/git/diff.gd")


func test_split_lines() -> void:
	assert_eq(Diff.split_lines(""), PackedStringArray())
	assert_eq(Diff.split_lines("a\n"), PackedStringArray(["a"]))
	assert_eq(Diff.split_lines("a\n\nb"), PackedStringArray(["a", "", "b"]))


func test_line_stats() -> void:
	var blue := "종류: 분수\n\n색: 파랑\n\n층수: 1\n\n장식: 꽃\n"
	assert_eq(Diff.line_stats("", blue), {"ins": 7, "del": 0})
	assert_eq(Diff.line_stats(blue, ""), {"ins": 0, "del": 7})
	assert_eq(Diff.line_stats(blue, blue.replace("파랑", "빨강")), {"ins": 1, "del": 1})
	assert_eq(Diff.line_stats("종류: 노점\n", "종류: 노점\nd\n"), {"ins": 1, "del": 0})
	assert_eq(Diff.line_stats("a\nb", "a\nb\nc"), {"ins": 1, "del": 0})
	assert_eq(Diff.line_stats("", ""), {"ins": 0, "del": 0})
