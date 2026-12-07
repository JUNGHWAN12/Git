## World: 시뮬레이터의 전체 상태. 언제나 JSON으로 직렬화할 수 있는 Dictionary 하나다.
## 되감기는 호출 측이 world.duplicate(true)로 스냅샷을 떠서 처리한다.
extends RefCounted

const DEFAULT_CWD := "/home/player/마을"
## Mon Mar 2 09:00:00 2026 +0900
const DEFAULT_CLOCK := 1772409600


## 옵션 키: cwd, clock, user_name
static func create(options: Dictionary = {}) -> Dictionary:
	return {
		"cwd": options.get("cwd", DEFAULT_CWD),
		"fs": {},
		"repos": {},
		"hub": {"repos": {}},
		"clock": options.get("clock", DEFAULT_CLOCK),
		"config": {
			"user.name": options.get("user_name", "플레이어"),
			"user.email": "player@versionland.example",
			"init.defaultBranch": "main",
		},
		"log": [],
	}
