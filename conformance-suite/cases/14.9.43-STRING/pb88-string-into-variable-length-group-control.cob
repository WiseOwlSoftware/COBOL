      *>--- conformance-case
      *> id: pb88-string-into-variable-length-group-control
      *> rules: [SR-14.9.43.3-11, SR-14.9.48.3-10,
      *>    2014-SR-14.9.39.2-11]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> Control of pb88-string-into-variable-length-group: no operand
      *> is a variable-length group.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB88NSTRVLG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 VG.
          05 VA PIC X(2).
          05 VD PIC X.
       PROCEDURE DIVISION.
           STRING "AB" DELIMITED SIZE INTO VG.
           DISPLAY "DONE".
           STOP RUN.
