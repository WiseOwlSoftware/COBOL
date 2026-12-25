      *>--- conformance-case
      *> id: table-all-of-a-dynamic-table-as-the-repeated-argument
      *> rules: [AR-15.3-p7, AR-15.3-p8, 2014-AR-15.3-p7,
      *>    2014-AR-15.3-p8]
      *> accept: {from: 2014}
      *> requires: [A.4.4]
      *> source-format: fixed
      *>---
      *> §2023:15.3 (§2014:15.3 the same): "If the subscript ALL is
      *> specified for a dynamic-capacity table, the range of values of
      *> the subscript is from 1 to the current capacity of the table."
      *> PRESENT-VALUE repeats argument-2, and the table stands for it.
      *> The rate is 1, so amount k is divided by 2 ** k.
      *> Capacity 2: 2 / 2 + 4 / 4 = 2. The MOVE to the third element
      *> makes it 3: 2 + 8 / 8 = 3.
      *> Fails if the range stays that of the first reference (2 twice).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R7KPD.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  D.
           05  A PIC 9 OCCURS DYNAMIC CAPACITY IN C FROM 2 TO 9.
       01  P PIC ZZ9.9999.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE 2 TO A (1).
           MOVE 4 TO A (2).
           COMPUTE P ROUNDED = FUNCTION PRESENT-VALUE (1 A (ALL)).
           DISPLAY "CAPACITY 2 " P.
           MOVE 8 TO A (3).
           COMPUTE P ROUNDED = FUNCTION PRESENT-VALUE (1 A (ALL)).
           DISPLAY "CAPACITY 3 " P.
           STOP RUN.
