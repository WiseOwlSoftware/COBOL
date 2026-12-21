      *>--- conformance-case
      *> id: SR-8_8_4_2_3-3
      *> rules: [SR-8.8.4.2.3-3]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:8.8.4.2.3 SR3 (Simple relation conditions). An output
      *> test: the program must translate and run at 2023 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RELLIT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-NUM PIC 9(3) VALUE 123.
       01 WS-ALP PIC X(3) VALUE "ABC".
       01 WS-NAT PIC N(3) VALUE N"XYZ".
       PROCEDURE DIVISION.
           IF WS-NUM = 123
               DISPLAY "NUM EQ"
           ELSE
               DISPLAY "NUM NE"
           END-IF
           IF WS-NUM < 200
               DISPLAY "NUM LT"
           ELSE
               DISPLAY "NUM NOT LT"
           END-IF
           IF WS-ALP = "ABC"
               DISPLAY "ALP EQ"
           ELSE
               DISPLAY "ALP NE"
           END-IF
           IF WS-ALP > "ABB"
               DISPLAY "ALP GT"
           ELSE
               DISPLAY "ALP NOT GT"
           END-IF
           IF WS-NAT = N"XYZ"
               DISPLAY "NAT EQ"
           ELSE
               DISPLAY "NAT NE"
           END-IF
           STOP RUN.
