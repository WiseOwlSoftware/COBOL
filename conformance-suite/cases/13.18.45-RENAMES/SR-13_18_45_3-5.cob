      *>--- conformance-case
      *> id: SR-13_18_45_3-5
      *> rules: [SR-13.18.45.3-5]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:13.18.45.3 SR5 (RENAMES clause). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RENTEST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  REC.
           05  FLD-A  PIC X(3) VALUE "ABC".
           05  FLD-B  PIC X(2) VALUE "DE".
           05  FLD-C  PIC X(2) VALUE "FG".
       66  R-AB RENAMES FLD-A THRU FLD-B.
       66  R-C  RENAMES FLD-C.
       PROCEDURE DIVISION.
           DISPLAY R-AB
           DISPLAY R-C
           MOVE "XYZ" TO FLD-A
           DISPLAY R-AB
           STOP RUN.
