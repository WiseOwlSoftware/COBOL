      *>--- conformance-case
      *> id: 2002-GR-8_5_2-p1
      *> rules: [2002-GR-8.5.2-p1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.5.2 p1 (Data description and representation). An output
      *> test: the program must translate and run at 2002 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by the review pass of the
      *> suite-2002 stage 1 (kb/Work PB7257), its verdict on the earlier
      *> test WRONG: Each data item and each literal has a class and a
      *> category. The program DISPLAYs WS-N, an unedited numeric item,
      *> which the suite's portability rules forbid; by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CLSCAT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-NUM   PIC 9(3) VALUE 123.
       01 WS-AN    PIC X(3) VALUE "12A".
       01 WS-X     PIC X(3) VALUE SPACES.
       01 WS-N     PIC 9(3) VALUE ZERO.
       01 WS-E     PIC ZZ9.
       PROCEDURE DIVISION.
           IF WS-NUM IS NUMERIC
               DISPLAY "NUM NUMERIC"
           ELSE
               DISPLAY "NUM NOT NUMERIC"
           END-IF
           IF WS-AN IS NUMERIC
               DISPLAY "AN NUMERIC"
           ELSE
               DISPLAY "AN NOT NUMERIC"
           END-IF
           MOVE 7 TO WS-X
           DISPLAY "[" WS-X "]"
           MOVE "7" TO WS-N
           MOVE WS-N TO WS-E
           DISPLAY "[" WS-E "]"
           STOP RUN.
