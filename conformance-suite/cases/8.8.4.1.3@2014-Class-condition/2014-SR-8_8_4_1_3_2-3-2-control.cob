      *>--- conformance-case
      *> id: 2014-SR-8_8_4_1_3_2-3-2-control
      *> rules: [2014-SR-8.8.4.1.3.2-3, SR-8.8.4.4.3-3,
      *>    2002-SR-8.8.4.1.3.2-3]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of
      *> 2014-SR-8_8_4_1_3_2-3-2:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SR3-BOOLEAN-FUNCTION-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  X PIC X(2) VALUE "01".
       PROCEDURE DIVISION.
       MAIN-P.
           IF FUNCTION UPPER-CASE(X) IS BOOLEAN
               DISPLAY "B T"
           ELSE
               DISPLAY "B F"
           END-IF
           STOP RUN.
