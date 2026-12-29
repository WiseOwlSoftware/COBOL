# PB6837 review R3-1: a job's trailing comment was read as the next job's banner

This file stands beside the note (CLAUDE.md rule 8); the note is unchanged.

**Found by:** the round-3 review of pb-nightly-green, a non-blocking lead. The branch landed as merge 471c068465 without this fix,
because every gate on the host was waiting on its toolchain bump.

**The defect:** `ci_workflow.jobs` collected every comment before a job key as that job's banner. A comment indented as
the previous job's body (its last line) therefore went into the next job's banner. Since R1-1, `ci_bounds.job_limits`
reads the banner, so a `# ci_bounds: durations since` reset written as job a's last line applied to job b. Job b
dropped its older runs without any error, and job a got no reset.

**The fix is at the root, in the reader:** at a job key, the pending comments up to the last one indented deeper than
the key stay with the previous job's body, and only the rest form the banner. Every reader of `Job.banner` gets the
correct split. Both real workflows parse identically before and after: the same banners, lines and code lines for
every job. Self-tests: `ci_workflow.py` gains the trailing-comment case, and `ci_bounds.py`'s reset arm gains the
trailing reset (job a gets it, job b does not).

**Sites:** `scripts/ci_workflow.py#jobs`, `scripts/ci_bounds.py#self_test`.
