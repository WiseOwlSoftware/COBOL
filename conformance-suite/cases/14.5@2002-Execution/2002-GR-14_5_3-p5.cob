      *>--- conformance-case
      *> id: 2002-GR-14_5_3-p5
      *> rules: [2002-GR-14.5.3-p5]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.5.3 p5 (Execution). An output test: the program must
      *> translate and run at 2002 and DISPLAY exactly the lines its
      *> .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EMPTYPAR.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "START".
           PERFORM EMPTY-PARA.
           DISPLAY "AFTER PERFORM".
           GO TO EMPTY-PARA.
       EMPTY-PARA.
       NEXT-PARA.
           DISPLAY "FELL THROUGH".
           STOP RUN.
