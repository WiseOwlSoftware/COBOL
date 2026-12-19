      *>--- conformance-case
      *> id: SR-6_2_3_2-3
      *> rules: [SR-6.2.3.2-3]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:6.2.3.2 SR3 (Floating indicators). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the 2023 hand audit of the WEAK drafts
      *> (checked against the 2023 text, §2023:6.2.3.2 SR3) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FLTIND.
       PROCEDURE DIVISION.
           DISPLAY "A" *> DISPLAY "B"
           DISPLAY "C"
           STOP RUN.
