      *>--- conformance-case
      *> id: 2014-SR-8_8_4_1_3_2-3-control
      *> rules: [2014-SR-8.8.4.1.3.2-3, SR-8.8.4.4.3-3,
      *>    2002-SR-8.8.4.1.3.2-3]
      *> accept: {from: 2002}
      *> requires: [A.3-15]
      *> source-format: fixed
      *>---
      *> The control of
      *> 2014-SR-8_8_4_1_3_2-3:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. D19A-C.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET AL IS STANDARD-1
           CLASS LET IS "abc".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  B PIC 9(4) USAGE BINARY VALUE 1.
       01  D PIC 9(4) VALUE 1.
       PROCEDURE DIVISION.
       MAIN-PARA.
           IF D IS AL
               DISPLAY "IN T"
           ELSE
               DISPLAY "IN F"
           END-IF
           GOBACK.
       END PROGRAM D19A-C.
