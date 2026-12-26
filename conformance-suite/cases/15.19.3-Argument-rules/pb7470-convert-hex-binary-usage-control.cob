      *>--- conformance-case
      *> id: pb7470-convert-hex-binary-usage-control
      *> rules: [AR-15.19.3-4]
      *> accept: {from: 2023}
      *> requires: [A.3-15]
      *> source-format: fixed
      *>---
      *> The control of pb7470-convert-hex-binary-usage: B is of usage
      *> display.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7470CVBC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 B PIC 9(4) USAGE DISPLAY VALUE 4142.
       01 T PIC X(2).
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE FUNCTION CONVERT(B HEX ANUM) TO T
           IF T = X"4142" DISPLAY "THE TWO BYTES"
           ELSE DISPLAY "OTHER BYTES" END-IF
           STOP RUN.
