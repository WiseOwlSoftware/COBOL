      *>--- conformance-case
      *> id: set-data-pointer-from-program-pointer-control
      *> rules: [SR-14.9.39.3-17, 2014-SR-14.9.35.2-17,
      *>    2002-SR-14.8.35.2-17]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> Control of set-data-pointer-from-program-pointer: the sender
      *> is a data-pointer.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SETDPPP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  DP USAGE POINTER.
       01  DP2 USAGE POINTER.
       01  PP USAGE PROGRAM-POINTER.
       PROCEDURE DIVISION.
       MAIN-P.
           SET DP TO DP2
           DISPLAY "DONE".
           STOP RUN.
