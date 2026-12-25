      *>--- conformance-case
      *> id: AR-15_52_3-3
      *> rules: [AR-15.52.3-3, 2014-AR-15.48.2-3, FMT-15.52.2]
      *> accept: {from: 2014}
      *> requires: [A.4.9]
      *> source-format: fixed
      *>---
      *> §2023:15.52.3 AR3 (LOCALE-DATE function). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LOCDATE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           LOCALE MY-LOCALE IS SUITE-LOCALE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-DATE-TEXT PIC X(40).
       PROCEDURE DIVISION.
           DISPLAY "START"
           MOVE FUNCTION LOCALE-DATE("20240315" MY-LOCALE)
               TO WS-DATE-TEXT
           DISPLAY "LOCALE-DATE CALLED"
           STOP RUN.
