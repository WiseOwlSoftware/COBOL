      *>--- conformance-case
      *> id: GR-14_9_43_4-5
      *> rules: [GR-14.9.43.4-5, 2014-GR-14.9.39.3-5,
      *>    2014-GR-14.9.39.3-7, GR-14.9.43.4-7]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> §2023:14.9.43.4 GR5 (STRING statement). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. STRTEST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-DEST PIC X(10) VALUE "**********".
       01 WS-A    PIC X(3)  VALUE "ABC".
       PROCEDURE DIVISION.
           STRING WS-A DELIMITED BY SIZE
                  "DE" DELIMITED BY SIZE
                  INTO WS-DEST
           END-STRING
           DISPLAY WS-DEST
           STRING "XY" DELIMITED BY SIZE
                  INTO WS-DEST
           END-STRING
           DISPLAY WS-DEST
           STOP RUN.
