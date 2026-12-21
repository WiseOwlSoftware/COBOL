      *>--- conformance-case
      *> id: GR-14_9_22_4-20
      *> rules: [GR-14.9.22.4-20]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:14.9.22.4 GR20 (INSPECT statement). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CONVTEST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-TEXT PIC X(8) VALUE "ABCABXYZ".
       01  WS-TWO  PIC X(4) VALUE "AABB".
       PROCEDURE DIVISION.
           INSPECT WS-TEXT CONVERTING "ABC" TO "BCA"
           DISPLAY WS-TEXT
           INSPECT WS-TWO CONVERTING "AB" TO "BA"
           DISPLAY WS-TWO
           STOP RUN.
