      *>--- conformance-case
      *> id: 2002-GR-8_4_5-p6
      *> rules: [2002-GR-8.4.5-p6]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.4.5 p6 (References). An output test: the program must
      *> translate and run at 2002 and DISPLAY exactly the lines its
      *> .out holds, the outcome the rule requires. Placed from the
      *> confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OUTERP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC X(5) GLOBAL VALUE "OUTER".
       01 Y PIC X(4) GLOBAL VALUE "OUTY".
       PROCEDURE DIVISION.
           CALL "INNERP"
           DISPLAY Y
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INNERP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 Y PIC X(4) VALUE "INNY".
       PROCEDURE DIVISION.
           DISPLAY X
           DISPLAY Y
           GOBACK.
       END PROGRAM INNERP.
       END PROGRAM OUTERP.
