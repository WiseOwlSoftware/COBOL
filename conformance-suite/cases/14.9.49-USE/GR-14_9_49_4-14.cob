      *>--- conformance-case
      *> id: GR-14_9_49_4-14
      *> rules: [GR-14.9.49.4-14]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:14.9.49.4 GR14 (USE statement). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINP.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS EXCA
           CLASS EXCB.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 OBJ USAGE OBJECT REFERENCE.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D1 SECTION.
           USE AFTER EXCEPTION OBJECT EXCA.
       D1-P.
           DISPLAY "HANDLED BY EXCA"
           STOP RUN.
       D2 SECTION.
           USE AFTER EXCEPTION OBJECT EXCB.
       D2-P.
           DISPLAY "HANDLED BY EXCB"
           STOP RUN.
       END DECLARATIVES.
       MAIN SECTION.
       M1.
           INVOKE EXCB "NEW" RETURNING OBJ
           DISPLAY "RAISING"
           RAISE OBJ
           DISPLAY "NOT HANDLED"
           STOP RUN.
       END PROGRAM MAINP.
       IDENTIFICATION DIVISION.
       CLASS-ID. EXCA INHERITS BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       END CLASS EXCA.
       IDENTIFICATION DIVISION.
       CLASS-ID. EXCB INHERITS EXCA.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS EXCA.
       END CLASS EXCB.
