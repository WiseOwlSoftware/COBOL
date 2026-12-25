      *>--- conformance-case
      *> id: 2002-SR-8_4_2_11_2-1-2-of-2002-control
      *> rules: [2002-SR-8.4.2.11.2-1]
      *> accept: [2002]
      *> source-format: fixed
      *>---
      *> The control of
      *> 2002-SR-8_4_2_11_2-1-2-of-2002:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PSR1WM-02-C.
       PROCEDURE DIVISION.
           DISPLAY "OK".
           STOP RUN.
       END PROGRAM PSR1WM-02-C.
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
