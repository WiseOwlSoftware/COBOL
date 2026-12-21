      *>--- conformance-case
      *> id: AR-15_19_3-8
      *> rules: [AR-15.19.3-8]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:15.19.3 AR8 (CONVERT function). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the 2023 hand audit of the API drafts
      *> (checked against the 2023 text, §2023:15.19.3 AR8) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CNVTANY.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-SRC  PIC X(2) VALUE "AB".
       01 WS-LEN  PIC 9(4) VALUE 0.
       PROCEDURE DIVISION.
       MAIN-PARA.
           COMPUTE WS-LEN =
               FUNCTION LENGTH (FUNCTION CONVERT (WS-SRC ANY ANUM HEX))
           IF WS-LEN > 0 AND FUNCTION MOD (WS-LEN 2) = 0
               DISPLAY "EVEN"
           ELSE
               DISPLAY "ODD"
           END-IF
           STOP RUN.
