      *>--- conformance-case
      *> id: GR-14_9_23_4-3
      *> rules: [GR-14.9.23.4-3]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:14.9.23.4 GR3 (INVOKE statement). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       CLASS-ID. PosCls.
       FACTORY.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. ShowArgs AS "ShowArgs".
       DATA DIVISION.
       LINKAGE SECTION.
       01 P-FIRST  PIC X(5).
       01 P-SECOND PIC X(5).
       PROCEDURE DIVISION USING P-FIRST P-SECOND.
           DISPLAY "FIRST=" P-FIRST
           DISPLAY "SECOND=" P-SECOND
           GOBACK.
       END METHOD ShowArgs.
       END FACTORY.
       END CLASS PosCls.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINPROG.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS PosCls.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 P-FIRST  PIC X(5) VALUE "BBBBB".
       01 P-SECOND PIC X(5) VALUE "AAAAA".
       PROCEDURE DIVISION.
           INVOKE PosCls "ShowArgs" USING P-SECOND P-FIRST
           STOP RUN.
       END PROGRAM MAINPROG.
