      *>--- conformance-case
      *> id: GR-14_6_13_1_5-L2_1
      *> rules: [GR-14.6.13.1.5-L2.1]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:14.6.13.1.5 GRL2.1 (Exception conditions). An output
      *> test: the program must translate and run at 2023 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by the 2023 hand audit of
      *> the API drafts (corrected against the 2023 text,
      *> §2023:14.9.18.4 GR3) by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINPGM.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS EXCCLS.
       PROCEDURE DIVISION.
       DECLARATIVES.
       EXC-HANDLER SECTION.
           USE AFTER EXCEPTION OBJECT EXCCLS.
       EXC-PARA.
           DISPLAY "CAUGHT EXCCLS"
           STOP RUN.
       END DECLARATIVES.
       MAIN-SECTION SECTION.
       MAIN-PARA.
           CALL "RAISER"
           DISPLAY "AFTER CALL"
           STOP RUN.
       END PROGRAM MAINPGM.

       IDENTIFICATION DIVISION.
       CLASS-ID. EXCCLS INHERITS BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       END CLASS EXCCLS.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. RAISER.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS EXCCLS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-OBJ USAGE OBJECT REFERENCE EXCCLS.
       PROCEDURE DIVISION RAISING EXCCLS.
       RAISER-PARA.
           INVOKE EXCCLS "NEW" RETURNING WS-OBJ
           DISPLAY "RAISING"
           GOBACK RAISING WS-OBJ.
       END PROGRAM RAISER.
