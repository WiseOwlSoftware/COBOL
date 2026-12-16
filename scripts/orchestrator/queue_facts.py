#!/usr/bin/env python3
"""queue_facts.py — THE ONE READER OF GITHUB'S FACTS ABOUT THE OPEN PULL REQUESTS INTO MAIN AND THE MERGE QUEUE
(kb/Work PB3023; DESIGN-orchestrator-loop.md section 4.9; DESIGN-test-build-ci.md section 3.17.2 step 3).

    python scripts/orchestrator/queue_facts.py --self-test

Nothing else asks GitHub about a pull request's place in the queue. This docstring names no count of callers (a count
rots): `grep -rn "queue_facts.<operation>" scripts` finds the callers of an operation.

`fetch_bounce_results` asks for the REDS of a bounce: it downloads the test results of the
newest failed merge-group run of a branch's open pull request into the worktree (`gate_host.CI_BOUNCE_RESULTS`), where the
gate runs their classes first (`gate_host.Host.fetch_bounce_results`, called before every gate's order is drawn), and
keeps the run's failed and stopped jobs and steps beside them (the REST jobs API of the run; `bounce_jobs` reads
them).
`live_heads` asks which commits the queue is TESTING: it returns the head commit of each of the
queue's current entries (`mergeQueue(branch: "main").entries.headCommit`: the merge-group commit its workflow run tests)
for CI's `supersede` job (scripts/orchestrator/cancel_superseded.py), which cancels every unfinished merge-group run whose
head commit no entry heads any more; an unreadable, absent or incomplete queue is None there too.
A pull request is IN THE QUEUE when the queue's entries name it or GitHub says `isInMergeQueue`; one an entry names carries
its place in the queue (`position`: the entries' own order). Auto-merge on is NOT
in the queue: it is GitHub's promise to queue the pull request once its required checks pass, and that promise is what
PR #385 broke. Offline, unauthenticated, with no gh, or on any malformed answer the read is None: a non-observation,
never a claim that nothing is open or queued (a job that cannot be read leaves that check-run's `job_status` empty, so
it never reads stuck).
"""
from __future__ import annotations

import argparse
import dataclasses
import json
import pathlib
import re
import shutil
import sys
from typing import Callable

HERE = pathlib.Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))
import ruleset  # noqa: E402  (its gh runner: a hang guard, and Unobserved on any failure to read; the required contexts)
sys.path.append(str(pathlib.Path(__file__).resolve().parents[1]))  # scripts/, for standard_streams
from standard_streams import ensure_utf8  # noqa: E402

Gh = Callable[[list[str]], tuple[int, str, str]]
# ── THE COMMITS THE QUEUE IS TESTING ─────────────────────────────────────────────────────────────
#: Each current entry's head commit: the merge-group commit (`gh-readonly-queue/main/pr-<n>-<sha>`) its workflow run
#: tests. `pageInfo`, so a queue longer than one page is an INCOMPLETE read, never a short one.
LIVE_QUERY = ('query($owner:String!,$name:String!){repository(owner:$owner,name:$name){'
              'mergeQueue(branch:"main"){entries(first:100){pageInfo{hasNextPage} '
              'nodes{headCommit{oid} pullRequest{number}}}}}}')


def live_heads(gh: Gh | None = None, repo: str = '') -> dict[str, int] | None:
    """{head commit of a current merge-queue entry on main: its pull request's number}, or None when the queue could not
    be read WHOLE: gh failed or is absent, the answer is malformed, main has no merge queue (`mergeQueue` null), or the
    queue holds more entries than one page returns. An entry GitHub has not built a commit for yet has no run to keep,
    so it adds nothing. `{}` is an empty queue, which the caller judges (cancel_superseded.decide cancels nothing on it)."""
    run = gh or ruleset.real_gh
    try:
        repo = repo or ruleset.repo_name(run)
        owner, _, name = repo.partition('/')
        if not owner or not name:
            return None
        rc, out, _ = run(['api', 'graphql', '-f', f'query={LIVE_QUERY}', '-F', f'owner={owner}', '-F', f'name={name}'])
        if rc != 0:
            return None
        entries = json.loads(out)['data']['repository']['mergeQueue']['entries']
        if entries['pageInfo']['hasNextPage'] is not False:
            return None
        heads: dict[str, int] = {}
        for e in entries['nodes']:
            oid = str(((e or {}).get('headCommit') or {}).get('oid') or '')
            if oid:
                heads[oid] = int(((e or {}).get('pullRequest') or {}).get('number') or 0)
        return heads
    except (ruleset.Unobserved, ValueError, KeyError, TypeError, AttributeError):
        return None


# ── THE REDS OF A MERGE-QUEUE BOUNCE ──────────────────────────────────────────────────────────────
#: A merge group's workflow run is on the branch `gh-readonly-queue/<base>/pr-<number>-<sha>`.
MERGE_GROUP_BRANCH = re.compile(r'^gh-readonly-queue/[^/]+/pr-(\d+)-[0-9a-f]+$')
#: A workflow run conclusion (REST) that is a test failure, so its artifacts hold the reds. `cancelled` is not one: the
#: queue cancels a merge group when an earlier entry fails, and a case that never ran is no red.
FAILED_RUNS = ('failure', 'timed_out')
#: The artifacts of build-and-test.yml's test jobs (./.github/actions/upload-results): the TRX files of every shard, and
#: the verdict file of every job that runs the script self-tests (scripts/self_tests.py, THE VERDICT FILE).
RESULTS_PATTERN = 'test-results-*'
BOUNCE_SOURCE = 'SOURCE.txt'
#: The jobs of the bounce's run that did not pass and the steps of each that did not, kept beside its results: GitHub's
#: jobs API of the run (`repos/<repo>/actions/runs/<id>/jobs`), reduced to what the landing lane classifies a red on
#: (`bounce_jobs`).
BOUNCE_JOBS = 'JOBS.json'
#: The conclusions (REST) of a job or a step that did not pass, which `_keep_jobs` keeps: `failure`, and STOPPED, a job
#: or a step whose time ran out or that was cancelled while it ran (the landing lane reads a stopped step as where its
#: job died, never as a check's red: a verdict never comes from the clock).
STOPPED = ('timed_out', 'cancelled')
NOT_PASSED = ('failure', *STOPPED)
#: The sibling directory a download lands in before it replaces the results directory.
STAGING_SUFFIX = '.fetching'


def bounce_run(runs: list, number: int) -> dict | None:
    """The newest merge-group run of pull request `number` among `runs` (the REST list, any order), or None."""
    mine = [r for r in runs if isinstance(r, dict) and r.get('event', 'merge_group') == 'merge_group'
            and (m := MERGE_GROUP_BRANCH.match(str(r.get('head_branch') or ''))) and int(m.group(1)) == number]
    return max(mine, key=lambda r: int(r.get('id') or 0), default=None)


@dataclasses.dataclass(frozen=True)
class BounceFetch:
    """What `fetch_bounce_results` answers: the line saying what the results directory now holds, and `run`, the failed
    merge-group run whose results it now holds. 0 means it holds none of the newest failed run's:
    emptied, left as it was (a download that failed, GitHub unreachable) or not observed, so whatever is still in the
    directory belongs to an OLDER bounce and a reader of it (the landing lane's `red_facts`) must not trust it."""
    line: str
    run: int = 0


def fetch_bounce_results(branch: str, dest: pathlib.Path, gh: Gh | None = None) -> BounceFetch:
    """THE REDS OF A BOUNCE, where the gate reads their classes to run first (gate_host.CI_BOUNCE_RESULTS): the test
    results (TRX) of the newest FAILED merge-group run of `branch`'s open pull request, downloaded into `dest`. The
    queue's bounce lives in GitHub's CI run, never in a worktree, so a finisher's re-gate planned from local files alone
    ran the failed cases in the order of any other gate (the bounce's classes go first). Returns a BounceFetch: the line saying what `dest`
    now holds, and the run whose results it holds now (0: none of the newest failed run's). `dest` is REPLACED by the newest bounce's results, EMPTIED when the pull request has no failed
    merge-group run (a stale bounce's reds would mis-order the next plan), and LEFT AS IT WAS when GitHub cannot be
    asked or the download fails (a non-observation changes nothing). The download goes into a sibling
    staging directory (`<dest>.fetching`) that replaces `dest` only once it is whole, so a download that fails, or dies
    half-way, never takes `dest`'s files with it and never leaves a partial result in it. It orders the gate and never
    selects it, so a miss costs only the order. Beside the results it keeps the run's jobs that FAILED OR WERE STOPPED and
    their steps that did not pass (BOUNCE_JOBS, from the jobs API: `bounce_jobs` reads them), which the landing lane
    classifies the red on; a run
    fetched before keeps them once they are read, with no second download."""
    run = gh or ruleset.real_gh
    try:
        rc, out, _ = run(['repo', 'view', '--json', 'nameWithOwner', '--jq', '.nameWithOwner'])
        repo = out.strip()
        if rc != 0 or '/' not in repo:
            return BounceFetch(f'ci bounce: not observed (gh repo view exited {rc}); {dest} left as it was')
        rc, out, _ = run(['pr', 'list', '--head', branch, '--state', 'open', '--json', 'number', '--jq', '.[0].number'])
        if rc != 0:
            return BounceFetch(f'ci bounce: not observed (gh pr list exited {rc}); {dest} left as it was')
        if not out.strip().isdigit():
            return _no_bounce(dest, f'{branch} has no open pull request')
        number = int(out.strip())
        rc, out, _ = run(['api', f'repos/{repo}/actions/runs?event=merge_group&per_page=100'])
        listed = json.loads(out).get('workflow_runs') if rc == 0 else None
        if not isinstance(listed, list):
            return BounceFetch(f'ci bounce: not observed (the merge-group run list of pull request #{number} was unreadable); {dest} left as it was')
        newest = bounce_run(listed, number)
        if newest is None or newest.get('conclusion') not in FAILED_RUNS:
            return _no_bounce(dest, f'pull request #{number} has no failed merge-group run among the newest {len(listed)}'
                                    if newest is None else
                                    f'its newest merge-group run {newest.get("id")} concluded {newest.get("conclusion")}')
        marker = f'GitHub Actions run {newest["id"]} ('
        try:
            fetched = (dest / BOUNCE_SOURCE).read_text(encoding='utf-8').startswith(marker)
        except OSError:
            fetched = False
        if fetched:   # a bounce's results are some 200 MB: a re-gate of the same bounce downloads them once
            jobs = '' if (dest / BOUNCE_JOBS).is_file() else _keep_jobs(run, repo, int(newest['id']), dest)
            return BounceFetch(f'ci bounce: the failed merge-group run {newest["id"]} of pull request #{number}: its test results are already in {dest}{jobs}', int(newest['id']))
        staging = dest.with_name(dest.name + STAGING_SUFFIX)
        shutil.rmtree(staging, ignore_errors=True)   # a staging directory an earlier, killed fetch left behind
        try:
            staging.mkdir(parents=True)
            rc, _, err = run(['run', 'download', str(newest['id']), '--repo', repo, '--pattern', RESULTS_PATTERN,
                              '--dir', str(staging)])
            if rc != 0:
                return BounceFetch(f'ci bounce: run {newest["id"]} of pull request #{number} failed, but its test results could not be '
                        f'downloaded ({(err.strip().splitlines() or ["no reason given"])[0]}; expired, never uploaded or '
                        f'GitHub unreachable): {dest} left as it was ({_holds(dest)})')
            (staging / BOUNCE_SOURCE).write_text(
                f'{marker}merge group of pull request #{number}, {newest.get("conclusion")}, {newest.get("created_at") or "?"}); '
                'fetched by queue_facts.fetch_bounce_results (kb/Work PB3644)\n', encoding='utf-8', newline='\n')
            jobs = _keep_jobs(run, repo, int(newest['id']), staging)
            _swap_in(staging, dest)
        finally:
            shutil.rmtree(staging, ignore_errors=True)   # gone after a swap; a failed or interrupted download's partial files
        return BounceFetch(f'ci bounce: the failed merge-group run {newest["id"]} of pull request #{number}: its test results are in {dest}{jobs}', int(newest['id']))
    except (ruleset.Unobserved, ValueError, KeyError, TypeError, AttributeError, OSError) as e:
        return BounceFetch(f'ci bounce: not observed ({type(e).__name__}: {str(e).splitlines()[0] if str(e) else ""}); {dest} left as it was')


#: THE PROVENANCE MARKER's reading (`fetch_bounce_results` writes it beside the downloaded results): the run, the pull
#: request and the run's conclusion. The conclusion is optional only for a marker written before it was read.
SOURCE_MARKER = re.compile(r'GitHub Actions run (\d+) \((?:merge group of pull request #(\d+), ([a-z_]+),)?')


@dataclasses.dataclass(frozen=True)
class BounceSource:
    """What a results directory holds by its provenance marker (`bounce_source`)."""
    run: int
    pr: int            # 0: a marker that names no pull request
    conclusion: str    # '' when the marker names none


def bounce_source(dest: pathlib.Path) -> BounceSource | None:
    """THE ONE READER of `dest`'s provenance marker (BOUNCE_SOURCE): which failed merge-group run's results it holds,
    or None when it holds none or no readable marker. The landing lane reads it after `fetch_bounce_results` and trusts it
    only when it names the run that fetch answered (`BounceFetch.run`), so it classifies a red only on the results of
    the run it is classifying, never a stale bounce's."""
    try:
        m = SOURCE_MARKER.match((dest / BOUNCE_SOURCE).read_text(encoding='utf-8'))
    except OSError:
        return None
    return BounceSource(int(m.group(1)), int(m.group(2) or 0), m.group(3) or '') if m else None


@dataclasses.dataclass(frozen=True)
class FailedStep:
    """A step of a kept job that did not pass (NOT_PASSED), as GitHub's jobs API names it, and its conclusion."""
    number: int
    name: str
    conclusion: str


@dataclasses.dataclass(frozen=True)
class FailedJob:
    """A job of a bounce's run that failed or was stopped: its name as the jobs API gives it (a matrix leg's values in
    it), its conclusion and its steps that did not pass, in their order (none: it died outside its steps)."""
    name: str
    conclusion: str
    steps: tuple[FailedStep, ...]


def _keep_jobs(gh: Gh, repo: str, run_id: int, where: pathlib.Path) -> str:
    """Read the jobs of run `run_id` from GitHub's jobs API and keep in `where` (BOUNCE_JOBS) each that did not pass
    (NOT_PASSED), reduced to its name, its conclusion and its steps that did not pass. Returns what the fetch's line
    adds: the count kept, or
    why none was kept (an unreadable or incomplete answer keeps NO file, so a reader never takes a run whose jobs are
    unknown for one where no job failed). Raises OSError when the file cannot be written."""
    try:
        rc, out, err = gh(['api', f'repos/{repo}/actions/runs/{run_id}/jobs?per_page=100'])
        listed = json.loads(out) if rc == 0 else None
        jobs = listed.get('jobs') if isinstance(listed, dict) else None
        if not isinstance(jobs, list):
            return f'; its failed jobs were not read ({(err.strip().splitlines() or ["no jobs in the answer"])[0]})'
        if int(listed.get('total_count', len(jobs))) > len(jobs):
            return f'; its failed jobs were not read (the run has {listed["total_count"]} jobs, one page holds {len(jobs)})'
        failed = [{'name': str(j['name']), 'conclusion': j['conclusion'],
                   'steps': [{'number': int(s['number']), 'name': str(s['name']), 'conclusion': s['conclusion']}
                             for s in j.get('steps') or [] if s.get('conclusion') in NOT_PASSED]}
                  for j in jobs if j.get('conclusion') in NOT_PASSED]
    except (ruleset.Unobserved, ValueError, KeyError, TypeError, AttributeError) as e:
        return f'; its failed jobs were not read ({type(e).__name__}: {str(e).splitlines()[0] if str(e) else ""})'
    (where / BOUNCE_JOBS).write_text(json.dumps({'run': run_id, 'jobs': failed}, indent=1) + '\n', encoding='utf-8',
                                     newline='\n')
    return f'; its {len(failed)} failed or stopped job(s) beside them'


def bounce_jobs(dest: pathlib.Path) -> tuple[FailedJob, ...] | None:
    """THE ONE READER of a bounce's failed jobs (BOUNCE_JOBS, `_keep_jobs` writes them): None when `dest` keeps none,
    or none of the run its provenance marker names, or a file that does not read, so a reader classifies nothing on
    jobs it does not know."""
    try:
        kept = json.loads((dest / BOUNCE_JOBS).read_text(encoding='utf-8'))
        src = bounce_source(dest)
        if src is None or kept['run'] != src.run:
            return None
        return tuple(FailedJob(str(j['name']), str(j['conclusion']),
                               tuple(sorted((FailedStep(int(s['number']), str(s['name']), str(s['conclusion']))
                                             for s in j['steps']),
                                            key=lambda s: s.number)))
                     for j in kept['jobs'])
    except (OSError, ValueError, KeyError, TypeError, AttributeError):
        return None


def _holds(dest: pathlib.Path) -> str:
    """What `dest` holds, for the message that says it was left as it was: the run its provenance marker names."""
    if (src := bounce_source(dest)) is not None:
        return f'the test results of run {src.run}'
    return ('no bounce results' if not dest.is_dir() or not any(dest.iterdir()) else 'files without a provenance marker')


def _swap_in(staging: pathlib.Path, dest: pathlib.Path) -> None:
    """Replace `dest` by the whole `staging` directory. The old `dest` is renamed aside first and restored if the new one
    cannot be moved into place, so a failure here (OSError) leaves `dest` as it was."""
    aside = dest.with_name(dest.name + '.replaced')
    shutil.rmtree(aside, ignore_errors=True)
    if dest.exists():
        dest.rename(aside)
    try:
        staging.rename(dest)
    except OSError:
        if aside.exists():
            aside.rename(dest)
        raise
    shutil.rmtree(aside, ignore_errors=True)


def _no_bounce(dest: pathlib.Path, why: str) -> BounceFetch:
    shutil.rmtree(dest, ignore_errors=True)
    return BounceFetch(f'ci bounce: none ({why})')


# ── self-test ────────────────────────────────────────────────────────────────────────────────────────────────────
def self_test() -> int:
    failures: list[str] = []

    def expect(label: str, ok: bool, detail: str = '') -> None:
        print(f"  {'PASS' if ok else 'FAIL'}  {label}" + (f'  ({detail})' if detail and not ok else ''))
        if not ok:
            failures.append(label)

    def offline(args: list[str]) -> tuple[int, str, str]:
        raise ruleset.Unobserved('no network')
    # THE REDS OF A BOUNCE: the failed merge-group run's artifacts, into the worktree.
    import tempfile  # noqa: PLC0415
    group = lambda n, rid, concl, sha='abc123': {'id': rid, 'head_branch': f'gh-readonly-queue/main/pr-{n}-{sha}',  # noqa: E731
                                                  'conclusion': concl, 'created_at': f'2026-10-24T10:{rid % 60:02d}:00Z'}

    def bounce_gh(runs: list[dict], *, pr: str = '547', download_rc: int = 0, runs_rc: int = 0,
                  asked: list[list[str]] | None = None, partial: bool = False, jobs: dict | None = None) -> Gh:
        """`jobs`: the jobs API's answer for the run (None: HTTP 404)."""
        def gh(args: list[str]) -> tuple[int, str, str]:
            if asked is not None:
                asked.append(list(args))
            if args[:2] == ['repo', 'view']:
                return 0, 'o/r\n', ''
            if args[:2] == ['pr', 'list']:
                return 0, pr + '\n', ''
            if args[0] == 'api' and '/jobs' in args[1]:
                return (0, json.dumps(jobs), '') if jobs is not None else (1, '', 'HTTP 404: Not Found')
            if args[0] == 'api':
                return (0, json.dumps({'workflow_runs': runs}), '') if runs_rc == 0 else (1, '', 'HTTP 502')
            if args[:2] == ['run', 'download']:
                if download_rc:
                    if partial:   # gh wrote one artifact before it died
                        half = pathlib.Path(args[args.index('--dir') + 1]) / 'test-results-Linux-half'
                        half.mkdir(parents=True)
                        (half / 'half.trx').write_text('<Test', encoding='utf-8', newline='\n')
                    return download_rc, '', 'no valid artifacts found to download\nmore'
                art = pathlib.Path(args[args.index('--dir') + 1]) / 'test-results-Linux-unit'
                art.mkdir(parents=True)
                (art / 'unit.trx').write_text('<TestRun/>', encoding='utf-8', newline='\n')
                return 0, '', ''
            return 1, '', 'unrouted'
        return gh

    with tempfile.TemporaryDirectory() as tmp:
        dest = pathlib.Path(tmp) / 'ci-bounce'
        asked: list[list[str]] = []
        runs = [group(5, 900, 'failure'), group(54, 901, 'failure'), group(547, 700, 'failure', 'old'),
                group(547, 800, 'failure'), group(547, 750, 'success')]
        first = fetch_bounce_results('fix', dest, bounce_gh(runs, asked=asked))
        note = first.line
        downloaded = [a for a in asked if a[:2] == ['run', 'download']]
        expect("a bounce fetches the newest FAILED merge-group run of the branch's open pull request (pr-547, never pr-5 "
               "or pr-54), its test-results artifacts only, into the directory the planner reads, with its provenance",
               'the failed merge-group run 800 of pull request #547' in note
               and len(downloaded) == 1 and downloaded[0][2] == '800' and '--pattern' in downloaded[0]
               and downloaded[0][downloaded[0].index('--pattern') + 1] == RESULTS_PATTERN
               and (dest / 'test-results-Linux-unit' / 'unit.trx').is_file()
               and 'run 800' in (dest / BOUNCE_SOURCE).read_text(encoding='utf-8'), f'{note} {asked}')
        expect("bounce_source reads the provenance marker back: the run, its pull request and its conclusion (the landing "
               "lane classifies only on the run it is classifying, kb/Work PB4271); a directory with none reads None",
               bounce_source(dest) == BounceSource(800, 547, 'failure') and bounce_source(pathlib.Path(tmp)) is None,
               str(bounce_source(dest)))
        asked.clear()
        again_fetch = fetch_bounce_results('fix', dest, bounce_gh(runs, asked=asked))
        again = again_fetch.line
        expect("the same bounce is downloaded once: a re-gate finds its provenance marker and asks GitHub no download",
               'already in' in again and not [a for a in asked if a[:2] == ['run', 'download']], f'{again} {asked}')
        expect("the newest merge-group run decides: a pull request whose newest run PASSED, or was CANCELLED by the queue "
               "(a case that never ran is no red), is no bounce, and the previous bounce's results are EMPTIED",
               'none' in fetch_bounce_results('fix', dest, bounce_gh([group(547, 800, 'failure'), group(547, 850, 'success')])).line
               and not dest.exists(), str(dest))
        fetch_bounce_results('fix', dest, bounce_gh(runs))
        cancelled = fetch_bounce_results('fix', dest, bounce_gh([group(547, 800, 'failure'), group(547, 900, 'cancelled')])).line
        expect("a cancelled merge group is no bounce", 'none' in cancelled and 'cancelled' in cancelled and not dest.exists(),
               cancelled)
        fetch_bounce_results('fix', dest, bounce_gh(runs))
        nopr = fetch_bounce_results('fix', dest, bounce_gh(runs, pr='null')).line
        expect("a branch with no open pull request has no bounce: nothing is downloaded and old results are emptied",
               'none' in nopr and 'no open pull request' in nopr and not dest.exists(), nopr)
        fetch_bounce_results('fix', dest, bounce_gh(runs))
        staging = dest.with_name(dest.name + STAGING_SUFFIX)
        aside = dest.with_name(dest.name + '.replaced')
        gone_fetch = fetch_bounce_results('fix', dest, bounce_gh([*runs, group(547, 810, 'failure')], download_rc=1, partial=True))
        gone = gone_fetch.line
        expect("a failed run whose artifacts cannot be downloaded (expired, never uploaded, GitHub unreachable) says so, "
               "naming gh's reason and what the directory still holds, and LEAVES the previous results exactly as they were "
               "(kb/Work PB3716: it deleted them before the download, and a partial download landed in the directory)",
               'could not be downloaded (no valid artifacts found to download' in gone
               and f'{dest} left as it was (the test results of run 800)' in gone
               and (dest / 'test-results-Linux-unit' / 'unit.trx').read_text(encoding='utf-8') == '<TestRun/>'
               and 'run 800' in (dest / BOUNCE_SOURCE).read_text(encoding='utf-8')
               and not (dest / 'test-results-Linux-half').exists() and not staging.exists(), gone)
        fresh = pathlib.Path(tmp) / 'never-fetched'
        nothing = fetch_bounce_results('fix', fresh, bounce_gh(runs, download_rc=1, partial=True)).line
        expect("a failed download into a directory that was never fetched leaves nothing behind: no directory, no partial "
               "artifact, no staging directory, and the message says the directory holds no bounce results",
               not fresh.exists() and not fresh.with_name(fresh.name + STAGING_SUFFIX).exists()
               and f'{fresh} left as it was (no bounce results)' in nothing, nothing)
        newer_fetch = fetch_bounce_results('fix', dest, bounce_gh([*runs, group(547, 810, 'failure')]))
        newer = newer_fetch.line
        expect("a newer bounce whose download succeeds REPLACES the older one whole: only run 810's marker and artifacts "
               "remain, with no staging and no aside directory",
               'run 810' in newer and 'run 810' in (dest / BOUNCE_SOURCE).read_text(encoding='utf-8')
               and sorted(q.name for q in dest.iterdir()) == [BOUNCE_SOURCE, 'test-results-Linux-unit']
               and not staging.exists() and not aside.exists(), newer)
        expect("a fetch answers the run whose results the directory holds NOW: the newest failed run when it was downloaded "
               "(800, then 810) or is already there; 0 when the download failed and the directory still holds an older "
               "bounce's results, so a reader never takes them for the newest run's (kb/Work PB4271)",
               (first.run, again_fetch.run, newer_fetch.run, gone_fetch.run) == (800, 800, 810, 0),
               str((first.run, again_fetch.run, newer_fetch.run, gone_fetch.run)))
        real_rename = pathlib.Path.rename

        def failing_rename(self: pathlib.Path, target: object) -> pathlib.Path:
            if self.name.endswith(STAGING_SUFFIX):
                raise PermissionError('locked')
            return real_rename(self, target)
        pathlib.Path.rename = failing_rename   # type: ignore[method-assign]
        try:
            locked = fetch_bounce_results('fix', dest, bounce_gh([*runs, group(547, 820, 'failure')])).line
        finally:
            pathlib.Path.rename = real_rename   # type: ignore[method-assign]
        expect("a swap that cannot move the new results into place restores the old ones and says not observed",
               'not observed (PermissionError' in locked and 'left as it was' in locked
               and 'run 810' in (dest / BOUNCE_SOURCE).read_text(encoding='utf-8')
               and not staging.exists() and not aside.exists(), locked)
        fetch_bounce_results('fix', dest, bounce_gh(runs))
        unread = [fetch_bounce_results('fix', dest, bounce_gh(runs, runs_rc=1)).line,
                  fetch_bounce_results('fix', dest, lambda a: (1, '', 'x')).line,
                  fetch_bounce_results('fix', dest, offline).line]
        expect("a GitHub that cannot be asked (a failed call, an offline gh) is a non-observation that leaves the results "
               "as they were, and says so",
               all('not observed' in u and 'left as it was' in u for u in unread)
               and (dest / 'test-results-Linux-unit' / 'unit.trx').is_file(), str(unread))
        expect("bounce_run takes the newest run by id among exactly this pull request's, and none from a list with other "
               "branches or malformed items",
               bounce_run(runs, 547)['id'] == 800 and bounce_run(runs, 5)['id'] == 900 and bounce_run(runs, 9) is None
               and bounce_run([None, {}, 'x', {'head_branch': 'main'}], 547) is None, str(bounce_run(runs, 547)))
        # THE JOBS THAT DID NOT PASS beside the results: the run's jobs API answer, reduced to each job that failed or
        # was stopped and its steps that did not pass.
        api_jobs = {'total_count': 4, 'jobs': [
            {'name': 'Linux script self-tests 2/4', 'conclusion': 'failure', 'runner_name': 'GitHub Actions 7', 'steps': [
                {'number': 1, 'name': 'Set up job', 'conclusion': 'success'},
                {'number': 41, 'name': 'Script self-tests', 'conclusion': 'failure'},
                {'number': 43, 'name': 'Work register', 'conclusion': 'skipped'}]},
            {'name': 'audits (tree)', 'conclusion': 'success', 'runner_name': 'GitHub Actions 8', 'steps': []},
            {'name': 'Windows script self-tests 1/5', 'conclusion': 'cancelled', 'runner_name': 'GitHub Actions 3',
             'steps': [{'number': 7, 'name': 'Script self-tests on Windows', 'conclusion': 'cancelled'},
                       {'number': 9, 'name': 'Upload the verdict', 'conclusion': 'success'}]},
            {'name': 'ci-gate', 'conclusion': 'failure', 'runner_name': 'GitHub Actions 9', 'steps': [
                {'number': 7, 'name': 'Verdict', 'conclusion': 'failure'}]}]}
        jobs_dir = pathlib.Path(tmp) / 'with-jobs'
        kept = fetch_bounce_results('fix', jobs_dir, bounce_gh(runs, jobs=api_jobs))
        expect("a bounce keeps its run's jobs that failed or were stopped beside its results, each with its steps that "
               "did not pass, in order, and their conclusions (the run's jobs API, reduced), and bounce_jobs reads them back",
               '3 failed or stopped job(s) beside them' in kept.line and bounce_jobs(jobs_dir) == (
                   FailedJob('Linux script self-tests 2/4', 'failure', (FailedStep(41, 'Script self-tests', 'failure'),)),
                   FailedJob('Windows script self-tests 1/5', 'cancelled',
                             (FailedStep(7, 'Script self-tests on Windows', 'cancelled'),)),
                   FailedJob('ci-gate', 'failure', (FailedStep(7, 'Verdict', 'failure'),))),
               f'{kept.line} {bounce_jobs(jobs_dir)}')
        no_jobs = pathlib.Path(tmp) / 'no-jobs'
        unread_jobs = fetch_bounce_results('fix', no_jobs, bounce_gh(runs))
        expect("a run whose jobs cannot be read (HTTP 404) still has its results fetched, says why, and keeps NO jobs "
               "file: bounce_jobs reads None, never a run where no job failed",
               'its test results are in' in unread_jobs.line and 'were not read (HTTP 404' in unread_jobs.line
               and unread_jobs.run == 800 and not (no_jobs / BOUNCE_JOBS).exists() and bounce_jobs(no_jobs) is None,
               unread_jobs.line)
        asked.clear()
        late = fetch_bounce_results('fix', no_jobs, bounce_gh(runs, asked=asked, jobs=api_jobs))
        expect("a run fetched without its jobs keeps them once they are read, with no second download",
               'already in' in late.line and '3 failed or stopped job(s)' in late.line and bounce_jobs(no_jobs) is not None
               and not [a for a in asked if a[:2] == ['run', 'download']], f'{late.line} {asked}')
        paged_dir = pathlib.Path(tmp) / 'paged'
        paged = fetch_bounce_results('fix', paged_dir, bounce_gh(runs, jobs={**api_jobs, 'total_count': 150}))
        expect("an incomplete page of jobs keeps no jobs file", 'not read (the run has 150 jobs' in paged.line
               and bounce_jobs(paged_dir) is None, paged.line)
        (jobs_dir / BOUNCE_JOBS).write_text(json.dumps({'run': 999, 'jobs': []}), encoding='utf-8', newline='\n')
        expect("a jobs file of another run than the one the results' marker names reads None", bounce_jobs(jobs_dir) is None)
    # THE COMMITS THE QUEUE IS TESTING: CI's supersede job keeps exactly these runs.
    def queue_gh(queue: object, rc: int = 0) -> Gh:
        def gh(args: list[str]) -> tuple[int, str, str]:
            if args[:2] == ['repo', 'view']:
                return 0, 'o/r\n', ''
            if args[:2] == ['api', 'graphql'] and 'headCommit' in args[3]:
                return (rc, json.dumps({'data': {'repository': {'mergeQueue': queue}}}), '') if rc == 0 else (1, '', 'x')
            return 1, '', 'unrouted'
        return gh

    page = lambda nodes, more=False: {'entries': {'pageInfo': {'hasNextPage': more}, 'nodes': nodes}}  # noqa: E731
    entry = lambda oid, n: {'headCommit': {'oid': oid} if oid else None, 'pullRequest': {'number': n}}  # noqa: E731
    expect("live_heads: each current entry's head commit, with its pull request; an entry with no commit built yet adds "
           "nothing; an empty queue is {}",
           live_heads(queue_gh(page([entry('aa', 1), entry('bb', 2), entry('', 3)]))) == {'aa': 1, 'bb': 2}
           and live_heads(queue_gh(page([]))) == {}, str(live_heads(queue_gh(page([entry('aa', 1)])))))
    expect("live_heads: a queue longer than one page, no merge queue on main, a failed call, a malformed answer or an "
           "offline gh is None (an incomplete read), never a short list",
           live_heads(queue_gh(page([entry('aa', 1)], more=True))) is None and live_heads(queue_gh(None)) is None
           and live_heads(queue_gh(page([]), rc=1)) is None and live_heads(queue_gh({'entries': None})) is None
           and live_heads(queue_gh({'entries': {'nodes': []}})) is None and live_heads(offline) is None)
    print(f"=== queue_facts.py self-test: {'FAIL' if failures else 'PASS'} ({len(failures)} failure(s)) ===")
    return 1 if failures else 0


def main(argv: list[str] | None = None) -> int:
    ap = argparse.ArgumentParser(description=__doc__.split(chr(10))[0])
    ap.add_argument('--self-test', action='store_true')
    a = ap.parse_args(argv)
    if a.self_test:
        return self_test()
    ap.error('no command: this module is a library (fetch_bounce_results, live_heads); --self-test runs its cases')


if __name__ == '__main__':
    ensure_utf8()
    sys.exit(main())
