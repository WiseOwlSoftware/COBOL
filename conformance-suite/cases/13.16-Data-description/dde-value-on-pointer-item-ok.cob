      *>--- conformance-case
      *> id: dde-value-on-pointer-item-ok
      *> rules: [2002-SR-13.14.2-10, 2014-SR-13.16.2-10, SR-13.16.3-10]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of dde-value-on-pointer-item:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DDEVPTR-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  P USAGE POINTER.
       PROCEDURE DIVISION.
           DISPLAY "OK"
           STOP RUN.
