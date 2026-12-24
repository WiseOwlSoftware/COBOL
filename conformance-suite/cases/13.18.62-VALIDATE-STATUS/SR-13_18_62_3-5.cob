      *>--- conformance-case
      *> id: SR-13_18_62_3-5
      *> rules: [SR-13.18.62.3-5]
      *> accept: {from: 2023}
      *> requires: [A.4.14]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:13.18.62.3 SR5 (VALIDATE-STATUS clause). An output test:
      *> the program must translate and run at 2023 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the 2023 hand audit of the API drafts
      *> (corrected against the 2023 text, §2023:14.9.50.3 SR3) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> Fails if identifier-2 without reference modification is
      *> refused, or the status is that of another item.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. VSTAT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-REC.
          05 WS-NUM  PIC 99.
       01 WS-FLAGS.
          05 WS-STAT PIC X
             VALIDATE-STATUS IS "E" WHEN ERROR FOR WS-NUM.
          05 WS-OK   PIC X
             VALIDATE-STATUS IS "Y" WHEN NO ERROR FOR WS-NUM.
       PROCEDURE DIVISION.
           MOVE "12" TO WS-REC
           VALIDATE WS-REC
           DISPLAY WS-OK
           MOVE "AB" TO WS-REC
           VALIDATE WS-REC
           DISPLAY WS-STAT
           STOP RUN.
