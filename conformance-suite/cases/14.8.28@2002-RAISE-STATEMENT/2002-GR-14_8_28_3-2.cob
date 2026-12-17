      *>--- conformance-case
      *> id: 2002-GR-14_8_28_3-2
      *> rules: [2002-GR-14.8.28.3-2]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.28.3 GR2 (RAISE statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       CLASS-ID. EXC1 INHERITS BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       END OBJECT.
       END CLASS EXC1.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RAISETST.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS EXC1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 OBJ USAGE OBJECT REFERENCE EXC1.
       PROCEDURE DIVISION.
       DECLARATIVES.
       EH SECTION.
           USE AFTER EXCEPTION OBJECT EXC1.
       EH-P.
           IF EXCEPTION-OBJECT = OBJ
               DISPLAY "SAME"
           ELSE
               DISPLAY "DIFF"
           END-IF
           STOP RUN.
       END DECLARATIVES.
       MAIN-SEC SECTION.
       MAIN-P.
           INVOKE EXC1 "NEW" RETURNING OBJ
           RAISE OBJ
           DISPLAY "AFTER"
           STOP RUN.
       END PROGRAM RAISETST.
