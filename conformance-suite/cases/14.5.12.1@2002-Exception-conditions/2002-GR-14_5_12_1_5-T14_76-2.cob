      *>--- conformance-case
      *> id: 2002-GR-14_5_12_1_5-T14_76-2
      *> rules: [2002-GR-14.5.12.1.5-T14.76, 2014-GR-14.6.12.1.5-T14.87]
      *> accept: [2002, 2014]
      *> requires: [2014-A.3-40, 2014-A.4.11]
      *> source-format: fixed
      *>---
      *> §2002:14.5.12.1.5 Table 14 row 76 (Exception conditions). An
      *> output test: the program must translate and run at 2002 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by inventory-2002 w2 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> EC-RANGE-PERFORM-VARYING (Fatal): an index-name in VARYING
      *> initialised from an identifier that is not positive (14.8.27.3
      *> GR1). RESUME AT NEXT STATEMENT leaves the fatal exception.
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
           DISPLAY "CAUGHT"
           RESUME AT NEXT STATEMENT.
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
