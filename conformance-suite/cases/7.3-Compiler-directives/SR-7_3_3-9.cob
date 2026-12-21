      *>--- conformance-case
      *> id: SR-7_3_3-9
      *> rules: [SR-7.3.3-9]
      *> accept: {from: 2023}
      *> source-format: fixed
      *>---
      *> §2023:7.3.3 SR9 (Compiler directives). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. IMPTEST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 IMP PIC X(5) VALUE "HELLO".
       01 IMP-COUNT PIC 9 VALUE 3.
       01  IMP-COUNT-E PIC X.
       PROCEDURE DIVISION.
           DISPLAY IMP
           ADD 1 TO IMP-COUNT
           MOVE IMP-COUNT TO IMP-COUNT-E
           DISPLAY IMP-COUNT-E
           STOP RUN.
