      *>--- conformance-case
      *> id: 2002-GR-14_3_1-p1
      *> rules: [2002-GR-14.3.1-p1, 2014-GR-14.4.1-p1,
      *>    2014-GR-14.4.2-p1, 2002-GR-14.3.2-p1]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> §2002:14.3.1 p1 (Procedures). An output test: the program must
      *> translate and run at 2002 and DISPLAY exactly the lines its
      *> .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SECTEND.
       PROCEDURE DIVISION.
       MAIN-SECTION SECTION.
       MAIN-PARA.
           PERFORM EMPTY-SEC
           DISPLAY "AFTER EMPTY"
           PERFORM S1
           DISPLAY "DONE"
           STOP RUN.
       EMPTY-SEC SECTION.
       S1 SECTION.
       P1A.
           DISPLAY "P1A".
       P1B.
           DISPLAY "P1B".
       S2 SECTION.
       P2A.
           DISPLAY "P2A".
