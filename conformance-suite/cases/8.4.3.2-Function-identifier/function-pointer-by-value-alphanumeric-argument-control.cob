      *>--- conformance-case
      *> id: function-pointer-by-value-alphanumeric-argument-control
      *> rules: [SR-8.4.3.2.3-10, 2014-SR-8.4.2.2.2-10]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> The control of function-pointer-by-value-alphanumeric-argument:
      *> the argument is of class numeric.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. PTRVALF.
       DATA DIVISION.
       LINKAGE SECTION.
       01  A PIC 9(3).
       01  R PIC X(3).
       PROCEDURE DIVISION USING BY VALUE A RETURNING R.
       P1.
           MOVE A TO R
           GOBACK.
       END FUNCTION PTRVALF.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PTRVALM-C.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION PTRVALF.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  FP USAGE FUNCTION-POINTER TO PTRVALF.
       01  X PIC X(3) VALUE "123".
       01  N PIC 9(3) VALUE 456.
       01  W PIC X(3).
       PROCEDURE DIVISION.
       P1.
           SET FP TO ADDRESS OF FUNCTION PTRVALF
           MOVE FUNCTION FP (N) TO W
           DISPLAY W
           STOP RUN.
       END PROGRAM PTRVALM-C.
