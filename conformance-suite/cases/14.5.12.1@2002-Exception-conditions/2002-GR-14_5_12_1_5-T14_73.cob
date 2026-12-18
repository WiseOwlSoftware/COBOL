      *>--- conformance-case
      *> id: 2002-GR-14_5_12_1_5-T14_73
      *> rules: [2002-GR-14.5.12.1.5-T14.73]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.5.12.1.5 Table 14 row 73 (Exception conditions). An
      *> output test: the program must translate and run at 2002 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the confirmation pass's redraft (WEAK
      *> original) by scripts/spec/place_witnesses.py (kb/Work PB4995).
       >>TURN EC-RANGE-INDEX CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RNGIDX.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T.
          05 E PIC X OCCURS 3 TIMES INDEXED BY IX.
       PROCEDURE DIVISION.
       DECLARATIVES.
       RNG-ERR SECTION.
           USE AFTER EXCEPTION CONDITION EC-RANGE-INDEX.
       RNG-ERR-PARA.
           DISPLAY "EC-RANGE-INDEX"
           STOP RUN.
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-PARA.
           MOVE "ABC" TO T
           SET IX TO 3
           DISPLAY E (IX)
           SET IX DOWN BY 5
           DISPLAY "NOT RAISED"
           STOP RUN.
