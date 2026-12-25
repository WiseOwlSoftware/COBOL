      *>--- conformance-case
      *> id: special-register-of-another-category-85-control
      *> rules: [1985-SR-IV.4.2.2.1.3.3.1-p1]
      *> accept: [85]
      *> requires: [A.3-37]
      *> source-format: fixed
      *>---
      *> The control of special-register-of-another-category-85: the
      *> same program without the violation. W is alphanumeric, and the
      *> text before its first "1" is 2.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. REGCAT.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT P ASSIGN TO "REGCAT.PRT".
       DATA DIVISION.
       FILE SECTION.
       FD  P
           LINAGE IS 20 LINES.
       01  P-R PIC X(4).
       WORKING-STORAGE SECTION.
       01  W PIC X(4) VALUE "2122".
       01  A PIC X(4) VALUE SPACES.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT P.
           UNSTRING W DELIMITED BY "1" INTO A.
           CLOSE P.
           DISPLAY "[" A "]".
           STOP RUN.
