      *>--- conformance-case
      *> id: SR-12_3_7_3-2
      *> rules: [SR-12.3.7.3-2]
      *> accept: {from: 2023}
      *> requires: [A.4.2]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:12.3.7.3 SR2 (SPECIAL-NAMES paragraph). An output test:
      *> the program must translate and run at 2023 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> Corrected by hand: the CURSOR and CRT STATUS clauses belong to
      *> the optional screen handling module (Annex A.4.2), so the test
      *> requires it: a compiler that does not claim the module is NOT
      *> APPLICABLE.
       IDENTIFICATION DIVISION.
       CLASS-ID. GREETER.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
       IDENTIFICATION DIVISION.
       FACTORY.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           CURSOR IS WS-CURSOR
           CRT STATUS IS WS-CRT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-CURSOR PIC 9(4) VALUE 0101.
       01 WS-CRT    PIC 9(4) VALUE 0.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. SAYHELLO AS "SayHello".
       PROCEDURE DIVISION.
           DISPLAY "HELLO FROM FACTORY"
           EXIT METHOD.
       END METHOD SAYHELLO.
       END FACTORY.
       END CLASS GREETER.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINPROG.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS GREETER.
       PROCEDURE DIVISION.
           INVOKE GREETER "SayHello"
           DISPLAY "DONE"
           STOP RUN.
       END PROGRAM MAINPROG.
