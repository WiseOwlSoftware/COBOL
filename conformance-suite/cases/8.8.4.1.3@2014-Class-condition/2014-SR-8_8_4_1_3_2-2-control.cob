      *>--- conformance-case
      *> id: 2014-SR-8_8_4_1_3_2-2-control
      *> rules: [2014-SR-8.8.4.1.3.2-2, 2002-SR-8.8.4.1.3.2-6,
      *>    SR-8.8.4.4.3-2]
      *> accept: {from: 2002}
      *> requires: [A.4.9]
      *> source-format: fixed
      *>---
      *> The control of
      *> 2014-SR-8_8_4_1_3_2-2:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. D18A-C.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET LOC IS LOCALE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  X PIC X(3) VALUE "abc".
       PROCEDURE DIVISION.
       MAIN-PARA.
           IF X IS ALPHABETIC
               DISPLAY "IN T"
           ELSE
               DISPLAY "IN F"
           END-IF
           GOBACK.
       END PROGRAM D18A-C.
