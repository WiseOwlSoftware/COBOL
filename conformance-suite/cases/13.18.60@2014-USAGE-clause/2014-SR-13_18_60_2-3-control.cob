      *>--- conformance-case
      *> id: 2014-SR-13_18_60_2-3-control
      *> rules: [SR-13.18.60.3-3, 2014-SR-13.18.60.2-3,
      *>    2002-SR-13.16.58.2-3]
      *> accept: {from: 2002}
      *> requires: [A.3-15]
      *> source-format: fixed
      *>---
      *> The control of 2014-SR-13_18_60_2-3: the picture describes a
      *> numeric item.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SR3BINC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A PIC 999 USAGE BINARY.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "DONE"
           STOP RUN.
