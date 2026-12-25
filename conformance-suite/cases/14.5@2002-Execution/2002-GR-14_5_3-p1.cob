      *>--- conformance-case
      *> id: 2002-GR-14_5_3-p1
      *> rules: [2002-GR-14.5.3-p1, 2014-GR-14.6.3-p1,
      *>    2014-GR-14.6.3-p4, 2002-GR-14.5.3-p4]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> §2002:14.5.3 p1 (Execution). An output test: the program must
      *> translate and run at 2002 and DISPLAY exactly the lines its
      *> .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FLOWCTL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-N PIC 9 VALUE 1.
       01  WS-N-E PIC X.
       PROCEDURE DIVISION.
       PARA-1.
           DISPLAY "STEP 1"
           ADD 1 TO WS-N
           MOVE WS-N TO WS-N-E
           DISPLAY "STEP 2 N=" WS-N-E.
       PARA-2.
           DISPLAY "STEP 3"
           GO TO PARA-4.
       PARA-3.
           DISPLAY "SKIPPED".
       PARA-4.
           DISPLAY "STEP 4"
           STOP RUN.
