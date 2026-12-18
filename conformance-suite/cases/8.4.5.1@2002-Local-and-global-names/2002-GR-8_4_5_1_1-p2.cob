      *>--- conformance-case
      *> id: 2002-GR-8_4_5_1_1-p2
      *> rules: [2002-GR-8.4.5.1.1-p2]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.4.5.1.1 p2 (Local and global names). An output test:
      *> the program must translate and run at 2002 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OUTERP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-X PIC X(5) GLOBAL VALUE "OUTER".
       PROCEDURE DIVISION.
           CALL "MIDP"
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MIDP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-X PIC X(5) VALUE "MID".
       PROCEDURE DIVISION.
           DISPLAY WS-X
           CALL "INNERP"
           EXIT PROGRAM.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INNERP.
       PROCEDURE DIVISION.
           DISPLAY WS-X
           EXIT PROGRAM.
       END PROGRAM INNERP.
       END PROGRAM MIDP.
       END PROGRAM OUTERP.
