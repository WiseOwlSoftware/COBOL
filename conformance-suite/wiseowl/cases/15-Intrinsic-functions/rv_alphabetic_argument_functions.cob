      *>--- conformance-case
      *> id: rv_alphabetic_argument_functions
      *> rules: [RV-15.57.1-T1.1, RV-15.59.1-T1.1, RV-15.63.1-T1.1]
      *> accept: {from: 2023}
      *> source-format: fixed
      *>---
      *> ISO/IEC 1989:2023 15.57, 15.59, 15.63: with alphabetic
      *> arguments the result of LOWER-CASE, MAX and MIN is
      *> alphanumeric, so it moves to an alphanumeric item; the
      *> unexecuted numeric-edited receivers must compile as
      *> alphanumeric senders too.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RVALPFN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC A(3) VALUE "ABC".
       01 B PIC A(3) VALUE "XYZ".
       01 X PIC X(3).
       01 E PIC ZZ9.
       01 SW PIC X VALUE "N".
       PROCEDURE DIVISION.
       MAIN.
           IF SW = "Y"
             MOVE FUNCTION LOWER-CASE(A) TO E
             MOVE FUNCTION MAX(A B) TO E
             MOVE FUNCTION MIN(A B) TO E
           END-IF
           MOVE FUNCTION LOWER-CASE(A) TO X
           DISPLAY "LOWER " X
           MOVE FUNCTION MAX(A B) TO X
           DISPLAY "MAX " X
           MOVE FUNCTION MIN(A B) TO X
           DISPLAY "MIN " X
           STOP RUN.
