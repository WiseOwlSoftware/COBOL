      *>--- conformance-case
      *> id: 2002-GR-8_5_4-5
      *> rules: [2002-GR-8.5.4-5, 2014-GR-8.5.4-p1, 2014-GR-8.5.4-6]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> §2002:8.5.4 GR5 (Data description and representation). An
      *> output test: the program must translate and run at 2002 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by the review pass of the
      *> suite-2002 stage 1 (kb/Work PB7257), its verdict on the earlier
      *> test WRONG: TRIM is not among the 2002 intrinsic function
      *> names; GR5 'An intrinsic function that returns a zero-length
      *> value' must be shown with a 2002 function; by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ZLFUNC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-CNT     PIC 9 VALUE 0.
       01 ZL-GRP.
          05 ZL-CH   PIC X OCCURS 0 TO 5 TIMES DEPENDING ON WS-CNT.
       01 WS-OUT     PIC X(7) VALUE ALL "*".
       PROCEDURE DIVISION.
           IF FUNCTION LENGTH(FUNCTION UPPER-CASE(ZL-GRP)) = 0
               DISPLAY "LEN 0"
           ELSE
               DISPLAY "LEN NOT 0"
           END-IF
           DISPLAY "[" FUNCTION UPPER-CASE(ZL-GRP) "]"
           MOVE SPACES TO WS-OUT
           STRING "A" FUNCTION UPPER-CASE(ZL-GRP) "B"
               DELIMITED BY SIZE INTO WS-OUT
           END-STRING
           DISPLAY "[" WS-OUT "]"
           STOP RUN.
