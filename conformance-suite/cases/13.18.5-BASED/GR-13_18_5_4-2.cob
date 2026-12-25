      *>--- conformance-case
      *> id: GR-13_18_5_4-2
      *> rules: [GR-13.18.5.4-2, 2014-GR-13.18.5.3-2, GR-8.5.2.6-p1,
      *>    GR-8.6.5-p1, 2014-GR-8.6.4-p1]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> §2023:13.18.5.4 GR2 (BASED clause). An output test: the program
      *> must translate and run at 2023 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. BASEDT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W-ITEM PIC X(5) VALUE "HELLO".
       01 B-ITEM PIC X(5) BASED.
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
               DISPLAY "SET NOT NULL"
           END-IF
           DISPLAY B-ITEM
           STOP RUN.
