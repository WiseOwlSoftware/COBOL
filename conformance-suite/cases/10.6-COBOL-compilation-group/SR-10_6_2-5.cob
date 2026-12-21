      *>--- conformance-case
      *> id: SR-10_6_2-5
      *> rules: [SR-10.6.2-5]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:10.6.2 SR5 (COBOL compilation group). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       >>DEFINE MYVAL AS 1
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DIRTEST.
       PROCEDURE DIVISION.
       >>IF MYVAL = 1
           DISPLAY "DEFINED"
       >>ELSE
           DISPLAY "NOT DEFINED"
       >>END-IF
           DISPLAY "END"
           STOP RUN.
