      *>--- conformance-case
      *> id: extremes_of_a_floating_point_item
      *> rules: [2002-RV-15.46.3-1, 2002-RV-15.33.3-1,
      *>    2014-RV-15.54.3-1, 2014-RV-15.39.3-1, RV-15.58.4-1,
      *>    RV-15.43.4-1]
      *> accept: {from: 2002}
      *> requires: [A.3-22]
      *> source-format: fixed
      *>---
      *> §2002:15.46.3 RV1, §2002:15.33.3 RV1: the value returned is the
      *> lowest (greatest) algebraic value "that may be
      *> represented in argument-1". The range of a floating-point item
      *> is the implementor's, so no digits are shown, but the item can
      *> hold the value: moved there it is unchanged. The lowest value
      *> is negative and below the content of the item, the greatest is
      *> above it. A compiler that takes a floating-point item as
      *> unsigned gives 0; one that gives the content of the item, or
      *> its smallest positive value, fails too.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FLTEXTR.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  FS USAGE FLOAT-SHORT.
       01  FL USAGE FLOAT-LONG.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE -12.5 TO FS
           MOVE -12.5 TO FL
           IF FUNCTION LOWEST-ALGEBRAIC (FS) < -1000
               DISPLAY "SHORT LOWEST BELOW" END-IF
           IF FUNCTION LOWEST-ALGEBRAIC (FL) < -1000
               DISPLAY "LONG LOWEST BELOW" END-IF
           IF FUNCTION HIGHEST-ALGEBRAIC (FS) > 1000
               DISPLAY "SHORT HIGHEST ABOVE" END-IF
           IF FUNCTION HIGHEST-ALGEBRAIC (FL) > 1000
               DISPLAY "LONG HIGHEST ABOVE" END-IF
           MOVE FUNCTION LOWEST-ALGEBRAIC (FS) TO FS
           IF FS = FUNCTION LOWEST-ALGEBRAIC (FS)
               DISPLAY "SHORT LOWEST HELD" END-IF
           MOVE FUNCTION LOWEST-ALGEBRAIC (FL) TO FL
           IF FL = FUNCTION LOWEST-ALGEBRAIC (FL)
               DISPLAY "LONG LOWEST HELD" END-IF
           MOVE FUNCTION HIGHEST-ALGEBRAIC (FS) TO FS
           IF FS = FUNCTION HIGHEST-ALGEBRAIC (FS)
               DISPLAY "SHORT HIGHEST HELD" END-IF
           MOVE FUNCTION HIGHEST-ALGEBRAIC (FL) TO FL
           IF FL = FUNCTION HIGHEST-ALGEBRAIC (FL)
               DISPLAY "LONG HIGHEST HELD" END-IF
           STOP RUN.
