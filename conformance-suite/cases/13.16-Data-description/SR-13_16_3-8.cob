      *>--- conformance-case
      *> id: SR-13_16_3-8
      *> rules: [SR-13.16.3-8]
      *> accept: {from: 2023}
      *> requires: [A.3-16]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:13.16.3 SR8 (Data description entry). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PICRULE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-N USAGE BINARY-LONG VALUE 7.
       01  WS-S USAGE BINARY-SHORT VALUE 30.
       01  WS-D PIC 99.
       01  WS-E PIC 999.
       01  G.
           05  A PIC X(2) VALUE "AB".
           05  B PIC X(2) VALUE "CD".
           05  C PIC X VALUE "E".
       66  R RENAMES A THRU B.
       01  WS-D-E PIC Z9.
       01  WS-E-E PIC ZZ9.
       PROCEDURE DIVISION.
           ADD 5 TO WS-N
           MOVE WS-N TO WS-D
           MOVE WS-D TO WS-D-E
           DISPLAY WS-D-E
           COMPUTE WS-E = WS-S * 4
           MOVE WS-E TO WS-E-E
           DISPLAY WS-E-E
           DISPLAY R
           STOP RUN.
