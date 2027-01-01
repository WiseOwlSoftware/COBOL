#!/usr/bin/env python3
"""Keep the saved files of the last N runs of each workflow and delete those of older runs.

    python scripts/ci_keep_last.py                 # say what would go
    python scripts/ci_keep_last.py --delete        # delete it (the workflow keep-last.yml)

Storage grows with the number of runs and not with time: a number of runs bounds it, a number of days does not. A full
run of build-and-test.yml saves about 120 MB, a trial release about 145 MB. GitHub offers only a number of days, which
stays on every upload as the limit for a repository where this no longer runs.

Only runs that saved something count: a pull request's own run saves nothing and pushes nothing out. A run that has not
ended (it waits in the queue, runs, or waits for the owner's approval) keeps its files and is not counted.
"""
import argparse
import json
import os
import subprocess
import sys
from collections import defaultdict

from standard_streams import ensure_utf8

#: The runs whose files are kept, by the workflow's file name.
KEEP = {"build-and-test.yml": 10, "nightly.yml": 5, "publish.yml": 2}


def outdated(runs, artifacts, keep):
    """The artifacts to delete. `runs`: run id -> (workflow file, created, ended); `artifacts`: (id, run id, bytes).

    An artifact of a run or a workflow this does not know is kept."""
    holding = defaultdict(set)
    for _, run, _ in artifacts:
        if run in runs and runs[run][2] and runs[run][0] in keep:
            holding[runs[run][0]].add(run)
    old = set()
    for workflow, ids in holding.items():
        old |= set(sorted(ids, key=lambda r: (runs[r][1], r), reverse=True)[keep[workflow]:])
    return [a for a in artifacts if a[1] in old]


def api(*args):
    done = subprocess.run(["gh", "api", *args], capture_output=True, text=True, encoding="utf-8", check=False)
    if done.returncode:
        sys.exit(f"ci_keep_last: gh api {' '.join(args)}: {done.stderr.strip()}")
    return done.stdout


def main():
    parser = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    parser.add_argument("--repo", default=os.environ.get("GITHUB_REPOSITORY", "WiseOwlSoftware/COBOL"))
    parser.add_argument("--delete", action="store_true")
    args = parser.parse_args()
    base = f"repos/{args.repo}/actions"

    lines = api("--paginate", f"{base}/artifacts?per_page=100",
                "-q", ".artifacts[] | select(.expired | not) | [.id, .workflow_run.id, .size_in_bytes] | tojson").splitlines()
    artifacts = [tuple(json.loads(line)) for line in lines if line]
    runs = {}
    for run in {a[1] for a in artifacts if a[1]}:
        path, created, status = json.loads(api(f"{base}/runs/{run}", "-q", "[.path, .created_at, .status] | tojson"))
        runs[run] = (path.split("@")[0].rsplit("/", 1)[-1], created, status == "completed")

    gone = outdated(runs, artifacts, KEEP)
    for ident, _, _ in gone if args.delete else ():
        api("-X", "DELETE", f"{base}/artifacts/{ident}")
    print(f"ci_keep_last: {len(artifacts)} files of {len(runs)} runs, {sum(a[2] for a in artifacts) / 1e6:.0f} MB; "
          f"{'deleted' if args.delete else 'would delete'} {len(gone)} files of {len({a[1] for a in gone})} runs, "
          f"{sum(a[2] for a in gone) / 1e6:.0f} MB")


if __name__ == "__main__":
    ensure_utf8()
    main()
