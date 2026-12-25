      *>--- conformance-case
      *> id: pb2727-special-names-period-missing-control
      *> rules: [FMT-12.3.7.2, SR-12.3.7.3-31, 2014-SR-12.3.6.2-31,
      *>    2002-SR-12.2.6.2-27]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of pb2727-special-names-period-missing: the program
      *> with the period after the last clause (§2023:12.3.7.3 SR31). 5
      *> is one of the characters of the class.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. N2727SC.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           CLASS HEXD IS "0" THRU "9"
           DECIMAL-POINT IS COMMA.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  X PIC X VALUE "5".
       PROCEDURE DIVISION.
       MAIN-P.
           IF X IS HEXD DISPLAY "DIGIT" END-IF
           STOP RUN.
