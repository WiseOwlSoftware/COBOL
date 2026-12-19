      *>--- conformance-case
      *> id: SR-7_3_3-2
      *> rules: [SR-7.3.3-2]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:7.3.3 SR2 (Compiler directives). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DIRPOS.
          >>DEFINE CVAR AS 1
       PROCEDURE DIVISION.
       MAIN-PARA.
            >>IF CVAR = 1
           DISPLAY "DEFINED ONE"
            >>ELSE
           DISPLAY "OTHER VALUE"
            >>END-IF
           DISPLAY "DONE"
           STOP RUN.
