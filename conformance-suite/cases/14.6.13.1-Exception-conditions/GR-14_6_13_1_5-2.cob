      *>--- conformance-case
      *> id: GR-14_6_13_1_5-2
      *> rules: [GR-14.6.13.1.5-2, GR-14.6.13.1.1-p10,
      *>    GR-14.6.13.1.1-p1, 2014-GR-14.6.12.1-p9,
      *>    2014-GR-14.6.12.1.4-p2, GR-14.6.13.1.5-p2]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> §2023:14.6.13.1.5 GR2 (Exception conditions). An output test:
      *> the program must translate and run at 2023 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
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
       PROGRAM-ID. TESTPRG.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS MYEXC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 EXC-OBJ USAGE OBJECT REFERENCE MYEXC.
       PROCEDURE DIVISION.
       DECLARATIVES.
       EXC-HANDLER SECTION.
           USE AFTER EXCEPTION OBJECT MYEXC.
       EXC-PARA.
           DISPLAY "DECLARATIVE".
       END DECLARATIVES.
       MAIN-LOGIC SECTION.
       MAIN-PARA.
           DISPLAY "BEFORE"
           INVOKE MYEXC "New" RETURNING EXC-OBJ
           RAISE EXC-OBJ
           DISPLAY "AFTER"
           STOP RUN.
       END PROGRAM TESTPRG.
