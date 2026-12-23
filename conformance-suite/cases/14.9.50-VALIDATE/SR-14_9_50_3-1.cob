      *>--- conformance-case
      *> id: SR-14_9_50_3-1
      *> rules: [SR-14.9.50.3-1]
      *> accept: {from: 2023}
      *> requires: [A.4.14]
      *> source-format: fixed
      *>---
      *> §2023:14.9.50.3 SR1 (VALIDATE statement). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. VALTEST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-REC.
          05 WS-NUM PIC 9(3) VALUE 123.
          05 WS-TXT PIC X(5) VALUE "HELLO".
       01 WS-ALONE PIC 9(2) VALUE 42.
       01  WS-NUM-E PIC ZZ9.
       01  WS-ALONE-E PIC Z9.
       PROCEDURE DIVISION.
           VALIDATE WS-REC
           VALIDATE WS-ALONE
           MOVE WS-NUM TO WS-NUM-E
           DISPLAY WS-NUM-E
           DISPLAY WS-TXT
           MOVE WS-ALONE TO WS-ALONE-E
           DISPLAY WS-ALONE-E
           STOP RUN.
