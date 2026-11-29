## Entry 4126 — 2026-11-28 21:15 PST — PB6405: the spec orientation applies the once rule the way the check reads it

Wave 20262191's plan went RED: group F's spec repeated a sentence that crossed a line break. Two files' HISTORY lists
share two consecutive commits, and each line is cut short of a stop. `make_dispatch_specs.orient_text` checked for
repeats one line at a time. `check_practices.py` reads sentences across line breaks, so it saw the joined sentence
twice. The renderer now keeps a line only when the block it ends passes `once_rule.repeated_sentences`, the check's own
reading, and it stops reading once the block passes `ORIENT_LINES`. The new case in `test_group_spec.py` fails against
the old renderer and passes with the fix (`self_tests.py --only …/test_group_spec.py: GREEN`).

