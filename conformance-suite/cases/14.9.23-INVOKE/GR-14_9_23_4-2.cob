      *>--- conformance-case
      *> id: GR-14_9_23_4-2
      *> rules: [GR-14.9.23.4-2]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:14.9.23.4 GR2 (INVOKE statement). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the 2023 hand audit of the API drafts
      *> (corrected against the 2023 text, §2023:14.9.23.4 GR2) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       CLASS-ID. GREETER.
       FACTORY.
       PROCEDURE DIVISION.
       METHOD-ID. SAYHI.
       PROCEDURE DIVISION.
           DISPLAY "HI FROM SAYHI"
           GOBACK.
       END METHOD SAYHI.
       METHOD-ID. SAYHO.
       PROCEDURE DIVISION.
           DISPLAY "HO FROM SAYHO"
           GOBACK.
       END METHOD SAYHO.
       END FACTORY.
       END CLASS GREETER.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINP.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS GREETER.
       PROCEDURE DIVISION.
           INVOKE GREETER "SAYHO"
           INVOKE GREETER "SAYHI"
           DISPLAY "DONE"
           STOP RUN.
       END PROGRAM MAINP.
