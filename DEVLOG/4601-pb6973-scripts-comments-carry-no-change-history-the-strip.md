## Entry 4601 — 2026-12-09 18:40 PST — PB6973: scripts/ comments carry no change history; the strip keeps sentences whole and every proof is independent

The second landing of kb/Work PB6973. The mechanical strip now rejoins a sentence's punctuation that a removed pointer
list left at the start of a comment line, and 338 such lines on main are repaired. The comment-only proof reads
PowerShell with its own tokenizer and shell scripts with heredoc bodies as code, and refuses any other file kind, so it
no longer shares the scanner's mistakes. Nine Sonnet slices rewrote the comments and docstrings of 389 files of
scripts/ into present-tense what and why, proved comment-only file by file. Left: planted fixture note ids, heredoc
data, files in flight on other branches, and the semgrep rule-test inputs; the scanner needs exemptions for the first
two before its count becomes a gate audit. src/ and tests/ follow on their own branch.

