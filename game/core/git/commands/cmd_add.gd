## git add <pathspec...> (docs/GIT_SIMULATOR_SPEC.md 4.3)
## 명령을 실행한 시점의 작업 디렉터리 내용을 index에 기록한다. 삭제도 반영한다.
extends RefCounted

const BuildingFile := preload("res://core/building_file.gd")
const Ignore := preload("res://core/git/ignore.gd")
const Messages := preload("res://core/git/messages.gd")
const Objects := preload("res://core/git/objects.gd")
const Repo := preload("res://core/git/repo.gd")
const Result := preload("res://core/git/result.gd")


static func run(world: Dictionary, args: PackedStringArray) -> Dictionary:
	var repo := Repo.find(world)
	var specs := PackedStringArray()
	for arg in args:
		if arg == "-A" or arg == "--all":
			specs.append(".")
		elif arg == "--":
			continue
		elif arg.begins_with("-") and arg.length() > 1:
			return Result.fail(129, "E_UNSUPPORTED_OPTION", Messages.UNKNOWN_OPTION % arg.lstrip("-"))
		else:
			specs.append(arg)
	if specs.is_empty():
		var nothing := Result.ok()
		nothing["stderr"] = Messages.ADD_NOTHING
		return nothing

	var worktree := Repo.worktree(world, repo)
	var index: Dictionary = repo["index"]
	var patterns := Ignore.for_repo(world, repo)
	var known := {}
	for path: String in worktree:
		known[path] = true
	for path: String in index:
		known[path] = true

	var targets := {}
	var ignored := PackedStringArray()
	for spec in specs:
		var rel := Repo.resolve_pathspec(world, repo, spec)
		if rel == Repo.OUTSIDE:
			return Result.fail(128, "E_OUTSIDE_REPO", Messages.OUTSIDE_REPO % [spec, spec, repo["path"]])
		var matched := 0
		var kept := 0
		var skipped := PackedStringArray()
		for path: String in known:
			if not (rel.is_empty() or path == rel or path.begins_with(rel + "/")):
				continue
			matched += 1
			var root := "" if index.has(path) else Ignore.ignored_root(patterns, path)
			if root.is_empty():
				targets[path] = true
				kept += 1
			elif not (root in skipped):
				skipped.append(root)
		if kept > 0 or rel.is_empty():
			continue
		if matched == 0:
			# 실제 Git과 같이 없는 경로가 하나라도 있으면 아무것도 스테이징하지 않는다.
			return Result.fail(128, "E_PATHSPEC", Messages.PATHSPEC_NO_MATCH % spec)
		for root in skipped:
			if not (root in ignored):
				ignored.append(root)

	var changed := PackedStringArray()
	var with_markers := PackedStringArray()
	var paths: Array = targets.keys()
	paths.sort()
	for path: String in paths:
		if not worktree.has(path):
			index.erase(path)
			changed.append(path)
			continue
		var content: String = worktree[path]
		var blob := Objects.put_blob(repo, content)
		var old: Dictionary = index.get(path, {})
		if old.get("kind", "") == "normal" and old.get("blob", "") == blob:
			continue
		index[path] = {"kind": "normal", "blob": blob}
		changed.append(path)
		if BuildingFile.has_conflict_markers(content):
			with_markers.append(path)

	var events: Array = []
	if not changed.is_empty():
		events.append({"type": "Staged", "paths": Array(changed)})
	if not with_markers.is_empty():
		events.append({"type": "MarkersStaged", "paths": Array(with_markers)})
	if ignored.is_empty():
		return Result.ok("", events)
	# 무시된 경로를 직접 지정하면 나머지는 스테이징하고 exit 1로 알린다 (실제 Git과 동일).
	ignored.sort()
	var failed := Result.fail(1, "E_IGNORED", Messages.ADD_IGNORED % "\n".join(ignored))
	failed["events"] = events
	return failed
