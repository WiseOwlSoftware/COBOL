      *>--- conformance-case
      *> id: 2002-GR-14_5_2_1_2_1-L2_4
      *> rules: [2002-GR-14.5.2.1.2.1-L2.4, 2014-GR-14.6.2.1.2.1-L2.4]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> §2002:14.5.2.1.2.1 GRL2.4 (Initial and last-used states of
      *> data). An output test: the program must translate and run at
      *> 2002 and DISPLAY exactly the lines its .out holds, the outcome
      *> the rule requires. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. BASEDNUL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W-AREA PIC X(5) VALUE "HELLO".
       01 B-ITEM PIC X(5) BASED.
       PROCEDURE DIVISION.
           IF ADDRESS OF B-ITEM = NULL
               DISPLAY "NULL"
           ELSE
               DISPLAY "NOT NULL"
           END-IF
           SET ADDRESS OF B-ITEM TO ADDRESS OF W-AREA
           IF ADDRESS OF B-ITEM = NULL
               DISPLAY "STILL NULL"
           ELSE
               DISPLAY B-ITEM
           END-IF
           STOP RUN.
