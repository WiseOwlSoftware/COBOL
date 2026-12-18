      *>--- conformance-case
      *> id: 2002-SR-8_8_4_1_3_2-2
      *> rules: [2002-SR-8.8.4.1.3.2-2]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.8.4.1.3.2 SR2 (Class condition). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CLSNUM.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-A PIC X(4) VALUE "1234".
       01 WS-B PIC X(4) VALUE "12A4".
       01 WS-N PIC 9(4) VALUE 5678.
       PROCEDURE DIVISION.
           IF WS-A IS NUMERIC
              DISPLAY "A NUMERIC"
           ELSE
              DISPLAY "A NOT NUMERIC"
           END-IF
           IF WS-B IS NUMERIC
              DISPLAY "B NUMERIC"
           ELSE
              DISPLAY "B NOT NUMERIC"
           END-IF
           IF WS-N IS NUMERIC
              DISPLAY "N NUMERIC"
           ELSE
              DISPLAY "N NOT NUMERIC"
           END-IF
           STOP RUN.
