      *>--- conformance-case
      *> id: SR-14_9_29_3-2
      *> rules: [SR-14.9.29.3-2]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:14.9.29.3 SR2 (RAISE statement). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       CLASS-ID. EXCOBJ INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       FACTORY.
       END FACTORY.
       OBJECT.
       END OBJECT.
       END CLASS EXCOBJ.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RAISETST.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS EXCOBJ.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 EX-REF USAGE OBJECT REFERENCE EXCOBJ.
       PROCEDURE DIVISION.
       DECLARATIVES.
       EX-HANDLER SECTION.
           USE AFTER EXCEPTION OBJECT EXCOBJ.
       EX-PARA.
           DISPLAY "CAUGHT EXCOBJ"
           STOP RUN.
       END DECLARATIVES.
       MAIN-LOGIC SECTION.
       MAIN-PARA.
           INVOKE EXCOBJ "NEW" RETURNING EX-REF
           DISPLAY "BEFORE RAISE"
           RAISE EX-REF
           DISPLAY "NOT CAUGHT"
           STOP RUN.
       END PROGRAM RAISETST.
