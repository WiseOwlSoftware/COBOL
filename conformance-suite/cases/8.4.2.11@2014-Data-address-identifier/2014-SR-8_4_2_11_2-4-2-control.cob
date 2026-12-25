      *>--- conformance-case
      *> id: 2014-SR-8_4_2_11_2-4-2-control
      *> rules: [SR-8.4.3.11.3-4, 2014-SR-8.4.2.11.2-4]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> The control of
      *> 2014-SR-8_4_2_11_2-4-2:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PSR4B-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  BR.
           05 B1 PIC 1(3) USAGE BIT.
           05 B2 PIC 1(5) USAGE BIT.
       01  BT.
           05 BX PIC 1(8) USAGE BIT OCCURS 3.
       01  I PIC 9 VALUE 1.
       01  P USAGE POINTER.
       PROCEDURE DIVISION.
       MAIN-PARA.
           SET P TO ADDRESS OF BX(1)
           DISPLAY "OK"
           STOP RUN.
       END PROGRAM PSR4B-C.
