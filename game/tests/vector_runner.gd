## 테스트 벡터 실행기. 형식은 res://tests/vectors/README.md 참고.
## 벡터 = {"name", "setup": [줄...], "run": 줄, "expect": {...}}
extends RefCounted

const BuildingFile := preload("res://core/building_file.gd")
const Git := preload("res://core/git/git.gd")
const Invariants := preload("res://core/git/invariants.gd")
const Parser := preload("res://core/git/parser.gd")
const Repo := preload("res://core/git/repo.gd")
const World := preload("res://core/git/world.gd")


## 벡터 파일(JSON 배열)을 읽는다. 읽지 못하면 빈 배열.
static func load_file(path: String) -> Array:
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(path))
	if parsed is Array:
		return parsed
	return []


## 실제 출력의 해시를 자리표시자로 바꾼다: 40자리 → <H>, 7자리 → <h>.
static func normalize(text: String) -> String:
	var full := RegEx.create_from_string("\\b[0-9a-f]{40}\\b")
	var short := RegEx.create_from_string("\\b[0-9a-f]{7}\\b")
	return short.sub(full.sub(text, "<H>", true), "<h>", true)


## 벡터 하나를 실행하고 실패 설명 목록을 돌려준다 (통과면 빈 배열).
static func run_vector(vector: Dictionary) -> PackedStringArray:
	var failures := PackedStringArray()
	var world := World.create()
	for line: String in vector.get("setup", []):
		var setup_result := _exec(world, line)
		if setup_result["exit_code"] != 0:
			failures.append("setup 실패 (exit %d): %s — %s" % [setup_result["exit_code"], line, str(setup_result["stderr"]).strip_edges()])
			return failures
		if not _invariants_hold(world, line, failures):
			return failures
	var result := _exec(world, vector["run"])
	if not _invariants_hold(world, vector["run"], failures):
		return failures
	_check(world, result, vector.get("expect", {}), failures)
	return failures


static func _invariants_hold(world: Dictionary, line: String, failures: PackedStringArray) -> bool:
	var problems := Invariants.check(world)
	if problems.is_empty():
		return true
	failures.append("불변식 위반 (%s): %s" % [line, "; ".join(problems)])
	return false


## 한 줄 실행. '@'로 시작하면 파일 조작, 아니면 Git.run.
static func _exec(world: Dictionary, line: String) -> Dictionary:
	if not line.begins_with("@"):
		return Git.run(world, line)
	var parts := line.split(" ", false, 2)
	if parts.size() < 2:
		return Git.fail(2, "E_VECTOR", "경로가 없는 @ 줄: %s\n" % line)
	var path: String = world["cwd"] + "/" + parts[1]
	var fs: Dictionary = world["fs"]
	match parts[0]:
		"@write":
			var props := {}
			if fs.has(path):
				var old := BuildingFile.parse(fs[path])
				if old["ok"]:
					props = old["props"]
			var tokens: PackedStringArray = Parser.tokenize(parts[2] if parts.size() > 2 else "")["tokens"]
			for token in tokens:
				var eq := token.find("=")
				if eq <= 0:
					return Git.fail(2, "E_VECTOR", "키=값 형식이 아님: %s\n" % token)
				props[token.substr(0, eq)] = token.substr(eq + 1)
			fs[path] = BuildingFile.serialize(props)
		"@raw":
			fs[path] = (parts[2] if parts.size() > 2 else "").replace("\\n", "\n")
		"@delete":
			fs.erase(path)
		_:
			return Git.fail(2, "E_VECTOR", "모르는 @ 줄: %s\n" % line)
	return Git.ok()


static func _check(world: Dictionary, result: Dictionary, expect: Dictionary, failures: PackedStringArray) -> void:
	if expect.has("exitCode") and int(expect["exitCode"]) != int(result["exit_code"]):
		failures.append("exitCode 기대 %d, 실제 %d (stderr: %s)" % [int(expect["exitCode"]), result["exit_code"], str(result["stderr"]).strip_edges()])
	var expected_code: String = expect.get("errorCode", "")
	if expected_code != result["error_code"]:
		failures.append("errorCode 기대 %s, 실제 %s" % [var_to_str(expected_code), var_to_str(result["error_code"])])
	for stream: String in ["stdout", "stderr"]:
		var actual := normalize(result[stream])
		if expect.has(stream) and expect[stream] != actual:
			failures.append("%s 기대 %s, 실제 %s" % [stream, var_to_str(expect[stream]), var_to_str(actual)])
		for part: String in expect.get(stream + "Contains", []):
			if not actual.contains(part):
				failures.append("%s 에 %s 가 없음. 실제 %s" % [stream, var_to_str(part), var_to_str(actual)])
	if expect.has("events"):
		var types: Array = []
		for event: Dictionary in result["events"]:
			types.append(event["type"])
		_compare("events", expect["events"], types, failures)

	if expect.has("worktree"):
		var wanted: Dictionary = expect["worktree"]
		var fs: Dictionary = world["fs"]
		for rel: String in wanted:
			var actual_content: Variant = fs.get(world["cwd"] + "/" + rel)
			if typeof(wanted[rel]) != typeof(actual_content) or wanted[rel] != actual_content:
				failures.append("worktree %s 기대 %s, 실제 %s" % [rel, var_to_str(wanted[rel]), var_to_str(actual_content)])

	var repo := Repo.find(world)
	if repo.is_empty():
		if expect.has("index") or expect.has("head") or expect.has("log") or expect.has("statusShort"):
			failures.append("저장소가 없어 index/head/log/statusShort를 검사할 수 없음")
		return
	if expect.has("index"):
		var index_contents := {}
		var index: Dictionary = repo["index"]
		for path: String in index:
			index_contents[path] = Repo.blob_content(repo, index[path]["blob"])
		_compare("index", expect["index"], index_contents, failures)
	if expect.has("head"):
		var head_contents := {}
		var tree := Repo.head_tree(repo)
		for path: String in tree:
			head_contents[path] = Repo.blob_content(repo, tree[path])
		_compare("head", expect["head"], head_contents, failures)
	if expect.has("log"):
		var messages: Array = []
		var hash := Repo.head_commit(repo)
		while not hash.is_empty():
			var commit: Dictionary = repo["objects"][hash]
			messages.append(commit["message"])
			var parents: Array = commit["parents"]
			hash = parents[0] if not parents.is_empty() else ""
		_compare("log", expect["log"], messages, failures)
	if expect.has("statusShort"):
		var status: String = Git.run(world, "git status -s")["stdout"]
		if status != expect["statusShort"]:
			failures.append("statusShort 기대 %s, 실제 %s" % [var_to_str(expect["statusShort"]), var_to_str(status)])


## 사전·배열을 키 순서와 무관하게 비교한다.
static func _compare(label: String, expected: Variant, actual: Variant, failures: PackedStringArray) -> void:
	var expected_text := JSON.stringify(expected, "", true)
	var actual_text := JSON.stringify(actual, "", true)
	if expected_text != actual_text:
		failures.append("%s 기대 %s, 실제 %s" % [label, expected_text, actual_text])
