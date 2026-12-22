      *>--- conformance-case
      *> id: 2014-GR-7_3_18_3-1-2
      *> rules: [2014-GR-7.3.18.3-1, 2014-GR-7.3.18.3-3]
      *> accept: [2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:7.3.18.3 GR1; §2014:7.3.18.3 GR3 (PROPAGATE directive).
      *> An output test: the program must translate and run at 2014 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by inventory-2014 r5 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       >>TURN EC-BOUND-SUBSCRIPT CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PRGM.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D1 SECTION.
           USE AFTER EXCEPTION CONDITION EC-BOUND-SUBSCRIPT.
           DISPLAY "M CAUGHT".
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN SECTION.
           CALL "PRGB".
           DISPLAY "M AFTER B".
           CALL "PRGD".
           DISPLAY "M AFTER D".
           CALL "PRGC".
           DISPLAY "M AFTER C".
           STOP RUN.
       END PROGRAM PRGM.
       >>PROPAGATE
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PRGB.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T.
          05 E PIC X OCCURS 3.
       01 I PIC 99 VALUE 7.
       PROCEDURE DIVISION.
           MOVE "1" TO E(I).
           DISPLAY "PRGB CONTINUED".
           GOBACK.
       END PROGRAM PRGB.
       >>PROPAGATE OFF
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PRGC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T.
          05 E PIC X OCCURS 3.
       01 I PIC 99 VALUE 7.
       PROCEDURE DIVISION.
           MOVE "1" TO E(I).
           DISPLAY "PRGC CONTINUED".
           GOBACK.
       END PROGRAM PRGC.
       >>PROPAGATE ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PRGD.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T.
          05 E PIC X OCCURS 3.
       01 I PIC 99 VALUE 7.
       PROCEDURE DIVISION.
           MOVE "1" TO E(I).
           DISPLAY "PRGD CONTINUED".
           GOBACK.
       END PROGRAM PRGD.
