      *>--- conformance-case
      *> id: 2002-SR-13_16_42_2-16
      *> rules: [2002-SR-13.16.42.2-16]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.16.42.2 SR16 (REDEFINES clause). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. REDEFT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A-FIELD           PIC X(6) VALUE "ABCDEF".
       01  B-FIELD REDEFINES A-FIELD.
           05  B-PART1       PIC X(2).
           05  B-PART2       PIC X(4).
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY B-PART1
           DISPLAY B-PART2
           MOVE "XY" TO B-PART1
           DISPLAY A-FIELD
           STOP RUN.
