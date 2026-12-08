## Entry 4469 — 2026-12-06 23:39 PST — The five 1985 WRITE and REWRITE record-name reads, re-read after PB6752

PB6752 (PR #2490, 7dc0bab046) fixed the crash of a contained program's WRITE or REWRITE of a container's GLOBAL record
under a non-GLOBAL FD with FILE STATUS. The five code reads left PARTIAL on it (1985-SR-VII.4.5.3-2, VII.4.7.3-2,
VIII.4.6.3-2, VIII.4.9.3-2, IX.4.9.3-2: the record-name rule, SR2, of REWRITE and WRITE on sequential, relative and
indexed files) were owed a re-read once it landed (`code_reads.py plan --edition 1985`: 5 owed, "fixed: PB6752 has
landed since the read").

One reader and one refuter (Opus, workflow wf_23da899f-c13) read them fresh at main 7dc0bab046 with a compiler built
from that tree. The reader probed every organization and access mode, qualified and unqualified names, refusals of
non-record operands, and the contained-program case at 85 and 2023; the refuter ran 13 more probes (a grandchild
program, an EXTERNAL indexed file, a contained program's same-named FD record hiding the container's, a sibling's
GLOBAL record, records sharing one area). All five read CONFORMS and all five were upheld. `code_reads.py import
--edition 1985 --replace` stored them: 5 confirmed, 0 contradicted; `plan` now owes 0 re-reads.

Filed PB6854: PB6752's goldens never show a contained statement's non-zero status reaching the container, and no test
fails if its non-global record-roots line is removed (the train review's leads R1-1, R1-2).

