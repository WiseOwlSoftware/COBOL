      *>--- conformance-case
      *> id: SR-8_8_4_4_3-3
      *> rules: [SR-8.8.4.4.3-3]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:8.8.4.4.3 SR3 (Simple class condition). An output test:
      *> the program must translate and run at 2023 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CLSCOND.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-A        PIC X(5) USAGE DISPLAY VALUE "ABCDE".
       01  WS-B        PIC X(3) USAGE DISPLAY VALUE "A1B".
       PROCEDURE DIVISION.
       MAIN-PARA.
           IF WS-A IS ALPHABETIC
               DISPLAY "A-ALPHA-YES"
           ELSE
               DISPLAY "A-ALPHA-NO"
           END-IF
           IF WS-B IS ALPHABETIC
               DISPLAY "B-ALPHA-YES"
           ELSE
               DISPLAY "B-ALPHA-NO"
           END-IF
           IF FUNCTION UPPER-CASE("abc") IS ALPHABETIC-UPPER
               DISPLAY "FN-UPPER-YES"
           ELSE
               DISPLAY "FN-UPPER-NO"
           END-IF
           IF FUNCTION LOWER-CASE("XY Z") IS ALPHABETIC-LOWER
               DISPLAY "FN-LOWER-YES"
           ELSE
               DISPLAY "FN-LOWER-NO"
           END-IF
           STOP RUN.
