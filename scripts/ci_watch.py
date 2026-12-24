#!/usr/bin/env python3
"""ci_watch.py - report every red CI run of the repository as soon as one of its jobs fails.

    python scripts/ci_watch.py --until-red --state <file> [--interval 60] [--since-hours 2]

It polls every workflow run on every branch: merge groups, pull requests, pushes to main and the nightly. One line is printed,
once, for each of these; nothing is printed for a green run:

    RED JOB   a job failed while its run is still going (the first one of the run)
    RED RUN   a run ended without success, with its failed jobs and steps
    CANCELLED a run was cancelled
    BLIND     GitHub could not be read for five polls in a row, so a red could pass unseen; SEEING AGAIN when it can

With `--until-red` it ends at the first poll that prints a line, so a session runs it as a background task and is woken by its end;
the session then starts it again. `--state` keeps what was reported, so that a restart repeats nothing and misses nothing that
ended within `--since-hours`. Without `--until-red` it runs until it is stopped."""
import argparse
import datetime
import json
import pathlib
import subprocess
import sys
import time

RED = {"failure", "timed_out", "startup_failure", "action_required"}
FIELDS = "databaseId,attempt,workflowName,headBranch,event,status,conclusion,createdAt,updatedAt,url"


def gh(*args: str) -> object:
    done = subprocess.run(["gh", *args], capture_output=True, text=True, encoding="utf-8", timeout=60)
    if done.returncode:
        raise RuntimeError(done.stderr.strip().splitlines()[-1] if done.stderr.strip() else f"gh exit {done.returncode}")
    return json.loads(done.stdout)


def failed_jobs(run: dict) -> list[str]:
    """The failed jobs of `run`, each with its failed steps."""
    jobs = gh("run", "view", str(run["databaseId"]), "--json", "jobs")["jobs"]
    return [f"{j['name']} [{', '.join(s['name'] for s in j.get('steps') or [] if s['conclusion'] in RED) or 'no step'}]"
            for j in jobs if j["conclusion"] in RED]


def report(run: dict, reported: set[str]) -> list[str]:
    """The lines `run` owes now; `reported` holds what was said of each run and attempt."""
    key = f"{run['databaseId']}.{run['attempt']}"
    where = f"{run['workflowName']} · {run['event']} · {run['headBranch']} · {run['url']}"
    if run["status"] == "completed":
        if f"{key} end" in reported or run["conclusion"] not in RED | {"cancelled"}:
            return []
        jobs = failed_jobs(run) if run["conclusion"] in RED else []
        reported.add(f"{key} end")
        if run["conclusion"] == "cancelled":
            return [f"CANCELLED {where}"]
        return [f"RED RUN   {run['conclusion']} · {where} · {'; '.join(jobs[:6]) or 'no failed job named'}"]
    if run["status"] == "in_progress" and f"{key} job" not in reported and (jobs := failed_jobs(run)):
        reported.add(f"{key} job")
        return [f"RED JOB   {where} · {'; '.join(jobs[:6])}"]
    return []


def main() -> int:
    parser = argparse.ArgumentParser(description="Report every red CI run as soon as a job of it fails.")
    parser.add_argument("--interval", type=int, default=60, help="seconds between polls")
    parser.add_argument("--since-hours", type=float, default=2, help="also report runs that ended this long before the start")
    parser.add_argument("--until-red", action="store_true", help="end after the first poll that reports something")
    parser.add_argument("--state", type=pathlib.Path, help="the file that keeps what was reported")
    parser.add_argument("--once", action="store_true", help="poll once and end")
    args = parser.parse_args()
    sys.stdout.reconfigure(encoding="utf-8")
    start = datetime.datetime.now(datetime.timezone.utc) - datetime.timedelta(hours=args.since_hours)
    reported = set(args.state.read_text(encoding="utf-8").splitlines()) if args.state and args.state.exists() else set()
    misses = 0
    while True:
        spoke = False
        try:
            for run in gh("run", "list", "--limit", "50", "--json", FIELDS):
                if run["status"] == "completed" and datetime.datetime.fromisoformat(run["updatedAt"]) < start:
                    continue
                for line in report(run, reported):
                    print(line, flush=True)
                    spoke = True
            if misses >= 5:
                print("SEEING AGAIN", flush=True)
            misses = 0
        except (RuntimeError, subprocess.TimeoutExpired, json.JSONDecodeError, OSError) as error:
            misses += 1
            if misses == 5:
                print(f"BLIND     GitHub has not answered for 5 polls: {error}", flush=True)
                spoke = True
        if spoke and args.state:
            args.state.write_text("\n".join(sorted(reported)) + "\n", encoding="utf-8")
        if args.until_red and spoke:
            return 0
        if args.once:
            return 1 if misses else 0
        time.sleep(args.interval)


if __name__ == "__main__":
    sys.exit(main())
