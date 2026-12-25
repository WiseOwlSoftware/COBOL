      *>--- conformance-case
      *> id: 2014-SR-8_4_2_11_2-1-5-control
      *> rules: [2014-SR-8.4.2.11.2-1, 2002-SR-8.4.2.11.2-1,
      *>    SR-8.4.3.11.3-1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of
      *> 2014-SR-8_4_2_11_2-1-5:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PSR1GM-C.
       PROCEDURE DIVISION.
           DISPLAY "OK".
           STOP RUN.
       END PROGRAM PSR1GM-C.
       IDENTIFICATION DIVISION.
       CLASS-ID. PSR1G INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       FACTORY.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "PSR1G.DAT"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  F1.
       01  OREC PIC X(4).
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. M.
       DATA DIVISION.
       LOCAL-STORAGE SECTION.
       01  LP USAGE POINTER.
       PROCEDURE DIVISION.
           SET LP TO ADDRESS OF LP.
       END METHOD M.
       END FACTORY.
       END CLASS PSR1G.
