      *>--- conformance-case
      *> id: set-program-pointer-from-data-pointer-control
      *> rules: [SR-14.9.39.3-21, 2014-SR-14.9.35.2-21,
      *>    2002-SR-14.8.35.2-20]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> Control of set-program-pointer-from-data-pointer: identifier-8
      *> is a program-pointer.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SETPPD.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  PP USAGE PROGRAM-POINTER.
       01  DP USAGE PROGRAM-POINTER.
       PROCEDURE DIVISION.
       MAIN-P.
           SET PP TO DP
           DISPLAY "DONE".
           STOP RUN.
