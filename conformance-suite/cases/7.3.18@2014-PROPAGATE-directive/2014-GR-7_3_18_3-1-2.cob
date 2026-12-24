      *>--- conformance-case
      *> id: 2014-GR-7_3_18_3-1-2
      *> rules: [2014-GR-7.3.18.3-1, 2014-GR-7.3.18.3-3,
      *>    GR-7.3.21.4-1, GR-7.3.21.4-3, 2002-GR-7.2.17.3-1,
      *>    2002-GR-7.2.17.3-3, FMT-7.3.21.2, 2002-FMT-7.2.17.1,
      *>    2014-FMT-7.3.18.1]
      *> accept: {from: 2002}
      *> requires: [A.4.12]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> The same rules at the other editions: 2002 7.2.17.3, 2023
      *> 7.3.21.4.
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
