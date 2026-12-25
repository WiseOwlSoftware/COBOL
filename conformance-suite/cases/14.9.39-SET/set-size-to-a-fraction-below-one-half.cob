      *>--- conformance-case
      *> id: set-size-to-a-fraction-below-one-half
      *> rules: [GR-14.9.39.4-37, FMT-14.9.39.2]
      *> accept: {from: 2023}
      *> requires: [A.4.5]
      *> source-format: fixed
      *>---
      *> §2023:14.9.39.4 GR37: "If arithmetic-expression-5 evaluates to a
      *> number that is not an integer, the result of
      *> arithmetic-expression-5 is truncated to the nearest integer."
      *> Each fraction is below one half, so the integer part is also the
      *> nearest integer: 2.2 gives 2, 5.4 gives 5 and 0.4 gives 0.
      *> Fails if the statement is refused, if the size is rounded up, or
      *> if it is left as it was.
      *> The last amount is an expression with operators, as the format
      *> allows: 0.4 * 5 + 1 is 3. A compiler that takes its first
      *> operand alone gives 0.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R7KSZ.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  D  PIC X DYNAMIC LENGTH LIMIT IS 9.
       01  A  PIC 9V9.
       01  N  PIC 9.
       01  NX REDEFINES N PIC X.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE "ABCDEFGHI" TO D.
           MOVE 2.2 TO A.
           PERFORM SET-AND-SHOW.
           MOVE 5.4 TO A.
           PERFORM SET-AND-SHOW.
           MOVE 0.4 TO A.
           PERFORM SET-AND-SHOW.
           MOVE "ABCDEFGHI" TO D.
           SET SIZE OF D TO A * 5 + 1.
           PERFORM SHOW-SIZE.
           STOP RUN.
       SET-AND-SHOW.
           SET SIZE OF D TO A.
           PERFORM SHOW-SIZE.
       SHOW-SIZE.
           COMPUTE N = FUNCTION LENGTH (D).
           DISPLAY NX " [" D "]".
