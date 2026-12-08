#!/usr/bin/env python3
"""Render implementer/finisher dispatch specs from ONE template (MANDATORY-PRACTICES.md O1).

    python .claude/skills/workstream/make_dispatch_specs.py <groups.json> [--coord DIR]

groups.json:
{
  "wave": "58", "scratch": "E:\\\\COBOL-coord\\\\scratch\\\\fleet58", "base": "5b42b5156 or later — ...",   # each spec's Scratch is <scratch>\\<slug>\\ (P16, PB4466)
  "stop_file": "E:\\\\COBOL-coord\\\\scratch\\\\fleet58\\\\STOP-w58",   # REQUIRED: this fleet's own stop (kb/Work PB2483)
  "groups": [
    {"letter": "KA", "slug": "w58a", "group": "INTRINSICS BEYOND BINARY64", "notes": "PB999, PB1000", "lead": "PB999",
     "codes": "COBOL2400–COBOL2402", "root": "...", "files": "`kb/Work/PB999.md`, ...", "body": "...",
     "file_set": ["src/...", ...],   # the files the group changes, a LIST (plan_wave.py writes it); when absent or
                                      # empty, the set computed now from its notes (inflight.computed_file_set);
                                      # a file under src/WiseOwl.Cobol.Runtime/IO/ makes it a host-I-O group (below)
     "member_set": {"src/...": ["Type.Member", ...]},   # optional: the members it claims in those files (a file
                                      # absent is claimed whole; kb/Work PB3670), recorded in the ledger with them
     "pred": "",          # optional: predecessor-branch / resume instruction, rendered into the spec
     "continues": [...],  # optional: the branches it continues (merges or cherry-picks), recorded in the ledger: the
                          # branch survey holds each IN FLIGHT until this group's branch lands it (kb/Work PB4396)
     "overflow": [...],   # optional: the notes of its file family a LATER wave plans onto its branch, recorded in the
                          # ledger: its branch does not land alone while one of them is open (kb/Work PB4396)
     "after": "K"}        # optional: DEPENDENCY SUCCESSOR of group K (a campaign's blocked_by; two groups
                          # editing one member never share a wave, kb/Work PB4452) — ignored here;
                          # wf_rolling_wave.js runs this group only after K returns and hands it K's branch and report
                          # (workstream references/rolling-wave.md)
  ]
}
Refuses (exit 2, nothing written) a groups file whose `scratch` or `stop_file` is not a fleet path (coord.scratch_problem,
coord.fleet_stop_problem: absolute, the scratch outside the checkout, the stop file STOP-<scope>; kb/Work PB3114: Git Bash
made `E:COBOL-coordscratch` of an unquoted Windows path three times). Writes <scratch>\\msg-w<wave>-<letter
lower-cased>.txt per group (the file wf_rolling_wave.js opens), runs check_practices.py over the specs AND the groups
file (exit 1 on a miss), and only when that is GREEN RECORDS every rendered group in the dispatch ledger
(<coord>/inflight-groups.json) through dispatch_ledger.record_dispatch, an upsert on (wave, letter) with the group's notes,
file set and member claims: a RED render records nothing, so it holds no note from a later plan (kb/Work PB3114). `--no-record` renders
and checks only (the planner's first pass on peeked codes, before it reserves any).

THE DISPATCHING ACCOUNT (kb/Work PB6759): the groups file's `account` (plan_wave.py writes the planning process's lane,
`owner.mine`; a hand-built file is given this process's) must be the lane this process runs as (`mailbox.account_lane`),
or nothing is rendered. Every spec's `{account}` tells the implementer to write `**account:** `<lane>`` into its report,
and the ledger records the same lane for the wave: the two sources `owner.py` reads a branch's owner from.

The ledger has exactly two structured writers, this renderer (every wave, the planner's and a hand-planned one alike)
and `plan_wave.py --release` (an aborted dispatch); it is never written from a scrape of a prompt (kb/Work PB3186: the
retired guard-hook recorder took every note id a brief mentioned and recorded six entries of 303-910 files, which bound
fix-lane worktrees to reference notes and stopped their landings). The planner's file-set partition and the landing
check read it (inflight.inflight_file_sets, source 3).

Every spec names TWO stop files (kb/Work PB2483): the owner's global stop (`coord.global_stop()`) and this fleet's own
`stop_file` (`coord.fleet_stop(scratch, scope)`; plan_wave.py writes it). A fleet stopped by its own file never stops
another session's agents.

Every spec's `Turn cap` is the `maxTurns` of `.claude/agents/cobol-implementer.md` (`coord.agent_turn_cap`, kb/Work PB3701):
the number the harness enforces is the one the agent is told, and `check_practices.py` refuses a rendered spec that
says another.

Every spec's report path is in `coord.reports_dir()`, never under the wave's `scratch` (kb/Work PB2980): the enqueue unit
and the branch survey read that one directory, and a report anywhere else is never landed.

THE SPEC IS THE GROUP'S OWN (kb/Work PB6357 item 4): its notes, sites, report path, scratch, codes, stop files and an ORIENTATION the
renderer computes (`orient.py` over the group's files, `orient_text`: each file's outline, the clauses it cites, its tests, what
earlier implementers learned and its recent commits, so no implementer re-surveys the codebase: orientation was 46 % of every
implementer's tokens). Every standing rule lives once in `.claude/agents/cobol-implementer.md`. `--no-orient` renders the placeholder
instead (the planner's self-tests, which have no checkout of the submodule); a failed `orient.py` is an exit 1, never an empty block.

A HOST-I-O GROUP RUNS CI'S LINUX LEGS AT ITS OWN GATE (kb/Work PB3381, MANDATORY-PRACTICES I8). A group whose file set
(`group_claim`: its `file_set`, or, when that is empty, the set its notes declare) holds a file under HOST_IO
(`src/WiseOwl.Cobol.Runtime/IO/`: the connectors, the keyed-store engine, the host file medium) is `host_io`, and its spec's
LINUX GATE paragraph tells the implementer to run CI's Linux unit and conformance legs from WSL after the Windows gate
is GREEN; every other group's paragraph says the per-change gate runs nothing on Linux (kb/Work PB4327: CI's merge group does).
Wave 1118 measured why a host-I-O group differs:
PB3333 was DONE at 08:50, reviewed CLEAN at 11:07 and refused at its landing at 11:26 because 31 NIST RL programs
differ on Linux, which no earlier gate had run.
"""
import argparse, functools, json, pathlib, re, subprocess, sys

HERE = pathlib.Path(__file__).resolve().parent
REPO = HERE.parents[2]
TEMPLATE = HERE / 'templates' / 'dispatch-spec-implementer.md'
sys.path.insert(0, str(REPO / 'scripts' / 'orchestrator'))
sys.path.insert(0, str(REPO / 'scripts' / 'spec'))
import coord  # noqa: E402  (the one definition of the stop files and the reports directory)
import dispatch_ledger  # noqa: E402  (record_dispatch: THE ledger writer, kb/Work PB3186)
import inflight  # noqa: E402  (computed_file_set: THE computed file set; Claim, IndexPolicy)
import mailbox  # noqa: E402
import once_rule  # noqa: E402  (the sentence rule an embedded orientation is held to)  (account_lane: the lane that dispatches the wave, kb/Work PB4190)
import reports  # noqa: E402  (load_reports: the reports that answer a ledger entry)
import work  # noqa: E402  (the register: which notes are terminal)
sys.path.append(str(pathlib.Path(__file__).resolve().parents[3] / "scripts"))  # scripts/, for standard_streams
from standard_streams import ensure_utf8  # noqa: E402

PB = re.compile(r'\bPB\d+\b')

#: The role a rendered spec is for: its `maxTurns` is the spec's `{turn_cap}` (coord.agent_turn_cap, kb/Work PB3701).
IMPLEMENTER = 'cobol-implementer'

#: The host file I/O layer (module docstring): a group that changes a file under it is a host-I-O group.
HOST_IO = 'src/WiseOwl.Cobol.Runtime/IO/'
#: The LINUX GATE paragraph of a spec ({linux_gate} in the template), by `host_io`. Every other group's: the per-change
#: gate runs nothing on Linux, and linux-gate.sh is the tool that reproduces a Linux red (MANDATORY-PRACTICES I8, L10;
#: kb/Work PB4327).
LINUX_GATE = {
    False: "LINUX GATE (I8, PB1732, PB4327): there is NO Linux step in your gate (owner 2026-10-31): `build-local` runs "
           "nothing on Linux, and CI's merge group runs the whole Linux population and every Linux self-test, so a "
           "Linux-only red is found in the queue, never by you. Report `LINUX GATE: not part of the per-change gate "
           "(PB4327)`. To REPRODUCE a Linux red (a CI red you were handed, or a test of yours that plants a path or an OS "
           "behaviour), commit, then run `bash scripts/linux-gate.sh --legs unit --nice` at your worktree's root (on a "
           "host that is not Linux it runs itself under WSL) and root-cause a red like a Windows red.",
    True: "LINUX GATE (I8, PB1732; HOST-I-O GROUP, kb/Work PB3381): your group changes the host file I/O layer "
          f"(`{HOST_IO}`: the connectors, the keyed-store engine, the host file medium), whose behaviour differs by "
          "host, so CI's Linux legs that cover it run at YOUR gate, not first at the landing (wave 1118: PB3333 was "
          "refused at its landing because 31 NIST RL programs differ on Linux, after a GREEN Windows gate and a CLEAN "
          "review). After the Windows gate is GREEN and COMMITTED (the Linux gate builds a Linux clone of your committed "
          "HEAD), run `bash scripts/linux-gate.sh --legs unit,conformance --nice` at your worktree's root, from any "
          "shell (on a host that is not Linux it runs itself under WSL, kb/Work PB2999), in the BACKGROUND to a log, "
          "and block on its `=== LINUX GATE: ` line exactly as you block on the Windows gate's verdict (`timeout 580 "
          "bash -c 'until grep -q \"=== LINUX GATE: \" \"<log>\"; do sleep 5; done'`, re-issued until it prints); "
          "quote that line in your report. (With a plain `GREEN` verdict, the owner's `whole` scope, run all four legs "
          "instead: `bash scripts/linux-gate.sh --nice`.) A RED is yours to root-cause and fix like a Windows red: a "
          "platform difference is a defect, never a per-OS golden. CI's merge group still runs all of CI's Linux legs "
          "on the merge.",
}


#: THE ORIENTATION a spec embeds (kb/Work PB6357 item 4): `orient.py` of the public skills, run over the group's files.
ORIENT = REPO / 'tools' / 'claude-skills' / 'skills' / 'agent-fleet' / 'references' / 'orient.py'
#: The longest orientation a spec embeds, in lines: the rest is one `orient.py` call away, named in the block's last line.
ORIENT_LINES = 260
#: The most files one orientation runs `orient.py` over (kb/Work PB6558). orient.py prints at least three lines per file (its
#: header, `-- OUTLINE` and a line of it), so a file past ORIENT_LINES // 3 can never reach the block, and the bound keeps
#: the command line far below Windows' 32,767 characters: a campaign group claiming 650 files whole (wave 20262222's A, a
#: namespace move's callers) put 39,962 characters on one line and the render died with WinError 206.
ORIENT_FILES = ORIENT_LINES // 3
NO_ORIENT = ('(no orientation computed for this render: run `python tools/claude-skills/skills/agent-fleet/references/orient.py '
             '<the group\'s files>` yourself, once, before reading any source file.)')


def orient_text(files, run=None, sites=()):
    """The orientation block of a spec: `orient.py` over the repository files of `files` that exist (those in `sites`, the
    files the group claims by member, first: its edits are there; then the rest in order), at most ORIENT_FILES of them,
    with a closing line naming how many it left out (kb/Work PB6558); its output with every
    later copy of a sentence dropped (the once rule, check_practices PB3777: the learned lines of two notes repeat), read
    the way the check reads it, across line breaks (PB6405: two files' HISTORY lists share consecutive commits), capped
    at ORIENT_LINES. `run(argv)` -> (exit status, text) defaults to the real process. Raises RuntimeError when orient.py
    fails or is missing: a spec without its orientation sends the implementer to re-survey, so it is no silent default."""
    named = set(sites)
    present = [f for f in [*(f for f in files if f in named), *(f for f in files if f not in named)] if (REPO / f).is_file()]
    present, left = present[:ORIENT_FILES], len(present) - ORIENT_FILES
    if not present:
        return '(the group names no existing file: its notes carry its sites.)'
    if run is None:
        if not ORIENT.is_file():
            raise RuntimeError(f'{ORIENT} is missing: run `git submodule update --init tools/claude-skills`')

        def run(argv):
            p = subprocess.run(argv, cwd=REPO, capture_output=True, text=True, encoding='utf-8', errors='replace', timeout=600)
            return p.returncode, p.stdout + (p.stderr if p.returncode else '')
    code, out = run([sys.executable, str(ORIENT), *present])
    if code:
        raise RuntimeError(f'orient.py exited {code}: {out.strip()[:300]}')
    seen, kept = set(), []
    for line in out.splitlines():
        if len(kept) > ORIENT_LINES:
            break
        counted = [s for s in once_rule.sentences(line) if len(s) >= once_rule.SENTENCE_MIN and ' ' in s]
        if counted and all(s in seen for s in counted):
            continue
        # The check reads the whole spec, where a line with no closing stop runs on into the next (a HISTORY line cut
        # at 150 characters): two consecutive lines that two files both list form one repeated sentence that no
        # single line holds (kb/Work PB6405). A line is kept only when the block it ends states every sentence once.
        if once_rule.repeated_sentences('\n'.join([*kept, line])):
            continue
        seen.update(counted)
        kept.append(line.rstrip())
    if len(kept) > ORIENT_LINES:
        kept = kept[:ORIENT_LINES] + [f'(... cut at {ORIENT_LINES} lines: `orient.py <the file>` prints the rest.)']
    if left > 0:
        kept.append(f'(... {left} more claimed files not oriented: `orient.py <the file>` orients one you edit.)')
    return '\n'.join(kept)


def host_io(files):
    """True when any file of `files` (repo-relative, either separator) lies under HOST_IO."""
    return any(f.replace('\\', '/').startswith(HOST_IO) for f in files)


def group_claim(g, claim_of):
    """A group's declared set (inflight.Claim): its `file_set` LIST with its `member_set` (plan_wave.py writes both),
    or, when that is absent or empty, `claim_of(its note ids)` (the set its notes declare, inflight.computed_file_set).
    The one reading the ledger's record and the host-I-O paragraph share."""
    if isinstance(g.get('file_set'), list) and g['file_set']:
        return inflight.Claim.of(g['file_set'], g.get('member_set'))
    return claim_of(list(dict.fromkeys(PB.findall(g.get('notes', '')))))


def render(cfg, g, files, tpl=None, orient=None):
    """One group's spec: the template filled from the groups file `cfg`, the group `g` and its file set `files`
    (group_claim's files: they decide the LINUX GATE paragraph) — the one render; the planner's self-test calls it too. `orient`
    is the group's orientation block (orient_text; NO_ORIENT when not given). Raises KeyError naming a placeholder the inputs do
    not fill."""
    tpl = tpl if tpl is not None else TEMPLATE.read_text(encoding='utf-8')
    if not cfg.get('stop_file'):
        raise KeyError("stop_file (this fleet's own STOP-<scope>, kb/Work PB2483; plan_wave.py writes it)")
    if not cfg.get('account'):
        raise KeyError("account (the dispatching account's lane, which the implementer writes into its report: kb/Work "
                       "PB6759; plan_wave.py writes it, main() fills it for a hand-built groups file)")
    pred = g.get('pred', '')
    return tpl.format(orient=NO_ORIENT if orient is None else orient, wave=cfg['wave'], base=cfg['base'], S=str(cfg['scratch']), pred=(pred + '\n') if pred else '',
                      global_stop=str(coord.global_stop()), stop_file=cfg['stop_file'], reports=str(coord.reports_dir()),
                      turn_cap=coord.agent_turn_cap(IMPLEMENTER), account=cfg['account'],
                      linux_gate=LINUX_GATE[host_io(files)], **{k: v for k, v in g.items() if k != 'pred'})


def record(cfg, coord_dir, terminal=None, claim_of=None):
    """Record every group of the groups file `cfg` in the dispatch ledger (dispatch_ledger.record_dispatch, an upsert on
    (wave, letter)) and return the entries written. A group's notes are its `notes` field's ids; its files and members
    are group_claim(g, claim_of): its `file_set` LIST and `member_set`, or, when a hand-built groups file carries none,
    `claim_of(note ids)` (default computed_claims(coord_dir)). `terminal(note id)` defaults to the register's landed or
    retired."""
    if terminal is None:
        status = {i.get('id'): i.get('status') for i in work.load()}
        terminal = lambda n: status.get(n) in work.TERMINAL_STATUSES  # noqa: E731
    claim_of = claim_of or computed_claims(coord_dir)
    groups = [{'letter': g['letter'], 'slug': g.get('slug'), 'notes': list(dict.fromkeys(PB.findall(g.get('notes', '')))),
               'files': sorted(c.files), 'members': c.member_lists(),
               # the chain's records (kb/Work PB4396): the branches the group continues and the notes a later link takes
               'continues': list(g.get('continues', [])), 'overflow': list(g.get('overflow', []))}
              for g in cfg['groups'] for c in [group_claim(g, claim_of)]]
    return dispatch_ledger.record_dispatch(coord_dir, str(cfg['wave']), groups, terminal, lane=cfg['account'])


def computed_claims(coord_dir):
    """`claim_of`: inflight.computed_file_set over this tree, on the planner's index policy (THE index of the tree,
    cached in `coord_dir`, kb/Work PB3203), memoized per note list so the render and the record compute it once."""
    policy = inflight.IndexPolicy.of(coord_dir)
    once = functools.cache(lambda ids: inflight.computed_file_set(REPO, list(ids), policy))
    return lambda ids: once(tuple(ids))


def refused_overlaps(cfg, coord_dir, claim_of):
    """The overlaps of the groups file `cfg` with the dispatches in flight (dispatch_ledger.in_flight_overlaps): the
    notes, files and members each group claims (group_claim) against every other running ledger entry."""
    status = {i.get('id'): i.get('status') for i in work.load()}
    claims = [(g, group_claim(g, claim_of)) for g in cfg['groups']]
    groups = [{'letter': g['letter'], 'notes': list(dict.fromkeys(PB.findall(g.get('notes', '')))),
               'files': sorted(c.files), 'members': c.member_lists()} for g, c in claims]
    return dispatch_ledger.in_flight_overlaps(
        coord_dir, str(cfg['wave']), groups, reports.load_reports(coord.reports_dir(coord_dir), coord_dir),
        lambda n: status.get(n) in work.TERMINAL_STATUSES, cfg.get('account'))   # the renderer's own claims hold nothing


def main(argv=None):
    ap = argparse.ArgumentParser(description=__doc__.split('\n')[0])
    ap.add_argument('groups', help='the groups file (groups.json)')
    ap.add_argument('--coord', help=f'coordination directory of the dispatch ledger (default ${coord.ENV} or {coord.DEFAULT})')
    ap.add_argument('--no-orient', action='store_true', help='render the NO_ORIENT placeholder instead of running orient.py over '
                    'each group\'s files (a test seam: a real dispatch embeds the orientation, kb/Work PB6357 item 4)')
    ap.add_argument('--no-record', action='store_true', help='render and check only, recording nothing in the dispatch '
                    'ledger: the planner\'s first pass, on PEEKED codes, before it reserves any (plan_wave.py, kb/Work PB3114)')
    a = ap.parse_args(argv)
    cfg = json.loads(pathlib.Path(a.groups).read_text(encoding='utf-8'))
    # THE FLEET PATHS FIRST (kb/Work PB3114): a drive-relative scratch or stop file is refused before anything is written
    if refused := [w for w in (coord.scratch_problem(cfg.get('scratch') or ''),
                               coord.fleet_stop_problem(cfg.get('stop_file') or '')) if w]:
        print('\n'.join(f'{a.groups}: {w}' for w in refused))
        return 2
    tpl = TEMPLATE.read_text(encoding='utf-8')
    scratch = pathlib.Path(cfg['scratch'])
    ledger = coord.coord_dir(a.coord)
    # THE DISPATCHING ACCOUNT (kb/Work PB6759): the lane this process runs as, the one the ledger records and the spec
    # tells the implementer to write into its report. A groups file planned under the other account is refused: its
    # branches would be one account's by their reports and the other's by the ledger.
    me = mailbox.account_lane(ledger)
    if cfg.setdefault('account', me) != me:
        print(f"{a.groups}: planned for account lane `{cfg['account']}`, but this process runs as `{me}`: each account "
              f"dispatches its own work (kb/Work PB6759); plan it again under this account, or render it under that one")
        return 2
    claim_of = computed_claims(ledger)
    # NEVER TWO IN-FLIGHT GROUPS ON ONE NOTE OR FILE (kb/Work PB6357 item 2): refused before anything is written, after
    # the stale entries (older than dispatch_ledger.STALE_DAYS) are pruned
    for gone in dispatch_ledger.prune_stale(ledger):
        print(f"pruned the stale ledger entry w{gone['wave']}{gone['letter']} ({', '.join(gone.get('notes', []))})")
    if overlaps := refused_overlaps(cfg, ledger, claim_of):
        print('\n'.join(f'{a.groups}: {w}' for w in overlaps))
        return 2
    out = []
    for g in cfg['groups']:
        claim = group_claim(g, claim_of)
        files = sorted(claim.files)
        try:
            body = render(cfg, g, files, tpl, None if a.no_orient else orient_text(files, sites=claim.members))
        except KeyError as e:
            print(f"{a.groups}: group {g.get('letter')}: no value for {e}")
            return 1
        except RuntimeError as e:
            print(f"{a.groups}: group {g.get('letter')}: no orientation: {e}")
            return 1
        # Keyed on the FULL letter, lower-cased: the workflow opens msg-w<wave>-<letter.toLowerCase()>.txt, and a
        # multi-character letter (a dependency successor such as "V2") must not collide with another group's file.
        p = scratch / f"msg-w{cfg['wave']}-{g['letter'].lower()}.txt"
        p.write_text(body, encoding='utf-8', newline="\n")
        out.append(str(p))
        print('wrote', p)
    rc = subprocess.call([sys.executable, str(HERE / 'check_practices.py'), a.groups, *out])
    # ONLY A GREEN WAVE IS RECORDED (kb/Work PB3114): a ledger entry holds its notes from every later plan until its
    # report or a `--release`, so a RED render that recorded left its notes "held by dispatch" with nothing in flight
    if rc == 0 and not a.no_record:
        for e in record(cfg, ledger, claim_of=claim_of):
            print(f"recorded {e['slug']} ({', '.join(e['notes'])}): {len(e['files'])} files in "
                  f"{ledger / coord.DISPATCH_LEDGER}")
    elif rc:
        print(f"check_practices.py RED: nothing recorded in {ledger / coord.DISPATCH_LEDGER}")
    return rc


if __name__ == '__main__':
    ensure_utf8()
    sys.exit(main())
