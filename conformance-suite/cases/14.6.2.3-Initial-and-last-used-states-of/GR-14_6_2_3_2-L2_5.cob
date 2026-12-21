      *>--- conformance-case
      *> id: GR-14_6_2_3_2-L2_5
      *> rules: [GR-14.6.2.3.2-L2.5]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:14.6.2.3.2 GRL2.5 (Initial and last-used states of data).
      *> An output test: the program must translate and run at 2023 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. BASEDT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 B-ITEM PIC X(5) BASED.
       01 W-ITEM PIC X(5) VALUE "HELLO".
       PROCEDURE DIVISION.
           IF ADDRESS OF B-ITEM = NULL
               DISPLAY "INITIAL NULL"
           ELSE
               DISPLAY "INITIAL NOT NULL"
           END-IF
           SET ADDRESS OF B-ITEM TO ADDRESS OF W-ITEM
           IF ADDRESS OF B-ITEM = NULL
               DISPLAY "STILL NULL"
           ELSE
               DISPLAY "NOW SET"
           END-IF
           DISPLAY B-ITEM
           STOP RUN.
