      *>--- conformance-case
      *> id: GR-13_18_33_4-1
      *> rules: [GR-13.18.33.4-1, SR-8.3.2.2.13-p1, GR-13.18.33.1-p1]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:13.18.33.4 GR1 (Level-number). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LVL1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       1  REC.
          5  A PIC X(2) VALUE "AB".
          5  B PIC 9(2) VALUE 12.
       01 CODE-T TYPEDEF PIC X(3).
       01 W-CODE TYPE CODE-T.
       PROCEDURE DIVISION.
           MOVE "XYZ" TO W-CODE
           DISPLAY REC
           DISPLAY W-CODE
           STOP RUN.
