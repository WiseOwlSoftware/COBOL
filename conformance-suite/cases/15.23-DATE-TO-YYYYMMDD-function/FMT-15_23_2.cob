      *>--- conformance-case
      *> id: FMT-15_23_2
      *> rules: [FMT-15.23.2, RV-15.23.1-p2]
      *> accept: {from: 2023}
      *> source-format: fixed
      *>---
      *> §2023:15.23.2 (DATE-TO-YYYYMMDD function). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the 2023 hand audit of the API drafts
      *> (checked against the 2023 text, §2023:15.23.3 AR3) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DTYMD.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-M PIC 9(4).
       01  WS-M-E PIC ZZZ9.
       PROCEDURE DIVISION.
           MOVE FUNCTION MOD(FUNCTION DATE-TO-YYYYMMDD(850101), 10000)
             TO WS-M
           MOVE WS-M TO WS-M-E
           DISPLAY WS-M-E
           MOVE FUNCTION MOD(FUNCTION DATE-TO-YYYYMMDD(850101, 50),
             10000) TO WS-M
           MOVE WS-M TO WS-M-E
           DISPLAY WS-M-E
           MOVE FUNCTION MOD(FUNCTION DATE-TO-YYYYMMDD(850101, 50,
             2000), 10000) TO WS-M
           MOVE WS-M TO WS-M-E
           DISPLAY WS-M-E
           STOP RUN.
