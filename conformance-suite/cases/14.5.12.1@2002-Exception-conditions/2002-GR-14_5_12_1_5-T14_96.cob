      *>--- conformance-case
      *> id: 2002-GR-14_5_12_1_5-T14_96
      *> rules: [2002-GR-14.5.12.1.5-T14.96]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.5.12.1.5 Table 14 row 96 (Exception conditions). An
      *> output test: the program must translate and run at 2002 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the confirmation pass's redraft (WRONG
      *> original) by scripts/spec/place_witnesses.py (kb/Work PB4995).
       >>TURN EC-SCREEN-LINE-NUMBER CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ECSCRLN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       PROCEDURE DIVISION.
       DECLARATIVES.
       SCR-ERR SECTION.
           USE AFTER EXCEPTION CONDITION EC-SCREEN-LINE-NUMBER.
       SCR-ERR-PARA.
           DISPLAY "DECLARATIVE ENTERED"
           IF FUNCTION EXCEPTION-STATUS = "EC-SCREEN-LINE-NUMBER"
               DISPLAY "STATUS OK"
           ELSE
               DISPLAY "STATUS WRONG"
           END-IF
           STOP RUN.
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-PARA.
           DISPLAY "BEFORE RAISE"
           RAISE EXCEPTION EC-SCREEN-LINE-NUMBER
           DISPLAY "NOT REACHED"
           STOP RUN.
