      *>--- conformance-case
      *> id: 2002-SR-10_2-4
      *> rules: [2002-SR-10.2-4]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:10.2 SR4 (Structured compilation group). An output test:
      *> the program must translate and run at 2002 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test WRONG:
      *> Portability rule: never DISPLAY an unedited numeric item. Line
      *> 10 DISPLAYs WS-N (PIC 9); its device form is the implementor's.
      *> Edit it first; by scripts/spec/place_witnesses.py (kb/Work
      *> PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SCG04.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-N PIC 9 VALUE 1.
       01 WS-E PIC Z9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "PROC DIV START".
           ADD 1 TO WS-N.
           MOVE WS-N TO WS-E.
           DISPLAY "N=" WS-E.
           STOP RUN.
       END PROGRAM SCG04.
