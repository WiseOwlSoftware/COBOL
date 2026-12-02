#!/usr/bin/env python3
# SELF-TEST-PLATFORM: windows — it runs the wave script under node, which the Windows hosts (where Claude Code's Workflow runtime runs it) and CI's Windows job carry and the WSL distribution scripts/wsl/setup-wsl.sh provisions does not
"""THE ROLLING WAVE, RUN: wf_rolling_wave.js executed under node with stub agents (kb/Work PB3381, PB6580).

    python scripts/orchestrator/test_rolling_wave.py

The wave script's rules were once pinned only as source text (the plan_wave cases), so a hold that kept a finished
predecessor off main behind its same-file successor (wave 1118: six DONE groups, none landed in seven hours) was never
seen to run. This runs the script itself, as the Workflow runtime does (its body as an async function of `args`, `agent`,
`parallel`, `log` and `phase`), against scripted agent results keyed by each agent's label, and checks the ORDER of what
happened. Expected results come from the rules (MANDATORY-PRACTICES O2, the workstream references/rolling-wave.md,
DESIGN-orchestrator-loop.md section 4.9), never from what the script does:
  1. THE HAND-OFF (kb/Work PB6580): the wave reviews nothing and finishes no findings; each READY, DONE or DISCHARGED
     return runs ONE `landing_driver.py wake` naming the wave, the group, the status and the branch (run for real here,
     against a scratch coordination directory: the wake record is the driver's), and any other end (SPLIT, BLOCKED,
     STALLED, NO-RESULT) wakes nothing; the wave's result lists READY branches as `staged` and DONE ones as `handed`;
  2. a same-file successor starts once its predecessor's result is in (no review loop to wait for), merges the
     predecessor's branch and head, and is told the predecessor's path to main is the landing driver's (or, for an
     unfinished predecessor, that its commits are reviewed with the successor's);
  3. a GATE HANDED TO THE WAVE (kb/Work PB3536): an agent that returns GATE-PENDING with its gate's run directory is
     awaited through the gate's own reader (`gate.py --await`, run for real here on planted run directories): GREEN
     continues as DONE (handed to the driver), RED goes to a gate finisher whose own return is handed, and a run that
     never writes a verdict ends STALLED after the await windows, handed to nobody;
  4. each implementer makes its own scratch directory its very first command (kb/Work PB5097), a group's routed model
     reaches its implementer (kb/Work PB3868), and every workflow template (`wf_*.js`) parses as an ES module under
     `node --check`.
No clock decides anything: each stub agent yields to the event loop once and returns its scripted result.
"""
import json
import os
import pathlib
import re
import shutil
import subprocess
import sys

HERE = pathlib.Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))
import coord  # noqa: E402  (the coordination directory's environment variable, the wake's own reader)
sys.path.append(str(pathlib.Path(__file__).resolve().parents[1]))  # scripts/, for standard_streams
from standard_streams import ensure_utf8  # noqa: E402

WAVE = HERE.parents[1] / ".claude" / "skills" / "workstream" / "templates" / "wf_rolling_wave.js"

# The runtime the Workflow tool gives a script, as stubs. A label with no scripted result throws, as a dead agent does.
HARNESS = r"""
import { readFileSync } from 'node:fs'
import { spawnSync } from 'node:child_process'
const src = readFileSync(process.argv[2], 'utf8').replace(/^export const meta/m, 'const meta')
const scenario = JSON.parse(readFileSync(process.argv[3], 'utf8'))
const [python, runGateLegs, driver] = [process.argv[4], process.argv[5], process.argv[6]]
// the one mechanical agent of awaitGate runs the REAL `gate.py --await` on the run directory its prompt names
// (kb/Work PB3536): the wave and every other reader of a gate read one verdict file through one function
function gateAwaitAgent(prompt) {
  const [, run, worktree, wait] = /--await "([^"]+)" --worktree "([^"]*)" --wait-s (\S+)/.exec(prompt)
  // run from another directory than the worktree, as the wave's agent runs from the main checkout (review R1-1)
  const p = spawnSync(python, [runGateLegs, '--await', run, '--worktree', worktree, '--wait-s', wait],
                      { encoding: 'utf8', cwd: process.env.HARNESS_ELSEWHERE })
  return { exit: p.status, line: (p.stdout || p.stderr || '').trim().split(/\r?\n/).pop() || '' }
}
// the one mechanical agent of handOff runs the REAL `landing_driver.py wake` its prompt names (kb/Work PB6580), against
// the scratch coordination directory the environment names, so the wake record the driver reads is the one checked
function wakeAgent(prompt) {
  const [, why] = /landing_driver\.py wake --why "([^"]+)"/.exec(prompt)
  const p = spawnSync(python, [driver, 'wake', '--why', why], { encoding: 'utf8' })
  return { exit: p.status, line: (p.stdout || p.stderr || '').trim().split(/\r?\n/).pop() || '' }
}
const events = []
const prompts = {}
const models = {}
const types = {}
const queues = Object.fromEntries(Object.entries(scenario.agents).map(([k, v]) => [k, [...v]]))
async function agent(prompt, opts) {
  const label = opts.label
  events.push('start:' + label)
  ;(prompts[label] = prompts[label] || []).push(prompt)
  ;(models[label] = models[label] || []).push('model' in opts ? opts.model : '(none)')
  ;(types[label] = types[label] || []).push(opts.agentType)
  await new Promise(r => setImmediate(r))
  let res
  if (label.startsWith('gate-await-')) res = gateAwaitAgent(prompt)
  else if (label.startsWith('wake-') && !scenario.dead_wake) res = wakeAgent(prompt)
  else {
    const q = queues[label]
    if (!q || !q.length) throw new Error('no scripted result for ' + label)
    res = q.shift()
  }
  events.push('end:' + label)
  return res
}
const parallel = fns => Promise.all(fns.map(f => f()))
const log = m => events.push('log:' + m)
const phase = () => {}
const AsyncFunction = Object.getPrototypeOf(async function () {}).constructor
const out = await new AsyncFunction('args', 'agent', 'parallel', 'log', 'phase', src)(scenario.args, agent, parallel, log, phase)
console.log(JSON.stringify({ out, events, prompts, models, types }))
"""

fails: list[str] = []
checked: list[str] = []


def check(name: str, ok: bool, detail: object = "") -> None:
    checked.append(name)
    if not ok:
        fails.append(f"{name}: {detail}")


def args(groups: list[dict], **extra) -> dict:
    return {"scratch": "S", "wave": "9", "stop_file": "S/STOP-w9", "global_stop": "C/STOP", "concurrency": 2,
            "implementer_ceiling_min": 0, "groups": groups, **extra}


def impl(branch: str, head: str, status: str = "DONE") -> dict:
    return {"status": status, "branch": branch, "worktree": f"W/{branch}", "base": "b0", "head": head,
            "report": f"R/{branch}-report.md", "gate_verdict": "GREEN", "summary": "s"}


def run(tmp: pathlib.Path, name: str, scenario: dict) -> dict:
    """Run one scenario in its own scratch and coordination directory; -> the harness's output plus `wakes`, the wake
    records the driver would read (landing-driver/wake.json, one per call: the record is rewritten, so each call's is
    read from the driver's own log line in the events)."""
    scratch = tmp / name
    scratch.mkdir()
    cdir = scratch / "coord"
    cdir.mkdir()
    scenario["args"]["scratch"] = str(scratch)
    (tmp / f"{name}.json").write_text(json.dumps(scenario), encoding="utf-8", newline="\n")
    p = subprocess.run(["node", str(tmp / "harness.mjs"), str(tmp / "wave.js"), str(tmp / f"{name}.json"),
                        sys.executable, str(HERE.parent / "gate.py"), str(HERE / "landing_driver.py")],
                       capture_output=True, text=True, encoding="utf-8",
                       env={**os.environ, "HARNESS_ELSEWHERE": str(scratch), coord.ENV: str(cdir)})
    if p.returncode != 0:
        fails.append(f"{name}: node exited {p.returncode}: {p.stderr.strip()[-800:]}")
        return {"out": {"staged": [], "handed": [], "results": []}, "events": [], "prompts": {}, "models": {},
                "types": {}, "wake": None}
    out = json.loads(p.stdout.strip().splitlines()[-1])
    wake = cdir / "landing-driver" / "wake.json"
    out["wake"] = json.loads(wake.read_text(encoding="utf-8")) if wake.exists() else None
    return out


def at(events: list[str], prefix: str) -> int:
    """The index of the first event starting with `prefix`, or a large number when none does."""
    return next((i for i, e in enumerate(events) if e.startswith(prefix)), 10 ** 9)


def main() -> int:
    sys.path.insert(0, str(HERE.parent))
    from scratch_repo import remove_tree, scratch_dir  # noqa: PLC0415  (scripts/: the one scratch fixture)
    if shutil.which("node") is None:
        print("FAIL: node is not on PATH (the wave script runs under node here; this file declares the platforms that carry it)")
        return 1
    tmp = scratch_dir("rolling-wave-test-")
    try:
        (tmp / "harness.mjs").write_text(HARNESS, encoding="utf-8", newline="\n")
        (tmp / "wave.js").write_text(WAVE.read_text(encoding="utf-8"), encoding="utf-8", newline="\n")
        groups = [{"letter": "A", "lead": "PB1", "notes": "PB1", "codes": "C1"},
                  {"letter": "B", "lead": "PB2", "notes": "PB2", "codes": "C2", "after": "A"}]

        # 1, 2. a DONE predecessor is handed to the driver at once, and its successor starts right after its result
        r = run(tmp, "done", {"args": args(groups), "agents": {
            "impl-A-PB1": [impl("bA", "a1")], "impl-B-PB2": [impl("bB", "b1", "READY")]}})
        ev, pr, ty = r["events"], r["prompts"], r["types"]
        check("1: the wave starts no reviewer and no review finisher (kb/Work PB6580)",
              all(t in ("cobol-implementer", "cobol-locator") for ts in ty.values() for t in ts)
              and not any(e.startswith("start:") and "review" in e for e in ev), ty)
        check("1: each READY or DONE return wakes the driver once, before the successor starts",
              at(ev, "end:wake-A") < at(ev, "start:impl-B-PB2") < at(ev, "start:wake-B") < 10 ** 9
              and sum(e.startswith("start:wake-") for e in ev) == 2, ev)
        wa = (pr.get("wake-A") or [""])[0]
        check("1: the wake names the wave, the group, its status and its branch, and runs nothing else",
              'python scripts/orchestrator/landing_driver.py wake --why "w9 A DONE bA"' in wa and "Run exactly ONE command" in wa, wa)
        check("1: the wake ran for real: the driver's wake record names the last return",
              (r["wake"] or {}).get("why") == "w9 B READY bB", r["wake"])
        check("1: the wake's answer is logged with the path it handed",
              any(e.startswith("log:A: DONE bA handed to the landing driver: exit 0: driver: none runs") for e in ev), ev)
        check("1: READY is staged for a train and DONE handed to the review lane",
              ([x["branch"] for x in r["out"]["staged"]], [x["branch"] for x in r["out"]["handed"]]) == (["bB"], ["bA"]),
              r["out"])
        bp = (pr.get("impl-B-PB2") or [""])[0]
        check("2: the successor merges the predecessor's branch and head and is told its path is the landing driver's",
              "git merge bA" in bp and "head a1" in bp and "Its path to main is the landing driver's" in bp
              and "returned unfinished" not in bp, bp)

        # 1. an end that is not READY, DONE or DISCHARGED wakes nothing; DISCHARGED is handed too
        solo = [{"letter": "A", "lead": "PB1", "notes": "PB1", "codes": "C1"},
                {"letter": "C", "lead": "PB3", "notes": "PB3", "codes": "C3"},
                {"letter": "D", "lead": "PB4", "notes": "PB4", "codes": "C4"}]
        r = run(tmp, "ends", {"args": args(solo), "agents": {
            "impl-A-PB1": [impl("bA", "a1", "SPLIT")], "impl-C-PB3": [impl("bC", "c1", "BLOCKED")],
            "impl-D-PB4": [impl("bD", "d1", "DISCHARGED")]}})
        ev = r["events"]
        check("1: SPLIT and BLOCKED wake nothing; DISCHARGED is handed",
              ([e for e in ev if e.startswith("start:wake-")], [x["branch"] for x in r["out"]["handed"]])
              == (["start:wake-D"], ["bD"]), ev)
        r = run(tmp, "dead", {"args": args(solo[:1]), "agents": {}})
        check("1: a dead implementer (NO-RESULT) wakes nothing",
              not any(e.startswith("start:wake-") for e in r["events"]) and r["out"]["results"][0]["status"] == "NO-RESULT",
              r["events"])
        r = run(tmp, "dead-wake", {"args": args(solo[:1]), "dead_wake": True, "agents": {"impl-A-PB1": [impl("bA", "a1")]}})
        check("1: a wake that dies is logged and the branch is still listed for the driver (its cycle reads it unwoken)",
              any("the wake gave no answer; the driver reads it at its next cycle" in e for e in r["events"])
              and [x["branch"] for x in r["out"]["handed"]] == ["bA"], r["events"])

        # 2. an unfinished predecessor: the successor starts at once, merges what it left, and reviews it with its own
        r = run(tmp, "split", {"args": args(groups), "agents": {
            "impl-A-PB1": [impl("bA", "a1", "SPLIT")], "impl-B-PB2": [impl("bB", "b1")]}})
        bp = (r["prompts"].get("impl-B-PB2") or [""])[0]
        check("2: a SPLIT predecessor's successor merges its branch and is told its commits are reviewed with its own",
              "git merge bA" in bp and "returned unfinished" in bp and "reviewed with yours" in bp, bp)

        # THE START SIGNAL (kb/Work PB5097): progress.py reports a group with no report and no act as QUEUED, so an implementer's
        # prompt makes its scratch directory <wave scratch>\w<wave><letter>\ its very first command, one per group.
        started = run(tmp, "start", {"args": args(groups), "agents": {
            "impl-A-PB1": [impl("bA", "a1")], "impl-B-PB2": [impl("bB", "b1")]}})["prompts"]
        impl_a, impl_b = ((started.get(k) or [""])[0] for k in ("impl-A-PB1", "impl-B-PB2"))
        scratch1 = str(tmp / "start")
        check("PB5097: each implementer is told to make its own scratch directory its very first command (the loop's start signal)",
              (f"YOUR VERY FIRST COMMAND, before you read anything else, creates your scratch directory {scratch1}\\w9a\\" in impl_a,
               f"{scratch1}\\w9b\\" in impl_b, f"{scratch1}\\w9b\\" in impl_a),
              (True, True, False))

        # EVERY WORKFLOW TEMPLATE PARSES (review R1-1). Expected from the runtime's contract (the HARNESS above): a template is the
        # body of an async function of `args`, `agent`, `parallel`, `log` and `phase`, its `export const meta` read as a constant,
        # so `node --check` of that wrapper must exit 0. A reworded string literal once carried an unescaped apostrophe that no
        # audit saw (wf_lane1_draft.js on 26361636d), and every dispatch of that workflow failed before any agent ran.
        for template in sorted(WAVE.parent.glob("wf_*.js")):
            module = tmp / (template.stem + ".mjs")
            body = re.sub(r"^export const meta", "const meta", template.read_text(encoding="utf-8"), flags=re.M)
            module.write_text("async function workflow(args, agent, parallel, log, phase) {\n" + body + "\n}\n",
                              encoding="utf-8", newline="\n")
            syntax = subprocess.run(["node", "--check", str(module)], capture_output=True, text=True, encoding="utf-8")
            check(f"{template.name} parses as an ES module", syntax.returncode == 0, syntax.stderr.strip()[-400:])

        # THE IMPLEMENTER'S MODEL (kb/Work PB3868). Expected from the rule (MANDATORY-PRACTICES P1): a group's own `model`
        # (the planner's routing) is passed to its implementer; a group without one passes NO model, so the harness runs
        # the `model` of .claude/agents/cobol-implementer.md, the default's one home.
        rm = run(tmp, "models", {"args": args([{"letter": "A", "lead": "PB1", "notes": "PB1", "codes": "C1"},
                                              {"letter": "B", "lead": "PB2", "notes": "PB2", "codes": "C2", "model": "opus"}]),
                                "agents": {"impl-A-PB1": [impl("bA", "a1")], "impl-B-PB2": [impl("bB", "b1")]}})
        m = rm["models"]
        check("PB3868: a group without a model passes none to its implementer (the agent definition's default runs)",
              m.get("impl-A-PB1") == ["(none)"], m)
        check("PB3868: a group's routed model is passed to its implementer", m.get("impl-B-PB2") == ["opus"], m)

        # 3. A GATE HANDED TO THE WAVE (kb/Work PB3536). Planted run directories: a GREEN verdict, a RED one, and one
        #    whose gate process (this test's own, alive throughout) never writes a verdict.
        runs = tmp / "gate-runs"
        import gate  # noqa: PLC0415  (the gate's reader: its PENDING exit is the one the wave waits through)
        import gate_verdict  # noqa: PLC0415
        import gate_host  # noqa: PLC0415
        import gate_runs  # noqa: PLC0415
        js_pending = re.search(r"^const AWAIT_PENDING_EXIT = (\d+)$", WAVE.read_text(encoding="utf-8"), re.M)
        check("3: the wave's AWAIT_PENDING_EXIT is gate_runs.AWAIT_PENDING_EXIT, never BUSY's exit",
              bool(js_pending) and int(js_pending.group(1)) == gate_runs.AWAIT_PENDING_EXIT != gate_verdict.EXIT_BUSY,
              js_pending and js_pending.group(1))

        def gate_run(name: str, verdict: str | None, exit_code: int = 0) -> str:
            run_dir = runs / name
            run_dir.mkdir(parents=True)
            (run_dir / "gate.pid").write_text(json.dumps({"pid": os.getpid()}), encoding="utf-8", newline="\n")
            if verdict:
                (run_dir / "verdict.json").write_text(json.dumps({"verdict": verdict, "line": f"=== BUILD-LOCAL GATE: {verdict} — planted ===",
                                                                 "exit_code": exit_code}), encoding="utf-8", newline="\n")
            return str(run_dir)

        def pending(branch: str, head: str, run_dir: str) -> dict:
            return {**impl(branch, head, "GATE-PENDING"), "gate_run": run_dir, "gate_verdict": "pending"}

        one = solo[:1]
        gate_args = {"gate_await_wait_s": 0, "gate_await_windows": 2}
        gate_run("green", "GREEN")
        # the form an agent returns (review R1-1 of wave 1152): the run RELATIVE to its worktree, read from elsewhere
        r = run(tmp, "gate-green", {"args": args(one, **gate_args), "agents": {
            "impl-A-PB1": [{**pending("bA", "a1", "green"), "worktree": str(runs)}]}})
        ev, res = r["events"], {x["letter"]: x for x in r["out"]["results"]}
        check("3: GATE-PENDING -> GREEN: the wave awaits the handed gate's verdict file (named relative to the agent's "
              "worktree, read from another directory), then hands the branch to the driver as DONE",
              at(ev, "end:gate-await-implementer-1") < at(ev, "start:wake-A") < 10 ** 9
              and [x["branch"] for x in r["out"]["handed"]] == ["bA"] and res["A"].get("status") == "DONE"
              and res["A"].get("claimed") == "GATE-PENDING" and "GREEN — planted" in (res["A"].get("gate_verdict") or "")
              and (r["wake"] or {}).get("why") == "w9 A DONE bA", (ev, res.get("A")))
        red_run = gate_run("red", "RED", 1)
        r = run(tmp, "gate-red", {"args": args(one, **gate_args), "agents": {
            "impl-A-PB1": [pending("bA", "a1", red_run)], "gatefix-A-r1": [impl("bA3", "a3")]}})
        ev, pr = r["events"], r["prompts"]
        gp = (pr.get("gatefix-A-r1") or [""])[0]
        check("3: GATE-PENDING -> RED: a gate finisher merges the branch and is told the gate's verdict, and ITS branch "
              "is handed to the driver (never the red head)",
              at(ev, "end:gate-await-implementer-1") < at(ev, "start:gatefix-A-r1") < at(ev, "start:wake-A") < 10 ** 9
              and "git merge bA" in gp and red_run in gp and "RED — planted" in gp
              and [x["branch"] for x in r["out"]["handed"]] == ["bA3"] and (r["wake"] or {}).get("why") == "w9 A DONE bA3",
              (ev, gp))
        # a gate that RUNS and never writes a verdict: a run of a real worktree whose gate lock is held, its label naming the
        # run (what Gate.run writes); the reader asks that lock, never the pid file (review R1-1 of wave 20261104)
        from scratch_repo import ScratchRepo  # noqa: PLC0415  (scripts/: the one scratch fixture)
        stuck_wt = ScratchRepo.init(tmp / "stuck-wt").path
        stuck_dir = stuck_wt / gate_runs.RUN_ROOT / "stuck"
        stuck_dir.mkdir(parents=True)
        gate_runs.write_pid(stuck_dir, os.getpid())
        stuck_lock = gate.ExclusiveLock.try_take(
            gate_host.Host(stuck_wt).lock_path(), f"gate {stuck_wt} (pid 7, since T{gate_runs.RUN_LABEL}{stuck_dir})")
        r = run(tmp, "gate-stuck", {"args": args(one, **gate_args), "agents": {
            "impl-A-PB1": [pending("bA", "a1", str(stuck_dir))]}})
        ev, res = r["events"], {x["letter"]: x for x in r["out"]["results"]}
        check("3: a handed gate that never writes a verdict ends STALLED after the await windows: handed to nobody, "
              "never re-gated by the wave",
              res["A"].get("status") == "STALLED" and sum(e.startswith("start:gate-await-") for e in ev) == 2
              and not any(e.startswith("start:wake-") or e.startswith("start:gatefix") for e in ev)
              and not r["out"]["handed"] and r["wake"] is None, (ev, res.get("A")))
        stuck_lock.release()
    finally:
        remove_tree(tmp)
    for f in fails:
        print("FAIL:", f)
    print(f"rolling wave self-test: {len(checked) - len(fails)}/{len(checked)} checks OK")
    return 1 if fails else 0


if __name__ == "__main__":
    ensure_utf8()
    sys.exit(main())
