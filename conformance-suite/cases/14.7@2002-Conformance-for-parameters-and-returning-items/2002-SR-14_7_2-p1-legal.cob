      *>--- conformance-case
      *> id: 2002-SR-14_7_2-p1-legal
      *> rules: [2002-SR-14.7.2-p1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.7.2 p1 (Conformance for parameters and returning
      *> items). An output test: the program must translate and run at
      *> 2002 and DISPLAY exactly the lines its .out holds, the outcome
      *> the rule requires. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-R PIC 9(4) VALUE 0.
       01 WS-C PIC 9(4) VALUE 0.
       PROCEDURE DIVISION.
           CALL "SUBR" RETURNING WS-R
           DISPLAY WS-R
           CALL "SUBN" USING WS-C
           DISPLAY WS-C
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBR.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LS-R PIC 9(4).
       PROCEDURE DIVISION RETURNING LS-R.
           MOVE 42 TO LS-R
           GOBACK.
       END PROGRAM SUBR.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBN.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LS-C PIC 9(4).
       PROCEDURE DIVISION USING LS-C.
           MOVE 7 TO LS-C
           GOBACK.
       END PROGRAM SUBN.
       END PROGRAM MAINP.
