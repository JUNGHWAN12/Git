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

# status
const STATUS_ON_BRANCH := "On branch %s\n"
const STATUS_DETACHED := "HEAD detached at %s\n"
const STATUS_NO_COMMITS := "No commits yet\n"
const STATUS_INITIAL_COMMIT := "Initial commit\n"
const STATUS_STAGED_HEADER := "Changes to be committed:\n"
const STATUS_HINT_UNSTAGE := "  (use \"git restore --staged <file>...\" to unstage)\n"
const STATUS_HINT_UNSTAGE_UNBORN := "  (use \"git rm --cached <file>...\" to unstage)\n"
const STATUS_UNSTAGED_HEADER := "Changes not staged for commit:\n"
const STATUS_HINT_ADD := "  (use \"git add <file>...\" to update what will be committed)\n"
const STATUS_HINT_ADD_RM := "  (use \"git add/rm <file>...\" to update what will be committed)\n"
const STATUS_HINT_RESTORE := "  (use \"git restore <file>...\" to discard changes in working directory)\n"
const STATUS_UNTRACKED_HEADER := "Untracked files:\n  (use \"git add <file>...\" to include in what will be committed)\n"
const STATUS_NO_CHANGES_ADDED := "no changes added to commit (use \"git add\" and/or \"git commit -a\")\n"
const STATUS_ONLY_UNTRACKED := "nothing added to commit but untracked files present (use \"git add\" to track)\n"
const STATUS_NOTHING_UNBORN := "nothing to commit (create/copy files and use \"git add\" to track)\n"
const STATUS_CLEAN := "nothing to commit, working tree clean\n"

# commit
const COMMIT_HEADER := "[%s%s %s] %s\n"
const COMMIT_CREATE_MODE := " create mode 100644 %s\n"
const COMMIT_DELETE_MODE := " delete mode 100644 %s\n"
const COMMIT_EMPTY_MESSAGE := "Aborting commit due to empty commit message.\n"
const OPTION_NEEDS_VALUE := "error: switch `%s' requires a value\n"
const KO_NEED_MESSAGE := "실제 Git은 여기서 에디터를 열어. 이 섬에선 -m \"메시지\"로 적어줘.\n"

# log
const LOG_NO_COMMITS := "fatal: your current branch '%s' does not have any commits yet\n"
const LOG_UNRECOGNIZED := "fatal: unrecognized argument: %s\n"
const LOG_N_NEEDS_VALUE := "error: -n requires an argument\n"
const NOT_AN_INTEGER := "fatal: '%s': not an integer\n"
