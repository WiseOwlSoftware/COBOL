      *>--- conformance-case
      *> id: pb7726_conforming_twins_2014
      *> rules: [SR-14.9.39.3-20, SR-14.9.39.3-30, SR-13.16.3-6,
      *>     SR-13.18.38.3-30, SR-8.4.3.3.3-1]
      *> accept: {from: 2014}
      *> requires: [A.4.4]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> The conforming twin of the pb7726 refusals of COBOL-2014: a
      *> constant record at level 1, function-pointers of one
      *> signature, a capacity name written unqualified, a capacity SET
      *> above the minimum of 1, and reference modification of a fixed
      *> item. A is OK, F(2:2) is XY, and SET C TO 3 makes the capacity
      *> 3.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. PB7726G1.
       DATA DIVISION.
       LINKAGE SECTION.
       01 R PIC 9.
       PROCEDURE DIVISION RETURNING R.
           MOVE 7 TO R.
       END FUNCTION PB7726G1.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7726CX.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION PB7726G1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 K CONSTANT RECORD.
          05 A PIC X(2) VALUE "OK".
       01 P USAGE FUNCTION-POINTER PB7726G1.
       01 Q USAGE FUNCTION-POINTER PB7726G1.
       01 G.
          05 T OCCURS DYNAMIC CAPACITY IN C FROM 1 TO 5.
             10 E PIC X.
       01 F PIC X(4) VALUE "WXYZ".
       01 D PIC 9.
       PROCEDURE DIVISION.
       MAIN-P.
           SET P TO ADDRESS OF FUNCTION PB7726G1.
           SET Q TO P.
           SET C TO 3.
           MOVE C TO D.
           DISPLAY A F(2:2) D.
           STOP RUN.
       END PROGRAM PB7726CX.
