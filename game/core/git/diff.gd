## 줄 단위 비교. 1주차에는 커밋 요약의 줄 통계만 쓴다 (hunk 계산은 2주차에 추가).
extends RefCounted


## 내용을 줄로 나눈다. 빈 내용은 0줄, 끝의 개행은 줄을 만들지 않는다.
static func split_lines(content: String) -> PackedStringArray:
	if content.is_empty():
		return PackedStringArray()
	return content.trim_suffix("\n").split("\n")


## 추가·삭제 줄 수: {"ins": int, "del": int}. 가장 긴 공통 부분 수열(LCS) 기준.
static func line_stats(old: String, new: String) -> Dictionary:
	var a := split_lines(old)
	var b := split_lines(new)
	# 앞뒤의 같은 줄은 먼저 건너뛴다.
	var start := 0
	while start < a.size() and start < b.size() and a[start] == b[start]:
		start += 1
	var a_end := a.size()
	var b_end := b.size()
	while a_end > start and b_end > start and a[a_end - 1] == b[b_end - 1]:
		a_end -= 1
		b_end -= 1
	var rows := a_end - start
	var cols := b_end - start
	var common := 0
	if rows > 0 and cols > 0:
		var previous := PackedInt32Array()
		previous.resize(cols + 1)
		for i in rows:
			var current := PackedInt32Array()
			current.resize(cols + 1)
			for j in cols:
				if a[start + i] == b[start + j]:
					current[j + 1] = previous[j] + 1
				else:
					current[j + 1] = maxi(previous[j + 1], current[j])
			previous = current
		common = previous[cols]
	return {"ins": cols - common, "del": rows - common}
