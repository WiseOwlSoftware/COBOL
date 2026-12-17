      *>--- conformance-case
      *> id: 2002-GR-14_8_27_3-10
      *> rules: [2002-GR-14.8.27.3-10]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.27.3 GR10 (PERFORM statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PRNG.
       PROCEDURE DIVISION.
       MAIN-PARA.
           PERFORM P1 THRU P2
           DISPLAY "BACK"
           STOP RUN.
       P1.
           DISPLAY "P1"
           GO TO P3.
       P2.
           DISPLAY "P2".
       P3.
           DISPLAY "P3"
           GO TO P2.
