      *>--- conformance-case
      *> id: 2002-GR-14_8_45_3-13
      *> rules: [2002-GR-14.8.45.3-13]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.45.3 GR13 (USE statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       CLASS-ID. EXC INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       END CLASS EXC.
       IDENTIFICATION DIVISION.
       CLASS-ID. SUBEXC INHERITS FROM EXC.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS EXC.
       END CLASS SUBEXC.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. TESTP.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS EXC
           CLASS SUBEXC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 OBJ USAGE OBJECT REFERENCE SUBEXC.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D1 SECTION.
           USE AFTER EXCEPTION OBJECT EXC.
       D1-P.
           DISPLAY "SUPER"
           STOP RUN.
       D2 SECTION.
           USE AFTER EXCEPTION OBJECT SUBEXC.
       D2-P.
           DISPLAY "SUB"
           STOP RUN.
       END DECLARATIVES.
       MAIN SECTION.
       P0.
           INVOKE SUBEXC "NEW" RETURNING OBJ
           RAISE OBJ
           DISPLAY "NOT HANDLED"
           STOP RUN.
       END PROGRAM TESTP.
