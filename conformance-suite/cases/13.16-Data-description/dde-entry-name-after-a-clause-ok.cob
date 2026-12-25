      *>--- conformance-case
      *> id: dde-entry-name-after-a-clause-ok
      *> rules: [2014-SR-13.16.2-4, SR-13.16.3-4, 1985-SR-VI.5.3.3-2]
      *> accept: {from: 85}
      *> source-format: fixed
      *>---
      *> The control of dde-entry-name-after-a-clause:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DDEENA-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  ITEMX PIC X(3).
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "OK"
           STOP RUN.
