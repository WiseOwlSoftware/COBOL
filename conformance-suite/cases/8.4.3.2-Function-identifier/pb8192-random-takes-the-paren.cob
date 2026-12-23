      *>--- conformance-case
      *> id: pb8192-random-takes-the-paren
      *> rules: [2002-SR-8.4.2.2.2-4, 2014-SR-8.4.2.2.2-6, SR-8.4.3.2.3-6]
      *> source-format: fixed
      *>---
      *> kb/Work PB8192.
      *> RANDOM permits an argument, so (A) is always its own: SUM
      *> has one argument, and RANDOM takes no alphanumeric one.
      *> The control is pb8192_paren_after_no_argument_function.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC 9 VALUE 9.
       01 N PIC 99.
       01 X PIC X VALUE "A".
       PROCEDURE DIVISION.
       MAIN-P.
           COMPUTE N = FUNCTION SUM (FUNCTION RANDOM (X))
           DISPLAY "N"
           STOP RUN.
