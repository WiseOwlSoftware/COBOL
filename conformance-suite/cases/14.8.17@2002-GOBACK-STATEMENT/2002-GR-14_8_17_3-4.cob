      *>--- conformance-case
      *> id: 2002-GR-14_8_17_3-4
      *> rules: [2002-GR-14.8.17.3-4]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.17.3 GR4 (GOBACK statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       CLASS-ID. GBCLS.
       IDENTIFICATION DIVISION.
       FACTORY.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. SHOW.
       PROCEDURE DIVISION.
           DISPLAY "IN METHOD"
           GOBACK
           DISPLAY "AFTER GOBACK".
       END METHOD SHOW.
       END FACTORY.
       END CLASS GBCLS.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. GBTEST.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS GBCLS.
       PROCEDURE DIVISION.
           INVOKE GBCLS "SHOW"
           DISPLAY "BACK IN CALLER"
           STOP RUN.
       END PROGRAM GBTEST.
