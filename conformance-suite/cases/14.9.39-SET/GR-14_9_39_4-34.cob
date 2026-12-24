      *>--- conformance-case
      *> id: GR-14_9_39_4-34
      *> rules: [GR-14.9.39.4-34, 2014-GR-14.9.35.3-34,
      *>    2014-FMT-13.18.60.1, 2014-FMT-14.9.35.1]
      *> accept: {from: 2014}
      *> requires: [A.3-17, A.3-18]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:14.9.39.4 GR34 (SET statement). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the 2023 hand audit of the API drafts
      *> (corrected against the 2023 text, §2023:14.9.39.4 GR34) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SETNAN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-GRP.
           05  WS-FLT        USAGE FLOAT-BINARY-32 HIGH-ORDER-LEFT.
       01  WS-BYTES REDEFINES WS-GRP.
           05  WS-B1         PIC X.
           05  WS-B2         PIC X.
           05  WS-B3         PIC X.
           05  WS-B4         PIC X.
       PROCEDURE DIVISION.
           MOVE ZERO TO WS-FLT
           SET CONTENT OF WS-FLT TO FLOAT-NOT-A-NUMBER
           IF WS-B1 = X"7F"
               DISPLAY "POSITIVE QNAN EXPONENT BYTE"
           ELSE
               DISPLAY "WRONG CONTENT"
           END-IF
           SET CONTENT OF WS-FLT TO FLOAT-NOT-A-NUMBER SIGN NEGATIVE
           IF WS-B1 = X"FF"
               DISPLAY "NEGATIVE QNAN EXPONENT BYTE"
           ELSE
               DISPLAY "WRONG CONTENT"
           END-IF
           STOP RUN.
