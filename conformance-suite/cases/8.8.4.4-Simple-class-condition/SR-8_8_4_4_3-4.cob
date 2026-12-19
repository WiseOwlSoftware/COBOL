      *>--- conformance-case
      *> id: SR-8_8_4_4_3-4
      *> rules: [SR-8.8.4.4.3-4]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:8.8.4.4.3 SR4 (Simple class condition). An output test:
      *> the program must translate and run at 2023 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CLSCOND.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-A        PIC X(5) VALUE "ABC D".
       01  WS-B        PIC X(5) VALUE "AB1CD".
       01  WS-C        PIC X(4) VALUE "ab z".
       01  WS-N        PIC 9(3) VALUE 123.
       PROCEDURE DIVISION.
       MAIN-PARA.
           IF WS-A IS ALPHABETIC
               DISPLAY "A ALPHABETIC"
           ELSE
               DISPLAY "A NOT ALPHABETIC"
           END-IF
           IF WS-A IS ALPHABETIC-UPPER
               DISPLAY "A UPPER"
           ELSE
               DISPLAY "A NOT UPPER"
           END-IF
           IF WS-A IS ALPHABETIC-LOWER
               DISPLAY "A LOWER"
           ELSE
               DISPLAY "A NOT LOWER"
           END-IF
           IF WS-B IS ALPHABETIC
               DISPLAY "B ALPHABETIC"
           ELSE
               DISPLAY "B NOT ALPHABETIC"
           END-IF
           IF WS-C IS ALPHABETIC-LOWER
               DISPLAY "C LOWER"
           ELSE
               DISPLAY "C NOT LOWER"
           END-IF
           IF WS-N IS NUMERIC
               DISPLAY "N NUMERIC"
           ELSE
               DISPLAY "N NOT NUMERIC"
           END-IF
           STOP RUN.
