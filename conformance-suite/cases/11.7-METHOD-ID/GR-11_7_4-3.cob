      *>--- conformance-case
      *> id: GR-11_7_4-3
      *> rules: [GR-11.7.4-3]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:11.7.4 GR3 (METHOD-ID paragraph). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       CLASS-ID. ACLS.
       IDENTIFICATION DIVISION.
       FACTORY.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. GREET IS FINAL.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LS-TAG PIC X(4).
       PROCEDURE DIVISION USING LS-TAG.
           DISPLAY "FINAL GREET " LS-TAG
           GOBACK.
       END METHOD GREET.
       END FACTORY.
       END CLASS ACLS.
       IDENTIFICATION DIVISION.
       CLASS-ID. BCLS INHERITS ACLS.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS ACLS.
       END CLASS BCLS.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FINALTST.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS ACLS
           CLASS BCLS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-TAG PIC X(4).
       PROCEDURE DIVISION.
           MOVE "BASE" TO WS-TAG
           INVOKE ACLS "GREET" USING WS-TAG
           MOVE "SUB" TO WS-TAG
           INVOKE BCLS "GREET" USING WS-TAG
           STOP RUN.
       END PROGRAM FINALTST.
