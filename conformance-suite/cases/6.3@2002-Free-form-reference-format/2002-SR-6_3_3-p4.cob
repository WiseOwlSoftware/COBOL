      *>--- conformance-case
      *> id: 2002-SR-6_3_3-p4
      *> rules: [2002-SR-6.3.3-p4]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:6.3.3 p4 (Free-form reference format). An output test:
      *> the program must translate and run at 2002 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
000100 >>SOURCE FORMAT IS FREE
IDENTIFICATION DIVISION.
PROGRAM-ID. CMTFREE.
*> THIS IS A FREE-FORM COMMENT LINE
PROCEDURE DIVISION.
   DISPLAY "OK" *> THIS IS A FREE-FORM INLINE COMMENT
   DISPLAY "DONE"
   STOP RUN.
