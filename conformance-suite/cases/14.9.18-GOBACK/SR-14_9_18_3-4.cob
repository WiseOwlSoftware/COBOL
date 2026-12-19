      *>--- conformance-case
      *> id: SR-14_9_18_3-4
      *> rules: [SR-14.9.18.3-4]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:14.9.18.3 SR4 (GOBACK statement). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       CLASS-ID. MYEXC INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       END CLASS MYEXC.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINPROG.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS MYEXC.
       PROCEDURE DIVISION.
       DECLARATIVES.
       EXC-HANDLER SECTION.
           USE AFTER EXCEPTION OBJECT MYEXC.
       EXC-PARA.
           DISPLAY "CAUGHT"
           STOP RUN.
       END DECLARATIVES.
       MAIN-SECTION SECTION.
       MAIN-PARA.
           CALL "RAISER"
           DISPLAY "NOT CAUGHT"
           STOP RUN.
       END PROGRAM MAINPROG.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. RAISER.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS MYEXC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-EXC USAGE OBJECT REFERENCE MYEXC.
       PROCEDURE DIVISION RAISING MYEXC.
       MAIN-PARA.
           INVOKE MYEXC "NEW" RETURNING WS-EXC
           DISPLAY "BEFORE"
           GOBACK RAISING WS-EXC.
       END PROGRAM RAISER.
