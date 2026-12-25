      *>--- conformance-case
      *> id: 2014-SR-8_8_4_1_3_2-6-control
      *> rules: [2014-SR-8.8.4.1.3.2-6, SR-8.8.4.4.3-6]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> The control of
      *> 2014-SR-8_8_4_1_3_2-6:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. D22-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  X PIC X(3) VALUE "123".
       01  N PIC 9(3) VALUE 123.
       PROCEDURE DIVISION.
       MAIN-PARA.
           IF N IS IN-ARITHMETIC-RANGE
               DISPLAY "R T"
           ELSE
               DISPLAY "R F"
           END-IF
           GOBACK.
       END PROGRAM D22-C.
