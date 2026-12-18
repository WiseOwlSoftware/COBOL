      *>--- conformance-case
      *> id: 2002-GR-8_4_2_1-p1
      *> rules: [2002-GR-8.4.2.1-p1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.4.2.1 p1 (Identifiers). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. IDENT1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 REC-A.
          05 FLD PIC X(5) VALUE "ALPHA".
       01 REC-B.
          05 FLD PIC X(5) VALUE "BRAVO".
       01 TBL.
          05 ELT PIC X(3) OCCURS 3 TIMES.
       PROCEDURE DIVISION.
           MOVE "ONE" TO ELT (1)
           MOVE "TWO" TO ELT (2)
           MOVE "SIX" TO ELT (3)
           DISPLAY FLD OF REC-A
           DISPLAY FLD IN REC-B
           DISPLAY ELT (2)
           DISPLAY FLD OF REC-B (2:3)
           STOP RUN.
