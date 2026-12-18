      *>--- conformance-case
      *> id: 2002-GR-14_4-p1
      *> rules: [2002-GR-14.4-p1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.4 p1 (Procedure division). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. STMT02.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-N PIC 9(3) VALUE 7.
       PROCEDURE DIVISION.
       MAIN-PARA.
           ADD 3 TO WS-N
           MULTIPLY 2 BY WS-N
           SUBTRACT 5 FROM WS-N
           DISPLAY "N=" WS-N
           INITIALIZE WS-N
           DISPLAY "N=" WS-N
           STOP RUN.
