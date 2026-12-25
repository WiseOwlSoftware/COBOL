      *>--- conformance-case
      *> id: reference-modifier-on-a-numeric-function-that-is-moved-control
      *> rules: [1985-SR-IV.4.3.8.4.3-5, 1985-SR-IV.4.3.8.3.3-2]
      *> accept: [85]
      *> requires: [intrinsic-function-module]
      *> source-format: fixed
      *>---
      *> The control of
      *> reference-modifier-on-a-numeric-function-that-is-moved:
      *> UPPER-CASE is an alphanumeric function.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FNRMMC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A PIC X(3) VALUE "abc".
       01  N PIC 9(3) VALUE 1.
       01  X PIC X VALUE SPACE.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE FUNCTION UPPER-CASE (A) (1:1) TO X.
           DISPLAY X.
           STOP RUN.
