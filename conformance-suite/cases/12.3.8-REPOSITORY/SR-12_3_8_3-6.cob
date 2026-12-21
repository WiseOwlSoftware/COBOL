      *>--- conformance-case
      *> id: SR-12_3_8_3-6
      *> rules: [SR-12.3.8.3-6]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:12.3.8.3 SR6 (REPOSITORY paragraph). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      * CLASS GREETER: ITS DEFINITION SUPPLIES THE REPOSITORY INFO
       IDENTIFICATION DIVISION.
       CLASS-ID. GREETER.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
       FACTORY.
       PROCEDURE DIVISION.
       METHOD-ID. SAYHI.
       PROCEDURE DIVISION.
           DISPLAY "HI FROM GREETER".
       END METHOD SAYHI.
       END FACTORY.
       END CLASS GREETER.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINPROG.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS GREETER.
       PROCEDURE DIVISION.
           INVOKE GREETER "SAYHI"
           DISPLAY "DONE"
           STOP RUN.
       END PROGRAM MAINPROG.
