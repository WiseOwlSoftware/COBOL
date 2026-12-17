      *>--- conformance-case
      *> id: 2002-SR-7_2_5-p1
      *> rules: [2002-SR-7.2.5-p1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:7.2.5 p1 (Compiler directives). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CTAEXPR.
       >>DEFINE CTA-VAL AS 2 + 3 * 4
       PROCEDURE DIVISION.
       >>IF CTA-VAL = 14
           DISPLAY "FOURTEEN"
       >>ELSE
           DISPLAY "OTHER"
       >>END-IF
           STOP RUN.
