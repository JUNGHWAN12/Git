## Git 객체(blob·commit)의 결정적 해시와 저장 (docs/GIT_SIMULATOR_SPEC.md 3장).
## 같은 내용은 언제나 같은 해시가 나온다. 커밋은 전체 스냅샷(tree 평면 맵)을 담는다.
extends RefCounted


## 파일 내용의 해시: SHA-1("blob" NUL 내용).
static func blob_hash(content: String) -> String:
	var bytes := "blob".to_utf8_buffer()
	bytes.append(0)
	bytes.append_array(content.to_utf8_buffer())
	return _sha1(bytes)


## 커밋의 해시. tree 경로는 정렬해서 넣으므로 사전의 삽입 순서와 무관하다.
static func commit_hash(commit: Dictionary) -> String:
	var tree: Dictionary = commit["tree"]
	var paths: Array = tree.keys()
	paths.sort()
	var text := ""
	for path: String in paths:
		text += "tree %s\t%s\n" % [path, tree[path]]
	for parent: String in commit["parents"]:
		text += "parent %s\n" % parent
	text += "author %s\n" % commit["author"]
	text += "time %d\n" % int(commit["time"])
	text += "\n" + str(commit["message"])
	var bytes := "commit".to_utf8_buffer()
	bytes.append(0)
	bytes.append_array(text.to_utf8_buffer())
	return _sha1(bytes)


## 화면에 보이는 7자리 해시.
static func short(hash: String) -> String:
	return hash.substr(0, 7)


## 파일 내용을 objects에 저장하고 해시를 돌려준다.
static func put_blob(repo: Dictionary, content: String) -> String:
	var hash := blob_hash(content)
	repo["objects"][hash] = {"type": "blob", "content": content}
	return hash


## 커밋을 objects에 저장하고 해시를 돌려준다.
static func put_commit(repo: Dictionary, commit: Dictionary) -> String:
	var hash := commit_hash(commit)
	repo["objects"][hash] = commit
	return hash


static func _sha1(bytes: PackedByteArray) -> String:
	var ctx := HashingContext.new()
	ctx.start(HashingContext.HASH_SHA1)
	ctx.update(bytes)
	return ctx.finish().hex_encode()
