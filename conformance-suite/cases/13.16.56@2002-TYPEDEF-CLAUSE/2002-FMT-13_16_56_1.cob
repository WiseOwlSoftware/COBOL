      *>--- conformance-case
      *> id: 2002-FMT-13_16_56_1
      *> rules: [2002-FMT-13.16.56.1, 2014-FMT-13.18.58.1,
      *>    2002-FMT-13.14.1]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> §2002:13.16.56.1 (§2014:13.18.58.1 the same): IS TYPEDEF makes
      *> the entry a type declaration, without STRONG. AMT, of that
      *> type, has its description: 42 moved to it is 042. Fails if the
      *> clause is refused or AMT has another PICTURE.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. TDEFPGM.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 MONEY-T IS TYPEDEF PIC 9(3).
       01 AMT TYPE MONEY-T.
       01 W PIC X(3).
       PROCEDURE DIVISION.
           MOVE 42 TO AMT.
           MOVE AMT TO W.
           DISPLAY W.
           STOP RUN.
