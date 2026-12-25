      *>--- conformance-case
      *> id: pb1401-numeric-function-alphabet-name-control
      *> rules: [2002-SR-8.8.4.1.3.2-3, 2014-SR-8.8.4.1.3.2-3,
      *>    SR-8.8.4.4.3-3]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of pb1401-numeric-function-alphabet-name: the
      *> same program with an alphanumeric function. The letters A and
      *> B belong to the coded character set of STANDARD-1.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NUMFUN-C.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET AL IS STANDARD-1.
       PROCEDURE DIVISION.
       MAIN-PARA.
           IF FUNCTION UPPER-CASE ("ab") IS AL
               DISPLAY "IN THE SET"
           ELSE
               DISPLAY "NOT IN THE SET"
           END-IF
           STOP RUN.
