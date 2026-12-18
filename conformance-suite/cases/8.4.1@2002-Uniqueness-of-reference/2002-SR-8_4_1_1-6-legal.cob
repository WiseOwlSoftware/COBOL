      *>--- conformance-case
      *> id: 2002-SR-8_4_1_1-6-legal
      *> rules: [2002-SR-8.4.1.1-6]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.4.1.1 SR6 (Uniqueness of reference). An output test:
      *> the program must translate and run at 2002 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. QUALTEST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 REC-A.
           05 GRP-X.
              10 FLD PIC X(3) VALUE "AAA".
       01 REC-B.
           05 GRP-Y.
              10 FLD PIC X(3) VALUE "BBB".
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY FLD OF REC-A
           DISPLAY FLD IN GRP-Y
           MOVE "CCC" TO FLD OF GRP-X OF REC-A
           DISPLAY FLD OF REC-A
           DISPLAY FLD OF REC-B
           STOP RUN.
