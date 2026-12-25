      *>--- conformance-case
      *> id: dde-external-with-typedef-ok
      *> rules: [2002-SR-13.14.2-5, 2014-SR-13.16.2-5]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> The control of dde-external-with-typedef:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DDEXTD-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  T TYPEDEF PIC X(4).
       PROCEDURE DIVISION.
           DISPLAY "OK"
           STOP RUN.
