## git log / --oneline / -n <N> (docs/GIT_SIMULATOR_SPEC.md 4.5)
## --graph·--all 은 2주차에 구현한다.
extends RefCounted

const Messages := preload("res://core/git/messages.gd")
const Objects := preload("res://core/git/objects.gd")
const Repo := preload("res://core/git/repo.gd")
const Result := preload("res://core/git/result.gd")

const WEEKDAYS: PackedStringArray = ["Sun", "Mon", "Tue", "Wed", "Thu", "Fri", "Sat"]
const MONTHS: PackedStringArray = ["Jan", "Feb", "Mar", "Apr", "May", "Jun", "Jul", "Aug", "Sep", "Oct", "Nov", "Dec"]
## 표시 시간대는 항상 +0900 (한국 표준시).
const KST_OFFSET := 32400


static func run(world: Dictionary, args: PackedStringArray) -> Dictionary:
	var oneline := false
	var limit := -1
	var i := 0
	while i < args.size():
		var arg := args[i]
		var count_text := ""
		if arg == "--oneline":
			oneline = true
		elif arg == "--graph" or arg == "--all":
			return Result.fail(1, "E_UNSUPPORTED_OPTION", Messages.KO_SEALED % ("log " + arg))
		elif arg == "-n":
			if i + 1 >= args.size():
				return Result.fail(128, "E_OPTION_VALUE", Messages.LOG_N_NEEDS_VALUE)
			count_text = args[i + 1]
			i += 1
		elif arg.begins_with("--max-count="):
			count_text = arg.substr(12)
		elif arg.begins_with("-n"):
			count_text = arg.substr(2)
		elif arg.begins_with("-") and arg.substr(1).is_valid_int():
			count_text = arg.substr(1)
		elif arg.begins_with("-"):
			return Result.fail(128, "E_UNSUPPORTED_OPTION", Messages.LOG_UNRECOGNIZED % arg)
		else:
			return Result.fail(1, "E_UNSUPPORTED", Messages.KO_SEALED % "log <대상>")
		if not count_text.is_empty():
			if not count_text.is_valid_int():
				return Result.fail(128, "E_OPTION_VALUE", Messages.NOT_AN_INTEGER % count_text)
			limit = count_text.to_int()
		i += 1

	var repo := Repo.find(world)
	var head_hash := Repo.head_commit(repo)
	if head_hash.is_empty():
		return Result.fail(128, "E_NO_COMMITS", Messages.LOG_NO_COMMITS % repo["head"].get("name", ""))

	var hashes := _reachable_newest_first(repo, head_hash)
	if limit >= 0 and limit < hashes.size():
		hashes.resize(limit)
	var decorations := _decorations(repo)
	var blocks := PackedStringArray()
	for hash: String in hashes:
		var commit: Dictionary = repo["objects"][hash]
		var decoration: String = decorations.get(hash, "")
		var message: String = commit["message"]
		if oneline:
			blocks.append("%s%s %s\n" % [Objects.short(hash), decoration, message.get_slice("\n", 0)])
			continue
		var block := "commit %s%s\nAuthor: %s\nDate:   %s\n\n" % [hash, decoration, commit["author"], _format_date(int(commit["time"]))]
		for line in message.split("\n"):
			block += "    %s\n" % line
		blocks.append(block)
	return Result.ok(("" if oneline else "\n").join(blocks))


## HEAD에서 도달 가능한 커밋을 시간 내림차순으로 (같은 시간은 발견 순서).
static func _reachable_newest_first(repo: Dictionary, start: String) -> Array:
	var objects: Dictionary = repo["objects"]
	var order := {}
	var queue: Array = [start]
	while not queue.is_empty():
		var hash: String = queue.pop_front()
		if order.has(hash):
			continue
		order[hash] = order.size()
		queue.append_array(objects[hash]["parents"])
	var hashes: Array = order.keys()
	hashes.sort_custom(func(a: String, b: String) -> bool:
		var time_a := int(objects[a]["time"])
		var time_b := int(objects[b]["time"])
		if time_a != time_b:
			return time_a > time_b
		return order[a] < order[b])
	return hashes


## 커밋 해시 → " (HEAD -> main, 다른브랜치, origin/main)".
static func _decorations(repo: Dictionary) -> Dictionary:
	var names := {}
	var head: Dictionary = repo["head"]
	var heads: Dictionary = repo["heads"]
	var head_hash := Repo.head_commit(repo)
	if head["kind"] == "branch":
		names[head_hash] = ["HEAD -> %s" % head["name"]]
	else:
		names[head_hash] = ["HEAD"]
	for group: Dictionary in [heads, repo["remoteRefs"]]:
		var ref_names: Array = group.keys()
		ref_names.sort()
		for ref_name: String in ref_names:
			if group == heads and head["kind"] == "branch" and ref_name == head["name"]:
				continue
			var hash: String = group[ref_name]
			if not names.has(hash):
				names[hash] = []
			names[hash].append(ref_name)
	var out := {}
	for hash: String in names:
		out[hash] = " (%s)" % ", ".join(PackedStringArray(names[hash]))
	return out


## "Mon Mar 2 09:02:00 2026 +0900"
static func _format_date(unix_time: int) -> String:
	var d := Time.get_datetime_dict_from_unix_time(unix_time + KST_OFFSET)
	return "%s %s %d %02d:%02d:%02d %d +0900" % [
		WEEKDAYS[d["weekday"]], MONTHS[d["month"] - 1], d["day"], d["hour"], d["minute"], d["second"], d["year"]]
