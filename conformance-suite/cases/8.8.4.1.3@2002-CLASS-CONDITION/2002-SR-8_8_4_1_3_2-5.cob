      *>--- conformance-case
      *> id: 2002-SR-8_8_4_1_3_2-5
      *> rules: [2002-SR-8.8.4.1.3.2-5]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.8.4.1.3.2 SR5 (Class condition). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CLSCOND.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-A PIC X(5) VALUE "ABC D".
       01 WS-B PIC X(5) VALUE "AB1CD".
       01 WS-L PIC X(5) VALUE "abc d".
       PROCEDURE DIVISION.
       MAIN-PARA.
           IF WS-A IS ALPHABETIC
               DISPLAY "A ALPHA"
           ELSE
               DISPLAY "A NOT ALPHA"
           END-IF
           IF WS-B IS ALPHABETIC
               DISPLAY "B ALPHA"
           ELSE
               DISPLAY "B NOT ALPHA"
           END-IF
           IF WS-A IS ALPHABETIC-UPPER
               DISPLAY "A UPPER"
           ELSE
               DISPLAY "A NOT UPPER"
           END-IF
           IF WS-L IS ALPHABETIC-LOWER
               DISPLAY "L LOWER"
           ELSE
               DISPLAY "L NOT LOWER"
           END-IF
           IF WS-L IS ALPHABETIC-UPPER
               DISPLAY "L UPPER"
           ELSE
               DISPLAY "L NOT UPPER"
           END-IF
           STOP RUN.
