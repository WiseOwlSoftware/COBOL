      *>--- conformance-case
      *> id: 2014-SR-8_4_2_11_2-7-control
      *> rules: [2014-SR-8.4.2.11.2-7, SR-8.4.3.11.3-6]
      *> accept: {from: 2014}
      *> requires: [A.4.5]
      *> source-format: fixed
      *>---
      *> The control of
      *> 2014-SR-8_4_2_11_2-7:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PSR7A-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  D1 PIC X DYNAMIC LENGTH.
       01  F1 PIC X(4).
       01  P USAGE POINTER.
       PROCEDURE DIVISION.
       MAIN-PARA.
           SET P TO ADDRESS OF F1
           DISPLAY "OK"
           STOP RUN.
       END PROGRAM PSR7A-C.
