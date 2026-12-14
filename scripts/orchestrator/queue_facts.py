#!/usr/bin/env python3
"""queue_facts.py — THE ONE READER OF GITHUB'S FACTS ABOUT THE OPEN PULL REQUESTS INTO MAIN AND THE MERGE QUEUE
(kb/Work PB3023; DESIGN-orchestrator-loop.md section 4.9; DESIGN-test-build-ci.md section 3.17.2 step 3).

    python scripts/orchestrator/queue_facts.py            # each open pull request into main, one line each
    python scripts/orchestrator/queue_facts.py --self-test

Nothing else asks GitHub about a pull request's place in the queue. This docstring names no count of callers (a count
rots): `grep -rn "queue_facts.<operation>" scripts` finds the callers of an operation. `read` answers the
branch survey (prune_worktrees.live_survey: ENQUEUED, NOT QUEUED, BOUNCED), the landing lane's queue watch (land_lane.py
tick), which takes the facts the survey read on the same tick. No landing is held on a file another
open pull request shares (the owner's rule).

WHAT ONE READ RETURNS ({head branch: PullRequest}, or None when GitHub could not be asked):
  - ONE GraphQL query: the merge queue's own entries on main (`mergeQueue(branch: "main")`, the queue's record of who
    is in it) and every OPEN pull request into main with its head commit, `isInMergeQueue`, `mergeStateStatus`, when
    auto-merge was enabled (`autoMergeRequest.enabledAt`), the newest RemovedFromMergeQueueEvent, whether a commit was
    pushed after it (the last 100 removal and commit timeline items: `headRefOid` is the CURRENT head, which every push
    moves, so a removal is read against the head it was observed at), and the head commit's check-runs
    with the workflow run of each;
  - the newest check-run of EVERY context on the head commit, read only from the NEWEST workflow run of each workflow
    there: an older run of the same workflow on the same head was superseded (a reopen's run cancels it), so its
    check-runs, its cancelled `ci-gate` among them, are history and never this head's facts. The
    REQUIRED contexts' (ruleset.required_contexts: the committed ruleset's `required_status_checks`) are `checks`; the
    others are `others`, the jobs a required check `needs:` (build-and-test.yml's `ci-gate` has no check-run at all
    until they end, so without them a long `audits` job read as no work running). Only while a check-run is
    UNRESOLVED (not COMPLETED) is its Actions job's own status asked of the REST jobs API (`actions/jobs/<id>`: for a
    GitHub Actions check-run the check-run id IS the job id). A check-run still in progress whose job has completed is
    a PROPAGATION FAULT (job `ci-gate` completed success, its check-run on the head
    commit stays in_progress, the queue empty, the merge state BLOCKED): `CheckRun.stuck`.
`fetch_bounce_results` asks for the REDS of a bounce: it downloads the test results of the
newest failed merge-group run of a branch's open pull request into the worktree (`gate_host.CI_BOUNCE_RESULTS`), where the
gate runs their classes first (`gate_host.Host.fetch_bounce_results`, called before every gate's order is drawn), and
keeps the run's failed and stopped jobs and steps beside them (the REST jobs API of the run), which the landing lane's
classification reads (`bounce_jobs`; land_lane.py `red_facts`).
`live_heads` asks which commits the queue is TESTING: it returns the head commit of each of the
queue's current entries (`mergeQueue(branch: "main").entries.headCommit`: the merge-group commit its workflow run tests)
for CI's `supersede` job (scripts/orchestrator/cancel_superseded.py), which cancels every unfinished merge-group run whose
head commit no entry heads any more; an unreadable, absent or incomplete queue is None there too.
A pull request is IN THE QUEUE when the queue's entries name it or GitHub says `isInMergeQueue`; one an entry names carries
its place in the queue (`position`: the entries' own order), which the survey simulates the queue's builds in
(git_merge.foresee_queue). Auto-merge on is NOT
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
#: A check-run conclusion that keeps a required check from passing (GraphQL CheckConclusionState).
FAILED = ("FAILURE", "TIMED_OUT", "CANCELLED", "ACTION_REQUIRED", "STARTUP_FAILURE", "STALE")

QUERY = ('query($owner:String!,$name:String!){repository(owner:$owner,name:$name){'
         'mergeQueue(branch:"main"){entries(first:100){nodes{state position enqueuedAt pullRequest{number}}}}'
         'pullRequests(states:OPEN,baseRefName:"main",first:100){nodes{number url headRefName headRefOid '
         'isInMergeQueue mergeStateStatus autoMergeRequest{enabledAt} '
         'timelineItems(itemTypes:[REMOVED_FROM_MERGE_QUEUE_EVENT],last:1){nodes{'
         '... on RemovedFromMergeQueueEvent{reason createdAt}}} '
         'pushes:timelineItems(itemTypes:[REMOVED_FROM_MERGE_QUEUE_EVENT,PULL_REQUEST_COMMIT],last:100){nodes{__typename}} '
         'commits(last:1){nodes{commit{oid checkSuites(first:20){nodes{workflowRun{databaseId workflow{databaseId}} '
         'checkRuns(first:50){nodes{databaseId name status conclusion completedAt}}}}}}}}}}}')


@dataclasses.dataclass(frozen=True)
class CheckRun:
    """The newest check-run of one context on a pull request's head commit."""
    name: str
    status: str                 # GraphQL CheckStatusState: QUEUED, IN_PROGRESS, COMPLETED, WAITING, PENDING, REQUESTED
    conclusion: str             # GraphQL CheckConclusionState ('' while unresolved)
    job: int                    # its databaseId: for GitHub Actions, the job id
    run: int                    # its workflow run's databaseId (0: not an Actions check-run)
    completed_at: str = ''
    job_status: str = ''        # the Actions job's own status (REST), read only while the check-run is unresolved
    job_completed_at: str = ''

    @property
    def resolved(self) -> bool:
        return self.status == 'COMPLETED'

    @property
    def stuck(self) -> bool:
        """The propagation fault: the check-run is unresolved, but the job that reports it has completed."""
        return not self.resolved and self.job_status == 'completed'

    @property
    def failed(self) -> bool:
        return self.resolved and self.conclusion in FAILED

    @property
    def done_at(self) -> str:
        """When the work behind the check ended: the check-run's completion, else (stuck) its job's; '' while it runs."""
        return self.completed_at if self.resolved else self.job_completed_at if self.stuck else ''


@dataclasses.dataclass(frozen=True)
class PullRequest:
    number: int
    url: str
    head: str                       # the PR's head commit
    in_queue: bool                  # the merge queue holds it (its entries name it, or isInMergeQueue)
    auto_merge_at: str = ''         # when auto-merge was enabled ('' off): GitHub queues it once its required checks pass
    merge_state: str = ''           # mergeStateStatus (BLOCKED, CLEAN, BEHIND, UNKNOWN, ...)
    removed: str = ''               # the queue removed it: GitHub's reason and time (the newest RemovedFromMergeQueueEvent)
    checks: tuple[CheckRun, ...] = ()   # the required contexts' newest check-runs on the head commit
    repo: str = ''                  # owner/name: the repository the read asked about (a remedy names it)
    pushed_since_removal: bool = False  # a commit reached the branch AFTER the newest queue removal: a head the queue never saw
    others: tuple[CheckRun, ...] = ()   # every other context's newest check-run there: the jobs a required check needs
    position: int = 0               # its place in the merge queue, 1 = the entry the queue builds first; 0 = not an entry

    @property
    def head_runs(self) -> tuple[CheckRun, ...]:
        """Every context's newest check-run on the head commit, the required ones first: the head's checks' WORK, which
        is still running while any of them runs, whether or not a required context has a check-run yet."""
        return self.checks + self.others

    @property
    def bounced(self) -> str:
        """The queue removed it AT THIS HEAD and nothing has queued it again (not in the queue, auto-merge off, nothing
        pushed since): GitHub's reason. `head` is the pull request's CURRENT headRefOid, which every push moves, so the
        removal is read against the head it was observed at: a push after it is the fix, a head the queue has not seen,
        and the branch reads by its report like an unpushed finisher tip."""
        return '' if self.in_queue or self.auto_merge_at or self.pushed_since_removal else self.removed

    @property
    def conflicts(self) -> bool:
        """GitHub cannot create its merge commit (mergeStateStatus DIRTY): the branch conflicts with main, so neither
        auto-merge nor a re-run nor a reopen can queue it; only the branch can, by bringing main in (MANDATORY-PRACTICES
        L12: a finisher). Read before the queue takes it."""
        return not self.in_queue and self.merge_state == 'DIRTY'

    @property
    def red(self) -> CheckRun | None:
        """A required check that FAILED on the head before the queue took it: the pull request cannot enter the queue
        until the branch changes."""
        return None if self.in_queue else next((c for c in self.checks if c.failed), None)


def _head_runs(commit: dict, required: tuple[str, ...]) -> tuple[list[CheckRun], list[CheckRun]]:
    """(the required contexts' newest check-runs on the commit, in `required` order; every other context's, by name).
    Newest is the highest databaseId (a re-run's is newer), read only from the newest workflow run of each workflow on
    the commit: closing and reopening a pull request starts a new run of the workflow on the same head, which cancels
    the one in flight, and that cancelled run's `ci-gate` FAILS ("audits=cancelled"). Read as the head's, it turned a
    branch with no defect BOUNCED until the new run's own `ci-gate` existed (PR #760). A check suite
    with no workflow run (another app's) is read as it is."""
    suites = [s for s in ((commit.get('checkSuites') or {}).get('nodes') or []) if isinstance(s, dict)]

    def run_of(suite: dict) -> tuple[int, int | None]:
        wr = suite.get('workflowRun') or {}
        return int(wr.get('databaseId') or 0), (wr.get('workflow') or {}).get('databaseId')
    latest: dict[object, int] = {}
    for suite in suites:
        run, workflow = run_of(suite)
        if workflow is not None:
            latest[workflow] = max(latest.get(workflow, 0), run)
    newest: dict[str, CheckRun] = {}
    for suite in suites:
        run, workflow = run_of(suite)
        if workflow is not None and run != latest[workflow]:
            continue
        for c in ((suite.get('checkRuns') or {}).get('nodes') or []):
            if not isinstance(c, dict) or not c.get('name'):
                continue
            cr = CheckRun(str(c['name']), str(c.get('status') or ''), str(c.get('conclusion') or ''),
                          int(c.get('databaseId') or 0), run, str(c.get('completedAt') or ''))
            if cr.name not in newest or cr.job > newest[cr.name].job:
                newest[cr.name] = cr
    return ([newest[n] for n in required if n in newest],
            [newest[n] for n in sorted(newest) if n not in required])


def _with_job(gh: Gh, repo: str, cr: CheckRun) -> CheckRun:
    """An unresolved Actions check-run with its job's own status; one that cannot be read stays as it was (unknown,
    never stuck)."""
    if cr.resolved or not cr.job or not cr.run:
        return cr
    rc, out, _ = gh(['api', f'repos/{repo}/actions/jobs/{cr.job}'])
    try:
        job = json.loads(out) if rc == 0 else {}
    except ValueError:
        job = {}
    if not isinstance(job, dict) or not job.get('status'):
        return cr
    return dataclasses.replace(cr, job_status=str(job['status']), job_completed_at=str(job.get('completed_at') or ''))


def pushed_since_removal(timeline: list) -> bool:
    """Whether a PullRequestCommit follows the newest RemovedFromMergeQueueEvent in the timeline window (oldest first,
    the last 100 of the two kinds). A window with no removal holds only commits, all newer than a removal older than
    the window, so a commit in it is a push since; the caller asks only for a pull request the queue removed."""
    kinds = [str(i.get('__typename') or '') for i in timeline if isinstance(i, dict)]
    last_removal = max((k for k, kind in enumerate(kinds) if kind == 'RemovedFromMergeQueueEvent'), default=-1)
    return 'PullRequestCommit' in kinds[last_removal + 1:]


def read(gh: Gh | None = None, required: tuple[str, ...] | None = None) -> dict[str, PullRequest] | None:
    """{head branch: its OPEN pull request into main} (module doc), or None when GitHub could not be asked."""
    run = gh or ruleset.real_gh
    try:
        required = required if required is not None else ruleset.required_contexts(ruleset.load_committed())
        rc, out, _ = run(['repo', 'view', '--json', 'nameWithOwner', '--jq', '.nameWithOwner'])
        repo = out.strip()
        owner, _, name = repo.partition('/')
        if rc != 0 or not name:
            return None
        rc, out, _ = run(['api', 'graphql', '-f', f'query={QUERY}', '-F', f'owner={owner}', '-F', f'name={name}'])
        if rc != 0:
            return None
        data = json.loads(out)['data']['repository']
        nodes = data['pullRequests']['nodes']
        entries = ((data.get('mergeQueue') or {}).get('entries') or {}).get('nodes') or []
        # The entries in the queue's own order (`position`, else the order GitHub listed them): a pull request's place in
        # it is what a conflict between two queued heads is read against (git_merge.foresee_queue).
        listed = [e for e in entries if isinstance(e, dict)]
        queued = {int((e.get('pullRequest') or {}).get('number') or 0): int(e.get('position') or i + 1)
                  for i, e in enumerate(listed)}
        prs: dict[str, PullRequest] = {}
        for n in nodes if isinstance(nodes, list) else ():
            if not isinstance(n, dict) or not n.get('headRefName'):
                continue
            number = int(n.get('number') or 0)
            removed = [e for e in ((n.get('timelineItems') or {}).get('nodes') or []) if isinstance(e, dict) and e]
            commits = [c.get('commit') or {} for c in ((n.get('commits') or {}).get('nodes') or []) if isinstance(c, dict)]
            checks, others = _head_runs(commits[-1], required) if commits else ([], [])
            prs[str(n['headRefName'])] = PullRequest(
                number, str(n.get('url') or ''), str(n.get('headRefOid') or ''),
                number in queued or bool(n.get('isInMergeQueue')),
                str((n.get('autoMergeRequest') or {}).get('enabledAt') or ''), str(n.get('mergeStateStatus') or ''),
                f"{removed[-1].get('reason') or 'no reason given'} at {removed[-1].get('createdAt') or '?'}"
                if removed else '',
                tuple(_with_job(run, repo, c) for c in checks), repo,
                bool(removed) and pushed_since_removal((n.get('pushes') or {}).get('nodes') or []),
                tuple(_with_job(run, repo, c) for c in others), queued.get(number, 0))
        return prs
    except (ruleset.Unobserved, ValueError, KeyError, TypeError, AttributeError):
        return None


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


def describe(pr: PullRequest) -> str:
    """One line of what GitHub says about the pull request's way into the queue (the survey and the watch say it)."""
    checks = '; '.join(f'{c.name} {c.status.lower() or "?"}' + (f' {c.conclusion.lower()}' if c.conclusion else '')
                       + (f', its job {c.job_status} {c.job_completed_at}' if c.job_status and not c.resolved else '')
                       for c in pr.checks) or 'no required check-run on the head yet'
    running = [c.name for c in pr.others if not c.resolved]
    return (f'merge state {pr.merge_state or "?"}; {checks}' + (f'; still running: {", ".join(running)}' if running else '')
            + (f'; auto-merge on since {pr.auto_merge_at}' if pr.auto_merge_at else '; auto-merge off'))


# ── self-test ────────────────────────────────────────────────────────────────────────────────────────────────────
def fake(prs: list[dict], entries: list[int] = (), jobs: dict[int, dict] | None = None,
         log: list[list[str]] | None = None) -> Gh:
    """A gh that answers the repository's name, the one GraphQL query and the jobs API from planted data."""
    def gh(args: list[str]) -> tuple[int, str, str]:
        if log is not None:
            log.append(list(args))
        if args[:2] == ['repo', 'view']:
            return 0, 'o/r\n', ''
        if args[:2] == ['api', 'graphql']:
            return 0, json.dumps({'data': {'repository': {
                'mergeQueue': {'entries': {'nodes': [{'state': 'QUEUED', 'pullRequest': {'number': n}} for n in entries]}},
                'pullRequests': {'nodes': prs}}}}), ''
        if args[0] == 'api' and '/actions/jobs/' in args[1]:
            job = (jobs or {}).get(int(args[1].rsplit('/', 1)[1]))
            return (0, json.dumps(job), '') if job else (1, '', 'HTTP 404')
        return 1, '', 'unrouted'
    return gh


def node(number: int, branch: str, head: str, *, in_queue: bool = False, auto: str = '', state: str = 'BLOCKED',
         removed: str = '', runs: list[dict] = (), pushed: int = 0,
         suites: list[tuple[int | None, int, list[dict]]] | None = None) -> dict:
    """A planted GraphQL pull-request node; `runs`: check-runs of one suite, workflow run 900 + number of workflow 1;
    `suites`: instead, (workflow, its run, check-runs) per suite, workflow None for a suite with no workflow run;
    `pushed`: commits pushed to the branch after the queue removed it (the `pushes` window: two commits, the removal,
    then those)."""
    suites = suites if suites is not None else [(1, 900 + number, list(runs))]
    commit, removal = {'__typename': 'PullRequestCommit'}, {'__typename': 'RemovedFromMergeQueueEvent'}
    return {'number': number, 'url': f'u{number}', 'headRefName': branch, 'headRefOid': head, 'isInMergeQueue': in_queue,
            'mergeStateStatus': state, 'autoMergeRequest': {'enabledAt': auto} if auto else None,
            'timelineItems': {'nodes': [{'reason': removed, 'createdAt': '2026-10-22T18:00:00Z'}] if removed else []},
            'pushes': {'nodes': [commit, commit] + ([removal] if removed else []) + [commit] * pushed},
            'commits': {'nodes': [{'commit': {'oid': head, 'checkSuites': {'nodes': [
                {'workflowRun': None if workflow is None else {'databaseId': run, 'workflow': {'databaseId': workflow}},
                 'checkRuns': {'nodes': list(checks)}} for workflow, run, checks in suites]}}}]}}


def self_test() -> int:
    failures: list[str] = []

    def expect(label: str, ok: bool, detail: str = '') -> None:
        print(f"  {'PASS' if ok else 'FAIL'}  {label}" + (f'  ({detail})' if detail and not ok else ''))
        if not ok:
            failures.append(label)

    req = ('ci-gate',)
    gate = lambda job, status, concl='', done='': {'databaseId': job, 'name': 'ci-gate', 'status': status,  # noqa: E731
                                                   'conclusion': concl or None, 'completedAt': done or None}
    log: list[list[str]] = []
    prs = read(fake([
        node(1, 'queued', 'a1', runs=[gate(11, 'COMPLETED', 'SUCCESS', '2026-10-22T18:00:00Z')]),
        node(2, 'flag', 'b1', in_queue=True),
        node(3, 'auto', 'c1', auto='2026-10-22T18:44:50Z', runs=[gate(31, 'IN_PROGRESS')]),
        node(4, 'stuck', 'd1', auto='2026-10-22T18:44:50Z',
             runs=[gate(41, 'IN_PROGRESS'), {**gate(40, 'COMPLETED', 'FAILURE', 'x'), 'name': 'audits'}]),
        node(5, 'removed', 'e1', removed='FAILED_CHECKS'),
        node(6, 'red', 'f1', auto='2026-10-22T18:44:50Z', runs=[gate(61, 'COMPLETED', 'FAILURE', 'y'),
                                                               gate(60, 'COMPLETED', 'SUCCESS', 'z')]),
        node(7, 'rerun', 'g1', auto='2026-10-22T18:44:50Z', runs=[gate(70, 'IN_PROGRESS'),
                                                                 gate(71, 'COMPLETED', 'SUCCESS', '2026-10-22T19:36:04Z')]),
    ], entries=[1], jobs={31: {'status': 'in_progress'}, 41: {'status': 'completed', 'completed_at': '2026-10-22T18:46:46Z'},
                          70: {'status': 'completed', 'completed_at': 'w'}}, log=log), required=req) or {}
    expect("a pull request the merge queue's own entries name, or that GitHub says isInMergeQueue, is in the queue; "
           "auto-merge on is NOT in the queue",
           prs['queued'].in_queue and prs['flag'].in_queue and not prs['auto'].in_queue
           and prs['auto'].auto_merge_at == '2026-10-22T18:44:50Z' and prs['auto'].repo == 'o/r', str(prs))
    order = read(fake([node(1, 'first-listed', 'x1', in_queue=True), node(2, 'second-listed', 'y1', in_queue=True),
                       node(3, 'flagged', 'z1', in_queue=True)], entries=[2, 1]), required=req) or {}
    expect("a queued pull request carries its place in the queue, the order of the queue's own entries (kb/Work PB3723: "
           "a conflict between two queued heads is read against it); one that only GitHub's flag calls queued has none",
           (order['second-listed'].position, order['first-listed'].position, order['flagged'].position) == (1, 2, 0)
           and prs['queued'].position == 1 and prs['auto'].position == 0, str(order))
    stuck = prs['stuck'].checks
    expect("a required check-run in progress whose Actions job completed is STUCK (PR #385's propagation fault), with "
           "the job's completion as its time; one whose job still runs is not; an unrequired check is no required one "
           "(it is among `others`, and its failure is no red)",
           [c.name for c in stuck] == ['ci-gate'] and stuck[0].stuck and stuck[0].done_at == '2026-10-22T18:46:46Z'
           and stuck[0].run == 904 and not prs['auto'].checks[0].stuck and prs['auto'].checks[0].done_at == ''
           and [c.name for c in prs['stuck'].others] == ['audits'] and prs['stuck'].red is None,
           f'{stuck} {prs["auto"].checks} {prs["stuck"].others}')
    jobs_read = sorted(a[1].rsplit('/', 1)[1] for a in log if a[0] == 'api' and '/actions/jobs/' in a[1])
    expect("only an unresolved check-run asks the jobs API (a resolved one, required or not, never does); the newest "
           "check-run of a context decides (a re-run's), so a re-run that completed is not stuck",
           jobs_read == ['31', '41'] and prs['rerun'].checks[0].job == 71 and not prs['rerun'].checks[0].stuck,
           f'{jobs_read} {prs["rerun"].checks}')
    expect("a pull request the queue removed with auto-merge off is BOUNCED with GitHub's reason; a required check "
           "that FAILED before the queue is its red (the newest run decides)",
           prs['removed'].bounced.startswith('FAILED_CHECKS') and prs['red'].red is not None
           and prs['red'].red.job == 61 and prs['stuck'].red is None and not prs['queued'].bounced,
           f'{prs["removed"]} {prs["red"]}')
    fixed = read(fake([node(11, 'fixed', 'k1', removed='FAILED_CHECKS', pushed=3),
                       node(12, 'again', 'l1', removed='FAILED_CHECKS', auto='t', pushed=1),
                       node(13, 'old', 'm1', removed='FAILED_CHECKS')]), required=req) or {}
    expect("a pull request the queue removed is BOUNCED only at the head it was removed at: a commit pushed after the "
           "removal makes its current head a new one (PB3275 variant 3: the head is headRefOid, which every push moves), "
           "so it is not bounced; one with no push since still is",
           not fixed['fixed'].bounced and fixed['fixed'].removed.startswith('FAILED_CHECKS')
           and fixed['fixed'].pushed_since_removal and not fixed['again'].bounced and fixed['old'].bounced
           and not fixed['old'].pushed_since_removal and not prs['removed'].pushed_since_removal, str(fixed))
    expect("the timeline window is read oldest first: commits before the newest removal are no push since; with no "
           "removal in the window every commit in it is newer than the removal; a malformed item counts for nothing",
           not pushed_since_removal([{'__typename': 'PullRequestCommit'}, {'__typename': 'RemovedFromMergeQueueEvent'}])
           and pushed_since_removal([{'__typename': 'RemovedFromMergeQueueEvent'}, {'__typename': 'PullRequestCommit'}])
           and pushed_since_removal([{'__typename': 'PullRequestCommit'}, {'__typename': 'RemovedFromMergeQueueEvent'},
                                     {'__typename': 'RemovedFromMergeQueueEvent'}, {'__typename': 'PullRequestCommit'}])
           and not pushed_since_removal([{'__typename': 'RemovedFromMergeQueueEvent'}, {'__typename': 'PullRequestCommit'},
                                         {'__typename': 'RemovedFromMergeQueueEvent'}])
           and pushed_since_removal([{'__typename': 'PullRequestCommit'}]) and not pushed_since_removal([None, {}, 'x'])
           and not pushed_since_removal([]))
    dirty = read(fake([node(9, 'dirty', 'i1', auto='t', state='DIRTY', runs=[gate(91, 'COMPLETED', 'SUCCESS', 'v')]),
                       node(10, 'dirtyq', 'j1', in_queue=True, state='DIRTY')]), required=req) or {}
    expect("a pull request whose merge commit GitHub cannot create (mergeStateStatus DIRTY) CONFLICTS with main, its "
           "checks green or not; one the queue already holds does not (kb/Work PB3527 review R1-5)",
           dirty['dirty'].conflicts and dirty['dirty'].red is None and not dirty['dirtyq'].conflicts
           and not prs['auto'].conflicts, str(dirty))
    lost = read(fake([node(8, 'lost', 'h1', auto='t', runs=[gate(81, 'IN_PROGRESS')])], jobs={}), required=req) or {}
    expect("a job the jobs API cannot read leaves the check-run unknown, never stuck",
           not lost['lost'].checks[0].stuck and lost['lost'].checks[0].job_status == '', str(lost))
    # PR #777's shape: the lane's reopen started run 960 on the head and cancelled run 950, whose
    # ci-gate then FAILED ("audits=cancelled"); the new run's audits still runs and its ci-gate does not exist yet.
    named = lambda name, job, status, concl='', done='': {**gate(job, status, concl, done), 'name': name}  # noqa: E731
    reopened = read(fake([node(20, 'reopened', 'n1', auto='t', suites=[
        (1, 950, [gate(951, 'COMPLETED', 'FAILURE', '2026-10-29T22:55:40Z'),
                  named('audits', 952, 'COMPLETED', 'CANCELLED', '2026-10-29T22:55:19Z')]),
        (1, 960, [named('audits', 961, 'IN_PROGRESS'), named('changes', 962, 'COMPLETED', 'SUCCESS', '2026-10-29T22:56:20Z')]),
        (2, 940, [named('lint', 941, 'COMPLETED', 'SUCCESS', '2026-10-29T22:50:00Z')]),
        (None, 0, [named('ext', 931, 'COMPLETED', 'SUCCESS', '2026-10-29T22:49:00Z')])])],
        jobs={961: {'status': 'in_progress'}}), required=req) or {}
    r = reopened.get('reopened')
    expect("a superseded run's check-runs are history (kb/Work PB4052): the newer run of the same workflow on the head "
           "decides, so the cancelled run's FAILED ci-gate is no red and no required check-run exists yet; every other "
           "context's newest check-run is read (`others`: the newer run's jobs, another workflow's newest run, a suite with "
           "no workflow run), an unresolved one with its job's status, and the survey's line says what still runs",
           r is not None and r.checks == () and r.red is None
           and [c.name for c in r.others] == ['audits', 'changes', 'ext', 'lint']
           and r.others[0].run == 960 and r.others[0].job_status == 'in_progress' and not r.others[0].stuck
           and [c.name for c in r.head_runs] == ['audits', 'changes', 'ext', 'lint']
           and 'no required check-run on the head yet; still running: audits' in describe(r), f'{r}')

    def offline(args: list[str]) -> tuple[int, str, str]:
        raise ruleset.Unobserved('no network')
    expect("offline, a gh failure or a malformed answer is None (a non-observation), never {}",
           read(offline, required=req) is None and read(lambda a: (1, '', 'x'), required=req) is None
           and read(lambda a: (0, 'o/r' if a[0] == 'repo' else '{"data":{}}', ''), required=req) is None)
    expect("the required contexts come from the committed ruleset (ruleset.required_contexts)",
           ruleset.required_contexts(ruleset.load_committed()) == ('ci-gate',))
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
    prs = read()
    if prs is None:
        print('queue_facts: GitHub could not be asked (offline, no gh, or not authenticated): NOT OBSERVED')
        return 2
    for branch, pr in sorted(prs.items(), key=lambda kv: kv[1].number):
        where = ('IN THE QUEUE' if pr.in_queue else 'RED' if pr.red else 'CONFLICTS' if pr.conflicts
                 else 'BOUNCED' if pr.bounced else 'PUSHED SINCE ITS REMOVAL' if pr.removed and pr.pushed_since_removal
                 else 'NOT QUEUED')
        print(f'#{pr.number} {branch} @{pr.head[:12]}: {where} — {describe(pr)}')
    return 0


if __name__ == '__main__':
    ensure_utf8()
    sys.exit(main())
