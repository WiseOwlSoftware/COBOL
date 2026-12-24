      *>--- conformance-case
      *> id: pb7711_float_underflow_by_edition
      *> rules: [GR-14.7.5-4, GR-14.7.5-L3.5, 2014-GR-14.7.4-4,
      *>    2014-GR-14.7.4-L3.5, 2014-GR-14.9.24.3-6]
      *> accept: {from: 2014}
      *> requires: [A.3-22, A.3-46, A.4.12]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> A nonzero result that a resultant with an exponent can only
      *> hold as zero, under native arithmetic, at each edition.
      *> A = .00001, so A * A * A is 1.0E-15. PIC +9.99E+9 holds no
      *> nonzero magnitude below 1.00E-9, and COMP-1 none near 1.0E-60
      *> under TRUNCATION, the mode of no ROUNDED phrase.
      *> 2002: the only case for a resultant is a result that "exceeds
      *>   the largest value that may be contained in the associated
      *>   resultant data item" (§2002:14.6.4), so there is no size
      *>   error: the item takes zero, NOT ON SIZE ERROR runs.
      *> 2014: §2014:14.7.4 GR4 makes "nearer to zero than permitted" a
      *>   size error for "a floating-point numeric-edited data item or
      *>   ... a data item described with a standard floating-point
      *>   usage", and no-phrase rule 5 sets EC-SIZE-TRUNCATION for the
      *>   same. FLOAT-SHORT is not a standard floating-point usage and
      *>   arithmetic is native (GR5 does not apply): F takes zero.
      *> 2023: §2023:14.7.5 GR4 names every resultant, so F's ON SIZE
      *>   ERROR runs too; without the SIZE ERROR phrase rule 5 sets the
      *>   condition only while rounding is PROHIBITED, so the item
      *>   takes zero and no declarative runs. With NOT ON SIZE ERROR
      *>   alone the condition exists, "a NOT SIZE ERROR phrase ... is
      *>   ignored", and no exception condition is set.
      *> E1, F1: with ON SIZE ERROR. E2, F2: no phrase, checking on.
      *> E3: NOT ON SIZE ERROR alone, checking on.
      *> M: the MOVE of the same value is "treated as zero" at every
      *>   edition (§2023:14.9.25.4 GR6d 4 b), and O, farther from zero
      *>   than the item permits, is a size error at every edition.
       >>TURN EC-SIZE CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7711UE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  E PIC +9.99E+9.
       01  T PIC +9.99E+99.
       01  A PIC 9V9(5) VALUE 0.00001.
       01  F USAGE FLOAT-SHORT.
       01  RAISED PIC X(20).
       PROCEDURE DIVISION.
       DECLARATIVES.
       SIZE-DECL SECTION.
           USE AFTER EXCEPTION CONDITION EC-SIZE.
       SIZE-P.
           MOVE FUNCTION EXCEPTION-STATUS TO RAISED
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN-S SECTION.
       MAIN-P.
           MOVE 1 TO E
           COMPUTE E = A * A * A
               ON SIZE ERROR DISPLAY "E1 SIZE ERROR " E
               NOT ON SIZE ERROR DISPLAY "E1 STORED " E
           END-COMPUTE
           MOVE 1 TO F
           COMPUTE F = 1.0E-60
               ON SIZE ERROR
                   IF F = 1 DISPLAY "F1 SIZE ERROR, F KEPT" END-IF
               NOT ON SIZE ERROR
                   IF F = 0 DISPLAY "F1 STORED ZERO" END-IF
           END-COMPUTE
           MOVE "NONE" TO RAISED
           MOVE 1 TO E
           COMPUTE E = A * A * A.
           DISPLAY "E2 " RAISED
           IF RAISED = "NONE" DISPLAY "E2 STORED " E END-IF
           MOVE "NONE" TO RAISED
           MOVE 1 TO F
           COMPUTE F = 1.0E-60.
           DISPLAY "F2 " RAISED
           IF F = 0 DISPLAY "F2 STORED ZERO" END-IF
           MOVE "NONE" TO RAISED
           COMPUTE E = A * A * A
               NOT ON SIZE ERROR DISPLAY "E3 STORED"
           END-COMPUTE.
           DISPLAY "E3 " RAISED
           MOVE 1.0E-15 TO T
           MOVE 1 TO E
           MOVE T TO E
           DISPLAY "M " E
           MOVE 1 TO E
           COMPUTE E = 1.0E+15
               ON SIZE ERROR DISPLAY "O SIZE ERROR " E
               NOT ON SIZE ERROR DISPLAY "O STORED " E
           END-COMPUTE
           STOP RUN.
