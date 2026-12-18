      *>--- conformance-case
      *> id: 2002-SR-6_1_2_1-3
      *> rules: [2002-SR-6.1.2.1-3]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:6.1.2.1 SR3 (Floating indicators). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FLTIND.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "ONE" *> DISPLAY "TWO"
           DISPLAY "THREE" *>DISPLAY "FOUR"
           STOP RUN.
