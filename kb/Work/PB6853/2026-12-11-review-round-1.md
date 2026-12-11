**2026-12-11: the answers to the branch review's round 1 (`review-worktree-agent-a622e532843a8b056.jsonl`), and one decision.**

- **R1-1, the START arm read each item's literals apart.** `_start_reads` now follows the key's own storage (`_key_values`): back
  from the key through every entry sharing a part of it (a group above it, an item in it, a REDEFINES, the records of one file, of
  one SAME RECORD AREA, or of the files one ASSIGN names) and every write into one of those (a MOVE of an identifier, literal or
  figurative constant, a MOVE CORRESPONDING, a WRITE, REWRITE or RELEASE FROM, a READ or RETURN INTO), to the literals and VALUE
  clauses that are its sources, each cut to the key's positions (`_display_sizes`, `_offsets`). A numeric literal puts in its
  digits. A STRING, UNSTRING or INSPECT, or a reference-modified receiver, puts characters in at a position the lint does not
  follow: then every character the key receives must be of one class. A key the program puts nothing in gives no evidence and is
  refused (the empty `all()` the review found). The review's three programs are each refused now (its `start_cross.py`), and the
  self-test `case_start_by_ordering_relation_reads_the_files_collating_sequence` carries them, a record literal cut at the key, a
  WRITE FROM, a second file ASSIGNed to the same name and a STRING. Sweep (`generate.py --check`): 21 refusals in 11 tests
  without the value rule, none with it. The START refusal now says why in its own words (the file's collating sequence), not the
  program collating sequence's.
- **R1-2, section 3.3 stated two rules. Decision:** the 1985 standard orders no native character, and section 3.3 still says so,
  as the standard's fact. The convention is now one rule: where a program can fix the sequence a test reads, the portable test
  fixes it (a STANDARD-1 alphabet); where no program sequence reaches (a CLASS clause's THRU range, §1985:VI.4.5.4 GR10, and a
  START's "collating sequence of the file", §1985:IX.4.7.4 GR4) a portable test relies only on what ASCII and EBCDIC share:
  the digits ascend side by side, each case's letters ascend in three runs (A to I, J to R, S to Z), the space sorts below them.
  Why: those two are the native sets implementors ship, and the strict reading (end characters only, no ordering START on a
  nonnumeric key) would leave 11 indexed-file tests with no portable form at 1985, which has no file COLLATING SEQUENCE phrase.
  The CLASS arm's run table is renamed `_CONTIGUOUS_IN_ASCII_AND_EBCDIC` and the order check `_orders_alike_in_ascii_and_ebcdic`,
  so neither claims every set the standard allows. The addendum `2026-12-10-leftovers-landed.md` and the DEVLOG entry no longer
  say the convention left the doc. The PB6904 decision R1-4 (`kb/Work/PB6904/2026-12-08-decisions.md`) stands for every read a
  program can fix; this narrows it for those two reads only.
- **R1-3, two citations.** `initialization_issues` now quotes §1985:VI.5.2.4 p1 ("The initial value of any index data item or any
  data item not associated with a VALUE clause is undefined"), in its docstring, its refusal text, section 3.3, the addendum and
  the DEVLOG; `_start_reads` cites the fixed file attributes as §1985:III.2 p110. Both checked with `cite.py --check`: OK.
