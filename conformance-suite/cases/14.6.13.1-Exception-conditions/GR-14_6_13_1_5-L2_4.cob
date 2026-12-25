      *>--- conformance-case
      *> id: GR-14_6_13_1_5-L2_4
      *> rules: [GR-14.6.13.1.5-L2.4, 2014-GR-14.6.12.1.4-L2.4,
      *>    GR-14.6.13.1.6-T13.82]
      *> accept: {from: 2014}
      *> requires: [A.4.12]
      *> source-format: fixed
      *>---
      *> §2023:14.6.13.1.5 GRL2.4 (Exception conditions). An output
      *> test: the program must translate and run at 2023 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by the 2023 hand audit of
      *> the API drafts (corrected against the 2023 text,
      *> §2023:14.6.13.1.5 GRL2.4) by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       >>TURN EC-OO-EXCEPTION CHECKING ON
       IDENTIFICATION DIVISION.
       CLASS-ID. EXCA INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       END CLASS EXCA.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINPROG.
       PROCEDURE DIVISION.
       DECLARATIVES.
       OO-ERR SECTION.
           USE AFTER EXCEPTION CONDITION EC-OO-EXCEPTION.
       OO-ERR-PARA.
           DISPLAY "EC-OO-EXCEPTION"
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN-SEC SECTION.
       MAIN-PARA.
           CALL "SUBPROG"
           DISPLAY "RETURNED"
           STOP RUN.
       END PROGRAM MAINPROG.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBPROG.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS EXCA.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 OBJ USAGE OBJECT REFERENCE EXCA.
       PROCEDURE DIVISION RAISING EXCA.
           INVOKE EXCA "New" RETURNING OBJ
           GOBACK RAISING OBJ.
       END PROGRAM SUBPROG.
