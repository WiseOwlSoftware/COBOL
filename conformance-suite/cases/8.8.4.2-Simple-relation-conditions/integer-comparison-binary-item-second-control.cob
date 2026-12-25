      *>--- conformance-case
      *> id: integer-comparison-binary-item-second-control
      *> rules: [2002-SR-8.8.4.1.1.4-p1, 2014-SR-8.8.4.1.1.4-p1,
      *>    SR-8.8.4.2.5-p1]
      *> accept: {from: 2002}
      *> requires: [A.3-15]
      *> source-format: fixed
      *>---
      *> The control of integer-comparison-binary-item-second: the
      *> same program with an integer item of usage display as the
      *> second operand. D3 holds 005, the characters of X3; then 5
      *> and 5 are 10.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INTBIN2-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  X3 PIC X(3) VALUE "005".
       01  C3 PIC 9(3) USAGE BINARY VALUE 5.
       01  D3 PIC 9(3) VALUE 5.
       PROCEDURE DIVISION.
       MAIN-PARA.
           IF X3 = D3
               DISPLAY "EQUAL"
           ELSE
               DISPLAY "NOT EQUAL"
           END-IF
           ADD C3 TO D3
           IF D3 = 10
               DISPLAY "SUM 10"
           END-IF
           STOP RUN.
