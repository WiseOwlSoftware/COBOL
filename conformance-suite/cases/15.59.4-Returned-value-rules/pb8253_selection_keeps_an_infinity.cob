*>--- conformance-case
*> id: pb8253_selection_keeps_an_infinity
*> rules: [RV-15.59.4-1, RV-15.63.4-1, RV-15.61.4-1, RV-15.62.4-1, RV-15.71.4-1, RV-15.72.4-1, RV-15.76.4-1, DOC-A.1-70]
*> accept: {from: 2002}
*> requires: [A.3-22]
*> source-format: free
*> portable: unverified
*>---
*> NOT PORTABLE: the infinity an unchecked product leaves in a FLOAT-LONG item is the implementor's (§2023:14.7.5 case 5).
      *> kb/Work PB8253: a floating-point argument that holds an infinity, beside a fixed-point argument.
      *>
      *> ISO 15.59.4 r1: "The returned value is the content of the argument-1 having the greatest value." An infinity is farther
      *> from zero than every finite value and equal to itself (D-FATAL-UNCHECKED, EC-DATA-NOT-FINITE), so MAX (I W) is the
      *> content of I and MIN (I W) that of W. ORD-MAX and ORD-MIN give the position of that argument, an odd MEDIAN the content
      *> of the middle one, an even MEDIAN and MIDRANGE half of the sum of two, RANGE the difference of MAX and MIN: an
      *> infinity when one of the two is. A selected finite value stays exact, whatever is beside it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB8253SELINF.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 D FLOAT-LONG VALUE 1.0E+200.
       01 I FLOAT-LONG.
       01 M FLOAT-LONG.
       01 J FLOAT-LONG.
       01 W PIC 9(5) VALUE 12345.
       01 V PIC S9(5)V99 VALUE -3.25.
       01 P PIC 9.
       01 R PIC -(9)9.99.
       PROCEDURE DIVISION.
       MAIN-P.
           COMPUTE I = D * D
           COMPUTE M = - I
           COMPUTE J = FUNCTION MAX (I W)            PERFORM SHOW-J
           COMPUTE J = FUNCTION MAX (W I V M)        PERFORM SHOW-J
           MOVE FUNCTION MAX (I W) TO J              PERFORM SHOW-J
           COMPUTE J = FUNCTION MIN (V M W)          PERFORM SHOW-J
           MOVE FUNCTION MIN (V M W) TO J            PERFORM SHOW-J
           COMPUTE R = FUNCTION MAX (W M V)          DISPLAY "MAX (W M V) " R
           COMPUTE R = FUNCTION MIN (I V W)          DISPLAY "MIN (I V W) " R
           COMPUTE P = FUNCTION ORD-MAX (W I V)      DISPLAY "ORD-MAX " P
           COMPUTE P = FUNCTION ORD-MAX (W I I)      DISPLAY "ORD-MAX TIE " P
           COMPUTE P = FUNCTION ORD-MIN (W I V M)    DISPLAY "ORD-MIN " P
           COMPUTE R = FUNCTION MEDIAN (I W V)       DISPLAY "MEDIAN OF 3 " R
           COMPUTE R = FUNCTION MEDIAN (I W M V)     DISPLAY "MEDIAN OF 4 " R
           COMPUTE J = FUNCTION MEDIAN (I W I)       PERFORM SHOW-J
           COMPUTE J = FUNCTION MEDIAN (I W)         PERFORM SHOW-J
           COMPUTE J = FUNCTION MIDRANGE (M W)       PERFORM SHOW-J
           COMPUTE J = FUNCTION RANGE (I W)          PERFORM SHOW-J
           IF FUNCTION MAX (I W) = I DISPLAY "MAX = I" ELSE DISPLAY "MAX NOT = I" END-IF
           IF FUNCTION MAX (I W) > W DISPLAY "MAX > W" ELSE DISPLAY "MAX NOT > W" END-IF
           IF FUNCTION MIN (M W) < V DISPLAY "MIN < V" ELSE DISPLAY "MIN NOT < V" END-IF
           COMPUTE J = FUNCTION MAX (I W) + 1        PERFORM SHOW-J
           COMPUTE J = FUNCTION MAX (I W) * -2       PERFORM SHOW-J
           COMPUTE J = FUNCTION ABS (FUNCTION MIN (M W)) PERFORM SHOW-J
           COMPUTE R = 5 / FUNCTION MAX (I W)        DISPLAY "5 / MAX " R
           DISPLAY "DISPLAY MIN (I W) " FUNCTION MIN (I W)
           DISPLAY "DISPLAY MEDIAN (I W W) " FUNCTION MEDIAN (I W W)
           STOP RUN.
       SHOW-J.
           EVALUATE TRUE
             WHEN J = I DISPLAY "J = +INFINITY"
             WHEN J = M DISPLAY "J = -INFINITY"
             WHEN OTHER DISPLAY "J FINITE " J
           END-EVALUATE.
       END PROGRAM PB8253SELINF.
