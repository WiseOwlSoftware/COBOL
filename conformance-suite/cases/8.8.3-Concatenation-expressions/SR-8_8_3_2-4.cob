      *>--- conformance-case
      *> id: SR-8_8_3_2-4
      *> rules: [SR-8.8.3.2-4]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:8.8.3.2 SR4 (Concatenation expressions). An output test:
      *> the program must translate and run at 2023 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the 2023 hand audit of the WEAK drafts
      *> (checked against the 2023 text, §2023:8.8.3.3 GR2) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CONCATN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-N PIC N(200) VALUE
           N"AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA" &
           N"BBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBB" &
           N"CCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCC" &
           N"DDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDD".
       01 WS-LEN PIC 9(4).
       01  WS-LEN-E PIC ZZZ9.
       PROCEDURE DIVISION.
           MOVE FUNCTION LENGTH(WS-N) TO WS-LEN
           MOVE WS-LEN TO WS-LEN-E
           DISPLAY WS-LEN-E
           IF WS-N(1:50) = ALL N"A" AND WS-N(51:50) = ALL N"B"
              AND WS-N(101:50) = ALL N"C"
              AND WS-N(151:50) = ALL N"D"
               DISPLAY "CONCAT OK"
           ELSE
               DISPLAY "CONCAT BAD"
           END-IF
           STOP RUN.
