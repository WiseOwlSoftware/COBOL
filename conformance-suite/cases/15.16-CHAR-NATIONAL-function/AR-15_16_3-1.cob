      *>--- conformance-case
      *> id: AR-15_16_3-1
      *> rules: [AR-15.16.3-1]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:15.16.3 AR1 (CHAR-NATIONAL function). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CHARNAT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W-POS  PIC 9(3) VALUE 66.
       01 W-LEN  PIC 9.
       01 W-LEN2 PIC 9.
       PROCEDURE DIVISION.
           MOVE FUNCTION LENGTH(FUNCTION CHAR-NATIONAL(W-POS))
             TO W-LEN
           DISPLAY W-LEN
           MOVE FUNCTION LENGTH(FUNCTION CHAR-NATIONAL(66))
             TO W-LEN2
           DISPLAY W-LEN2
           STOP RUN.
