      *>--- conformance-case
      *> id: GR-11_4_4-1
      *> rules: [GR-11.4.4-1]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:11.4.4 GR1 (FACTORY paragraph). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       INTERFACE-ID. I1.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. GETVAL.
       DATA DIVISION.
       LINKAGE SECTION.
       01 V PIC 9(3).
       PROCEDURE DIVISION RETURNING V.
       END METHOD GETVAL.
       END INTERFACE I1.

       IDENTIFICATION DIVISION.
       CLASS-ID. C1.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           INTERFACE I1.
       IDENTIFICATION DIVISION.
       FACTORY.
           IMPLEMENTS I1.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. GETVAL.
       DATA DIVISION.
       LINKAGE SECTION.
       01 V PIC 9(3).
       PROCEDURE DIVISION RETURNING V.
           MOVE 42 TO V
           GOBACK.
       END METHOD GETVAL.
       IDENTIFICATION DIVISION.
       METHOD-ID. GETSELF.
       DATA DIVISION.
       LINKAGE SECTION.
       01 R USAGE OBJECT REFERENCE I1.
       PROCEDURE DIVISION RETURNING R.
           SET R TO SELF
           GOBACK.
       END METHOD GETSELF.
       END FACTORY.
       END CLASS C1.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINPROG.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS C1
           INTERFACE I1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 REF USAGE OBJECT REFERENCE I1.
       01 N PIC 9(3).
       PROCEDURE DIVISION.
           INVOKE C1 "GETSELF" RETURNING REF
           INVOKE REF "GETVAL" RETURNING N
           DISPLAY N
           DISPLAY "FACTORY IMPLEMENTS I1"
           STOP RUN.
       END PROGRAM MAINPROG.
