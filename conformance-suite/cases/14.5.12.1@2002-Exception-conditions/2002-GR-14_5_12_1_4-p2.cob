      *>--- conformance-case
      *> id: 2002-GR-14_5_12_1_4-p2
      *> rules: [2002-GR-14.5.12.1.4-p2]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.5.12.1.4 p2 (Exception conditions). An output test:
      *> the program must translate and run at 2002 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       CLASS-ID. EXCLS INHERITS BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       END OBJECT.
       END CLASS EXCLS.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RAISETST.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS EXCLS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 EXOBJ USAGE OBJECT REFERENCE EXCLS.
       PROCEDURE DIVISION.
       DECLARATIVES.
       EXC-HANDLER SECTION.
           USE AFTER EXCEPTION OBJECT EXCLS.
       EXC-PARA.
           DISPLAY "DECLARATIVE".
       END DECLARATIVES.
       MAIN-LOGIC SECTION.
       MAIN-PARA.
           INVOKE EXCLS "NEW" RETURNING EXOBJ
           DISPLAY "BEFORE"
           RAISE EXOBJ
           DISPLAY "AFTER"
           STOP RUN.
       END PROGRAM RAISETST.
