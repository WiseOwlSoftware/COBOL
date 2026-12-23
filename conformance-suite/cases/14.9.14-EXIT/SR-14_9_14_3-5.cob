      *>--- conformance-case
      *> id: SR-14_9_14_3-5
      *> rules: [FMT-14.9.14.2, SR-14.9.14.3-5, 2014-SR-14.9.13.2-5]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> §2023:14.9.14.3 SR5 (EXIT statement). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINPROG.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS MYERR.
       PROCEDURE DIVISION.
       DECLARATIVES.
       ERR-HANDLER SECTION.
           USE AFTER EXCEPTION OBJECT MYERR.
       ERR-PARA.
           DISPLAY "CAUGHT MYERR"
           STOP RUN.
       END DECLARATIVES.
       MAIN-SECT SECTION.
       MAIN-PARA.
           CALL "RAISER"
           DISPLAY "NOT RAISED"
           STOP RUN.
       END PROGRAM MAINPROG.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RAISER.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS MYERR.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 ERR-OBJ USAGE OBJECT REFERENCE MYERR.
       PROCEDURE DIVISION RAISING MYERR.
       RAISE-PARA.
           INVOKE MYERR "NEW" RETURNING ERR-OBJ
           DISPLAY "RAISING"
           EXIT PROGRAM RAISING ERR-OBJ.
       END PROGRAM RAISER.
       IDENTIFICATION DIVISION.
       CLASS-ID. MYERR INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       END CLASS MYERR.
