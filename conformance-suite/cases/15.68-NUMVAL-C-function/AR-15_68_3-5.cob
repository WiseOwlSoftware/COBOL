      *>--- conformance-case
      *> id: AR-15_68_3-5
      *> rules: [AR-15.68.3-5, RV-15.6-T21.62, 2014-RV-15.6-T22.57,
      *>    2014-AR-15.63.2-1, 2014-FMT-15.63.1,
      *>    FMT-15.68.2, AR-15.68.3-1]
      *> accept: {from: 2014}
      *> requires: [A.4.9]
      *> source-format: fixed
      *>---
      *> §2023:15.68.3 AR5 (NUMVAL-C function). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the 2023 hand audit of the API drafts
      *> (checked against the 2023 text, §2023:15.68.3 AR5b7) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NVCLOC2.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-N PIC 9(5).
       01 WS-M PIC 9(5).
       01  WS-N-E PIC ZZZZ9.
       01  WS-M-E PIC ZZZZ9.
       PROCEDURE DIVISION.
           COMPUTE WS-N = FUNCTION NUMVAL-C(N"   7   " LOCALE)
           MOVE WS-N TO WS-N-E
           DISPLAY WS-N-E
           COMPUTE WS-M =
               FUNCTION NUMVAL-C("  305" LOCALE ANYCASE) * 2
           MOVE WS-M TO WS-M-E
           DISPLAY WS-M-E
           STOP RUN.
