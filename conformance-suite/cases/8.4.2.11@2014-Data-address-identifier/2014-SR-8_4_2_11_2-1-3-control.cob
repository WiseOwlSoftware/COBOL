      *>--- conformance-case
      *> id: 2014-SR-8_4_2_11_2-1-3-control
      *> rules: [2014-SR-8.4.2.11.2-1, 2002-SR-8.4.2.11.2-1,
      *>    SR-8.4.3.11.3-1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of
      *> 2014-SR-8_4_2_11_2-1-3:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PSR1FM-C.
       PROCEDURE DIVISION.
           DISPLAY "OK".
           STOP RUN.
       END PROGRAM PSR1FM-C.
       IDENTIFICATION DIVISION.
       CLASS-ID. PSR1F INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       FACTORY.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  FW PIC X(4) VALUE "FACT".
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. FM.
       DATA DIVISION.
       LOCAL-STORAGE SECTION.
       01  LP USAGE POINTER.
       PROCEDURE DIVISION.
           SET LP TO ADDRESS OF LP.
       END METHOD FM.
       END FACTORY.
       END CLASS PSR1F.
