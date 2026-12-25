      *>--- conformance-case
      *> id: write-from-user-numeric-function-ok
      *> rules: [2002-SR-14.8.47.2-4, 2014-SR-14.9.47.2-4,
      *>    SR-14.9.51.3-4]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of write-from-user-numeric-function: the function
      *> is alphanumeric, and the record holds its value.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. WUNFC.
       DATA DIVISION.
       LINKAGE SECTION.
       01 RES PIC X(3).
       PROCEDURE DIVISION RETURNING RES.
       F-P.
           MOVE "ABC" TO RES
           GOBACK.
       END FUNCTION WUNFC.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. WUNFMC.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION WUNFC.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "wunfmc.dat".
       DATA DIVISION.
       FILE SECTION.
       FD F.
       01 F-REC PIC X(3).
       PROCEDURE DIVISION.
       M1.
           OPEN OUTPUT F.
           WRITE F-REC FROM WUNFC.
           CLOSE F.
           OPEN INPUT F.
           READ F.
           DISPLAY F-REC.
           CLOSE F.
           STOP RUN.
       END PROGRAM WUNFMC.
