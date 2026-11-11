## 불변식 검사 (docs/GIT_SIMULATOR_SPEC.md 3.2). 위반 설명 목록을 돌려준다(없으면 빈 배열).
extends RefCounted


static func check(world: Dictionary) -> PackedStringArray:
	var problems := PackedStringArray()
	var repos: Dictionary = world["repos"]
	var repo_paths: Array = repos.keys()
	repo_paths.sort()
	for repo_path: String in repo_paths:
		_check_repo(repos[repo_path], problems)
	return problems


static func _check_repo(repo: Dictionary, problems: PackedStringArray) -> void:
	var where: String = repo["path"]
	var objects: Dictionary = repo["objects"]
	var head: Dictionary = repo["head"]
	# 1. branch를 가리키는 HEAD는 heads에 있거나 unborn이다. detached면 커밋이어야 한다.
	if head["kind"] != "branch" and not _is_commit(objects, head.get("hash", "")):
		problems.append("%s: detached HEAD가 커밋이 아닌 %s 를 가리킴" % [where, head.get("hash", "")])
	# 2. 모든 ref는 objects에 있는 커밋을 가리킨다.
	for group: String in ["heads", "remoteRefs"]:
		var refs: Dictionary = repo[group]
		var names: Array = refs.keys()
		names.sort()
		for ref_name: String in names:
			if not _is_commit(objects, refs[ref_name]):
				problems.append("%s: %s/%s 가 없는 커밋 %s 를 가리킴" % [where, group, ref_name, refs[ref_name]])
	# 3. 모든 커밋의 부모와 tree의 blob이 objects에 있다.
	var hashes: Array = objects.keys()
	hashes.sort()
	for hash: String in hashes:
		var object: Dictionary = objects[hash]
		if object["type"] != "commit":
			continue
		for parent: String in object["parents"]:
			if not _is_commit(objects, parent):
				problems.append("%s: 커밋 %s 의 부모 %s 가 없음" % [where, hash, parent])
		var tree: Dictionary = object["tree"]
		for path: String in tree:
			if not _is_blob(objects, tree[path]):
				problems.append("%s: 커밋 %s 의 %s blob이 없음" % [where, hash, path])
		if _reaches_itself(objects, hash):
			problems.append("%s: 커밋 %s 의 조상에 순환이 있음" % [where, hash])
	# index의 일반 항목은 objects에 있는 blob을 가리킨다.
	var index: Dictionary = repo["index"]
	for path: String in index:
		var entry: Dictionary = index[path]
		if entry["kind"] == "normal" and not _is_blob(objects, entry["blob"]):
			problems.append("%s: index의 %s blob이 없음" % [where, path])


static func _is_commit(objects: Dictionary, hash: String) -> bool:
	return objects.has(hash) and objects[hash]["type"] == "commit"


static func _is_blob(objects: Dictionary, hash: String) -> bool:
	return objects.has(hash) and objects[hash]["type"] == "blob"


static func _reaches_itself(objects: Dictionary, start: String) -> bool:
	var seen := {}
	var queue: Array = objects[start]["parents"].duplicate()
	while not queue.is_empty():
		var hash: String = queue.pop_back()
		if hash == start:
			return true
		if seen.has(hash) or not _is_commit(objects, hash):
			continue
		seen[hash] = true
		queue.append_array(objects[hash]["parents"])
	return false
