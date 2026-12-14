#!/usr/bin/env python3
"""The audits-only run (`gate.py --audits-only`; DESIGN-orchestrator-loop.md section 17.7): THE DRIFT TEST that it
runs the gate's audit set, as the gate runs it. Both are planted over one FakeHost world and must hand `Host.audits` the same lane
tooling flag and the same change scope; over the real Host the command list it counts is `Host.audit_commands`, which is
gate_audits.AUDITS (less TOOLING_ONLY when the change touches no tooling), never a copy; and its verdict line is GREEN or RED with
the gate's own reasons and exit code. The named run (`--audit NAME`) runs exactly the named audits, each alone, and says a name
the tree's gate has not ABSENT."""
import sys
from pathlib import Path

import fixtures
import selftest_cases
from gate_audits import AUDITS, TOOLING_ONLY
from gate_fake_host import FakeHost
from gate_host import Host
from scratch_repo import scratch_dir
from standard_streams import ensure_utf8

gate_mod = selftest_cases.subject(__file__)   # scripts/gate.py


def _audits_only(root, name: str, base: str | None = None, **fake) -> tuple[int, FakeHost, list[str]]:
    d = root / name
    d.mkdir()
    host = FakeHost(d, d / "gate.lock", **fake)
    lines: list[str] = []
    return gate_mod.audits_only(host, base, lines.append), host, lines


def case_00_audits_only_runs_the_gates_audit_phase(expect):
    root, sink, gate, said = fixtures.world()
    for plant in (set(), {"tooling"}, {"tooling-lane"}, {"inert"}):
        tag = "-".join(sorted(plant)) or "full"
        o, g = gate(f"gate-{tag}", plant=plant, trees=["tree-x"], base="b" * 40)
        rc, a, lines = _audits_only(root, f"only-{tag}", plant=plant, trees=["tree-x"], base="b" * 40)
        expect.equal(f"lane {tag}: the audits-only run hands Host.audits what the gate hands it (the lane's tooling flag, "
                     "the (base, measured tree) change scope, a red self-test's callback), so it runs the gate's audit "
                     "set and nothing else",
                     (a.audited, a.tooling_seen, a.change_seen, a.at_once_seen, g.at_once_seen, a.built, a.slots_taken,
                      a.hosts_run),
                     (g.audited, g.tooling_seen, g.change_seen, True, True, False, 0, []))
    rc, a, lines = _audits_only(root, "given-base", base="c" * 40, trees=["tree-y"])
    expect.equal("a --base is the change's cut point, as the gate's", a.change_seen, ("c" * 40, "tree-y"))


def case_10_its_verdict_is_the_gates_audit_reasons(expect):
    root, *_ = fixtures.world()
    rc, _, lines = _audits_only(root, "green")
    expect("GREEN: exit 0 and one verdict line that says the whole population did NOT run",
           rc == 0 and lines[-1].startswith(gate_mod.AUDITS_VERDICT + "GREEN") and "did NOT run" in lines[-1]
           and "PLANTED-AUDIT-OUTPUT" in lines, str(lines))
    rc, _, lines = _audits_only(root, "red", plant={"audit"})
    expect("RED: exit 1, the audit's own output printed, and the verdict names the gate's reason (`RENDERED VIEWS RED`)",
           rc == 1 and lines[-1].startswith(gate_mod.AUDITS_VERDICT + "RED — RENDERED VIEWS RED")
           and "PLANTED-AUDIT-OUTPUT" in lines, str(lines))


def case_20_the_real_host_counts_the_one_list(expect):
    root, *_ = fixtures.world()
    expect("over the real Host the audits it runs are gate_audits.AUDITS (less TOOLING_ONLY with no tooling touched), the "
           "list the gate runs: Host.audit_commands, never a copy",
           Host(root).audit_commands(True) == AUDITS
           and [n for n, _ in Host(root).audit_commands(False)] == [n for n, _ in AUDITS if n not in TOOLING_ONLY])
    src = (gate_mod.REPO / "scripts" / "gate.py").read_text(encoding="utf-8")
    body = src[src.index("\ndef audits_only("):src.index("\ndef ", src.index("\ndef audits_only(") + 1)]
    expect("audits_only names no audit and no audit script: it reaches the list only through the Host (a copied name here is "
           "a second list that drifts)",
           not any(f'"{n}"' in body or cmd[0] in body for n, cmd in AUDITS), body[:200])


def case_25_named_audits_run_each_alone_and_say_an_absent_name(expect):
    """`--audits-only --audit NAME` (gate.named_audits; DESIGN-landing-pipeline.md section 5.2): exactly the named audits
    of the tree's gate, a TOOLING_ONLY one included, with the change scope the whole run hands; a name the gate has not
    is said ABSENT; and over the real Host no red stops another named audit."""
    root, *_ = fixtures.world()
    d = root / "named"
    d.mkdir()
    host = FakeHost(d, d / "gate.lock", trees=["tree-n"], base="b" * 40)
    lines: list[str] = []
    rc = gate_mod.named_audits(host, None, ["SELF-TESTS", "NO SUCH AUDIT", "WORK REGISTER", "SELF-TESTS"], lines.append)
    expect.equal("the named audits that exist reach Host.audits as `only`, once each in the order named, with the "
                 "(base, measured tree) change scope and a red self-test's callback; the absent name is said ABSENT; GREEN "
                 "audits beside an absent name read NOT RUN, exit 2",
                 (host.only_seen, host.change_seen, gate_mod.ABSENT_AUDIT.format(name="NO SUCH AUDIT") in lines, rc,
                  lines[-1].startswith(gate_mod.AUDITS_VERDICT + "NOT RUN"), host.at_once_seen),
                 (("SELF-TESTS", "WORK REGISTER"), ("b" * 40, "tree-n"), True, 2, True, True))
    red = FakeHost(d, d / "gate.lock", plant={"audit"})
    lines = []
    expect.equal("a red named audit: RED, exit 1, its reason in the verdict line",
                 (gate_mod.named_audits(red, "c" * 40, ["WORK REGISTER"], lines.append),
                  lines[-1].startswith(gate_mod.AUDITS_VERDICT + "RED — RENDERED VIEWS RED")), (1, True))

    class Planted(Host):   # the real Host.audits over real processes: a red audit, and one that finishes after it
        def __init__(self, mark: Path):
            super().__init__(root)
            self.mark = mark

        def audit_prerequisites(self):
            return ()

        def audit_commands(self, tooling):
            red = f"import pathlib\npathlib.Path({str(self.mark)!r}).write_text('red', encoding='utf-8')\nraise SystemExit(1)"
            after = (f"import pathlib, time\nm = pathlib.Path({str(self.mark)!r})\n"
                     "while not m.exists():\n    time.sleep(0.05)\ntime.sleep(0.5)\nprint('judged after the red')")
            return (("QUICK-RED", ["-c", red]), ("AFTER-RED", ["-c", after]), ("UNNAMED", ["-c", "raise SystemExit(1)"]))
    heard: list[str] = []
    reasons = Planted(scratch_dir("named-audits-") / "red.mark").audits(lambda **kw: kw, heard.append, False, None,
                                                                         only=("QUICK-RED", "AFTER-RED"))
    expect.equal("named, a red stops no other audit: the one still running after it is judged (its block printed, never "
                 "STOPPED), and an audit not named does not run",
                 (reasons, any(s.startswith("--- audit AFTER-RED (") for s in heard), "judged after the red" in heard,
                  any("STOPPED" in s for s in heard), any("UNNAMED" in s for s in heard)),
                 (["QUICK-RED RED"], True, True, False, False))


def case_27_audits_only_and_named_audits_say_a_red_self_test_at_once(expect):
    """A RED SELF-TEST IS SAID AT ONCE by the pre-check (`audits_only`) and the named audits too (DESIGN-test-build-ci.md
    section 3.14.10): the gate's own line, the moment the runner says it, before any block; they have no host to stop. The
    real runner over a planted tree is the SELF-TESTS audit of the real `Host.audits`: one self-test RED at once, and a
    slower one RED only once that line was printed, which it says, so the order is proved by what it saw."""
    root, *_ = fixtures.world()
    for run in ("audits-only", "named"):
        said = root / f"{run}-said"
        command = fixtures.planted_self_tests(root / f"planted-{run}", {
            "test_quick.py": "import sys\nprint('FAIL     planted: the quick red')\nsys.exit(1)\n",
            "test_slow.py": fixtures.red_once(said, "planted: the slow red, which saw the quick red's line printed",
                                              "planted: the slow red never saw the quick red's line printed")})
        d = root / run
        d.mkdir()
        host = fixtures.RealAudits(d, command, [], root / f"{run}-started", root / f"{run}-stopped", set())
        heard: list[str] = []

        def say(line: str, said: Path = said) -> None:
            heard.append(line)
            if "scripts/test_quick.py" in line:   # while the runner runs, only the line said at once names it
                said.touch()
        rc = (gate_mod.audits_only(host, None, say) if run == "audits-only"
              else gate_mod.named_audits(host, None, ["SELF-TESTS"], say))
        quick = "⛔ SELF-TESTS: scripts/test_quick.py ended RED — FAIL     planted: the quick red"
        block = next((i for i, line in enumerate(heard) if line.startswith("--- audit SELF-TESTS (")), None)
        expect(f"{run}: the red self-test's line, the gate's own, is printed at once: before the slower self-test ended (it "
               "saw the line), before the audit's block, and once; no host is stopped; the verdict is RED with the gate's "
               "reason",
               quick in heard and block is not None and heard.index(quick) < block and heard.count(quick) == 1
               and "    FAIL     planted: the slow red, which saw the quick red's line printed" in heard
               and not host.stopped_by_audit.is_set()
               and rc == 1 and heard[-1].startswith(gate_mod.AUDITS_VERDICT + "RED — SELF-TESTS RED"), "\n".join(heard))


#: Where READY is defined, each of which must require the audits-only run and name its verdict line.
READY_TEXTS = (".claude/agents/cobol-implementer.md", ".claude/skills/workstream/templates/dispatch-spec-implementer.md",
               ".claude/skills/workstream/templates/implementer-report-template.md")


def case_30_ready_requires_the_audits_only_run(expect):
    for rel in READY_TEXTS:
        text = (gate_mod.REPO / rel).read_text(encoding="utf-8")
        expect(f"{rel} requires `python scripts/gate.py --audits-only` and its GREEN verdict line before READY (one command, "
               "never a copied list of audits that drifts from the gate's)",
               "python scripts/gate.py --audits-only" in text and gate_mod.AUDITS_VERDICT.strip() + " GREEN" in text, rel)
    src = (gate_mod.REPO / "scripts" / "gate.py").read_text(encoding="utf-8")
    expect("the CLI the texts name exists: gate.py's --audits-only runs `audits_only` over the real Host",
           '"--audits-only"' in src and "return audits_only(Host(), args.base)" in src)


if __name__ == "__main__":
    ensure_utf8()
    sys.exit(selftest_cases.run(sys.modules[__name__]))
