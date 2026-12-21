      *>--- conformance-case
      *> id: SR-7_3_3-1
      *> rules: [SR-7.3.3-1]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:7.3.3 SR1 (Compiler directives). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the 2023 hand audit of the API drafts
      *> (checked against the 2023 text, §2023:7.3.3 SR1) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       >>DEFINE MYVAL AS 3
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DIRTEST.
       PROCEDURE DIVISION.
       >>IF MYVAL = 3
           DISPLAY "DEFINED 3"
       >>ELSE
           DISPLAY "OTHER"
       >>END-IF
           DISPLAY "DONE"
           STOP RUN.
