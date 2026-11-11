## 명령 결과 사전을 만드는 도우미.
## {"stdout", "stderr", "exit_code", "error_code", "events"}
extends RefCounted


static func ok(stdout: String = "", events: Array = []) -> Dictionary:
	return {"stdout": stdout, "stderr": "", "exit_code": 0, "error_code": "", "events": events}


static func fail(exit_code: int, error_code: String, stderr: String, stdout: String = "") -> Dictionary:
	return {"stdout": stdout, "stderr": stderr, "exit_code": exit_code, "error_code": error_code, "events": []}
