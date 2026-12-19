      *>--- conformance-case
      *> id: SR-7_3_12_3-1
      *> rules: [SR-7.3.12.3-1]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:7.3.12.3 SR1 (DISPLAY directive). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. DSPDIR.
000300 PROCEDURE DIVISION.
000400 MAIN-PARA.
000500     DISPLAY "BEFORE"
000600 >>DISPLAY "COMPILING DSPDIR"
000700     DISPLAY "AFTER"
000800     DISPLAY "END"
000900     STOP RUN.
