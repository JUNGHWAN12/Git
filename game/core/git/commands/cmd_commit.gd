## git commit -m "<msg>" / -a / -am (docs/GIT_SIMULATOR_SPEC.md 4.4)
## 커밋은 index 전체의 스냅샷이다. 충돌 표시자가 남아 있어도 막지 않는다.
extends RefCounted

const Diff := preload("res://core/git/diff.gd")
const Messages := preload("res://core/git/messages.gd")
const Objects := preload("res://core/git/objects.gd")
const Repo := preload("res://core/git/repo.gd")
const Result := preload("res://core/git/result.gd")
const Status := preload("res://core/git/status.gd")


static func run(world: Dictionary, args: PackedStringArray) -> Dictionary:
	var all := false
	var has_message := false
	var paragraphs := PackedStringArray()
	var i := 0
	while i < args.size():
		var arg := args[i]
		if arg == "-a" or arg == "--all":
			all = true
		elif arg == "-m" or arg == "-am" or arg == "--message":
			if i + 1 >= args.size():
				return Result.fail(129, "E_OPTION_VALUE", Messages.OPTION_NEEDS_VALUE % ("message" if arg == "--message" else "m"))
			all = all or arg == "-am"
			has_message = true
			paragraphs.append(args[i + 1])
			i += 1
		elif arg.begins_with("-m") or arg.begins_with("-am"):
			# -m"메시지" 처럼 붙여 쓴 형태 (실제 Git도 받는다).
			all = all or arg.begins_with("-am")
			has_message = true
			paragraphs.append(arg.substr(3 if arg.begins_with("-am") else 2))
		elif arg.begins_with("-"):
			return Result.fail(129, "E_UNSUPPORTED_OPTION", Messages.UNKNOWN_OPTION % arg.lstrip("-"))
		else:
			return Result.fail(1, "E_UNSUPPORTED", Messages.KO_SEALED % "commit <파일>")
		i += 1

	var repo := Repo.find(world)
	var index: Dictionary = repo["index"]
	var index_before := index.duplicate(true)
	# 1. -a: 추적 중인 파일의 수정·삭제를 스테이징한다. 새 파일은 넣지 않는다.
	if all:
		var worktree := Repo.worktree(world, repo)
		for path: String in index.keys():
			if worktree.has(path):
				index[path] = {"kind": "normal", "blob": Objects.put_blob(repo, worktree[path])}
			else:
				index.erase(path)

	# 2. 커밋할 것이 없으면 status를 보여주고 끝낸다.
	var head_tree := Repo.head_tree(repo)
	var changed := _changed_paths(head_tree, index)
	if changed.is_empty():
		var st := Status.compute(world, repo)
		return Result.fail(1, "E_NOTHING_TO_COMMIT", "", Status.format_long(repo, st, true))

	# 3~4. 메시지 확인. 실패하면 -a로 바꾼 index를 되돌린다.
	if not has_message:
		repo["index"] = index_before
		return Result.fail(1, "E_NEED_MESSAGE", Messages.KO_NEED_MESSAGE)
	var message := "\n\n".join(paragraphs).strip_edges()
	if message.is_empty():
		repo["index"] = index_before
		return Result.fail(1, "E_EMPTY_MESSAGE", Messages.COMMIT_EMPTY_MESSAGE)

	# 5. 커밋 생성.
	var parent := Repo.head_commit(repo)
	var tree := {}
	for path: String in index:
		tree[path] = index[path]["blob"]
	world["clock"] = int(world["clock"]) + 60
	var config: Dictionary = world["config"]
	var commit := {
		"type": "commit",
		"tree": tree,
		"parents": [] if parent.is_empty() else [parent],
		"message": message,
		"author": "%s <%s>" % [config["user.name"], config["user.email"]],
		"time": world["clock"],
	}
	var hash := Objects.put_commit(repo, commit)
	var head: Dictionary = repo["head"]
	var branch_label := "detached HEAD"
	var branch_name := ""
	if head["kind"] == "branch":
		branch_name = head["name"]
		branch_label = branch_name
		repo["heads"][branch_name] = hash
	else:
		head["hash"] = hash

	var out := Messages.COMMIT_HEADER % [branch_label, " (root-commit)" if parent.is_empty() else "", Objects.short(hash), message.get_slice("\n", 0)]
	out += _summary(repo, head_tree, tree, changed)
	return Result.ok(out, [{
		"type": "Committed", "hash": hash, "parents": commit["parents"], "message": message,
		"branch": branch_name, "changedPaths": changed,
	}])


## HEAD tree와 index가 다른 경로 (정렬됨).
static func _changed_paths(head_tree: Dictionary, index: Dictionary) -> Array:
	var all := {}
	for path: String in head_tree:
		all[path] = true
	for path: String in index:
		all[path] = true
	var paths: Array = all.keys()
	paths.sort()
	var changed: Array = []
	for path: String in paths:
		if not head_tree.has(path) or not index.has(path) or head_tree[path] != index[path]["blob"]:
			changed.append(path)
	return changed


## " N files changed, ..." 줄과 create/delete mode 줄.
static func _summary(repo: Dictionary, old_tree: Dictionary, new_tree: Dictionary, changed: Array) -> String:
	var insertions := 0
	var deletions := 0
	var modes := ""
	for path: String in changed:
		var old := Repo.blob_content(repo, old_tree[path]) if old_tree.has(path) else ""
		var new := Repo.blob_content(repo, new_tree[path]) if new_tree.has(path) else ""
		var stats := Diff.line_stats(old, new)
		insertions += stats["ins"]
		deletions += stats["del"]
		if not old_tree.has(path):
			modes += Messages.COMMIT_CREATE_MODE % path
		elif not new_tree.has(path):
			modes += Messages.COMMIT_DELETE_MODE % path
	var line := " %d file%s changed" % [changed.size(), "" if changed.size() == 1 else "s"]
	if insertions > 0 or deletions == 0:
		line += ", %d insertion%s(+)" % [insertions, "" if insertions == 1 else "s"]
	if deletions > 0 or insertions == 0:
		line += ", %d deletion%s(-)" % [deletions, "" if deletions == 1 else "s"]
	return line + "\n" + modes
