      *>--- conformance-case
      *> id: 2002-SR-8_4_2_11_2-1-2-of-2002
      *> rules: [2002-SR-8.4.2.11.2-1]
      *> source-format: fixed
      *> flag: {kind: syntax, at: [2002]}
      *> control: 2002-SR-8_4_2_11_2-1-2-of-2002-control
      *>---
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PSR1WM-02.
       PROCEDURE DIVISION.
           DISPLAY "OK".
           STOP RUN.
       END PROGRAM PSR1WM-02.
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
<<         SET LP TO ADDRESS OF OW.
       END METHOD M.
       END OBJECT.
       END CLASS PSR1W.
