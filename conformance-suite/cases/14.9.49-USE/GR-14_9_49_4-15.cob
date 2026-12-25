      *>--- conformance-case
      *> id: GR-14_9_49_4-15
      *> rules: [GR-14.9.49.4-15, GR-8.4.3.6.1-p1,
      *>    2014-GR-14.9.45.3-14, 2014-GR-8.4.2.6-p1]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> §2023:14.9.49.4 GR15 (USE statement). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       CLASS-ID. EXCCLS INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       END CLASS EXCCLS.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINPG.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS EXCCLS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-OBJ USAGE OBJECT REFERENCE EXCCLS.
       PROCEDURE DIVISION.
       DECLARATIVES.
       EXC-HANDLER SECTION.
           USE AFTER EXCEPTION OBJECT EXCCLS.
       EXC-PARA.
           IF EXCEPTION-OBJECT = NULL
               DISPLAY "NULL"
           ELSE
               IF EXCEPTION-OBJECT = WS-OBJ
                   DISPLAY "SAME"
               ELSE
                   DISPLAY "DIFFERENT"
               END-IF
           END-IF
           STOP RUN.
       END DECLARATIVES.
       MAIN-SEC SECTION.
       MAIN-PARA.
           INVOKE EXCCLS "NEW" RETURNING WS-OBJ
           DISPLAY "RAISING"
           RAISE WS-OBJ
           DISPLAY "NOT HANDLED"
           STOP RUN.
       END PROGRAM MAINPG.
