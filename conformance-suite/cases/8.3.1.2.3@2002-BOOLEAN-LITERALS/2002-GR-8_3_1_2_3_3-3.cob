      *>--- conformance-case
      *> id: 2002-GR-8_3_1_2_3_3-3
      *> rules: [2002-GR-8.3.1.2.3.3-3, 2014-GR-8.3.1.2.3.3-3,
      *>    GR-8.3.3.4.4-3]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2002:8.3.1.2.3.3 GR3 (Boolean literals). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test WRONG: Test
      *> DISPLAYs WS-B1 and WS-B2, items of class boolean; the suite
      *> forbids DISPLAYing boolean items. GR3: value is the sequence of
      *> boolean-character-1, checkable by comparison; by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. BOOLLIT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-B1  PIC 1(4) VALUE B"1010".
       01  WS-B2  PIC 1(4) VALUE B"0000".
       01  WS-N   PIC Z9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           IF WS-B1 = B"1010"
               DISPLAY "EQUAL"
           ELSE
               DISPLAY "NOT EQUAL"
           END-IF
           IF WS-B1 = B"0101"
               DISPLAY "REVERSED"
           ELSE
               DISPLAY "IN ORDER"
           END-IF
           MOVE B"0011" TO WS-B2
           IF WS-B2 = B"1100"
               DISPLAY "REVERSED"
           ELSE
               DISPLAY "IN ORDER"
           END-IF
           MOVE FUNCTION INTEGER-OF-BOOLEAN (WS-B1) TO WS-N
           DISPLAY WS-N
           MOVE FUNCTION INTEGER-OF-BOOLEAN (WS-B2) TO WS-N
           DISPLAY WS-N
           STOP RUN.
