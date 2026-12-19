      *>--- conformance-case
      *> id: SR-11_6_3-4
      *> rules: [SR-11.6.3-4]
      *> accept: {from: 2023}
      *> requires: [A.4.10]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:11.6.3 SR4 (INTERFACE-ID paragraph). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       INTERFACE-ID. ITEMIF USING ELEMCLS.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS ELEMCLS.
       PROCEDURE DIVISION.
       END INTERFACE ITEMIF.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINPG.
       PROCEDURE DIVISION.
           DISPLAY "PARAMETER OK"
           STOP RUN.
       END PROGRAM MAINPG.
