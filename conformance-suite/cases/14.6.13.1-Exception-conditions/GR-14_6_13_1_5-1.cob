      *>--- conformance-case
      *> id: GR-14_6_13_1_5-1
      *> rules: [GR-14.6.13.1.5-1, GR-9.3.2-p2, GR-9.3.2-p1,
      *>    GR-8.4.3.6.1-p1, 2014-GR-14.6.12.1.4-1, 2014-GR-8.4.2.6-p1,
      *>    2014-GR-9.3.2-p1, 2014-GR-9.3.2-p2]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> §2023:14.6.13.1.5 GR1 (Exception conditions). An output test:
      *> the program must translate and run at 2023 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       CLASS-ID. MYEXC INHERITS BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       END CLASS MYEXC.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINP.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS MYEXC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-REF   USAGE OBJECT REFERENCE MYEXC.
       01 WS-OTHER USAGE OBJECT REFERENCE MYEXC.
       PROCEDURE DIVISION.
       DECLARATIVES.
       EXC-SEC SECTION.
           USE AFTER EXCEPTION OBJECT MYEXC.
       EXC-PARA.
           IF EXCEPTION-OBJECT = WS-REF
              DISPLAY "SAME"
           ELSE
              DISPLAY "DIFF"
           END-IF
           IF EXCEPTION-OBJECT = WS-OTHER
              DISPLAY "OTHER-SAME"
           ELSE
              DISPLAY "OTHER-DIFF"
           END-IF
           STOP RUN.
       END DECLARATIVES.
       MAIN-SEC SECTION.
       MAIN-PARA.
           INVOKE MYEXC "NEW" RETURNING WS-REF
           INVOKE MYEXC "NEW" RETURNING WS-OTHER
           DISPLAY "BEFORE"
           RAISE WS-REF
           DISPLAY "NOT REACHED"
           STOP RUN.
       END PROGRAM MAINP.
