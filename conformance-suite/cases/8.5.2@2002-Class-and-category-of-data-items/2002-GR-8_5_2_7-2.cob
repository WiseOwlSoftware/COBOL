      *>--- conformance-case
      *> id: 2002-GR-8_5_2_7-2
      *> rules: [2002-GR-8.5.2.7-2]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.5.2.7 GR2 (Class and category of data items and
      *> literals). An output test: the program must translate and run
      *> at 2002 and DISPLAY exactly the lines its .out holds, the
      *> outcome the rule requires. Placed from written and run by the
      *> review pass of the suite-2002 stage 1 (kb/Work PB7257), its
      *> verdict on the earlier test WRONG: The suite's portability
      *> rules forbid DISPLAY of an unedited numeric item. Line 9
      *> DISPLAYs WS-LEN PIC 9(4), whose device form is the
      *> implementor's (14.9.11.4 GR1); by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NATVAL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-N VALUE N"AB".
       01  WS-LEN PIC Z(3)9.
       PROCEDURE DIVISION.
           MOVE FUNCTION LENGTH(WS-N) TO WS-LEN
           DISPLAY WS-LEN
           IF WS-N = N"AB"
               DISPLAY "EQUAL"
           ELSE
               DISPLAY "NOT EQUAL"
           END-IF
           MOVE N"XYZ" TO WS-N
           IF WS-N = N"XY"
               DISPLAY "TRUNCATED"
           ELSE
               DISPLAY "NOT TRUNCATED"
           END-IF
           STOP RUN.
