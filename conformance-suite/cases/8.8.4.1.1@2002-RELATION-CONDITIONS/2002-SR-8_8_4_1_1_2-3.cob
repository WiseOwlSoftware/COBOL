      *>--- conformance-case
      *> id: 2002-SR-8_8_4_1_1_2-3
      *> rules: [2002-SR-8.8.4.1.1.2-3]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.8.4.1.1.2 SR3 (Relation conditions). An output test:
      *> the program must translate and run at 2002 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RELLIT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-NUM   PIC 9(3) VALUE 42.
       01  WS-ALPHA PIC X(5) VALUE "ABC".
       01  WS-NAT   PIC N(3) VALUE N"XYZ".
       PROCEDURE DIVISION.
       MAIN-PARA.
           IF WS-NUM = 42
               DISPLAY "NUM EQ"
           ELSE
               DISPLAY "NUM NE"
           END-IF
           IF WS-NUM > 041
               DISPLAY "NUM GT"
           ELSE
               DISPLAY "NUM NOT GT"
           END-IF
           IF WS-ALPHA = "ABC"
               DISPLAY "ALPHA EQ"
           ELSE
               DISPLAY "ALPHA NE"
           END-IF
           IF WS-ALPHA NOT = "ABCD"
               DISPLAY "ALPHA NE ABCD"
           ELSE
               DISPLAY "ALPHA EQ ABCD"
           END-IF
           IF WS-NAT = N"XYZ"
               DISPLAY "NAT EQ"
           ELSE
               DISPLAY "NAT NE"
           END-IF
           STOP RUN.
