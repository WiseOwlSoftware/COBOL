#!/usr/bin/env bash
# linux-gate.sh — run CI's LINUX test legs locally, under WSL, before a push spends a CI run on them.
#
#   From any shell, at the tree's root:  bash scripts/linux-gate.sh [--legs unit,repo-drift,characterization,conformance,build-graph,guard] [--nice] [--ready]
#   On a host that is not Linux (Git Bash, PowerShell's bash) it runs ITSELF under WSL, in the same tree with the same
#   arguments, and its verdict is that run's (run_on_linux).
#   python scripts/self_tests.py runs `bash scripts/linux-gate.sh --self-test` (the host hand-off, with stand-ins).
#
#   THE LINUX HALF IS NOT IN THE PER-CHANGE GATE (PIPELINE-REVIEW.md section 7). The local
#   gate (scripts/build-local.ps1 -> gate.py) runs nothing on Linux: a Linux half would re-run on WSL the leg
#   Windows has just run, at 167 s a gate, and no compiler test was red on Linux alone in the 31 incidents measured.
#   Every merge group runs the whole Linux population and all the Linux self-tests, so a Linux-only red is found in the
#   queue. This script is the tool that REPRODUCES a Linux CI red on this box, run by hand (and by a
#   host-I-O group at its own gate, MANDATORY-PRACTICES I8). It has no mode but its legs and its question (below).
#
# THE QUESTION, `--ready` (DESIGN-test-build-ci.md §3.15): would a run start now? It makes the refusals a run makes
# before it tests anything, in the run's own flow (`start_gate`: the arguments, a host with no WSL, the SDK, the
# interpreter, the tree, the toolchain, the disk, another run of the tree), and stops where the run would register its
# gate (begin_gate): `=== LINUX GATE: READY (...) ===`, exit 0, or the NOT RUN or BUSY line and exit code the run would
# have ended on. It takes no gate slot (a Windows host hands it to WSL without one), clones nothing and leaves
# TestResults/linux-gate as it was; like a run, it removes what ended gates left (reap_gates) before it measures the
# disk. The landing lane asks it while a landing waits for the Linux host (scripts/linux_gate_record.py `ready`).
#
# ⛔ WHY IT EXISTS. The local gate runs on Windows only, so CI's Linux jobs are the
# first Linux run a change gets: a test that goes RED in `Greenfield unit +
# characterization (Linux)` when it plants the Windows root `E:\COBOL-wt\battery87`,
# which `Path.GetFullPath` treats as RELATIVE on Linux. The unit leg reproduces exactly that red; a CI round
# trip costs ~30 min and a dropped cluster. MANDATORY-PRACTICES I8 names this script as the
# reproduction tool, and scripts/test_linux_gate.py keeps its legs equal to what CI's
# Linux jobs run: every test project they `dotnet test`, and every repository script they `bash` (the `guard` leg,
# CI's guard job and the nightly's).
#
# HOW: a LINUX CLONE OF THE COMMIT, never the Windows tree. The tree's committed HEAD is cloned (`--shared`: it
# borrows the Windows repository's object store read-only, so it copies nothing) into ~/linux-gate/<tree>.<pid>/<tree>
# on the Linux filesystem, built there with the Linux SDK, and tested there — the shape of CI's ubuntu jobs. The gate
# removes that directory when it ends, on every exit path, and reaps what killed gates left (below).
# Two earlier designs failed, each measured:
#  1. Running the Windows-built binaries: the Conformance tests find their goldens through [CallerFilePath], which a
#     Windows build bakes in as `E:\…` paths, relative on Linux — 363 false reds.
#  2. Running in the Windows tree with GIT_DIR/GIT_WORK_TREE exported so Linux git could read a Windows worktree
#     (whose `.git` file names an `E:/` gitdir): the variables reached EVERY test process, and a test that builds its
#     own scratch repository (capacity.py's self-test: git init, commit, worktree add) wrote into the REAL
#     repository instead — `core.worktree` landed in the shared E:\COBOL\.git\config and broke git for every
#     checkout. So NOTHING here is exported: the only git calls on
#     the Windows repository are this script's own READS (`wgit`: HEAD, the git directory, the uncommitted-change
#     count, the tripwire), by the tree's own git and without optional locks, and the tests run in a
#     clone that is an ordinary Linux repository.
# The clone builds COMMITTED HEAD: commit before running it. Uncommitted tracked changes are counted and reported.
#
# THE INERT WATCH (DESIGN-test-build-ci.md §3.18). A change no test reads (scripts/inert_lane.py classify,
# THE one classification: CI's `changes` job and the Windows gate use it) skips the test legs in CI and the gate; this
# script classifies nothing and runs the legs it is asked to. But the classification is sound only while that "no test
# reads" is TRUE, so every run watches every inert path with inotify while the test legs run (`inert_lane.py watch`): a
# test that starts reading one is a RED here (the `inert-watch` leg) before CI's Linux steps, which run under the same
# watch, see it. The watched clone runs the `dotnet test` legs and nothing else: the self-tests (audits, which read
# inert paths by design: the register, the DEVLOG, the skills submodule they initialize) and the guard run in a second
# clone, built there only for a leg that reads a build (audit_built_legs), so no read of theirs reaches the watch.
#
# Output: TestResults/linux-gate/<leg>.log (+ .trx, + <leg>.observations.log: the test harness's retries and
# non-observations, copied in as the gate ends) and build logs in the tree, one `leg <name>: GREEN|RED|NOT RUN`
# line each, and ONE verdict:
#   === LINUX GATE: GREEN (legs …) ===   |   === LINUX GATE: RED (…) ===   |   === LINUX GATE: NOT RUN [<cause>] (…) ===
#   === LINUX GATE: BUSY — … ===  (exit 3: another gate of this tree is running; this run touched nothing)
#   === LINUX GATE: READY (…) ===  (exit 0: the question's answer, never a run's verdict)
# A run exits 0 only on GREEN. A NOT RUN names its cause by tag, one row of gate_verdict.NOT_RUN_CAUSES, which classifies it
# ONCE (ENVIRONMENT or BRANCH); the driver's self-test holds every NOT RUN line here to a known tag.
#
# THE RECORD (scripts/linux_gate_record.py; DESIGN-test-build-ci.md §3.15). A run that tested a head, GREEN or RED,
# writes TestResults/linux-gate/record.json before its verdict line (end_gate): the head it cloned, the verdict line and
# each leg's status. A run that stops before its legs (NOT RUN, BUSY) tested nothing and writes none.
#
# THE SLOT (scripts/pipeline/capacity.py; DESIGN-test-build-ci.md §3.14.6). A run makes two clones, builds one or both, and runs
# its legs on every core, so it holds ONE gate slot of the host it was started on, from before its clone to its verdict: started on the
# Windows host it takes the slot around its hand-off to WSL (run_on_linux), and started on a Linux host it runs itself
# again inside one (hold_slot). The pool is a host's own: a run started INSIDE WSL on a tree of a Windows drive cannot
# take the Windows pool's slot (a lock taken in WSL is not one Windows sees), holds none, and says so. The question
# (`--ready`) builds nothing and holds none.
set -u

# ⛔ THE GATE PUTS ITSELF ON ITS HOST: it does not check after the fact that the correct host was invoked.
# Started from Git Bash — the Bash
# tool every session has, and the bare command the gate skill gives — this script would run on WINDOWS: it would clone into the
# Windows home, build with the Windows SDK and print `LINUX GATE: RED (... build ...)`, a verdict about no Linux leg at
# all. So on a host that is not Linux it runs itself under WSL (`-d Ubuntu`, the distribution scripts/wsl/ provisions),
# in this tree with these arguments, and exits with that run's status; the one refusal left is a host with no WSL.
# MSYS_NO_PATHCONV: Git Bash rewrites an argument that looks like a POSIX path before a Windows program sees it
# (`/mnt/e/...` becomes `C:/Program Files/Git/mnt/e/...`), and the hand-off passes the arguments verbatim.
# `--exec`, not `--`: after `--`, wsl.exe hands the command line to the distribution's default shell, which parses it
# again — `-- bash -lc '... "$@"' linux-gate --legs unit --nice` reaches bash as `[/bin/bash][]`,
# every argument lost; `--exec` gives bash the arguments as they are: `[linux-gate][--legs][unit][--nice]`.
# The question (`--ready`, read by parse_args first) is handed over the same way, with no gate slot around it.
run_on_linux() {  # the script's own arguments
  local host here to_wsl
  host="$(uname -s)"
  [ "$host" = "Linux" ] && return 0
  if ! command -v wsl.exe >/dev/null 2>&1; then
    echo "=== LINUX GATE: NOT RUN [host] (this host is $host, not Linux, and has no WSL to run the gate on) ==="; exit 2
  fi
  here="$(cygpath -w "$(pwd)" 2>/dev/null || pwd)"
  resolve_py "this host's own, which takes the run's gate slot: install the toolchain.env version"
  to_wsl=(wsl.exe -d Ubuntu --cd "$here" --exec bash -lc 'bash scripts/linux-gate.sh "$@"' linux-gate)
  if [ -n "${ready:-}" ]; then
    MSYS_NO_PATHCONV=1 "${to_wsl[@]}" "$@"
    exit $?
  fi
  echo "linux-gate: this host is $host, not Linux: running the gate under WSL (Ubuntu) in $here, inside a gate slot"
  MSYS_NO_PATHCONV=1 "$PY" scripts/pipeline/capacity.py run --label "linux-gate.sh $*" -- "${to_wsl[@]}" --slot-held "$@"
  exit $?
}

# parse_args <the script's own arguments>: legs, nice_prefix, slot_held, ready and given, then check_legs, before
# anything else runs: a bad argument is refused on the host it was given on, before a hand-off or a gate slot.
parse_args() {
  while [ $# -gt 0 ]; do
    case "$1" in
      --slot-held) slot_held=1; shift ;;   # the starter holds this run's gate slot (THE SLOT, the header)
      --legs) legs="$2"; given+=(--legs "$2"); shift 2 ;;
      --nice) nice_prefix=(nice -n 10); given+=(--nice); shift ;;   # an implementer's run yields the cores to the lander's
      --ready) ready=1; given+=(--ready); shift ;;   # THE QUESTION (the header): the run's refusals, and no run
      *) echo "linux-gate: unknown argument '$1'"; echo "=== LINUX GATE: NOT RUN [arguments] (bad arguments) ==="; exit 2 ;;
    esac
  done
  check_legs
}

# hold_slot <the script's own arguments>: THE SLOT of a run started on a Linux host (the header). A run whose starter
# already holds a slot for it (--slot-held: the Windows host's hand-off, or this function's own second run) goes on,
# and so does the question, which holds none. Reads slot_held, ready, winroot and PY.
hold_slot() {
  [ -n "${slot_held:-}${ready:-}" ] && return 0
  case "$winroot" in
    [A-Za-z]:\\*)
      echo "linux-gate: started inside WSL on a tree of a Windows drive: this run holds NO gate slot (the pool is the" \
           "Windows host's, and a lock taken here is not one it sees); start it from the Windows host to hold one" ;;
    *)
      "$PY" scripts/pipeline/capacity.py run --label "linux-gate.sh $*" -- bash scripts/linux-gate.sh --slot-held "$@"
      exit $? ;;
  esac
}

# Every --legs name ($legs) is one of the selectable legs, into `wanted`, checked before anything is cloned or built: an
# unknown name would reach the leg dispatch, where `selftests` (which always runs) would write "unknown leg" over the real
# leg's result file.
check_legs() {
  local leg
  IFS=',' read -r -a wanted <<< "$legs"
  for leg in "${wanted[@]}"; do
    case "$leg" in
      unit|repo-drift|characterization|conformance|build-graph|guard) ;;
      *) echo "linux-gate: unknown leg '$leg' (the selectable legs are unit, repo-drift, characterization, conformance, build-graph and guard;"\
              "selftests always runs, and selftests-built with unit or conformance)"
         echo "=== LINUX GATE: NOT RUN [arguments] (bad arguments) ==="; exit 2 ;;
    esac
  done
}

# PY: THE ONE INTERPRETER the gate scripts run (scripts/python-resolve.sh), or the gate is NOT
# RUN. A bare `command -v python3 || command -v python` accepts any name on PATH: a python3 below the
# floor the scripts are written for (3.12) would be taken, and the legs would then fail on their syntax instead of refusing. The
# resolver runs in a subshell, so a host with none ends on this gate's verdict line (exit 2, as every NOT RUN does).
resolve_py() {   # [what to do about it on this host; default: the Linux host's setup]
  if ! PY="$(. "$(dirname "$0")/python-resolve.sh" && printf '%s' "$PY")"; then
    echo "=== LINUX GATE: NOT RUN [interpreter] (python-resolve.sh found no runnable Python here — ${1:-run scripts/wsl/setup-wsl.sh once}) ==="
    exit 2
  fi
}

# ⛔ A GATE LEAVES NOTHING BEHIND ON THE LINUX FILESYSTEM. A gate clones into ~/linux-gate/<tree>
# (a gigabyte and tens of thousands of inodes once built, measured below) plus a <tree>.guard-tmp beside it. Worktrees come and go, so
# clones removed only when the SAME tree is gated again accumulate until they fill the WSL disk (`No space left on device` mid-leg
# reads as thousands of conformance failures, then the distro remounts read-only) or exhaust every inode, ending every Linux gate on the host until
# someone deletes clones by hand. So ONE mechanism owns the gate's footprint:
#  - each gate works in its OWN directory, GATES_ROOT/<tree>.<pid>, holding the clone (<tree>), the guard leg's
#    scratch (guard-tmp, beside the clone, never inside it), each test leg's harness observation log
#    (test_leg) and an `owner` file naming the gate's process (pid and start time, so a reused pid is not mistaken
#    for it);
#  - the gate removes that directory when it ends, on EVERY exit path: its verdict (GREEN, RED, NOT RUN after the
#    clone) through the EXIT trap, and a signal through on_signal, which first ends the legs' process trees. What the
#    gate keeps is what it wrote to the tree's TestResults/linux-gate (every log, trx and the guard's forensics,
#    guard_leg) and the observation logs, which remove_gate copies there first;
#  - a gate killed outright (SIGKILL, or WSL ending the session) runs no trap, so every gate first reaps
#    (reap_gates): a directory whose owner is not running is removed at once, and one with no owner file (the
#    layout of an older gate) when it is this tree's or older than
#    LEGACY_MAX_AGE_S;
#  - then it measures the filesystem (check_disk) and refuses, NOT RUN [disk], below MIN_FREE_INODES free inodes or
#    MIN_FREE_KB free space: a full disk is said before any leg, never discovered as a red inside one.
# The bounds are GATES_HELD times what ONE gate holds at its peak, GATE_INODES and GATE_KB: a run of every leg builds
# TWO clones (the test legs' and the audit clone's). Measured (a hand `linux-gate.sh --nice`, sampled
# every 20 s): 1,714,628 KB and 101,682 inodes at the peak. GATES_HELD is the gates a host holds at once: since
# they are hand runs (and a host-I-O group's), never one per local gate, so 3.
GATES_ROOT="$HOME/linux-gate"
LEGACY_MAX_AGE_S=$((3 * 3600))
GATES_HELD=3
GATE_INODES=110000
GATE_KB=$((1800 * 1024))
MIN_FREE_INODES=$((GATES_HELD * GATE_INODES))
MIN_FREE_KB=$((GATES_HELD * GATE_KB))

# /proc/<pid>/stat, read past the command name (which may hold spaces and parentheses): its fields after the LAST ')'
# are fixed. proc_field <pid> <n> prints field n of those (1 state, 2 parent pid, 20 start time), nothing if no process.
proc_field() {
  local line rest
  { read -r line < "/proc/$1/stat"; } 2>/dev/null || return 1
  rest="${line##*) }"
  set -- $2 $rest
  shift "$1"
  printf '%s' "$1"
}
# The gate in <dir> is still running: its owner file names a pid whose process started when the gate's did.
gate_alive() {
  local pid start
  read -r pid start _ < "$1/owner" 2>/dev/null || return 1
  [ -n "$start" ] && [ "$(proc_field "$pid" 20)" = "$start" ]
}
# reap_gates <root> <tree name>: remove every leftover of a gate that has ended (above), and say what went.
reap_gates() {
  local root="$1" self="$2" d name pid start why now gone=0 names=""
  now="$(date +%s)"
  for d in "$root"/*; do
    [ -e "$d" ] || continue
    name="${d##*/}"
    pid=""; start=""
    [ -f "$d/owner" ] && read -r pid start _ < "$d/owner" 2>/dev/null
    if [ -n "$pid" ] && [ -n "$start" ]; then
      gate_alive "$d" && continue
      why="its gate (pid $pid) has ended"
    elif [ "$name" = "$self" ] || [ "$name" = "$self.guard-tmp" ]; then
      why="this tree's earlier gate"
    elif [ $(( now - $(stat -c %Y "$d" 2>/dev/null || echo "$now") )) -gt "$LEGACY_MAX_AGE_S" ]; then
      why="older than $((LEGACY_MAX_AGE_S / 3600)) h"
    else
      continue
    fi
    if rm -rf "$d"; then
      gone=$((gone + 1)); names="$names $name"
    else
      echo "linux-gate: could not remove $d ($why)"
    fi
  done
  [ "$gone" -gt 0 ] && echo "linux-gate: removed $gone leftover gate director$([ "$gone" -eq 1 ] && echo y || echo ies) under $root:$names"
  return 0
}
# check_disk <dir>: NOT RUN [disk] when the filesystem holding <dir> has too few free inodes or too little free space.
# A filesystem that keeps no inode count (df -i says `-` or 0, as btrfs does) is held to the space bound alone.
check_disk() {
  local itotal ifree kfree
  read -r _ itotal _ ifree _ <<< "$(df -Pi "$1" 2>/dev/null | tail -1)"
  read -r _ _ _ kfree _ <<< "$(df -Pk "$1" 2>/dev/null | tail -1)"
  if ! [[ "$kfree" =~ ^[0-9]+$ ]]; then
    echo "=== LINUX GATE: NOT RUN [disk] (cannot measure the free space of the filesystem holding $1: df -Pk gave no number) ==="
    exit 2
  fi
  if [[ "$itotal" =~ ^[1-9][0-9]*$ ]] && [[ "$ifree" =~ ^[0-9]+$ ]] && [ "$ifree" -lt "$MIN_FREE_INODES" ]; then
    echo "=== LINUX GATE: NOT RUN [disk] ($ifree free inodes on the filesystem holding $1, below the bound" \
         "$MIN_FREE_INODES, after removing every ended gate's leftovers: free them, then gate again) ==="
    exit 2
  fi
  if [ "$kfree" -lt "$MIN_FREE_KB" ]; then
    echo "=== LINUX GATE: NOT RUN [disk] ($((kfree / 1024 / 1024)) GB free on the filesystem holding $1, below the" \
         "bound $((MIN_FREE_KB / 1024 / 1024)) GB, after removing every ended gate's leftovers: free it, then gate again) ==="
    exit 2
  fi
}
# live_gate_of <root> <tree>: the pid of a RUNNING gate of the same tree, if any (its owner file names the tree and a
# pid whose process started when the gate's did).
live_gate_of() {
  local d pid start path
  for d in "$1"/*/; do
    d="${d%/}"
    [ -f "$d/owner" ] || continue
    read -r pid start path < "$d/owner" 2>/dev/null || continue
    [ "$path" = "$2" ] && gate_alive "$d" && { printf '%s' "$pid"; return 0; }
  done
  return 1
}
# busy_line <pid>: the BUSY verdict, naming the gate that holds the tree (its pid and when it started, so a person can find
# it): a second gate's refusal (begin_gate).
busy_line() {
  local since
  since="$(LC_ALL=C ps -o lstart= -p "$1" 2>/dev/null | sed 's/^ *//; s/ *$//')"
  printf '=== LINUX GATE: BUSY — another Linux gate of this tree is running (pid %s%s); this run touched nothing ===' \
    "$1" "${since:+, started $since}"
}
# ready_line: THE QUESTION's answer when a run would start now (the header), naming the head and the legs it would test.
# Reads head and legs.
ready_line() {
  echo "=== LINUX GATE: READY (HEAD ${head:0:9}, legs $legs: a run would start now; this question took no gate slot," \
       "cloned nothing and left TestResults/linux-gate as it was) ==="
}
# begin_gate <root> <tree>: make this gate's own directory (gate, snap, gtmp) and arm its removal on every exit path.
# ⛔ ONE GATE PER TREE AT A TIME. Two runs on one tree share its results directory
# (TestResults/linux-gate, which the planner reads as the tree's newest run) and, if they shared a clone, each would delete the
# other's clone mid-test: a second `enqueue.py land` of a branch would delete the first's clone, and its
# `dotnet test` would hang in the deleted directory holding a gate slot. Each run has its own clone (the pid in
# the directory name), and a second run on a tree whose gate is RUNNING answers `=== LINUX GATE: BUSY ...` (exit 3) before
# it touches anything: BUSY is neither a pass nor a red (gate_verdict.BUSY is the same word). The check and the registration (the owner file) are one step under
# an flock on a dotfile (reap_gates' glob skips it), so two gates started together cannot both pass.
# THE QUESTION (the header) ends here, between the check and the registration: past every refusal, it answers READY
# (ready_line, exit 0) where a run would register its gate.
begin_gate() {
  local name="${2##*/}" me="$BASHPID" other   # captured here: inside $( ) BASHPID is that subshell's
  mkdir -p "$1"
  # util-linux's flock is on every Linux the gate runs on; the Windows host that runs this script's self-test has none,
  # and starts no two gates on one tree.
  exec 8>"$1/.begin.lock"
  if command -v flock >/dev/null 2>&1; then flock 8; fi
  if other="$(live_gate_of "$1" "$2")"; then
    exec 8>&-
    busy_line "$other"; echo; exit 3
  fi
  if [ -n "${ready:-}" ]; then
    exec 8>&-
    ready_line; exit 0
  fi
  gate="$1/$name.$me"
  snap="$gate/$name"
  gtmp="$gate/guard-tmp"
  mkdir -p "$gate" && printf '%s %s %s\n' "$me" "$(proc_field "$me" 20)" "$2" > "$gate/owner"
  exec 8>&-
  trap remove_gate EXIT
  trap 'on_signal 129' HUP
  trap 'on_signal 130' INT
  trap 'on_signal 143' TERM
}
remove_gate() {
  [ -n "${gate:-}" ] || return 0
  # The legs' observation logs go to the tree's results first (test_leg says why they are written here); `out` is the
  # tree's results directory, unset in the self-test.
  if [ -n "${out:-}" ] && compgen -G "$gate/*.observations.log" > /dev/null; then
    cp "$gate"/*.observations.log "$out/" || echo "linux-gate: could not copy the harness observation logs into $out"
  fi
  rm -rf "$gate" || echo "linux-gate: could not remove this gate's directory $gate; the next gate on this host reaps it"
  gate=""
}
# Every descendant of the pids given, by parent pid (field 2), read in ONE pass over /proc.
descendants() {
  local s c p line queue=("$@") found=()
  local -A kids=()
  for s in /proc/[0-9]*/stat; do
    { read -r line < "$s"; } 2>/dev/null || continue
    c="${s#/proc/}"; c="${c%/stat}"
    set -- ${line##*) }
    kids[$2]+=" $c"
  done
  while [ ${#queue[@]} -gt 0 ]; do
    p="${queue[0]}"; queue=("${queue[@]:1}")
    for c in ${kids[$p]:-}; do found+=("$c"); queue+=("$c"); done
  done
  [ ${#found[@]} -gt 0 ] && printf '%s\n' "${found[@]}"
  return 0
}
# A signal ends the gate: its legs (the background jobs and every process under them) are ended FIRST, so nothing
# writes into the clone while it is removed, then the EXIT trap removes it. No verdict is printed: the gate did not
# finish. The ONE build runs in the background too (`wait`), because bash runs a trap only after a FOREGROUND command
# returns, and the build is minutes long.
on_signal() {
  local jobs_now pids=()
  trap - HUP INT TERM
  echo "linux-gate: stopped by a signal; ending the legs and removing this gate's clone"
  jobs_now="$(jobs -p)"
  [ -n "$jobs_now" ] && pids=($jobs_now $(descendants $jobs_now))
  [ ${#pids[@]} -gt 0 ] && kill -TERM "${pids[@]}" 2>/dev/null
  wait 2>/dev/null
  exit "$1"
}

# THE CLONE'S origin/main IS THE TREE'S. A `--shared` clone of the tree's repository has
# the SOURCE repository's local `main` branch as its refs/remotes/origin/main, and nothing advances a local `main`; the tree's
# own origin/main (what the Windows half and the landing read) is usually ahead. A tool that reads origin/main inside the clone
# (a script's self-test that runs git over origin/main on the real tree) would measure a different main than the Windows
# half and turn the gate RED for a branch cut from a newer origin/main. So each clone's origin/main is set to the tree's sha (the
# clone reads the same object store), and DELETED when the tree has none: a tool then says "not checked", never reads local `main`.
# THE CLONE'S origin URL IS THE TREE'S TOO: a --shared clone's origin is the source's PATH, and a tool that
# asks this checkout's origin (the guard hook, which judges a push against it, and its self-test) judged a push to the
# GitHub URL a push ELSEWHERE in the clone and the same repository on the tree: 6 of the hook self-test's cases red on Linux
# only. The push URL is one no push can reach, so a gate clone publishes nothing anywhere (a push to the path it had would
# have written the real repository's refs).
CLONE_PUSH_URL="file:///nonexistent/linux-gate-clones-never-push"
pin_origin() {   # <clone> <the tree's origin/main sha, or empty> <the tree's origin URL, or empty>
  if [ -n "$2" ]; then git -C "$1" update-ref refs/remotes/origin/main "$2"
  else git -C "$1" update-ref -d refs/remotes/origin/main; fi || return 1
  if [ -n "$3" ]; then git -C "$1" remote set-url origin "$3" || return 1; fi
  git -C "$1" remote set-url --push origin "$CLONE_PUSH_URL"
}

# end_gate: THE RECORD, THEN THE VERDICT (the header): the run's last act. A GREEN run whose record cannot be written
# is RED: it proves nothing a landing can read. Reads head, out, tree, ran, bad and PY.
end_gate() {
  local line why
  if [ -z "$bad" ]; then
    line="=== LINUX GATE: GREEN (legs$ran; HEAD ${head:0:9}) ==="
    if why="$("$PY" "$tree/scripts/linux_gate_record.py" write --results "$out" --head "$head" --verdict "$line" 2>&1)"; then
      echo "$line"; exit 0
    fi
    echo "record: RED — the run's record could not be written, and a landing reads the record: ${why:-no output}"
    bad=" record"
  fi
  line="=== LINUX GATE: RED (failed or not run:$bad; HEAD ${head:0:9}; logs in TestResults/linux-gate/) ==="
  "$PY" "$tree/scripts/linux_gate_record.py" write --results "$out" --head "$head" --verdict "$line" > /dev/null 2>&1 \
    || echo "linux-gate: the run's record could not be written"
  echo "$line"; exit 1
}

# start_gate: THE RUN'S REFUSALS, ONE FLOW for a run and for the question (the header): the SDK, the interpreter, the
# tree, the toolchain, the tree's own git, the slot (none for the question), the tree's HEAD, then the gate's
# footprint (reap_gates, check_disk) and begin_gate, where a run registers its gate and the question answers. A run
# goes on after it. Sets PY, tree, winroot, wgit, wpath, head, common and out, and begin_gate's gate, snap and gtmp.
start_gate() {
  [ -d "$HOME/.dotnet" ] && export DOTNET_ROOT="$HOME/.dotnet" PATH="$HOME/.dotnet:$HOME/.dotnet/tools:$HOME/.local/bin:$PATH"
  export DOTNET_CLI_TELEMETRY_OPTOUT=1 DOTNET_NOLOGO=1
  if ! command -v dotnet >/dev/null 2>&1; then
    echo "=== LINUX GATE: NOT RUN [sdk] (no .NET SDK in this Linux environment — run scripts/wsl/setup-wsl.sh once) ==="; exit 2
  fi
  resolve_py
  # tooling_check.py's self-test parses every agent and skill frontmatter with PyYAML:
  # an interpreter without it is NOT RUN with the setup command, never a RED self-test leg.
  if ! "$PY" -c 'import yaml' >/dev/null 2>&1; then
    echo "=== LINUX GATE: NOT RUN [interpreter] ($PY, $(command -v "$PY"), has no PyYAML — run scripts/wsl/setup-wsl.sh once) ==="; exit 2
  fi
  if [ ! -f WiseOwl.Cobol.sln ]; then
    echo "=== LINUX GATE: NOT RUN [tree] (not at a repository root: $(pwd)) ==="; exit 2
  fi
  # ⛔ THE TOOLCHAIN: CI runs exactly the versions of the toolchain.env the merged tree carries, so a Linux run under any other measures
  # what CI will not run; the Windows gate holds its own host to the manifest the same way (gate_host.Host.toolchain).
  # A tool whose version could not be read just now (check's exit 3, toolchain.EXIT_UNREAD: it did not answer, could not
  # start, or answered no version) is its own cause, never an install to make.
  toolchain_rc=0
  toolchain_report="$("$PY" scripts/toolchain.py check --scope gate 2>&1)" || toolchain_rc=$?
  if [ "$toolchain_rc" -eq 3 ]; then
    printf '%s\n' "$toolchain_report"
    echo "=== LINUX GATE: NOT RUN [toolchain-unread] (this host could not read a tool's version just now; it is not shown to be missing, so install nothing — the lines above say what happened) ==="; exit 2
  elif [ "$toolchain_rc" -ne 0 ]; then
    printf '%s\n' "$toolchain_report"
    echo "=== LINUX GATE: NOT RUN [toolchain] (this host's tools are not the merged tree's toolchain.env — the check's last line says why; a worker installs nothing and edits no toolchain.env: a host's tools move only in a toolchain bump, the operator's unit, toolchain.env's header, kb/Work PB5459) ==="; exit 2
  fi
  echo "linux-gate: toolchain (toolchain.env) $(printf '%s\n' "$toolchain_report" | tail -1 | sed 's/^=== TOOLCHAIN: GREEN — gate: //; s/ ===$//')"
  tree="$(pwd)"

  # THIS SCRIPT'S OWN READS OF THE TREE (never exported) go through `wgit`: the TREE'S OWN git, and never one that
  # writes. The alternative, measured: Linux git reading a Windows tree through /mnt took 34 s for the one
  # `status` a run makes (`dirty`, every run, at ~0.5 of one core: the gate's first serial valley). The index's stat data is Windows
  # git's, so Linux git re-read and re-hashed every tracked file across the 9P boundary, and then WROTE the refreshed
  # index back into the real worktree (an "optional lock"), which Windows git rewrote again on its next command. So:
  #  - a tree on a Windows drive (WSL; `wslpath -w` names a drive letter) is read by Windows git (`git.exe` through WSL
  #    interop) with its Windows path, against the stat data it wrote itself: 0.1-1.2 s;
  #  - a tree on a Linux filesystem (a cloud session, a CI-like host) is read by Linux git, as any Linux checkout;
  #  - both pass `--no-optional-locks`, so a read never refreshes the index of the repository it reads.
  # Each arm reports git's paths in this shell's form (`wpath`): a run's clone reads the object store through it.
  winroot="$(wslpath -w "$tree" 2>/dev/null)"
  case "$winroot" in
    [A-Za-z]:\\*)
      if ! command -v git.exe >/dev/null 2>&1; then
        echo "=== LINUX GATE: NOT RUN [tree] (the tree $winroot is on a Windows drive and Windows git (git.exe) is not reachable" \
             "from WSL: enable WSL interop, or Linux git re-hashes the whole tree across /mnt — kb/Work PB2880) ==="; exit 2
      fi
      wgit() { git.exe --no-optional-locks -C "$winroot" "$@"; }
      wpath() { wslpath -u "$(printf '%s' "$1" | tr -d '\r')"; } ;;
    *)
      wgit() { git -c safe.directory='*' --no-optional-locks -C "$tree" "$@"; }
      wpath() { printf '%s' "$1"; } ;;
  esac
  hold_slot "${given[@]}"
  head="$(wgit rev-parse HEAD 2>/dev/null | tr -d '\r')"
  common="$(wgit rev-parse --path-format=absolute --git-common-dir 2>/dev/null)"
  [ -n "$common" ] && common="$(wpath "$common")"
  if [ -z "$head" ] || [ -z "$common" ]; then
    echo "=== LINUX GATE: NOT RUN [tree] (cannot read this tree's HEAD and git directory: $tree) ==="; exit 2
  fi

  # THE GATE READS THIS DIRECTORY (test_population.py TRX_WRITERS): a class red in a trx file here runs
  # first at this worktree's next gate, so a re-gate after a hand run's Linux red shows it first. It holds only the
  # newest run: emptied first.
  out="$tree/TestResults/linux-gate"
  # This gate's footprint (above): reap what ended gates left, refuse on a full filesystem, then work in
  # this gate's own directory, removed on every exit path. begin_gate answers BUSY before a run empties the results
  # directory (after start_gate): a second run on the tree never deletes the first's logs.
  mkdir -p "$GATES_ROOT"
  reap_gates "$GATES_ROOT" "$(basename "$tree")"
  check_disk "$GATES_ROOT"
  begin_gate "$GATES_ROOT" "$tree"
}

leg_status() { printf '%s\n' "$2" > "$out/$1.status"; }   # <leg> <GREEN|RED|NOT RUN>
# THE AUDIT CLONE'S BUILD, then the legs that read it (THE AUDIT CLONE, below): the guard, when asked, and
# `selftests-built` (`self_tests.py --built`), which runs the one self-test that needs a build, filter_population.py's:
# it asks vstest what the BUILT Unit and Conformance assemblies discover. The build makes both whatever --legs asks, so
# the legs asked for decide, never a missing build: the built self-tests run when --legs asks for either assembly they
# read, and are NOT RUN, said in their line, when it asks for neither. The build is made only for a leg that reads it:
# a run that asks for neither the guard nor unit nor conformance (the landing's `--legs repo-drift` run) builds the
# solution once, in its test clone. A failed build is the RED of each leg that reads it.
audit_built_legs() {
  local abrc guard="" built=""
  [[ " ${wanted[*]} " == *" guard "* ]] && guard=1
  case ",$legs," in *,unit,*|*,conformance,*) built=1 ;; esac
  if [ -z "$built" ]; then
    leg_status selftests-built "NOT RUN"
    echo "leg selftests-built: NOT RUN (it reads the unit and conformance assemblies, and --legs '$legs' asks for" \
         "neither of them)" > "$out/selftests-built.result"
  fi
  [ -n "$guard$built" ] || return 0
  ( cd "$auditsnap" && "${nice_prefix[@]}" dotnet build WiseOwl.Cobol.sln -c Debug ) > "$out/build-audits.log" 2>&1
  abrc=$?
  if [ -n "$guard" ]; then
    if [ $abrc -eq 0 ]; then guard_leg > "$out/guard.result" 2>&1 &
    else leg_status guard RED; echo "leg guard: RED — the audit clone's build failed (rc=$abrc; TestResults/linux-gate/build-audits.log)" > "$out/guard.result"; fi
  fi
  if [ -n "$built" ]; then
    if [ $abrc -eq 0 ]; then
      selftests_leg selftests-built "$auditsnap" --built > "$out/selftests-built.result" 2>&1 &
    else
      leg_status selftests-built RED
      echo "leg selftests-built: RED — the audit clone's build failed (rc=$abrc; TestResults/linux-gate/build-audits.log)" > "$out/selftests-built.result"
    fi
  fi
  wait
}

# The hand-off, measured with stand-ins for uname, the interpreter, wsl.exe and cygpath (shell functions, so no fake
# program and no setting is needed, and it runs the same on every host): a Windows host hands every argument to WSL
# verbatim, inside a gate slot, and returns WSL's status; a host with no WSL is NOT RUN, never RED; a Linux host does
# not hand off. THE QUESTION (`--ready`) is measured on the run's own functions: parsed as the run's arguments, handed
# to WSL with no slot, and answered by begin_gate and by the whole start_gate in a scratch tree, which leaves no gate
# and the results directory as it was.
if [ "${1:-}" = "--self-test" ]; then
  fails=0
  check() { if [ "$2" = "$3" ]; then echo "  ok    $1"; else echo "  FAIL  $1"; echo "        want: $3"; echo "        got:  $2"; fails=$((fails + 1)); fi; }
  got="$( uname() { echo MINGW64_NT-10.0-26300; }; cygpath() { echo 'E:\tree'; }; wsl.exe() { :; }
          resolve_py() { PY=slot_runner; }
          slot_runner() { printf '%s|' "$@"; echo; echo "MSYS_NO_PATHCONV=${MSYS_NO_PATHCONV:-unset}"; return 7; }
          run_on_linux --legs unit --nice; )"
  rc=$?
  check "a Windows host hands its arguments to WSL verbatim, in this tree, inside a gate slot, and tells the run so" \
        "$(echo "$got" | sed -n 2p)" \
        "scripts/pipeline/capacity.py|run|--label|linux-gate.sh --legs unit --nice|--|wsl.exe|-d|Ubuntu|--cd|E:\\tree|--exec|bash|-lc|bash scripts/linux-gate.sh \"\$@\"|linux-gate|--slot-held|--legs|unit|--nice|"
  check "the hand-off turns Git Bash's path rewriting off" "$(echo "$got" | sed -n 3p)" "MSYS_NO_PATHCONV=1"
  check "the hand-off's status is WSL's" "$rc" "7"
  got="$( uname() { echo MINGW64_NT-10.0-26300; }; cygpath() { echo 'E:\tree'; }; wsl.exe() { echo "handed off"; }
          python3() { return 1; }; python() { return 1; }; PYTHON=""; run_on_linux --nice 2>/dev/null; )"
  rc=$?
  check "a Windows host with no interpreter to take the slot is NOT RUN, and hands nothing off" "$got $rc" \
        "=== LINUX GATE: NOT RUN [interpreter] (python-resolve.sh found no runnable Python here — this host's own, which takes the run's gate slot: install the toolchain.env version) === 2"
  got="$( slot_held=1; winroot=''; PY=slot_runner; slot_runner() { echo "took a slot"; }; hold_slot --nice; echo "went on" )"
  check "a run whose starter holds its slot takes none" "$got" "went on"
  got="$( slot_held=''; winroot=''; PY=slot_runner; slot_runner() { printf '%s|' "$@"; echo; return 5; }
          hold_slot --legs repo-drift; echo "went on" )"
  rc=$?
  check "a run started on a Linux host runs itself again inside a gate slot, and its status is that run's" "$got $rc" \
        "scripts/pipeline/capacity.py|run|--label|linux-gate.sh --legs repo-drift|--|bash|scripts/linux-gate.sh|--slot-held|--legs|repo-drift| 5"
  got="$( slot_held=''; winroot='E:\tree'; PY=slot_runner; slot_runner() { echo "took a slot"; }; hold_slot --nice; echo "went on" )"
  check "a run started inside WSL on a tree of a Windows drive holds no slot, says so and goes on" \
        "$(echo "$got" | sed -n '1s/:.*//p;2p' | tr '\n' '|')" "linux-gate|went on|"
  # THE QUESTION's arguments and its hand-off: the run's own parse, and WSL with no gate slot around it.
  got="$( legs=unit; slot_held=''; ready=''; given=(); parse_args --legs repo-drift --ready
          echo "ready=$ready legs=$legs given=${given[*]}" )"
  check "--ready is one of the run's own arguments, beside its legs" "$got" \
        "ready=1 legs=repo-drift given=--legs repo-drift --ready"
  got="$( legs=unit; given=(); parse_args --ready --bogus; echo "accepted" )"
  rc=$?
  check "the question refuses a bad argument as a run does, exit 2" "$(echo "$got" | tail -1) $rc" \
        "=== LINUX GATE: NOT RUN [arguments] (bad arguments) === 2"
  got="$( uname() { echo MINGW64_NT-10.0-26300; }; cygpath() { echo 'E:\tree'; }; resolve_py() { PY=slot_runner; }
          slot_runner() { echo "took a slot"; }; wsl.exe() { printf '%s|' "$@"; echo "MSYS_NO_PATHCONV=${MSYS_NO_PATHCONV:-unset}"; return 4; }
          ready=1; run_on_linux --legs repo-drift --ready; )"
  rc=$?
  check "a Windows host hands the question to WSL verbatim with no gate slot, and its status is WSL's" "$got $rc" \
        "-d|Ubuntu|--cd|E:\\tree|--exec|bash|-lc|bash scripts/linux-gate.sh \"\$@\"|linux-gate|--legs|repo-drift|--ready|MSYS_NO_PATHCONV=1 4"
  got="$( uname() { echo MINGW64_NT-10.0-26300; }; cygpath() { echo 'E:\tree'; }; wsl.exe() { echo "handed off"; }
          python3() { return 1; }; python() { return 1; }; PYTHON=""; ready=1; run_on_linux --ready 2>/dev/null; )"
  rc=$?
  check "a Windows host with no interpreter answers the question as it refuses a run, NOT RUN [interpreter], exit 2" \
        "$(echo "$got" | sed 's/ (.*//') $rc" "=== LINUX GATE: NOT RUN [interpreter] 2"
  got="$( slot_held=''; ready=1; winroot=''; PY=slot_runner; slot_runner() { echo "took a slot"; }; hold_slot --ready; echo "went on" )"
  check "the question started on a Linux host takes no slot" "$got" "went on"
  got="$( uname() { echo Darwin; }; PATH=/nonexistent; run_on_linux --nice; )"
  rc=$?
  check "a host with no WSL is NOT RUN" "$got" "=== LINUX GATE: NOT RUN [host] (this host is Darwin, not Linux, and has no WSL to run the gate on) ==="
  check "a host with no WSL exits 2, as every NOT RUN does" "$rc" "2"
  got="$( uname() { echo Linux; }; wsl.exe() { echo "handed off"; }; run_on_linux --nice; echo "stayed" )"
  check "a Linux host runs the gate itself" "$got" "stayed"
  got="$( legs=unit,selftests; check_legs; echo "accepted" )"
  rc=$?
  check "an unknown --legs name is NOT RUN (bad arguments) before anything runs" "$(echo "$got" | tail -1)" \
        "=== LINUX GATE: NOT RUN [arguments] (bad arguments) ==="
  check "an unknown --legs name exits 2" "$rc" "2"
  got="$( legs=unit,repo-drift,characterization,conformance,build-graph,guard; check_legs; echo "accepted ${wanted[*]}" )"
  check "the six selectable legs are accepted, in order" "$got" "accepted unit repo-drift characterization conformance build-graph guard"
  # The interpreter, through the one resolver, with stand-in interpreters (shell functions the resolver's probe runs):
  # `return 1` answers the floor probe as an interpreter below 3.12 (or the Store alias) does, `return 0` as one at it.
  got="$( python3() { return 1; }; python() { return 0; }; PYTHON=""; resolve_py; echo "$PY" )"
  check "a python3 below the floor is passed over for a python at it" "$got" "python"
  got="$( pinned-python() { return 0; }; python3() { return 0; }; PYTHON=pinned-python; resolve_py; echo "$PY" )"
  check "an explicit \$PYTHON is probed first" "$got" "pinned-python"
  got="$( python3() { return 1; }; python() { return 1; }; PYTHON=""; resolve_py 2>/dev/null; echo "resolved $PY" )"
  rc=$?
  check "no runnable Python at the floor is NOT RUN, never a leg run on a wrong interpreter" "$got" \
        "=== LINUX GATE: NOT RUN [interpreter] (python-resolve.sh found no runnable Python here — run scripts/wsl/setup-wsl.sh once) ==="
  check "no runnable Python exits 2, as every NOT RUN does" "$rc" "2"
  # THE GATE'S FOOTPRINT, on real directories and real processes in a scratch root of its own.
  st_root="$(mktemp -d "${TMPDIR:-/tmp}/linux-gate-self-test.XXXXXX")"
  trap 'rm -rf "$st_root" "$st_root.sync"' EXIT
  # THE RECORD, THEN THE VERDICT, with a stand-in for the record's writer that leaves its arguments in a scratch file.
  record_writer() { printf '%s|' "$@" > "$st_root/record.args"; return "${record_rc:-0}"; }
  got="$( head=0123456789abcdef; out=/results; tree=/tree; ran=" selftests repo-drift"; bad=""; PY=record_writer; end_gate )"
  rc=$?
  check "a green run prints its verdict after its record is written, exit 0" "$got $rc" \
        "=== LINUX GATE: GREEN (legs selftests repo-drift; HEAD 012345678) === 0"
  check "the record's writer is given the results directory, the whole head and the verdict line" "$(cat "$st_root/record.args")" \
        "/tree/scripts/linux_gate_record.py|write|--results|/results|--head|0123456789abcdef|--verdict|=== LINUX GATE: GREEN (legs selftests repo-drift; HEAD 012345678) ===|"
  got="$( head=0123456789abcdef; out=/results; tree=/tree; ran=" selftests"; bad=" repo-drift"; PY=record_writer; end_gate )"
  rc=$?
  check "a red run writes its record too, exit 1" "$got $rc|$(cat "$st_root/record.args")" \
        "=== LINUX GATE: RED (failed or not run: repo-drift; HEAD 012345678; logs in TestResults/linux-gate/) === 1|/tree/scripts/linux_gate_record.py|write|--results|/results|--head|0123456789abcdef|--verdict|=== LINUX GATE: RED (failed or not run: repo-drift; HEAD 012345678; logs in TestResults/linux-gate/) ===|"
  got="$( head=0123456789abcdef; out=/results; tree=/tree; ran=" selftests"; bad=""; PY=record_writer; record_rc=1; end_gate )"
  rc=$?
  check "a green run whose record cannot be written is RED, naming the record, exit 1" "$(echo "$got" | tail -1) $rc" \
        "=== LINUX GATE: RED (failed or not run: record; HEAD 012345678; logs in TestResults/linux-gate/) === 1"
  rm -f "$st_root/record.args"   # the arms below count what a gate leaves in this root
  # Each exit path of a gate removes its directory: its verdict (0 GREEN, 1 RED, 2 a NOT RUN after the clone) through
  # the EXIT trap, and a signal mid-way through on_signal, which first ends the legs (a background job and the process
  # under it) so nothing writes into the clone while it goes.
  for want in 0 1 2; do
    got="$( ( begin_gate "$st_root" /e/trees/wt-exit; mkdir -p "$snap" "$gtmp"; : > "$snap/built.dll"; exit "$want" ) \
            >/dev/null 2>&1; echo "rc=$?"; ls "$st_root" )"
    check "a gate that ends with status $want removes its clone, its guard scratch and its owner file" "$got" "rc=$want"
  done
  # The signal arm reads every process's /proc entry, which the gate's host (Linux, where run_on_linux puts every gate)
  # serves at once and Cygwin's emulation of it on Windows at about half a second each: there it is said, not run. It
  # runs in the Linux gate's selftests leg and in CI's linux-self-tests job.
  if [ "$(uname -s)" != "Linux" ]; then
    echo "  n/a   a gate stopped by a signal mid-way ends its legs' process trees and removes its clone" \
         "(on $(uname -s); it runs on Linux, the gate's only host)"
  else
  # SYNCHRONIZED, NEVER TIMED (no wall-clock limit in a test: a 20 s
  # watchdog fails a slow correct gate and 5 s polls pass without testing). The leg's GRANDCHILD (a
  # process under the background job, which only on_signal's /proc walk finds) starts a child of its own, BLOCKS TERM
  # and the probe signal, and only then says READY through a fifo: the gate blocks on that before it signals itself.
  # The grandchild and its child hold the write end of a second fifo, HELD, which the arm reads to its end: end of file
  # is the moment both have exited, so the arm waits for their exit itself. After the gate has exited (on_signal sent
  # its TERMs and reaped its jobs), the arm sends the grandchild a PROBE, SIGVTALRM, so a grandchild the stop never
  # reached ends too, and says so. The grandchild takes the first of the two signals with sigwait and records TERM when
  # TERM is that one or is still pending beside it, PROBE otherwise: a blocked signal is queued, never lost, so what it
  # records is whether a TERM was ever sent to it, whatever the order its signals come in or the load the host is under.
  # ⛔ It is NOT a bash trap: a grandchild that is `bash -c` with a TERM trap does not, under load, run it before the
  # probe's trap ended the shell, although on_signal had sent the TERM. Measured: 2 of 256 runs of this arm,
  # 32 at a time, recorded PROBE while on_signal's own record showed `kill -TERM` sent to the leg, the grandchild and
  # its child with status 0 (the Linux gate's selftests leg runs this arm beside the build).
  # The grandchild is Python, the one interpreter (resolve_py: NOT RUN [interpreter] without one, as the gate itself).
  # A stop that does not end its jobs keeps on_signal's wait, and so this arm, from returning: the self-test runner
  # reports it HANG (scripts/self_tests.py, a non-observation), never a pass.
  resolve_py
  sync="$st_root.sync"
  mkdir -p "$sync" && mkfifo "$sync/ready" "$sync/held"
  got="$( ( begin_gate "$st_root" /e/trees/wt-signal; mkdir -p "$snap"
            ( "$PY" -c '
import os, signal, subprocess, sys
marker, ready = sys.argv[1:3]
under = subprocess.Popen(["sleep", "infinity"], pass_fds=(3,))
signal.pthread_sigmask(signal.SIG_BLOCK, {signal.SIGTERM, signal.SIGVTALRM})
with open(ready, "w") as f:
    print(os.getpid(), file=f)
got = {signal.sigwait({signal.SIGTERM, signal.SIGVTALRM})} | signal.sigpending()
with open(marker, "a") as f:
    print("TERM" if signal.SIGTERM in got else "PROBE", file=f)
under.kill()
under.wait()
' "$sync/marker" "$sync/ready" 3>"$sync/held" &
              wait ) &
            leg=$!
            read -r child < "$sync/ready"; echo "$leg $child" > "$sync/pids"
            kill -TERM "$BASHPID"; wait ) >/dev/null 2>&1 &
          gate_pid=$!
          exec 5<"$sync/held"
          wait "$gate_pid"; rc=$?
          read -r leg child < "$sync/pids"
          kill -VTALRM "$child" 2>/dev/null
          cat <&5 >/dev/null; exec 5<&-
          alive=""; kill -0 "$leg" 2>/dev/null && alive=" leg"
          echo "rc=$rc alive:${alive:- none} leg-child: $(cat "$sync/marker")"; ls "$st_root" )"
  rm -rf "$sync"
  check "a gate stopped by a signal mid-way ends its legs' process trees and removes its clone" "$got" \
        "rc=143 alive: none leg-child: TERM"
  fi
  # ONE GATE PER TREE: a second gate on a tree whose gate is RUNNING answers BUSY (exit 3) and touches
  # nothing (the running gate's directory stays, no directory of its own); another tree, or a tree whose gate has
  # ended, starts.
  ( : ) & wait $!; dead=$!
  me="$BASHPID"; mkdir -p "$st_root"/{busy.1,ended.2}
  echo "$me $(proc_field "$me" 20) /e/trees/wt-busy" > "$st_root/busy.1/owner"
  echo "$dead 12345 /e/trees/wt-ended" > "$st_root/ended.2/owner"
  got="$( ( begin_gate "$st_root" /e/trees/wt-busy; echo "started" ) 2>&1; echo "rc=$?"; ls "$st_root" | tr '\n' ' ' )"
  since="$(LC_ALL=C ps -o lstart= -p "$me" 2>/dev/null | sed 's/^ *//; s/ *$//')"
  check "a second gate on a tree whose gate runs answers BUSY, exit 3, and creates nothing" "$got" \
        "=== LINUX GATE: BUSY — another Linux gate of this tree is running (pid $me${since:+, started $since}); this run touched nothing ===
rc=3
busy.1 ended.2 "
  got="$( ( begin_gate "$st_root" /e/trees/wt-other; echo "started" ) 2>&1 | tail -1 )"
  check "a gate on another tree starts beside it" "$got" "started"
  got="$( ( begin_gate "$st_root" /e/trees/wt-ended; echo "started" ) 2>&1 | tail -1 )"
  check "a gate on a tree whose earlier gate has ended starts" "$got" "started"
  # THE QUESTION ends in begin_gate: the run's BUSY on a tree whose gate runs, else READY where the run would register.
  got="$( ( ready=1; head=0123456789abcdef; legs=repo-drift; begin_gate "$st_root" /e/trees/wt-busy; echo "registered" ) 2>&1
          echo "rc=$?" )"
  check "the question on a tree whose gate runs answers the run's BUSY line, exit 3" \
        "$(echo "$got" | sed -n '1s/ (pid .*//p;2p' | tr '\n' '|')" \
        "=== LINUX GATE: BUSY — another Linux gate of this tree is running|rc=3|"
  got="$( ( ready=1; head=0123456789abcdef; legs=repo-drift; begin_gate "$st_root" /e/trees/wt-free; echo "registered" ) 2>&1
          echo "rc=$?"; ls "$st_root" | tr '\n' ' ' )"
  check "the question on a tree no gate holds answers READY, exit 0, and registers no gate" "$got" \
        "=== LINUX GATE: READY (HEAD 012345678, legs repo-drift: a run would start now; this question took no gate slot, cloned nothing and left TestResults/linux-gate as it was) ===
rc=0
busy.1 ended.2 "
  rm -rf "${st_root:?}"/*
  # Reaping: an ended gate's directory goes whatever its age, a live one stays; a directory in the layout before this
  # mechanism (no owner file) goes when it is this tree's or older than the bound, and stays otherwise.
  ( : ) & wait $!; dead=$!
  mkdir -p "$st_root"/{ended.1,live.2,noowner.3,old-tree,young-tree,young-tree.guard-tmp,wt-self,wt-self.guard-tmp}
  echo "$dead 12345 /e/trees/ended" > "$st_root/ended.1/owner"
  me="$BASHPID"; echo "$me $(proc_field "$me" 20) /e/trees/live" > "$st_root/live.2/owner"
  : > "$st_root/noowner.3/owner"
  touch -d "@$(( $(date +%s) - LEGACY_MAX_AGE_S - 60 ))" "$st_root/old-tree"
  reaped="$(reap_gates "$st_root" wt-self)"
  check "reaping removes the ended gate, the old and this tree's earlier directories, and keeps the live and young ones" \
        "$(ls "$st_root" | tr '\n' ' ')" "live.2 noowner.3 young-tree young-tree.guard-tmp "
  check "reaping says what it removed" "$reaped" \
        "linux-gate: removed 4 leftover gate directories under $st_root: ended.1 old-tree wt-self wt-self.guard-tmp"
  rm -rf "${st_root:?}"/*
  # The start check, over a stand-in df: it can fail, on inodes and on space, before anything is cloned.
  fake_df() {  # <free inodes> <free KB>, as `df -P` prints them
    eval "df() { case \"\$1\" in -Pi) printf 'Filesystem Inodes IUsed IFree IUse%% Mounted\n/dev/sdd 16777216 0 $1 0%% /\n' ;;
                 -Pk) printf 'Filesystem 1024-blocks Used Available Capacity Mounted\n/dev/sdd 263174212 0 $2 0%% /\n' ;; esac; }"
  }
  got="$( fake_df 277216 207000000; check_disk /x; echo "started" )"; rc=$?
  check "too few free inodes is NOT RUN [disk], before any clone" "$got" \
        "=== LINUX GATE: NOT RUN [disk] (277216 free inodes on the filesystem holding /x, below the bound $MIN_FREE_INODES, after removing every ended gate's leftovers: free them, then gate again) ==="
  check "too few free inodes exits 2, as every NOT RUN does" "$rc" "2"
  got="$( fake_df 14000000 1048576; check_disk /x; echo "started" )"; rc=$?
  check "too little free space is NOT RUN [disk]" "$got" \
        "=== LINUX GATE: NOT RUN [disk] (1 GB free on the filesystem holding /x, below the bound $((MIN_FREE_KB / 1024 / 1024)) GB, after removing every ended gate's leftovers: free it, then gate again) ==="
  check "too little free space exits 2" "$rc" "2"
  got="$( fake_df 14000000 207000000; check_disk /x; echo "started" )"
  check "room on both bounds starts the gate" "$got" "started"
  got="$( fake_df - 207000000; check_disk /x; echo "started" )"
  check "a filesystem that counts no inodes is held to the space bound alone" "$got" "started"
  # THE DISK BOUNDS are GATES_HELD gates of the measured footprint (inodes and space), so a growth of the gate is one constant.
  check "the disk bounds are GATES_HELD gates of the measured footprint (inodes and space)" \
        "$MIN_FREE_INODES $MIN_FREE_KB" "$((GATES_HELD * GATE_INODES)) $((GATES_HELD * GATE_KB))"
  got="$( df() { return 1; }; check_disk /x; echo "started" )"
  check "a filesystem df cannot measure is NOT RUN [disk], never assumed roomy" "$got" \
        "=== LINUX GATE: NOT RUN [disk] (cannot measure the free space of the filesystem holding /x: df -Pk gave no number) ==="
  # THE CLONE'S origin/main IS THE TREE'S: the source's local `main` is one commit behind the tree's
  # origin/main, as it is whenever nothing has advanced it; the clone inherits the stale one until pin_origin sets it.
  pin="$st_root/pin"; mkdir -p "$pin" && git init -q -b main "$pin/src" \
    && git -C "$pin/src" -c user.name=t -c user.email=t@t -c commit.gpgsign=false commit -q --allow-empty -m one \
    && stale="$(git -C "$pin/src" rev-parse HEAD)" \
    && git -C "$pin/src" -c user.name=t -c user.email=t@t -c commit.gpgsign=false commit -q --allow-empty -m two \
    && ahead="$(git -C "$pin/src" rev-parse HEAD)" \
    && git -C "$pin/src" update-ref refs/remotes/origin/main "$ahead" \
    && git -C "$pin/src" reset -q --hard "$stale" \
    && git clone -q --shared --no-checkout "$pin/src" "$pin/clone"
  check "a --shared clone's origin/main is the SOURCE's local main, not the tree's origin/main (the defect the pin answers)" \
        "$(git -C "$pin/clone" rev-parse refs/remotes/origin/main)" "$stale"
  check "a --shared clone's origin URL is the SOURCE's path, not the tree's origin (the defect PB6796's pin answers)" \
        "$(git -C "$pin/clone" remote get-url origin | sed 's#.*/pin/#pin/#')" "pin/src"   # Git Bash records a drive path, Linux a POSIX one
  pin_origin "$pin/clone" "$ahead" "https://example.invalid/tree-origin.git"
  check "pin_origin sets the clone's origin/main to the tree's, so a tool reads the same main as the Windows half" \
        "$(git -C "$pin/clone" rev-parse refs/remotes/origin/main)" "$ahead"
  check "pin_origin sets the clone's origin URL to the tree's, so the guard hook judges a push as it does on the tree" \
        "$(git -C "$pin/clone" remote get-url origin)" "https://example.invalid/tree-origin.git"
  check "and its push URL to one no push reaches, so a gate clone publishes nothing" \
        "$(git -C "$pin/clone" remote get-url --push origin)" "$CLONE_PUSH_URL"
  pin_origin "$pin/clone" "" ""
  check "a tree with no origin/main leaves the clone none, never the source's local main" \
        "$(git -C "$pin/clone" rev-parse --verify -q refs/remotes/origin/main || echo none)" "none"
  # THE QUESTION END TO END: the run's own start_gate in a scratch tree that holds an earlier run's record, with
  # stand-ins for the SDK, the interpreter (its PyYAML and the toolchain check; a gate slot it is asked for says so),
  # wslpath (a tree on a Linux filesystem) and df. The question answers READY, exit 0, takes no slot, leaves no gate
  # directory and the results directory as it was; the same flow as a run begins its gate there.
  q="$st_root/question"; qt="$q/tree"; mkdir -p "$qt/TestResults/linux-gate" "$q/gates" && : > "$qt/WiseOwl.Cobol.sln" \
    && git init -q -b main "$qt" && git -C "$qt" -c user.name=t -c user.email=t@t -c commit.gpgsign=false commit -q --allow-empty -m one \
    && echo '{"schema": 1, "verdict": "an earlier run"}' > "$qt/TestResults/linux-gate/record.json"
  record_before="$(cat "$qt/TestResults/linux-gate/record.json")"
  question_py() { case "$1" in -c) return 0 ;; scripts/toolchain.py) echo "=== TOOLCHAIN: GREEN — gate: planted ===" ;;
                                *) echo "took a slot: $*" ;; esac; }
  start_in_tree() {   # <ready: 1 or empty> <slot_held: 1 or empty>: start_gate in the scratch tree, in a subshell
    ( cd "$qt" || exit 9
      HOME="$q/home"; GATES_ROOT="$q/gates"; ready="$1"; slot_held="$2"; legs=repo-drift; given=(--legs repo-drift)
      dotnet() { :; }; resolve_py() { PY=question_py; }; wslpath() { return 1; }; fake_df 14000000 207000000
      start_gate; echo "registered $(ls "$GATES_ROOT")" )
  }
  got="$(start_in_tree 1 '')"
  rc=$?
  check "the question in a tree a run would start in answers READY, exit 0, after the run's toolchain line" \
        "$(echo "$got" | sed 's/HEAD [0-9a-f]*,/HEAD <head>,/') $rc" \
        "linux-gate: toolchain (toolchain.env) planted
=== LINUX GATE: READY (HEAD <head>, legs repo-drift: a run would start now; this question took no gate slot, cloned nothing and left TestResults/linux-gate as it was) === 0"
  check "the question took no slot, left no gate directory and left the results directory as it was" \
        "$(ls -A "$q/gates" | grep -v '^\.begin\.lock$' | tr '\n' ' ')|$(ls -A "$qt/TestResults/linux-gate" | tr '\n' ' ')|$(cat "$qt/TestResults/linux-gate/record.json")" \
        "|record.json |$record_before"
  got="$(start_in_tree '' 1)"
  check "the same flow as a run (its starter holding its slot) begins its gate in the gates root" \
        "$(echo "$got" | tail -1 | sed 's/tree\.[0-9]*$/tree.<pid>/')" "registered tree.<pid>"
  got="$( cd "$qt" && HOME="$q/home"; PATH=/nonexistent; ready=1; start_gate )"
  rc=$?
  check "the question makes the run's own refusals: no SDK is the run's NOT RUN [sdk], exit 2" "$got $rc" \
        "=== LINUX GATE: NOT RUN [sdk] (no .NET SDK in this Linux environment — run scripts/wsl/setup-wsl.sh once) === 2"
  # THE AUDIT CLONE'S BUILD AND THE LEGS THAT READ IT, through audit_built_legs with the build and the legs planted:
  # --legs that asks for one of the two assemblies `selftests-built` reads starts it, as both do; --legs that asks for
  # neither is NOT RUN, said; the build is made only for a leg that reads it (the guard, or the built self-tests); a
  # failed build is the RED of each leg that reads it.
  built_legs() {   # <legs> <the planted build's status> -> built or not|the guard's status|the built half's status|its line
    ( out="$st_root/built"; auditsnap="$st_root"; legs="$1"; build_rc="$2"; nice_prefix=(); mkdir -p "$out"
      IFS=',' read -r -a wanted <<< "$legs"
      dotnet() { return "$build_rc"; }; selftests_leg() { leg_status "$1" GREEN; echo "leg $1: ran ${*:3}"; }
      guard_leg() { leg_status guard GREEN; }
      audit_built_legs
      printf '%s|%s|%s|%s' "$([ -e "$out/build-audits.log" ] && echo built || echo "no build")" \
        "$(cat "$out/guard.status" 2>/dev/null || echo -)" "$(cat "$out/selftests-built.status")" \
        "$(cat "$out/selftests-built.result")"
      rm -rf "$out" )
  }
  check "--legs that asks for one of the two assemblies the built self-tests read builds and starts them, either one, as both do" \
        "$(built_legs unit,repo-drift,build-graph 0) $(built_legs conformance 0) $(built_legs unit,conformance 0)" \
        "built|-|GREEN|leg selftests-built: ran --built built|-|GREEN|leg selftests-built: ran --built built|-|GREEN|leg selftests-built: ran --built"
  check "--legs that asks for no leg that reads the audit clone's build makes none, and the built self-tests are NOT RUN, said" \
        "$(built_legs repo-drift 0)" \
        "no build|-|NOT RUN|leg selftests-built: NOT RUN (it reads the unit and conformance assemblies, and --legs 'repo-drift' asks for neither of them)"
  check "the guard alone is a leg that reads the build: it is built and the guard starts" "$(built_legs repo-drift,guard 0 | cut -d'|' -f1-3)" \
        "built|GREEN|NOT RUN"
  check "a failed audit build is the RED of each leg that reads it" "$(built_legs unit,guard 1 | sed 's/ (rc=.*//')" \
        "built|RED|RED|leg selftests-built: RED — the audit clone's build failed"
  if [ "$fails" -eq 0 ]; then echo "=== LINUX-GATE SELF-TEST: GREEN ==="; exit 0; fi
  echo "=== LINUX-GATE SELF-TEST: RED ($fails) ==="; exit 1
fi

legs="unit,repo-drift,characterization,conformance,build-graph,guard"
nice_prefix=()
slot_held=""
ready=""   # THE QUESTION (--ready, the header)
given=()   # the arguments as given, less --slot-held: what hold_slot hands the run it starts inside a slot
parse_args "$@"
run_on_linux "$@"
start_gate
rm -rf "$out"; mkdir -p "$out"
dirty="$(wgit status --porcelain --untracked-files=no 2>/dev/null | tr -d '\r' | grep -v ' STATUS.md$' | wc -l)"
# TRIPWIRE (group G's): nothing below may write to the REAL repository. The clone makes that true by
# construction; this snapshot makes any future breach LOUD instead of silent. (Not the worktree list: other agents add
# and remove worktrees of the shared repository while this runs.)
repo_state() { printf '%s|%s' "$(wgit rev-parse HEAD 2>/dev/null)" "$(wgit config --get core.worktree 2>/dev/null)"; }
state_before="$(repo_state)"
repo_written() {   # 0 (and the RED line) when something wrote to the REAL repository since state_before
  local state_after
  state_after="$(repo_state)"
  [ "$state_after" != "$state_before" ] || return 1
  echo "repository: RED — something wrote to the REAL repository (HEAD|core.worktree before: $state_before," \
       "after: $state_after). Undo it, then find what escaped the clone."
}
main_sha="$(wgit rev-parse --verify --quiet origin/main 2>/dev/null | tr -d '\r')"
origin_url="$(wgit remote get-url origin 2>/dev/null | tr -d '\r')"
if ! git -c safe.directory='*' clone --quiet --shared --no-checkout "$common" "$snap" > "$out/clone.log" 2>&1 \
   || ! git -C "$snap" -c advice.detachedHead=false checkout --quiet "$head" >> "$out/clone.log" 2>&1 \
   || ! pin_origin "$snap" "$main_sha" "$origin_url" >> "$out/clone.log" 2>&1; then
  echo "=== LINUX GATE: NOT RUN [tree] (could not clone HEAD ${head:0:9} into $snap; see TestResults/linux-gate/clone.log) ==="; exit 2
fi
corpus_red=""
echo "linux-gate: Linux clone of HEAD ${head:0:9} at $snap"
# The GPL GnuCOBOL corpus is git-ignored, so a clone never has it; `scripts/corpus_sweep.py --self-test` (the population
# invariant, run with the self-tests) is RED without it by design. Copy the tree's (no network), then apply THE one corpus rule the Windows gate and the battery apply
# (scripts/external_corpus.py): fetch when still absent, and a failed fetch is a named red.
if [ -d tests/external/gnucobol ]; then
  mkdir -p "$snap/tests/external" && cp -r tests/external/gnucobol "$snap/tests/external/"
fi
if ! "$PY" "$snap/scripts/external_corpus.py" ensure --repo "$snap" > "$out/corpus-fetch.log" 2>&1; then
  echo "linux-gate: EXTERNAL CORPUS FETCH FAILED, POPULATION UNMEASURED (TestResults/linux-gate/corpus-fetch.log); a corpus_sweep.py --self-test red is attributable to it"
  corpus_red=" corpus-fetch"
fi
[ "$dirty" -gt 0 ] && echo "linux-gate: NOTE — $dirty uncommitted tracked change(s) are NOT tested (the clone is HEAD)"

bad="$corpus_red"; ran=""
# The legs run in PARALLEL: one after another they used about 10 % of a 32-CPU WSL VM (351 s alone). The
# clone is built ONCE (`dotnet build WiseOwl.Cobol.sln`) and every leg runs against that build, each to its
# own log. A background leg cannot set this shell's variables, so each writes its report lines to <leg>.result and
# GREEN|RED|NOT RUN to <leg>.status; after `wait` they are printed in a fixed order and folded into the verdict.
# `selftests` needs no build, so it starts beside the build. Every script self-test runs on Linux through the ONE runner
# CI runs: `selftests` is `"$PY" scripts/self_tests.py`, `selftests-built` its `--built` half, which
# reads the built test assemblies. They are path-sensitive: a drive-letter path that Linux reads as relative can turn CI
# red after a green Windows run. (leg_status and audit_built_legs are above the self-test, which measures them.)
selftests_leg() {  # <leg name> <clone> [runner arguments…]
  local name="$1" dir="$2"; shift 2
  local start rc secs verdict
  start=$(date +%s)
  ( cd "$dir" && "${nice_prefix[@]}" "$PY" scripts/self_tests.py "$@" ) > "$out/$name.log" 2>&1
  rc=$?
  secs=$(( $(date +%s) - start ))
  verdict="$(grep -E '^=== SELF-TESTS: ' "$out/$name.log" | tail -1)"
  if [ $rc -eq 0 ] && [[ "$verdict" == "=== SELF-TESTS: GREEN"* ]]; then
    leg_status "$name" GREEN; echo "leg $name: GREEN in ${secs}s — $verdict"
  else
    # A red runner prints its WHOLE log less the self-tests that passed: trim what passed, never what failed.
    leg_status "$name" RED
    echo "leg $name: RED (rc=$rc) in ${secs}s — ${verdict:-no self-test verdict; see TestResults/linux-gate/$name.log}"
    grep -vE '^self-test .*: GREEN in ' "$out/$name.log" | sed 's/^/    /'
  fi
}
guard_leg() {
  # CI's `guard` job, and the nightly's: the NIST suite through the
  # `cobol` CLI from bash, the manifest audit, the baseline check and the guard's own self-tests — the one CI Linux
  # job that runs a SCRIPT rather than `dotnet test`, so it needs its own leg: its red is invisible to
  # every other leg. Its scratch is private to this clone (guard-fast.sh's own mktemp directory and every
  # group's lie under TMPDIR, and implementers run this gate concurrently). It runs in the AUDIT clone,
  # whose build its own `dotnet build` of the CLI finds up to date.
  # ⛔ The scratch lies BESIDE the clone, never inside it: `selftests-built` runs at the same time and
  # keys its inputs by every untracked file of the clone (scripts/self_test_inputs.py), so a guard temp file listed by
  # `git ls-files -o` and deleted before `git hash-object` reads it makes that leg NOT RUN.
  # Its forensics (the evidence of every non-MATCH) go to the tree's TestResults, the one place a gate's results outlive
  # the clone; guard-fast.sh then removes its own scratch whatever the verdict.
  local start rc secs summary
  start=$(date +%s)
  mkdir -p "$gtmp"
  ( cd "$auditsnap" && TMPDIR="$gtmp" GUARD_FORENSICS="$out/guard-forensics" "${nice_prefix[@]}" bash scripts/guard-fast.sh ) \
    > "$out/guard.log" 2>&1
  rc=$?
  secs=$(( $(date +%s) - start ))
  summary="$(grep -E '^=== (NIST \(|NIST AUDIT: population|ALL GREEN|FAILURES)' "$out/guard.log" | tr '\n' ' ')"
  if [ $rc -eq 0 ] && grep -qx '=== ALL GREEN ===' "$out/guard.log"; then
    leg_status guard GREEN; echo "leg guard: GREEN in ${secs}s — $summary"
  else
    # A red guard prints its WHOLE log less the per-program verdicts that came out as predicted: trim what passed,
    # never what failed. The audit's findings and every non-matching verdict's evidence stay.
    leg_status guard RED
    echo "leg guard: RED (rc=$rc) in ${secs}s — ${summary:-no guard verdict; see TestResults/linux-gate/guard.log}"
    grep -vE '^ *[A-Z][A-Z0-9]+: (MATCH|TERMINATES EC-|NO BASELINE)' "$out/guard.log" | sed 's/^/    /'
  fi
}
test_leg() {  # <leg> <project> — `dotnet test --no-build` against the ONE build
  local leg="$1" proj="$2" start rc secs summary
  start=$(date +%s)
  # Scrubbed: a gate-leg handshake or VSTest* variable inherited from the caller would narrow the run
  # to PART of its assembly while it exits 0. The one statement of that rule is test_population.py.
  # The harness's observation log (tests/_shared/HarnessLog.cs: every retry and non-observation of a child process, with
  # its budget, its work and the host's load, and every scratch directory a test could not remove) is this gate's own,
  # never a temp file every gate on the host appends to. It is written in the gate's directory on the
  # LINUX filesystem and copied to TestResults/linux-gate as the gate ends (remove_gate), never written there directly:
  # that directory is a Windows drive mounted over 9P, where an append beside a reader of the same file is not reliable.
  # Measured under WSL on /mnt/e: one process appending (open, seek to the end, write, close) while another
  # re-read the file lost 8 to 14 of 800 lines per run, and the reader's read failed with ENODATA ("No data available");
  # the same run on the Linux filesystem lost none and failed none. HarnessLogTests reads the log beside its writers,
  # and on /mnt/e its read fails.
  # A FRESH Python bytecode cache per leg, as CI's watched steps get from `inert_lane.py watch`: the watch here runs
  # beside the legs, never above them, so without it a script a test runs would be served from the
  # __pycache__ an earlier import left (the build's), unopened and unseen, and this watch would miss
  # scripts/standard_streams.py, which CI's watch reports.
  ( cd "$snap" && export WISEOWL_COBOL_HARNESS_LOG="$gate/$leg.observations.log" \
      && export PYTHONPYCACHEPREFIX="$gate/$leg.pycache" \
      && "${nice_prefix[@]}" "$PY" "$snap/scripts/test_population.py" scrubbed dotnet test "$proj" \
      --no-build --no-restore --logger "trx;LogFileName=$leg.trx" --results-directory "$out" ) > "$out/$leg.log" 2>&1
  rc=$?
  secs=$(( $(date +%s) - start ))
  summary="$(grep -E '^(Passed!|Failed!)' "$out/$leg.log" | tail -1)"
  if [ $rc -eq 0 ] && grep -qE '^Passed!' "$out/$leg.log"; then
    leg_status "$leg" GREEN; echo "leg $leg: GREEN in ${secs}s — $summary"
  else
    leg_status "$leg" RED
    echo "leg $leg: RED (rc=$rc) in ${secs}s — ${summary:-no test summary; see TestResults/linux-gate/$leg.log}"
    grep -E '^\s+Failed ' "$out/$leg.log" | head -20 | sed 's/^/    /'
  fi
}

# THE AUDIT CLONE: the script self-tests are AUDITS that read inert paths by design, and the guard is
# no `dotnet test` leg, so they run in a clone of their own, outside the inert watch of the test legs below. `selftests` starts at once; the clone's own build, made only when --legs asks for a leg that reads it,
# then starts `selftests-built` when --legs asks for unit or conformance (audit_built_legs: it reads both assemblies,
# which that build makes whatever --legs asks) and the guard when asked. Every one writes its leg's .status and .result
# like any leg.
auditsnap="$snap.audits"
rm -rf "$auditsnap"
order=(selftests)
if git -c safe.directory='*' clone --quiet --shared --no-checkout "$common" "$auditsnap" >> "$out/clone.log" 2>&1 \
   && git -C "$auditsnap" -c advice.detachedHead=false checkout --quiet "$head" >> "$out/clone.log" 2>&1 \
   && pin_origin "$auditsnap" "$main_sha" "$origin_url" >> "$out/clone.log" 2>&1; then
  selftests_leg selftests "$auditsnap" > "$out/selftests.result" 2>&1 &
  audit_built_legs &
else
  for leg in selftests guard selftests-built; do
    leg_status "$leg" RED
    echo "leg $leg: RED — could not clone HEAD ${head:0:9} into $auditsnap (TestResults/linux-gate/clone.log)" > "$out/$leg.result"
  done
fi
start=$(date +%s)
( cd "$snap" && "${nice_prefix[@]}" dotnet build WiseOwl.Cobol.sln -c Debug ) > "$out/build.log" 2>&1 &
wait $!   # in the background, so a signal reaches on_signal during the build (bash defers a trap past a foreground command)
brc=$?
echo "linux-gate: ONE build of WiseOwl.Cobol.sln in $(( $(date +%s) - start ))s (rc=$brc); the test legs run in parallel against it"
# THE ONE BUILD IS FINAL. The legs run the CLI, which is safe only while nothing builds this clone again
# (the guard's own `dotnet build` of the CLI now runs in the audit clone). A fresh clone's second build once recompiled the frontend
# and everything above it (the generated parser joined Compile after the SDK hashed it), replacing the `cobol` apphost
# while the conformance leg ran it: "No such file or directory", "Text file busy". The fix is the build's own
# (WiseOwl.Cobol.Frontend.csproj, AntlrGenerationDriftTests); this fingerprint of the CLI's output names a recurrence as
# itself instead of as a red in whichever leg ran the binary at that moment.
cli_fingerprint() { find "$snap/src/WiseOwl.Cobol.Cli/bin" -type f -printf '%i %T@ %P\n' 2>/dev/null | sort; }
cli_before="$(cli_fingerprint)"
if [ $brc -ne 0 ]; then
  echo "linux-gate: the Linux BUILD failed; see TestResults/linux-gate/build.log"
  grep -E ' error ' "$out/build.log" | sort -u | head -10 | sed 's/^/    /'
fi
# THE INERT WATCH: every inert path of the clone is watched while the legs run; the watcher's command
# waits for the stop file this script writes once the legs end. Its readiness is its events file.
watch_events="$out/inert-watch.events"; watch_stop="$out/inert-watch.stop"; watch_pid=""
rm -f "$watch_events" "$watch_stop"
if [ $brc -eq 0 ]; then
  ( cd "$snap" && "$PY" scripts/inert_lane.py watch --root "$snap" --events "$watch_events" \
      -- bash -c 'while [ ! -e "$1" ]; do sleep 1; done' inert-watch "$watch_stop" ) > "$out/inert-watch.log" 2>&1 &
  watch_pid=$!
  for _ in $(seq 1 240); do [ -e "$watch_events" ] || ! kill -0 "$watch_pid" 2>/dev/null && break; sleep 0.25; done
fi
for leg in "${wanted[@]}"; do
  order+=("$leg")
  case "$leg" in
    unit)             proj="tests/WiseOwl.Cobol.Tests.Unit/WiseOwl.Cobol.Tests.Unit.csproj" ;;
    repo-drift)       proj="tests/WiseOwl.Cobol.Tests.RepoDrift/WiseOwl.Cobol.Tests.RepoDrift.csproj" ;;
    characterization) proj="tests/WiseOwl.Cobol.Tests.Characterization/WiseOwl.Cobol.Tests.Characterization.csproj" ;;
    conformance)      proj="tests/WiseOwl.Cobol.Tests.Conformance/WiseOwl.Cobol.Tests.Conformance.csproj" ;;
    build-graph)      proj="tests/WiseOwl.Cobol.Tests.BuildGraph/WiseOwl.Cobol.Tests.BuildGraph.csproj" ;;
    guard)            continue ;;   # the audit clone runs it (audit_built_legs)
  esac
  if [ $brc -ne 0 ]; then
    leg_status "$leg" RED; echo "leg $leg: RED — the Linux BUILD failed (rc=$brc)" > "$out/$leg.result"; continue
  fi
  test_leg "$leg" "$proj" > "$out/$leg.result" 2>&1 &
done
# selftests-built runs in the audit clone, after that clone's build (audit_built_legs).
order+=(selftests-built)
# Every leg, never the watcher: it ends only once the stop file exists.
for job in $(jobs -p); do [ "$job" = "$watch_pid" ] || wait "$job"; done
if [ -n "$watch_pid" ]; then
  order+=(inert-watch)
  touch "$watch_stop"
  wait "$watch_pid"; wrc=$?
  wverdict="$(grep -E '^=== INERT WATCH: ' "$out/inert-watch.log" | tail -1)"
  if [ $wrc -eq 0 ] && [[ "$wverdict" == "=== INERT WATCH: GREEN"* ]]; then
    leg_status inert-watch GREEN; echo "leg inert-watch: GREEN — $wverdict" > "$out/inert-watch.result"
  else
    leg_status inert-watch RED
    { echo "leg inert-watch: RED (rc=$wrc) — ${wverdict:-no watch verdict; see TestResults/linux-gate/inert-watch.log}"
      sed 's/^/    /' "$out/inert-watch.log"; } > "$out/inert-watch.result"
  fi
fi
for leg in "${order[@]}"; do
  cat "$out/$leg.result"
  st="$(cat "$out/$leg.status" 2>/dev/null)"
  case "$st" in
    GREEN) ran="$ran $leg" ;;
    "NOT RUN") ;;   # only selftests-built is ever NOT RUN, when --legs asks for neither assembly it reads (said in its line)
    *) bad="$bad $leg" ;;
  esac
done
[ $brc -ne 0 ] && bad="$bad build"
if [ $brc -eq 0 ] && [ "$(cli_fingerprint)" != "$cli_before" ]; then
  echo "build: RED — the CLI's output changed after the ONE build while the legs ran (a second build of the same tree" \
       "was not a no-op, kb/Work PB3529); a leg that ran the CLI meanwhile may have failed for that alone. Changed:"
  diff <(printf '%s\n' "$cli_before") <(cli_fingerprint) | grep -E '^[<>]' | head -10 | sed 's/^/    /'
  bad="$bad build-rewritten"
fi

repo_written && bad="$bad repository-written"

end_gate
