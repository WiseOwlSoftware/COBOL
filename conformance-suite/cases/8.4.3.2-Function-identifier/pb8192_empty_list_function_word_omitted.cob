      *>--- conformance-case
      *> id: pb8192_empty_list_function_word_omitted
      *> rules: [2002-FMT-8.4.2.2.1, 2014-FMT-8.4.2.2.1, FMT-8.4.3.2.2,
      *>    2002-SR-8.4.2.2.2-4, 2014-SR-8.4.2.2.2-6, SR-8.4.3.2.3-6]
      *> accept: {from: 2002}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB8192. FUNCTION is omitted.
      *> The general format brackets the argument inside the
      *> parentheses, so E () and PI () are written with an empty
      *> argument list, which is the function's. A parenthesis with an
      *> argument in it begins the next argument of the list around
      *> the function, since E and PI permit none.
      *> E is 2.71..., PI is 3.14..., A is 9; the sums are truncated.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINP.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION E INTRINSIC
           FUNCTION PI INTRINSIC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC 9 VALUE 9.
       01 N PIC 99.
       01 X REDEFINES N PIC XX.
       PROCEDURE DIVISION.
       MAIN-P.
      *> 2.71 and 1.
           MOVE FUNCTION MAX (E () 1) TO N
           DISPLAY X
           COMPUTE N = FUNCTION SUM (E () 1)
           DISPLAY X
      *> 2.71, 9 and 1.
           MOVE FUNCTION MAX (E (A) 1) TO N
           DISPLAY X
           COMPUTE N = FUNCTION SUM (E (A) 1)
           DISPLAY X
      *> 3.14, 9 and 1: the empty list is PI's, and (A) follows it.
           COMPUTE N = FUNCTION SUM (PI () (A) 1)
           DISPLAY X
      *> The empty list alone, and in an expression.
           COMPUTE N = PI ()
           DISPLAY X
           COMPUTE N = (E () + 1) * 2
           DISPLAY X
           STOP RUN.
