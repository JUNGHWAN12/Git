## git status / git status -s (docs/GIT_SIMULATOR_SPEC.md 4.2)
extends RefCounted

const Messages := preload("res://core/git/messages.gd")
const Repo := preload("res://core/git/repo.gd")
const Result := preload("res://core/git/result.gd")
const Status := preload("res://core/git/status.gd")


static func run(world: Dictionary, args: PackedStringArray) -> Dictionary:
	var short := false
	for arg in args:
		if arg == "-s" or arg == "--short":
			short = true
		elif arg.begins_with("-"):
			return Result.fail(129, "E_UNSUPPORTED_OPTION", Messages.UNKNOWN_OPTION % arg.lstrip("-"))
	var repo := Repo.find(world)
	var st := Status.compute(world, repo)
	return Result.ok(Status.format_short(st) if short else Status.format_long(repo, st))
