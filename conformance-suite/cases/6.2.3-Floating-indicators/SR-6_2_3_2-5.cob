      *>--- conformance-case
      *> id: SR-6_2_3_2-5
      *> rules: [SR-6.2.3.2-5]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:6.2.3.2 SR5 (Floating indicators). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the 2023 hand audit of the WEAK drafts
      *> (checked against the 2023 text, §2023:6.2.3.2 SR6) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. FLTIND.
000250 PROCEDURE DIVISION.
000300     DISPLAY "ABC"-
000400         "DEF".
000500     STOP RUN.
