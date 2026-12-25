      *>--- conformance-case
      *> id: SR-8_4_2_2_1-2
      *> rules: [SR-8.4.2.2.1-2, GR-8.5.1.3.1-p1, SR-8.4.2.2.1-p1,
      *>    2002-SR-8.4.1.1-2, 2014-SR-8.4.1.1-2, 2002-GR-8.5.1.2-p1,
      *>    2014-GR-8.5.1.2-p1, 2014-SR-8.4.1.1-p1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:8.4.2.2.1 SR2 (Qualification). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. QUALRED.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  G1.
           05  F           PIC X(4) VALUE "ABCD".
           05  R           REDEFINES F.
               10  R1      PIC X(2).
               10  R2      PIC X(2).
       01  G2.
           05  F           PIC X(4) VALUE "WXYZ".
           05  R           REDEFINES F.
               10  R1      PIC X(2).
               10  R2      PIC X(2).
       PROCEDURE DIVISION.
           DISPLAY R2 OF G1
           DISPLAY R1 OF G2
           DISPLAY R OF G2
           STOP RUN.
