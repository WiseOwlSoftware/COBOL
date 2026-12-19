      *>--- conformance-case
      *> id: GR-11_3_4-3
      *> rules: [GR-11.3.4-3]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:11.3.4 GR3 (CLASS-ID paragraph). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       CLASS-ID. FINCLS IS FINAL.
       IDENTIFICATION DIVISION.
       FACTORY.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. GREET.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LS-OUT PIC X(8).
       PROCEDURE DIVISION RETURNING LS-OUT.
           MOVE "FINAL OK" TO LS-OUT.
       END METHOD GREET.
       END FACTORY.
       END CLASS FINCLS.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINPROG.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS FINCLS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-OUT PIC X(8).
       PROCEDURE DIVISION.
           INVOKE FINCLS "GREET" RETURNING WS-OUT
           DISPLAY WS-OUT
           STOP RUN.
       END PROGRAM MAINPROG.
