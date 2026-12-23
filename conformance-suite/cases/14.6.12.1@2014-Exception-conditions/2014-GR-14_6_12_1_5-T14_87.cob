      *>--- conformance-case
      *> id: 2014-GR-14_6_12_1_5-T14_87
      *> rules: [2014-GR-14.6.12.1.5-T14.87]
      *> accept: [2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:14.6.12.1.5 Table 14 row 87 (Exception conditions). An
      *> output test: the program must translate and run at 2014 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by inventory-2014 r32 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       >>TURN EC-RANGE-PERFORM-VARYING CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PVARY2.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 TBL.
          05 ENT PIC X OCCURS 5 TIMES INDEXED BY IX.
       01 V PIC S9 VALUE -1.
       PROCEDURE DIVISION.
       DECLARATIVES.
       ERR SECTION.
           USE AFTER EXCEPTION CONDITION EC-RANGE-PERFORM-VARYING.
       ERR-P.
           DISPLAY "CAUGHT".
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-P.
           PERFORM VARYING IX FROM V BY 1 UNTIL IX > 2
               DISPLAY "BODY"
           END-PERFORM
           DISPLAY "AFTER NEG"
           MOVE 1 TO V
           PERFORM VARYING IX FROM V BY 1 UNTIL IX > 2
               DISPLAY "BODY"
           END-PERFORM
           DISPLAY "DONE"
           STOP RUN.
