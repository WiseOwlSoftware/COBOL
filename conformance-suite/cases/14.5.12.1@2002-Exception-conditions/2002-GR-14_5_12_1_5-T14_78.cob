      *>--- conformance-case
      *> id: 2002-GR-14_5_12_1_5-T14_78
      *> rules: [2002-GR-14.5.12.1.5-T14.78]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.5.12.1.5 Table 14 row 78 (Exception conditions). An
      *> output test: the program must translate and run at 2002 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by the review pass of the
      *> suite-2002 stage 1 (kb/Work PB7257), its verdict on the earlier
      *> test WRONG: TRIM is not among the 2002 intrinsic function
      *> names. By SEARCH, an initial index beyond the ODO bound sets
      *> EC-RANGE-SEARCH-INDEX, a non-fatal condition, so AT END runs;
      *> by scripts/spec/place_witnesses.py (kb/Work PB4995).
       >>TURN EC-RANGE-SEARCH-INDEX CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SRCHIDX.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-CNT        PIC 9 VALUE 5.
       01  WS-STAT       PIC X(21) VALUE SPACES.
       01  WS-TAB.
           05  WS-ENT    PIC X OCCURS 1 TO 5 TIMES
                         DEPENDING ON WS-CNT
                         INDEXED BY IX.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE "ABCDE" TO WS-TAB
           SET IX TO 3
           MOVE 2 TO WS-CNT
           SEARCH WS-ENT
               AT END
                   MOVE FUNCTION EXCEPTION-STATUS TO WS-STAT
                   DISPLAY WS-STAT
                   DISPLAY "AT END"
               WHEN WS-ENT (IX) = "C"
                   DISPLAY "FOUND C"
           END-SEARCH
           STOP RUN.
