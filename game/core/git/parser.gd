## 터미널 입력을 토큰으로 나눈다. 따옴표 안의 공백은 보존하고 따옴표는 제거한다.
extends RefCounted


## {"ok": bool, "tokens": PackedStringArray}. 따옴표가 닫히지 않으면 ok=false.
static func tokenize(input: String) -> Dictionary:
	var tokens := PackedStringArray()
	var current := ""
	var in_token := false
	var quote := ""
	var i := 0
	while i < input.length():
		var ch := input[i]
		if quote.is_empty():
			if ch == "\"" or ch == "'":
				quote = ch
				in_token = true
			elif ch == " " or ch == "\t":
				if in_token:
					tokens.append(current)
					current = ""
					in_token = false
			else:
				current += ch
				in_token = true
		elif ch == quote:
			quote = ""
		elif quote == "\"" and ch == "\\" and i + 1 < input.length() and (input[i + 1] == "\"" or input[i + 1] == "\\"):
			current += input[i + 1]
			i += 1
		else:
			current += ch
		i += 1
	if not quote.is_empty():
		return {"ok": false, "tokens": PackedStringArray()}
	if in_token:
		tokens.append(current)
	return {"ok": true, "tokens": tokens}
