      *>--- conformance-case
      *> id: SR-7_3_10_3-2
      *> rules: [SR-7.3.10.3-2]
      *> accept: {from: 2023}
      *> requires: [A.3-35]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:7.3.10.3 SR2 (COBOL-WORDS directive). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       >>COBOL-WORDS UNDEFINE "reWrite"
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CWTEST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  REWRITE PIC 9 VALUE 7.
       PROCEDURE DIVISION.
           DISPLAY REWRITE
           ADD 1 TO REWRITE
           DISPLAY REWRITE
           STOP RUN.
