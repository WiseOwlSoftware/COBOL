# PB6672: the reads its second half moves are current at ecf7017326 (2026-12-03, account 2's operator; kb/Work PB6745)

`code_reads.py resite` refused to move 1985-GR-XIII.3.12.4-1, 1985-GR-XIII.3.19.4-5 and 1985-SR-VII.2.5.3-2. Their
pinned member text no longer matched the tree. The three rules were re-read fresh at main ecf7017326, by a reader and a
refuter (workflow wf_b57c85e4-e06, work dir `E:/COBOL-coord/scratch/reread-1985-pb6745`), and all three CONFORM:

- **XIII.3.12.4-1, XIII.3.19.4-5:** CONFORMS, upheld by the refuter.
- **VII.2.5.3-2:** CONFORMS. The refuter called it DOUBTFUL on which size measure "two-character" uses. That is decided
  in docs/conformance/3/D-85-FILE-STATUS-SIZE.md, where GnuCOBOL -std=cobol85 agrees with this compiler.

Each read is now pinned to today's member text, so the reporter move can re-site them with `resite`, and no further read
is owed for the move. A side finding is filed as kb/Work PB6746: the USE BEFORE REPORTING refusal cites §2023 at
`--std 85`.
