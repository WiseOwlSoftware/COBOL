      *>--- conformance-case
      *> id: 2002-GR-14_5_3-1
      *> rules: [2002-GR-14.5.3-1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.5.3 GR1 (Execution). An output test: the program must
      *> translate and run at 2002 and DISPLAY exactly the lines its
      *> .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. T1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9 VALUE 0.
       01  N-E PIC X.
       PROCEDURE DIVISION.
       MAIN-PARA.
           PERFORM P1 THRU P2 2 TIMES
           DISPLAY "DONE"
           STOP RUN.
       P1.
           ADD 1 TO N
           MOVE N TO N-E
           DISPLAY "P1 " N-E.
       P2.
           MOVE N TO N-E
           DISPLAY "P2 " N-E.
       P3.
           DISPLAY "P3".
