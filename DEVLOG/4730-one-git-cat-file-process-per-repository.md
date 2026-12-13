## Entry 4730 — 2026-12-12 22:19 PST — One git cat-file process per repository

kb/Work PB7096. `PinnedTrees.at(pin)` made one `PinnedTree` per pin and each held its own `git cat-file --batch` open until the run ended: `code_reads.py --check 1985` held 36 to 41, `code_read_landing.py` 13, three audits in gates put 129 on the host (about 2 GB). One `git cat-file --batch` answers `<any commit>:<path>`, so `scripts/spec/code_location.py` now has `CatFileReader` (the one process, its died error and its close), `PinnedTrees` owns one and every `PinnedTree` it hands out reads through it; a `PinnedTree` made alone owns its own. code_reads self-test case_41 reads three pins and counts the processes started (one; it fails on the per-pin code).

