      *>--- conformance-case
      *> id: SR-14_9_49_3-16
      *> rules: [SR-14.9.49.3-16]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:14.9.49.3 SR16 (USE statement). An output test: the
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
       PROGRAM-ID. USEOBJ.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS MYEXC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 EXC-REF USAGE OBJECT REFERENCE MYEXC.
       PROCEDURE DIVISION.
       DECLARATIVES.
       EXC-SEC SECTION.
           USE AFTER EXCEPTION OBJECT MYEXC.
       EXC-PARA.
           DISPLAY "CAUGHT"
           STOP RUN.
       END DECLARATIVES.
       MAIN-SEC SECTION.
       MAIN-PARA.
           INVOKE MYEXC "NEW" RETURNING EXC-REF
           DISPLAY "BEFORE"
           RAISE EXC-REF
           DISPLAY "NOT CAUGHT"
           STOP RUN.
       END PROGRAM USEOBJ.
