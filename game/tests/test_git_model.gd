extends "res://tests/test_case.gd"

const Objects := preload("res://core/git/objects.gd")
const World := preload("res://core/git/world.gd")
const Repo := preload("res://core/git/repo.gd")
const Invariants := preload("res://core/git/invariants.gd")


func test_blob_hash_is_sha1_of_blob_nul_content() -> void:
	assert_eq(Objects.blob_hash(""), "48ede76ef68a65b7292840b4ad4d1f111359d82a")
	assert_eq(Objects.blob_hash("종류: 벤치\n"), "7977b88fb6809a96423a956e6e7adf2d48442812")


func test_commit_hash_is_deterministic_and_pinned() -> void:
	var root := {"type": "commit", "tree": {"광장/벤치.txt": "7977b88fb6809a96423a956e6e7adf2d48442812"},
		"parents": [], "message": "벤치 추가", "author": "플레이어 <player@versionland.example>", "time": 1772409660}
	assert_eq(Objects.commit_hash(root), "a8b87c7db56f22954bec7ad454d428d3dac76fc0")
	var child := {"type": "commit", "tree": {}, "parents": ["a8b87c7db56f22954bec7ad454d428d3dac76fc0"],
		"message": "벤치 철거", "author": "단비 <danbi@versionland.example>", "time": 1772409720}
	assert_eq(Objects.commit_hash(child), "0de8d3742da8680c5d553174bfb994edf9703e91")
	assert_eq(Objects.short("a8b87c7db56f22954bec7ad454d428d3dac76fc0"), "a8b87c7")


func test_tree_order_does_not_change_hash() -> void:
	var a := {"type": "commit", "tree": {"가.txt": "1", "나.txt": "2"}, "parents": [], "message": "m", "author": "a", "time": 1}
	var b := {"type": "commit", "tree": {"나.txt": "2", "가.txt": "1"}, "parents": [], "message": "m", "author": "a", "time": 1}
	assert_eq(Objects.commit_hash(a), Objects.commit_hash(b))


func test_world_defaults_and_serializable() -> void:
	var w := World.create()
	assert_eq(w["cwd"], "/home/player/마을")
	assert_eq(w["clock"], 1772409600)
	assert_eq(w["config"]["user.name"], "플레이어")
	assert_eq(JSON.parse_string(JSON.stringify(w))["cwd"], "/home/player/마을")
	assert_eq(World.create({"user_name": "단비"})["config"]["user.name"], "단비")


func test_repo_find_and_worktree_view() -> void:
	var w := World.create()
	assert_true(Repo.find(w).is_empty())
	w["fs"]["/home/player/마을/광장/분수.txt"] = "x\n"
	w["fs"]["/home/player/다른곳/a.txt"] = "y\n"
	var r := Repo.new_repo("/home/player/마을")
	w["repos"][r["path"]] = r
	assert_eq(Repo.find(w)["path"], "/home/player/마을")
	assert_eq(Repo.worktree(w, r), {"광장/분수.txt": "x\n"})
	assert_eq(Repo.head_commit(r), "")
	Repo.write_file(w, r, "a.txt", "1\n")
	Repo.delete_file(w, r, "광장/분수.txt")
	assert_eq(Repo.worktree(w, r), {"a.txt": "1\n"})
	w["cwd"] = "/home/player/마을/광장"
	assert_eq(Repo.find(w)["path"], "/home/player/마을")


func test_invariants_catch_dangling_ref() -> void:
	var w := World.create()
	var r := Repo.new_repo("/home/player/마을")
	w["repos"][r["path"]] = r
	assert_eq(Invariants.check(w).size(), 0, "unborn main은 정상")
	r["heads"]["main"] = "ffffffffffffffffffffffffffffffffffffffff"
	assert_true(Invariants.check(w).size() > 0)
