      *>--- conformance-case
      *> id: SR-13_18_22_3-3
      *> rules: [SR-13.18.22.3-3, 2014-FMT-13.16.1,
      *>    2014-SR-13.18.22.2-3]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> §2023:13.18.22.3 SR3 (EXTERNAL clause). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EXTPROG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  EXT-ITEM PIC X(5) IS EXTERNAL AS "SHAREDITEM".
       PROCEDURE DIVISION.
           MOVE "HELLO" TO EXT-ITEM
           DISPLAY EXT-ITEM
           CALL "SUBPROG"
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBPROG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  OTHER-NAME PIC X(5) IS EXTERNAL AS "SHAREDITEM".
       PROCEDURE DIVISION.
           DISPLAY OTHER-NAME
           GOBACK.
       END PROGRAM SUBPROG.
       END PROGRAM EXTPROG.
