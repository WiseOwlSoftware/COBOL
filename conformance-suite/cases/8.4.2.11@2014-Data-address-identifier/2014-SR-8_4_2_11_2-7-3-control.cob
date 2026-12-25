      *>--- conformance-case
      *> id: 2014-SR-8_4_2_11_2-7-3-control
      *> rules: [2014-SR-8.4.2.11.2-7, SR-8.4.3.11.3-6]
      *> accept: {from: 2014}
      *> requires: [A.4.4, A.4.5]
      *> source-format: fixed
      *>---
      *> The control of
      *> 2014-SR-8_4_2_11_2-7-3:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PSR7C-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  DR.
           05 D1 PIC X DYNAMIC LENGTH.
           05 D2 PIC X(4).
       01  DT.
           05 TE PIC X(4) OCCURS DYNAMIC CAPACITY IN TC.
       01  GT.
           05 TG OCCURS DYNAMIC CAPACITY IN TGC.
              10 TG-A PIC X(4).
       01  F1 PIC X(4).
       01  P USAGE POINTER.
       PROCEDURE DIVISION.
       MAIN-PARA.
           SET P TO ADDRESS OF F1
           DISPLAY "OK"
           STOP RUN.
       END PROGRAM PSR7C-C.
