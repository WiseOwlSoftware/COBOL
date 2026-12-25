      *>--- conformance-case
      *> id: 2002-GR-14_5_12_1_5-T14_79
      *> rules: [2002-GR-14.5.12.1.5-T14.79, 2014-GR-14.9.34.3-1,
      *>    2002-GR-14.8.34.3-1]
      *> accept: [2002, 2014]
      *> requires: [A.3-46]
      *> source-format: fixed
      *>---
      *> §2002:14.5.12.1.5 Table 14 row 79 (Exception conditions). An
      *> output test: the program must translate and run at 2002 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the confirmation pass's redraft (WRONG
      *> original) by scripts/spec/place_witnesses.py (kb/Work PB4995).
       >>TURN EC-RANGE-SEARCH-NO-MATCH CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SRCHNM.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 TBL.
          05 ENT PIC X OCCURS 3 TIMES INDEXED BY IX.
       PROCEDURE DIVISION.
       DECLARATIVES.
       NM-HANDLER SECTION.
           USE AFTER EXCEPTION CONDITION EC-RANGE-SEARCH-NO-MATCH.
       NM-PARA.
           DISPLAY "NOMATCH".
       END DECLARATIVES.
       MAIN-LOGIC SECTION.
       MAIN-PARA.
           MOVE "ABC" TO TBL.
           SET IX TO 1.
           SEARCH ENT
               WHEN ENT (IX) = "Z"
                   DISPLAY "FOUND"
           END-SEARCH.
           DISPLAY "CONTINUED".
           STOP RUN.
