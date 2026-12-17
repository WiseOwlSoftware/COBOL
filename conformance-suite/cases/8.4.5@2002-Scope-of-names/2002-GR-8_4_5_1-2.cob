      *>--- conformance-case
      *> id: 2002-GR-8_4_5_1-2
      *> rules: [2002-GR-8.4.5.1-2]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.4.5.1 GR2 (Scope of names). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OUTER1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC X(5) VALUE "OUTER" GLOBAL.
       01 Y PIC X(5) VALUE "OUTRY".
       PROCEDURE DIVISION.
           CALL "INNER1"
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INNER1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 Y PIC X(5) VALUE "INNRY".
       PROCEDURE DIVISION.
           DISPLAY X
           DISPLAY Y
           EXIT PROGRAM.
       END PROGRAM INNER1.
       END PROGRAM OUTER1.
