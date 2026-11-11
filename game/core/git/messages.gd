## 실제 Git·셸의 출력 문구 (영어 원문 그대로). 문구는 이 파일에만 둔다.
## 한국어 문구는 실제 Git에 없는 게임 전용 안내다.
extends RefCounted

const USAGE := "usage: git <command> [<args>]\n"
const SHELL_NOT_FOUND := "bash: %s: command not found\n"
const NOT_A_GIT_COMMAND := "git: '%s' is not a git command. See 'git --help'.\n"
const NOT_A_REPO := "fatal: not a git repository (or any of the parent directories): .git\n"
const UNKNOWN_OPTION := "error: unknown option `%s'\n"

const INIT_NEW := "Initialized empty Git repository in %s/.git/\n"
const INIT_AGAIN := "Reinitialized existing Git repository in %s/.git/\n"

# 게임 전용 (한국어)
const KO_UNCLOSED_QUOTE := "따옴표가 닫히지 않았어. 메시지 끝에 \" 를 붙여줘.\n"
const KO_SEALED := "이 섬에서는 아직 봉인된 마법이야: git %s\n"
const KO_INVARIANT := "시뮬레이터 내부 오류(불변식 위반): %s\n"

# add
const ADD_NOTHING := "Nothing specified, nothing added.\nhint: Maybe you wanted to say 'git add .'?\nhint: Turn this message off by running\nhint: \"git config advice.addEmptyPathspec false\"\n"
const ADD_IGNORED := "The following paths are ignored by one of your .gitignore files:\n%s\nhint: Use -f if you really want to add them.\nhint: Turn this message off by running\nhint: \"git config advice.addIgnoredFile false\"\n"
const PATHSPEC_NO_MATCH := "fatal: pathspec '%s' did not match any files\n"
const OUTSIDE_REPO := "fatal: %s: '%s' is outside repository at '%s'\n"
