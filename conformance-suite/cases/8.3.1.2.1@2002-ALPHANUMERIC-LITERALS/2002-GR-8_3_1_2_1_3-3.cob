      *>--- conformance-case
      *> id: 2002-GR-8_3_1_2_1_3-3
      *> rules: [2002-GR-8.3.1.2.1.3-3]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.3.1.2.1.3 GR3 (Alphanumeric literals). An output test:
      *> the program must translate and run at 2002 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LITVAL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-A PIC X(5) VALUE "ABCDE".
       PROCEDURE DIVISION.
           DISPLAY "HELLO"
           DISPLAY WS-A
           MOVE "A B C" TO WS-A
           DISPLAY WS-A
           IF WS-A = "A B C"
               DISPLAY "EQUAL"
           ELSE
               DISPLAY "NOT EQUAL"
           END-IF
           STOP RUN.
