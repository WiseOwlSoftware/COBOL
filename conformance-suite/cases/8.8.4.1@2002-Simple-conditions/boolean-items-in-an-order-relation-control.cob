      *>--- conformance-case
      *> id: boolean-items-in-an-order-relation-control
      *> rules: [2002-GR-8.8.4.1.1-p2, 2014-GR-8.8.4.1.1-p2,
      *>    GR-8.8.4.2.1-p3]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of boolean-items-in-an-order-relation: the
      *> operator is =. 0110 is not 1010.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. BOOLORD-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  B1 PIC 1(4) VALUE B"0110".
       01  B2 PIC 1(4) VALUE B"1010".
       PROCEDURE DIVISION.
       MAIN-P.
           IF B1 = B2
               DISPLAY "TRUE"
           ELSE
               DISPLAY "FALSE"
           END-IF
           STOP RUN.
