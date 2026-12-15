## Entry 4787 — 2026-12-15 04:14 PST — 1985 suite: the coverage points of the Identification, Environment and Data Division slice

kb/Work PB7197 writes the tests for the 105 points owed in PB7029. The points are the alternatives of a general format that no
accepted test writes; the measure derives each test's whole node text against the catalog's tree, so a test credits a point only
when a legal program's tokens derive the format with that alternative on the derivation.

Written: `pb7197-comment-entries-on-two-lines-85` (VI.3.2.1.1: a comment-entry repeated, 2 points),
`pb7197-switch-entries-nine-forms-85` (VI.4.5.2: nine implementor-name entries, each with ON and OFF in either order, either alone,
STATUS and IS written and omitted, then three ALPHABET clauses; 31 points) and `pb7197-alphabet-is-standard-1-twice-85`
(VI.4.5.2: IS written before STANDARD-1; 1 point). The two SPECIAL-NAMES tests are `portable: unverified` because they write
SWITCH-1 to SWITCH-9, implementor-names; all three pass under WiseOwl in-process and GnuCOBOL 3.2.0 (WSL), recorded in
`measurements/gnucobol/85`. The SPECIAL-NAMES entries were found by a search of legal entry forms scored by `coverage.Matcher`,
then given names and an outcome the rules decide (SET and test of a switch, one of two condition-names true, the program collating
sequence STANDARD-1).

The other 71 points no program can write: the catalog tree of VI.5.3.2 format 1 holds the two OCCURS formats in sequence and
format 2 holds the 66 and 88 formats in sequence (53 points); VI.5.10.2 and VI.5.5.2 are read against a node of one clause or one
name, which holds no level-number, name or empty text (6 points); the first four rows of the SPECIAL-NAMES alternative begin with
IS, ON or OFF, and a paragraph's text begins with an implementor-name or a clause word (12 points).

Points: PB7029 105 to 71; `suite_status.py --edition 85` points 326 to 290.

