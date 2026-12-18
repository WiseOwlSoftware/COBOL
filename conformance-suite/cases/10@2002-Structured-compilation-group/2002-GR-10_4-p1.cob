      *>--- conformance-case
      *> id: 2002-GR-10_4-p1
      *> rules: [2002-GR-10.4-p1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:10.4 p1 (Structured compilation group). An output test:
      *> the program must translate and run at 2002 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. A.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC X VALUE "A".
       PROCEDURE DIVISION.
           DISPLAY "A1 " X
           CALL "B"
           DISPLAY "A2 " X
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. B.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC X VALUE "B".
       PROCEDURE DIVISION.
           DISPLAY "B1 " X
           CALL "C"
           DISPLAY "B2 " X
           GOBACK.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC X VALUE "C".
       PROCEDURE DIVISION.
           DISPLAY "C1 " X
           GOBACK.
       END PROGRAM C.
       END PROGRAM B.
       END PROGRAM A.
