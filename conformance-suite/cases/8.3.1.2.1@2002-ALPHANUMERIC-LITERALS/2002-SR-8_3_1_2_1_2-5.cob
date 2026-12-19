      *>--- conformance-case
      *> id: 2002-SR-8_3_1_2_1_2-5
      *> rules: [2002-SR-8.3.1.2.1.2-5]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.3.1.2.1.2 SR5 (Alphanumeric literals). An output test:
      *> the program must translate and run at 2002 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. HEXLIT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-A PIC X(2) VALUE X"0A1B".
       01 WS-B PIC X(2).
       01 WS-N PIC 9.
       01  WS-N-E PIC X.
       PROCEDURE DIVISION.
           MOVE X"0A1B" TO WS-B
           IF WS-A = WS-B
               DISPLAY "EQUAL"
           ELSE
               DISPLAY "UNEQUAL"
           END-IF
           MOVE FUNCTION LENGTH(X"C1D2E3F49F") TO WS-N
           MOVE WS-N TO WS-N-E
           DISPLAY WS-N-E
           IF WS-B = X"0A1C"
               DISPLAY "WRONG"
           ELSE
               DISPLAY "DIFFERENT"
           END-IF
           STOP RUN.
