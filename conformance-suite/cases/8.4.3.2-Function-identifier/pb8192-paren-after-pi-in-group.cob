      *>--- conformance-case
      *> id: pb8192-paren-after-pi-in-group
      *> rules: [2002-SR-8.4.2.2.2-4, 2014-SR-8.4.2.2.2-6, SR-8.4.3.2.3-6]
      *> source-format: fixed
      *>---
      *> kb/Work PB8192.
      *> The parentheses around PI (A) + 1 are not a list, so (A)
      *> cannot be the next argument of SUM.
      *> The control is pb8192_paren_after_no_argument_function.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC 9 VALUE 9.
       01 N PIC 99.
       PROCEDURE DIVISION.
       MAIN-P.
           COMPUTE N = FUNCTION SUM ((FUNCTION PI (A) + 1) A)
           DISPLAY "N"
           STOP RUN.
