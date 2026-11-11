extends "res://tests/test_case.gd"

## 테스트 벡터 실행기 자체를 검증한다.

const Runner := preload("res://tests/vector_runner.gd")


func test_passing_vector() -> void:
	var v := {"name": "init", "setup": ["@write 광장/분수.txt 종류=분수 색=파랑"], "run": "git init",
		"expect": {"exitCode": 0, "stdout": "Initialized empty Git repository in /home/player/마을/.git/\n",
			"worktree": {"광장/분수.txt": "종류: 분수\n\n색: 파랑\n", "없음.txt": null}, "index": {}, "events": ["RepoInitialized"]}}
	assert_eq(Runner.run_vector(v), PackedStringArray())


func test_mismatches_are_reported() -> void:
	var v := {"name": "bad", "setup": [], "run": "git init",
		"expect": {"exitCode": 1, "stdout": "x", "errorCode": "E_X", "worktree": {"a.txt": "1"}, "events": []}}
	assert_eq(Runner.run_vector(v).size(), 5)


func test_failing_setup_line_fails_vector() -> void:
	var v := {"name": "setup", "setup": ["git status"], "run": "git init", "expect": {"exitCode": 0}}
	assert_eq(Runner.run_vector(v).size(), 1)


func test_write_merges_and_raw_and_delete() -> void:
	var v := {"name": "fs", "setup": ["@write a.txt 종류=집 색=파랑", "@write a.txt 색=빨강", "@raw b.txt 1\n2", "@raw c.txt", "@raw d.txt x", "@delete d.txt"],
		"run": "git init", "expect": {"exitCode": 0,
			"worktree": {"a.txt": "종류: 집\n\n색: 빨강\n", "b.txt": "1\n2", "c.txt": "", "d.txt": null}}}
	assert_eq(Runner.run_vector(v), PackedStringArray())


func test_hash_normalization() -> void:
	assert_eq(Runner.normalize("[main a8b87c7] x\ncommit a8b87c7db56f22954bec7ad454d428d3dac76fc0\n"), "[main <h>] x\ncommit <H>\n")
