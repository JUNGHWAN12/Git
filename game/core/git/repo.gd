## 저장소 하나의 상태와 파일 접근.
## 작업 디렉터리(worktree)는 따로 저장하지 않고 World.fs 중 저장소 경로 아래 파일을 본다.
extends RefCounted


static func new_repo(path: String) -> Dictionary:
	return {
		"path": path,
		"objects": {},
		"heads": {},
		"remoteRefs": {},
		"head": {"kind": "branch", "name": "main"},
		"index": {},
		"remotes": {},
		"upstream": {},
	}


## cwd 또는 그 조상 폴더의 저장소. 없으면 빈 사전.
static func find(world: Dictionary) -> Dictionary:
	var repos: Dictionary = world["repos"]
	var dir: String = world["cwd"]
	while true:
		if repos.has(dir):
			return repos[dir]
		var cut := dir.rfind("/")
		if cut <= 0:
			return {}
		dir = dir.substr(0, cut)
	return {}


## 저장소 기준 상대 경로 → 내용.
static func worktree(world: Dictionary, repo: Dictionary) -> Dictionary:
	var prefix: String = repo["path"] + "/"
	var fs: Dictionary = world["fs"]
	var files := {}
	for path: String in fs:
		if path.begins_with(prefix):
			files[path.substr(prefix.length())] = fs[path]
	return files


static func write_file(world: Dictionary, repo: Dictionary, rel_path: String, content: String) -> void:
	world["fs"][repo["path"] + "/" + rel_path] = content


static func delete_file(world: Dictionary, repo: Dictionary, rel_path: String) -> void:
	world["fs"].erase(repo["path"] + "/" + rel_path)


## HEAD가 가리키는 커밋 해시. 아직 커밋이 없으면(unborn) 빈 문자열.
static func head_commit(repo: Dictionary) -> String:
	var head: Dictionary = repo["head"]
	if head["kind"] == "branch":
		return repo["heads"].get(head["name"], "")
	return head.get("hash", "")


## HEAD 커밋의 tree(경로 → blob 해시). unborn이면 빈 사전.
static func head_tree(repo: Dictionary) -> Dictionary:
	var hash := head_commit(repo)
	if hash.is_empty():
		return {}
	return repo["objects"][hash]["tree"]


static func blob_content(repo: Dictionary, hash: String) -> String:
	return repo["objects"][hash]["content"]
