      *>--- conformance-case
      *> id: AR-15_16_3-2
      *> rules: [AR-15.16.3-2]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:15.16.3 AR2 (CHAR-NATIONAL function). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the 2023 hand audit of the API drafts
      *> (checked against the 2023 text, §2023:15.16.3 AR2) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CHARNAT.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER.
           PROGRAM COLLATING SEQUENCE FOR NATIONAL IS UNI.
       SPECIAL-NAMES.
           ALPHABET UNI FOR NATIONAL IS UCS-4.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-N PIC N.
       PROCEDURE DIVISION.
           MOVE FUNCTION CHAR-NATIONAL(66) TO WS-N
           IF WS-N = N"A"
               DISPLAY "A"
           ELSE
               DISPLAY "NOT A"
           END-IF
           MOVE FUNCTION CHAR-NATIONAL(67) TO WS-N
           IF WS-N = N"B"
               DISPLAY "B"
           ELSE
               DISPLAY "NOT B"
           END-IF
           STOP RUN.
