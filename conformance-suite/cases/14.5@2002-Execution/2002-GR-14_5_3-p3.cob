      *>--- conformance-case
      *> id: 2002-GR-14_5_3-p3
      *> rules: [2002-GR-14.5.3-p3]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.5.3 p3 (Execution). An output test: the program must
      *> translate and run at 2002 and DISPLAY exactly the lines its
      *> .out holds, the outcome the rule requires. Placed from the
      *> confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. IMPCTL.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "START"
           PERFORM P1
           DISPLAY "BACK".
       P1.
           DISPLAY "IN P1".
       P2.
           DISPLAY "IN P2"
           STOP RUN.
