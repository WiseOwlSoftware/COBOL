      *>--- conformance-case
      *> id: SR-13_18_62_3-4
      *> rules: [SR-13.18.62.3-4]
      *> accept: {from: 2023}
      *> requires: [A.4.14]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:13.18.62.3 SR4 (VALIDATE-STATUS clause). An output test:
      *> the program must translate and run at 2023 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. VALSTAT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-REC.
           05  WS-NUM        PIC 9(3).
       01  WS-BAD            PIC X
               VALIDATE-STATUS IS "E" WHEN ERROR ON FORMAT
               FOR WS-NUM.
       01  WS-GOOD           PIC X
               VALIDATE-STATUS IS "G" WHEN NO ERROR ON FORMAT
               FOR WS-NUM.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE SPACES TO WS-BAD WS-GOOD
           MOVE "1A3" TO WS-REC
           VALIDATE WS-REC
           DISPLAY "BAD=" WS-BAD
           MOVE SPACES TO WS-BAD WS-GOOD
           MOVE "123" TO WS-REC
           VALIDATE WS-REC
           DISPLAY "GOOD=" WS-GOOD
           STOP RUN.
