      *>--- conformance-case
      *> id: pb8192_paren_after_no_argument_function
      *> rules: [2002-SR-8.4.2.2.2-4, 2014-SR-8.4.2.2.2-6, SR-8.4.3.2.3-6]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> kb/Work PB8192.
      *> The left parenthesis after a function name belongs to that
      *> function only if its definition permits arguments. After PI,
      *> E and CURRENT-DATE it begins the next argument or subscript.
      *> PI is 3.14..., E is 2.71...; every value printed is a sum or
      *> a maximum of written values.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC 9 VALUE 9.
       01 B PIC 9 VALUE 5.
       01 N PIC 99.
       01 NX PIC X(2).
       01 R.
          02 T PIC 99 OCCURS 4 TIMES.
       01 Q.
          02 Q1 OCCURS 3 TIMES.
             03 U PIC 99 OCCURS 4 TIMES.
       01 S PIC X(8).
       PROCEDURE DIVISION.
       MAIN-P.
      *> Three arguments: PI, 9, 5.
           MOVE FUNCTION MAX (FUNCTION PI (A) B) TO N
           MOVE N TO NX
           DISPLAY "MAX " NX
      *> 2.71 + 9 + 5 is 16.71.
           COMPUTE N = FUNCTION SUM (FUNCTION E (A) B)
           MOVE N TO NX
           DISPLAY "SUM " NX
      *> What follows the parenthesis is of the same argument:
      *> E, 9 * 2 - 1 and 5 are 2.71 + 17 + 5.
           COMPUTE N = FUNCTION SUM (FUNCTION E (A) * 2 - 1 B)
           MOVE N TO NX
           DISPLAY "TERM " NX
      *> What precedes the function is of its argument:
      *> 5 + 3.14 and 9 are 17.14.
           COMPUTE N = FUNCTION SUM (B + FUNCTION PI (A))
           MOVE N TO NX
           DISPLAY "LAST " NX
      *> Two such parentheses in one list: 3.14 + 9 + 2.71 + 5.
           COMPUTE N =
               FUNCTION SUM (FUNCTION PI (A) FUNCTION E (B))
           MOVE N TO NX
           DISPLAY "TWO " NX
      *> After an argument that is subscripted: 7 + 3.14 + 10.
           MOVE 7 TO T (2)
           COMPUTE N =
               FUNCTION SUM (T (2) FUNCTION PI (A + 1))
           MOVE N TO NX
           DISPLAY "SUBSCRIPTED " NX
      *> The figurative constant ZERO: 3.14 + 0 + 5.
           COMPUTE N = FUNCTION SUM (FUNCTION PI (ZERO) B)
           MOVE N TO NX
           DISPLAY "ZERO " NX
      *> A list in a list: MAX (3.14 4 + 1) + 5 is 10.
           COMPUTE N = FUNCTION SUM
               (FUNCTION MAX (FUNCTION PI (4 + 1)) B)
           MOVE N TO NX
           DISPLAY "NESTED " NX
      *> A parenthesis with a colon still modifies the result.
           MOVE FUNCTION CURRENT-DATE (1:8) TO S
           IF S IS NUMERIC DISPLAY "MODIFIED" END-IF
           COMPUTE N = FUNCTION LENGTH
               (FUNCTION CURRENT-DATE (1:8))
           MOVE N TO NX
           DISPLAY "LENGTH " NX
           STOP RUN.
