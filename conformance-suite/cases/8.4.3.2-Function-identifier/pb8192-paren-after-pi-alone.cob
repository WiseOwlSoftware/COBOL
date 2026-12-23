      *>--- conformance-case
      *> id: pb8192-paren-after-pi-alone
      *> rules: [2002-SR-8.4.2.2.2-4, 2014-SR-8.4.2.2.2-6, SR-8.4.3.2.3-6]
      *> source-format: fixed
      *>---
      *> kb/Work PB8192.
      *> PI permits no arguments, and in COMPUTE nothing takes the
      *> expression in parentheses after it.
      *> The control is pb8192_paren_after_no_argument_function.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC 9 VALUE 9.
       01 N PIC 99.
       PROCEDURE DIVISION.
       MAIN-P.
           COMPUTE N = FUNCTION PI (A)
           DISPLAY "N"
           STOP RUN.
