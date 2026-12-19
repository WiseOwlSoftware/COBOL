      *>--- conformance-case
      *> id: 2002-GR-14_1_3-6
      *> rules: [2002-GR-14.1.3-6]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.1.3 GR6 (Procedure division structure). An output
      *> test: the program must translate and run at 2002 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-R PIC 9(4) VALUE 0.
       01  WS-R-E PIC ZZZ9.
       PROCEDURE DIVISION.
           CALL "SUBP" RETURNING WS-R
           MOVE WS-R TO WS-R-E
           DISPLAY WS-R-E
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBP.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LS-R PIC 9(4).
       PROCEDURE DIVISION RETURNING LS-R.
           MOVE 42 TO LS-R
           GOBACK.
       END PROGRAM SUBP.
       END PROGRAM MAINP.
