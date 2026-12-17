      *>--- conformance-case
      *> id: 2002-GR-14_8_4_3-2
      *> rules: [2002-GR-14.8.4.3-2]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.4.3 GR2 (CALL statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINPROG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC X(5) VALUE "FIRST".
       01 Y PIC X(6) VALUE "SECOND".
       PROCEDURE DIVISION.
           CALL "SUBPROG" USING X Y
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBPROG.
       DATA DIVISION.
       LINKAGE SECTION.
       01 Y PIC X(5).
       01 X PIC X(6).
       PROCEDURE DIVISION USING Y X.
           DISPLAY "Y=" Y
           DISPLAY "X=" X
           EXIT PROGRAM.
       END PROGRAM SUBPROG.
       END PROGRAM MAINPROG.
