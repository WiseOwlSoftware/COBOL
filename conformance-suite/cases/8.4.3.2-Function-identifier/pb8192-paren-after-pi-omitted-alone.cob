      *>--- conformance-case
      *> id: pb8192-paren-after-pi-omitted-alone
      *> rules: [2002-SR-8.4.2.2.2-4, 2014-SR-8.4.2.2.2-6, SR-8.4.3.2.3-6]
      *> source-format: fixed
      *>---
      *> kb/Work PB8192.
      *> The same without the word FUNCTION.
      *> The control is pb8192_paren_after_no_argument_function.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINP.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION PI INTRINSIC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC 9 VALUE 9.
       01 N PIC 99.
       PROCEDURE DIVISION.
       MAIN-P.
           COMPUTE N = PI (A)
           DISPLAY "N"
           STOP RUN.
