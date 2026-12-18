      *>--- conformance-case
      *> id: 2002-GR-14_5_12_1_5-T14_18
      *> rules: [2002-GR-14.5.12.1.5-T14.18]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.5.12.1.5 Table 14 row 18 (Exception conditions). An
      *> output test: the program must translate and run at 2002 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the confirmation pass's redraft (WEAK
      *> original) by scripts/spec/place_witnesses.py (kb/Work PB4995).
       >>TURN EC-SIZE EC-FLOW-GLOBAL-GOBACK CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINP.
       PROCEDURE DIVISION.
       DECLARATIVES.
       GLOBAL-ERR SECTION.
           USE GLOBAL AFTER EXCEPTION CONDITION EC-SIZE.
       GE-1.
           DISPLAY "IN GLOBAL DECL"
           GOBACK.
       END DECLARATIVES.
       MAIN-SECT SECTION.
       MAIN-PARA.
           DISPLAY "BEFORE CALL"
           CALL "SUBP"
           DISPLAY "AFTER CALL"
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9 VALUE 9.
       PROCEDURE DIVISION.
       SUB-PARA.
           DISPLAY "IN SUBP"
           ADD 1 TO N
           DISPLAY "NOT REACHED"
           GOBACK.
       END PROGRAM SUBP.
       END PROGRAM MAINP.
