      *>--- conformance-case
      *> id: 2014-SR-8_8_4_1_3_2-7-control
      *> rules: [2014-SR-8.8.4.1.3.2-7, SR-8.8.4.4.3-7]
      *> accept: {from: 2014}
      *> requires: [A.3-17, A.3-22]
      *> source-format: fixed
      *>---
      *> The control of
      *> 2014-SR-8_8_4_1_3_2-7:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. D23A-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  F1 USAGE FLOAT-LONG.
       01  F2 USAGE FLOAT-BINARY-64 VALUE 1.
       PROCEDURE DIVISION.
       MAIN-PARA.
           IF F2 IS FLOAT-NOT-A-NUMBER
               DISPLAY "N T"
           ELSE
               DISPLAY "N F"
           END-IF
           GOBACK.
       END PROGRAM D23A-C.
