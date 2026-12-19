      *>--- conformance-case
      *> id: SR-11_10_3-5
      *> rules: [SR-11.10.3-5]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:11.10.3 SR5 (PROGRAM-ID paragraph). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OUTER.
       PROCEDURE DIVISION.
           CALL "INNER"
           CALL "INNER"
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INNER IS INITIAL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 CNT PIC 9 VALUE 1.
       01  CNT-E PIC X.
       PROCEDURE DIVISION.
           MOVE CNT TO CNT-E
           DISPLAY CNT-E
           ADD 1 TO CNT
           GOBACK.
       END PROGRAM INNER.
       END PROGRAM OUTER.
