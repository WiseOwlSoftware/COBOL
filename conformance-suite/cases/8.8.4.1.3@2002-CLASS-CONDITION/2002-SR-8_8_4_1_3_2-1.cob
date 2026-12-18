      *>--- conformance-case
      *> id: 2002-SR-8_8_4_1_3_2-1
      *> rules: [2002-SR-8.8.4.1.3.2-1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.8.4.1.3.2 SR1 (Class condition). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CLSCOND.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-A PIC X(5) VALUE "ABCDE".
       01 WS-B PIC X(5) VALUE "AB1DE".
       01 WS-N PIC 9(3) VALUE 123.
       PROCEDURE DIVISION.
       MAIN-PARA.
           IF WS-A IS ALPHABETIC
               DISPLAY "A ALPHABETIC"
           ELSE
               DISPLAY "A NOT ALPHABETIC"
           END-IF
           IF WS-B IS ALPHABETIC
               DISPLAY "B ALPHABETIC"
           ELSE
               DISPLAY "B NOT ALPHABETIC"
           END-IF
           IF WS-N IS NUMERIC
               DISPLAY "N NUMERIC"
           ELSE
               DISPLAY "N NOT NUMERIC"
           END-IF
           IF WS-A IS NOT NUMERIC
               DISPLAY "A NOT NUMERIC"
           ELSE
               DISPLAY "A NUMERIC"
           END-IF
           STOP RUN.
