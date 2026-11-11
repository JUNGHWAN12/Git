## 저장소 상태 계산과 `git status` 출력 형식 (docs/GIT_SIMULATOR_SPEC.md 4.2).
## compute()의 결과 구조는 UI(스테이징 패널)도 그대로 쓴다.
extends RefCounted

const Ignore := preload("res://core/git/ignore.gd")
const Messages := preload("res://core/git/messages.gd")
const Objects := preload("res://core/git/objects.gd")
const Repo := preload("res://core/git/repo.gd")

const SHORT_CODES := {"new file": "A", "modified": "M", "deleted": "D"}


## {"staged": [{"path", "change"}], "unstaged": [{"path", "change"}], "untracked": [경로]}
## change: "new file" | "modified" | "deleted". 각 목록은 경로순.
static func compute(world: Dictionary, repo: Dictionary) -> Dictionary:
	var head := Repo.head_tree(repo)
	var index: Dictionary = repo["index"]
	var worktree := Repo.worktree(world, repo)

	var staged: Array = []
	for path: String in _sorted_union(head, index):
		if not head.has(path):
			staged.append({"path": path, "change": "new file"})
		elif not index.has(path):
			staged.append({"path": path, "change": "deleted"})
		elif head[path] != index[path]["blob"]:
			staged.append({"path": path, "change": "modified"})

	var unstaged: Array = []
	var index_paths: Array = index.keys()
	index_paths.sort()
	for path: String in index_paths:
		if not worktree.has(path):
			unstaged.append({"path": path, "change": "deleted"})
		elif Objects.blob_hash(worktree[path]) != index[path]["blob"]:
			unstaged.append({"path": path, "change": "modified"})

	# 추적 중인 파일이 하나도 없는 폴더는 폴더 이름으로 접어서 보여준다.
	var tracked_dirs := {}
	for path: String in index_paths:
		var cut := path.find("/")
		while cut != -1:
			tracked_dirs[path.substr(0, cut)] = true
			cut = path.find("/", cut + 1)
	var patterns := Ignore.for_repo(world, repo)
	var untracked_set := {}
	for path: String in worktree:
		if index.has(path) or Ignore.is_ignored(patterns, path):
			continue
		var shown := path
		var cut := path.find("/")
		while cut != -1:
			if not tracked_dirs.has(path.substr(0, cut)):
				shown = path.substr(0, cut + 1)
				break
			cut = path.find("/", cut + 1)
		untracked_set[shown] = true
	var untracked: Array = untracked_set.keys()
	untracked.sort()
	return {"staged": staged, "unstaged": unstaged, "untracked": untracked}


## 긴 형식. for_commit=true면 `git commit`이 커밋할 것이 없을 때 보여주는 형태.
static func format_long(repo: Dictionary, st: Dictionary, for_commit: bool = false) -> String:
	var staged: Array = st["staged"]
	var unstaged: Array = st["unstaged"]
	var untracked: Array = st["untracked"]
	var unborn := Repo.head_commit(repo).is_empty()
	var head: Dictionary = repo["head"]
	var out := ""
	if head["kind"] == "branch":
		out += Messages.STATUS_ON_BRANCH % head["name"]
	else:
		out += Messages.STATUS_DETACHED % Objects.short(head["hash"])
	if unborn:
		out += "\n" + (Messages.STATUS_INITIAL_COMMIT if for_commit else Messages.STATUS_NO_COMMITS) + "\n"

	if not staged.is_empty():
		out += Messages.STATUS_STAGED_HEADER
		out += Messages.STATUS_HINT_UNSTAGE_UNBORN if unborn else Messages.STATUS_HINT_UNSTAGE
		out += _change_lines(staged) + "\n"
	if not unstaged.is_empty():
		var has_deleted := false
		for item: Dictionary in unstaged:
			if item["change"] == "deleted":
				has_deleted = true
		out += Messages.STATUS_UNSTAGED_HEADER
		out += Messages.STATUS_HINT_ADD_RM if has_deleted else Messages.STATUS_HINT_ADD
		out += Messages.STATUS_HINT_RESTORE
		out += _change_lines(unstaged) + "\n"
	if not untracked.is_empty():
		out += Messages.STATUS_UNTRACKED_HEADER
		for path: String in untracked:
			out += "\t%s\n" % path
		out += "\n"

	if not staged.is_empty():
		return out
	if not unstaged.is_empty():
		return out + Messages.STATUS_NO_CHANGES_ADDED
	if not untracked.is_empty():
		return out + Messages.STATUS_ONLY_UNTRACKED
	return out + (Messages.STATUS_NOTHING_UNBORN if unborn else Messages.STATUS_CLEAN)


## 짧은 형식 (`git status -s`): "XY 경로". X = 스테이징, Y = 작업 디렉터리.
static func format_short(st: Dictionary) -> String:
	var codes := {}
	for item: Dictionary in st["staged"]:
		codes[item["path"]] = [SHORT_CODES[item["change"]], " "]
	for item: Dictionary in st["unstaged"]:
		if not codes.has(item["path"]):
			codes[item["path"]] = [" ", " "]
		codes[item["path"]][1] = SHORT_CODES[item["change"]]
	var paths: Array = codes.keys()
	paths.sort()
	var out := ""
	for path: String in paths:
		out += "%s%s %s\n" % [codes[path][0], codes[path][1], path]
	for path: String in st["untracked"]:
		out += "?? %s\n" % path
	return out


static func _change_lines(items: Array) -> String:
	var out := ""
	for item: Dictionary in items:
		# 라벨은 12칸 고정: "new file:   ", "modified:   ", "deleted:    "
		out += "\t%s%s\n" % [(str(item["change"]) + ":").rpad(12), item["path"]]
	return out


static func _sorted_union(a: Dictionary, b: Dictionary) -> Array:
	var all := {}
	for key: String in a:
		all[key] = true
	for key: String in b:
		all[key] = true
	var keys: Array = all.keys()
	keys.sort()
	return keys
