## Git 시뮬레이터의 유일한 진입점.
##   var result := Git.run(world, "git commit -m \"분수 추가\"")
## world를 제자리에서 바꾸고 결과 사전을 돌려준다. 명령 1개 = commands/cmd_*.gd 1개.
extends RefCounted

const Invariants := preload("res://core/git/invariants.gd")
const Messages := preload("res://core/git/messages.gd")
const Parser := preload("res://core/git/parser.gd")
const Repo := preload("res://core/git/repo.gd")
const Result := preload("res://core/git/result.gd")

## 구현된 하위 명령 → 스크립트. 각 스크립트는 static func run(world, args) -> Dictionary.
const COMMANDS := {
	"add": preload("res://core/git/commands/cmd_add.gd"),
	"commit": preload("res://core/git/commands/cmd_commit.gd"),
	"init": preload("res://core/git/commands/cmd_init.gd"),
	"log": preload("res://core/git/commands/cmd_log.gd"),
	"status": preload("res://core/git/commands/cmd_status.gd"),
}

## 명세 0장의 MVP 명령. 아직 구현되지 않은 것은 "봉인된 마법"으로 안내한다.
const MVP_COMMANDS: PackedStringArray = [
	"init", "status", "add", "commit", "log", "show", "diff", "restore", "branch", "switch",
	"checkout", "merge", "revert", "clone", "remote", "fetch", "pull", "push", "config",
]


static func run(world: Dictionary, input: String) -> Dictionary:
	var result := _dispatch(world, input)
	if OS.is_debug_build():
		var problems := Invariants.check(world)
		if not problems.is_empty():
			push_error("Git 불변식 위반: " + "; ".join(problems))
			result = fail(70, "E_INVARIANT", Messages.KO_INVARIANT % "; ".join(problems))
	if result["exit_code"] != 0 and not str(result["error_code"]).is_empty():
		result["events"].append({"type": "CommandError", "code": result["error_code"], "input": input.strip_edges()})
	world["log"].append_array(result["events"])
	return result


static func ok(stdout: String = "", events: Array = []) -> Dictionary:
	return Result.ok(stdout, events)


static func fail(exit_code: int, error_code: String, stderr: String, stdout: String = "") -> Dictionary:
	return Result.fail(exit_code, error_code, stderr, stdout)


static func _dispatch(world: Dictionary, input: String) -> Dictionary:
	var parsed := Parser.tokenize(input)
	if not parsed["ok"]:
		return fail(2, "E_PARSE", Messages.KO_UNCLOSED_QUOTE)
	var tokens: PackedStringArray = parsed["tokens"]
	if tokens.is_empty():
		return ok()
	if tokens[0] != "git":
		return fail(127, "E_NOT_FOUND", Messages.SHELL_NOT_FOUND % tokens[0])
	if tokens.size() == 1:
		return fail(1, "E_USAGE", "", Messages.USAGE)
	var sub := tokens[1]
	if not (sub in MVP_COMMANDS):
		return fail(1, "E_UNKNOWN_COMMAND", Messages.NOT_A_GIT_COMMAND % sub)
	if sub != "init" and Repo.find(world).is_empty():
		return fail(128, "E_NOT_A_REPO", Messages.NOT_A_REPO)
	if not COMMANDS.has(sub):
		return fail(1, "E_UNSUPPORTED", Messages.KO_SEALED % sub)
	return COMMANDS[sub].run(world, tokens.slice(2))
