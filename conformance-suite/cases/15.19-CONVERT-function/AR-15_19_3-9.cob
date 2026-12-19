      *>--- conformance-case
      *> id: AR-15_19_3-9
      *> rules: [AR-15.19.3-9]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:15.19.3 AR9 (CONVERT function). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CNVBYTE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-LEN PIC 9.
       01  WS-LEN-E PIC X.
       PROCEDURE DIVISION.
           IF FUNCTION CONVERT("414243" HEX BYTE) = X"414243"
               DISPLAY "BYTES OK"
           ELSE
               DISPLAY "BYTES BAD"
           END-IF
           MOVE FUNCTION LENGTH(FUNCTION CONVERT("414243" HEX BYTE))
               TO WS-LEN
           MOVE WS-LEN TO WS-LEN-E
           DISPLAY "LEN " WS-LEN-E
           STOP RUN.
