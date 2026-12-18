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
      *> outcome the rule requires. Placed from the audit's draft,
      *> confirmed by scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NATVAL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-N VALUE N"AB".
       01  WS-LEN PIC 9(4).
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
