      *>--- conformance-case
      *> id: g2-dde-fd-global-unnamed-record-ok
      *> rules: [2002-SR-13.14.2-7, 2014-SR-13.16.2-7, SR-13.16.3-7,
      *>    1985-SR-X.4.3.3-5]
      *> accept: {from: 85}
      *> source-format: fixed
      *>---
      *> The control of g2-dde-fd-global-unnamed-record:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2DDE05-C.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "g2sr7.dat".
       DATA DIVISION.
       FILE SECTION.
       FD  F1 IS GLOBAL.
       01  F-REC PIC X(10).
       PROCEDURE DIVISION.
       MAIN-PARA.
           STOP RUN.
