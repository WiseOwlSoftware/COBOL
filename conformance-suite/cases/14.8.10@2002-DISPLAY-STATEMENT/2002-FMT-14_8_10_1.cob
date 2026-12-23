      *>--- conformance-case
      *> id: 2002-FMT-14_8_10_1
      *> rules: [2002-FMT-14.8.10.1, 2014-FMT-14.9.10.1,
      *>    2014-SR-14.5.2.1-p1]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> §2002:14.8.10.1 (DISPLAY statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DISP1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-X PIC X(3) VALUE "XYZ".
       PROCEDURE DIVISION.
           DISPLAY "AB" WS-X "CD"
           END-DISPLAY
           DISPLAY WS-X
           STOP RUN.
