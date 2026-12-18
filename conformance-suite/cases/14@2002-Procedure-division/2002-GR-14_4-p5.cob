      *>--- conformance-case
      *> id: 2002-GR-14_4-p5
      *> rules: [2002-GR-14.4-p5]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.4 p5 (Procedure division). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CONDST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9 VALUE 1.
       PROCEDURE DIVISION.
           ADD 1 TO N ON SIZE ERROR DISPLAY "SE1"
           END-ADD
           DISPLAY "AFTER1".
           ADD 1 TO N ON SIZE ERROR DISPLAY "SE2"
               DISPLAY "IN PHRASE".
           DISPLAY "N=" N.
           STOP RUN.
