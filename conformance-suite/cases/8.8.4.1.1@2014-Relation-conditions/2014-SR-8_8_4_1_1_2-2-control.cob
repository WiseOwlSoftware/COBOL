      *>--- conformance-case
      *> id: 2014-SR-8_8_4_1_1_2-2-control
      *> rules: [2014-SR-8.8.4.1.1.2-2, 2014-SR-8.8.4.1.1.2-5,
      *>    2002-SR-8.8.4.1.1.2-5, SR-8.8.4.2.3-2, SR-8.8.4.2.3-5]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of
      *> 2014-SR-8_8_4_1_1_2-2:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. D02-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  O1 USAGE OBJECT REFERENCE.
       01  N1 PIC 9 VALUE 1.
       01  N2 PIC 9 VALUE 1.
       PROCEDURE DIVISION.
       MAIN-PARA.
           IF O1 = NULL
               DISPLAY "EQ T"
           ELSE
               DISPLAY "EQ F"
           END-IF
           GOBACK.
       END PROGRAM D02-C.
