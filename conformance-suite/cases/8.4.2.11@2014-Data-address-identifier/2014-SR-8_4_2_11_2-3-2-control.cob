      *>--- conformance-case
      *> id: 2014-SR-8_4_2_11_2-3-2-control
      *> rules: [2014-SR-8.4.2.11.2-3, SR-8.4.3.11.3-3]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> The control of
      *> 2014-SR-8_4_2_11_2-3-2:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PSR3B-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  CR CONSTANT RECORD.
           05 CR-A PIC X(4) VALUE "ABCD".
       01  OR1.
           05 OR-A PIC X(4).
       01  P USAGE POINTER.
       PROCEDURE DIVISION.
       MAIN-PARA.
           SET P TO ADDRESS OF OR-A
           DISPLAY "OK"
           STOP RUN.
       END PROGRAM PSR3B-C.
