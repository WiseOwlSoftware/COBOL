      *>--- conformance-case
      *> id: 2002-GR-14_5_12_1_5-T14_99
      *> rules: [2002-GR-14.5.12.1.5-T14.99]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.5.12.1.5 Table 14 row 99 (Exception conditions). An
      *> output test: the program must translate and run at 2002 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the confirmation pass's redraft (WEAK
      *> original) by scripts/spec/place_witnesses.py (kb/Work PB4995).
       >>TURN EC-SIZE-ADDRESS CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PTRARIT2.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 TBL VALUE "AAAABBBBCCCC".
          05 T PIC X(4) OCCURS 3 TIMES.
       01 P1 USAGE POINTER.
       01 B PIC X(4) BASED.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D-SEC SECTION.
           USE AFTER EXCEPTION CONDITION EC-SIZE-ADDRESS.
       D-PARA.
           DISPLAY "RAISED".
       END DECLARATIVES.
       MAIN-SEC SECTION.
       MAIN-PARA.
           SET P1 TO ADDRESS OF T(1)
           SET P1 UP BY 4
           SET ADDRESS OF B TO P1
           DISPLAY B
           SET P1 DOWN BY 4
           IF P1 = ADDRESS OF T(1)
               DISPLAY "DOWN OK"
           END-IF
           STOP RUN.
