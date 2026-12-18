      *>--- conformance-case
      *> id: 2002-SR-13_16_43_2-5-legal
      *> rules: [2002-SR-13.16.43.2-5]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.16.43.2 SR5 (RENAMES clause). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RENTEST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  REC.
           05  FLD-A   PIC X(3) VALUE "ABC".
           05  FLD-B   PIC X(2) VALUE "DE".
           05  FLD-C   PIC X(1) VALUE "F".
       66  R-AB RENAMES FLD-A THRU FLD-B.
       66  R-B  RENAMES FLD-B.
       66  R-BC RENAMES FLD-B THROUGH FLD-C.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY R-AB
           DISPLAY R-B
           DISPLAY R-BC
           MOVE "XY" TO R-B
           DISPLAY REC
           STOP RUN.
