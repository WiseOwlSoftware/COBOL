      *>--- conformance-case
      *> id: 2002-SR-12_2_2-3-legal
      *> rules: [2002-SR-12.2.2-3]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:12.2.2 SR3 (Configuration section). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       CLASS-ID. CFGCLS.
       FACTORY.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. SAYHI.
       PROCEDURE DIVISION.
           DISPLAY "FACTORY OK".
       END METHOD SAYHI.
       END FACTORY.
       END CLASS CFGCLS.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CFGMAIN.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS CFGCLS.
       PROCEDURE DIVISION.
           INVOKE CFGCLS "SAYHI"
           DISPLAY "MAIN OK"
           STOP RUN.
       END PROGRAM CFGMAIN.
