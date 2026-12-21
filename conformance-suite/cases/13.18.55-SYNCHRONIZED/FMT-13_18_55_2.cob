      *>--- conformance-case
      *> id: FMT-13_18_55_2
      *> rules: [FMT-13.18.55.2]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:13.18.55.2 (SYNCHRONIZED clause). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SYNCTEST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  REC.
           05  A    PIC X VALUE "Q".
           05  B    PIC 9(4) COMP SYNC VALUE 123.
           05  C    PIC 9(9) BINARY SYNCHRONIZED LEFT VALUE 45.
           05  D    PIC 9(3) USAGE COMP SYNC RIGHT VALUE 7.
           05  E    PIC X(3) VALUE "END".
       01  OUT-B    PIC 9(5).
       01  OUT-C    PIC 9(9).
       01  OUT-D    PIC 9(3).
       PROCEDURE DIVISION.
       MAIN-PARA.
           ADD 1 TO B
           ADD 1000 TO C
           MULTIPLY 6 BY D
           MOVE B TO OUT-B
           MOVE C TO OUT-C
           MOVE D TO OUT-D
           DISPLAY A
           DISPLAY OUT-B
           DISPLAY OUT-C
           DISPLAY OUT-D
           DISPLAY E
           STOP RUN.
