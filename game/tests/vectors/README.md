# Git 테스트 벡터

각 `.json` 파일은 벡터 객체의 배열이다. `test_git_vectors.gd`가 이 폴더의 모든 파일을 이름순으로 실행한다. 벡터 이름은 전체에서 고유해야 한다.

기대 출력은 실제 Git에서 직접 실행해 확인한 문구만 쓴다. 꾸며낸 문구를 넣지 않는다.

| 필드 | 의미 |
|---|---|
| `name` | 고유 이름 |
| `setup` | 문자열 배열. 일반 줄은 터미널 입력처럼 실행하며 **exit 0이어야 한다**(아니면 벡터 실패). `@` 줄은 아래 참고 |
| `run` | 검사 대상 명령 1개 (`@` 줄도 가능) |
| `expect.exitCode` | 종료 코드 |
| `expect.errorCode` | 게임용 오류 코드. 생략하면 빈 문자열이어야 한다 |
| `expect.stdout` / `stderr` | 정규화 후 전체 일치 |
| `expect.stdoutContains` / `stderrContains` | 부분 문자열 배열 |
| `expect.statusShort` | 실행 후 `git status -s` 출력과 전체 일치 |
| `expect.index` | `{경로: 내용}` — index 전체와 일치 |
| `expect.worktree` | `{경로: 내용}` — 나열한 경로만 비교. 값 `null`은 "파일 없음" |
| `expect.head` | `{경로: 내용}` — HEAD 커밋의 파일 전체와 일치 |
| `expect.log` | HEAD에서 첫 부모를 따라간 커밋 메시지 배열 (최신 먼저) |
| `expect.events` | `run`이 낸 이벤트 `type` 배열 |

## `@` 줄 (파일 조작)

경로는 저장소가 없어도 현재 폴더(`/home/player/마을`) 기준이다.

| 줄 | 동작 |
|---|---|
| `@write <경로> 키=값 …` | 건물 파일 쓰기. 파일이 있으면 속성을 병합하고 없으면 새로 만든다 |
| `@raw <경로> <내용>` | 내용 그대로 쓰기. `\n` 두 글자는 개행으로 바뀐다. 내용을 생략하면 빈 파일 |
| `@delete <경로>` | 파일 삭제 |

## 정규화

실제 출력의 40자리 16진수는 `<H>`, 7자리 16진수는 `<h>`로 바꾼 뒤 비교한다.

모든 setup·run 줄 뒤에 불변식 검사(`core/git/invariants.gd`)가 통과해야 한다.
