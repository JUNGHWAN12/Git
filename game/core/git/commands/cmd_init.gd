## git init (docs/GIT_SIMULATOR_SPEC.md 4.1)
extends RefCounted

const Messages := preload("res://core/git/messages.gd")
const Repo := preload("res://core/git/repo.gd")
const Result := preload("res://core/git/result.gd")


static func run(world: Dictionary, _args: PackedStringArray) -> Dictionary:
	var cwd: String = world["cwd"]
	if world["repos"].has(cwd):
		return Result.ok(Messages.INIT_AGAIN % cwd)
	world["repos"][cwd] = Repo.new_repo(cwd)
	return Result.ok(Messages.INIT_NEW % cwd, [{"type": "RepoInitialized", "path": cwd}])
