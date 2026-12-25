      *>--- conformance-case
      *> id: dde-blank-when-zero-on-a-group-ok
      *> rules: [2002-SR-13.14.2-11, 2014-SR-13.16.2-11, SR-13.16.3-11,
      *>    1985-GR-VI.5.3.4-1]
      *> accept: {from: 85}
      *> source-format: fixed
      *>---
      *> The control of dde-blank-when-zero-on-a-group:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DDEBWZG-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  G.
           05  B PIC 9(4).
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "OK"
           STOP RUN.
