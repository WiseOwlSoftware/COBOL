## Entry 4207 — 2026-11-30 20:25 PST — kb/Work PB6577: a finished red train's worktree stays in flight and blocks its members' finishers

Wave 20262236 planned 0 groups at main 42734feac3. `train-20261130T161940Z` (and `-b1`) and `train-20261130T223032Z`, both RED in `train-runs.jsonl`, still count as in-flight work on their members, so the SPLIT finishers of `worktree-wf_2fd6cbd8-660-2` and `worktree-wf_719c2b9f-32b-1`, the PB5612 finisher and about 115 notes wait. The note records the defect and the fix owed; no code changes.

