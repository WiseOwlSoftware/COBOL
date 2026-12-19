      *>--- conformance-case
      *> id: 2002-RV-15_11-p2-legal
      *> rules: [2002-RV-15.11-p2]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:15.11 p2 (Intrinsic functions). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test WRONG:
      *> Function type is boolean, but the suite forbids DISPLAY of a
      *> boolean item. DISPLAY WS-B and DISPLAY WS-C show boolean data
      *> whose device form the implementor chooses; by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. BOOLFN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-B           PIC 1(4).
       01  WS-C           PIC 1(8).
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE FUNCTION BOOLEAN-OF-INTEGER (5, 4) TO WS-B
           IF WS-B = B"0101"
               DISPLAY "BOOLEAN EQUAL"
           ELSE
               DISPLAY "BOOLEAN NOT EQUAL"
           END-IF
           MOVE FUNCTION BOOLEAN-OF-INTEGER (200, 8) TO WS-C
           IF WS-C = B"11001000"
               DISPLAY "BOOLEAN 8 EQUAL"
           ELSE
               DISPLAY "BOOLEAN 8 NOT EQUAL"
           END-IF
           IF FUNCTION BOOLEAN-OF-INTEGER (3, 2) = B"11"
               DISPLAY "DIRECT EQUAL"
           ELSE
               DISPLAY "DIRECT NOT EQUAL"
           END-IF
           STOP RUN.
