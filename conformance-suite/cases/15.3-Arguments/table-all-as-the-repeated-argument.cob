      *>--- conformance-case
      *> id: table-all-as-the-repeated-argument
      *> rules: [AR-15.3-p6, AR-15.3-p8, 2014-AR-15.3-p8,
      *>    2002-AR-15.2-p5, 1989-AR-A.2.2-p5, 1989-AR-A.2.2-p4,
      *>    2002-AR-15.2-p4, 2014-AR-15.3-p6]
      *> accept: {from: 85}
      *> requires: [intrinsic-function-module]
      *> source-format: fixed
      *>---
      *> §1989:A.2.2 (§2002:15.2, §2014:15.3 and §2023:15.3 the same):
      *> "When ALL is specified as a subscript, the effect is as if each
      *> table element associated with that subscript position were
      *> specified." The range of a table with an OCCURS DEPENDING ON
      *> clause is determined by the object of that clause.
      *> PRESENT-VALUE repeats argument-2, and the table stands for it.
      *> The rate is 1, so amount k is divided by 2 ** k.
      *> N = 3: 2 / 2 + 4 / 4 + 8 / 8 = 3. N = 2: 2 / 2 + 4 / 4 = 2.
      *> Fails if the third element is counted when N is 2 (3), or if one
      *> element alone is taken (1).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R7KPV.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  N PIC 9 VALUE 3.
       01  H.
           05  A PIC 9 OCCURS 1 TO 5 TIMES DEPENDING ON N.
       01  P PIC ZZ9.9999.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE 2 TO A (1).
           MOVE 4 TO A (2).
           MOVE 8 TO A (3).
           COMPUTE P ROUNDED = FUNCTION PRESENT-VALUE (1 A (ALL)).
           DISPLAY "N 3 " P.
           MOVE 2 TO N.
           COMPUTE P ROUNDED = FUNCTION PRESENT-VALUE (1 A (ALL)).
           DISPLAY "N 2 " P.
           STOP RUN.
