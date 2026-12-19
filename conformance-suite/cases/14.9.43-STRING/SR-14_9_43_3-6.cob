      *>--- conformance-case
      *> id: SR-14_9_43_3-6
      *> rules: [SR-14.9.43.3-6]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:14.9.43.3 SR6 (STRING statement). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. STRGRP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-GRP.
           05  WS-A PIC X(3) VALUE "XXX".
           05  WS-B PIC X(3) VALUE "YYY".
       PROCEDURE DIVISION.
           STRING "AB" DELIMITED BY SIZE
                  "CD" DELIMITED BY SIZE
                  INTO WS-GRP
           END-STRING
           DISPLAY WS-GRP
           DISPLAY WS-A
           DISPLAY WS-B
           STOP RUN.
