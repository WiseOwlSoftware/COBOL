      *>--- conformance-case
      *> id: SR-7_3_3-8
      *> rules: [SR-7.3.3-8]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:7.3.3 SR8 (Compiler directives). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DIRANY.
       PROCEDURE DIVISION.
           DISPLAY "START"
       >>DEFINE MYVAR AS 1
       >>IF MYVAR = 1
           DISPLAY "DEFINED"
       >>ELSE
           DISPLAY "NOT DEFINED"
       >>END-IF
           DISPLAY "END"
           STOP RUN.
