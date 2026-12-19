      *>--- conformance-case
      *> id: SR-8_4_3_2_3-6
      *> rules: [SR-8.4.3.2.3-6]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:8.4.3.2.3 SR6 (Function-identifier). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FNPAREN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A   PIC 9 VALUE 3.
       01  B   PIC 9 VALUE 5.
       01  R1  PIC 9.
       01  R2  PIC 9.
       01  R1-E PIC X.
       01  R2-E PIC X.
       PROCEDURE DIVISION.
           COMPUTE R1 = FUNCTION INTEGER
               (FUNCTION SUM (FUNCTION RANDOM (A) B))
           COMPUTE R2 = FUNCTION INTEGER
               (FUNCTION SUM (FUNCTION RANDOM () A B))
           MOVE R1 TO R1-E
           DISPLAY R1-E
           MOVE R2 TO R2-E
           DISPLAY R2-E
           STOP RUN.
