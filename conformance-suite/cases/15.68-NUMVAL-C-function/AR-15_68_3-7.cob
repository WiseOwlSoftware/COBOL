      *>--- conformance-case
      *> id: AR-15_68_3-7
      *> rules: [AR-15.68.3-7]
      *> accept: {from: 2023}
      *> requires: [A.3-3]
      *> source-format: fixed
      *>---
      *> §2023:15.68.3 AR7 (NUMVAL-C function). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the 2023 hand audit of the API drafts
      *> (checked against the 2023 text, §2023:15.68.3 AR7) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NVCTEST.
       OPTIONS.
           ARITHMETIC IS STANDARD-DECIMAL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-R    PIC 9.
       01  WS-R-E PIC X.
       PROCEDURE DIVISION.
       MAIN-PARA.
           COMPUTE WS-R =
               FUNCTION NUMVAL-C("$1000000000000000000000000000000001")
             - FUNCTION NUMVAL-C("$1000000000000000000000000000000000")
           MOVE WS-R TO WS-R-E
           DISPLAY WS-R-E
           STOP RUN.
