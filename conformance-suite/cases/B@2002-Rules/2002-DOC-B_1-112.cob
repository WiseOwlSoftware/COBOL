      *>--- conformance-case
      *> id: 2002-DOC-B_1-112
      *> rules: [2002-DOC-B.1-112, 2014-DOC-A.1-126]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> §2002:B.1 (RANDOM function (subset of the domain of
      *> argument-1)). An output test: the program must translate and
      *> run at 2002 and DISPLAY exactly the lines its .out holds, the
      *> outcome the rule requires. Its expected outcome rests on the
      *> implementor's determination DOC-A.1-145 (seeds 0 through 65535
      *> give distinct sequences), not on the rule alone. Placed from
      *> written and run by inventory-2002 w4 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RNDSEED.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A1 PIC 9V9(8). 01 A2 PIC 9V9(8). 01 A3 PIC 9V9(8).
       01  B1 PIC 9V9(8). 01 B2 PIC 9V9(8). 01 B3 PIC 9V9(8).
       01  C1 PIC 9V9(8). 01 C2 PIC 9V9(8). 01 C3 PIC 9V9(8).
       01  D1 PIC 9V9(8). 01 D2 PIC 9V9(8). 01 D3 PIC 9V9(8).
       PROCEDURE DIVISION.
       MAIN-PARA.
           COMPUTE A1 = FUNCTION RANDOM (0)
           COMPUTE A2 = FUNCTION RANDOM
           COMPUTE A3 = FUNCTION RANDOM
           COMPUTE B1 = FUNCTION RANDOM (1)
           COMPUTE B2 = FUNCTION RANDOM
           COMPUTE B3 = FUNCTION RANDOM
           COMPUTE C1 = FUNCTION RANDOM (32767)
           COMPUTE C2 = FUNCTION RANDOM
           COMPUTE C3 = FUNCTION RANDOM
           COMPUTE D1 = FUNCTION RANDOM (65535)
           COMPUTE D2 = FUNCTION RANDOM
           COMPUTE D3 = FUNCTION RANDOM
           IF A1 = B1 AND A2 = B2 AND A3 = B3 DISPLAY "SAME-01"
              ELSE DISPLAY "DIFF-01".
           IF A1 = C1 AND A2 = C2 AND A3 = C3 DISPLAY "SAME-0-32767"
              ELSE DISPLAY "DIFF-0-32767".
           IF C1 = D1 AND C2 = D2 AND C3 = D3 DISPLAY "SAME-32767-65535"
              ELSE DISPLAY "DIFF-32767-65535".
           COMPUTE A1 = FUNCTION RANDOM (32767)
           COMPUTE A2 = FUNCTION RANDOM
           COMPUTE A3 = FUNCTION RANDOM
           IF A1 = C1 AND A2 = C2 AND A3 = C3 DISPLAY "REPEATABLE"
              ELSE DISPLAY "NOT-REPEATABLE".
           STOP RUN.
