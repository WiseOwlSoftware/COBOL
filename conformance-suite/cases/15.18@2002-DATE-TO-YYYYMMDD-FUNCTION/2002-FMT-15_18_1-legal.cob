      *>--- conformance-case
      *> id: 2002-FMT-15_18_1-legal
      *> rules: [2002-FMT-15.18.1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:15.18.1 (DATE-TO-YYYYMMDD function). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DTYMD.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-R PIC 9(8).
       01  WS-R-E PIC ZZZZZZZ9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           COMPUTE WS-R = FUNCTION DATE-TO-YYYYMMDD (991231 50 2002)
           MOVE WS-R TO WS-R-E
           DISPLAY WS-R-E
           COMPUTE WS-R = FUNCTION DATE-TO-YYYYMMDD (100315 50 2002)
           MOVE WS-R TO WS-R-E
           DISPLAY WS-R-E
           COMPUTE WS-R = FUNCTION DATE-TO-YYYYMMDD (520101 50 2002)
           MOVE WS-R TO WS-R-E
           DISPLAY WS-R-E
           COMPUTE WS-R = FUNCTION DATE-TO-YYYYMMDD (530101 50 2002)
           MOVE WS-R TO WS-R-E
           DISPLAY WS-R-E
           STOP RUN.
