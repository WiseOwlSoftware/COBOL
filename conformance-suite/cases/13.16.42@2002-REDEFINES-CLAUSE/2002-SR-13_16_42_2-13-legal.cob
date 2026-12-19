      *>--- conformance-case
      *> id: 2002-SR-13_16_42_2-13-legal
      *> rules: [2002-SR-13.16.42.2-13]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.16.42.2 SR13 (REDEFINES clause). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. REDEFT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  G.
           05  X           PIC X(4) VALUE "ABCD".
           05  Y REDEFINES X.
               10  Y1      PIC XX.
               10  Y2      PIC XX.
       01  A               PIC X(4) VALUE "1234".
       01  B REDEFINES A   PIC 9(4).
       01  B-E PIC ZZZ9.
       PROCEDURE DIVISION.
           DISPLAY Y2
           MOVE "ZZ" TO Y1
           DISPLAY X
           MOVE B TO B-E
           DISPLAY B-E
           ADD 1 TO B
           DISPLAY A
           STOP RUN.
