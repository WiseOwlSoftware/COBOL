## Entry 4623 — 2026-12-10 07:17 PST — A gate keeps change history out of new code comments

The sweep of PB6973 left 5,778 marks in about 124 files that open branches also touch, and main kept receiving new ones.
`scripts/comment_history.py` gains `added [--rev REV] [--base BASE]`, which judges a change instead of the tree: it takes
the lines REV adds or changes since its merge-base with BASE (`git diff -U0`) and reports the history marks on those lines
that are comments or docstrings, each as `file:line: what: mark`. A mark on a line the change leaves alone does not count,
so the files that still carry old ones block nothing. A comment the change moves or rewords is an added line and is judged
afresh; a per-file total was considered and not added (kb/Work PB6973/2026-12-10-ratchet.md records why).

It is wired once, the way `edges_landing.py` is: a landing check in `enqueue.CHECKS` (the merged head's own copy, exit 6)
and the gate's audit COMMENT HISTORY ADDED (`gate_audits.AUDITS`, `BASE_SCOPED`, CI audit group `tree`). Because it is a gate
audit, `gate.py --audits-only`, a train's pre-check and the full gate all run it, and the train blames a member by the path
in the finding line.

Self-tests (`scripts/selftests/comment_history`, over a scratch git repository): an added history line is RED with its
file and line; an old mark on an untouched line, beside a changed code line, and after an appended line is GREEN; a
reworded old comment is RED; a verbatim quotation of the standard in quotation marks is GREEN while the code's own past
tense is RED; a CRLF file keeps git's line numbers; a file kind the scanner does not read and a path outside the three
roots are not judged. The gate and landing self-tests count the new audit and check.

