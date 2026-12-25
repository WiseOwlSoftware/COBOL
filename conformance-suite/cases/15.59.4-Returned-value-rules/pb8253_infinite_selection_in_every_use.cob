*>--- conformance-case
*> id: pb8253_infinite_selection_in_every_use
*> rules: [RV-15.59.4-1, RV-15.63.4-1, DOC-A.1-70]
*> accept: {from: 2002}
*> requires: [A.3-22]
*> source-format: free
*> portable: unverified
*>---
*> NOT PORTABLE: the infinity an unchecked product leaves in a FLOAT-LONG item is the implementor's (§2023:14.7.5 case 5).
      *> kb/Work PB8253: every use of the value of MAX and MIN when it is the infinity a floating-point argument holds and
      *> another argument is a fixed-point item.
      *>
      *> ISO 15.59.4 r1: "The returned value is the content of the argument-1 having the greatest value." So MAX (I W) is the
      *> infinity of I wherever it stands: a sign condition is decided by its sign, and a function of it has the ISO/IEC 60559
      *> value (A.1 item 123). The integer part of an infinity is the infinity, its fraction part and
      *> its remainder are NaN, a finite dividend is its own remainder, the exponential of minus infinity is 0 and the
      *> arctangent of an infinity is half of pi. An infinity is no integer, so MOD of one has the value 0 of an argument in
      *> error (A.1 item 90). A fixed-point receiver of an infinity or of a NaN holds 0 (A.1 item 70).
      *> At COBOL-2023 INTEGER, INTEGER-PART, FRACTION-PART, SIN and REM have no value for the infinity, which is EC-ARGUMENT-FUNCTION
      *> (15.3, "an incorrect value for that argument or for the returned value"; kb/Work PB9757): unchecked, their result is 0 (A.1
      *> item 90), which the fixed-point R holds with no size error.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB8253USES.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 D FLOAT-LONG VALUE 1.0E+200.
       01 I FLOAT-LONG.
       01 M FLOAT-LONG.
       01 J FLOAT-LONG.
       01 W PIC 9(5) VALUE 12345.
       01 Q PIC S9(3) SIGN IS LEADING SEPARATE.
       01 R PIC S9(5) SIGN IS LEADING SEPARATE.
       01 P PIC 9.9(6).
       PROCEDURE DIVISION.
       MAIN-P.
           COMPUTE I = D * D
           COMPUTE M = - I
           IF FUNCTION MAX (I W) IS POSITIVE DISPLAY "MAX POSITIVE" END-IF
           IF FUNCTION MAX (I W) IS NOT ZERO DISPLAY "MAX NOT ZERO" END-IF
           IF FUNCTION MIN (M W) IS NEGATIVE DISPLAY "MIN NEGATIVE" END-IF
           IF FUNCTION MIN (M W) IS POSITIVE DISPLAY "MIN POSITIVE" END-IF
           IF FUNCTION MAX (I W) + 1 IS POSITIVE DISPLAY "SUM POSITIVE" END-IF
           EVALUATE TRUE
             WHEN FUNCTION MIN (M W) IS NEGATIVE DISPLAY "EVALUATE NEGATIVE"
             WHEN OTHER DISPLAY "EVALUATE OTHER"
           END-EVALUATE
           COMPUTE J = FUNCTION INTEGER (FUNCTION MAX (I W))        DISPLAY "INTEGER"       PERFORM SHOW-J
           COMPUTE J = FUNCTION INTEGER (FUNCTION MIN (M W))        DISPLAY "INTEGER MIN"   PERFORM SHOW-J
           COMPUTE J = FUNCTION INTEGER-PART (FUNCTION MAX (I W))   DISPLAY "INTEGER-PART"  PERFORM SHOW-J
           COMPUTE J = FUNCTION FRACTION-PART (FUNCTION MAX (I W))  DISPLAY "FRACTION-PART" PERFORM SHOW-J
           COMPUTE J = FUNCTION SQRT (FUNCTION MAX (I W))           DISPLAY "SQRT"          PERFORM SHOW-J
           COMPUTE J = FUNCTION LOG (FUNCTION MAX (I W))            DISPLAY "LOG"           PERFORM SHOW-J
           COMPUTE J = FUNCTION LOG10 (FUNCTION MAX (I W))          DISPLAY "LOG10"         PERFORM SHOW-J
           COMPUTE J = FUNCTION EXP (FUNCTION MAX (I W))            DISPLAY "EXP"           PERFORM SHOW-J
           COMPUTE J = FUNCTION EXP (FUNCTION MIN (M W))            DISPLAY "EXP MIN"       PERFORM SHOW-J
           COMPUTE J = FUNCTION EXP10 (FUNCTION MAX (I W))          DISPLAY "EXP10"         PERFORM SHOW-J
           COMPUTE J = FUNCTION SIN (FUNCTION MAX (I W))            DISPLAY "SIN"           PERFORM SHOW-J
           COMPUTE J = FUNCTION REM (FUNCTION MAX (I W) 7)          DISPLAY "REM"           PERFORM SHOW-J
           COMPUTE J = FUNCTION REM (7 FUNCTION MAX (I W))          DISPLAY "REM BY MAX"    PERFORM SHOW-J
           COMPUTE J = FUNCTION ANNUITY (FUNCTION MAX (I W) 3)      DISPLAY "ANNUITY"       PERFORM SHOW-J
           COMPUTE J = FUNCTION ANNUITY (I 3)                       DISPLAY "ANNUITY ITEM"  PERFORM SHOW-J
           COMPUTE J = FUNCTION PRESENT-VALUE (FUNCTION MAX (I W) 7) DISPLAY "PRESENT-VALUE" PERFORM SHOW-J
           COMPUTE J = FUNCTION SQRT (FUNCTION ABS (FUNCTION MIN (M W))) DISPLAY "SQRT OF ABS" PERFORM SHOW-J
           COMPUTE J = FUNCTION MOD (FUNCTION INTEGER (FUNCTION MAX (I W)) 7) DISPLAY "MOD" PERFORM SHOW-J
           COMPUTE P = FUNCTION ATAN (FUNCTION MAX (I W))           DISPLAY "ATAN " P
           COMPUTE R = FUNCTION INTEGER (FUNCTION MAX (I W))        DISPLAY "INTO FIXED " R
           COMPUTE R = FUNCTION FRACTION-PART (FUNCTION MAX (I W))  DISPLAY "NAN INTO FIXED " R
           MOVE 5 TO Q MOVE 5 TO R
           DIVIDE FUNCTION MAX (I W) BY 7 GIVING Q REMAINDER R      DISPLAY "DIVIDE " Q " " R
           MOVE 1 TO J
           ADD FUNCTION EXP (FUNCTION MIN (M W)) TO J               DISPLAY "ADD"           PERFORM SHOW-J
           MOVE 5 TO R
           COMPUTE R = FUNCTION INTEGER (FUNCTION MAX (I W))
             ON SIZE ERROR DISPLAY "SIZE ERROR " R
             NOT ON SIZE ERROR DISPLAY "NO SIZE ERROR " R
           END-COMPUTE
           COMPUTE J = FUNCTION INTEGER (FUNCTION MAX (I W))
             ON SIZE ERROR DISPLAY "FLOAT SIZE ERROR"
             NOT ON SIZE ERROR DISPLAY "FLOAT NO SIZE ERROR"
           END-COMPUTE
           STOP RUN.
       SHOW-J.
           EVALUATE TRUE
             WHEN J = I DISPLAY "  +INFINITY"
             WHEN J = M DISPLAY "  -INFINITY"
             WHEN J = 0 DISPLAY "  0"
             WHEN J = 1 DISPLAY "  1"
             WHEN J = 7 DISPLAY "  7"
             WHEN J NOT = J DISPLAY "  NAN"
             WHEN OTHER DISPLAY "  OTHER " J
           END-EVALUATE.
       END PROGRAM PB8253USES.
