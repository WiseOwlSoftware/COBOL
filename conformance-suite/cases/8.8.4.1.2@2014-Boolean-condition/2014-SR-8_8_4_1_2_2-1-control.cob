      *>--- conformance-case
      *> id: 2014-SR-8_8_4_1_2_2-1-control
      *> rules: [2014-SR-8.8.4.1.2.2-1, 2002-SR-8.8.4.1.2.2-1,
      *>    SR-8.8.4.3.3-1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of
      *> 2014-SR-8_8_4_1_2_2-1:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. D15-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  B1 PIC 1 VALUE B"1".
       01  B8 PIC 1(8) VALUE B"00000000".
       PROCEDURE DIVISION.
       MAIN-PARA.
           IF B1 B-AND B1
               DISPLAY "X T"
           ELSE
               DISPLAY "X F"
           END-IF
           GOBACK.
       END PROGRAM D15-C.
