      *>--- conformance-case
      *> id: SR-13_18_45_3-3
      *> rules: [SR-13.18.45.3-3]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:13.18.45.3 SR3 (RENAMES clause). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RENQUAL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  REC-ONE.
           05  A1         PIC X(3) VALUE "ABC".
           05  B1         PIC X(3) VALUE "DEF".
           05  C1         PIC X(2) VALUE "GH".
       66  R1 RENAMES A1 THRU B1.
       66  R2 RENAMES C1.
       01  REC-TWO.
           05  A2         PIC X(2) VALUE "PQ".
           05  B2         PIC X(4) VALUE "RSTU".
       66  R1 RENAMES A2 THRU B2.
       PROCEDURE DIVISION.
           DISPLAY R1 OF REC-ONE
           DISPLAY R1 OF REC-TWO
           DISPLAY R2
           MOVE "XYZ" TO A1
           DISPLAY R1 IN REC-ONE
           STOP RUN.
