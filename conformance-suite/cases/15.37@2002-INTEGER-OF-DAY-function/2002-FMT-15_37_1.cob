      *>--- conformance-case
      *> id: 2002-FMT-15_37_1
      *> rules: [2002-FMT-15.37.1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:15.37.1 (INTEGER-OF-DAY function). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. IODTEST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-RES PIC 9(7).
       PROCEDURE DIVISION.
           MOVE FUNCTION INTEGER-OF-DAY ( 1601001 ) TO WS-RES
           DISPLAY WS-RES
           MOVE FUNCTION INTEGER-OF-DAY ( 1601365 ) TO WS-RES
           DISPLAY WS-RES
           MOVE FUNCTION INTEGER-OF-DAY ( 1602001 ) TO WS-RES
           DISPLAY WS-RES
           MOVE FUNCTION INTEGER-OF-DAY ( 1604366 ) TO WS-RES
           DISPLAY WS-RES
           STOP RUN.
