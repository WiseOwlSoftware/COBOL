      *>--- conformance-case
      *> id: 2002-GR-14_5_12_1_5-T14_73-2
      *> rules: [2002-GR-14.5.12.1.5-T14.73, 2014-GR-14.6.12.1.5-T14.84,
      *>    2014-GR-13.18.38.3-2]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.5.12.1.5 Table 14 row 73 (Exception conditions). An
      *> output test: the program must translate and run at 2002 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by inventory-2002 w2 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       >>TURN EC-RANGE-INDEX CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RNGIDX.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T.
          05 E PIC X OCCURS 3 TIMES INDEXED BY IX.
       01 BIG PIC 9(18) VALUE 999999999999999999.
       PROCEDURE DIVISION.
       DECLARATIVES.
       RNG-ERR SECTION.
           USE AFTER EXCEPTION CONDITION EC-RANGE-INDEX.
       RNG-ERR-PARA.
           DISPLAY "EC-RANGE-INDEX".
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-PARA.
           MOVE "ABC" TO T.
           SET IX TO 1.
           PERFORM 10 TIMES
              SET IX UP BY BIG
           END-PERFORM.
           DISPLAY "NOT RAISED".
           STOP RUN.
