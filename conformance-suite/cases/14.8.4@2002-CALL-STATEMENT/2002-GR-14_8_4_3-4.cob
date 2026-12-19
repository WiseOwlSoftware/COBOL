      *>--- conformance-case
      *> id: 2002-GR-14_8_4_3-4
      *> rules: [2002-GR-14.8.4.3-4]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.4.3 GR4 (CALL statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINPROG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 RESULT-VAL PIC 9(4) VALUE 0.
       01  RESULT-VAL-E PIC ZZZ9.
       PROCEDURE DIVISION.
           CALL "SUBPROG" RETURNING RESULT-VAL
           MOVE RESULT-VAL TO RESULT-VAL-E
           DISPLAY RESULT-VAL-E
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBPROG.
       DATA DIVISION.
       LINKAGE SECTION.
       01 RET-VAL PIC 9(4).
       PROCEDURE DIVISION RETURNING RET-VAL.
           MOVE 1234 TO RET-VAL
           GOBACK.
       END PROGRAM SUBPROG.
       END PROGRAM MAINPROG.
