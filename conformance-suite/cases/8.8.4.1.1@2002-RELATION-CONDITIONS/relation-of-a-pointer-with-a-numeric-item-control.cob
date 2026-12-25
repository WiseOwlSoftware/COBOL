      *>--- conformance-case
      *> id: relation-of-a-pointer-with-a-numeric-item-control
      *> rules: [2002-SR-8.8.4.1.1.2-2, 2014-SR-8.8.4.1.1.2-2,
      *>    2002-SR-8.8.4.1.1.2-5, 2014-SR-8.8.4.1.1.2-5,
      *>    SR-8.8.4.2.3-5]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of
      *> relation-of-a-pointer-with-a-numeric-item:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PTRNUM-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 PTR USAGE POINTER.
       01 NUM PIC 9 VALUE 0.
       PROCEDURE DIVISION.
       MAIN-PARA.
           IF PTR = NULL DISPLAY "EQUAL" END-IF
           DISPLAY "DONE"
           STOP RUN.
