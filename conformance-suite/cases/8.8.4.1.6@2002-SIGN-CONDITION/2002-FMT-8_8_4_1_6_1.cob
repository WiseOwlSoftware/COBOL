      *>--- conformance-case
      *> id: 2002-FMT-8_8_4_1_6_1
      *> rules: [2002-FMT-8.8.4.1.6.1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.8.4.1.6.1 (Sign condition). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SIGNTEST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC S9(3) VALUE 5.
       01 B PIC S9(3) VALUE 7.
       PROCEDURE DIVISION.
           IF A - B IS NEGATIVE
               DISPLAY "NEG"
           ELSE
               DISPLAY "NOT NEG"
           END-IF
           IF A + B IS NOT ZERO
               DISPLAY "NONZERO"
           END-IF
           IF A - 5 IS ZERO
               DISPLAY "ZERO"
           END-IF
           IF B * 2 IS POSITIVE
               DISPLAY "POS"
           END-IF
           IF A - B IS NOT POSITIVE
               DISPLAY "NOT POS"
           END-IF
           STOP RUN.
