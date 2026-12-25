      *>--- conformance-case
      *> id: null-address-as-receiving-operand-of-set-control
      *> rules: [2002-SR-8.4.2.10.2-1, 2014-SR-8.4.2.10.2-1,
      *>    SR-8.4.3.10.3-1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of null-address-as-receiving-operand-of-set: the
      *> same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NLADRM-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC X(4).
       01 P USAGE POINTER.
       PROCEDURE DIVISION.
       MAIN-PARA.
           SET P TO ADDRESS OF X
           SET P TO NULL
           IF P = NULL
               DISPLAY "NULL"
           ELSE
               DISPLAY "ADDRESS"
           END-IF
           STOP RUN.
       END PROGRAM NLADRM-C.
