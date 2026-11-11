extends "res://tests/test_case.gd"

const Parser := preload("res://core/git/parser.gd")
const Git := preload("res://core/git/git.gd")
const World := preload("res://core/git/world.gd")


func test_tokenize_quotes_and_korean() -> void:
	assert_eq(Parser.tokenize("git commit -m \"분수 추가\"")["tokens"], PackedStringArray(["git", "commit", "-m", "분수 추가"]))
	assert_eq(Parser.tokenize("git  commit -m '벤치 \"둘\"'")["tokens"], PackedStringArray(["git", "commit", "-m", "벤치 \"둘\""]))
	assert_eq(Parser.tokenize("git commit -m \"a \\\"b\\\"\"")["tokens"], PackedStringArray(["git", "commit", "-m", "a \"b\""]))
	assert_eq(Parser.tokenize("git commit -m \"\"")["tokens"], PackedStringArray(["git", "commit", "-m", ""]))
	assert_eq(Parser.tokenize("   ")["tokens"], PackedStringArray())
	assert_eq(Parser.tokenize("git commit -m \"분수")["ok"], false)


func test_init_and_reinit() -> void:
	var w := World.create()
	var r := Git.run(w, "git init")
	assert_eq(r["stdout"], "Initialized empty Git repository in /home/player/마을/.git/\n")
	assert_eq(r["exit_code"], 0)
	assert_eq(r["events"][0]["type"], "RepoInitialized")
	assert_eq(w["repos"]["/home/player/마을"]["head"], {"kind": "branch", "name": "main"})
	var again := Git.run(w, "git init")
	assert_eq(again["stdout"], "Reinitialized existing Git repository in /home/player/마을/.git/\n")
	assert_eq(again["events"].size(), 0)


func test_errors_before_any_command_logic() -> void:
	var w := World.create()
	var before := w.duplicate(true)
	var not_repo := Git.run(w, "git status")
	assert_eq(not_repo["stderr"], "fatal: not a git repository (or any of the parent directories): .git\n")
	assert_eq(not_repo["exit_code"], 128)
	assert_eq(not_repo["error_code"], "E_NOT_A_REPO")
	assert_eq(not_repo["events"][0], {"type": "CommandError", "code": "E_NOT_A_REPO", "input": "git status"})
	assert_eq(Git.run(w, "git frobnicate")["stderr"], "git: 'frobnicate' is not a git command. See 'git --help'.\n")
	assert_eq(Git.run(w, "dir")["stderr"], "bash: dir: command not found\n")
	assert_eq(Git.run(w, "dir")["exit_code"], 127)
	assert_eq(Git.run(w, "git rebase main")["error_code"], "E_UNKNOWN_COMMAND")
	Git.run(w, "git init")
	assert_eq(Git.run(w, "git merge x")["error_code"], "E_UNSUPPORTED")
	before["log"] = w["log"]
	before["repos"] = w["repos"]
	assert_eq(w, before, "오류 명령은 log·init 외 상태를 바꾸지 않음")


func test_empty_git_only_and_unclosed_quote() -> void:
	var w := World.create()
	var empty := Git.run(w, "   ")
	assert_eq([empty["stdout"], empty["stderr"], empty["exit_code"]], ["", "", 0])
	var bare := Git.run(w, "git")
	assert_eq(bare["stdout"], "usage: git <command> [<args>]\n")
	assert_eq(bare["exit_code"], 1)
	var open := Git.run(w, "git commit -m \"분수")
	assert_eq(open["exit_code"], 2)
	assert_eq(open["error_code"], "E_PARSE")
	assert_eq(open["stderr"], "따옴표가 닫히지 않았어. 메시지 끝에 \" 를 붙여줘.\n")
