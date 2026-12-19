      *>--- conformance-case
      *> id: SR-13_18_45_3-7
      *> rules: [SR-13.18.45.3-7]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:13.18.45.3 SR7 (RENAMES clause). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RENTEST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  REC.
           05  FA PIC X(3) VALUE "ABC".
           05  FB PIC X(3) VALUE "DEF".
           05  FC PIC X(3) VALUE "GHI".
       66  R1 RENAMES FA THRU FB.
       66  R2 RENAMES FB.
       66  R3 RENAMES FB THROUGH FC.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY R1
           DISPLAY R2
           DISPLAY R3
           MOVE "XYZ" TO R2
           DISPLAY REC
           MOVE "123456" TO R1
           DISPLAY REC
           STOP RUN.
