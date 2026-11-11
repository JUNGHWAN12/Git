## .gitignore 처리 (docs/GIT_SIMULATOR_SPEC.md 4.3).
## 지원 패턴: 정확한 경로, `폴더/`, `*.확장자`, `#` 주석. 부정(`!`)과 `**`는 지원하지 않는다.
extends RefCounted


## 빈 줄과 주석을 뺀 패턴 목록.
static func parse(content: String) -> PackedStringArray:
	var patterns := PackedStringArray()
	for raw_line in content.split("\n"):
		var line := raw_line.strip_edges()
		if line.is_empty() or line.begins_with("#"):
			continue
		patterns.append(line)
	return patterns


## 저장소 루트의 .gitignore 패턴. 파일이 없으면 빈 배열.
static func for_repo(world: Dictionary, repo: Dictionary) -> PackedStringArray:
	var path: String = repo["path"] + "/.gitignore"
	if not world["fs"].has(path):
		return PackedStringArray()
	return parse(world["fs"][path])


## 파일 경로(저장소 기준)가 무시되는지.
static func is_ignored(patterns: PackedStringArray, path: String) -> bool:
	return not ignored_root(patterns, path).is_empty()


## 무시되는 원인이 된 가장 얕은 경로(폴더 또는 파일 자신). 무시되지 않으면 빈 문자열.
## 실제 Git은 무시된 폴더 안의 파일을 지정하면 그 폴더 이름을 알려준다.
static func ignored_root(patterns: PackedStringArray, path: String) -> String:
	if patterns.is_empty():
		return ""
	var parts := path.split("/")
	var prefix := ""
	for i in parts.size():
		prefix = parts[i] if i == 0 else prefix + "/" + parts[i]
		var is_dir := i < parts.size() - 1
		for pattern in patterns:
			if _matches(pattern, prefix, parts[i], is_dir):
				return prefix
	return ""


static func _matches(pattern: String, full_path: String, name: String, is_dir: bool) -> bool:
	var dir_only := pattern.ends_with("/")
	if dir_only and not is_dir:
		return false
	var body := pattern.trim_suffix("/")
	if body.contains("/"):
		# 중간에 '/'가 있으면 저장소 루트 기준 전체 경로와 비교한다.
		return full_path == body.trim_prefix("/")
	if body.begins_with("*"):
		return name.ends_with(body.substr(1))
	return name == body
