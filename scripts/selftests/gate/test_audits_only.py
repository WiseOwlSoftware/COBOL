#!/usr/bin/env python3
"""The audits-only run (`gate.py --audits-only`, kb/Work PB6401; DESIGN-orchestrator-loop.md section 17.7): THE DRIFT TEST that it
runs the gate's audit set, as the gate runs it. Both are planted over one FakeHost world and must hand `Host.audits` the same lane
tooling flag and the same change scope; over the real Host the command list it counts is `Host.audit_commands`, which is
gate_audits.AUDITS (less TOOLING_ONLY when the change touches no tooling), never a copy; and its verdict line is GREEN or RED with
the gate's own reasons and exit code."""
import sys

import fixtures
import selftest_cases
from gate_audits import AUDITS, TOOLING_ONLY
from gate_fake_host import FakeHost
from gate_host import Host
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
                     "the (base, measured tree) change scope), so it runs the gate's audit set and nothing else",
                     (a.audited, a.tooling_seen, a.change_seen, a.built, a.slots_taken, a.hosts_run),
                     (g.audited, g.tooling_seen, g.change_seen, False, 0, []))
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


#: Where READY is defined, each of which must require the audits-only run and name its verdict line (kb/Work PB6401).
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
