      *>--- conformance-case
      *> id: 2014-SR-8_4_2_11_2-1-2-control
      *> rules: [SR-8.4.3.11.3-1, 2014-SR-8.4.2.11.2-1]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> The control of
      *> 2014-SR-8_4_2_11_2-1-2:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PSR1WM-C.
       PROCEDURE DIVISION.
           DISPLAY "OK".
           STOP RUN.
       END PROGRAM PSR1WM-C.
       IDENTIFICATION DIVISION.
       CLASS-ID. PSR1W INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  OW PIC X(4) VALUE "ABCD".
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. M.
       DATA DIVISION.
       LOCAL-STORAGE SECTION.
       01  LP USAGE POINTER.
       PROCEDURE DIVISION.
           SET LP TO ADDRESS OF LP.
       END METHOD M.
       END OBJECT.
       END CLASS PSR1W.
