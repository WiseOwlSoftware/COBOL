      *>--- conformance-case
      *> id: dde-dynamic-length-with-global-ok
      *> rules: [2014-SR-13.16.2-18, SR-13.16.3-18]
      *> accept: {from: 2014}
      *> requires: [A.4.5]
      *> source-format: fixed
      *>---
      *> The control of dde-dynamic-length-with-global:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DDEDLG-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A PIC X DYNAMIC LENGTH.
       PROCEDURE DIVISION.
           DISPLAY "OK"
           STOP RUN.
