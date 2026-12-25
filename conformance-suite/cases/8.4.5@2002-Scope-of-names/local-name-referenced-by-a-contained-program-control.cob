      *>--- conformance-case
      *> id: local-name-referenced-by-a-contained-program-control
      *> rules: [2002-SR-8.4.5.1-p1, 2014-SR-8.4.5.1-p1]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> The control of
      *> local-name-referenced-by-a-contained-program:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LOCOUT-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 LOC GLOBAL PIC X(5) VALUE "OUTER".
       PROCEDURE DIVISION.
           CALL "LOCIN"
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LOCIN.
       PROCEDURE DIVISION.
           DISPLAY LOC
           EXIT PROGRAM.
       END PROGRAM LOCIN.
       END PROGRAM LOCOUT-C.
