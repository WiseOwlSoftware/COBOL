      *>--- conformance-case
      *> id: 2002-GR-8_3_1_2_3_3-4
      *> rules: [2002-GR-8.3.1.2.3.3-4]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.3.1.2.3.3 GR4 (Boolean literals). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test WRONG: GR4:
      *> 'A' is B"1010", '5' is B"0101". But DISPLAY B8/B64 shows
      *> boolean items, and IF BX"E7" = B"11100111" relates two
      *> literals; by scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. BXTEST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 B8  PIC 1(8).
       01 B16 PIC 1(16).
       PROCEDURE DIVISION.
           MOVE BX"A5" TO B8
           IF B8 = B"10100101"
               DISPLAY "A5 OK"
           ELSE
               DISPLAY "A5 BAD"
           END-IF
           MOVE BX"E7" TO B8
           IF B8 = B"11100111"
               DISPLAY "E7 OK"
           ELSE
               DISPLAY "E7 BAD"
           END-IF
           MOVE BX"0123" TO B16
           IF B16 = B"0000000100100011"
               DISPLAY "0123 OK"
           ELSE
               DISPLAY "0123 BAD"
           END-IF
           MOVE BX"4567" TO B16
           IF B16 = B"0100010101100111"
               DISPLAY "4567 OK"
           ELSE
               DISPLAY "4567 BAD"
           END-IF
           MOVE BX"89AB" TO B16
           IF B16 = B"1000100110101011"
               DISPLAY "89AB OK"
           ELSE
               DISPLAY "89AB BAD"
           END-IF
           MOVE BX"CDEF" TO B16
           IF B16 = B"1100110111101111"
               DISPLAY "CDEF OK"
           ELSE
               DISPLAY "CDEF BAD"
           END-IF
           STOP RUN.
